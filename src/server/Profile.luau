local shared=game.ReplicatedStorage.FeedYourKaijuShared
local F=require(shared.FeedingConfig)
local P=require(shared.Progression)
local studio=game:GetService("RunService"):IsStudio()
local Profile={active={},namespace=studio and (workspace:GetAttribute("ProgressTest") and "FYK_QA_031_A" or "FYK_Studio_v3") or "FYK_Profiles"}
local lease=150
local legacy={Dense="Scrap",Crystal="Module",DenseMeal="Scrap",Energized="Cell",Mutagen="Module",Titan="Core"}
local function valid(n) return type(n)=="number" and n>=0 and n%1==0 and n<1e12 end
local function names(items)
    local list={}
    for _,obj in items do table.insert(list,obj.Name) end
    return list
end

function Profile.normalize(raw)
    if raw==nil then raw={xp=0,stage=1} end
    assert(type(raw)=="table" and valid(raw.xp))
    local old=(raw.version or 1)<3
    assert(old or raw.version==3)
    local d=table.clone(raw)
    if not old then
        for _,k in {"species","stage","field","tier","cargo","materials","bag","input","stock","credits","speed","storage"} do assert(d[k]~=nil,k) end
    end
    d.species=d.species or "Voltide"
    assert(P.Species[d.species])
    d.field=d.field or 1
    d.tier=d.tier or 1
    assert(F.Fields[d.field] and F.Machines[d.tier])
    d.credits=d.credits or d.balance or 0
    assert(valid(d.credits))
    for _,k in {"speed","storage"} do
        if d[k]==nil then d[k]=false end
        assert(type(d[k])=="boolean")
    end
    d.stage=d.xp==0 and d.stage==1 and 1 or F.stage(d.xp)
    local stats=P.stats(d.xp,d.stage,d.species)
    d.level=stats.Level
    d.zones={Village=d.stage>=3,Town=stats.Category>=2}
    d.cargo={}
    local function add(k,n)
        if old then k=legacy[k] or k end
        assert(table.find(F.Cargo,k) and valid(n))
        d.cargo[k]=(d.cargo[k] or 0)+n
    end
    for k,n in raw.cargo or {} do add(k,n) end
    for _,key in {"materials","input","stock","bag"} do
        local list=raw[key] or {}
        d[key]={}
        local count=0
        for i in list do assert(valid(i) and i>0) count+=1 end
        for i=1,count do
            local kind=list[i]
            if old and (legacy[kind] or table.find(F.Cargo,kind)) then add(kind,1)
            else
                if key=="stock" or key=="bag" then assert(F.Food[kind])
                else
                    assert(F.Recipes[kind])
                    if old and key=="input" then d.tier=math.max(d.tier,F.Resources[kind].Quality) end
                    if key=="input" then assert(F.recipe(kind,d.tier)) end
                end
                table.insert(d[key],kind)
            end
        end
    end
    if old and d.job then
        local k=d.job.input
        if legacy[k] or table.find(F.Cargo,k) then add(k,1)
        else assert(F.Recipes[k]) d.tier=math.max(d.tier,F.Resources[k].Quality) table.insert(d.input,1,k) end
        d.job=nil
    end
    d.version=3
    return d
end

local function update(s,fn)
    for i=1,4 do
        local ok,value=pcall(function()
            local store=s.store or game:GetService("DataStoreService"):GetDataStore(Profile.namespace)
            return store:UpdateAsync(s.key,fn)
        end)
        if ok then return value end
        warn("Profile retry",i,value)
        if i<4 then task.wait(2^(i-1)) end
    end
    return nil,"unavailable"
end
function Profile.open(player,store)
    local s={player=player,key="User_"..player.UserId,token=game.HttpService:GenerateGUID(false),store=store}
    local data,err=update(s,function(raw)
        local d=Profile.normalize(raw)
        if d.owner and d.owner~=s.token and d.expires>os.time() then return nil end
        d.owner=s.token
        d.expires=os.time()+lease
        return d
    end)
    if not data then return nil,err or "locked" end
    s.data=data
    s.expires=data.expires
    s.xp,s.stage,s.balance=data.xp,data.stage,data.credits
    s.speed,s.storage,s.tier,s.field=data.speed,data.storage,data.tier,data.field
    s.materials,s.bag=table.clone(data.materials),table.clone(data.bag)
    s.input,s.stock,s.crops,s.respawn,s.seen={},{},{},{},{}
    s.last=-1
    for _,k in F.Cargo do
        player:SetAttribute("Cargo"..k,data.cargo[k] or 0)
        player:SetAttribute("Seen"..k,data["Seen"..k])
    end
    return s
end

local function snapshot(s)
    local input=names(s.input)
    if s.job then table.insert(input,1,s.job.input) end
    local bag=table.clone(s.bag)
    if s.bite then table.insert(bag,s.bite) end
    local d={version=3,species="Voltide",xp=s.xp,stage=s.stage,field=s.field,tier=s.tier,
        credits=s.balance,speed=s.speed,storage=s.storage,materials=table.clone(s.materials),
        input=input,stock=names(s.stock),bag=bag,cargo={},guardian=s.data.guardian,lastRaid=s.data.lastRaid}
    for _,k in F.Cargo do
        d.cargo[k]=s.player:GetAttribute("Cargo"..k) or 0
        d["Seen"..k]=s.player:GetAttribute("Seen"..k)
    end
    return Profile.normalize(d)
end
function Profile.save(s,release)
    while s.saving do task.wait(.1) end
    if s.closed or (s.closing and not release) then return false end
    s.saving=true
    local payload=s.final or snapshot(s)
    payload.expires=release and 0 or os.time()+lease
    if not release then payload.owner=s.token end
    local saved,err=update(s,function(old)
        if not old or old.owner~=s.token then return nil end
        return payload
    end)
    s.saving=false
    if saved then
        s.expires=saved.expires
        s.closed=release
        s.player:SetAttribute("SaveStatus","Saved")
        return true
    end
    s.player:SetAttribute("SaveStatus","Retrying")
    if not err and not release then s.lost=true end
    return false
end

function Profile.activate(s)
    Profile.active[s.player]=s
    task.spawn(function()
        local due=os.time()+45
        while not s.closing do
            task.wait(1)
            if s.closing then break end
            if s.lost or os.time()>=s.expires-20 then
                s.player:Kick("Save session expired. Rejoin to reconnect safely.")
                break
            end
            if os.time()>=due or s.dirty and os.time()>=(s.lastSave or 0)+7 then
                s.dirty=false
                local ok=Profile.save(s,false)
                s.lastSave=os.time()
                due=s.lastSave+(ok and 45 or 5)
            end
        end
    end)
end
function Profile.close(s)
    if s.closing then return end
    s.closing=true
    if s.endRaid then s.endRaid() end
    s.final=snapshot(s)
    task.spawn(function()
        if not Profile.save(s,true) then Profile.save(s,true) end
        Profile.active[s.player]=nil
    end)
end
return Profile

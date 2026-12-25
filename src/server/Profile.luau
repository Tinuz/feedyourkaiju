local shared=game.ReplicatedStorage.FeedYourKaijuShared
local F=require(shared.FeedingConfig)
local P=require(shared.Progression)
local L=require(shared.Lineage)
local S=require(shared.Research)
local T=require(shared.Threat)
local Species=require(shared.Kaiju.SpeciesRegistry)
local Generator=require(shared.Kaiju.Generator)
local Kaiju=require(script.Parent.Kaiju.Persistence)
local Generation=require(script.Parent.Kaiju.GenerationService)
local studio=game:GetService("RunService"):IsStudio()
-- Studio only: the workspace attribute ProgressTest = "name" plays on a separate, empty save.
local test=studio and workspace:GetAttribute("ProgressTest")
local Profile={active={},namespace=studio and (test and "FYK_QA_"..tostring(test) or "FYK_Studio_v3") or "FYK_Profiles"}
local lease=150
local legacy={Dense="Scrap",Crystal="Module",DenseMeal="Scrap",Energized="Cell",Mutagen="Module",Titan="Core"}
local function valid(n) return type(n)=="number" and n>=0 and n%1==0 and n<1e12 end
local function names(items)
    local list={}
    for _,obj in items do table.insert(list,obj.Name) end
    return list
end

-- Everything that carries on from one Kaiju to the next. All of it is optional: a save from before the Titan Log
-- is the first Kaiju of its owner. A value that is there but wrong stops the load, and the save stays as it is.
-- Genetics are read by Kaiju/Persistence.
local function lineage(raw,d,owner,fresh)
    local function whole(value,default,low,high)
        if value==nil then return default end
        assert(valid(value) and value>=low and value<=high)
        return value
    end
    local function part(value,high)
        if value==nil then return 0 end
        assert(type(value)=="number" and value>=0 and value<=high)
        return value
    end
    d.gen=whole(raw.gen,1,1,1e9)
    d.part=part(raw.part,1)
    d.peak=math.max(whole(raw.peak,0,0,1e11),d.xp)
    d.diet={}
    local before=(raw.version or 1)<5
    for old,element in L.OldDiet do
        d.diet[element]=part((raw.diet or {})[if before then old else element],1e9)
    end
    -- The strain is decided when the Kaiju evolves.
    d.strain=if d.stage<4 then nil else raw.strain or L.strain(d.diet)
    assert(d.strain==nil or L.Strain[d.strain])
    Kaiju.read(raw,d,owner,fresh or Generation.starter(owner or 0))
    d.gene=nil
    -- The seed of the next egg is drawn one egg ahead: whatever happens to a server, that egg stays the same.
    local seed=raw.nextEgg
    assert(seed==nil or type(seed)=="number" and seed%1==0 and seed>=0 and seed<=Generator.MaxSeed)
    d.nextEgg=seed
    d.research={}
    for _,track in S.Tracks do d.research[track.Id]=whole((raw.research or {})[track.Id],0,0,track.Max or 1e6) end
    d.threat={}
    for zone in T.Rank do d.threat[zone]=whole((raw.threat or {})[zone],1,1,T.Limit) end
    d.hunt=whole(raw.hunt,0,0,1e6)
    d.pity=whole(raw.pity,0,0,1e9)
    d.pantry=whole(raw.pantry,0,0,1e4)
    -- Finished attacks. A save from before they were counted keeps every building it had: those came with growth.
    d.raids=whole(raw.raids,if before then (if d.peak>=1400 then 6 elseif d.peak>=480 then 1 else 0) else 0,0,1e9)
    -- The laboratory once opened with the first Mutagen Module. Whoever has it that way keeps it.
    d.lab=if before then d.raids>0 and raw.SeenModule==true else raw.lab==true
    -- The training fight of the Kaiju at home, and what the station charges it with.
    d.fought=if before then d.stage>2 else raw.fought==true
    -- Whoever comes from an older version never chose one. An evolved Kaiju knows what it is, so it starts with its own.
    d.element=if raw.element=="Mix" or F.element(raw.element) then raw.element
        elseif before and d.strain then L.Strain[d.strain].Element or "Mix" else nil
    -- Until when a Kaiju rests, by its id. Long over by the time a player comes back, so an odd value is dropped.
    d.rest={}
    for id,till in type(raw.rest)=="table" and raw.rest or {} do
        if type(id)=="string" and #id<=64 and type(till)=="number" and till>os.time() and till<os.time()+3600 then d.rest[id]=till end
    end
    d.left=type(raw.left)=="number" and raw.left or nil
    -- How the owner wants to see the great moments. Only a taste, so an odd value is not worth a stopped load.
    d.film=if raw.film=="Short" or raw.film=="Off" then raw.film else "Full"
    d.soft=raw.soft==true
end

-- Version 5 charges with elements instead of food: a cooked meal counts as energy, and every plant as the one plant
-- there still is. Version 4 brought genetics. Every older version is turned into the newest without losing anything; a
-- newer one is left alone. owner: the player whose key this is; every Kaiju in the save has to be theirs. fresh: a first egg.
Profile.Version=5
-- What the plants of old saves asked of the press. Only a save from before version 3 can hold one it could not cook.
local quality={Organic=1,Mutated=2,Thermal=3}
function Profile.normalize(raw,owner,fresh)
    if raw==nil then raw={xp=0,stage=1} end
    assert(type(raw)=="table" and valid(raw.xp))
    local version=raw.version or 1
    local old,before=version<3,version<5
    assert(old or version==3 or version==4 or version==Profile.Version)
    local d=table.clone(raw)
    if not old then
        for _,k in {"species","stage","field","tier","cargo","materials","input","stock","credits","speed","storage"} do assert(d[k]~=nil,k) end
        assert(not before or d.bag~=nil,"bag")
    end
    d.species=d.species or "Voltide"
    assert(Species.ById[d.species])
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
    local stats=P.stats(d.xp,d.stage)
    d.level=stats.Level
    d.zones={Village=d.stage>=3,Town=stats.Access>=2}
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
            elseif key=="stock" or key=="bag" then
                local energy=if before then F.Meals[kind] else F.Food[kind] and 1
                assert(energy)
                for _=1,energy do table.insert(d[key],"Raw") end
            else
                assert(F.Recipes[kind] or before and F.OldPlants[kind])
                if old and key=="input" then d.tier=math.max(d.tier,quality[kind]) end
                table.insert(d[key],"Organic")
            end
        end
    end
    if old and d.job then
        local k=d.job.input
        if legacy[k] or table.find(F.Cargo,k) then add(k,1)
        else assert(quality[k]) d.tier=math.max(d.tier,quality[k]) table.insert(d.input,1,"Organic") end
        d.job=nil
    end
    -- What was carried to the Kaiju by hand now waits at the station with the rest.
    for _,energy in d.bag do table.insert(d.stock,energy) end
    d.bag,d.seed=nil,nil
    -- Optional since the progressive facility: first-time moments and active play time.
    local marks={}
    for k,n in type(raw.marks)=="table" and raw.marks or {} do
        if type(k)=="string" and type(n)=="number" and n>=0 and n<1e9 then marks[k]=n end
    end
    d.marks=marks
    d.playtime=type(raw.playtime)=="number" and raw.playtime>=0 and raw.playtime<1e9 and raw.playtime or 0
    lineage(raw,d,owner,fresh)
    d.species=d.kaiju.dna.species
    d.version=Profile.Version
    return d
end

-- Fields of the save that a session keeps under the same name.
Profile.Carried={"gen","kaiju","part","peak","diet","strain","log","titans","research","threat","hunt","pity","nextEgg","guard","pantry","film","soft","raids","lab","fought","element","rest"}
local function copy(value)
    if type(value)~="table" then return value end
    local new={}
    for k,item in value do new[k]=copy(item) end
    return new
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
    -- Made before the store asks, which may be more than once: a new player has one first egg.
    local fresh=Generation.starter(player.UserId)
    local data,err=update(s,function(raw)
        local d=Profile.normalize(raw,player.UserId,fresh)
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
    for _,k in Profile.Carried do
        local value=data[k]
        s[k]=type(value)=="table" and copy(value) or value
    end
    s.materials=table.clone(data.materials)
    s.input,s.stock,s.crops,s.respawn,s.seen={},{},{},{},{}
    s.last=-1
    s.cargo,s.known={},{}
    for _,k in F.Cargo do s.cargo[k],s.known[k]=data.cargo[k] or 0,data["Seen"..k] end
    return s
end

-- Loot belongs to the session. Its place passes the numbers on to the owner, and to nobody else.
local function show(s,key,value)
    if s.place then s.place.set(key,value) end
end
function Profile.cargo(s,k,delta)
    s.cargo[k]+=delta
    show(s,"Cargo"..k,s.cargo[k])
end
-- Dollars. False when there are not enough, and then nothing changes.
function Profile.money(s,delta)
    if s.balance+delta<0 then return false end
    s.balance+=delta
    show(s,"Credits",s.balance)
    return true
end
-- True the first time this player finds the material.
function Profile.discover(s,k)
    local first=not s.known[k]
    s.known[k]=true
    show(s,"Seen"..k,true)
    return first
end
function Profile.publish(s)
    for _,k in F.Cargo do
        show(s,"Cargo"..k,s.cargo[k])
        show(s,"Seen"..k,s.known[k])
    end
end

local function snapshot(s)
    local input=names(s.input)
    if s.job then table.insert(input,1,s.job.input) end
    -- A charge that is still in the pipe goes back to where it came from.
    local stock=names(s.stock)
    if s.flow then table.insert(stock,"Raw") end
    local d={version=Profile.Version,species=s.kaiju.dna.species,xp=s.xp,stage=s.stage,field=s.field,tier=s.tier,
        credits=s.balance,speed=s.speed,storage=s.storage,materials=table.clone(s.materials),
        input=input,stock=stock,cargo={},guardian=s.data.guardian,lastRaid=s.data.lastRaid,
        marks=s.marks or s.data.marks,playtime=s.joined and s.playtime+os.clock()-s.joined or s.data.playtime}
    for _,k in F.Cargo do
        d.cargo[k]=s.cargo[k]+(s.flow==k and 1 or 0)
        d["Seen"..k]=s.known[k]
    end
    for _,k in Profile.Carried do d[k]=copy(s[k]) end
    -- The Night Charger counts from here.
    d.left=os.time()
    return Profile.normalize(d,s.player.UserId,s.kaiju)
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
        show(s,"SaveStatus","Saved")
        return true
    end
    show(s,"SaveStatus","Retrying")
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
-- Writes s.final and gives the lease back. A shutdown waits until no session is left in active.
local function release(s)
    Profile.active[s.player]=s
    task.spawn(function()
        if not Profile.save(s,true) then Profile.save(s,true) end
        Profile.active[s.player]=nil
    end)
end
function Profile.close(s)
    if s.closing then return end
    s.closing=true
    if s.endRaid then s.endRaid() end
    s.final=snapshot(s)
    release(s)
end
-- The player left while loading. The session never started and its lists are still empty, so the save goes
-- back exactly as it was found instead of as a snapshot.
function Profile.abandon(s)
    if s.closing then return end
    s.closing=true
    s.final=table.clone(s.data)
    s.final.owner=nil
    release(s)
end
return Profile

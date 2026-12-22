local shared=game.ReplicatedStorage.FeedYourKaijuShared
local C=require(shared.FeedingConfig)
local build=require(shared.Biomass)
local tween=game:GetService("TweenService")
local clock=function() return workspace:GetServerTimeNow() end
local Processor={}

local function buffer(s,plot)
    plot:SetAttribute("Input",#s.input)
    plot.Intake.Screen.SurfaceGui.Display.Text=("INPUT   %d/%d"):format(#s.input,s.spec.Input)
    for i,item in s.input do
        local n=i-1
        item:PivotTo(CFrame.new(-12.7+n%5*.95,2.52+math.floor(n/15)*1.1,10+math.floor(n/5)%3))
    end
end

function Processor.deposit(s,plot,batch)
    local n=0
    local capacity=math.min(s.spec.Input-#s.input,batch and C.ResourceLimit or 1)
    for _=1,capacity do
        local index
        for i,k in s.materials do
            if C.recipe(k,s.tier) then index=i break end
        end
        if not index or not C.recipe(s.materials[index],s.tier) then break end
        local item=build(table.remove(s.materials,index))
        item:ScaleTo(.5)
        n+=1
        table.insert(s.input,item)
        item.Parent=plot.Intake.Buffer
    end
    buffer(s,plot)
    return n
end

local function rack(i)
    i-=1
    return Vector3.new(-10+1.5*(i%5),1.42+1.24*math.floor(i/10),-.54-1.92*(math.floor(i/5)%2))
end

function Processor.refresh(s,plot)
    buffer(s,plot)
    local state=if s.job then "Processing" elseif #s.stock>=s.spec.Capacity then "Output full"
        elseif #s.input>0 then "Ready" else "Awaiting resources"
    plot:SetAttribute("Status",state)
    plot:SetAttribute("NextAt",s.job and s.job.finish or 0)
    plot:SetAttribute("Processing",s.job and s.job.input or "")
    plot:SetAttribute("Result",s.job and s.job.output or "")
    s.generator.Lamp.Color=Color3.fromHex(if s.job then "00E2CF" elseif state=="Output full" then "FF473B" else "FFBD40")
end

-- One worker and one reserved output slot per plot. An upgrade never restarts a job.
function Processor.tick(s,plot,remote)
    local job=s.job
    local t=clock()
    if not job then
        local input=s.input[1]
        if not input or #s.stock>=s.spec.Capacity then return end
        local kind=input.Name
        local result=C.recipe(kind,s.tier)
        if not result or not C.Food[result] then return end
        local token=table.remove(s.input,1)
        s.job={input=kind,output=result,finish=t+s.spec.Interval,model=token}
        token.Parent=plot.Production
        -- Route the selected plant visibly from the hopper to the press.
        local prep=s.spec.Interval-C.BeltTime
        local transfer=math.min(.65,prep*.6)
        tween:Create(token.PrimaryPart,TweenInfo.new(transfer,Enum.EasingStyle.Sine),
            {Position=Vector3.new(-7,2,-11)}):Play()
        tween:Create(s.generator.Press,TweenInfo.new((prep-transfer)/2,Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out,0,true,transfer/2),{Position=Vector3.new(-7,2.7,-11.43)}):Play()
        Processor.refresh(s,plot)
    elseif not job.onBelt and t>=job.finish-C.BeltTime then
        job.model:Destroy()
        local item=build(job.output)
        job.model,job.onBelt=item,true
        item:PivotTo(CFrame.new(-7,1.9,-11))
        item.Parent=plot.Production
        tween:Create(item.PrimaryPart,TweenInfo.new(C.BeltTime*.78,Enum.EasingStyle.Linear),{Position=Vector3.new(-7,1.9,-3.3)}):Play()
    elseif job.onBelt and not job.landing and t>=job.finish-C.BeltTime*.22 then
        job.landing=true
        tween:Create(job.model.PrimaryPart,TweenInfo.new(C.BeltTime*.22),{Position=rack(#s.stock+1)}):Play()
    elseif job.landing and t>=job.finish then
        local item=job.model
        table.insert(s.stock,item)
        item:PivotTo(CFrame.new(rack(#s.stock)))
        item.Parent=plot.Stock
        s.job=nil
        plot:SetAttribute("Stored",#s.stock)
        if job.output=="Charged" then remote:FireAllClients("Special") end
        Processor.refresh(s,plot)
    end
end
function Processor.restore(s,plot,data)
    for _,k in data.input do
        assert(C.recipe(k,s.tier))
        local item=build(k)
        item:ScaleTo(.5)
        item.Parent=plot.Intake.Buffer
        table.insert(s.input,item)
    end
    for i,k in data.stock do
        local item=build(k)
        item:PivotTo(CFrame.new(rack(i)))
        item.Parent=plot.Stock
        table.insert(s.stock,item)
    end
    plot:SetAttribute("Stored",#s.stock)
    Processor.refresh(s,plot)
end
return Processor

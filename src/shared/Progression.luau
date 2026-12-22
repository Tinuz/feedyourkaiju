local F=require(script.Parent.FeedingConfig)
local R=require(script.Parent.RampageConfig)
local D=require(script.Parent.DefenseConfig)
local P={First=60,Step=12,TownPower=715,Species={Voltide={HP=1,Attack=1,Arc=1}}}
function P.threshold(level)
    local n=level-1
    return n*P.First+n*(n-1)*P.Step/2
end
function P.stats(xp,stage,species)
    local b=P.First-P.Step/2
    local n=math.floor((math.sqrt(b*b+2*P.Step*xp)-b)/P.Step)
    local index=math.max(1,stage-2)
    local _,scale=F.growth(stage,xp)
    local f=R.profile(index,scale)
    local base=P.Species[species or "Voltide"]
    local factor=n/(n+25)
    f.Level=n+1
    f.Next=P.threshold(n+2)
    f.HP=math.round(D.Health[index]*base.HP*(.8+factor))
    f.Damage=R.Forms[index].Damage*base.Attack*(.76+factor)
    f.Power=R.Forms[index].Power*base.Arc*(.74+factor*1.12)
    f.Resist=factor*.24
    f.Score=stage<3 and 0 or math.round(f.HP/(1-f.Resist)+80*f.Damage+65*f.Power)
    f.Category=f.Score>=P.TownPower and 2 or 1
    return f
end
function P.offer(which,field,tier,speed,storage)
    if which=="Field" then return F.Fields[field+1]
    elseif which=="Processor" then return F.Machines[tier+1]
    elseif which=="Speed" and not speed then return {Cost=F.SpeedCost}
    elseif which=="Storage" and not storage then return {Cost=F.StorageCost} end
end
return P

local F=require(script.Parent.FeedingConfig)
local R=require(script.Parent.RampageConfig)
local D=require(script.Parent.DefenseConfig)
local L=require(script.Parent.Lineage)
local S=require(script.Parent.Research)
local Species=require(script.Parent.Kaiju.SpeciesRegistry)
local P={First=60,Step=12,TownPower=640}
-- A plain Kaiju: what counts where nobody's genetics are known.
P.Traits={"HP","Attack","Arc","Defense","Speed","Size"}
P.Plain={HP=1,Attack=1,Arc=1,Defense=1,Speed=1,Size=1}
function P.threshold(level)
    local n=level-1
    return n*P.First+n*(n-1)*P.Step/2
end
-- boost: what this Kaiju has on top of its level, see P.boost. species: whose body it is, Voltide without one.
function P.stats(xp,stage,boost,species)
    local b=P.First-P.Step/2
    local n=math.floor((math.sqrt(b*b+2*P.Step*xp)-b)/P.Step)
    local index=math.max(1,stage-2)
    local kind=Species.ById[species]
    local _,scale=F.growth(stage,xp,kind and kind.Stages)
    local base=boost or P.Plain
    local f=R.profile(index,scale*base.Size,species)
    local factor=n/(n+25)
    f.Level=n+1
    f.Next=P.threshold(n+2)
    f.HP=math.round(D.Health[index]*base.HP*(.8+factor))
    local form=R.form(index,species)
    f.Damage=form.Damage*base.Attack*(.76+factor)
    f.Power=form.Power*base.Arc*(.74+factor*1.12)
    f.Resist=factor*.24*base.Defense
    f.Speed*=base.Speed
    f.Score=stage<3 and 0 or math.round(f.HP/(1-f.Resist)+80*f.Damage+65*f.Power)
    -- The highest zone this opens, see Zones. Not the threat class of the Kaiju: that is Kaiju/CategoryConfig.
    f.Access=f.Score>=P.TownPower and 2 or 1
    return f
end
-- Genetics (see Kaiju/StatCalculator.traits), copies and research together. The strain changes how a Kaiju
-- fights, never how strong it is.
function P.boost(traits,copies,might,armor)
    local all=table.clone(traits)
    local strength=L.copies(copies)
    all.HP*=strength*S.bonus("Armor",armor)
    all.Attack*=strength*S.bonus("Might",might)
    all.Arc*=strength*S.bonus("Might",might)
    return all
end
function P.offer(which,field,tier,speed,storage)
    if which=="Field" then return F.Fields[field+1]
    elseif which=="Processor" then return F.Machines[tier+1]
    elseif which=="Speed" and not speed then return {Cost=F.SpeedCost}
    elseif which=="Storage" and not storage then return {Cost=F.StorageCost} end
end
return P

local palette=require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local coast={{-126,-46},{-122,-12},{-117,22},{-110,46},{-96,57},{-72,60},{-48,57},{-20,54},{4,55},{22,53},
    {37,50},{45,42},{47,30},{46,18},{48,6},{56,-1},{70,-5},{88,-5},{104,-1},{120,-6},{134,-20},
    {130,-44},{112,-62},{98,-80},{62,-98},{28,-106},{-6,-104},{-38,-96},{-70,-92},{-102,-78}}
local function distance(x,z)
    local d=1e6
    for i,a in coast do
        local b=coast[i%#coast+1]
        local dx,dz=b[1]-a[1],b[2]-a[2]
        local t=math.clamp(((x-a[1])*dx+(z-a[2])*dz)/(dx*dx+dz*dz),0,1)
        d=math.min(d,(a[1]+t*dx-x)^2+(a[2]+t*dz-z)^2)
    end
    return math.sqrt(d)
end
local STEP=4
local out={}
for z=-19*8-8,19*8-8,STEP do
    local row={}
    for x=-26*8,26*8,STEP do
        local n=math.noise(x/27,z/19,1.31)
        local w=math.noise(x/5,z/1.6,.6)
        local d=distance(x,z)+n*10
        local bright=palette.Foam:Lerp(palette.Lagoon,.36)
        local sea=palette.Ocean:Lerp(palette.Lagoon,.05)
        local c=bright:Lerp(palette.Lagoon,math.clamp((d-5)/19,0,1)):Lerp(sea,math.clamp((d-22)/54,0,1))
        c=c:Lerp(palette.Foam,math.max(0,w*.11))
        local alpha=math.clamp((1-(x/210)^2-((z+8)/151)^2)*5,0,1)
        if x>=-72 and x<=38 and z>=56 then alpha*=.4 end
        table.insert(row,string.format("%s%02x%03d",c:ToHex(),math.round(alpha*255),math.clamp(math.round((.08*n+.06*w)*1000)+500,0,999)))
    end
    table.insert(out,table.concat(row))
end
return table.concat(out,"\n")

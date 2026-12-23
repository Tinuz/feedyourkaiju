local D=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig)
local F=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local player=game.Players.LocalPlayer
local Art=require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local navy=Art.Ink:ToHex()
local aqua=Art.Charge:ToHex()
local yellow=Art.Build:ToHex()
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local L=require(shared.Lineage)
local T=require(shared.Threat)
local S=require(shared.Research)
local Roster=require(script.Parent.Roster)
local value=require(script.Parent.MyPlot).value
return function(send,plot)
    local gui=Instance.new("ScreenGui")
    gui.Name="RampageUI"
    gui.DisplayOrder=5
    gui.ResetOnSpawn=false
    -- Lets the dark backdrop reach the edges of a phone with a notch.
    gui.ClipToDeviceSafeArea=false
    gui.Parent=player.PlayerGui
    -- The screens that ask for attention may use the full height of a phone, beside the Roblox buttons.
    local modal=gui:Clone()
    modal.Name="RampageScreen"
    modal.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
    modal.ClipToDeviceSafeArea=false
    modal.Parent=player.PlayerGui
    local function panel(x,y,w,h,dx,dy,screen)
        local f=Instance.new("Frame")
        f.AnchorPoint=Vector2.new(x,y)
        f.Position=UDim2.new(x,dx,y,dy)
        f.Size=UDim2.fromOffset(w,h)
        f.BackgroundTransparency=1
        f.Parent=screen or gui
        Instance.new("UIScale",f)
        return f
    end
    local function box(parent,text,x,y,w,h,color,callback)
        local b=Instance.new(callback and "TextButton" or "TextLabel")
        b.BackgroundColor3=Color3.fromHex(callback and color or navy)
        b.TextColor3=Color3.fromHex(callback and navy or color)
        b.TextSize=16
        b.Font=Enum.Font.GothamBold
        b.Text=text
        b.Position=UDim2.fromOffset(x,y)
        b.Size=UDim2.fromOffset(w,h)
        b.Parent=parent
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
        if callback then b.Activated:Connect(callback) end
        return b
    end
    local Z=require(game.ReplicatedStorage.FeedYourKaijuShared.Zones)
    local P=require(game.ReplicatedStorage.FeedYourKaijuShared.Progression)
    local results
    local Navigation=game:GetService("GuiService")
    local function gamepad() return game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Gamepad end
    -- A controller needs a selected button as soon as a screen opens.
    local function focus(button) Navigation.SelectedObject=gamepad() and button or nil end
    local choices={}
    local selectZone=panel(.5,.5,480,350,0,0,modal)
    selectZone.Visible=false
    local heading=box(selectZone,"",0,0,480,52,aqua)
    -- Who goes: the Kaiju at home or one of the Titans. Only shown when there is a choice.
    local fighter,levels="Current",{}
    local roster,power={},0
    local swap=Instance.new("Frame")
    swap.Name="Fighter"
    swap.BackgroundTransparency=1
    swap.Position=UDim2.fromOffset(0,56)
    swap.Size=UDim2.fromOffset(480,52)
    swap.Parent=selectZone
    local function pick()
        for i,entry in roster do if entry.id==fighter then return entry,i end end
        fighter=roster[1] and roster[1].id
        return roster[1],1
    end
    local function turn(by)
        local _,i=pick()
        if #roster==0 then return end
        fighter=roster[(i-1+by)%#roster+1].id
        table.clear(levels)
    end
    box(swap,"<",0,0,56,52,"EAF4FF",function() turn(-1) end)
    local who=box(swap,"",60,0,360,52,"FFFFFF")
    box(swap,">",424,0,56,52,"EAF4FF",function() turn(1) end)
    -- The laboratory and the Titan Log own the screen while they are open.
    local function reading()
        local other=player.PlayerGui:FindFirstChild("Laboratory")
        return other~=nil and other.Enabled
    end
    local function choose(fromKey)
        -- D-pad up opens this screen, but moves the selection once it is open.
        if fromKey and selectZone.Visible and gamepad() then return end
        if #Roster.list()==0 or player:GetAttribute("Deployed") or reading() then return end
        results.Visible=false
        selectZone.Visible=not selectZone.Visible
        table.clear(levels)
        focus(selectZone.Visible and choices.Village)
    end
    -- The console at the Deployment Gate opens the same screen.
    local open=Instance.new("BindableEvent")
    open.Name="Choose"
    open.Parent=gui
    open.Event:Connect(function() choose() end)
    local steps={}
    for i,k in {"Village","Town"} do
        local rowY=112+(i-1)*92
        choices[k]=box(selectZone,"",0,rowY,312,88,i==1 and aqua or yellow,function()
            local entry=pick()
            if entry and power>=(Z[k].Access>1 and P.TownPower or 0) and not plot:GetAttribute("Busy") then
                selectZone.Visible=false
                focus()
                send("Deploy",k,{threat=levels[k] or 1,fighter=entry.id})
            end
        end)
        choices[k].TextSize=15
        -- The threat level of this zone, up to the highest one opened.
        local function step(by)
            levels[k]=math.clamp((levels[k] or 1)+by,1,value("Threat"..k) or 1)
        end
        local minus=box(selectZone,"-",316,rowY,52,88,"EAF4FF",function() step(-1) end)
        local shown=box(selectZone,"",372,rowY,52,88,"FFFFFF")
        local plus=box(selectZone,"+",428,rowY,52,88,"EAF4FF",function() step(1) end)
        minus.TextSize,plus.TextSize=24,24
        steps[k]={minus=minus,plus=plus,shown=shown}
    end
    local shut=box(selectZone,"Close",0,298,480,52,"EAF4FF",function() choose() end)
    local launch=panel(.5,0,234,48,0,9)
    local deploy=box(launch,"",0,0,234,48,yellow,function() choose() end)
    local top=panel(0,0,316,100,12,10)
    local status=box(top,"",0,0,316,52,aqua)
    local bar=box(top,"",0,52,1,7,yellow)
    local hit=box(top,"",0,66,270,34,yellow)
    local actions=panel(1,0,314,44,-12,10)
    local leave=box(actions,"",0,0,314,60,yellow,function() send("Return") end)
    local loot=box(actions,"",0,65,314,53,aqua)
    local notice=box(actions,"",0,123,314,50,yellow)
    notice.TextSize=14
    local warning=box(top,"",0,105,270,34,"FFFFFF")
    warning.BackgroundColor3=Color3.fromHex("B32638")
    results=panel(.5,.5,452,332,0,0,modal)
    results.Visible=false
    local shade=Instance.new("Frame")
    shade.BackgroundColor3=Color3.fromHex("091931")
    shade.BackgroundTransparency=.35
    shade.AnchorPoint=Vector2.new(.5,.5)
    shade.Position=UDim2.fromScale(.5,.5)
    shade.Size=UDim2.new(1,800,1,800)
    shade.ZIndex=0
    shade.Visible=false
    shade.Parent=modal
    local summary=box(results,"",0,0,452,88,aqua)
    local rows={}
    for i,k in F.Cargo do rows[k]=box(results,"",0,90+(i-1)*44,452,43,F.Resources[k].Color) end
    local done=box(results,"Spend it in the Facility Workshop      [Close]",0,268,452,62,yellow,function() results.Visible=false focus() end)
    local function back()
        if results.Visible or selectZone.Visible then
            results.Visible,selectZone.Visible=false,false
            focus()
        end
    end
    local bottom=panel(.5,1,507,89,0,-12)
    local controls=box(bottom,"WASD   Move    •    Hold right mouse to aim    •    Scroll to zoom",0,0,507,29,"FFFFFF")
    controls.TextSize=14
    local buttons={}
    for i,def in C.Attacks do
        buttons[i]=box(bottom,"",(i-1)*171,34,165,55,({aqua,yellow,"98C4FF"})[i],function() send("Attack",i) end)
    end
    local aim=box(gui,"Aim",0,0,20,20,aqua)
    aim.BackgroundTransparency=1
    aim.TextStrokeTransparency=.12
    aim.TextSize=22
    aim.AnchorPoint=Vector2.new(.5,.5)
    aim.Text="◆"
    local target=box(gui,"",0,0,116,24,yellow)
    target.AnchorPoint=Vector2.new(.5,1)
    target.TextSize=13
    local function sight(s)
        local dir=C.forward(s.yaw)
        local best,score=nil,math.huge
        local def=C.Attacks[1]
        for i,b in s.zone.Sites do
            if s.buildings[i]:GetAttribute("Health")<=0 then continue end
            local spec=C.Classes[b[1]]
            local dx,dz=b[2]-s.pos.X,b[3]-s.pos.Z
            local closest=Vector3.new(dx-math.clamp(dx,-spec[2]/2,spec[2]/2),0,dz-math.clamp(dz,-spec[3]/2,spec[3]/2))
            local forward=closest:Dot(dir)
            local side=(closest-dir*forward).Magnitude
            if closest.Magnitude<=def.Range*s.form.Reach and forward>=-.01 and side<=def.Width*s.form.Reach and closest.Magnitude+side<score then
                best,score=i,closest.Magnitude+side
            end
        end
        s.outline.Adornee=best and s.buildings[best] or nil
        s.outline.Enabled=best~=nil
        local pos=C.Origin+s.pos+dir*def.Range*s.form.Reach
        if best then
            local b=s.zone.Sites[best]
            pos=C.Origin+Vector3.new(b[2],C.Classes[b[1]][4]+.6,b[3])
            target.Text=b[1].."  "..s.buildings[best]:GetAttribute("Health").." HP"
        end
        local pt,visible=workspace.CurrentCamera:WorldToScreenPoint(pos)
        aim.Visible=visible
        aim.Position=UDim2.fromOffset(pt.X,pt.Y)
        target.Visible=best~=nil and visible
        target.Position=UDim2.fromOffset(pt.X,pt.Y-13)
    end
    return function(s,result)
        if result then
            results.Visible=true
            focus(done)
            local news=if result.opened then "THREAT "..result.opened.." IS OPEN   •   egg luck ×"..("%.2g"):format(L.luck(result.hunt,S.bonus("Luck",value("ResearchLuck") or 0)))
                elseif result.guardian then "Guardian MK-I defeated"..(result.reason=="Extracted" and "" or ". Extract next time to win")
                elseif result.reason=="Extracted" then "Safe at home. Beat the Guardian to open the next threat" else "Loot is safe. Extract in time for the bonus"
            summary.Text=("%s   •   Threat %d   •   %d destroyed   •   %d %s\n%s\nSecured  +  bonus  =  transferred"):format(result.reason,result.threat or 1,result.dead,result.kills,result.kills==1 and "kill" or "kills",news)
            -- Where this loot goes next: the workshop until it is complete, research after that.
            local field,tier=value("FieldTier") or 1,value("Tier") or 1
            local building=P.offer("Field",field,tier)~=nil or P.offer("Processor",field,tier)~=nil
            for _,k in F.Cargo do
                local use="Upgrade • "..F.Resources[k].Use
                if not building then
                    local names={}
                    for _,track in S.Tracks do
                        local cost=S.cost(track.Id,value("Research"..track.Id) or 0)
                        if cost and cost[k] and #names<2 then table.insert(names,track.Name) end
                    end
                    use="Research • "..table.concat(names," / ")
                end
                rows[k].Text=("%s   %d + %d = %d\n%s"):format(F.Resources[k].Name,result.base[k] or 0,result.extra[k],result.total[k],use)
            end
            done.Text=("Spend it in the %s      [Close]"):format(building and "Facility Workshop" or "Research Laboratory")
        elseif s then back() end
        shade.Visible=results.Visible or selectZone.Visible
        gui:SetAttribute("Modal",shade.Visible)
        local scale=math.min(1,gui.AbsoluteSize.X/865,gui.AbsoluteSize.Y/390)
        for _,p in {launch,top,actions,bottom} do p.UIScale.Scale=scale end
        local room=modal.AbsoluteSize
        local low=room.Y<430
        for _,p in {results,selectZone} do
            local size=p.Size
            p.UIScale.Scale=math.min(1,(room.X-12)/size.X.Offset,(room.Y-8)/size.Y.Offset)
            local left=low and Navigation.TopbarInset.Min.X or 0
            p.Position=UDim2.new(.5,math.min(left,room.X-12-size.X.Offset*p.UIScale.Scale)/2,.5,0)
        end
        bottom.UIScale.Scale=math.min(1,gui.AbsoluteSize.X/535)
        launch.UIScale.Scale=math.max(scale,math.min(.92,gui.AbsoluteSize.X/760))
        launch.Visible=not s and ((plot:GetAttribute("Stage") or 0)>=3 or (value("Titans") or "[]")~="[]") and not plot:GetAttribute("Busy")
        launch.Visible=launch.Visible and not results.Visible and not selectZone.Visible and not reading()
        if selectZone.Visible then
            roster=Roster.list()
            power=value("Power") or 0
            local entry=pick()
            if not entry then selectZone.Visible=false return end
            local stats=entry.stats
            local many=#roster>1
            swap.Visible=many
            local strain=L.read(entry.look)
            heading.Text=("%s   •   Lv %d   •   Power %d\n%s"):format(entry.name:upper(),stats.Level,stats.Score,
                (power<P.TownPower) and "Breakwater opens at power "..P.TownPower or L.Strain[strain].Id..":  "..L.Strain[strain].Trait)
            who.Text=many and Roster.marks(entry).."  "..entry.name..(entry.id=="Current" and "" or "  ×"..entry.copies) or ""
            -- Without Titans the rows move up into the free space.
            local rise=many and 0 or -56
            for i,k in {"Village","Town"} do
                local z,b=Z[k],choices[k]
                levels[k]=levels[k] or Roster.advice(k,stats.Score)
                local level,top=levels[k],value("Threat"..k) or 1
                local rules=T.rules(level)
                local rewards={}
                for _,item in F.Cargo do
                    for _,rule in z.Loot do
                        if rule[1]==item then table.insert(rewards,F.Resources[item].Short..(rules.Twist and rules.Twist.Prize==item and " +50%" or "")) break end
                    end
                end
                local open=power>=(z.Access>1 and P.TownPower or 0) and not plot:GetAttribute("Busy")
                b.BackgroundTransparency=open and 0 or .23
                b.Text=("%s   •   %s\n%s\n%s   •   power %d   •   loot ×%.4g\n%s"):format(z.Name,open and "GO" or plot:GetAttribute("Busy") and "Feeding…" or "Locked",
                    rules.Twist and rules.Twist.Name..": "..rules.Twist.Text or z.Description,T.feel(k,level,stats.Score),T.power(k,level),rules.Loot,table.concat(rewards,"   /   "))
                local row,y=steps[k],112+(i-1)*92+rise
                b.Position=UDim2.fromOffset(0,y)
                for j,item in {row.minus,row.shown,row.plus} do
                    item.Position=UDim2.fromOffset(({316,372,428})[j],y)
                    item.Visible=top>1
                end
                b.Size=UDim2.fromOffset(top>1 and 312 or 480,88)
                row.shown.Text="Threat\n"..level.."\nof "..top
                row.shown.TextSize=13
                row.minus.BackgroundTransparency=level>1 and 0 or .6
                row.plus.BackgroundTransparency=level<top and 0 or .6
            end
            shut.Position=UDim2.fromOffset(0,298+rise)
            selectZone.Size=UDim2.fromOffset(480,350+rise)
        end
        local kind=game:GetService("UserInputService").PreferredInput
        local key=if kind==Enum.PreferredInput.KeyboardAndMouse then "[V] " elseif kind==Enum.PreferredInput.Gamepad then "(D-pad up) " else ""
        deploy.Text=key.."Attack zones"
        -- On a phone the button gives way to the crater of the volcano, just left of it.
        local wide=if kind==Enum.PreferredInput.Touch and gui.AbsoluteSize.Y<390 then 150 else 234
        launch.Size=UDim2.fromOffset(wide,48)
        deploy.Size=launch.Size
        controls.Text=if kind==Enum.PreferredInput.Gamepad then "Left stick  Move    •    Right stick  Look    •    R2  X  Y  Attack"
            elseif kind==Enum.PreferredInput.Touch then "Left side  Move    •    Drag right side  Look"
            else "WASD   Move    •    Hold right mouse to aim    •    Scroll to zoom"
        top.Visible=s~=nil
        actions.Visible=s~=nil
        bottom.Visible=s~=nil
        if not s then aim.Visible=false target.Visible=false return end
        sight(s)
        local n=#s.zone.Sites
        status.Text=("%d / %d HP   •   %d / %d destroyed\nThreat %d   •   %s"):format(s.hp,s.maxHP,s.dead,n,s.threat,s.zone.Levels[s.level][2])
        bar.Size=UDim2.fromOffset(316*s.hp/s.maxHP,7)
        bar.BackgroundColor3=Color3.fromHex(s.hp<s.maxHP*.3 and Art.Danger:ToHex() or aqua)
        hit.Visible=time()<(s.untilTime or 0)
        hit.Text=s.feedback or ""
        warning.Text=s.warning or (time()<(s.alertUntil or 0) and s.alert) or (s.hp<s.maxHP*.3 and "HEALTH CRITICAL") or ""
        warning.Visible=warning.Text~=""
        leave.Text=s.extract and ("Extracting %.1fs • move cancels"):format(s.extract) or s.attack and "Recovering…" or (key.."Extract • stay safe %.1fs"):format(s.zone.Extract)
        local bonus=0
        local parts={}
        local salvage=S.bonus("Salvage",value("ResearchSalvage") or 0)
        for _,k in F.Cargo do
            local amount=s.bag[k] or 0
            table.insert(parts,F.Resources[k].Short.." "..amount)
            local extra=D.bonus(k,amount,s.level,s.zone.Levels)
            bonus+=extra+math.floor((amount+extra)*(T.value(s.threat,k)*salvage-1)+.5)
        end
        loot.Text=table.concat(parts,"   ")..("\nSafe • extract for +%d"):format(bonus)
        notice.Visible=s.notice~=nil or s.dead==n
        notice.Text=s.notice or "Zone cleared • extract for bonus"
        for i,b in buttons do
            local t=(s.cool[i] or 0)-workspace:GetServerTimeNow()
            b.BackgroundTransparency=t>0 and .37 or 0
            b.Text=("[%d] %s\n%s"):format(i,C.Attacks[i].Name,t>0 and ("%.1fs"):format(t) or ({"Claw","Area slam","Lightning"})[i])
        end
    end,choose,back
end

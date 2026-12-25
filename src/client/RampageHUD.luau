local D=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig)
local F=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local player=game.Players.LocalPlayer
local Art=require(game.ReplicatedStorage.FeedYourKaijuShared.ArtTokens).Color
local navy=Art.Ink:ToHex()
local aqua=Art.Charge:ToHex()
local yellow=Art.Build:ToHex()
local cash=Art.Safe:ToHex()
local shared=game.ReplicatedStorage.FeedYourKaijuShared
local L=require(shared.Lineage)
local T=require(shared.Threat)
local S=require(shared.Research)
local Arena=require(shared.AttackWorlds.Arena)
local Army=require(script.Parent.Army)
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
    local ROW=92 -- one zone in the list, with the space under it
    -- What a place is good for, in the colours of the elements.
    local function finds(z)
        local list={}
        for _,k in F.Elements do
            if not z.Main or z.Main==k then table.insert(list,('<font color="#%s">%s</font>'):format(F.Resources[k].Color,F.Resources[k].Name:upper())) end
        end
        return (z.Main and "Mostly " or "")..table.concat(list,"  ")
    end
    local P=require(game.ReplicatedStorage.FeedYourKaijuShared.Progression)
    local results
    local Navigation=game:GetService("GuiService")
    local function gamepad() return game:GetService("UserInputService").PreferredInput==Enum.PreferredInput.Gamepad end
    -- A controller needs a selected button as soon as a screen opens.
    local function focus(button) Navigation.SelectedObject=gamepad() and button or nil end
    local choices,edges={},{}
    local selectZone=panel(.5,.5,480,376,0,0,modal)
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
    -- The zones, in the order in which they open. A phone shows two and a bit, so you see that it goes on.
    local list=Instance.new("ScrollingFrame")
    list.Name="Zones"
    list.BackgroundTransparency,list.BorderSizePixel=1,0
    list.ScrollBarThickness,list.ScrollBarImageColor3=6,Art.Charge
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    list.CanvasSize=UDim2.fromOffset(0,#Z.Order*ROW-4)
    list.Selectable=false
    list.Parent=selectZone
    local function isOpen(k)
        return Z.open(k,power>=P.TownPower,function(key) return value("Threat"..key) or 1 end)
    end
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
        if not selectZone.Visible then focus() return end
        -- The newest place this player can go to is in the picture at once.
        power=value("Power") or 0
        local newest=1
        for i,k in Z.Order do if isOpen(k) then newest=i end end
        list.CanvasPosition=Vector2.new(0,math.max(0,(newest-2)*ROW))
        focus(choices[Z.Order[newest]])
    end
    -- The console at the Deployment Gate opens the same screen.
    local open=Instance.new("BindableEvent")
    open.Name="Choose"
    open.Parent=gui
    open.Event:Connect(function() choose() end)
    local steps={}
    for i,k in Z.Order do
        local rowY=(i-1)*ROW
        choices[k]=box(list,"",0,rowY,300,88,i%2==1 and aqua or yellow,function()
            local entry=pick()
            if entry and isOpen(k) and Roster.rest(entry.id)<=0 then
                selectZone.Visible=false
                focus()
                send("Deploy",k,{threat=levels[k] or 1,fighter=entry.id})
            end
        end)
        choices[k].TextSize=15
        choices[k].RichText=true
        local edge=Instance.new("UIStroke")
        edge.ApplyStrokeMode,edge.Thickness,edge.Color=Enum.ApplyStrokeMode.Border,3,Art.Build
        edge.Parent=choices[k]
        edges[k]=edge
        -- The threat level of this zone, up to the highest one opened.
        local function step(by)
            levels[k]=math.clamp((levels[k] or 1)+by,1,value("Threat"..k) or 1)
        end
        local minus=box(list,"-",304,rowY,52,88,"EAF4FF",function() step(-1) end)
        local shown=box(list,"",360,rowY,52,88,"FFFFFF")
        local plus=box(list,"+",416,rowY,52,88,"EAF4FF",function() step(1) end)
        minus.TextSize,plus.TextSize=24,24
        steps[k]={minus=minus,plus=plus,shown=shown}
    end
    local shut=box(selectZone,"Close",0,324,480,52,"EAF4FF",function() choose() end)
    local launch=panel(.5,0,234,48,0,9)
    local deploy=box(launch,"",0,0,234,48,yellow,function() choose() end)
    local top=panel(0,0,316,100,12,10)
    local status=box(top,"",0,0,316,52,aqua)
    local bar=box(top,"",0,52,1,7,yellow)
    local hit=box(top,"",0,66,270,34,yellow)
    local actions=panel(1,0,314,44,-12,10)
    local leave=box(actions,"",0,0,314,60,yellow,function() send("Return") end)
    local loot=box(actions,"",0,65,314,53,aqua)
    loot.RichText=true
    local notice=box(actions,"",0,123,314,50,yellow)
    notice.TextSize=14
    local warning=box(top,"",0,105,270,34,"FFFFFF")
    warning.BackgroundColor3=Color3.fromHex("B32638")
    results=panel(.5,.5,452,340,0,0,modal)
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
    -- What came home, large enough to read without words: dollars on top, then one block per material.
    local summary=box(results,"",0,0,452,74,aqua)
    local earned=box(results,"",0,78,452,64,cash)
    earned.TextSize=34
    earned.Font=Enum.Font.GothamBlack
    local rows={}
    for i,k in F.Cargo do
        local b=box(results,"",(i-1)*114,146,110,96,F.Resources[k].Color)
        b.TextSize=18
        b.RichText=true
        rows[k]=b
    end
    local advice=box(results,"",0,246,452,28,"FFFFFF")
    advice.TextSize=14
    local done=box(results,"Go home",0,278,452,62,yellow,function() results.Visible=false focus() end)
    done.TextSize=22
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
        local px,pz=s.pos.X,s.pos.Z
        local far=def.Range*s.form.Reach
        for i,site in s.sites do
            if site.hp<=0 or (site.x-px)^2+(site.z-pz)^2>(site.reach+far)^2 then continue end
            local x,z=Arena.nearest(site,px,pz)
            local closest=Vector3.new(x-px,0,z-pz)
            local forward=closest:Dot(dir)
            local side=(closest-dir*forward).Magnitude
            if closest.Magnitude<=far and forward>=-.01 and side<=def.Width*s.form.Reach and closest.Magnitude+side<score then
                best,score=i,closest.Magnitude+side
            end
        end
        local site=best and s.sites[best]
        local thing=site and site.build and site.build.Object
        if s.outline.Adornee~=thing then s.outline.Adornee=thing end
        s.outline.Enabled=thing~=nil
        local pos=C.Origin+s.pos+dir*far
        if site then
            -- Over its roof, but never above the picture: a tower is marked at the height of the eyes of the Kaiju.
            local x,z=Arena.nearest(site,px,pz)
            pos=if site.height<s.form.Height*.8 then site.foot+Vector3.new(0,site.height+.6,0)
                else Vector3.new(C.Origin.X+x,site.foot.Y+s.form.Height*.8,C.Origin.Z+z)
            target.Text=site.class.."  "..site.hp.." HP"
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
                elseif result.guardian then Army.title(result.zone,"Guardian").." defeated"..(result.reason=="Extracted" and "" or ". Extract next time to win")
                elseif result.reason=="Extracted" then "Safe at home. Beat the Guardian to open the next threat" else "Loot is safe. Extract in time for the bonus"
            summary.Text=("%s   •   Threat %d   •   %d destroyed\n%s"):format(Z.ById[result.zone].Name,result.threat or 1,result.dead,news)
            earned.Text="+ "..F.money(result.cash+result.extraCash)
            local best
            for _,k in F.Cargo do
                local n=result.total[k]
                rows[k].Text=('%s\n<font size="32">+%d</font>'):format(F.Resources[k].Name:upper(),n)
                rows[k].TextTransparency=n>0 and 0 or .6
                if F.element(k) and n>0 and (not best or n>result.total[best]) then best=k end
            end
            -- An evolved Kaiju charges best with its own element.
            local own=plot:GetAttribute("Stage")==4 and L.Strain[L.read(plot:GetAttribute("Look")) or "Tide"].Element
            if own and result.total[own]>0 then best=own end
            advice.Text=if best then "Charge it with "..F.Resources[best].Name.." at the station" else "Break bigger buildings to find elements"
            advice.TextColor3=best and Color3.fromHex(F.Resources[best].Color) or Art.Paper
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
        launch.Visible=not s and ((plot:GetAttribute("Stage") or 0)>=3 or (value("Titans") or "[]")~="[]")
        launch.Visible=launch.Visible and not player:GetAttribute("Deployed") and not results.Visible and not selectZone.Visible and not reading()
        -- On a phone this button would cover the head of the Kaiju that is charging.
        local home=player.PlayerGui:FindFirstChild("Research")
        if home and home:GetAttribute("Pad")=="Charge" and gui.AbsoluteSize.Y<500 then launch.Visible=false end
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
                (power<P.TownPower) and Z.ById.Town.Name.." opens at power "..P.TownPower or L.Strain[strain].Id..":  "..L.Strain[strain].Trait)
            local rest=Roster.rest(entry.id)
            who.Text=many and Roster.marks(entry).."  "..entry.name..(entry.id=="Current" and "" or "  ×"..entry.copies)..(rest>0 and "\nRests "..Roster.clock(rest) or "") or ""
            -- Without Titans the rows move up into the free space.
            local rise=many and 0 or -56
            local tall=math.clamp(room.Y-8-168-rise,206,#Z.Order*ROW-4)
            list.Position,list.Size=UDim2.fromOffset(0,112+rise),UDim2.fromOffset(480,tall)
            for i,k in Z.Order do
                local z,b=Z.ById[k],choices[k]
                levels[k]=levels[k] or Roster.advice(k,stats.Score)
                local level,top=levels[k],value("Threat"..k) or 1
                local rules=T.rules(level,k)
                local unlocked=isOpen(k)
                local open=unlocked and rest<=0
                b.BackgroundTransparency=(open or not unlocked) and 0 or .23
                b.Text=if not unlocked then ("%s   •   Locked\n%s\n%s"):format(z.Name,z.Description,
                    (not z.After or isOpen(z.After)) and (z.After and "Beat the Guardian of "..Z.ById[z.After].Name or "Reach power "..P.TownPower) or "Opens after "..Z.ById[z.After].Name)
                    else ('<font size="20">%s   •   %s</font>\n%s\n%s\n%s%s   •   loot ×%.4g'):format(z.Name,open and "GO!" or "Rests "..Roster.clock(rest),finds(z),
                    rules.Twist and rules.Twist.Name..": "..rules.Twist.Text or z.Description,T.feel(k,level,stats.Score),
                    rules.Twist and rules.Twist.Prize and "   •   +50% "..F.Resources[rules.Twist.Prize].Short or "",rules.Loot)
                local row=steps[k]
                -- The scroll bar only takes its room when there is one.
                local wide=tall<#Z.Order*ROW-4 and 468 or 480
                for j,item in {row.minus,row.shown,row.plus} do
                    item.Visible=unlocked and top>1
                    item.Position=UDim2.fromOffset(wide-(4-j)*56+4,item.Position.Y.Offset)
                end
                b.Size=UDim2.fromOffset(unlocked and top>1 and wide-168 or wide,88)
                -- Dark, so the colours of the elements can be read. The edge says which places are open.
                b.BackgroundColor3=if unlocked then Art.Ocean else Art.Ink
                b.TextColor3=if unlocked then Art.Paper else Art.Shelf
                edges[k].Enabled=open
                row.shown.Text="Threat\n"..level.."\nof "..top
                row.shown.TextSize=13
                row.minus.BackgroundTransparency=level>1 and 0 or .6
                row.plus.BackgroundTransparency=level<top and 0 or .6
            end
            shut.Position=UDim2.fromOffset(0,116+rise+tall)
            selectZone.Size=UDim2.fromOffset(480,168+rise+tall)
        end
        local kind=game:GetService("UserInputService").PreferredInput
        local key=if kind==Enum.PreferredInput.KeyboardAndMouse then "[V] " elseif kind==Enum.PreferredInput.Gamepad then "(D-pad up) " else ""
        -- Everybody asleep: the button counts down to the first one that can go.
        local least
        for _,entry in launch.Visible and Roster.list() or {} do least=math.min(least or math.huge,Roster.rest(entry.id)) end
        local asleep=least~=nil and least>0
        deploy.Text=if asleep then "Resting  "..Roster.clock(least) else key.."Attack a city"
        deploy.BackgroundTransparency=asleep and .4 or 0
        -- On a phone the button gives way to the crater of the volcano, just left of it.
        local wide=if kind==Enum.PreferredInput.Touch and gui.AbsoluteSize.Y<390 then 150 else 234
        launch.Size=UDim2.fromOffset(wide,48)
        deploy.Size=launch.Size
        controls.Text=if kind==Enum.PreferredInput.Gamepad then "Left stick  Move    •    Right stick  Look    •    R2  X  Y  Attack"
            elseif kind==Enum.PreferredInput.Touch then "Left side  Move    •    Drag right side  Look"
            else "WASD   Move    •    Hold right mouse to aim    •    Scroll to zoom"
        -- The first look at a place has the screen for itself.
        local playing=s~=nil and not s.film
        top.Visible=playing
        actions.Visible=playing
        bottom.Visible=playing
        if not playing then aim.Visible=false target.Visible=false return end
        sight(s)
        local n=#s.sites
        status.Text=("%d / %d HP   •   %d destroyed\nThreat %d   •   %s"):format(s.hp,s.maxHP,s.dead,s.threat,s.zone.Levels[s.level][2])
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
            table.insert(parts,('<font color="#%s">%s %d</font>'):format(F.Resources[k].Color,F.Resources[k].Short,amount))
            local extra=D.bonus(k,amount,s.level,s.zone.Levels)
            bonus+=extra+math.floor((amount+extra)*(T.value(s.threat,k,s.key)*(if F.element(k) then 1 else salvage)-1)+.5)
        end
        -- The dollars of the last second stand beside the total, so every building that falls pays visibly.
        local gain=time()<(s.gainUntil or 0) and s.gain or 0
        loot.Text=('<font color="#%s" size="21">%s%s</font>   %s\n%s'):format(cash,F.money(s.cash or 0),gain>0 and "  +"..gain or "",bonus>0 and "extract for +"..bonus or "safe",table.concat(parts,"   "))
        notice.Visible=s.notice~=nil or s.dead==n
        notice.Text=s.notice or "Zone cleared • extract for bonus"
        for i,b in buttons do
            local t=(s.cool[i] or 0)-workspace:GetServerTimeNow()
            b.BackgroundTransparency=t>0 and .37 or 0
            b.Text=("%s%s\n%s"):format(if kind==Enum.PreferredInput.KeyboardAndMouse then "["..i.."] " elseif kind==Enum.PreferredInput.Gamepad then ({"(R2) ","(X) ","(Y) "})[i] else "",C.Attacks[i].Name,t>0 and ("%.1fs"):format(t) or ({"Claw","Area slam","Lightning"})[i])
        end
    end,choose,back
end

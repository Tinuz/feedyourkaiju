local D=require(game.ReplicatedStorage.FeedYourKaijuShared.DefenseConfig)
local F=require(game.ReplicatedStorage.FeedYourKaijuShared.FeedingConfig)
local C=require(game.ReplicatedStorage.FeedYourKaijuShared.RampageConfig)
local player=game.Players.LocalPlayer
local navy="152B48"
local aqua="53FBDD"
local yellow="FFCF56"
return function(send,plot)
    local gui=Instance.new("ScreenGui")
    gui.Name="RampageUI"
    gui.DisplayOrder=5
    gui.ResetOnSpawn=false
    gui.Parent=player.PlayerGui
    local function panel(x,y,w,h,dx,dy)
        local f=Instance.new("Frame")
        f.AnchorPoint=Vector2.new(x,y)
        f.Position=UDim2.new(x,dx,y,dy)
        f.Size=UDim2.fromOffset(w,h)
        f.BackgroundTransparency=1
        f.Parent=gui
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
    local selectZone=panel(.5,.5,480,338,0,0)
    selectZone.Visible=false
    local heading=box(selectZone,"",0,0,480,56,aqua)
    local function choose()
        if plot:GetAttribute("OwnerId")~=player.UserId or player:GetAttribute("Deployed") then return end
        results.Visible=false
        selectZone.Visible=not selectZone.Visible
    end
    local choices={}
    for i,k in {"Village","Town"} do
        choices[k]=box(selectZone,"",0,60+(i-1)*90,480,85,i==1 and aqua or yellow,function()
            local stage=plot:GetAttribute("Stage")
            if stage>=3 and P.stats(plot:GetAttribute("XP"),stage).Category>=Z[k].Category then
                selectZone.Visible=false
                send("Deploy",k)
            end
        end)
    end
    box(selectZone,"CAT III • Industrial District   /   Future zone",0,241,480,38,"AFC5DF")
    box(selectZone,"Close",0,284,480,42,"EAF4FF",choose)
    local launch=panel(.5,0,234,86,0,9)
    local deploy=box(launch,"",0,0,234,40,yellow,choose)
    local top=panel(0,0,316,100,12,10)
    local status=box(top,"",0,0,316,52,aqua)
    local bar=box(top,"",0,52,1,7,yellow)
    local hit=box(top,"",0,66,270,34,yellow)
    local actions=panel(1,0,314,44,-12,10)
    local leave=box(actions,"",0,0,314,40,yellow,function() send("Return") end)
    local loot=box(actions,"",0,45,314,53,aqua)
    local notice=box(actions,"",0,103,314,50,yellow)
    notice.TextSize=14
    local warning=box(top,"",0,105,270,34,"FFFFFF")
    warning.BackgroundColor3=Color3.fromHex("B32638")
    results=panel(.5,.5,452,316,0,0)
    results.Visible=false
    local shade=Instance.new("Frame")
    shade.BackgroundColor3=Color3.fromHex("091931")
    shade.BackgroundTransparency=.35
    shade.Size=UDim2.fromScale(1,1)
    shade.ZIndex=0
    shade.Visible=false
    shade.Parent=gui
    local summary=box(results,"",0,0,452,88,aqua)
    local rows={}
    for i,k in F.Cargo do rows[k]=box(results,"",0,90+(i-1)*44,452,43,F.Resources[k].Color) end
    box(results,"Upgrade on blue • Field or Processor      [Close]",0,268,452,44,yellow,function() results.Visible=false end)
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
            summary.Text=("%s   •   Threat %d   •   %d destroyed   •   %d kills\n%s\nSecured  +  bonus  =  transferred"):format(result.reason,result.level,result.dead,result.kills,result.guardian and "Guardian MK-I defeated" or "Voltide safe")
            for _,k in F.Cargo do
                rows[k].Text=("%s   %d + %d = %d\nUpgrade • %s"):format(F.Resources[k].Name,result.base[k] or 0,result.extra[k],result.total[k],F.Resources[k].Use)
            end
        elseif s then results.Visible=false selectZone.Visible=false end
        shade.Visible=results.Visible or selectZone.Visible
        local scale=math.min(1,gui.AbsoluteSize.X/865,gui.AbsoluteSize.Y/390)
        for _,p in {launch,top,actions,bottom,results,selectZone} do p.UIScale.Scale=scale end
        bottom.UIScale.Scale=math.min(1,gui.AbsoluteSize.X/535)
        launch.Visible=not s and plot:GetAttribute("OwnerId")==player.UserId and not plot:GetAttribute("Busy")
        launch.Visible=launch.Visible and not results.Visible and not selectZone.Visible
        if selectZone.Visible then
            local stage=plot:GetAttribute("Stage")
            local stats=P.stats(plot:GetAttribute("XP"),stage)
            heading.Text=("VOLTIDE • %s • Lv %d • CAT %s\nPower %d   /   Town at %d"):format(F.Forms[stage].Label,stats.Level,stats.Category==1 and "I" or "II",stats.Score,P.TownPower)
            for k,b in choices do
                local z=Z[k]
                local rewards={}
                for _,item in F.Cargo do
                    for _,rule in z.Loot do
                        if rule[1]==item then table.insert(rewards,F.Resources[item].Short) break end
                    end
                end
                local open=stage>=3 and stats.Category>=z.Category and not plot:GetAttribute("Busy")
                b.BackgroundTransparency=open and 0 or .23
                b.Text=("%s   •   CAT %s   •   %s\n%s\n%s"):format(z.Name,z.Category==1 and "I" or "II",open and "DEPLOY" or stage<3 and "Need Adult" or plot:GetAttribute("Busy") and "Feeding…" or "Locked",z.Description,table.concat(rewards,"   /   "))
            end
        end
        deploy.Text=(plot:GetAttribute("Stage") or 0)>=3 and "[V] Attack zones" or ("Deploy at Adult • "..F.Forms[3].From.." XP")
        top.Visible=s~=nil
        actions.Visible=s~=nil
        bottom.Visible=s~=nil
        if not s then aim.Visible=false target.Visible=false return end
        sight(s)
        local n=#s.zone.Sites
        status.Text=("%d / %d HP   •   %d / %d destroyed\nResponse %d   %s"):format(s.hp,s.maxHP,s.dead,n,s.level,s.zone.Levels[s.level][2])
        bar.Size=UDim2.fromOffset(316*s.hp/s.maxHP,7)
        bar.BackgroundColor3=Color3.fromHex(s.hp<s.maxHP*.3 and "FF4444" or aqua)
        hit.Visible=time()<(s.untilTime or 0)
        hit.Text=s.feedback or ""
        warning.Text=s.warning or (time()<(s.alertUntil or 0) and s.alert) or (s.hp<s.maxHP*.3 and "HEALTH CRITICAL") or ""
        warning.Visible=warning.Text~=""
        leave.Text=s.extract and ("Extracting %.1fs • move cancels"):format(s.extract) or s.attack and "Recovering…" or ("[V] Extract • stay safe %.1fs"):format(s.zone.Extract)
        local bonus=0
        local parts={}
        local mult=s.zone.Levels[s.level][3]
        for _,k in F.Cargo do
            local amount=s.bag[k] or 0
            table.insert(parts,F.Resources[k].Short.." "..amount)
            bonus+=D.bonus(k,amount,s.level,s.zone.Levels)
        end
        loot.Text=table.concat(parts,"   ")..("\nSafe • extract +%d (Alloy ×%.2f)"):format(bonus,mult)
        notice.Visible=s.notice~=nil or s.dead==n
        notice.Text=s.notice or "Zone cleared • extract for bonus"
        for i,b in buttons do
            local t=(s.cool[i] or 0)-workspace:GetServerTimeNow()
            b.BackgroundTransparency=t>0 and .37 or 0
            b.Text=("[%d] %s\n%s"):format(i,C.Attacks[i].Name,t>0 and ("%.1fs"):format(t) or ({"Claw","Area slam","Lightning"})[i])
        end
    end,choose
end

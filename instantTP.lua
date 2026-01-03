local Players=game:GetService("Players")
local ProximityPromptService=game:GetService("ProximityPromptService")
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local savedCFrame=nil
local tpEnabled=false
local godModeEnabled=false

for _,v in pairs(getconnections(player.Idled)) do v:Disable() end
pcall(function()
    local mt=getrawmetatable(game)
    setreadonly(mt,false)
    local old=mt.__namecall
    mt.__namecall=newcclosure(function(self,...)
        local method=getnamecallmethod()
        if method:lower():find("kick") then return nil end
        return old(self,...)
    end)
end)

local gui=Instance.new("ScreenGui")
gui.Name="InstaStealHUD"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")

local frame=Instance.new("Frame")
frame.Size=UDim2.new(0,280,0,200)
frame.Position=UDim2.new(0.5,-140,0.5,-100)
frame.BackgroundColor3=Color3.fromRGB(45,45,45)
frame.BorderSizePixel=0
frame.Parent=gui
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,14)
local stroke=Instance.new("UIStroke")
stroke.Color=Color3.fromRGB(120,120,120)
stroke.Thickness=2
stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
stroke.Parent=frame

local shadow=Instance.new("ImageLabel")
shadow.Image="rbxassetid://1316045217"
shadow.ImageTransparency=0.8
shadow.Size=UDim2.new(1,24,1,24)
shadow.Position=UDim2.new(0,-12,0,-12)
shadow.BackgroundTransparency=1
shadow.ZIndex=0
shadow.Parent=frame
frame.ZIndex=1

local header=Instance.new("TextLabel")
header.Size=UDim2.new(1,-20,0,28)
header.Position=UDim2.new(0,10,0,8)
header.BackgroundTransparency=1
header.Text="Instant Steal (Full)"
header.Font=Enum.Font.GothamBold
header.TextSize=16
header.TextColor3=Color3.fromRGB(255,255,255)
header.Parent=frame

local function createButton(text,y)
	local btn=Instance.new("TextButton")
	btn.Size=UDim2.new(1,-30,0,38)
	btn.Position=UDim2.new(0,15,0,y)
	btn.Text=text
	btn.Font=Enum.Font.GothamMedium
	btn.TextSize=14
	btn.TextColor3=Color3.fromRGB(255,255,255)
	btn.BackgroundColor3=Color3.fromRGB(70,70,70)
	btn.BorderSizePixel=0
	btn.Parent=frame
	Instance.new("UICorner",btn).CornerRadius=UDim.new(0,10)
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3=Color3.fromRGB(90,90,90)
	end)
	btn.MouseLeave:Connect(function()
		if not (btn==tpBtn and tpEnabled) then
			btn.BackgroundColor3=Color3.fromRGB(70,70,70)
		end
	end)
	return btn
end

local setBtn=createButton("Set Checkpoint",45)
local tpBtn=createButton("TP: OFF",90)

local info=Instance.new("TextLabel")
info.Size=UDim2.new(1,-20,0,20)
info.Position=UDim2.new(0,10,1,-24)
info.BackgroundTransparency=1
info.Text="Auto spawn TP active"
info.Font=Enum.Font.GothamMedium
info.TextSize=12
info.TextColor3=Color3.fromRGB(80,80,80)
info.Parent=frame

local function activateGodMode()
	local char=player.Character
	if not char then return end
	local humanoid=char:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	humanoid.BreakJointsOnDeath=false
	RunService.Heartbeat:Connect(function()
		if humanoid and humanoid.Health<humanoid.MaxHealth then
			humanoid.Health=humanoid.MaxHealth
		end
	end)
end

if player.Character then activateGodMode() end
player.CharacterAdded:Connect(function() task.wait(0.5) activateGodMode() end)

setBtn.MouseButton1Click:Connect(function()
	local char=player.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		savedCFrame=char.HumanoidRootPart.CFrame
	end
end)

tpBtn.MouseButton1Click:Connect(function()
	tpEnabled=not tpEnabled
	tpBtn.Text=tpEnabled and "TP: ON" or "TP: OFF"
	tpBtn.BackgroundColor3=tpEnabled and Color3.fromRGB(0,170,255) or Color3.fromRGB(70,70,70)
end)

ProximityPromptService.PromptButtonHoldEnded:Connect(function(prompt,who)
	if who~=player then return end
	if not tpEnabled then return end
	if not savedCFrame then
		local char=player.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			savedCFrame=char.HumanoidRootPart.CFrame
		end
	end
	if prompt.Name=="Steal" or prompt.ActionText=="Steal" then
		local char=player.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			char.HumanoidRootPart.CFrame=savedCFrame
		end
	end
end)

local dragging=false
local dragStart
local startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
		dragging=true
		dragStart=input.Position
		startPos=frame.Position
	end
end)

frame.InputEnded:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
		dragging=false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
		local delta=input.Position-dragStart
		frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
	end
end)

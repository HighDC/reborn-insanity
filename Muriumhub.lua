-- Murim Cultivation Auto Q Berries + Fly + Speed (Load this via HttpGet)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Murim Auto Hub", "DarkTheme")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")

-- Vars
local flying = false
local flySpeed = 50
getgenv().AutoCollectBerries = false

local MainTab = Window:NewTab("Main Features")
local MainSection = MainTab:NewSection("Auto Pickup & More")

-- WalkSpeed Slider
local SpeedSlider = MainSection:NewSlider("WalkSpeed", "Increase speed (ground/fly)", 500, 16, function(s)
    humanoid.WalkSpeed = s
end)

-- Fly Toggle (WASD + Space/Shift)
local FlyToggle = MainSection:NewToggle("Fly", "Fly anywhere", function(state)
    flying = state
    if state then
        local bv = Instance.new("BodyVelocity", hrp)
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Velocity = Vector3.new(0,0,0)
        repeat
            local cam = workspace.CurrentCamera
            local vel = (cam.CFrame.LookVector * (UserInputService:IsKeyDown(Enum.KeyCode.W) and flySpeed or 0)) +
                        (cam.CFrame.RightVector * (UserInputService:IsKeyDown(Enum.KeyCode.D) and flySpeed or 0)) +
                        (cam.CFrame.RightVector * (UserInputService:IsKeyDown(Enum.KeyCode.A) and -flySpeed or 0)) +
                        (Vector3.new(0,1,0) * (UserInputService:IsKeyDown(Enum.KeyCode.Space) and flySpeed or 0)) +
                        (Vector3.new(0,-1,0) * (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and flySpeed or 0))
            bv.Velocity = vel
            RunService.Heartbeat:Wait()
        until not flying
        bv:Destroy()
    end
end)

local FlySlider = MainSection:NewSlider("Fly Speed", "Adjust fly speed", 100, 16, function(s)
    flySpeed = s
end)

-- Auto Pickup Toggle (Flies to nearest Q Berries & picks)
local AutoBerryToggle = MainSection:NewToggle("Auto Pickup Q Berries", "Auto fly + collect all nearby", function(state)
    getgenv().AutoCollectBerries = state
    spawn(function()
        while getgenv().AutoCollectBerries do
            pcall(function()
                local prompts = {}
                for _, obj in pairs(workspace:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") and obj.Enabled then
                        local parent = obj.Parent
                        local isBerry = false
                        for _, guiChild in pairs(parent:GetDescendants()) do
                            if guiChild:IsA("TextLabel") and (guiChild.Text:lower():find("qberr") or guiChild.Text:lower():find("berry") or guiChild.Text:lower():find("qi")) then
                                isBerry = true
                                break
                            end
                        end
                        if isBerry then
                            table.insert(prompts, obj)
                        end
                    end
                end
                
                if #prompts == 0 then
                    wait(1)
                    return
                end
                
                table.sort(prompts, function(a, b)
                    return (a.Parent.Position - hrp.Position).Magnitude < (b.Parent.Position - hrp.Position).Magnitude
                end)
                
                local targetPrompt = prompts[1]
                local targetPos = targetPrompt.Parent.Position + Vector3.new(0, 5, 0)
                
                -- Smooth fly to target
                for i = 1, 50 do
                    hrp.CFrame = hrp.CFrame:Lerp(CFrame.new(targetPos + Vector3.new(math.random(-2,2), 0, math.random(-2,2))), i/50)
                    wait(0.05)
                end
                
                -- Pickup
                spawn(function()
                    targetPrompt:InputHoldBegin()
                    wait(targetPrompt.HoldDuration or 0)
                    targetPrompt:InputHoldEnd()
                end)
                
                wait(0.5)  -- Small cooldown
            end)
            wait(0.2)
        end
    end)
end)

-- Loaded Notify
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Hub Loaded",
    Text = "Auto Pickup + Fly + Speed Ready! Toggle what you need.",
    Duration = 5
})

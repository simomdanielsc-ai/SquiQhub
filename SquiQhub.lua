local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

if getgenv().ZU_Cleanup then pcall(getgenv().ZU_Cleanup) end
local conns, tags = {}, {}

local function isZombie(m)
    return m:IsA("Model")
        and m:FindFirstChildOfClass("Humanoid")
        and not Players:GetPlayerFromCharacter(m)
end

local function addESP(m)
    if tags[m] or not isZombie(m) then return end
    local h = Instance.new("Highlight")
    h.FillColor = Color3.fromRGB(255, 60, 60)
    h.FillTransparency = 0.5
    h.OutlineColor = Color3.new(1, 1, 1)
    h.Adornee = m
    h.Parent = m
    tags[m] = h
end

for _, v in ipairs(workspace:GetDescendants()) do
    addESP(v)
end
table.insert(conns, workspace.DescendantAdded:Connect(function(v)
    task.wait(0.2)
    addESP(v)
end))

-- pulo infinito
table.insert(conns, UIS.JumpRequest:Connect(function()
    local c = lp.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

-- limpa ESP de zumbis mortos
table.insert(conns, RunService.Heartbeat:Connect(function()
    for m, h in pairs(tags) do
        if not m.Parent then
            h:Destroy()
            tags[m] = nil
        end
    end
end))

getgenv().ZU_Cleanup = function()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for _, h in pairs(tags) do pcall(function() h:Destroy() end) end
end

--[[
    SIMPLE ZOMBIE RUSH - PASTI JALAN
    Cara: /zombie NamaTarget Jumlah
    Contoh: /zombie FadzNesiaa 10
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- Fungsi membuat zombie custom yang langsung menyerang
local function CreateZombie(targetChar, position)
    local zombie = Instance.new("Model")
    zombie.Name = "RushZombie"
    
    -- Body parts
    local torso = Instance.new("Part")
    torso.Size = Vector3.new(2, 2.5, 1.5)
    torso.BrickColor = BrickColor.new("Dark green")
    torso.Material = Enum.Material.SmoothPlastic
    torso.CanCollide = true
    torso.Parent = zombie
    
    local head = Instance.new("Part")
    head.Size = Vector3.new(1.2, 1.2, 1.2)
    head.BrickColor = BrickColor.new("Dark green")
    head.Parent = zombie
    local weld = Instance.new("Weld")
    weld.Part0 = torso
    weld.Part1 = head
    weld.C0 = CFrame.new(0, 1.2, 0)
    weld.Parent = head
    
    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Size = Vector3.new(1, 1, 1)
    root.Transparency = 1
    root.CanCollide = false
    root.Parent = zombie
    local rootWeld = Instance.new("Weld")
    rootWeld.Part0 = root
    rootWeld.Part1 = torso
    rootWeld.C0 = CFrame.new(0, 0, 0)
    rootWeld.Parent = root
    
    local hum = Instance.new("Humanoid")
    hum.MaxHealth = 50
    hum.Health = 50
    hum.WalkSpeed = 0
    hum.Parent = zombie
    
    zombie.Parent = Workspace
    torso.CFrame = CFrame.new(position)
    root.CFrame = torso.CFrame
    
    -- Pergerakan dan serangan
    local lastAttack = 0
    local moveConn
    moveConn = game:GetService("RunService").Heartbeat:Connect(function()
        if not zombie.Parent or not targetChar or not targetChar.Parent then
            if moveConn then moveConn:Disconnect() end
            if zombie then zombie:Destroy() end
            return
        end
        local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
        if not targetRoot then return end
        
        -- Teleport mendekati target (langsung loncat)
        local currentPos = root.Position
        local targetPos = targetRoot.Position
        local direction = (targetPos - currentPos).Unit
        local newPos = currentPos + direction * 8 -- geser 8 stud per frame
        root.CFrame = CFrame.new(newPos, targetPos)
        torso.CFrame = root.CFrame
        
        -- Serang jika dekat
        if (root.Position - targetRoot.Position).Magnitude < 4 and tick() - lastAttack >= 0.3 then
            lastAttack = tick()
            local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
            if targetHum then
                targetHum.Health = targetHum.Health - 30
                -- Efek darah
                local blood = Instance.new("Part")
                blood.Size = Vector3.new(0.4,0.4,0.4)
                blood.BrickColor = BrickColor.new("Really red")
                blood.CFrame = targetRoot.CFrame
                blood.Parent = Workspace
                game:GetService("Debris"):AddItem(blood, 0.3)
                
                -- Paksa mati jika health habis
                if targetHum.Health <= 0 then
                    -- Hancurkan tubuh target
                    for _, part in pairs(targetChar:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part:Destroy()
                        end
                    end
                    targetHum:Destroy()
                end
            end
        end
    end)
    
    return zombie
end

-- Command handler
LocalPlayer.Chatted:Connect(function(msg)
    if msg:sub(1, 8) == "/zombie " then
        local parts = {}
        for w in msg:gmatch("%S+") do
            table.insert(parts, w)
        end
        if #parts >= 2 then
            local targetName = parts[2]
            local jumlah = tonumber(parts[3]) or 5
            if jumlah > 20 then jumlah = 20 end
            
            local target = nil
            for _, p in pairs(Players:GetPlayers()) do
                if p.Name:lower() == targetName:lower() then
                    target = p
                    break
                end
            end
            if not target then
                LocalPlayer:Chat(" Player " .. targetName .. " tidak ditemukan", "All")
                return
            end
            if not target.Character then
                LocalPlayer:Chat(" Target tidak memiliki karakter", "All")
                return
            end
            
            local targetChar = target.Character
            local targetPos = targetChar:FindFirstChild("HumanoidRootPart").Position
            
            for i = 1, jumlah do
                local offset = Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))
                CreateZombie(targetChar, targetPos + offset)
                task.wait(0.1)
            end
            LocalPlayer:Chat(" " .. jumlah .. " zombie menyerang " .. target.Name, "All")
        end
    end
end)

-- Informasi awal
LocalPlayer:Chat(" [ZOMBIE RUSH] Aktif! Ketik /zombie Nama Jumlah", "All")
print("Contoh: /zombie FadzNesiaa 10")
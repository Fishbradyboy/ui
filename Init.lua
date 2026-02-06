--[[
    Obsidian Library - Main Entry Point
    Combines all modules and provides initialization
]]

-- Load core modules
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_REPO/ObsidianLib/main/Library.lua"))()
local Elements = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_REPO/ObsidianLib/main/Elements.lua"))()
local Pickers = loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_REPO/ObsidianLib/main/Pickers.lua"))()

-- Or for local development:
-- local Library = require(script.Library)
-- local Elements = require(script.Elements)
-- local Pickers = require(script.Pickers)

-- Integrate element methods into Library
for methodName, method in pairs(Elements) do
    if methodName ~= "AddElementMethods" then
        Library[methodName] = method
    end
end

-- Integrate picker methods
Library.CreateColorPicker = Pickers.CreateColorPicker
Library.CreateKeyPicker = Pickers.CreateKeyPicker

-- Add element methods to groupboxes
local originalAddGroupbox = function(tab, name, left)
    local groupbox = setmetatable({
        Tab = tab,
        Name = name,
        Elements = {},
    }, {__index = {}})
    
    local parent = left and tab.LeftSide or tab.RightSide
    
    local Utility = {}
    function Utility:Create(class, properties)
        local object = Instance.new(class)
        for property, value in pairs(properties) do
            if property ~= "Parent" then
                object[property] = value
            end
        end
        if properties.Parent then
            object.Parent = properties.Parent
        end
        return object
    end
    
    groupbox.Container = Utility:Create("Frame", {
        Name = name .. "Groupbox",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Library.Theme.Foreground,
        BorderSizePixel = 0,
        Parent = parent,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 6),
        Parent = groupbox.Container,
    })
    
    Utility:Create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = groupbox.Container,
    })
    
    groupbox.Title = Utility:Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = groupbox.Container,
    })
    
    groupbox.ElementsContainer = Utility:Create("Frame", {
        Name = "ElementsContainer",
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, 25),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = groupbox.Container,
    })
    
    Utility:Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = groupbox.ElementsContainer,
    })
    
    -- Add methods
    Elements.AddElementMethods(groupbox)
    
    table.insert(tab.GroupBoxes, groupbox)
    return groupbox
end

-- Config/Save Manager
local SaveManager = {
    Folder = "ObsidianUI",
    ConfigFolder = "ObsidianUI/Configs",
}

function SaveManager:SetFolder(folder)
    self.Folder = folder
    self.ConfigFolder = folder .. "/Configs"
    
    if not isfolder(self.Folder) then
        makefolder(self.Folder)
    end
    
    if not isfolder(self.ConfigFolder) then
        makefolder(self.ConfigFolder)
    end
end

function SaveManager:SaveConfig(name)
    local config = {}
    
    for flag, option in pairs(Library.Options) do
        if option.Value ~= nil then
            if typeof(option.Value) == "Color3" then
                config[flag] = {
                    R = option.Value.R,
                    G = option.Value.G,
                    B = option.Value.B,
                }
            elseif typeof(option.Value) == "table" then
                config[flag] = option.Value
            else
                config[flag] = option.Value
            end
        end
    end
    
    local success, err = pcall(function()
        writefile(self.ConfigFolder .. "/" .. name .. ".json", game:GetService("HttpService"):JSONEncode(config))
    end)
    
    if success then
        Library:Notify("Config saved: " .. name, 3)
    else
        Library:Notify("Failed to save config: " .. tostring(err), 5)
    end
end

function SaveManager:LoadConfig(name)
    local path = self.ConfigFolder .. "/" .. name .. ".json"
    
    if not isfile(path) then
        Library:Notify("Config not found: " .. name, 3)
        return
    end
    
    local success, result = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile(path))
    end)
    
    if not success then
        Library:Notify("Failed to load config: " .. tostring(result), 5)
        return
    end
    
    for flag, value in pairs(result) do
        local option = Library.Options[flag]
        
        if option then
            if typeof(value) == "table" and value.R and value.G and value.B then
                option:SetValue(Color3.new(value.R, value.G, value.B))
            else
                option:SetValue(value)
            end
        end
    end
    
    Library:Notify("Config loaded: " .. name, 3)
end

function SaveManager:DeleteConfig(name)
    local path = self.ConfigFolder .. "/" .. name .. ".json"
    
    if isfile(path) then
        delfile(path)
        Library:Notify("Config deleted: " .. name, 3)
    else
        Library:Notify("Config not found: " .. name, 3)
    end
end

function SaveManager:GetConfigs()
    if not isfolder(self.ConfigFolder) then
        return {}
    end
    
    local configs = {}
    for _, file in ipairs(listfiles(self.ConfigFolder)) do
        local name = file:gsub(self.ConfigFolder .. "/", ""):gsub(".json", "")
        table.insert(configs, name)
    end
    
    return configs
end

function SaveManager:LoadAutoloadConfig()
    local autoloadPath = self.Folder .. "/autoload.txt"
    
    if isfile(autoloadPath) then
        local configName = readfile(autoloadPath)
        self:LoadConfig(configName)
    end
end

function SaveManager:SetAutoloadConfig(name)
    writefile(self.Folder .. "/autoload.txt", name)
    Library:Notify("Autoload set to: " .. name, 3)
end

function SaveManager:BuildConfigSection(tab)
    local ConfigBox = tab:AddRightGroupbox('Configuration')
    
    local configName = ""
    
    ConfigBox:AddInput('ConfigName', {
        Default = '',
        Numeric = false,
        Finished = true,
        Text = 'Config Name',
        Tooltip = 'Name for your config',
        Placeholder = 'Enter config name...',
        Callback = function(value)
            configName = value
        end
    })
    
    ConfigBox:AddButton({
        Text = 'Save Config',
        Func = function()
            if configName ~= "" then
                self:SaveConfig(configName)
            else
                Library:Notify("Enter a config name first!", 3)
            end
        end
    })
    
    local configList = ConfigBox:AddDropdown('ConfigList', {
        Values = self:GetConfigs(),
        Default = 1,
        Multi = false,
        Text = 'Select Config',
        Tooltip = 'Choose a config to load',
    })
    
    ConfigBox:AddButton({
        Text = 'Load Config',
        Func = function()
            local selected = configList.Value
            if selected and selected ~= "Select" then
                self:LoadConfig(selected)
            else
                Library:Notify("Select a config first!", 3)
            end
        end
    })
    
    ConfigBox:AddButton({
        Text = 'Delete Config',
        Func = function()
            local selected = configList.Value
            if selected and selected ~= "Select" then
                self:DeleteConfig(selected)
                configList.Values = self:GetConfigs()
            else
                Library:Notify("Select a config first!", 3)
            end
        end,
        DoubleClick = true
    })
    
    ConfigBox:AddButton({
        Text = 'Refresh List',
        Func = function()
            configList.Values = self:GetConfigs()
            Library:Notify("Config list refreshed!", 2)
        end
    })
    
    ConfigBox:AddDivider()
    
    ConfigBox:AddToggle('AutoloadConfig', {
        Text = 'Auto-load on Start',
        Default = false,
        Tooltip = 'Automatically load selected config on startup',
        Callback = function(value)
            if value and configList.Value and configList.Value ~= "Select" then
                self:SetAutoloadConfig(configList.Value)
            end
        end
    })
end

-- Theme Manager
local ThemeManager = {
    Folder = "ObsidianUI",
    Library = nil,
}

function ThemeManager:SetLibrary(library)
    self.Library = library
end

function ThemeManager:SetFolder(folder)
    self.Folder = folder
end

function ThemeManager:ApplyTheme(theme)
    if not self.Library then return end
    
    for key, value in pairs(theme) do
        self.Library.Theme[key] = value
    end
end

function ThemeManager:ApplyToTab(tab)
    local ThemeBox = tab:AddLeftGroupbox('Themes')
    
    ThemeBox:AddLabel('UI Theme Settings')
    
    ThemeBox:AddDropdown('ThemePreset', {
        Values = {'Obsidian (Default)', 'Dark Blue', 'Cherry Red', 'Forest Green', 'Custom'},
        Default = 1,
        Multi = false,
        Text = 'Theme Preset',
        Callback = function(value)
            if value == 'Dark Blue' then
                self:ApplyTheme({
                    Accent = Color3.fromRGB(68, 138, 255),
                    AccentDark = Color3.fromRGB(48, 118, 235),
                    AccentLight = Color3.fromRGB(88, 158, 255),
                })
            elseif value == 'Cherry Red' then
                self:ApplyTheme({
                    Accent = Color3.fromRGB(255, 68, 98),
                    AccentDark = Color3.fromRGB(235, 48, 78),
                    AccentLight = Color3.fromRGB(255, 88, 118),
                })
            elseif value == 'Forest Green' then
                self:ApplyTheme({
                    Accent = Color3.fromRGB(68, 200, 88),
                    AccentDark = Color3.fromRGB(48, 180, 68),
                    AccentLight = Color3.fromRGB(88, 220, 108),
                })
            elseif value == 'Obsidian (Default)' then
                self:ApplyTheme({
                    Accent = Color3.fromRGB(138, 98, 228),
                    AccentDark = Color3.fromRGB(108, 68, 198),
                    AccentLight = Color3.fromRGB(168, 128, 255),
                })
            end
        end
    })
    
    ThemeBox:AddLabel('Custom Accent Color'):AddColorPicker('CustomAccent', {
        Default = Library.Theme.Accent,
        Title = 'Accent Color',
        Callback = function(value)
            Library.Theme.Accent = value
            Library.Theme.AccentDark = Color3.new(
                math.max(0, value.R - 0.1),
                math.max(0, value.G - 0.1),
                math.max(0, value.B - 0.1)
            )
            Library.Theme.AccentLight = Color3.new(
                math.min(1, value.R + 0.1),
                math.min(1, value.G + 0.1),
                math.min(1, value.B + 0.1)
            )
        end
    })
    
    ThemeBox:AddDivider()
    
    ThemeBox:AddToggle('ShowWatermark', {
        Text = 'Show Watermark',
        Default = true,
        Callback = function(value)
            Library:SetWatermarkVisibility(value)
        end
    })
end

-- Watermark
function Library:SetWatermark(text)
    if not self.Watermark then
        self.Watermark = Instance.new("ScreenGui", self.Services.CoreGui)
        self.Watermark.Name = "ObsidianWatermark"
        self.Watermark.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        self.Watermark.ResetOnSpawn = false
        
        local frame = Instance.new("Frame", self.Watermark)
        frame.Size = UDim2.new(0, 200, 0, 30)
        frame.Position = UDim2.new(0, 10, 0, 10)
        frame.BackgroundColor3 = self.Theme.Foreground
        frame.BorderSizePixel = 0
        
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
        
        self.WatermarkText = Instance.new("TextLabel", frame)
        self.WatermarkText.Size = UDim2.new(1, -20, 1, 0)
        self.WatermarkText.Position = UDim2.new(0, 10, 0, 0)
        self.WatermarkText.BackgroundTransparency = 1
        self.WatermarkText.Text = text
        self.WatermarkText.TextColor3 = self.Theme.TextColor
        self.WatermarkText.TextSize = 13
        self.WatermarkText.Font = self.Font
        self.WatermarkText.TextXAlignment = Enum.TextXAlignment.Left
    else
        self.WatermarkText.Text = text
    end
end

function Library:SetWatermarkVisibility(visible)
    if self.Watermark then
        self.Watermark.Enabled = visible
    end
end

-- Export everything
_G.ObsidianLibrary = Library
_G.ObsidianSaveManager = SaveManager
_G.ObsidianThemeManager = ThemeManager

return {
    Library = Library,
    SaveManager = SaveManager,
    ThemeManager = ThemeManager,
}

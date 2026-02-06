--[[
    Obsidian Library - Main Framework
    A complete GUI library built from scratch
]]

local Library = {
    Version = "1.0.0",
    
    -- Theme Colors (Obsidian)
    Theme = {
        Background = Color3.fromRGB(15, 15, 20),
        Foreground = Color3.fromRGB(25, 25, 35),
        Accent = Color3.fromRGB(138, 98, 228),
        AccentDark = Color3.fromRGB(108, 68, 198),
        AccentLight = Color3.fromRGB(168, 128, 255),
        TextColor = Color3.fromRGB(240, 240, 245),
        TextDark = Color3.fromRGB(160, 160, 170),
        TextDisabled = Color3.fromRGB(100, 100, 110),
        Border = Color3.fromRGB(45, 45, 55),
        Hover = Color3.fromRGB(35, 35, 45),
        Active = Color3.fromRGB(138, 98, 228),
        Success = Color3.fromRGB(88, 166, 106),
        Warning = Color3.fromRGB(229, 192, 123),
        Error = Color3.fromRGB(224, 108, 117),
    },
    
    -- Font
    Font = Enum.Font.Gotham,
    FontSize = 12,
    
    -- Registry
    Registry = {},
    Connections = {},
    Windows = {},
    Flags = {},
    Options = {},
    
    -- Services
    Services = {
        UserInputService = game:GetService("UserInputService"),
        TweenService = game:GetService("TweenService"),
        RunService = game:GetService("RunService"),
        CoreGui = game:GetService("CoreGui"),
        Players = game:GetService("Players"),
    },
    
    -- State
    Unloaded = false,
    ToggleKeybind = nil,
}

-- Utility Functions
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

function Utility:Tween(object, properties, duration, easingStyle, easingDirection)
    duration = duration or 0.2
    easingStyle = easingStyle or Enum.EasingStyle.Quad
    easingDirection = easingDirection or Enum.EasingDirection.Out
    
    local tween = Library.Services.TweenService:Create(
        object,
        TweenInfo.new(duration, easingStyle, easingDirection),
        properties
    )
    
    tween:Play()
    return tween
end

function Utility:Lerp(a, b, t)
    return a + (b - a) * t
end

function Utility:RoundNumber(number, decimal)
    local mult = 10 ^ (decimal or 0)
    return math.floor(number * mult + 0.5) / mult
end

function Utility:MakeDraggable(frame, dragFrame)
    dragFrame = dragFrame or frame
    
    local dragging = false
    local dragInput, mousePos, framePos
    
    dragFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            mousePos = input.Position
            framePos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    dragFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    
    Library.Services.UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - mousePos
            Utility:Tween(frame, {
                Position = UDim2.new(
                    framePos.X.Scale,
                    framePos.X.Offset + delta.X,
                    framePos.Y.Scale,
                    framePos.Y.Offset + delta.Y
                )
            }, 0.05)
        end
    end)
end

function Utility:MakeResizable(frame, minSize)
    minSize = minSize or Vector2.new(400, 300)
    
    local resizeButton = Utility:Create("TextButton", {
        Size = UDim2.new(0, 15, 0, 15),
        Position = UDim2.new(1, -15, 1, -15),
        BackgroundColor3 = Library.Theme.Border,
        BorderSizePixel = 0,
        Text = "",
        Parent = frame,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 3),
        Parent = resizeButton,
    })
    
    local resizing = false
    local resizeStart, sizeStart
    
    resizeButton.MouseButton1Down:Connect(function()
        resizing = true
        resizeStart = Library.Services.UserInputService:GetMouseLocation()
        sizeStart = frame.AbsoluteSize
    end)
    
    Library.Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = false
        end
    end)
    
    Library.Services.UserInputService.InputChanged:Connect(function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = Library.Services.UserInputService:GetMouseLocation()
            local delta = mousePos - resizeStart
            
            local newWidth = math.max(minSize.X, sizeStart.X + delta.X)
            local newHeight = math.max(minSize.Y, sizeStart.Y + delta.Y)
            
            frame.Size = UDim2.new(0, newWidth, 0, newHeight)
        end
    end)
    
    return resizeButton
end

-- Window Class
local Window = {}
Window.__index = Window

function Window:New(options)
    options = options or {}
    
    local self = setmetatable({
        Title = options.Title or "Obsidian",
        Size = options.Size or UDim2.new(0, 600, 0, 450),
        Center = options.Center ~= false,
        AutoShow = options.AutoShow ~= false,
        TabPadding = options.TabPadding or 8,
        MenuFadeTime = options.MenuFadeTime or 0.2,
        Tabs = {},
        ActiveTab = nil,
        Visible = false,
    }, Window)
    
    self:CreateWindow()
    
    if self.AutoShow then
        self:Show()
    end
    
    table.insert(Library.Windows, self)
    
    return self
end

function Window:CreateWindow()
    -- Screen GUI
    self.ScreenGui = Utility:Create("ScreenGui", {
        Name = "ObsidianUI_" .. math.random(1000, 9999),
        Parent = Library.Services.CoreGui,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
    })
    
    -- Main Container
    self.Container = Utility:Create("Frame", {
        Name = "Container",
        Size = self.Size,
        Position = self.Center and UDim2.new(0.5, -self.Size.X.Offset / 2, 0.5, -self.Size.Y.Offset / 2) or UDim2.new(0, 100, 0, 100),
        BackgroundColor3 = Library.Theme.Background,
        BorderSizePixel = 0,
        Parent = self.ScreenGui,
        ClipsDescendants = true,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 6),
        Parent = self.Container,
    })
    
    -- Drop shadow effect
    Utility:Create("ImageLabel", {
        Name = "Shadow",
        Size = UDim2.new(1, 30, 1, 30),
        Position = UDim2.new(0, -15, 0, -15),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5554236805",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.5,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(23, 23, 277, 277),
        ZIndex = 0,
        Parent = self.Container,
    })
    
    -- Title Bar
    self.TitleBar = Utility:Create("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = Library.Theme.Foreground,
        BorderSizePixel = 0,
        Parent = self.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 6),
        Parent = self.TitleBar,
    })
    
    -- Title bar bottom cover (to remove bottom corners)
    Utility:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 1, -6),
        BackgroundColor3 = Library.Theme.Foreground,
        BorderSizePixel = 0,
        Parent = self.TitleBar,
    })
    
    -- Title Text
    self.TitleText = Utility:Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -100, 1, 0),
        Position = UDim2.new(0, 50, 0, 0),
        BackgroundTransparency = 1,
        Text = self.Title,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 16,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = self.TitleBar,
    })
    
    -- Icon
    self.Icon = Utility:Create("ImageLabel", {
        Name = "Icon",
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(0, 12, 0.5, -12),
        BackgroundTransparency = 1,
        Image = "rbxassetid://11963366989", -- Placeholder icon
        ImageColor3 = Library.Theme.Accent,
        Parent = self.TitleBar,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = self.Icon,
    })
    
    -- Close Button
    self.CloseButton = Utility:Create("TextButton", {
        Name = "CloseButton",
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, -35, 0.5, -15),
        BackgroundColor3 = Library.Theme.Hover,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = Library.Theme.TextColor,
        TextSize = 20,
        Font = Library.Font,
        Parent = self.TitleBar,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = self.CloseButton,
    })
    
    self.CloseButton.MouseEnter:Connect(function()
        Utility:Tween(self.CloseButton, {BackgroundColor3 = Library.Theme.Error}, 0.1)
    end)
    
    self.CloseButton.MouseLeave:Connect(function()
        Utility:Tween(self.CloseButton, {BackgroundColor3 = Library.Theme.Hover}, 0.1)
    end)
    
    self.CloseButton.MouseButton1Click:Connect(function()
        self:Hide()
    end)
    
    -- Tab Container
    self.TabContainer = Utility:Create("Frame", {
        Name = "TabContainer",
        Size = UDim2.new(0, 150, 1, -50),
        Position = UDim2.new(0, 10, 0, 45),
        BackgroundTransparency = 1,
        Parent = self.Container,
    })
    
    self.TabList = Utility:Create("UIListLayout", {
        Padding = UDim.new(0, self.TabPadding),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = self.TabContainer,
    })
    
    -- Content Container
    self.ContentContainer = Utility:Create("Frame", {
        Name = "ContentContainer",
        Size = UDim2.new(1, -170, 1, -50),
        Position = UDim2.new(0, 165, 0, 45),
        BackgroundTransparency = 1,
        Parent = self.Container,
        ClipsDescendants = true,
    })
    
    -- Make draggable and resizable
    Utility:MakeDraggable(self.Container, self.TitleBar)
    Utility:MakeResizable(self.Container, Vector2.new(500, 400))
    
    return self
end

function Window:AddTab(name)
    local tab = setmetatable({
        Window = self,
        Name = name,
        Active = false,
        GroupBoxes = {},
        LeftSide = nil,
        RightSide = nil,
    }, {__index = {}})
    
    -- Tab Button
    tab.Button = Utility:Create("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Library.Theme.Hover,
        BorderSizePixel = 0,
        Text = "",
        Parent = self.TabContainer,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = tab.Button,
    })
    
    tab.ButtonText = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Library.Theme.TextDark,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = tab.Button,
    })
    
    -- Tab Content
    tab.Content = Utility:Create("Frame", {
        Name = name .. "Content",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = self.ContentContainer,
    })
    
    -- Create left and right sides
    tab.LeftSide = Utility:Create("ScrollingFrame", {
        Name = "LeftSide",
        Size = UDim2.new(0.5, -5, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Library.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = tab.Content,
    })
    
    Utility:Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tab.LeftSide,
    }).Changed:Connect(function()
        tab.LeftSide.CanvasSize = UDim2.new(0, 0, 0, tab.LeftSide.UIListLayout.AbsoluteContentSize.Y + 10)
    end)
    
    tab.RightSide = Utility:Create("ScrollingFrame", {
        Name = "RightSide",
        Size = UDim2.new(0.5, -5, 1, 0),
        Position = UDim2.new(0.5, 5, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Library.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = tab.Content,
    })
    
    Utility:Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = tab.RightSide,
    }).Changed:Connect(function()
        tab.RightSide.CanvasSize = UDim2.new(0, 0, 0, tab.RightSide.UIListLayout.AbsoluteContentSize.Y + 10)
    end)
    
    -- Tab methods
    function tab:Activate()
        for _, otherTab in pairs(self.Window.Tabs) do
            otherTab:Deactivate()
        end
        
        self.Active = true
        self.Content.Visible = true
        Utility:Tween(self.Button, {BackgroundColor3 = Library.Theme.Accent}, 0.15)
        Utility:Tween(self.ButtonText, {TextColor3 = Library.Theme.TextColor}, 0.15)
        
        self.Window.ActiveTab = self
    end
    
    function tab:Deactivate()
        self.Active = false
        self.Content.Visible = false
        Utility:Tween(self.Button, {BackgroundColor3 = Library.Theme.Hover}, 0.15)
        Utility:Tween(self.ButtonText, {TextColor3 = Library.Theme.TextDark}, 0.15)
    end
    
    function tab:AddLeftGroupbox(name)
        return self:AddGroupbox(name, true)
    end
    
    function tab:AddRightGroupbox(name)
        return self:AddGroupbox(name, false)
    end
    
    function tab:AddGroupbox(name, left)
        local groupbox = setmetatable({
            Tab = self,
            Name = name,
            Elements = {},
        }, {__index = {}})
        
        local parent = left and self.LeftSide or self.RightSide
        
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
        
        -- Title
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
        
        -- Elements Container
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
        
        table.insert(self.GroupBoxes, groupbox)
        
        -- We'll add element methods in Elements.lua
        return groupbox
    end
    
    -- Button click
    tab.Button.MouseButton1Click:Connect(function()
        tab:Activate()
    end)
    
    tab.Button.MouseEnter:Connect(function()
        if not tab.Active then
            Utility:Tween(tab.Button, {BackgroundColor3 = Library.Theme.Foreground}, 0.1)
        end
    end)
    
    tab.Button.MouseLeave:Connect(function()
        if not tab.Active then
            Utility:Tween(tab.Button, {BackgroundColor3 = Library.Theme.Hover}, 0.1)
        end
    end)
    
    table.insert(self.Tabs, tab)
    
    -- Auto activate first tab
    if #self.Tabs == 1 then
        tab:Activate()
    end
    
    return tab
end

function Window:Show()
    self.Visible = true
    self.Container.Visible = true
    Utility:Tween(self.Container, {
        Size = self.Size,
        BackgroundTransparency = 0
    }, self.MenuFadeTime)
end

function Window:Hide()
    Utility:Tween(self.Container, {
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1
    }, self.MenuFadeTime)
    
    task.wait(self.MenuFadeTime)
    self.Visible = false
    self.Container.Visible = false
end

function Window:Toggle()
    if self.Visible then
        self:Hide()
    else
        self:Show()
    end
end

-- Library Functions
function Library:CreateWindow(options)
    return Window:New(options)
end

function Library:Notify(text, duration)
    duration = duration or 3
    
    local notif = Utility:Create("Frame", {
        Size = UDim2.new(0, 300, 0, 60),
        Position = UDim2.new(1, -310, 1, 70),
        BackgroundColor3 = self.Theme.Foreground,
        BorderSizePixel = 0,
        Parent = self.Windows[1].ScreenGui,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 6),
        Parent = notif,
    })
    
    local notifText = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = self.Theme.TextColor,
        TextSize = 13,
        Font = self.Font,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = notif,
    })
    
    -- Accent bar
    local accentBar = Utility:Create("Frame", {
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        Parent = notif,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 2),
        Parent = accentBar,
    })
    
    Utility:Tween(notif, {Position = UDim2.new(1, -310, 1, -70)}, 0.3)
    
    task.delay(duration, function()
        Utility:Tween(notif, {Position = UDim2.new(1, -310, 1, 70)}, 0.3)
        task.wait(0.3)
        notif:Destroy()
    end)
end

function Library:Unload()
    self.Unloaded = true
    
    for _, connection in pairs(self.Connections) do
        connection:Disconnect()
    end
    
    for _, window in pairs(self.Windows) do
        window.ScreenGui:Destroy()
    end
    
    print("Obsidian Library unloaded!")
end

function Library:OnUnload(callback)
    table.insert(self.Connections, self.Services.RunService.Heartbeat:Connect(function()
        if self.Unloaded then
            callback()
        end
    end))
end

-- Export
_G.ObsidianLibrary = Library
return Library

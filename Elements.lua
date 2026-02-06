--[[
    Obsidian Library - UI Elements
    All interactive components
]]

local Library = _G.ObsidianLibrary or require(script.Parent.Library)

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

function Utility:Tween(object, properties, duration)
    duration = duration or 0.2
    local tween = Library.Services.TweenService:Create(
        object,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

-- Toggle Element
function Library:CreateToggle(groupbox, options)
    options = options or {}
    
    local toggle = {
        Groupbox = groupbox,
        Text = options.Text or "Toggle",
        Default = options.Default or false,
        Tooltip = options.Tooltip,
        Callback = options.Callback or function() end,
        Value = options.Default or false,
        Flag = options.Flag,
    }
    
    -- Main Container
    toggle.Container = Utility:Create("Frame", {
        Name = "Toggle",
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        Parent = groupbox.ElementsContainer,
    })
    
    -- Toggle Button
    toggle.Button = Utility:Create("TextButton", {
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -40, 0.5, -10),
        BackgroundColor3 = Library.Theme.Border,
        BorderSizePixel = 0,
        Text = "",
        Parent = toggle.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = toggle.Button,
    })
    
    -- Toggle Circle
    toggle.Circle = Utility:Create("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = Library.Theme.TextDark,
        BorderSizePixel = 0,
        Parent = toggle.Button,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = toggle.Circle,
    })
    
    -- Text Label
    toggle.Label = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0),
        BackgroundTransparency = 1,
        Text = toggle.Text,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = toggle.Container,
    })
    
    -- Tooltip
    if toggle.Tooltip then
        toggle.TooltipFrame = Utility:Create("Frame", {
            Size = UDim2.new(0, 0, 0, 0),
            BackgroundColor3 = Library.Theme.Foreground,
            BorderSizePixel = 1,
            BorderColor3 = Library.Theme.Border,
            Visible = false,
            ZIndex = 100,
            Parent = toggle.Container,
        })
        
        Utility:Create("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = toggle.TooltipFrame,
        })
        
        local tooltipText = Utility:Create("TextLabel", {
            Size = UDim2.new(1, -10, 1, -4),
            Position = UDim2.new(0, 5, 0, 2),
            BackgroundTransparency = 1,
            Text = toggle.Tooltip,
            TextColor3 = Library.Theme.TextColor,
            TextSize = 12,
            Font = Library.Font,
            TextWrapped = true,
            Parent = toggle.TooltipFrame,
        })
        
        toggle.Container.MouseEnter:Connect(function()
            local textSize = Library.Services.TextService:GetTextSize(
                toggle.Tooltip,
                12,
                Library.Font,
                Vector2.new(200, math.huge)
            )
            toggle.TooltipFrame.Size = UDim2.new(0, textSize.X + 10, 0, textSize.Y + 4)
            toggle.TooltipFrame.Position = UDim2.new(0, 0, 1, 5)
            toggle.TooltipFrame.Visible = true
        end)
        
        toggle.Container.MouseLeave:Connect(function()
            toggle.TooltipFrame.Visible = false
        end)
    end
    
    -- Functions
    function toggle:SetValue(value)
        self.Value = value
        
        if value then
            Utility:Tween(self.Button, {BackgroundColor3 = Library.Theme.Accent}, 0.15)
            Utility:Tween(self.Circle, {
                Position = UDim2.new(1, -18, 0.5, -8),
                BackgroundColor3 = Library.Theme.TextColor
            }, 0.15)
        else
            Utility:Tween(self.Button, {BackgroundColor3 = Library.Theme.Border}, 0.15)
            Utility:Tween(self.Circle, {
                Position = UDim2.new(0, 2, 0.5, -8),
                BackgroundColor3 = Library.Theme.TextDark
            }, 0.15)
        end
        
        if self.Flag then
            Library.Flags[self.Flag] = value
        end
        
        self.Callback(value)
    end
    
    function toggle:AddColorPicker(flag, pickerOptions)
        return Library:CreateColorPicker(self, flag, pickerOptions)
    end
    
    function toggle:AddKeyPicker(flag, pickerOptions)
        return Library:CreateKeyPicker(self, flag, pickerOptions)
    end
    
    -- Click event
    toggle.Button.MouseButton1Click:Connect(function()
        toggle:SetValue(not toggle.Value)
    end)
    
    toggle.Label.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            toggle:SetValue(not toggle.Value)
        end
    end)
    
    -- Set initial value
    toggle:SetValue(toggle.Default)
    
    if toggle.Flag then
        Library.Options[toggle.Flag] = toggle
    end
    
    return toggle
end

-- Slider Element
function Library:CreateSlider(groupbox, options)
    options = options or {}
    
    local slider = {
        Groupbox = groupbox,
        Text = options.Text or "Slider",
        Default = options.Default or options.Min or 0,
        Min = options.Min or 0,
        Max = options.Max or 100,
        Rounding = options.Rounding or 0,
        Compact = options.Compact or false,
        Suffix = options.Suffix or "",
        Tooltip = options.Tooltip,
        Callback = options.Callback or function() end,
        Value = options.Default or options.Min or 0,
        Flag = options.Flag,
        Dragging = false,
    }
    
    -- Main Container
    slider.Container = Utility:Create("Frame", {
        Name = "Slider",
        Size = UDim2.new(1, 0, 0, slider.Compact and 36 or 46),
        BackgroundTransparency = 1,
        Parent = groupbox.ElementsContainer,
    })
    
    -- Text Label
    slider.Label = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -60, 0, 18),
        BackgroundTransparency = 1,
        Text = slider.Text,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = slider.Container,
    })
    
    -- Value Display
    slider.ValueLabel = Utility:Create("TextLabel", {
        Size = UDim2.new(0, 55, 0, 18),
        Position = UDim2.new(1, -55, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(slider.Value) .. slider.Suffix,
        TextColor3 = Library.Theme.Accent,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = slider.Container,
    })
    
    -- Slider Track
    slider.Track = Utility:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0, 24),
        BackgroundColor3 = Library.Theme.Border,
        BorderSizePixel = 0,
        Parent = slider.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = slider.Track,
    })
    
    -- Slider Fill
    slider.Fill = Utility:Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Parent = slider.Track,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = slider.Fill,
    })
    
    -- Slider Thumb
    slider.Thumb = Utility:Create("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new(0, -6, 0.5, -6),
        BackgroundColor3 = Library.Theme.TextColor,
        BorderSizePixel = 0,
        Parent = slider.Fill,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = slider.Thumb,
    })
    
    -- Min/Max labels
    if not slider.Compact then
        Utility:Create("TextLabel", {
            Size = UDim2.new(0, 30, 0, 14),
            Position = UDim2.new(0, 0, 0, 30),
            BackgroundTransparency = 1,
            Text = tostring(slider.Min),
            TextColor3 = Library.Theme.TextDark,
            TextSize = 11,
            Font = Library.Font,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = slider.Container,
        })
        
        Utility:Create("TextLabel", {
            Size = UDim2.new(0, 30, 0, 14),
            Position = UDim2.new(1, -30, 0, 30),
            BackgroundTransparency = 1,
            Text = tostring(slider.Max),
            TextColor3 = Library.Theme.TextDark,
            TextSize = 11,
            Font = Library.Font,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = slider.Container,
        })
    end
    
    -- Functions
    function slider:SetValue(value)
        value = math.clamp(value, self.Min, self.Max)
        value = Utility.RoundNumber(value, self.Rounding)
        self.Value = value
        
        local percent = (value - self.Min) / (self.Max - self.Min)
        Utility:Tween(self.Fill, {Size = UDim2.new(percent, 0, 1, 0)}, 0.1)
        
        self.ValueLabel.Text = tostring(value) .. self.Suffix
        
        if self.Flag then
            Library.Flags[self.Flag] = value
        end
        
        self.Callback(value)
    end
    
    local function UpdateSlider(input)
        local pos = (input.Position.X - slider.Track.AbsolutePosition.X) / slider.Track.AbsoluteSize.X
        pos = math.clamp(pos, 0, 1)
        local value = slider.Min + (slider.Max - slider.Min) * pos
        slider:SetValue(value)
    end
    
    -- Mouse events
    slider.Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            slider.Dragging = true
            UpdateSlider(input)
            Utility:Tween(slider.Thumb, {Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, -8, 0.5, -8)}, 0.1)
        end
    end)
    
    slider.Track.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            slider.Dragging = false
            Utility:Tween(slider.Thumb, {Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0, -6, 0.5, -6)}, 0.1)
        end
    end)
    
    Library.Services.UserInputService.InputChanged:Connect(function(input)
        if slider.Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(input)
        end
    end)
    
    -- Set initial value
    slider:SetValue(slider.Default)
    
    if slider.Flag then
        Library.Options[slider.Flag] = slider
    end
    
    return slider
end

-- Dropdown Element
function Library:CreateDropdown(groupbox, options)
    options = options or {}
    
    local dropdown = {
        Groupbox = groupbox,
        Text = options.Text or "Dropdown",
        Values = options.Values or {},
        Default = options.Default or 1,
        Multi = options.Multi or false,
        Tooltip = options.Tooltip,
        Callback = options.Callback or function() end,
        Value = options.Multi and {} or options.Values[options.Default] or options.Values[1],
        Flag = options.Flag,
        Open = false,
    }
    
    if dropdown.Multi then
        for i, value in ipairs(dropdown.Values) do
            if i == dropdown.Default then
                dropdown.Value[value] = true
            else
                dropdown.Value[value] = false
            end
        end
    end
    
    -- Main Container
    dropdown.Container = Utility:Create("Frame", {
        Name = "Dropdown",
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        Parent = groupbox.ElementsContainer,
        ClipsDescendants = true,
    })
    
    -- Text Label
    dropdown.Label = Utility:Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = dropdown.Text,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = dropdown.Container,
    })
    
    -- Selection Box
    dropdown.SelectionBox = Utility:Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.new(0, 0, 0, 24),
        BackgroundColor3 = Library.Theme.Hover,
        BorderSizePixel = 0,
        Text = "",
        Parent = dropdown.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = dropdown.SelectionBox,
    })
    
    -- Selected Value Text
    dropdown.ValueText = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = dropdown.Multi and "..." or (dropdown.Value or "Select"),
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = dropdown.SelectionBox,
    })
    
    -- Arrow Icon
    dropdown.Arrow = Utility:Create("TextLabel", {
        Size = UDim2.new(0, 20, 1, 0),
        Position = UDim2.new(1, -20, 0, 0),
        BackgroundTransparency = 1,
        Text = "▼",
        TextColor3 = Library.Theme.TextDark,
        TextSize = 12,
        Font = Library.Font,
        Parent = dropdown.SelectionBox,
    })
    
    -- Options List
    dropdown.OptionsList = Utility:Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 0, 60),
        BackgroundColor3 = Library.Theme.Foreground,
        BorderSizePixel = 1,
        BorderColor3 = Library.Theme.Border,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Library.Theme.Accent,
        Visible = false,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = dropdown.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = dropdown.OptionsList,
    })
    
    Utility:Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = dropdown.OptionsList,
    }).Changed:Connect(function()
        dropdown.OptionsList.CanvasSize = UDim2.new(0, 0, 0, dropdown.OptionsList.UIListLayout.AbsoluteContentSize.Y + 4)
    end)
    
    Utility:Create("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        Parent = dropdown.OptionsList,
    })
    
    -- Functions
    function dropdown:UpdateText()
        if self.Multi then
            local selected = {}
            for value, enabled in pairs(self.Value) do
                if enabled then
                    table.insert(selected, value)
                end
            end
            self.ValueText.Text = #selected > 0 and table.concat(selected, ", ") or "Select"
        else
            self.ValueText.Text = self.Value or "Select"
        end
    end
    
    function dropdown:SetValue(value)
        if self.Multi then
            self.Value = value
        else
            self.Value = value
        end
        
        self:UpdateText()
        
        if self.Flag then
            Library.Flags[self.Flag] = value
        end
        
        self.Callback(value)
    end
    
    function dropdown:Toggle()
        self.Open = not self.Open
        
        if self.Open then
            local itemCount = #self.Values
            local height = math.min(itemCount * 28 + 4, 150)
            dropdown.OptionsList.Size = UDim2.new(1, 0, 0, height)
            dropdown.OptionsList.Visible = true
            dropdown.Container.Size = UDim2.new(1, 0, 0, 56 + height + 4)
            Utility:Tween(dropdown.Arrow, {Rotation = 180}, 0.15)
        else
            dropdown.OptionsList.Visible = false
            dropdown.Container.Size = UDim2.new(1, 0, 0, 56)
            Utility:Tween(dropdown.Arrow, {Rotation = 0}, 0.15)
        end
    end
    
    -- Create options
    for i, value in ipairs(dropdown.Values) do
        local option = Utility:Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = Library.Theme.Background,
            BorderSizePixel = 0,
            Text = "",
            Parent = dropdown.OptionsList,
        })
        
        Utility:Create("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = option,
        })
        
        local optionText = Utility:Create("TextLabel", {
            Size = UDim2.new(1, -20, 1, 0),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundTransparency = 1,
            Text = value,
            TextColor3 = Library.Theme.TextColor,
            TextSize = 13,
            Font = Library.Font,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = option,
        })
        
        if dropdown.Multi then
            local checkmark = Utility:Create("TextLabel", {
                Size = UDim2.new(0, 16, 0, 16),
                Position = UDim2.new(1, -20, 0.5, -8),
                BackgroundColor3 = Library.Theme.Border,
                BorderSizePixel = 0,
                Text = "",
                TextColor3 = Library.Theme.Accent,
                TextSize = 12,
                Font = Library.Font,
                Parent = option,
            })
            
            Utility:Create("UICorner", {
                CornerRadius = UDim.new(0, 3),
                Parent = checkmark,
            })
            
            if dropdown.Value[value] then
                checkmark.BackgroundColor3 = Library.Theme.Accent
                checkmark.Text = "✓"
            end
            
            option.MouseButton1Click:Connect(function()
                dropdown.Value[value] = not dropdown.Value[value]
                
                if dropdown.Value[value] then
                    Utility:Tween(checkmark, {BackgroundColor3 = Library.Theme.Accent}, 0.15)
                    checkmark.Text = "✓"
                else
                    Utility:Tween(checkmark, {BackgroundColor3 = Library.Theme.Border}, 0.15)
                    checkmark.Text = ""
                end
                
                dropdown:UpdateText()
                
                if dropdown.Flag then
                    Library.Flags[dropdown.Flag] = dropdown.Value
                end
                
                dropdown.Callback(dropdown.Value)
            end)
        else
            option.MouseButton1Click:Connect(function()
                dropdown:SetValue(value)
                dropdown:Toggle()
            end)
        end
        
        option.MouseEnter:Connect(function()
            Utility:Tween(option, {BackgroundColor3 = Library.Theme.Hover}, 0.1)
        end)
        
        option.MouseLeave:Connect(function()
            Utility:Tween(option, {BackgroundColor3 = Library.Theme.Background}, 0.1)
        end)
    end
    
    dropdown.SelectionBox.MouseButton1Click:Connect(function()
        dropdown:Toggle()
    end)
    
    dropdown:UpdateText()
    
    if dropdown.Flag then
        Library.Options[dropdown.Flag] = dropdown
    end
    
    return dropdown
end

-- Button Element
function Library:CreateButton(groupbox, options)
    options = options or {}
    
    local button = {
        Groupbox = groupbox,
        Text = options.Text or "Button",
        Func = options.Func or function() end,
        DoubleClick = options.DoubleClick or false,
        Clicked = false,
    }
    
    button.Container = Utility:Create("TextButton", {
        Name = "Button",
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Text = "",
        Parent = groupbox.ElementsContainer,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = button.Container,
    })
    
    button.Label = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = button.Text,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = button.Container,
    })
    
    button.Container.MouseButton1Click:Connect(function()
        if button.DoubleClick then
            if button.Clicked then
                button.Func()
                button.Clicked = false
                button.Label.Text = button.Text
            else
                button.Clicked = true
                button.Label.Text = "Click again to confirm"
                task.delay(2, function()
                    button.Clicked = false
                    button.Label.Text = button.Text
                end)
            end
        else
            button.Func()
        end
        
        Utility:Tween(button.Container, {BackgroundColor3 = Library.Theme.AccentLight}, 0.1)
        task.wait(0.1)
        Utility:Tween(button.Container, {BackgroundColor3 = Library.Theme.Accent}, 0.1)
    end)
    
    button.Container.MouseEnter:Connect(function()
        Utility:Tween(button.Container, {BackgroundColor3 = Library.Theme.AccentLight}, 0.1)
    end)
    
    button.Container.MouseLeave:Connect(function()
        Utility:Tween(button.Container, {BackgroundColor3 = Library.Theme.Accent}, 0.1)
    end)
    
    return button
end

-- Label Element
function Library:CreateLabel(groupbox, text)
    local label = Utility:Create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = text or "Label",
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = groupbox.ElementsContainer,
    })
    
    return label
end

-- Divider Element
function Library:CreateDivider(groupbox)
    local divider = Utility:Create("Frame", {
        Name = "Divider",
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Library.Theme.Border,
        BorderSizePixel = 0,
        Parent = groupbox.ElementsContainer,
    })
    
    return divider
end

-- Input Element
function Library:CreateInput(groupbox, options)
    options = options or {}
    
    local input = {
        Groupbox = groupbox,
        Text = options.Text or "Input",
        Default = options.Default or "",
        Numeric = options.Numeric or false,
        Finished = options.Finished or false,
        Tooltip = options.Tooltip,
        Placeholder = options.Placeholder or "Enter text...",
        Callback = options.Callback or function() end,
        Value = options.Default or "",
        Flag = options.Flag,
    }
    
    input.Container = Utility:Create("Frame", {
        Name = "Input",
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        Parent = groupbox.ElementsContainer,
    })
    
    input.Label = Utility:Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = input.Text,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = input.Container,
    })
    
    input.Box = Utility:Create("TextBox", {
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.new(0, 0, 0, 24),
        BackgroundColor3 = Library.Theme.Hover,
        BorderSizePixel = 0,
        Text = input.Default,
        PlaceholderText = input.Placeholder,
        TextColor3 = Library.Theme.TextColor,
        PlaceholderColor3 = Library.Theme.TextDark,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = input.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = input.Box,
    })
    
    Utility:Create("UIPadding", {
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
        Parent = input.Box,
    })
    
    function input:SetValue(value)
        if self.Numeric then
            value = tonumber(value) or 0
        end
        
        self.Value = value
        self.Box.Text = tostring(value)
        
        if self.Flag then
            Library.Flags[self.Flag] = value
        end
        
        self.Callback(value)
    end
    
    if input.Finished then
        input.Box.FocusLost:Connect(function()
            input:SetValue(input.Box.Text)
        end)
    else
        input.Box:GetPropertyChangedSignal("Text"):Connect(function()
            input:SetValue(input.Box.Text)
        end)
    end
    
    input.Box.Focused:Connect(function()
        Utility:Tween(input.Box, {BackgroundColor3 = Library.Theme.Foreground}, 0.15)
    end)
    
    input.Box.FocusLost:Connect(function()
        Utility:Tween(input.Box, {BackgroundColor3 = Library.Theme.Hover}, 0.15)
    end)
    
    if input.Flag then
        Library.Options[input.Flag] = input
    end
    
    return input
end

-- Add element methods to groupbox
local function AddElementMethods(groupbox)
    function groupbox:AddToggle(flag, options)
        options = options or {}
        options.Flag = flag
        return Library:CreateToggle(self, options)
    end
    
    function groupbox:AddSlider(flag, options)
        options = options or {}
        options.Flag = flag
        return Library:CreateSlider(self, options)
    end
    
    function groupbox:AddDropdown(flag, options)
        options = options or {}
        options.Flag = flag
        return Library:CreateDropdown(self, options)
    end
    
    function groupbox:AddButton(options)
        return Library:CreateButton(self, options)
    end
    
    function groupbox:AddLabel(text)
        return Library:CreateLabel(self, text)
    end
    
    function groupbox:AddDivider()
        return Library:CreateDivider(self)
    end
    
    function groupbox:AddInput(flag, options)
        options = options or {}
        options.Flag = flag
        return Library:CreateInput(self, options)
    end
end

-- Hook into tab creation to add methods
local originalAddGroupbox = Library.Windows[1] and Library.Windows[1].Tabs[1] and Library.Windows[1].Tabs[1].AddGroupbox
if originalAddGroupbox then
    -- We'll inject this in the next file
end

-- Utility function
function Utility.RoundNumber(number, decimal)
    local mult = 10 ^ (decimal or 0)
    return math.floor(number * mult + 0.5) / mult
end

-- Export element methods
_G.ObsidianElementMethods = AddElementMethods

return {
    CreateToggle = Library.CreateToggle,
    CreateSlider = Library.CreateSlider,
    CreateDropdown = Library.CreateDropdown,
    CreateButton = Library.CreateButton,
    CreateLabel = Library.CreateLabel,
    CreateDivider = Library.CreateDivider,
    CreateInput = Library.CreateInput,
    AddElementMethods = AddElementMethods,
}

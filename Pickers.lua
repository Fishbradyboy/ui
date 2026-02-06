--[[
    Obsidian Library - Pickers
    ColorPicker and KeyPicker components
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

-- Color Picker
function Library:CreateColorPicker(parent, flag, options)
    options = options or {}
    
    local colorPicker = {
        Parent = parent,
        Title = options.Title or "Color",
        Default = options.Default or Color3.fromRGB(255, 0, 0),
        Callback = options.Callback or function() end,
        Value = options.Default or Color3.fromRGB(255, 0, 0),
        Flag = flag,
        Open = false,
        Dragging = false,
        DraggingHue = false,
    }
    
    -- Color Button
    colorPicker.Button = Utility:Create("TextButton", {
        Size = UDim2.new(0, 28, 0, 18),
        Position = UDim2.new(1, parent.Circle and -75 or -32, 0.5, -9),
        BackgroundColor3 = colorPicker.Value,
        BorderSizePixel = 1,
        BorderColor3 = Library.Theme.Border,
        Text = "",
        Parent = parent.Container,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = colorPicker.Button,
    })
    
    -- Color Picker Window
    colorPicker.Window = Utility:Create("Frame", {
        Size = UDim2.new(0, 200, 0, 240),
        Position = UDim2.new(0, 0, 1, 5),
        BackgroundColor3 = Library.Theme.Foreground,
        BorderSizePixel = 1,
        BorderColor3 = Library.Theme.Border,
        Visible = false,
        ZIndex = 100,
        Parent = colorPicker.Button,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 6),
        Parent = colorPicker.Window,
    })
    
    -- Title
    Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 10, 0, 8),
        BackgroundTransparency = 1,
        Text = colorPicker.Title,
        TextColor3 = Library.Theme.TextColor,
        TextSize = 13,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = colorPicker.Window,
    })
    
    -- Saturation/Value Picker
    colorPicker.SVPicker = Utility:Create("ImageButton", {
        Size = UDim2.new(1, -20, 0, 150),
        Position = UDim2.new(0, 10, 0, 35),
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
        BorderSizePixel = 0,
        ImageColor3 = Color3.fromRGB(255, 255, 255),
        Parent = colorPicker.Window,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = colorPicker.SVPicker,
    })
    
    -- SV Overlay (black gradient)
    local svOverlay = Utility:Create("ImageLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Image = "rbxassetid://4155801252",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        Parent = colorPicker.SVPicker,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = svOverlay,
    })
    
    -- SV Cursor
    colorPicker.SVCursor = Utility:Create("Frame", {
        Size = UDim2.new(0, 8, 0, 8),
        Position = UDim2.new(1, -4, 0, -4),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 2,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        Parent = colorPicker.SVPicker,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(1, 0),
        Parent = colorPicker.SVCursor,
    })
    
    -- Hue Slider
    colorPicker.HueSlider = Utility:Create("ImageButton", {
        Size = UDim2.new(1, -20, 0, 15),
        Position = UDim2.new(0, 10, 0, 195),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Image = "rbxassetid://4155801252",
        ImageColor3 = Color3.fromRGB(255, 255, 255),
        ScaleType = Enum.ScaleType.Crop,
        Parent = colorPicker.Window,
    })
    
    -- Rainbow gradient for hue
    local gradient = Utility:Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
        }),
        Parent = colorPicker.HueSlider,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 4),
        Parent = colorPicker.HueSlider,
    })
    
    -- Hue Cursor
    colorPicker.HueCursor = Utility:Create("Frame", {
        Size = UDim2.new(0, 4, 1, 4),
        Position = UDim2.new(0, -2, 0, -2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 1,
        BorderColor3 = Color3.fromRGB(0, 0, 0),
        Parent = colorPicker.HueSlider,
    })
    
    Utility:Create("UICorner", {
        CornerRadius = UDim.new(0, 2),
        Parent = colorPicker.HueCursor,
    })
    
    -- RGB Display
    colorPicker.RGBDisplay = Utility:Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 18),
        Position = UDim2.new(0, 10, 0, 218),
        BackgroundTransparency = 1,
        Text = string.format("RGB(%d, %d, %d)", 
            colorPicker.Value.R * 255,
            colorPicker.Value.G * 255,
            colorPicker.Value.B * 255
        ),
        TextColor3 = Library.Theme.TextDark,
        TextSize = 11,
        Font = Library.Font,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = colorPicker.Window,
    })
    
    -- Functions
    local function GetHueFromColor(color)
        local h, s, v = color:ToHSV()
        return h
    end
    
    local function UpdateColor(h, s, v)
        local color = Color3.fromHSV(h, s, v)
        colorPicker.Value = color
        colorPicker.Button.BackgroundColor3 = color
        colorPicker.RGBDisplay.Text = string.format("RGB(%d, %d, %d)", 
            math.floor(color.R * 255),
            math.floor(color.G * 255),
            math.floor(color.B * 255)
        )
        
        if colorPicker.Flag then
            Library.Flags[colorPicker.Flag] = color
        end
        
        colorPicker.Callback(color)
    end
    
    function colorPicker:SetValue(color)
        local h, s, v = color:ToHSV()
        self.Hue = h
        self.Saturation = s
        self.Brightness = v
        
        UpdateColor(h, s, v)
        
        -- Update UI positions
        self.SVCursor.Position = UDim2.new(s, -4, 1 - v, -4)
        self.HueCursor.Position = UDim2.new(h, -2, 0, -2)
        self.SVPicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
    end
    
    -- SV Picker drag
    colorPicker.SVPicker.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            colorPicker.Dragging = true
            
            local function update(input)
                local pos = (input.Position - colorPicker.SVPicker.AbsolutePosition) / colorPicker.SVPicker.AbsoluteSize
                local s = math.clamp(pos.X, 0, 1)
                local v = 1 - math.clamp(pos.Y, 0, 1)
                
                colorPicker.Saturation = s
                colorPicker.Brightness = v
                
                UpdateColor(colorPicker.Hue or 0, s, v)
                colorPicker.SVCursor.Position = UDim2.new(s, -4, 1 - v, -4)
            end
            
            update(input)
            
            local connection
            connection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    colorPicker.Dragging = false
                    connection:Disconnect()
                end
            end)
        end
    end)
    
    Library.Services.UserInputService.InputChanged:Connect(function(input)
        if colorPicker.Dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = (input.Position - colorPicker.SVPicker.AbsolutePosition) / colorPicker.SVPicker.AbsoluteSize
            local s = math.clamp(pos.X, 0, 1)
            local v = 1 - math.clamp(pos.Y, 0, 1)
            
            colorPicker.Saturation = s
            colorPicker.Brightness = v
            
            UpdateColor(colorPicker.Hue or 0, s, v)
            colorPicker.SVCursor.Position = UDim2.new(s, -4, 1 - v, -4)
        end
    end)
    
    -- Hue Slider drag
    colorPicker.HueSlider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            colorPicker.DraggingHue = true
            
            local function update(input)
                local pos = (input.Position.X - colorPicker.HueSlider.AbsolutePosition.X) / colorPicker.HueSlider.AbsoluteSize.X
                local h = math.clamp(pos, 0, 1)
                
                colorPicker.Hue = h
                
                UpdateColor(h, colorPicker.Saturation or 1, colorPicker.Brightness or 1)
                colorPicker.HueCursor.Position = UDim2.new(h, -2, 0, -2)
                colorPicker.SVPicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            end
            
            update(input)
            
            local connection
            connection = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    colorPicker.DraggingHue = false
                    connection:Disconnect()
                end
            end)
        end
    end)
    
    Library.Services.UserInputService.InputChanged:Connect(function(input)
        if colorPicker.DraggingHue and input.UserInputType == Enum.UserInputType.MouseMovement then
            local pos = (input.Position.X - colorPicker.HueSlider.AbsolutePosition.X) / colorPicker.HueSlider.AbsoluteSize.X
            local h = math.clamp(pos, 0, 1)
            
            colorPicker.Hue = h
            
            UpdateColor(h, colorPicker.Saturation or 1, colorPicker.Brightness or 1)
            colorPicker.HueCursor.Position = UDim2.new(h, -2, 0, -2)
            colorPicker.SVPicker.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        end
    end)
    
    -- Toggle picker
    colorPicker.Button.MouseButton1Click:Connect(function()
        colorPicker.Open = not colorPicker.Open
        colorPicker.Window.Visible = colorPicker.Open
    end)
    
    -- Set initial value
    colorPicker:SetValue(colorPicker.Default)
    
    if colorPicker.Flag then
        Library.Options[colorPicker.Flag] = colorPicker
    end
    
    return colorPicker
end

-- Key Picker
function Library:CreateKeyPicker(parent, flag, options)
    options = options or {}
    
    local keyPicker = {
        Parent = parent,
        Text = options.Text or "Key",
        Default = options.Default or "None",
        SyncToggleState = options.SyncToggleState or false,
        Mode = options.Mode or "Toggle", -- Toggle, Hold, Always
        NoUI = options.NoUI or false,
        Callback = options.Callback or function() end,
        Value = options.Default or "None",
        Flag = flag,
        Listening = false,
        Active = false,
    }
    
    if not keyPicker.NoUI then
        -- Key Button
        keyPicker.Button = Utility:Create("TextButton", {
            Size = UDim2.new(0, 45, 0, 18),
            Position = UDim2.new(1, parent.Circle and -125 or -90, 0.5, -9),
            BackgroundColor3 = Library.Theme.Hover,
            BorderSizePixel = 0,
            Text = keyPicker.Value,
            TextColor3 = Library.Theme.TextColor,
            TextSize = 11,
            Font = Library.Font,
            Parent = parent.Container,
        })
        
        Utility:Create("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = keyPicker.Button,
        })
    end
    
    -- Key mappings
    local KeyMap = {
        ["LeftShift"] = "LShift",
        ["RightShift"] = "RShift",
        ["LeftControl"] = "LCtrl",
        ["RightControl"] = "RCtrl",
        ["LeftAlt"] = "LAlt",
        ["RightAlt"] = "RAlt",
        ["MouseButton1"] = "MB1",
        ["MouseButton2"] = "MB2",
        ["MouseButton3"] = "MB3",
    }
    
    function keyPicker:SetValue(key)
        self.Value = key
        
        if not self.NoUI and self.Button then
            self.Button.Text = KeyMap[key] or key
        end
        
        if self.Flag then
            Library.Flags[self.Flag] = key
        end
        
        self.Callback(key)
    end
    
    function keyPicker:GetState()
        return self.Active
    end
    
    -- Listen for key
    if not keyPicker.NoUI and keyPicker.Button then
        keyPicker.Button.MouseButton1Click:Connect(function()
            keyPicker.Listening = true
            keyPicker.Button.Text = "..."
            Utility:Tween(keyPicker.Button, {BackgroundColor3 = Library.Theme.Accent}, 0.15)
        end)
    end
    
    -- Input detection
    Library.Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if keyPicker.Listening then
            local key
            if input.UserInputType == Enum.UserInputType.Keyboard then
                key = input.KeyCode.Name
            elseif input.UserInputType.Name:match("MouseButton") then
                key = input.UserInputType.Name
            else
                return
            end
            
            keyPicker.Listening = false
            keyPicker:SetValue(key)
            
            if not keyPicker.NoUI and keyPicker.Button then
                Utility:Tween(keyPicker.Button, {BackgroundColor3 = Library.Theme.Hover}, 0.15)
            end
        end
        
        if gameProcessed then return end
        
        -- Check if this key is pressed
        local key = input.UserInputType == Enum.UserInputType.Keyboard 
            and input.KeyCode.Name 
            or input.UserInputType.Name
        
        if key == keyPicker.Value then
            if keyPicker.Mode == "Hold" then
                keyPicker.Active = true
                
                if keyPicker.SyncToggleState and parent.SetValue then
                    parent:SetValue(true)
                end
            elseif keyPicker.Mode == "Toggle" then
                keyPicker.Active = not keyPicker.Active
                
                if keyPicker.SyncToggleState and parent.SetValue then
                    parent:SetValue(keyPicker.Active)
                end
            end
        end
    end)
    
    Library.Services.UserInputService.InputEnded:Connect(function(input)
        local key = input.UserInputType == Enum.UserInputType.Keyboard 
            and input.KeyCode.Name 
            or input.UserInputType.Name
        
        if key == keyPicker.Value and keyPicker.Mode == "Hold" then
            keyPicker.Active = false
            
            if keyPicker.SyncToggleState and parent.SetValue then
                parent:SetValue(false)
            end
        end
    end)
    
    keyPicker:SetValue(keyPicker.Default)
    
    if keyPicker.Flag then
        Library.Options[keyPicker.Flag] = keyPicker
    end
    
    return keyPicker
end

return {
    CreateColorPicker = Library.CreateColorPicker,
    CreateKeyPicker = Library.CreateKeyPicker,
}

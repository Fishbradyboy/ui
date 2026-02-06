# Obsidian UI Library

A complete, feature-rich GUI library built from scratch for Roblox executors. Inspired by Linoria with an Obsidian dark purple theme.

## 🎨 Features

- **Beautiful Obsidian Theme** - Dark purple color scheme with smooth animations
- **Fully Draggable & Resizable Windows** - Smooth window management
- **Complete Element Set**:
  - Toggles with KeyPicker & ColorPicker support
  - Sliders with customizable ranges
  - Dropdowns (single & multi-select)
  - Buttons
  - Labels
  - Dividers
  - Text Inputs
  - Color Pickers (HSV wheel)
  - Key Pickers (Hold/Toggle modes)
  
- **Advanced Features**:
  - Config save/load system
  - Theme manager with presets
  - Watermark system
  - Tab system with left/right groupboxes
  - Automatic canvas sizing
  - Tooltips
  - Notifications

## 📦 File Structure

```
ObsidianLib/
├── Library.lua      # Core framework (Window, Tabs, Base)
├── Elements.lua     # UI elements (Toggle, Slider, Dropdown, etc.)
├── Pickers.lua      # ColorPicker & KeyPicker components
├── Init.lua         # Integration & Save/Theme managers
├── Example.lua      # Full usage example
└── README.md        # This file
```

## 🚀 Quick Start

### Installation

```lua
-- Load the library
local Library = loadstring(game:HttpGetAsync("YOUR_REPO_URL/Init.lua"))()

-- Access modules
local Library = _G.ObsidianLibrary
local SaveManager = _G.ObsidianSaveManager
local ThemeManager = _G.ObsidianThemeManager
```

### Basic Usage

```lua
-- Create window
local Window = Library:CreateWindow({
    Title = 'My Script',
    Size = UDim2.new(0, 600, 0, 450),
    Center = true,
    AutoShow = true,
})

-- Create tab
local Tab = Window:AddTab('Main')

-- Create groupbox
local Box = Tab:AddLeftGroupbox('Features')

-- Add toggle
Box:AddToggle('MyToggle', {
    Text = 'Enable Feature',
    Default = false,
    Tooltip = 'Enables the feature',
    Callback = function(value)
        print('Toggle:', value)
    end
})

-- Add slider
Box:AddSlider('MySlider', {
    Text = 'Value',
    Default = 50,
    Min = 0,
    Max = 100,
    Rounding = 0,
    Callback = function(value)
        print('Slider:', value)
    end
})
```

## 📖 API Reference

### Window

#### `Library:CreateWindow(options)`
Creates a new window.

**Options:**
- `Title` (string) - Window title
- `Size` (UDim2) - Window size
- `Center` (bool) - Center on screen
- `AutoShow` (bool) - Show on creation
- `TabPadding` (number) - Spacing between tabs
- `MenuFadeTime` (number) - Fade animation duration

**Returns:** Window object

**Methods:**
- `Window:AddTab(name)` - Create a new tab
- `Window:Show()` - Show the window
- `Window:Hide()` - Hide the window
- `Window:Toggle()` - Toggle window visibility

---

### Tab

#### `Window:AddTab(name)`
Creates a new tab.

**Methods:**
- `Tab:AddLeftGroupbox(name)` - Create groupbox on left side
- `Tab:AddRightGroupbox(name)` - Create groupbox on right side
- `Tab:Activate()` - Make this tab active
- `Tab:Deactivate()` - Deactivate this tab

---

### Groupbox

Containers for UI elements. Created via `Tab:AddLeftGroupbox()` or `Tab:AddRightGroupbox()`.

**Methods:** (All return the created element)
- `Groupbox:AddToggle(flag, options)`
- `Groupbox:AddSlider(flag, options)`
- `Groupbox:AddDropdown(flag, options)`
- `Groupbox:AddButton(options)`
- `Groupbox:AddLabel(text)`
- `Groupbox:AddDivider()`
- `Groupbox:AddInput(flag, options)`

---

### Elements

#### Toggle
```lua
Groupbox:AddToggle('FlagName', {
    Text = 'Toggle Name',
    Default = false,
    Tooltip = 'Hover tooltip text',
    Callback = function(value) end
})
```

**Methods:**
- `:SetValue(bool)` - Set toggle state
- `:AddColorPicker(flag, options)` - Add color picker to toggle
- `:AddKeyPicker(flag, options)` - Add keybind to toggle

---

#### Slider
```lua
Groupbox:AddSlider('FlagName', {
    Text = 'Slider Name',
    Default = 50,
    Min = 0,
    Max = 100,
    Rounding = 0,  -- Decimal places
    Compact = false,  -- Hide min/max labels
    Suffix = '',  -- Text after value (e.g., '%')
    Tooltip = 'Hover tooltip',
    Callback = function(value) end
})
```

**Methods:**
- `:SetValue(number)` - Set slider value

---

#### Dropdown
```lua
Groupbox:AddDropdown('FlagName', {
    Values = {'Option 1', 'Option 2', 'Option 3'},
    Default = 1,  -- Index of default value
    Multi = false,  -- Allow multiple selections
    Text = 'Dropdown Name',
    Tooltip = 'Hover tooltip',
    Callback = function(value) end
})
```

**Methods:**
- `:SetValue(value)` - Set selected value
- `:UpdateText()` - Refresh display text

---

#### Button
```lua
Groupbox:AddButton({
    Text = 'Button Name',
    Func = function() 
        print('Clicked!')
    end,
    DoubleClick = false  -- Require confirmation
})
```

---

#### Input (TextBox)
```lua
Groupbox:AddInput('FlagName', {
    Text = 'Input Name',
    Default = '',
    Numeric = false,  -- Only allow numbers
    Finished = false,  -- Only callback on focus lost
    Tooltip = 'Hover tooltip',
    Placeholder = 'Enter text...',
    Callback = function(value) end
})
```

**Methods:**
- `:SetValue(string)` - Set input text

---

#### Label
```lua
Groupbox:AddLabel('Label text here')
```

---

#### Divider
```lua
Groupbox:AddDivider()
```

---

### Color Picker

Added to toggles or standalone:
```lua
Toggle:AddColorPicker('FlagName', {
    Default = Color3.fromRGB(255, 0, 0),
    Title = 'Picker Title',
    Callback = function(color) end
})
```

**Methods:**
- `:SetValue(Color3)` - Set color

---

### Key Picker

Added to toggles or standalone:
```lua
Toggle:AddKeyPicker('FlagName', {
    Default = 'E',
    SyncToggleState = false,  -- Sync with parent toggle
    Mode = 'Toggle',  -- 'Toggle', 'Hold', or 'Always'
    Text = 'Keybind Text',
    NoUI = false,  -- Hide the button
    Callback = function(key) end
})
```

**Methods:**
- `:SetValue(string)` - Set keybind
- `:GetState()` - Get if key is active

**Modes:**
- `Toggle` - Press to toggle on/off
- `Hold` - Active while held
- `Always` - Always active

---

### Flags & Options

Access element values via flags:

```lua
-- Set in element creation
Box:AddToggle('MyToggle', { ... })

-- Access value
local enabled = Library.Flags.MyToggle

-- Access element object
local toggleElement = Library.Options.MyToggle
toggleElement:SetValue(true)
```

---

### Save Manager

```lua
SaveManager:SetFolder('MyScript')

-- Save config
SaveManager:SaveConfig('config_name')

-- Load config
SaveManager:LoadConfig('config_name')

-- Delete config
SaveManager:DeleteConfig('config_name')

-- Get list of configs
local configs = SaveManager:GetConfigs()

-- Auto-load on startup
SaveManager:SetAutoloadConfig('config_name')
SaveManager:LoadAutoloadConfig()

-- Build UI section
SaveManager:BuildConfigSection(SettingsTab)
```

---

### Theme Manager

```lua
ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder('MyScript')

-- Apply preset theme
ThemeManager:ApplyTheme({
    Accent = Color3.fromRGB(138, 98, 228),
    AccentDark = Color3.fromRGB(108, 68, 198),
    AccentLight = Color3.fromRGB(168, 128, 255),
})

-- Build UI section
ThemeManager:ApplyToTab(SettingsTab)
```

**Available Theme Colors:**
- `Background`, `Foreground`
- `Accent`, `AccentDark`, `AccentLight`
- `TextColor`, `TextDark`, `TextDisabled`
- `Border`, `Hover`, `Active`
- `Success`, `Warning`, `Error`

---

### Watermark

```lua
-- Set watermark text
Library:SetWatermark('My Script | User: ' .. player.Name)

-- Toggle visibility
Library:SetWatermarkVisibility(true)
```

---

### Notifications

```lua
Library:Notify('Message text', 3)  -- duration in seconds
```

---

### Unloading

```lua
-- Unload the UI
Library:Unload()

-- Callback on unload
Library:OnUnload(function()
    print('Cleaned up!')
end)
```

---

## 🎯 Complete Example

See `Example.lua` for a full working example with all features.

```lua
local Library = loadstring(game:HttpGetAsync("YOUR_URL/Init.lua"))()
local Library = _G.ObsidianLibrary
local SaveManager = _G.ObsidianSaveManager
local ThemeManager = _G.ObsidianThemeManager

-- Create window
local Window = Library:CreateWindow({
    Title = 'Obsidian Example',
    Size = UDim2.new(0, 600, 0, 450),
    Center = true,
})

-- Create tab
local Tab = Window:AddTab('Main')
local Box = Tab:AddLeftGroupbox('Features')

-- Add elements
Box:AddToggle('Speed', {
    Text = 'Speed Hack',
    Default = false,
    Callback = function(v)
        game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = v and 50 or 16
    end
}):AddKeyPicker('SpeedKey', {
    Default = 'LeftShift',
    Mode = 'Hold',
})

Box:AddSlider('SpeedValue', {
    Text = 'Speed Amount',
    Min = 16,
    Max = 200,
    Default = 50,
})

-- Setup managers
SaveManager:SetFolder('MyScript')
ThemeManager:SetLibrary(Library)
SaveManager:BuildConfigSection(Window:AddTab('Settings'))
ThemeManager:ApplyToTab(Window:AddTab('Settings'))

-- Watermark
Library:SetWatermark('My Script v1.0')

-- Load autoload config
SaveManager:LoadAutoloadConfig()
```

## 🎨 Customization

### Creating Custom Themes

```lua
Library.Theme.Accent = Color3.fromRGB(255, 100, 100)  -- Red accent
Library.Theme.AccentDark = Color3.fromRGB(200, 80, 80)
Library.Theme.AccentLight = Color3.fromRGB(255, 130, 130)
```

### Custom Element Styling

All elements are created with the Library's theme colors. Modify `Library.Theme` before creating elements to change their appearance.

## 📝 Notes

- **Flags** are unique identifiers for each element - use them to access values
- **Options** store element objects for calling methods
- Elements auto-update canvas sizes
- Dragging works on title bar
- Resizing works via bottom-right corner
- Keybinds normalize mouse buttons (MB1, MB2, MB3)

## 🐛 Troubleshooting

**Window not showing:**
- Check `AutoShow = true` in CreateWindow
- Manually call `Window:Show()`

**Elements not appearing:**
- Make sure you're adding to a groupbox, not directly to tab
- Check parent hierarchy

**Keybinds not working:**
- Ensure the key picker mode is correct
- Check if game is processing input

**Config not saving:**
- Make sure your executor supports `writefile`/`readfile`
- Check folder permissions

## 📄 License

Free to use and modify. Credit appreciated but not required.

## 🙏 Credits

Inspired by LinoriaLib structure and functionality.
Built completely from scratch with ❤️ by Claude & You!

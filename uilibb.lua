-- Lightweight Mobile-Compatible UI Library
local Library = {}
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Configuration
Library.Flags = {}
Library.Theme = {
    Accent = Color3.fromRGB(100, 100, 255),
    Background = Color3.fromRGB(22, 22, 22),
    Outline = Color3.fromRGB(32, 32, 38),
    Text = Color3.fromRGB(170, 170, 170)
}

-- Helper Functions
local function Create(class, props)
    local obj = Instance.new(class)
    for prop, val in pairs(props) do
        obj[prop] = val
    end
    return obj
end

local function MakeDraggable(frame, dragHandle)
    local dragging, dragInput, dragStart, startPos
    
    dragHandle = dragHandle or frame
    
    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    
    dragHandle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Main Window
function Library:CreateWindow(name)
    local Window = {}
    
    -- Create ScreenGui
    local ScreenGui = Create("ScreenGui", {
        Name = "UILib",
        Parent = game.CoreGui,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    -- Main Frame
    local MainFrame = Create("Frame", {
        Name = "Main",
        Parent = ScreenGui,
        BackgroundColor3 = Color3.fromRGB(8, 8, 8),
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, -200, 0.5, -150),
        Size = UDim2.new(0, 400, 0, 300)
    })
    
    -- Inner Frame
    local Inner = Create("Frame", {
        Parent = MainFrame,
        BackgroundColor3 = Library.Theme.Background,
        BorderColor3 = Color3.fromRGB(56, 56, 56),
        BorderSizePixel = 1,
        Position = UDim2.new(0, 2, 0, 2),
        Size = UDim2.new(1, -4, 1, -4)
    })
    
    -- Accent Line
    local AccentLine = Create("Frame", {
        Parent = MainFrame,
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2)
    })
    
    -- Title
    local Title = Create("TextLabel", {
        Parent = Inner,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 8, 0, 4),
        Size = UDim2.new(1, -16, 0, 20),
        Font = Enum.Font.Code,
        Text = name,
        TextColor3 = Library.Theme.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    -- Content Container
    local Content = Create("ScrollingFrame", {
        Parent = Inner,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 8, 0, 28),
        Size = UDim2.new(1, -16, 1, -36),
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Library.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    })
    
    local ContentLayout = Create("UIListLayout", {
        Parent = Content,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6)
    })
    
    -- Mobile Toggle Button
    local MobileToggle = Create("TextButton", {
        Parent = ScreenGui,
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 10, 0, 10),
        Size = UDim2.new(0, 40, 0, 40),
        Text = "☰",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 20,
        Font = Enum.Font.Code,
        Visible = UserInputService.TouchEnabled
    })
    
    Create("UICorner", {
        Parent = MobileToggle,
        CornerRadius = UDim.new(0, 8)
    })
    
    -- Toggle Visibility
    MobileToggle.MouseButton1Click:Connect(function()
        MainFrame.Visible = not MainFrame.Visible
    end)
    
    -- Make Draggable
    MakeDraggable(MainFrame, Title)
    
    -- Toggle
    function Window:Toggle(name, default, callback)
        callback = callback or function() end
        local flag = name:gsub(" ", "_"):lower()
        Library.Flags[flag] = default or false
        
        local Toggle = Create("Frame", {
            Parent = Content,
            BackgroundColor3 = Color3.fromRGB(38, 38, 38),
            BorderColor3 = Color3.fromRGB(8, 8, 8),
            BorderSizePixel = 1,
            Size = UDim2.new(1, 0, 0, 20)
        })
        
        local ToggleButton = Create("TextButton", {
            Parent = Toggle,
            BackgroundColor3 = Color3.fromRGB(8, 8, 8),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 4, 0.5, -5),
            Size = UDim2.new(0, 10, 0, 10),
            Text = ""
        })
        
        local ToggleFill = Create("Frame", {
            Parent = ToggleButton,
            BackgroundColor3 = Library.Theme.Accent,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Visible = default
        })
        
        local Label = Create("TextLabel", {
            Parent = Toggle,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 20, 0, 0),
            Size = UDim2.new(1, -24, 1, 0),
            Font = Enum.Font.Code,
            Text = name,
            TextColor3 = Library.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        
        ToggleButton.MouseButton1Click:Connect(function()
            Library.Flags[flag] = not Library.Flags[flag]
            ToggleFill.Visible = Library.Flags[flag]
            callback(Library.Flags[flag])
        end)
        
        return Toggle
    end
    
    -- Slider
    function Window:Slider(name, min, max, default, callback)
        callback = callback or function() end
        local flag = name:gsub(" ", "_"):lower()
        Library.Flags[flag] = default or min
        
        local Slider = Create("Frame", {
            Parent = Content,
            BackgroundColor3 = Color3.fromRGB(38, 38, 38),
            BorderColor3 = Color3.fromRGB(8, 8, 8),
            BorderSizePixel = 1,
            Size = UDim2.new(1, 0, 0, 32)
        })
        
        local Label = Create("TextLabel", {
            Parent = Slider,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 4, 0, 2),
            Size = UDim2.new(1, -8, 0, 14),
            Font = Enum.Font.Code,
            Text = name,
            TextColor3 = Library.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        
        local SliderBar = Create("Frame", {
            Parent = Slider,
            BackgroundColor3 = Color3.fromRGB(8, 8, 8),
            BorderSizePixel = 0,
            Position = UDim2.new(0, 4, 1, -12),
            Size = UDim2.new(1, -8, 0, 8)
        })
        
        local SliderFill = Create("Frame", {
            Parent = SliderBar,
            BackgroundColor3 = Library.Theme.Accent,
            BorderSizePixel = 0,
            Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        })
        
        local ValueLabel = Create("TextLabel", {
            Parent = Slider,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -40, 0, 2),
            Size = UDim2.new(0, 36, 0, 14),
            Font = Enum.Font.Code,
            Text = tostring(default),
            TextColor3 = Library.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right
        })
        
        local dragging = false
        
        local function UpdateSlider(input)
            local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
            local value = math.floor(min + (max - min) * pos)
            Library.Flags[flag] = value
            SliderFill.Size = UDim2.new(pos, 0, 1, 0)
            ValueLabel.Text = tostring(value)
            callback(value)
        end
        
        SliderBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                UpdateSlider(input)
            end
        end)
        
        SliderBar.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                UpdateSlider(input)
            end
        end)
        
        return Slider
    end
    
    -- Button
    function Window:Button(name, callback)
        callback = callback or function() end
        
        local ButtonFrame = Create("Frame", {
            Parent = Content,
            BackgroundColor3 = Color3.fromRGB(8, 8, 8),
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 24)
        })
        
        local Button = Create("TextButton", {
            Parent = ButtonFrame,
            BackgroundColor3 = Color3.fromRGB(38, 38, 38),
            BorderColor3 = Color3.fromRGB(56, 56, 56),
            BorderSizePixel = 1,
            Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Font = Enum.Font.Code,
            Text = name,
            TextColor3 = Library.Theme.Text,
            TextSize = 12
        })
        
        Button.MouseButton1Click:Connect(callback)
        
        return ButtonFrame
    end
    
    return Window
end

return Library

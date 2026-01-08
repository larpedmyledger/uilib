-- Lightweight Mobile UI Library (Bug-Free)
local Library = {}

-- Services
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

-- Storage
Library.Flags = {}
Library.Connections = {}
Library.Theme = {
    Accent = Color3.fromRGB(100, 100, 255),
    Background = Color3.fromRGB(22, 22, 22),
    Outline = Color3.fromRGB(32, 32, 38),
    Border = Color3.fromRGB(8, 8, 8),
    Text = Color3.fromRGB(170, 170, 170),
    DarkText = Color3.fromRGB(90, 90, 90)
}

-- Helper Functions
local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function Connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Library.Connections, connection)
    return connection
end

local function MakeDraggable(frame)
    local dragging, dragStart, startPos
    
    Connect(frame.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    
    Connect(frame.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    Connect(UIS.InputChanged, function(input)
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
function Library:Window(config)
    local Window = {}
    local name = config.Name or config.name or "UI Library"
    
    -- Create GUI
    local ScreenGui = Create("ScreenGui", {
        Name = "UILib_" .. tostring(math.random(1000, 9999)),
        Parent = CoreGui,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    -- Main Frame
    local Main = Create("Frame", {
        Name = "Main",
        Parent = ScreenGui,
        BackgroundColor3 = Library.Theme.Border,
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, -200, 0.5, -175),
        Size = UDim2.new(0, 400, 0, 350),
        ClipsDescendants = true
    })
    
    -- Accent Line
    local Accent = Create("Frame", {
        Parent = Main,
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 2)
    })
    
    -- Inner Border
    local Inner = Create("Frame", {
        Parent = Main,
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BorderSizePixel = 0,
        Position = UDim2.new(0, 2, 0, 2),
        Size = UDim2.new(1, -4, 1, -4)
    })
    
    -- Content Frame
    local Content = Create("Frame", {
        Parent = Inner,
        BackgroundColor3 = Library.Theme.Background,
        BorderColor3 = Color3.fromRGB(56, 56, 56),
        BorderSizePixel = 1,
        Position = UDim2.new(0, 2, 0, 2),
        Size = UDim2.new(1, -4, 1, -4)
    })
    
    -- Title
    local Title = Create("TextLabel", {
        Parent = Content,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 8, 0, 4),
        Size = UDim2.new(1, -16, 0, 18),
        Font = Enum.Font.Code,
        Text = name,
        TextColor3 = Library.Theme.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    -- Container
    local Container = Create("ScrollingFrame", {
        Parent = Content,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 8, 0, 26),
        Size = UDim2.new(1, -16, 1, -32),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Library.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    })
    
    Create("UIListLayout", {
        Parent = Container,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4)
    })
    
    -- Mobile Toggle
    local MobileBtn = Create("TextButton", {
        Parent = ScreenGui,
        BackgroundColor3 = Library.Theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 10, 0, 10),
        Size = UDim2.new(0, 45, 0, 45),
        Text = "☰",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 24,
        Font = Enum.Font.GothamBold,
        Visible = UIS.TouchEnabled
    })
    
    Create("UICorner", {Parent = MobileBtn, CornerRadius = UDim.new(0, 8)})
    
    MobileBtn.MouseButton1Click:Connect(function()
        Main.Visible = not Main.Visible
    end)
    
    MakeDraggable(Main)
    
    -- Toggle Element
    function Window:Toggle(config)
        local name = config.Name or config.name or "Toggle"
        local default = config.Default or config.default or false
        local callback = config.Callback or config.callback or function() end
        local flag = config.Flag or config.flag or name:gsub("%s+", "_"):lower()
        
        Library.Flags[flag] = default
        
        local Toggle = Create("Frame", {
            Parent = Container,
            BackgroundColor3 = Color3.fromRGB(38, 38, 38),
            BorderColor3 = Library.Theme.Border,
            BorderSizePixel = 1,
            Size = UDim2.new(1, 0, 0, 20)
        })
        
        local Box = Create("Frame", {
            Parent = Toggle,
            BackgroundColor3 = Library.Theme.Border,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 4, 0.5, -5),
            Size = UDim2.new(0, 10, 0, 10)
        })
        
        local Fill = Create("Frame", {
            Parent = Box,
            BackgroundColor3 = Library.Theme.Accent,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Visible = default
        })
        
        local Label = Create("TextLabel", {
            Parent = Toggle,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 18, 0, 0),
            Size = UDim2.new(1, -22, 1, 0),
            Font = Enum.Font.Code,
            Text = name,
            TextColor3 = Library.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        
        local Button = Create("TextButton", {
            Parent = Toggle,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Text = ""
        })
        
        Button.MouseButton1Click:Connect(function()
            Library.Flags[flag] = not Library.Flags[flag]
            Fill.Visible = Library.Flags[flag]
            callback(Library.Flags[flag])
        end)
        
        return Toggle
    end
    
    -- Slider Element
    function Window:Slider(config)
        local name = config.Name or config.name or "Slider"
        local min = config.Min or config.min or 0
        local max = config.Max or config.max or 100
        local default = config.Default or config.default or min
        local callback = config.Callback or config.callback or function() end
        local flag = config.Flag or config.flag or name:gsub("%s+", "_"):lower()
        
        Library.Flags[flag] = default
        
        local Slider = Create("Frame", {
            Parent = Container,
            BackgroundColor3 = Color3.fromRGB(38, 38, 38),
            BorderColor3 = Library.Theme.Border,
            BorderSizePixel = 1,
            Size = UDim2.new(1, 0, 0, 36)
        })
        
        local Label = Create("TextLabel", {
            Parent = Slider,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 4, 0, 2),
            Size = UDim2.new(1, -40, 0, 14),
            Font = Enum.Font.Code,
            Text = name,
            TextColor3 = Library.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left
        })
        
        local Value = Create("TextLabel", {
            Parent = Slider,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -36, 0, 2),
            Size = UDim2.new(0, 32, 0, 14),
            Font = Enum.Font.Code,
            Text = tostring(default),
            TextColor3 = Library.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right
        })
        
        local Track = Create("Frame", {
            Parent = Slider,
            BackgroundColor3 = Library.Theme.Border,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 4, 1, -14),
            Size = UDim2.new(1, -8, 0, 8)
        })
        
        local Fill = Create("Frame", {
            Parent = Track,
            BackgroundColor3 = Library.Theme.Accent,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 2, 0, 2),
            Size = UDim2.new((default - min) / (max - min), -4, 1, -4)
        })
        
        local dragging = false
        
        local function Update(input)
            local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
            local value = math.floor(min + (max - min) * pos)
            Library.Flags[flag] = value
            Fill.Size = UDim2.new(pos, -4, 1, -4)
            Value.Text = tostring(value)
            callback(value)
        end
        
        Track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                Update(input)
            end
        end)
        
        Connect(UIS.InputEnded, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        
        Connect(UIS.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                Update(input)
            end
        end)
        
        return Slider
    end
    
    -- Button Element
    function Window:Button(config)
        local name = config.Name or config.name or "Button"
        local callback = config.Callback or config.callback or function() end
        
        local ButtonFrame = Create("Frame", {
            Parent = Container,
            BackgroundColor3 = Library.Theme.Border,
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
    
    -- Destroy Function
    function Window:Destroy()
        for _, connection in pairs(Library.Connections) do
            connection:Disconnect()
        end
        ScreenGui:Destroy()
    end
    
    return Window
end

return Library

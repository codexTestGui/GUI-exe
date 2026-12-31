--[[
    NEXUS NOVA // MOBILE EXECUTOR-STYLE UI
    A touch-first Roblox client UI shell with animated neon glass styling.

    Features:
      - Responsive portrait / landscape layout
      - Animated RGB frame, soft glow, moving aurora and hero scanline
      - Glass-like translucent surfaces (Roblox GUI transparency simulation)
      - Touch-friendly bottom navigation, drag handle, minimize and restore orb
      - Editor, snippet library, local console and appearance settings
      - Theme and transparency controls

    Safety:
      - RUN / PREVIEW records a local UI event only.
      - The editor does not execute arbitrary code or call game remotes.

    Usage: paste the full script into a client-side Lua environment.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
if not player then
    warn("NEXUS NOVA: LocalPlayer unavailable")
    return
end

local guiParent
pcall(function()
    if typeof(gethui) == "function" then guiParent = gethui() end
end)
if not guiParent then
    pcall(function() guiParent = game:GetService("CoreGui") end)
end
if not guiParent then guiParent = player:WaitForChild("PlayerGui") end

local old = guiParent:FindFirstChild("NEXUS_NOVA")
if old then pcall(function() old:Destroy() end) end

local C = {
    bg = Color3.fromRGB(7, 10, 18),
    panel = Color3.fromRGB(11, 17, 29),
    surface = Color3.fromRGB(17, 25, 40),
    surface2 = Color3.fromRGB(23, 34, 52),
    surface3 = Color3.fromRGB(30, 44, 66),
    line = Color3.fromRGB(69, 87, 115),
    text = Color3.fromRGB(239, 246, 255),
    muted = Color3.fromRGB(145, 164, 190),
    faint = Color3.fromRGB(95, 116, 146),
    accent = Color3.fromRGB(60, 224, 255),
    accent2 = Color3.fromRGB(123, 91, 255),
    green = Color3.fromRGB(93, 235, 171),
    red = Color3.fromRGB(255, 102, 130),
    amber = Color3.fromRGB(255, 195, 95),
}

local palettes = {
    CYAN = {Color3.fromRGB(60, 224, 255), Color3.fromRGB(123, 91, 255)},
    PURPLE = {Color3.fromRGB(184, 111, 255), Color3.fromRGB(83, 125, 255)},
    LIME = {Color3.fromRGB(134, 255, 170), Color3.fromRGB(42, 206, 207)},
    SUNSET = {Color3.fromRGB(255, 174, 103), Color3.fromRGB(255, 87, 151)},
}

local FONT = Enum.Font.Gotham
local MED = Enum.Font.GothamMedium
local BOLD = Enum.Font.GothamBold
local CODE = Enum.Font.Code
local activePage = "Home"
local activePalette = "CYAN"
local rgbEnabled = true
local glassMode = "GLASS"
local hidden = false
local minimized = false
local logs = {}
local pages, navButtons, navPills = {}, {}, {}
local accentTargets, gradientTargets = {}, {}
local connections = {}
local editorBox, lineCountLabel, toastLayer
local setPage, notify, addLog, setPalette, setGlass, responsiveSize

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(connections, c)
    return c
end

local function make(className, parent, props)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    return make("UICorner", obj, {CornerRadius = UDim.new(0, radius or 12)})
end

local function stroke(obj, color, thickness, transparency)
    return make("UIStroke", obj, {
        Color = color or C.line,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local function pad(obj, l, r, t, b)
    return make("UIPadding", obj, {
        PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
        PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0),
    })
end

local function txt(parent, value, size, color, font, pos, dims, align)
    return make("TextLabel", parent, {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Text = value or "", TextSize = size or 11,
        TextColor3 = color or C.text, Font = font or FONT,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = false, Position = pos or UDim2.new(),
        Size = dims or UDim2.new(1, 0, 0, 20),
    })
end

local function tw(obj, duration, props, style)
    if not obj or not obj.Parent then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function addAccent(obj, prop)
    table.insert(accentTargets, {obj = obj, prop = prop})
    pcall(function() obj[prop] = C.accent end)
end

local function addGradient(obj)
    table.insert(gradientTargets, obj)
    obj.Color = ColorSequence.new(C.accent, C.accent2)
end

local screen = make("ScreenGui", guiParent, {
    Name = "NEXUS_NOVA", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 2147483000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

-- Floating shadow and animated RGB shell.
local shadow = make("Frame", screen, {
    Name = "Shadow", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.94, 0, 0.84, 0),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.36,
    BorderSizePixel = 0, ZIndex = 0,
})
corner(shadow, 25)

local shell = make("Frame", screen, {
    Name = "RGB_Shell", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.94, 0, 0.84, 0),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ClipsDescendants = false,
})
corner(shell, 25)
local shellGradient = make("UIGradient", shell, {Rotation = 25})
addGradient(shellGradient)
local shellGlowStroke = stroke(shell, C.accent, 2.5, 0.34)
addAccent(shellGlowStroke, "Color")

local panel = make("Frame", shell, {
    Name = "GlassPanel", Position = UDim2.fromOffset(3, 3),
    Size = UDim2.new(1, -6, 1, -6), BackgroundColor3 = C.panel,
    BackgroundTransparency = 0.10, BorderSizePixel = 0, ClipsDescendants = true,
})
corner(panel, 23)
local panelGradient = make("UIGradient", panel, {
    Rotation = 115,
    Color = ColorSequence.new(Color3.fromRGB(18, 29, 48), Color3.fromRGB(7, 11, 20)),
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(0.52, 0.12),
        NumberSequenceKeypoint.new(1, 0.03),
    }),
})

local sizeConstraint = make("UISizeConstraint", shell, {
    MinSize = Vector2.new(286, 380), MaxSize = Vector2.new(690, 820),
})

-- Ambient glass orbs and subtle star points.
local ambientA = make("Frame", panel, {
    Position = UDim2.new(-0.18, 0, 0.12, 0), Size = UDim2.fromOffset(190, 190),
    BackgroundColor3 = C.accent, BackgroundTransparency = 0.91, BorderSizePixel = 0, ZIndex = 1,
})
corner(ambientA, 120)
local ambientAGradient = make("UIGradient", ambientA, {Rotation = 40})
addGradient(ambientAGradient)
local ambientB = make("Frame", panel, {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1.22, 0, 0.42, 0),
    Size = UDim2.fromOffset(220, 220), BackgroundColor3 = C.accent2,
    BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 1,
})
corner(ambientB, 130)
local ambientBGradient = make("UIGradient", ambientB, {Rotation = 145})
addGradient(ambientBGradient)
for i = 1, 11 do
    local dot = make("Frame", panel, {
        Position = UDim2.new((i * 0.173) % 1, 0, (i * 0.271) % 1, 0),
        Size = UDim2.fromOffset(i % 3 == 0 and 3 or 2, i % 3 == 0 and 3 or 2),
        BackgroundColor3 = C.accent, BackgroundTransparency = 0.70 + (i % 3) * 0.08,
        BorderSizePixel = 0, ZIndex = 1,
    })
    corner(dot, 4)
end

-- Header.
local header = make("Frame", panel, {
    Name = "Header", Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = C.surface, BackgroundTransparency = 0.18,
    BorderSizePixel = 0, ZIndex = 3,
})
local headerGradient = make("UIGradient", header, {
    Rotation = 0,
    Color = ColorSequence.new(Color3.fromRGB(27, 43, 65), Color3.fromRGB(12, 19, 31)),
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0.28)}),
})
local dragZone = make("Frame", header, {
    Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -104, 1, 0),
    BackgroundTransparency = 1, Active = true, ZIndex = 4,
})
local logoGlow = make("Frame", header, {
    Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(37, 37),
    BackgroundColor3 = C.accent, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 4,
})
corner(logoGlow, 13)
local logo = make("Frame", header, {
    Position = UDim2.fromOffset(14, 11), Size = UDim2.fromOffset(33, 33),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 5,
})
corner(logo, 11)
local logoGradient = make("UIGradient", logo, {Rotation = 35})
addGradient(logoGradient)
txt(logo, "N", 20, Color3.fromRGB(5, 13, 24), BOLD, UDim2.new(), UDim2.fromScale(1, 1), Enum.TextXAlignment.Center).ZIndex = 6
txt(header, "NEXUS", 13, C.text, BOLD, UDim2.fromOffset(56, 7), UDim2.fromOffset(105, 20)).ZIndex = 5
txt(header, "N O V A   /   MOBILE", 7, C.muted, BOLD, UDim2.fromOffset(57, 28), UDim2.fromOffset(135, 14)).ZIndex = 5

local livePill = make("Frame", header, {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -87, 0.5, 0),
    Size = UDim2.fromOffset(72, 23), BackgroundColor3 = C.surface2,
    BackgroundTransparency = 0.08, BorderSizePixel = 0, ZIndex = 5,
})
corner(livePill, 12)
local liveDot = make("Frame", livePill, {
    Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = C.green, BorderSizePixel = 0, ZIndex = 6,
})
corner(liveDot, 5)
txt(livePill, "ONLINE", 7, C.green, BOLD, UDim2.fromOffset(20, 0), UDim2.new(1, -22, 1, 0)).ZIndex = 6

local minBtn = make("TextButton", header, {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -48, 0.5, 0),
    Size = UDim2.fromOffset(29, 29), BackgroundColor3 = C.surface2,
    Text = "−", TextColor3 = C.text, TextSize = 18, Font = BOLD,
    AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 6,
})
corner(minBtn, 9)
local closeBtn = make("TextButton", header, {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -11, 0.5, 0),
    Size = UDim2.fromOffset(29, 29), BackgroundColor3 = Color3.fromRGB(58, 30, 47),
    Text = "×", TextColor3 = C.red, TextSize = 17, Font = BOLD,
    AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 6,
})
corner(closeBtn, 9)

local rgbEdge = make("Frame", panel, {
    Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 2),
    BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 4,
})
addAccent(rgbEdge, "BackgroundColor3")

-- Page title block.
local heading = make("Frame", panel, {
    Position = UDim2.fromOffset(0, 57), Size = UDim2.new(1, 0, 0, 57),
    BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
})
local titleLabel = txt(heading, "Your workspace", 18, C.text, BOLD, UDim2.fromOffset(15, 4), UDim2.new(1, -30, 0, 25))
local subLabel = txt(heading, "A compact control room for mobile.", 9, C.muted, FONT, UDim2.fromOffset(16, 31), UDim2.new(1, -32, 0, 15))

local body = make("Frame", panel, {
    Name = "PageArea", Position = UDim2.fromOffset(0, 115),
    Size = UDim2.new(1, 0, 1, -187), BackgroundTransparency = 1,
    BorderSizePixel = 0, ZIndex = 2,
})

-- Bottom navigation.
local dock = make("Frame", panel, {
    Name = "Dock", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
    Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = C.surface,
    BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 5,
})
make("Frame", dock, {
    Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.line, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 6,
})

local function makeCard(parent, height, headingText)
    local card = make("Frame", parent, {
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.surface,
        BackgroundTransparency = 0.20, BorderSizePixel = 0, ClipsDescendants = true,
    })
    corner(card, 15)
    stroke(card, C.line, 1, 0.66)
    make("UIGradient", card, {
        Rotation = 110,
        Color = ColorSequence.new(Color3.fromRGB(27, 42, 63), Color3.fromRGB(12, 18, 30)),
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(1, 0.04)}),
    })
    if headingText then
        txt(card, headingText, 8, C.muted, BOLD, UDim2.fromOffset(13, 9), UDim2.new(1, -26, 0, 16))
        local sep = make("Frame", card, {
            Position = UDim2.fromOffset(13, 31), Size = UDim2.new(1, -26, 0, 1),
            BackgroundColor3 = C.line, BackgroundTransparency = 0.62, BorderSizePixel = 0,
        })
    end
    return card
end

local function makeButton(parent, caption, pos, size, primary)
    local button = make("TextButton", parent, {
        Position = pos, Size = size,
        BackgroundColor3 = primary and C.accent or C.surface3,
        Text = caption, TextColor3 = primary and Color3.fromRGB(5, 13, 24) or C.text,
        TextSize = 9, Font = BOLD, AutoButtonColor = false, BorderSizePixel = 0,
    })
    corner(button, 10)
    if primary then
        local g = make("UIGradient", button, {Rotation = 0})
        addGradient(g)
    else
        stroke(button, C.line, 1, 0.55)
    end
    local scale = make("UIScale", button, {Scale = 1})
    connect(button.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            tw(scale, 0.07, {Scale = 0.95})
        end
    end)
    connect(button.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            tw(scale, 0.12, {Scale = 1})
        end
    end)
    return button
end

local function makePage(name)
    local page = make("ScrollingFrame", body, {
        Name = name .. "Page", Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
        ClipsDescendants = true,
    })
    pad(page, 13, 13, 5, 14)
    make("UIListLayout", page, {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder})
    pages[name] = page
    return page
end

-- Toast notifications.
toastLayer = make("Frame", screen, {
    Name = "ToastLayer", Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, ZIndex = 100,
})
notify = function(message)
    local toast = make("Frame", toastLayer, {
        AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 40),
        Size = UDim2.new(0.80, 0, 0, 43), BackgroundColor3 = C.surface3,
        BackgroundTransparency = 0.04, BorderSizePixel = 0, ZIndex = 101,
    })
    corner(toast, 12)
    stroke(toast, C.accent, 1, 0.30)
    local bar = make("Frame", toast, {
        Position = UDim2.fromOffset(0, 8), Size = UDim2.new(0, 3, 1, -16),
        BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 102,
    })
    corner(bar, 3)
    txt(toast, tostring(message), 9, C.text, MED, UDim2.fromOffset(13, 0), UDim2.new(1, -22, 1, 0)).ZIndex = 102
    tw(toast, 0.24, {Position = UDim2.new(0.5, 0, 1, -22)})
    task.delay(2.0, function()
        if toast.Parent then
            tw(toast, 0.18, {Position = UDim2.new(0.5, 0, 1, 46), BackgroundTransparency = 1})
            task.delay(0.2, function() if toast.Parent then toast:Destroy() end end)
        end
    end)
end

addLog = function(message, level)
    table.insert(logs, 1, {time = os.date("%H:%M:%S"), message = tostring(message), level = level or "INFO"})
    while #logs > 45 do table.remove(logs) end
    if _G.NEXUS_REFRESH_LOGS then pcall(_G.NEXUS_REFRESH_LOGS) end
end

-- HOME PAGE.
local home = makePage("Home")
local hero = makeCard(home, 139)
local heroGlow = make("Frame", hero, {
    AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 13, 0, -18),
    Size = UDim2.fromOffset(125, 125), BackgroundColor3 = C.accent,
    BackgroundTransparency = 0.90, BorderSizePixel = 0,
})
corner(heroGlow, 70)
local heroGlowGrad = make("UIGradient", heroGlow, {Rotation = 40})
addGradient(heroGlowGrad)
local heroTag = txt(hero, "N O V A    /    MOBILE CONTROL", 8, C.accent, BOLD, UDim2.fromOffset(14, 13), UDim2.new(1, -28, 0, 14))
txt(hero, "Make space\nfor better scripts.", 21, C.text, BOLD, UDim2.fromOffset(14, 34), UDim2.new(1, -28, 0, 53))
txt(hero, "A neon workspace designed around your screen.", 8, C.muted, FONT, UDim2.fromOffset(15, 103), UDim2.new(1, -30, 0, 15))
local scan = make("Frame", hero, {
    Position = UDim2.new(0, -45, 0, 0), Size = UDim2.new(0, 30, 1, 0),
    BackgroundColor3 = C.accent, BackgroundTransparency = 0.94, BorderSizePixel = 0,
})
make("UIGradient", scan, {
    Rotation = 0,
    Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.08), NumberSequenceKeypoint.new(1, 1)}),
})

local statRow = make("Frame", home, {Size = UDim2.new(1, 0, 0, 78), BackgroundTransparency = 1})
make("UIGridLayout", statRow, {
    CellSize = UDim2.new(0.5, -5, 1, 0), CellPadding = UDim2.fromOffset(10, 0),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local function statCard(titleText, value, detail, order, valueColor)
    local card = make("Frame", statRow, {
        LayoutOrder = order, BackgroundColor3 = C.surface,
        BackgroundTransparency = 0.18, BorderSizePixel = 0,
    })
    corner(card, 13)
    stroke(card, C.line, 1, 0.68)
    txt(card, titleText, 7, C.muted, BOLD, UDim2.fromOffset(10, 8), UDim2.new(1, -20, 0, 13))
    txt(card, value, 14, valueColor or C.text, BOLD, UDim2.fromOffset(10, 25), UDim2.new(1, -20, 0, 21))
    txt(card, detail, 7, C.faint, FONT, UDim2.fromOffset(10, 51), UDim2.new(1, -20, 0, 13))
end
statCard("INTERFACE", "ONLINE", "All panels initialized", 1, C.green)
statCard("PROFILE", "TOUCH READY", "Mobile-first layout", 2, C.accent)

local quick = makeCard(home, 150, "QUICK LAUNCH")
local function quickRow(y, symbol, title, desc, actionText, callback)
    local row = make("Frame", quick, {
        Position = UDim2.fromOffset(10, y), Size = UDim2.new(1, -20, 0, 45),
        BackgroundColor3 = C.surface2, BackgroundTransparency = 0.16, BorderSizePixel = 0,
    })
    corner(row, 11)
    local ico = make("Frame", row, {
        Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(31, 31),
        BackgroundColor3 = C.surface3, BorderSizePixel = 0,
    })
    corner(ico, 9)
    txt(ico, symbol, 12, C.accent, BOLD, UDim2.new(), UDim2.fromScale(1, 1), Enum.TextXAlignment.Center)
    txt(row, title, 9, C.text, MED, UDim2.fromOffset(46, 5), UDim2.new(1, -124, 0, 16))
    txt(row, desc, 7, C.muted, FONT, UDim2.fromOffset(46, 22), UDim2.new(1, -124, 0, 13))
    local btn = makeButton(row, actionText, UDim2.new(1, -67, 0.5, -13), UDim2.fromOffset(58, 26), false)
    btn.TextSize = 8
    connect(btn.Activated, callback)
end
quickRow(40, "</>", "Open editor", "Edit local sample code", "OPEN", function() setPage("Editor") end)
quickRow(92, "▤", "Browse library", "Use a starter snippet", "VIEW", function() setPage("Library") end)

local statusCard = makeCard(home, 72, "SYSTEM FEEDBACK")
local statusMsg = txt(statusCard, "All visual modules are standing by.", 8, C.muted, MED, UDim2.fromOffset(13, 39), UDim2.new(1, -26, 0, 19))

-- EDITOR PAGE.
local editor = makePage("Editor")
local editorBar = make("Frame", editor, {
    Size = UDim2.new(1, 0, 0, 43), BackgroundColor3 = C.surface,
    BackgroundTransparency = 0.14, BorderSizePixel = 0,
})
corner(editorBar, 11)
local fileDot = make("Frame", editorBar, {
    Position = UDim2.fromOffset(11, 17), Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
})
corner(fileDot, 5)
txt(editorBar, "main.lua", 9, C.text, BOLD, UDim2.fromOffset(25, 0), UDim2.new(1, -158, 1, 0))
local clearBtn = makeButton(editorBar, "CLEAR", UDim2.new(1, -137, 0.5, -13), UDim2.fromOffset(58, 26), false)
clearBtn.TextSize = 8
local runBtn = makeButton(editorBar, "PREVIEW", UDim2.new(1, -72, 0.5, -13), UDim2.fromOffset(62, 26), true)
runBtn.TextSize = 8

local editorCard = makeCard(editor, 335, "CODE WORKSPACE")
txt(editorCard, "LOCAL EDITOR     /     PREVIEW MODE", 7, C.faint, BOLD, UDim2.fromOffset(13, 39), UDim2.new(1, -26, 0, 14))
local codeSurface = make("Frame", editorCard, {
    Position = UDim2.fromOffset(10, 59), Size = UDim2.new(1, -20, 1, -70),
    BackgroundColor3 = Color3.fromRGB(5, 10, 18), BackgroundTransparency = 0.06, BorderSizePixel = 0,
})
corner(codeSurface, 10)
stroke(codeSurface, C.line, 1, 0.76)
editorBox = make("TextBox", codeSurface, {
    Position = UDim2.fromOffset(11, 9), Size = UDim2.new(1, -22, 1, -18),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ClearTextOnFocus = false, MultiLine = true, TextWrapped = false,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextColor3 = Color3.fromRGB(190, 221, 242), PlaceholderColor3 = C.faint,
    PlaceholderText = "-- Start writing here...", TextSize = 12, Font = CODE,
    Text = "-- NEXUS NOVA / LOCAL PREVIEW\n\nlocal message = 'Hello, Nova'\nprint(message)\n\n-- Preview records a UI event.\n-- This editor does not execute source code.",
})
local editorFooter = makeCard(editor, 52)
lineCountLabel = txt(editorFooter, "LINES  8", 8, C.muted, BOLD, UDim2.fromOffset(12, 0), UDim2.new(0.5, -15, 1, 0))
txt(editorFooter, "MODE  /  UI PREVIEW", 7, C.amber, BOLD, UDim2.new(0.5, 0, 0, 0), UDim2.new(0.5, -12, 1, 0), Enum.TextXAlignment.Right)
local function updateLines()
    local _, count = string.gsub(editorBox.Text or "", "\n", "")
    if lineCountLabel then lineCountLabel.Text = "LINES  " .. tostring(count + 1) end
end
connect(editorBox:GetPropertyChangedSignal("Text"), updateLines)
connect(editorBox.FocusLost, function() addLog("Editor content changed") end)
connect(clearBtn.Activated, function()
    editorBox.Text = ""
    updateLines()
    notify("Editor cleared")
    addLog("Editor cleared", "WARN")
end)
connect(runBtn.Activated, function()
    addLog("Preview requested - source was not executed", "INFO")
    notify("Preview event added to console")
end)

-- LIBRARY PAGE.
local library = makePage("Library")
local libraryIntro = makeCard(library, 76, "SNIPPET VAULT")
txt(libraryIntro, "Tap a card to load its starter code into the editor.", 8, C.muted, FONT, UDim2.fromOffset(13, 41), UDim2.new(1, -26, 0, 20))
local snippets = {
    {name = "Hello output", tag = "BASIC", detail = "Simple text output", code = "-- Hello output\nlocal message = 'Hello, world!'\nprint(message)"},
    {name = "ScreenGui card", tag = "UI", detail = "A simple interface container", code = "-- ScreenGui card starter\nlocal screen = Instance.new('ScreenGui')\nlocal card = Instance.new('Frame')\ncard.Size = UDim2.fromOffset(240, 140)\ncard.Parent = screen\n-- Parent screen to PlayerGui in your own project."},
    {name = "Button event", tag = "INPUT", detail = "Listen for button activation", code = "-- Button activation sample\nbutton.Activated:Connect(function()\n    print('Button activated')\nend)"},
}
for _, item in ipairs(snippets) do
    local card = makeCard(library, 100)
    txt(card, item.name, 10, C.text, BOLD, UDim2.fromOffset(13, 10), UDim2.new(1, -90, 0, 18))
    txt(card, item.tag, 7, C.accent, BOLD, UDim2.new(1, -72, 0, 10), UDim2.fromOffset(58, 16), Enum.TextXAlignment.Right)
    txt(card, item.detail, 8, C.muted, FONT, UDim2.fromOffset(13, 39), UDim2.new(1, -26, 0, 17))
    local insert = makeButton(card, "ADD TO EDITOR", UDim2.fromOffset(12, 65), UDim2.new(1, -24, 0, 26), false)
    insert.TextSize = 8
    connect(insert.Activated, function()
        editorBox.Text = item.code
        updateLines()
        setPage("Editor")
        notify("Snippet loaded")
        addLog("Loaded snippet: " .. item.name)
    end)
end

-- CONSOLE PAGE.
local console = makePage("Console")
local consoleInfo = makeCard(console, 67, "LOCAL EVENT STREAM")
txt(consoleInfo, "Interface events only. No game remotes are called.", 8, C.muted, FONT, UDim2.fromOffset(13, 39), UDim2.new(1, -26, 0, 16))
local consoleBar = make("Frame", console, {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1})
local clearLogs = makeButton(consoleBar, "CLEAR LOGS", UDim2.new(1, -100, 0, 0), UDim2.fromOffset(100, 31), false)
clearLogs.TextSize = 8
local logCard = makeCard(console, 340, "OUTPUT")
local logScroll = make("ScrollingFrame", logCard, {
    Position = UDim2.fromOffset(9, 41), Size = UDim2.new(1, -18, 1, -50),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 2, ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
local logLayout = make("UIListLayout", logScroll, {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
local function refreshLogs()
    for _, child in ipairs(logScroll:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
    end
    if #logs == 0 then
        txt(logScroll, "No activity yet.", 9, C.faint, FONT, UDim2.fromOffset(7, 8), UDim2.new(1, -14, 0, 24))
        return
    end
    for i, entry in ipairs(logs) do
        local row = make("Frame", logScroll, {
            LayoutOrder = i, Size = UDim2.new(1, -3, 0, 47),
            BackgroundColor3 = C.surface2, BackgroundTransparency = 0.16, BorderSizePixel = 0,
        })
        corner(row, 9)
        local tone = entry.level == "WARN" and C.amber or C.accent
        local bar = make("Frame", row, {
            Position = UDim2.fromOffset(0, 8), Size = UDim2.new(0, 3, 1, -16),
            BackgroundColor3 = tone, BorderSizePixel = 0,
        })
        corner(bar, 3)
        txt(row, entry.time .. "   /   " .. entry.level, 7, C.faint, BOLD, UDim2.fromOffset(10, 4), UDim2.new(1, -18, 0, 13))
        txt(row, entry.message, 8, C.text, MED, UDim2.fromOffset(10, 21), UDim2.new(1, -18, 0, 17))
    end
end
_G.NEXUS_REFRESH_LOGS = refreshLogs
connect(clearLogs.Activated, function()
    table.clear(logs)
    refreshLogs()
    notify("Console cleared")
end)

-- SETTINGS PAGE.
local settings = makePage("Settings")
local themeCard = makeCard(settings, 164, "NEON PALETTE")
txt(themeCard, "Choose a fixed accent or enable live RGB.", 8, C.muted, FONT, UDim2.fromOffset(13, 40), UDim2.new(1, -26, 0, 17))
local paletteNames = {"CYAN", "PURPLE", "LIME", "SUNSET"}
for i, name in ipairs(paletteNames) do
    local swatch = make("TextButton", themeCard, {
        Position = UDim2.new((i - 1) * 0.25, 0, 0, 68),
        Size = UDim2.new(0.25, -6, 0, 46), BackgroundColor3 = C.surface2,
        Text = "●\n" .. name, TextColor3 = C.text, TextSize = 7,
        Font = BOLD, TextWrapped = true, AutoButtonColor = false, BorderSizePixel = 0,
    })
    corner(swatch, 9)
    local swatchStroke = stroke(swatch, palettes[name][1], 1.5, 0.22)
    connect(swatch.Activated, function()
        activePalette = name
        rgbEnabled = false
        setPalette(palettes[name][1], palettes[name][2])
        notify(name .. " palette selected")
        addLog("Palette changed to " .. name)
    end)
end
local rgbToggle = makeButton(themeCard, "RGB LIVE   /   ON", UDim2.fromOffset(12, 121), UDim2.new(1, -24, 0, 29), true)
rgbToggle.TextSize = 8
connect(rgbToggle.Activated, function()
    rgbEnabled = not rgbEnabled
    rgbToggle.Text = "RGB LIVE   /   " .. (rgbEnabled and "ON" or "OFF")
    if not rgbEnabled then
        local p = palettes[activePalette]
        setPalette(p[1], p[2])
    end
    notify("RGB " .. (rgbEnabled and "enabled" or "paused"))
    addLog("RGB animation " .. (rgbEnabled and "enabled" or "paused"))
end)

local glassCard = makeCard(settings, 143, "GLASS / TRANSPARENCY")
txt(glassCard, "Adjust how much of the game shows through.", 8, C.muted, FONT, UDim2.fromOffset(13, 40), UDim2.new(1, -26, 0, 17))
local glassOptions = {"SOLID", "GLASS", "CLEAR"}
for i, mode in ipairs(glassOptions) do
    local b = makeButton(glassCard, mode, UDim2.new((i - 1) / 3, 0, 0, 72), UDim2.new(1/3, -7, 0, 34), false)
    b.TextSize = 8
    connect(b.Activated, function()
        glassMode = mode
        setGlass(mode)
        notify(mode .. " glass mode")
        addLog("Transparency mode: " .. mode)
    end)
end

local about = makeCard(settings, 80, "ABOUT NOVA")
txt(about, "NEXUS NOVA  /  MOBILE BUILD 05", 9, C.text, BOLD, UDim2.fromOffset(13, 41), UDim2.new(1, -26, 0, 16))
txt(about, "Touch-first neon glass interface.", 8, C.muted, FONT, UDim2.fromOffset(13, 59), UDim2.new(1, -26, 0, 14))

-- Global palette / glass controls.
setPalette = function(primary, secondary)
    C.accent, C.accent2 = primary, secondary
    for _, item in ipairs(accentTargets) do
        if item.obj and item.obj.Parent then pcall(function() item.obj[item.prop] = primary end) end
    end
    for _, g in ipairs(gradientTargets) do
        if g and g.Parent then g.Color = ColorSequence.new(primary, secondary) end
    end
    for navName, item in pairs(navPills) do
        if item and item.icon and item.icon.Parent then
            item.icon.TextColor3 = navName == activePage and primary or C.muted
            if item.pill and item.pill.Parent and navName == activePage then
                item.pill.BackgroundColor3 = primary
            end
        end
    end
end

setGlass = function(mode)
    glassMode = mode
    local alpha = mode == "SOLID" and 0.025 or (mode == "GLASS" and 0.12 or 0.25)
    panel.BackgroundTransparency = alpha
    header.BackgroundTransparency = math.clamp(alpha + 0.10, 0, 0.48)
    dock.BackgroundTransparency = math.clamp(alpha + 0.10, 0, 0.48)
    for _, page in pairs(pages) do
        for _, child in ipairs(page:GetChildren()) do
            if child:IsA("Frame") then
                local isCard = child:FindFirstChildOfClass("UICorner") ~= nil
                if isCard then child.BackgroundTransparency = mode == "SOLID" and 0.03 or (mode == "GLASS" and 0.20 or 0.32) end
            end
        end
    end
end

-- Navigation.
local pageInfo = {
    Home = {"Your workspace", "A compact control room for mobile."},
    Editor = {"Code editor", "Edit and preview local sample text."},
    Library = {"Snippet vault", "Starter blocks for your projects."},
    Console = {"Event console", "Recent interface activity."},
    Settings = {"Appearance", "Tune color, glass and motion."},
}

local function addNav(name, glyph, order)
    local b = make("TextButton", dock, {
        Name = name .. "Tab", Position = UDim2.new((order - 1) * 0.2, 0, 0, 5),
        Size = UDim2.new(0.2, 0, 1, -10), BackgroundColor3 = C.surface,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, ZIndex = 7,
    })
    corner(b, 12)
    local pill = make("Frame", b, {
        AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4),
        Size = UDim2.fromOffset(37, 29), BackgroundColor3 = C.surface3,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 7,
    })
    corner(pill, 10)
    local icon = txt(b, glyph, 14, C.muted, BOLD, UDim2.new(0, 0, 0, 4), UDim2.new(1, 0, 0, 28), Enum.TextXAlignment.Center)
    icon.ZIndex = 8
    local caption = txt(b, string.upper(name), 7, C.muted, BOLD, UDim2.new(0, 0, 0, 34), UDim2.new(1, 0, 0, 15), Enum.TextXAlignment.Center)
    caption.ZIndex = 8
    navButtons[name] = b
    navPills[name] = {pill = pill, icon = icon, caption = caption}
    connect(b.Activated, function() setPage(name) end)
end

addNav("Home", "⌂", 1)
addNav("Editor", "</>", 2)
addNav("Library", "▤", 3)
addNav("Console", "≡", 4)
addNav("Settings", "⚙", 5)

setPage = function(name)
    if not pages[name] then return end
    activePage = name
    for pageName, page in pairs(pages) do
        local selected = pageName == name
        page.Visible = selected
        if selected then
            page.Position = UDim2.fromOffset(8, 0)
            tw(page, 0.22, {Position = UDim2.fromOffset(0, 0)})
        end
    end
    for navName, item in pairs(navPills) do
        local selected = navName == name
        tw(item.pill, 0.18, {BackgroundTransparency = selected and 0.12 or 1, BackgroundColor3 = selected and C.accent or C.surface3})
        item.icon.TextColor3 = selected and C.accent or C.muted
        item.caption.TextColor3 = selected and C.text or C.muted
    end
    titleLabel.Text = pageInfo[name][1]
    subLabel.Text = pageInfo[name][2]
    pages[name].CanvasPosition = Vector2.new(0, 0)
    addLog("Opened " .. name)
end

-- Apply palette changes to accent components after all UI exists.
addAccent(logoGlow, "BackgroundColor3")
addAccent(rgbEdge, "BackgroundColor3")
addAccent(heroGlow, "BackgroundColor3")
addAccent(scan, "BackgroundColor3")
addAccent(liveDot, "BackgroundColor3")
addAccent(fileDot, "BackgroundColor3")
addAccent(logo, "BackgroundColor3")
for _, obj in ipairs({heroTag}) do addAccent(obj, "TextColor3") end

-- Register all accent-bearing text and scrollbars by traversing the interface once.
for _, descendant in ipairs(panel:GetDescendants()) do
    if descendant:IsA("ScrollingFrame") then
        addAccent(descendant, "ScrollBarImageColor3")
    end
end

setPage("Home")
addLog("NEXUS NOVA initialized")
refreshLogs()

-- Restore bubble for touch users.
local restore = make("TextButton", screen, {
    Name = "RestoreBubble", AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, -16, 1, -20), Size = UDim2.fromOffset(54, 54),
    BackgroundColor3 = C.surface3, Text = "N", TextColor3 = C.accent,
    TextSize = 21, Font = BOLD, AutoButtonColor = false,
    BorderSizePixel = 0, Visible = false, ZIndex = 120,
})
corner(restore, 19)
local restoreStroke = stroke(restore, C.accent, 1.5, 0.08)
addAccent(restoreStroke, "Color")
local restoreGrad = make("UIGradient", restore, {Rotation = 35})
addGradient(restoreGrad)
local restoreScale = make("UIScale", restore, {Scale = 1})
connect(restore.Activated, function()
    hidden, minimized = false, false
    minBtn.Text = "−"
    shell.Visible, shadow.Visible = true, true
    body.Visible, heading.Visible, dock.Visible = true, true, true
    shell.Size = UDim2.new(0.88, 0, 0.78, 0)
    tw(shell, 0.25, {Size = responsiveSize()})
    shadow.Size = responsiveSize()
    tw(shadow, 0.25, {BackgroundTransparency = 0.36})
    restore.Visible = false
    notify("Workspace restored")
end)

local function hideWindow()
    hidden = true
    tw(shell, 0.18, {Size = UDim2.new(0.84, 0, 0.75, 0)})
    tw(shadow, 0.18, {BackgroundTransparency = 1})
    task.delay(0.19, function()
        if hidden and shell.Parent then
            shell.Visible, shadow.Visible = false, false
            restore.Visible = true
        end
    end)
end

connect(closeBtn.Activated, hideWindow)
connect(minBtn.Activated, function()
    minimized = not minimized
    if minimized then
        body.Visible, heading.Visible, dock.Visible = false, false, false
        tw(shell, 0.18, {Size = UDim2.new(shell.Size.X.Scale, 0, 0, 55)})
        tw(shadow, 0.18, {Size = UDim2.new(shell.Size.X.Scale, 0, 0, 62)})
        minBtn.Text = "+"
    else
        body.Visible, heading.Visible, dock.Visible = true, true, true
        tw(shell, 0.20, {Size = responsiveSize()})
        tw(shadow, 0.20, {Size = responsiveSize()})
        minBtn.Text = "−"
    end
end)

-- Responsive portrait and landscape sizing.
local camera = workspace.CurrentCamera
responsiveSize = function()
    local viewport = camera and camera.ViewportSize or Vector2.new(390, 844)
    if viewport.X > viewport.Y then
        return UDim2.new(0.72, 0, 0.90, 0)
    end
    return UDim2.new(0.94, 0, 0.84, 0)
end
local function updateSize()
    local viewport = camera and camera.ViewportSize or Vector2.new(390, 844)
    local landscape = viewport.X > viewport.Y
    shell.Size = responsiveSize()
    shadow.Size = responsiveSize()
    sizeConstraint.MinSize = landscape and Vector2.new(340, 320) or Vector2.new(286, 380)
    sizeConstraint.MaxSize = landscape and Vector2.new(720, 620) or Vector2.new(690, 820)
    livePill.Visible = shell.AbsoluteSize.X >= 355
end
if camera then connect(camera:GetPropertyChangedSignal("ViewportSize"), updateSize) end
task.defer(updateSize)

-- Drag with the header title area only, keeping action buttons tappable.
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
connect(dragZone.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, dragInput = true, input
        dragStart, startPos = input.Position, shell.Position
    end
end)
connect(UserInputService.InputChanged, function(input)
    if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        shell.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        shadow.Position = UDim2.new(shell.Position.X.Scale, shell.Position.X.Offset, shell.Position.Y.Scale, shell.Position.Y.Offset)
    end
end)
connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging, dragInput = false, nil
    end
end)
connect(UserInputService.InputBegan, function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        if hidden then
            hidden = false
            minimized = false
            minBtn.Text = "−"
            shell.Visible, shadow.Visible, restore.Visible = true, true, false
            body.Visible, heading.Visible, dock.Visible = true, true, true
            shell.Size = UDim2.new(0.88, 0, 0.78, 0)
            tw(shell, 0.25, {Size = responsiveSize()})
            shadow.Size = responsiveSize()
        else
            shell.Visible = not shell.Visible
            shadow.Visible = shell.Visible
            restore.Visible = not shell.Visible
        end
    end
end)

-- Main animation loop: flowing RGB edge, drifting aurora, pulsing glow.
task.spawn(function()
    local hue, phase = 0, 0
    while screen.Parent do
        local dt = RunService.RenderStepped:Wait()
        phase += math.min(dt, 0.05)
        if rgbEnabled then
            hue = (hue + dt * 0.075) % 1
            local p1 = Color3.fromHSV(hue, 0.82, 1)
            local p2 = Color3.fromHSV((hue + 0.16) % 1, 0.78, 1)
            setPalette(p1, p2)
        end
        ambientA.Position = UDim2.new(-0.18 + math.sin(phase * 0.48) * 0.05, 0, 0.12 + math.cos(phase * 0.36) * 0.035, 0)
        ambientB.Position = UDim2.new(1.22 + math.cos(phase * 0.42) * 0.04, 0, 0.42 + math.sin(phase * 0.33) * 0.04, 0)
        ambientA.BackgroundTransparency = 0.90 + (math.sin(phase * 1.2) + 1) * 0.018
        ambientB.BackgroundTransparency = 0.92 + (math.cos(phase) + 1) * 0.014
        logoGlow.BackgroundTransparency = 0.64 + (math.sin(phase * 2.1) + 1) * 0.08
        shellGradient.Rotation = (shellGradient.Rotation + dt * 16) % 360
        logoGradient.Rotation = (logoGradient.Rotation + dt * 22) % 360
        heroGlowGrad.Rotation = (heroGlowGrad.Rotation - dt * 13) % 360
        shellGlowStroke.Transparency = 0.28 + (math.sin(phase * 1.7) + 1) * 0.07
    end
end)

-- Gentle pulse on the floating restore bubble, independent of the RGB loop.
task.spawn(function()
    while screen.Parent do
        if restore.Visible then
            tw(restoreScale, 0.55, {Scale = 1.07})
            task.wait(0.58)
            tw(restoreScale, 0.55, {Scale = 1})
            task.wait(0.58)
        else
            task.wait(0.3)
        end
    end
end)

-- Moving highlight sweep in the hero card.
task.spawn(function()
    while screen.Parent do
        scan.Position = UDim2.new(0, -45, 0, 0)
        tw(scan, 2.4, {Position = UDim2.new(1, 20, 0, 0)}, Enum.EasingStyle.Sine)
        task.wait(3.3)
    end
end)

-- Startup transition.
shell.Size = UDim2.new(0.86, 0, 0.78, 0)
shell.BackgroundTransparency = 0.26
shadow.Size = UDim2.new(0.86, 0, 0.78, 0)
shadow.BackgroundTransparency = 1
tw(shell, 0.34, {Size = responsiveSize(), BackgroundTransparency = 0})
tw(shadow, 0.34, {Size = responsiveSize(), BackgroundTransparency = 0.36})
notify("NEXUS NOVA loaded")

screen.Destroying:Connect(function()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    if _G.NEXUS_REFRESH_LOGS == refreshLogs then _G.NEXUS_REFRESH_LOGS = nil end
end)

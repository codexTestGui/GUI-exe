--[[
    NEXUS // AETHER  |  PC EXECUTOR-STYLE INTERFACE
    Standalone Roblox client UI shell for executor-style environments.

    Features:
      - Desktop window with draggable titlebar, minimize, close, RightShift toggle
      - Home dashboard, code editor shell, snippet library, settings, console
      - Editor tabs, line-number gutter, clear and preview controls
      - Animated accent themes and local interface event log

    Safety / scope:
      - Visual interface only. The Run button performs a UI preview/log action.
      - This file does not execute arbitrary code, call game remotes, or automate gameplay.

    Usage: paste the full file into your Roblox client executor and run it.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
if not player then
    warn("NEXUS AETHER: LocalPlayer is unavailable.")
    return
end

-- Parent into the executor UI container when available; otherwise use PlayerGui.
local guiParent
pcall(function()
    if typeof(gethui) == "function" then
        guiParent = gethui()
    end
end)
if not guiParent then
    local ok, core = pcall(function() return game:GetService("CoreGui") end)
    if ok and core then guiParent = core end
end
if not guiParent then
    guiParent = player:WaitForChild("PlayerGui")
end

-- Remove an earlier copy.
pcall(function()
    local old = guiParent:FindFirstChild("NEXUS_AETHER_PC")
    if old then old:Destroy() end
end)

local C = {
    bg = Color3.fromRGB(8, 11, 18),
    panel = Color3.fromRGB(13, 18, 28),
    panel2 = Color3.fromRGB(18, 25, 37),
    panel3 = Color3.fromRGB(24, 33, 48),
    panel4 = Color3.fromRGB(30, 41, 58),
    line = Color3.fromRGB(39, 52, 72),
    text = Color3.fromRGB(235, 242, 252),
    muted = Color3.fromRGB(126, 144, 168),
    faint = Color3.fromRGB(77, 93, 117),
    accent = Color3.fromRGB(72, 194, 255),
    accent2 = Color3.fromRGB(73, 125, 255),
    green = Color3.fromRGB(77, 218, 159),
    red = Color3.fromRGB(255, 99, 119),
    amber = Color3.fromRGB(255, 190, 92),
}

local FONT = Enum.Font.Gotham
local MED = Enum.Font.GothamMedium
local BOLD = Enum.Font.GothamBold
local CODE = Enum.Font.Code
local connections = {}
local logItems = {}
local pages = {}
local navItems = {}
local activePage = "Home"
local minimized = false
local dragEnabled = true
local hotkeyEnabled = true
local showHints = true
local scaleValue = 100
local activeTheme = "CYAN"
local editorText
local lineNumbers
local lineCountLabel
local editorTabLabel
local toastLayer
local consoleRefresh
local goToPage
local setFooter

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    return make("UICorner", obj, { CornerRadius = UDim.new(0, radius or 8) })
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
        PaddingLeft = UDim.new(0, l or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingTop = UDim.new(0, t or 0),
        PaddingBottom = UDim.new(0, b or 0),
    })
end

local function text(parent, value, size, color, font, pos, dims, align)
    local obj = make("TextLabel", parent, {
        BackgroundTransparency = 1,
        Text = value or "",
        TextSize = size or 12,
        TextColor3 = color or C.text,
        Font = font or FONT,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Position = pos or UDim2.new(),
        Size = dims or UDim2.new(1, 0, 0, 20),
        RichText = false,
    })
    return obj
end

local function tween(obj, duration, props, style)
    if not obj or not obj.Parent then return end
    local info = TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

local function button(parent, caption, pos, size, bg, fg, radius, fontSize)
    local b = make("TextButton", parent, {
        Position = pos,
        Size = size,
        BackgroundColor3 = bg or C.panel3,
        Text = caption,
        TextColor3 = fg or C.text,
        TextSize = fontSize or 10,
        Font = BOLD,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    })
    round(b, radius or 7)
    b.MouseEnter:Connect(function()
        if b.Parent then tween(b, 0.12, { BackgroundColor3 = (bg or C.panel3):Lerp(C.text, 0.07) }) end
    end)
    b.MouseLeave:Connect(function()
        if b.Parent then tween(b, 0.12, { BackgroundColor3 = bg or C.panel3 }) end
    end)
    return b
end

local function panel(parent, pos, size, title, accentTop)
    local p = make("Frame", parent, {
        Position = pos,
        Size = size,
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
    })
    round(p, 11)
    stroke(p, C.line, 1, 0.22)
    if accentTop then
        local top = make("Frame", p, {
            Size = UDim2.new(1, -26, 0, 2),
            Position = UDim2.fromOffset(13, 0),
            BackgroundColor3 = C.accent,
            BorderSizePixel = 0,
        })
        round(top, 2)
    end
    if title then
        text(p, title, 9, C.muted, BOLD, UDim2.fromOffset(14, 11), UDim2.new(1, -28, 0, 17))
        make("Frame", p, {
            Position = UDim2.fromOffset(14, 37),
            Size = UDim2.new(1, -28, 0, 1),
            BackgroundColor3 = C.line,
            BorderSizePixel = 0,
        })
    end
    return p
end

local screen = make("ScreenGui", guiParent, {
    Name = "NEXUS_AETHER_PC",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 1000000,
})

local shadow = make("Frame", screen, {
    Name = "Shadow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 7, 0.5, 10),
    Size = UDim2.fromOffset(1000, 670),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0.38,
    BorderSizePixel = 0,
})
round(shadow, 16)

local window = make("Frame", screen, {
    Name = "AetherWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(996, 662),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
round(window, 15)
stroke(window, C.line, 1, 0.04)
local uiScale = make("UIScale", window, { Scale = 1 })

-- Top titlebar
local topbar = make("Frame", window, {
    Name = "Titlebar",
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
})
round(topbar, 15)
make("Frame", topbar, {
    Position = UDim2.new(0, 0, 1, -14),
    Size = UDim2.new(1, 0, 0, 14),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
})

local logo = make("Frame", topbar, {
    Position = UDim2.fromOffset(16, 10),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = C.accent,
    BorderSizePixel = 0,
})
round(logo, 10)
make("UIGradient", logo, {
    Rotation = 35,
    Color = ColorSequence.new(C.accent, C.accent2),
})
local logoGlyph = text(logo, "N", 20, Color3.fromRGB(7, 15, 25), BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
text(topbar, "NEXUS", 14, C.text, BOLD, UDim2.fromOffset(59, 8), UDim2.fromOffset(90, 19))
text(topbar, "A E T H E R", 8, C.muted, BOLD, UDim2.fromOffset(60, 27), UDim2.fromOffset(110, 14))

local topStatus = make("Frame", topbar, {
    Position = UDim2.new(1, -285, 0, 17),
    Size = UDim2.fromOffset(150, 22),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
})
round(topStatus, 11)
local statusDot = make("Frame", topStatus, {
    Position = UDim2.fromOffset(9, 7),
    Size = UDim2.fromOffset(7, 7),
    BackgroundColor3 = C.green,
    BorderSizePixel = 0,
})
round(statusDot, 5)
text(topStatus, "CLIENT UI  /  READY", 8, C.muted, BOLD, UDim2.fromOffset(23, 0), UDim2.new(1, -28, 1, 0))

local function titleButton(caption, offsetX, color)
    local b = button(topbar, caption, UDim2.new(1, offsetX, 0, 12), UDim2.fromOffset(30, 30), C.panel2, color or C.muted, 8, 15)
    return b
end
local minimize = titleButton("–", -82, C.text)
local close = titleButton("×", -44, C.red)

-- Accent separator beneath the titlebar.
local accentRail = make("Frame", window, {
    Position = UDim2.fromOffset(0, 53),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.accent,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
})

-- Main body and sidebar
local body = make("Frame", window, {
    Position = UDim2.fromOffset(0, 54),
    Size = UDim2.new(1, 0, 1, -80),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
local sidebar = make("Frame", body, {
    Size = UDim2.new(0, 174, 1, 0),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
})
make("Frame", body, {
    Position = UDim2.new(0, 173, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = C.line,
    BackgroundTransparency = 0.22,
    BorderSizePixel = 0,
})
text(sidebar, "MAIN MENU", 8, C.faint, BOLD, UDim2.fromOffset(17, 18), UDim2.new(1, -30, 0, 16))
local navArea = make("Frame", sidebar, {
    Position = UDim2.fromOffset(10, 46),
    Size = UDim2.new(1, -20, 0, 228),
    BackgroundTransparency = 1,
})
make("UIListLayout", navArea, {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local sideBottom = make("Frame", sidebar, {
    Position = UDim2.new(0, 12, 1, -72),
    Size = UDim2.new(1, -24, 0, 55),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
})
round(sideBottom, 9)
local userBadge = make("Frame", sideBottom, {
    Position = UDim2.fromOffset(9, 10),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = C.panel4,
    BorderSizePixel = 0,
})
round(userBadge, 17)
text(userBadge, string.sub(player.DisplayName or player.Name, 1, 1):upper(), 13, C.accent, BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
text(sideBottom, player.DisplayName or player.Name, 10, C.text, MED, UDim2.fromOffset(51, 8), UDim2.new(1, -58, 0, 17))
text(sideBottom, "LOCAL CLIENT", 7, C.muted, BOLD, UDim2.fromOffset(51, 26), UDim2.new(1, -58, 0, 13))

local content = make("Frame", body, {
    Position = UDim2.fromOffset(174, 0),
    Size = UDim2.new(1, -174, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})
local headerTitle = text(content, "Dashboard", 21, C.text, BOLD, UDim2.fromOffset(25, 16), UDim2.new(1, -50, 0, 28))
local headerDesc = text(content, "A clean workspace for your client-side tools.", 9, C.muted, FONT, UDim2.fromOffset(26, 44), UDim2.new(1, -50, 0, 18))
local pageArea = make("Frame", content, {
    Position = UDim2.fromOffset(25, 74),
    Size = UDim2.new(1, -50, 1, -90),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
})

-- Bottom statusbar
local statusbar = make("Frame", window, {
    Position = UDim2.new(0, 0, 1, -26),
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
})
make("Frame", statusbar, {
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.line,
    BorderSizePixel = 0,
})
local footerState = text(statusbar, "●  READY", 8, C.green, BOLD, UDim2.fromOffset(15, 0), UDim2.fromOffset(100, 26))
text(statusbar, "NEXUS AETHER  •  UI BUILD 02", 8, C.faint, MED, UDim2.new(1, -230, 0, 0), UDim2.fromOffset(205, 26), Enum.TextXAlignment.Right)
local footerHint = text(statusbar, "RIGHTSHIFT  /  TOGGLE", 8, C.muted, BOLD, UDim2.new(1, -16, 0, 0), UDim2.fromOffset(160, 26), Enum.TextXAlignment.Right)

-- Toast notifications.
toastLayer = make("Frame", screen, {
    Name = "ToastLayer",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ZIndex = 100,
})
local function notify(message)
    if not showHints then return end
    local toast = make("Frame", toastLayer, {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -24, 1, 70),
        Size = UDim2.fromOffset(285, 48),
        BackgroundColor3 = C.panel3,
        BorderSizePixel = 0,
        ZIndex = 101,
    })
    round(toast, 9)
    stroke(toast, C.line, 1, 0.08)
    local bar = make("Frame", toast, {
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.fromOffset(0, 7),
        BackgroundColor3 = C.accent,
        BorderSizePixel = 0,
        ZIndex = 102,
    })
    round(bar, 2)
    text(toast, message, 10, C.text, MED, UDim2.fromOffset(14, 0), UDim2.new(1, -23, 1, 0)).ZIndex = 102
    tween(toast, 0.24, { Position = UDim2.new(1, -24, 1, -42) })
    task.delay(2.3, function()
        if toast.Parent then
            tween(toast, 0.18, { Position = UDim2.new(1, -24, 1, 65), BackgroundTransparency = 1 })
            task.delay(0.22, function() if toast.Parent then toast:Destroy() end end)
        end
    end)
end

local function addLog(message, level)
    local stamp = os.date("%H:%M:%S")
    table.insert(logItems, 1, { line = "[" .. stamp .. "]  " .. message, level = level or "INFO" })
    while #logItems > 80 do table.remove(logItems) end
    if consoleRefresh then consoleRefresh() end
end

local function makePage(name)
    local f = make("Frame", pageArea, {
        Name = name .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    })
    pages[name] = f
    return f
end

-- Small reusable stat tile.
local function statCard(parent, x, title, value, sub, tone)
    local p = panel(parent, UDim2.fromOffset(x, 0), UDim2.fromOffset(228, 84), nil, true)
    text(p, title, 8, C.muted, BOLD, UDim2.fromOffset(13, 10), UDim2.new(1, -26, 0, 14))
    text(p, value, 18, tone or C.text, BOLD, UDim2.fromOffset(13, 27), UDim2.new(1, -26, 0, 24))
    text(p, sub, 8, C.faint, FONT, UDim2.fromOffset(13, 56), UDim2.new(1, -26, 0, 15))
    return p
end

-- HOME PAGE
local home = makePage("Home")
local hero = panel(home, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 132), nil, true)
local heroGlow = make("Frame", hero, {
    Position = UDim2.new(1, -172, 0, 0),
    Size = UDim2.fromOffset(170, 130),
    BackgroundColor3 = C.accent,
    BackgroundTransparency = 0.94,
    BorderSizePixel = 0,
})
round(heroGlow, 12)
local heroGrad = make("UIGradient", heroGlow, {
    Rotation = 30,
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }),
})
text(hero, "WELCOME BACK", 8, C.accent, BOLD, UDim2.fromOffset(18, 17), UDim2.new(1, -36, 0, 15))
text(hero, "Your workspace. Your flow.", 23, C.text, BOLD, UDim2.fromOffset(18, 38), UDim2.new(1, -36, 0, 31))
text(hero, "A desktop-inspired client panel with a clean editor, useful shortcuts, and a live local console.", 9, C.muted, FONT, UDim2.fromOffset(19, 77), UDim2.new(1, -210, 0, 28))
local heroPill = make("Frame", hero, {
    Position = UDim2.new(1, -151, 0, 48),
    Size = UDim2.fromOffset(126, 28),
    BackgroundColor3 = C.panel3,
    BorderSizePixel = 0,
})
round(heroPill, 14)
text(heroPill, "✦  AETHER EDITION", 8, C.accent, BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)

statCard(home, 0, "INTERFACE STATUS", "ONLINE", "All visual modules loaded", C.green)
statCard(home, 240, "INPUT PROFILE", "DESKTOP", "Mouse + keyboard controls", C.accent)
statCard(home, 480, "VISIBILITY KEY", "RIGHTSHIFT", "Show / hide the window", C.amber)

local quick = panel(home, UDim2.fromOffset(0, 184), UDim2.new(0.59, -8, 1, -184), "QUICK LAUNCH")
local activity = panel(home, UDim2.new(0.59, 8, 0, 184), UDim2.new(0.41, -8, 1, -184), "ACTIVITY FEED")

local function quickRow(parent, y, glyph, titleText, subText, actionText, callback)
    local row = make("Frame", parent, {
        Position = UDim2.fromOffset(12, y),
        Size = UDim2.new(1, -24, 0, 58),
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
    })
    round(row, 8)
    local ic = make("Frame", row, {
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(38, 38),
        BackgroundColor3 = C.panel4,
        BorderSizePixel = 0,
    })
    round(ic, 8)
    text(ic, glyph, 14, C.accent, BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
    text(row, titleText, 10, C.text, MED, UDim2.fromOffset(57, 9), UDim2.new(1, -166, 0, 17))
    text(row, subText, 8, C.muted, FONT, UDim2.fromOffset(57, 28), UDim2.new(1, -166, 0, 16))
    local act = button(row, actionText, UDim2.new(1, -91, 0.5, -13), UDim2.fromOffset(79, 26), C.panel4, C.accent, 6, 8)
    act.MouseButton1Click:Connect(callback)
    return row
end

quickRow(quick, 49, "⌘", "Open script editor", "Work in the built-in editor workspace.", "OPEN", function()
    addLog("Opened script editor")
    -- Navigation is wired after the pages are declared.
    if goToPage then goToPage("Editor") end
end)
quickRow(quick, 116, "▤", "Browse snippets", "Pick a safe UI example to insert.", "BROWSE", function()
    if goToPage then goToPage("Library") end
end)

local feedText = text(activity, "[08:00:00]  AETHER workspace initialized\n[08:00:01]  Desktop layout loaded\n[08:00:02]  Waiting for input...", 8, C.muted, CODE, UDim2.fromOffset(14, 50), UDim2.new(1, -28, 1, -62))
feedText.TextYAlignment = Enum.TextYAlignment.Top
feedText.TextWrapped = true

-- EDITOR PAGE
local editor = makePage("Editor")
local editorToolbar = make("Frame", editor, {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.new(1, 0, 0, 39),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
})
round(editorToolbar, 8)
local editorMode = make("Frame", editorToolbar, {
    Position = UDim2.fromOffset(10, 7),
    Size = UDim2.fromOffset(104, 25),
    BackgroundColor3 = C.panel3,
    BorderSizePixel = 0,
})
round(editorMode, 6)
text(editorMode, "●  LUA WORKSPACE", 7, C.accent, BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
editorTabLabel = text(editorToolbar, "main.lua", 9, C.text, MED, UDim2.fromOffset(128, 0), UDim2.fromOffset(100, 39))
local tabUnderline = make("Frame", editorToolbar, {
    Position = UDim2.fromOffset(128, 36),
    Size = UDim2.fromOffset(54, 2),
    BackgroundColor3 = C.accent,
    BorderSizePixel = 0,
})
local clearBtn = button(editorToolbar, "CLEAR", UDim2.new(1, -180, 0, 6), UDim2.fromOffset(72, 27), C.panel3, C.muted, 6, 8)
local runBtn = button(editorToolbar, "▶  RUN PREVIEW", UDim2.new(1, -100, 0, 6), UDim2.fromOffset(90, 27), C.accent2, C.text, 6, 8)

local editorShell = make("Frame", editor, {
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(1, 0, 1, -80),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
})
round(editorShell, 9)
stroke(editorShell, C.line, 1, 0.25)
local fileRail = make("Frame", editorShell, {
    Size = UDim2.new(0, 145, 1, 0),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
})
round(fileRail, 9)
make("Frame", fileRail, {
    Position = UDim2.new(1, -1, 0, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = C.line,
    BorderSizePixel = 0,
})
text(fileRail, "EXPLORER", 8, C.muted, BOLD, UDim2.fromOffset(12, 12), UDim2.new(1, -24, 0, 17))
text(fileRail, "OPEN FILES", 7, C.faint, BOLD, UDim2.fromOffset(12, 43), UDim2.new(1, -24, 0, 14))
local fileButton = make("TextButton", fileRail, {
    Position = UDim2.fromOffset(8, 64),
    Size = UDim2.new(1, -16, 0, 30),
    BackgroundColor3 = C.panel4,
    Text = "  ◇   main.lua",
    TextColor3 = C.accent,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = MED,
    AutoButtonColor = false,
    BorderSizePixel = 0,
})
round(fileButton, 6)
text(fileRail, "WORKSPACE", 7, C.faint, BOLD, UDim2.fromOffset(12, 111), UDim2.new(1, -24, 0, 14))
text(fileRail, "Local editor\nNo external files", 8, C.muted, FONT, UDim2.fromOffset(12, 132), UDim2.new(1, -24, 0, 38))

local codeArea = make("Frame", editorShell, {
    Position = UDim2.fromOffset(145, 0),
    Size = UDim2.new(1, -145, 1, 0),
    BackgroundColor3 = Color3.fromRGB(9, 13, 21),
    BorderSizePixel = 0,
})
round(codeArea, 9)
local gutter = make("Frame", codeArea, {
    Size = UDim2.new(0, 40, 1, 0),
    BackgroundColor3 = Color3.fromRGB(11, 16, 25),
    BorderSizePixel = 0,
})
local gutterLine = make("Frame", codeArea, {
    Position = UDim2.fromOffset(40, 0),
    Size = UDim2.new(0, 1, 1, 0),
    BackgroundColor3 = C.line,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
})
lineNumbers = text(gutter, "1\n2\n3\n4\n5\n6\n7\n8", 10, C.faint, CODE, UDim2.fromOffset(0, 12), UDim2.new(1, -8, 1, -20), Enum.TextXAlignment.Right)
lineNumbers.TextYAlignment = Enum.TextYAlignment.Top
lineNumbers.TextWrapped = false
editorText = make("TextBox", codeArea, {
    Position = UDim2.fromOffset(53, 10),
    Size = UDim2.new(1, -64, 1, -20),
    BackgroundTransparency = 1,
    Text = "-- NEXUS AETHER / main.lua\n-- Write or paste a client-side UI snippet here.\n\nlocal message = \"Hello, Aether\"\nprint(message)\n\n-- Use RUN PREVIEW to inspect line count.\n-- This UI shell does not execute pasted code.",
    TextColor3 = Color3.fromRGB(202, 218, 237),
    TextSize = 12,
    Font = CODE,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = false,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextEditable = true,
})
editorText:GetPropertyChangedSignal("Text"):Connect(function()
    local count = 1
    for _ in string.gmatch(editorText.Text, "\n") do count += 1 end
    local nums = {}
    for i = 1, count do nums[i] = tostring(i) end
    lineNumbers.Text = table.concat(nums, "\n")
    if lineCountLabel then lineCountLabel.Text = tostring(count) .. " LINES" end
end)

local editorBottom = make("Frame", editor, {
    Position = UDim2.new(0, 0, 1, -25),
    Size = UDim2.new(1, 0, 0, 20),
    BackgroundTransparency = 1,
})
lineCountLabel = text(editorBottom, "8 LINES", 7, C.faint, BOLD, UDim2.fromOffset(4, 0), UDim2.fromOffset(70, 20))
text(editorBottom, "LUA  •  UTF-8  •  LOCAL BUFFER", 7, C.faint, BOLD, UDim2.new(1, -220, 0, 0), UDim2.fromOffset(216, 20), Enum.TextXAlignment.Right)

clearBtn.MouseButton1Click:Connect(function()
    editorText.Text = ""
    addLog("Editor buffer cleared")
    notify("Editor buffer cleared")
end)
runBtn.MouseButton1Click:Connect(function()
    local lines = 1
    for _ in string.gmatch(editorText.Text, "\n") do lines += 1 end
    addLog("Preview requested · " .. tostring(lines) .. " lines · execution disabled", "WARN")
    notify("Preview only · " .. tostring(lines) .. " lines detected")
    footerState.Text = "●  PREVIEW READY"
    footerState.TextColor3 = C.amber
end)
fileButton.MouseButton1Click:Connect(function()
    editorText:CaptureFocus()
end)

-- LIBRARY PAGE
local library = makePage("Library")
local libIntro = panel(library, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 78), nil, true)
text(libIntro, "SNIPPET LIBRARY", 8, C.accent, BOLD, UDim2.fromOffset(15, 12), UDim2.new(1, -30, 0, 14))
text(libIntro, "Small UI examples you can insert into the local editor.", 10, C.text, MED, UDim2.fromOffset(15, 32), UDim2.new(1, -30, 0, 20))

local snippetSpecs = {
    { title = "Notification sample", desc = "Simple client-side notification pattern.", code = "-- Notification sample\nlocal StarterGui = game:GetService(\"StarterGui\")\n\nprint(\"Notification example loaded\")" },
    { title = "Mouse input sample", desc = "Detect a desktop left-click input.", code = "-- Mouse input sample\nlocal UIS = game:GetService(\"UserInputService\")\n\nUIS.InputBegan:Connect(function(input, processed)\n    if processed then return end\n    if input.UserInputType == Enum.UserInputType.MouseButton1 then\n        print(\"Mouse click detected\")\n    end\nend)" },
    { title = "UI panel starter", desc = "Create a basic ScreenGui and Frame.", code = "-- UI panel starter\nlocal gui = Instance.new(\"ScreenGui\")\ngui.Name = \"MyPanel\"\n\nlocal frame = Instance.new(\"Frame\")\nframe.Size = UDim2.fromOffset(320, 220)\nframe.Parent = gui" },
    { title = "Tween sample", desc = "Animate a UI frame with TweenService.", code = "-- Tween sample\nlocal TweenService = game:GetService(\"TweenService\")\nlocal info = TweenInfo.new(0.25)\n\n-- tween:Play() after creating a target object" },
}

for i, spec in ipairs(snippetSpecs) do
    local col = (i - 1) % 2
    local row = math.floor((i - 1) / 2)
    local p = panel(library, UDim2.fromOffset(col * 366, 91 + row * 151), UDim2.fromOffset(352, 137), nil, true)
    text(p, spec.title, 11, C.text, BOLD, UDim2.fromOffset(14, 12), UDim2.new(1, -28, 0, 19))
    text(p, spec.desc, 8, C.muted, FONT, UDim2.fromOffset(14, 36), UDim2.new(1, -28, 0, 26))
    local tag = make("Frame", p, {
        Position = UDim2.fromOffset(14, 76),
        Size = UDim2.fromOffset(76, 19),
        BackgroundColor3 = C.panel3,
        BorderSizePixel = 0,
    })
    round(tag, 5)
    text(tag, "LUA SNIPPET", 7, C.accent, BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
    local insert = button(p, "INSERT", UDim2.new(1, -88, 1, -37), UDim2.fromOffset(74, 25), C.accent2, C.text, 6, 8)
    insert.MouseButton1Click:Connect(function()
        editorText.Text = spec.code
        addLog("Inserted snippet: " .. spec.title)
        notify("Snippet inserted into editor")
        if goToPage then goToPage("Editor") end
    end)
end

-- SETTINGS PAGE
local settings = makePage("Settings")
local themePanel = panel(settings, UDim2.fromOffset(0, 0), UDim2.fromOffset(350, 210), "ACCENT THEME")
local behaviorPanel = panel(settings, UDim2.fromOffset(366, 0), UDim2.fromOffset(362, 210), "INTERFACE BEHAVIOR")
local displayPanel = panel(settings, UDim2.fromOffset(0, 224), UDim2.new(1, 0, 0, 116), "DISPLAY SCALE")
text(themePanel, "Choose a color profile for the workspace.", 8, C.muted, FONT, UDim2.fromOffset(14, 48), UDim2.new(1, -28, 0, 18))

local themeDefs = {
    { "CYAN", Color3.fromRGB(72, 194, 255), Color3.fromRGB(73, 125, 255) },
    { "VIOLET", Color3.fromRGB(174, 133, 255), Color3.fromRGB(111, 103, 255) },
    { "MINT", Color3.fromRGB(77, 218, 159), Color3.fromRGB(39, 156, 157) },
    { "AMBER", Color3.fromRGB(255, 190, 92), Color3.fromRGB(255, 123, 82) },
}

local themeTargets = { logo, accentRail, heroGlow, tabUnderline }
local function setTheme(def)
    activeTheme = def[1]
    C.accent, C.accent2 = def[2], def[3]
    for _, obj in ipairs(themeTargets) do
        if obj and obj.Parent then tween(obj, 0.2, { BackgroundColor3 = C.accent }) end
    end
    logoGlyph.TextColor3 = C.bg
    topStatus.BackgroundColor3 = C.panel2
    runBtn.BackgroundColor3 = C.accent2
    scaleFill.BackgroundColor3 = C.accent
    logFrame.ScrollBarImageColor3 = C.accent
    for _, navData in pairs(navItems) do
        navData.glyph.TextColor3 = navData.name == activePage and C.accent or C.muted
        if navData.indicator then navData.indicator.BackgroundColor3 = C.accent end
    end
    notify(def[1] .. " theme selected")
    addLog("Theme changed to " .. def[1])
end

for i, def in ipairs(themeDefs) do
    local y = 76 + (i - 1) * 29
    local swatch = make("TextButton", themePanel, {
        Position = UDim2.fromOffset(14, y),
        Size = UDim2.fromOffset(26, 21),
        BackgroundColor3 = def[2],
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    })
    round(swatch, 6)
    text(themePanel, def[1], 8, C.text, MED, UDim2.fromOffset(51, y - 1), UDim2.fromOffset(90, 23))
    local chosen = button(themePanel, "APPLY", UDim2.new(1, -75, 0, y - 1), UDim2.fromOffset(60, 22), C.panel3, C.muted, 5, 7)
    local function apply() setTheme(def) end
    swatch.MouseButton1Click:Connect(apply)
    chosen.MouseButton1Click:Connect(apply)
end

local function settingsToggle(parent, y, titleText, detail, initial, onChanged)
    local row = make("Frame", parent, {
        Position = UDim2.fromOffset(12, y),
        Size = UDim2.new(1, -24, 0, 43),
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
    })
    round(row, 7)
    text(row, titleText, 9, C.text, MED, UDim2.fromOffset(10, 5), UDim2.new(1, -70, 0, 15))
    text(row, detail, 7, C.muted, FONT, UDim2.fromOffset(10, 21), UDim2.new(1, -70, 0, 13))
    local enabled = initial
    local toggle = make("TextButton", row, {
        Position = UDim2.new(1, -49, 0.5, -10),
        Size = UDim2.fromOffset(38, 20),
        BackgroundColor3 = enabled and C.accent2 or C.panel4,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
    })
    round(toggle, 10)
    local knob = make("Frame", toggle, {
        Position = UDim2.new(0, enabled and 20 or 3, 0, 3),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = enabled and C.text or C.muted,
        BorderSizePixel = 0,
    })
    round(knob, 8)
    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        tween(toggle, 0.14, { BackgroundColor3 = enabled and C.accent2 or C.panel4 })
        tween(knob, 0.14, { Position = UDim2.new(0, enabled and 20 or 3, 0, 3) })
        if onChanged then onChanged(enabled) end
    end)
end

settingsToggle(behaviorPanel, 49, "RightShift visibility", "Global window show / hide shortcut.", true, function(v)
    hotkeyEnabled = v
    addLog("RightShift shortcut " .. (v and "enabled" or "disabled"))
end)
settingsToggle(behaviorPanel, 98, "Show notifications", "Display small action toasts.", true, function(v)
    showHints = v
    addLog("Notifications " .. (v and "enabled" or "disabled"))
end)
settingsToggle(behaviorPanel, 147, "Draggable window", "Move the app from the titlebar.", true, function(v)
    dragEnabled = v
    addLog("Window dragging " .. (v and "enabled" or "disabled"))
end)

text(displayPanel, "Window scale", 9, C.text, MED, UDim2.fromOffset(14, 49), UDim2.fromOffset(110, 20))
local scaleValueLabel = text(displayPanel, "100%", 9, C.accent, BOLD, UDim2.new(1, -64, 0, 49), UDim2.fromOffset(48, 20), Enum.TextXAlignment.Right)
local scaleTrack = make("Frame", displayPanel, {
    Position = UDim2.fromOffset(140, 57),
    Size = UDim2.new(1, -225, 0, 5),
    BackgroundColor3 = C.panel4,
    BorderSizePixel = 0,
})
round(scaleTrack, 4)
local scaleFill = make("Frame", scaleTrack, {
    Size = UDim2.new(0.5, 0, 1, 0),
    BackgroundColor3 = C.accent,
    BorderSizePixel = 0,
})
round(scaleFill, 4)
local scaleKnob = make("Frame", scaleTrack, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(13, 13),
    BackgroundColor3 = C.text,
    BorderSizePixel = 0,
})
round(scaleKnob, 7)
local scaling = false
local function setScaleFromX(x)
    local a = math.clamp((x - scaleTrack.AbsolutePosition.X) / math.max(1, scaleTrack.AbsoluteSize.X), 0, 1)
    scaleValue = math.floor(80 + a * 40 + 0.5)
    uiScale.Scale = scaleValue / 100
    scaleFill.Size = UDim2.new(a, 0, 1, 0)
    scaleKnob.Position = UDim2.new(a, 0, 0.5, 0)
    scaleValueLabel.Text = tostring(scaleValue) .. "%"
end
scaleTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        scaling = true
        setScaleFromX(input.Position.X)
    end
end)

-- CONSOLE PAGE
local console = makePage("Console")
local consolePanel = panel(console, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0), "LOCAL EVENT STREAM")
local consoleStatus = make("Frame", consolePanel, {
    Position = UDim2.new(1, -111, 0, 10),
    Size = UDim2.fromOffset(95, 19),
    BackgroundColor3 = C.panel3,
    BorderSizePixel = 0,
})
round(consoleStatus, 6)
text(consoleStatus, "●  LIVE LOG", 7, C.green, BOLD, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
local logFrame = make("ScrollingFrame", consolePanel, {
    Position = UDim2.fromOffset(12, 47),
    Size = UDim2.new(1, -24, 1, -102),
    BackgroundColor3 = Color3.fromRGB(7, 10, 16),
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
round(logFrame, 7)
pad(logFrame, 12, 10, 10, 10)
local logText = text(logFrame, "[BOOT]  AETHER console initialized", 9, C.green, CODE, UDim2.new(), UDim2.new(1, -8, 0, 20))
logText.TextYAlignment = Enum.TextYAlignment.Top
logText.TextWrapped = true
logText.AutomaticSize = Enum.AutomaticSize.Y
local clearLog = button(consolePanel, "CLEAR LOG", UDim2.new(1, -105, 1, -43), UDim2.fromOffset(91, 27), C.panel3, C.text, 6, 8)
local sampleLog = button(consolePanel, "ADD TEST EVENT", UDim2.new(0, 12, 1, -43), UDim2.fromOffset(112, 27), C.accent2, C.text, 6, 8)

local function refreshConsole()
    local rows = {}
    for i, item in ipairs(logItems) do
        rows[i] = item.line
    end
    logText.Text = #rows > 0 and table.concat(rows, "\n") or "[INFO]  No events recorded."
end
consoleRefresh = refreshConsole
clearLog.MouseButton1Click:Connect(function()
    table.clear(logItems)
    refreshConsole()
    notify("Console cleared")
end)
sampleLog.MouseButton1Click:Connect(function()
    addLog("Diagnostic event generated", "TEST")
    notify("Test event added")
end)

-- Navigation
local navSpecs = {
    { name = "Home", glyph = "⌂", desc = "A clean overview of your workspace." },
    { name = "Editor", glyph = "⌘", desc = "Write and preview a local code buffer." },
    { name = "Library", glyph = "▤", desc = "Insert small client-side UI examples." },
    { name = "Settings", glyph = "⚙", desc = "Customize the Aether desktop interface." },
    { name = "Console", glyph = ">_", desc = "Review local interface events and diagnostics." },
}

goToPage = function(name)
    if not pages[name] then return end
    activePage = name
    for pageName, frame in pairs(pages) do
        frame.Visible = pageName == name
    end
    local descriptions = {}
    for _, spec in ipairs(navSpecs) do descriptions[spec.name] = spec.desc end
    headerTitle.Text = name == "Home" and "Dashboard" or name
    headerDesc.Text = descriptions[name] or ""
    for navName, item in pairs(navItems) do
        local selected = navName == name
        tween(item.frame, 0.14, { BackgroundColor3 = selected and C.panel3 or C.panel })
        tween(item.indicator, 0.14, { BackgroundTransparency = selected and 0 or 1 })
        item.title.TextColor3 = selected and C.text or C.muted
        item.glyph.TextColor3 = selected and C.accent or C.faint
    end
    addLog("Opened " .. name .. " page")
end

for index, spec in ipairs(navSpecs) do
    local nav = make("TextButton", navArea, {
        Name = spec.name .. "Nav",
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = C.panel,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        LayoutOrder = index,
    })
    round(nav, 7)
    local indicator = make("Frame", nav, {
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.fromOffset(3, 22),
        BackgroundColor3 = C.accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    })
    round(indicator, 2)
    local glyph = text(nav, spec.glyph, 14, C.faint, BOLD, UDim2.fromOffset(11, 0), UDim2.fromOffset(25, 38), Enum.TextXAlignment.Center)
    local titleLabel = text(nav, spec.name, 10, C.muted, MED, UDim2.fromOffset(46, 0), UDim2.new(1, -54, 1, 0))
    navItems[spec.name] = { name = spec.name, frame = nav, indicator = indicator, glyph = glyph, title = titleLabel }
    nav.MouseEnter:Connect(function()
        if activePage ~= spec.name then tween(nav, 0.12, { BackgroundColor3 = C.panel2 }) end
    end)
    nav.MouseLeave:Connect(function()
        if activePage ~= spec.name then tween(nav, 0.12, { BackgroundColor3 = C.panel }) end
    end)
    nav.MouseButton1Click:Connect(function() goToPage(spec.name) end)
end

-- Keep footer/status in sync and initialize.
setFooter = function(message, color)
    footerState.Text = "●  " .. message
    footerState.TextColor3 = color or C.green
end

-- Dragging and scaling input.
local dragging = false
local dragOrigin, windowOrigin
local function beginDrag(input)
    if not dragEnabled then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragOrigin = input.Position
        windowOrigin = window.Position
    end
end
topbar.InputBegan:Connect(beginDrag)
topbar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

local inputChanged = UserInputService.InputChanged:Connect(function(input)
    if scaling and input.UserInputType == Enum.UserInputType.MouseMovement then
        setScaleFromX(input.Position.X)
    end
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragOrigin
        local nextPos = UDim2.new(windowOrigin.X.Scale, windowOrigin.X.Offset + delta.X, windowOrigin.Y.Scale, windowOrigin.Y.Offset + delta.Y)
        window.Position = nextPos
        shadow.Position = UDim2.new(nextPos.X.Scale, nextPos.X.Offset + 7, nextPos.Y.Scale, nextPos.Y.Offset + 10)
    end
end)
table.insert(connections, inputChanged)

local inputEnded = UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        scaling = false
    end
end)
table.insert(connections, inputEnded)

local minimizedSize = UDim2.fromOffset(996, 54)
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    statusbar.Visible = not minimized
    accentRail.Visible = true
    tween(window, 0.18, { Size = minimized and minimizedSize or UDim2.fromOffset(996, 662) })
    tween(shadow, 0.18, { Size = minimized and UDim2.fromOffset(1000, 58) or UDim2.fromOffset(1000, 670) })
    minimize.Text = minimized and "□" or "–"
end)

close.MouseButton1Click:Connect(function()
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    screen:Destroy()
end)

local hotkeyConnection = UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift and hotkeyEnabled then
        window.Visible = not window.Visible
        shadow.Visible = window.Visible
    end
    if input.KeyCode == Enum.KeyCode.Return and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and activePage == "Editor" then
        addLog("Preview shortcut requested · execution disabled", "WARN")
        notify("Preview only · no code execution")
        setFooter("PREVIEW READY", C.amber)
    end
end)
table.insert(connections, hotkeyConnection)

-- UI-only startup logs.
goToPage("Home")
addLog("Aether UI modules initialized", "BOOT")
addLog("Local editor ready · execution engine not connected", "INFO")
notify("NEXUS AETHER loaded  •  RightShift to toggle")
setFooter("READY", C.green)

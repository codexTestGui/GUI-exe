local Library = (function()
    if not game:IsLoaded() then game.Loaded:Wait() end

    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local HttpService = game:GetService("HttpService")

    local Player = Players.LocalPlayer
    local GuiParent
    pcall(function()
        if gethui then GuiParent = gethui() end
    end)
    if not GuiParent then
        GuiParent = Player:WaitForChild("PlayerGui")
    end

    local Settings = {
        Title      = "VexReal",
        Subtitle   = "Precision Interface",
        Logo       = "http://www.roblox.com/asset/?id=9681970193",
        Accent     = Color3.fromRGB(92, 198, 255),
        ToggleKey  = Enum.KeyCode.RightControl,
        Intro      = true,
        ConfigFile = "vexreal.config",
        LegacyFile = "phuocdepzai.config",
    }

    local Theme = {
        Bg      = Color3.fromRGB(14, 16, 20),
        Sidebar = Color3.fromRGB(18, 21, 26),
        Card    = Color3.fromRGB(22, 25, 31),
        Item    = Color3.fromRGB(29, 33, 41),
        Hover   = Color3.fromRGB(37, 42, 52),
        Input   = Color3.fromRGB(16, 18, 23),
        Line    = Color3.fromRGB(45, 50, 61),
        Off     = Color3.fromRGB(58, 64, 76),
        Text    = Color3.fromRGB(236, 240, 245),
        Muted   = Color3.fromRGB(144, 152, 166),
    }

    local AllData = {}
    pcall(function()
        if readfile then
            local raw
            if isfile and isfile(Settings.ConfigFile) then
                raw = readfile(Settings.ConfigFile)
            elseif isfile and isfile(Settings.LegacyFile) then
                raw = readfile(Settings.LegacyFile)
            else
                local ok, res = pcall(readfile, Settings.ConfigFile)
                if ok then raw = res end
            end
            if raw then
                local data = HttpService:JSONDecode(raw)
                if type(data) == "table" then AllData = data end
            end
        end
    end)

    local AccountKey = tostring(Player.UserId)
    if type(AllData[AccountKey]) ~= "table" then AllData[AccountKey] = {} end
    local Saved = AllData[AccountKey]

    local savePending = false
    local function setConfig(key, value)
        Saved[key] = value
        if savePending then return end
        savePending = true
        task.delay(0.4, function()
            savePending = false
            pcall(function()
                if writefile then
                    writefile(Settings.ConfigFile, HttpService:JSONEncode(AllData))
                end
            end)
        end)
    end

    local function getConfig(key, default)
        if Saved[key] ~= nil then return Saved[key] end
        return default
    end

    local viMap = {
        ["á"]="a",["à"]="a",["ả"]="a",["ã"]="a",["ạ"]="a",["ă"]="a",["ắ"]="a",["ằ"]="a",["ẳ"]="a",["ẵ"]="a",["ặ"]="a",["â"]="a",["ấ"]="a",["ầ"]="a",["ẩ"]="a",["ẫ"]="a",["ậ"]="a",
        ["Á"]="a",["À"]="a",["Ả"]="a",["Ã"]="a",["Ạ"]="a",["Ă"]="a",["Ắ"]="a",["Ằ"]="a",["Ẳ"]="a",["Ẵ"]="a",["Ặ"]="a",["Â"]="a",["Ấ"]="a",["Ầ"]="a",["Ẩ"]="a",["Ẫ"]="a",["Ậ"]="a",
        ["đ"]="d",["Đ"]="d",
        ["é"]="e",["è"]="e",["ẻ"]="e",["ẽ"]="e",["ẹ"]="e",["ê"]="e",["ế"]="e",["ề"]="e",["ể"]="e",["ễ"]="e",["ệ"]="e",
        ["É"]="e",["È"]="e",["Ẻ"]="e",["Ẽ"]="e",["Ẹ"]="e",["Ê"]="e",["Ế"]="e",["Ề"]="e",["Ể"]="e",["Ễ"]="e",["Ệ"]="e",
        ["í"]="i",["ì"]="i",["ỉ"]="i",["ĩ"]="i",["ị"]="i",["Í"]="i",["Ì"]="i",["Ỉ"]="i",["Ĩ"]="i",["Ị"]="i",
        ["ó"]="o",["ò"]="o",["ỏ"]="o",["õ"]="o",["ọ"]="o",["ô"]="o",["ố"]="o",["ồ"]="o",["ổ"]="o",["ỗ"]="o",["ộ"]="o",["ơ"]="o",["ớ"]="o",["ờ"]="o",["ở"]="o",["ỡ"]="o",["ợ"]="o",
        ["Ó"]="o",["Ò"]="o",["Ỏ"]="o",["Õ"]="o",["Ọ"]="o",["Ô"]="o",["Ố"]="o",["Ồ"]="o",["Ổ"]="o",["Ỗ"]="o",["Ộ"]="o",["Ơ"]="o",["Ớ"]="o",["Ờ"]="o",["Ở"]="o",["Ỡ"]="o",["Ợ"]="o",
        ["ú"]="u",["ù"]="u",["ủ"]="u",["ũ"]="u",["ụ"]="u",["ư"]="u",["ứ"]="u",["ừ"]="u",["ử"]="u",["ữ"]="u",["ự"]="u",
        ["Ú"]="u",["Ù"]="u",["Ủ"]="u",["Ũ"]="u",["Ụ"]="u",["Ư"]="u",["Ứ"]="u",["Ừ"]="u",["Ử"]="u",["Ữ"]="u",["Ự"]="u",
        ["ý"]="y",["ỳ"]="y",["ỷ"]="y",["ỹ"]="y",["ỵ"]="y",["Ý"]="y",["Ỳ"]="y",["Ỷ"]="y",["Ỹ"]="y",["Ỵ"]="y",
    }

    local function foldText(str)
        local s = tostring(str or ""):lower()
        return (s:gsub("[%z\1-\127\194-\244][\128-\191]*", function(ch)
            return viMap[ch] or ch
        end))
    end

    local function new(class, props, children)
        local obj = Instance.new(class)
        if obj:IsA("GuiObject") then obj.BorderSizePixel = 0 end
        for key, value in pairs(props or {}) do
            if key ~= "Parent" then obj[key] = value end
        end
        for _, child in ipairs(children or {}) do child.Parent = obj end
        if props and props.Parent then obj.Parent = props.Parent end
        return obj
    end

    local function merge(base, props)
        for key, value in pairs(props) do base[key] = value end
        return base
    end

    local function corner(radius)
        return new("UICorner", { CornerRadius = UDim.new(0, radius or 6) })
    end

    local function stroke(color, transparency, thickness)
        return new("UIStroke", {
            Color = color or Theme.Line,
            Transparency = transparency or 0,
            Thickness = thickness or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end

    local function padding(top, right, bottom, left)
        return new("UIPadding", {
            PaddingTop = UDim.new(0, top),
            PaddingRight = UDim.new(0, right or top),
            PaddingBottom = UDim.new(0, bottom or top),
            PaddingLeft = UDim.new(0, left or right or top),
        })
    end

    local function vlist(gap)
        return new("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder })
    end

    local function label(props, children)
        return new("TextLabel", merge({
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = Theme.Text,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, props), children)
    end

    local function button(props, children)
        return new("TextButton", merge({
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = Theme.Item,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            TextColor3 = Theme.Text,
        }, props), children)
    end

    local function textbox(props, children)
        return new("TextBox", merge({
            Text = "",
            ClearTextOnFocus = false,
            BackgroundColor3 = Theme.Input,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextColor3 = Theme.Text,
            PlaceholderColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClipsDescendants = true,
        }, props), children)
    end

    local function scroller(props)
        return new("ScrollingFrame", merge({
            BackgroundTransparency = 1,
            CanvasSize = UDim2.new(),
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Off,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }, props))
    end

    local function tween(obj, time, goal, style, direction)
        local info = TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
        local t = TweenService:Create(obj, info, goal)
        t:Play()
        return t
    end

    local function fire(callback, ...)
        if callback then task.spawn(callback, ...) end
    end

    local function hover(obj, normal, over)
        obj.MouseEnter:Connect(function() tween(obj, 0.14, { BackgroundColor3 = over }) end)
        obj.MouseLeave:Connect(function() tween(obj, 0.14, { BackgroundColor3 = normal }) end)
    end

    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch
    end

    local Library = {}

    local toastHolder
    local toastCount = 0

    function Library:AddNotify(info)
        info = info or {}
        local duration = tonumber(info.Time) or 4.5

        if not (toastHolder and toastHolder.Parent) then
            local old = GuiParent:FindFirstChild("VexRealNotify")
            if old then old:Destroy() end
            local gui = new("ScreenGui", {
                Name = "VexRealNotify",
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                DisplayOrder = 1002,
                Parent = GuiParent,
            })
            toastHolder = new("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -14, 1, -14),
                Size = UDim2.new(0, 276, 1, -28),
                Parent = gui,
            }, {
                new("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Bottom,
                }),
            })
        end

        toastCount = toastCount + 1
        local slot = new("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = toastCount,
            Parent = toastHolder,
        })
        local card = button({
            BackgroundColor3 = Theme.Card,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Position = UDim2.new(1.2, 0, 0, 0),
            ClipsDescendants = true,
            Parent = slot,
        }, { corner(8), stroke(Theme.Line, 0.15) })

        local body = new("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = card,
        }, { padding(10, 12, 10, 14), vlist(4) })

        new("Frame", {
            BackgroundColor3 = Settings.Accent,
            Size = UDim2.new(0, 3, 1, 0),
            Parent = card,
        })

        label({
            Text = tostring(info.Title or Settings.Title),
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            Size = UDim2.new(1, 0, 0, 16),
            LayoutOrder = 1,
            Parent = body,
        })
        label({
            Text = tostring(info.Content or ""),
            TextSize = 12,
            TextColor3 = Theme.Muted,
            TextWrapped = true,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 2,
            Parent = body,
        })

        local rail = new("Frame", {
            BackgroundColor3 = Theme.Line,
            Size = UDim2.new(1, 0, 0, 2),
            LayoutOrder = 3,
            Parent = body,
        }, { corner(1) })
        local timer = new("Frame", {
            BackgroundColor3 = Settings.Accent,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = rail,
        }, { corner(1) })

        local closed = false
        local function close()
            if closed then return end
            closed = true
            tween(card, 0.2, { Position = UDim2.new(1.2, 0, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.22, function() slot:Destroy() end)
        end
        card.Activated:Connect(close)
        tween(card, 0.3, { Position = UDim2.new() }, Enum.EasingStyle.Quint)
        tween(timer, duration, { Size = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Linear)
        task.delay(duration, close)
        return { Close = close }
    end

    local function playIntro(gui, title, tabNames, done)
        local center = Enum.TextXAlignment.Center
        local accent = Settings.Accent
        local startedAt = os.clock()

        local overlay = button({
            BackgroundColor3 = Color3.fromRGB(7, 8, 11),
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 50,
            Parent = gui,
        })

        local stage = new("CanvasGroup", {
            BackgroundColor3 = Theme.Card,
            GroupTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(370, 206),
            ClipsDescendants = true,
            Parent = overlay,
        }, { corner(14) })

        local stageScale = new("UIScale", { Scale = 0.9, Parent = stage })
        local cardStroke = stroke(Theme.Line, 0.1, 1.2)
        cardStroke.Parent = stage

        local sheen = new("Frame", {
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.94,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 2,
            Parent = stage,
        }, {
            new("UIGradient", {
                Rotation = 25,
                Offset = Vector2.new(-1.2, 0),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.45, 0.88),
                    NumberSequenceKeypoint.new(0.5, 0.65),
                    NumberSequenceKeypoint.new(0.55, 0.88),
                    NumberSequenceKeypoint.new(1, 1),
                }),
            }),
        })
        local sheenGrad = sheen:FindFirstChildOfClass("UIGradient")

        local topBar = new("Frame", {
            BackgroundColor3 = accent,
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = UDim2.new(0, 0, 0, 2),
            ZIndex = 3,
            Parent = stage,
        })

        local emblemRing = new("Frame", {
            BackgroundColor3 = Theme.Item,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, 56),
            Size = UDim2.fromOffset(38, 38),
            ZIndex = 3,
            Parent = stage,
        }, { corner(16), stroke(accent, 0.35, 1.5) })

        local logo = new("ImageLabel", {
            BackgroundTransparency = 1,
            Image = Settings.Logo,
            ImageTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(48, 48),
            ZIndex = 4,
            Parent = emblemRing,
        }, { corner(12) })

        local displayTitle = string.upper(title)
        local titleLabel = label({
            Text = displayTitle,
            Font = Enum.Font.GothamBold,
            TextSize = 24,
            TextXAlignment = center,
            Position = UDim2.fromOffset(0, 96),
            Size = UDim2.new(1, 0, 0, 28),
            MaxVisibleGraphemes = 0,
            ZIndex = 3,
            Parent = stage,
        })

        local subLabel = label({
            Text = Settings.Subtitle,
            TextSize = 11,
            TextColor3 = Theme.Muted,
            TextTransparency = 1,
            TextXAlignment = center,
            Position = UDim2.fromOffset(0, 124),
            Size = UDim2.new(1, 0, 0, 16),
            ZIndex = 3,
            Parent = stage,
        })

        local infoRow = new("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(28, 154),
            Size = UDim2.new(1, -56, 0, 16),
            ZIndex = 3,
            Parent = stage,
        })
        local status = label({
            Text = "Khởi tạo hệ thống...",
            TextSize = 11,
            TextColor3 = Theme.Muted,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Size = UDim2.new(0.75, 0, 1, 0),
            ZIndex = 3,
            Parent = infoRow,
        })
        local pct = label({
            Text = "0%",
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = accent,
            TextXAlignment = Enum.TextXAlignment.Right,
            Position = UDim2.fromScale(0.75, 0),
            Size = UDim2.fromScale(0.25, 1),
            ZIndex = 3,
            Parent = infoRow,
        })

        local rail = new("Frame", {
            BackgroundColor3 = Theme.Line,
            Position = UDim2.fromOffset(28, 176),
            Size = UDim2.new(1, -56, 0, 4),
            ClipsDescendants = true,
            ZIndex = 3,
            Parent = stage,
        }, { corner(2) })
        local fill = new("Frame", {
            BackgroundColor3 = accent,
            Size = UDim2.fromScale(0, 1),
            ZIndex = 3,
            Parent = rail,
        }, { corner(2) })

        local hint = label({
            Text = "Chạm hoặc nhấn Space để bỏ qua",
            TextSize = 11,
            TextColor3 = Theme.Muted,
            TextTransparency = 1,
            TextXAlignment = center,
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -22),
            Size = UDim2.fromOffset(240, 16),
            ZIndex = 51,
            Parent = overlay,
        })

        local skipped = false
        local skipConn
        overlay.Activated:Connect(function() skipped = true end)
        skipConn = UserInputService.InputBegan:Connect(function(i, processed)
            if not processed and (i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.Return) then
                skipped = true
            end
        end)

        local function waitUntil(targetSeconds)
            while not skipped and (os.clock() - startedAt) < targetSeconds do
                task.wait()
            end
        end

        -- 0.0s - 0.7s: Dark scrim + card frame reveal
        tween(overlay, 0.45, { BackgroundTransparency = 0.14 })
        tween(stage, 0.45, { GroupTransparency = 0 })
        tween(stageScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Quint)
        tween(topBar, 0.65, { Size = UDim2.new(1, 0, 0, 2) }, Enum.EasingStyle.Quint)
        tween(hint, 0.6, { TextTransparency = 0.25 })
        waitUntil(0.55)

        -- 0.55s - 1.45s: Emblem spring + brand reveal
        tween(emblemRing, 0.6, { Size = UDim2.fromOffset(62, 62) }, Enum.EasingStyle.Back)
        tween(logo, 0.5, { ImageTransparency = 0 })
        waitUntil(0.9)
        tween(titleLabel, 0.48, { MaxVisibleGraphemes = utf8.len(displayTitle) }, Enum.EasingStyle.Linear)
        tween(subLabel, 0.45, { TextTransparency = 0 })
        if sheenGrad then
            tween(sheenGrad, 0.7, { Offset = Vector2.new(1.2, 0) }, Enum.EasingStyle.Quad)
        end
        waitUntil(1.5)

        -- 1.5s - 3.9s: Dynamic module showcase across all tabs (~2.4s)
        local totalTabs = math.max(#tabNames, 1)
        local perTab = 2.35 / totalTabs
        for index, tabName in ipairs(tabNames) do
            if skipped then break end
            local ratio = index / totalTabs
            status.Text = string.format("Đang tải [%02d/%02d]: %s", index, totalTabs, tabName)
            pct.Text = string.format("%d%%", math.floor(ratio * 100))
            tween(fill, math.max(perTab * 0.85, 0.08), { Size = UDim2.fromScale(ratio, 1) }, Enum.EasingStyle.Quad)
            waitUntil(1.5 + index * perTab)
        end

        titleLabel.MaxVisibleGraphemes = -1

        -- 3.9s - 4.55s: 100% Ready state + crisp sweep
        if not skipped then
            fill.Size = UDim2.fromScale(1, 1)
            pct.Text = "100%"
            status.Text = "Sẵn sàng"
            status.TextColor3 = Theme.Text
            tween(cardStroke, 0.3, { Color = accent, Transparency = 0.25 })
            if sheenGrad then
                sheenGrad.Offset = Vector2.new(-1.2, 0)
                tween(sheenGrad, 0.6, { Offset = Vector2.new(1.2, 0) }, Enum.EasingStyle.Quad)
            end
            waitUntil(4.55)
        end

        -- 4.55s - 5.0s: Exit transition into main UI
        if skipConn then skipConn:Disconnect() end
        tween(stageScale, 0.32, { Scale = 0.96 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(stage, 0.32, { GroupTransparency = 1 })
        tween(hint, 0.2, { TextTransparency = 1 })
        tween(overlay, 0.38, { BackgroundTransparency = 1 })
        task.wait(0.28)
        done()
        task.delay(0.2, function() overlay:Destroy() end)
    end

    function Library:AddWindows(config)
        config = config or {}
        local title = tostring(config.Title or Settings.Title)
        local accent = Settings.Accent
        local WIDTH, HEIGHT = 640, 420

        local old = GuiParent:FindFirstChild("VexRealUI")
        if old then old:Destroy() end
        local oldLegacy = GuiParent:FindFirstChild("PhuocHubUI")
        if oldLegacy then oldLegacy:Destroy() end

        local gui = new("ScreenGui", {
            Name = "VexRealUI",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            DisplayOrder = 1000,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Parent = GuiParent,
        })

        local connections = {}
        local function connect(signal, fn)
            table.insert(connections, signal:Connect(fn))
        end
        gui.Destroying:Connect(function()
            for _, c in ipairs(connections) do c:Disconnect() end
        end)

        local drag
        local function startDrag(press, move, stop)
            if drag and drag.stop then drag.stop() end
            drag = { press = press, move = move, stop = stop }
        end
        connect(UserInputService.InputChanged, function(i)
            if not drag then return end
            local mouseDrag = drag.press.UserInputType == Enum.UserInputType.MouseButton1
            if i == drag.press or (mouseDrag and i.UserInputType == Enum.UserInputType.MouseMovement) then
                drag.move(i.Position)
            end
        end)
        connect(UserInputService.InputEnded, function(i)
            if not drag then return end
            local mouseDrag = drag.press.UserInputType == Enum.UserInputType.MouseButton1
            if i == drag.press or (mouseDrag and i.UserInputType == Enum.UserInputType.MouseButton1) then
                local stop = drag.stop
                drag = nil
                if stop then stop() end
            end
        end)

        local camera = workspace.CurrentCamera
        local function fitScale()
            local v = camera and camera.ViewportSize or Vector2.new(1280, 720)
            return math.max(0.5, math.min(1, (v.X - 24) / WIDTH, (v.Y - 24) / HEIGHT))
        end

        local window = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(WIDTH, HEIGHT),
            BackgroundColor3 = Theme.Bg,
            ClipsDescendants = true,
            Active = true,
            Visible = false,
            Parent = gui,
        }, { corner(10), stroke(Theme.Line, 0.1) })
        local scale = new("UIScale", { Scale = fitScale(), Parent = window })

        local function autoCanvas(scroll, layout)
            local function update()
                scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y / scale.Scale + 18)
            end
            layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
            update()
        end

        -- Header (46px)
        local header = new("Frame", {
            BackgroundColor3 = Theme.Sidebar,
            Size = UDim2.new(1, 0, 0, 46),
            Parent = window,
        })
        local grip = new("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -270, 1, 0),
            Active = true,
            Parent = header,
        })
        new("ImageLabel", {
            BackgroundTransparency = 1,
            Image = Settings.Logo,
            Position = UDim2.fromOffset(12, 10),
            Size = UDim2.fromOffset(26, 26),
            Parent = grip,
        }, { corner(6), stroke(Theme.Line, 0.2) })

        local brandLabel = label({
            Text = title,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            Position = UDim2.fromOffset(46, 0),
            Size = UDim2.new(0, 74, 1, 0),
            Parent = grip,
        })
        local crumbSlash = label({
            Text = "/",
            TextSize = 13,
            TextColor3 = Theme.Off,
            Position = UDim2.fromOffset(120, 0),
            Size = UDim2.new(0, 12, 1, 0),
            Parent = grip,
        })
        local activeTabLabel = label({
            Text = "Status",
            TextSize = 12,
            TextColor3 = Theme.Muted,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(134, 0),
            Size = UDim2.new(1, -140, 1, 0),
            Parent = grip,
        })

        local function syncHeaderLabels()
            local brandW = math.min(brandLabel.TextBounds.X + 8, 160)
            brandLabel.Size = UDim2.new(0, brandW, 1, 0)
            crumbSlash.Position = UDim2.fromOffset(46 + brandW, 0)
            activeTabLabel.Position = UDim2.fromOffset(60 + brandW, 0)
            activeTabLabel.Size = UDim2.new(1, -(66 + brandW), 1, 0)
        end
        syncHeaderLabels()

        local searchWrap = new("Frame", {
            BackgroundColor3 = Theme.Input,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -46, 0.5, 0),
            Size = UDim2.fromOffset(206, 28),
            Parent = header,
        }, { corner(7) })
        local searchStroke = stroke(Theme.Line, 0.1)
        searchStroke.Parent = searchWrap

        local search = textbox({
            PlaceholderText = "Tìm chức năng...",
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -34, 1, 0),
            Parent = searchWrap,
        })
        local clearSearch = button({
            Text = "x",
            TextSize = 12,
            TextColor3 = Theme.Muted,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -4, 0.5, 0),
            Size = UDim2.fromOffset(22, 22),
            Visible = false,
            Parent = searchWrap,
        })
        clearSearch.Activated:Connect(function() search.Text = "" end)
        search.Focused:Connect(function() tween(searchStroke, 0.15, { Color = accent, Transparency = 0.15 }) end)
        search.FocusLost:Connect(function() tween(searchStroke, 0.15, { Color = Theme.Line, Transparency = 0.1 }) end)

        local hideButton = button({
            Text = "–",
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            TextColor3 = Theme.Muted,
            BackgroundColor3 = Theme.Card,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(28, 28),
            Parent = header,
        }, { corner(7), stroke(Theme.Line, 0.2) })
        hover(hideButton, Theme.Card, Theme.Hover)

        new("Frame", {
            BackgroundColor3 = Theme.Line,
            Position = UDim2.fromOffset(0, 46),
            Size = UDim2.new(1, 0, 0, 1),
            Parent = window,
        })

        -- Sidebar (146px)
        local SIDE_W = 146
        local sidebarPanel = new("Frame", {
            BackgroundColor3 = Theme.Sidebar,
            Position = UDim2.fromOffset(0, 47),
            Size = UDim2.new(0, SIDE_W, 1, -47),
            Parent = window,
        })
        local sidebar = scroller({
            Size = UDim2.new(1, 0, 1, -46),
            ScrollBarThickness = 0,
            Parent = sidebarPanel,
        })
        local sideLayout = vlist(3)
        sideLayout.Parent = sidebar
        padding(8, 8).Parent = sidebar
        autoCanvas(sidebar, sideLayout)

        new("Frame", {
            BackgroundColor3 = Theme.Line,
            Position = UDim2.new(0, 0, 1, -46),
            Size = UDim2.new(1, 0, 0, 1),
            Parent = sidebarPanel,
        })
        local userFooter = new("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 1, -45),
            Size = UDim2.new(1, 0, 0, 45),
            Parent = sidebarPanel,
        })
        local avatar = new("ImageLabel", {
            BackgroundColor3 = Theme.Item,
            Position = UDim2.fromOffset(10, 9),
            Size = UDim2.fromOffset(27, 27),
            Parent = userFooter,
        }, { corner(14), stroke(Theme.Line, 0.2) })
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and img and avatar.Parent then avatar.Image = img end
        end)
        label({
            Text = Player.DisplayName or Player.Name,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(44, 7),
            Size = UDim2.new(1, -50, 0, 15),
            Parent = userFooter,
        })
        label({
            Text = UserInputService.KeyboardEnabled and "RCtrl / Logo" or "Chạm Logo",
            TextSize = 10,
            TextColor3 = Theme.Muted,
            Position = UDim2.fromOffset(44, 22),
            Size = UDim2.new(1, -50, 0, 13),
            Parent = userFooter,
        })

        new("Frame", {
            BackgroundColor3 = Theme.Line,
            Position = UDim2.fromOffset(SIDE_W, 47),
            Size = UDim2.new(0, 1, 1, -47),
            Parent = window,
        })

        local content = new("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(SIDE_W + 1, 47),
            Size = UDim2.new(1, -(SIDE_W + 1), 1, -47),
            Parent = window,
        })

        local results = scroller({
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 0,
            BackgroundColor3 = Theme.Bg,
            Visible = false,
            ZIndex = 5,
            Parent = content,
        })
        local resultLayout = vlist(5)
        resultLayout.Parent = results
        padding(10).Parent = results
        autoCanvas(results, resultLayout)

        local shown = false
        local function setShown(value)
            shown = value
            if value then
                window.Visible = true
                scale.Scale = fitScale() * 0.94
                tween(scale, 0.22, { Scale = fitScale() }, Enum.EasingStyle.Back)
            else
                local t = tween(scale, 0.14, { Scale = fitScale() * 0.94 })
                t.Completed:Connect(function()
                    if not shown then window.Visible = false end
                end)
            end
        end

        local function place(x, y)
            local v, h = (camera and camera.ViewportSize or Vector2.new(1280, 720)), HEIGHT * scale.Scale
            x = math.max(-v.X / 2, math.min(x, v.X / 2))
            y = math.max(-v.Y / 2 + h / 2, math.min(y, v.Y / 2 + h / 2 - 46 * scale.Scale))
            window.Position = UDim2.new(0.5, x, 0.5, y)
        end

        local savedPos = getConfig("__WindowPos")
        if type(savedPos) == "table" then place(tonumber(savedPos[1]) or 0, tonumber(savedPos[2]) or 0) end

        grip.InputBegan:Connect(function(press)
            if not isPress(press) then return end
            local from, start = press.Position, window.Position
            startDrag(press, function(pos)
                place(start.X.Offset + pos.X - from.X, start.Y.Offset + pos.Y - from.Y)
            end, function()
                setConfig("__WindowPos", { window.Position.X.Offset, window.Position.Y.Offset })
            end)
        end)

        -- Floating toggle button
        local view = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local fabPos = getConfig("__ButtonPos", { 16, 110 })
        if type(fabPos) ~= "table" or not (tonumber(fabPos[1]) and tonumber(fabPos[2])) then fabPos = { 16, 110 } end
        local fab = new("ImageButton", {
            Image = Settings.Logo,
            AutoButtonColor = false,
            BackgroundColor3 = Theme.Sidebar,
            Position = UDim2.fromOffset(math.max(8, math.min(fabPos[1], view.X - 54)), math.max(8, math.min(fabPos[2], view.Y - 54))),
            Size = UDim2.fromOffset(46, 46),
            Visible = false,
            Parent = gui,
        }, { corner(12), stroke(accent, 0.35, 1.4) })

        local fabMoved = false
        fab.InputBegan:Connect(function(press)
            if not isPress(press) then return end
            local from, start = press.Position, fab.Position
            fabMoved = false
            startDrag(press, function(pos)
                local dx, dy = pos.X - from.X, pos.Y - from.Y
                if math.abs(dx) + math.abs(dy) > 8 then fabMoved = true end
                if fabMoved then
                    local curView = camera and camera.ViewportSize or Vector2.new(1280, 720)
                    local nx = math.max(6, math.min(start.X.Offset + dx, curView.X - 52))
                    local ny = math.max(6, math.min(start.Y.Offset + dy, curView.Y - 52))
                    fab.Position = UDim2.fromOffset(nx, ny)
                end
            end, function()
                if fabMoved then setConfig("__ButtonPos", { fab.Position.X.Offset, fab.Position.Y.Offset }) end
            end)
        end)
        fab.Activated:Connect(function()
            if not fabMoved then setShown(not shown) end
        end)

        local hinted = false
        hideButton.Activated:Connect(function()
            setShown(false)
            if not hinted then
                hinted = true
                Library:AddNotify({ Title = "Đã ẩn " .. title, Content = "Bấm logo trên màn hình để mở lại.", Time = 3 })
            end
        end)
        connect(UserInputService.InputBegan, function(i)
            if i.KeyCode == Settings.ToggleKey and fab.Visible and not UserInputService:GetFocusedTextBox() then
                setShown(not shown)
            end
        end)
        if camera then
            connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
                scale.Scale = fitScale()
                place(window.Position.X.Offset, window.Position.Y.Offset)
            end)
        end

        local items, tabNames = {}, {}
        local current, closeDropdown
        local lastTab = getConfig("__LastTab")

        local function selectTab(tab)
            if current == tab then return end
            if closeDropdown then closeDropdown() end
            if current then
                current.page.Visible = false
                current.marker.Visible = false
                tween(current.button, 0.15, { BackgroundTransparency = 1 })
                tween(current.text, 0.15, { TextColor3 = Theme.Muted })
            end
            current = tab
            tab.page.Visible = true
            tab.marker.Visible = true
            activeTabLabel.Text = tab.name
            syncHeaderLabels()
            tween(tab.button, 0.15, { BackgroundTransparency = 0 })
            tween(tab.text, 0.15, { TextColor3 = Theme.Text })
        end

        local function jumpTo(item)
            search.Text = ""
            selectTab(item.tab)
            item.open()
            task.delay(0.05, function()
                local column = item.column
                local y = item.frame.AbsolutePosition.Y - column.AbsolutePosition.Y + column.CanvasPosition.Y
                column.CanvasPosition = Vector2.new(0, math.max(y - 12, 0))
                item.frame.BackgroundColor3 = accent:Lerp(Theme.Item, 0.45)
                tween(item.frame, 1.1, { BackgroundColor3 = Theme.Item }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end)
        end

        search:GetPropertyChangedSignal("Text"):Connect(function()
            local raw = search.Text
            local query = foldText(raw)
            clearSearch.Visible = raw ~= ""
            for _, child in ipairs(results:GetChildren()) do
                if child:IsA("GuiObject") then child:Destroy() end
            end
            results.Visible = raw ~= ""
            results.CanvasPosition = Vector2.new(0, 0)
            if raw == "" then return end

            local found = 0
            for _, item in ipairs(items) do
                if found < 35 and item.haystack:find(query, 1, true) then
                    found = found + 1
                    local hit = button({
                        BackgroundColor3 = Theme.Card,
                        Size = UDim2.new(1, 0, 0, 44),
                        LayoutOrder = found,
                        Parent = results,
                    }, { corner(7), stroke(Theme.Line, 0.25) })
                    label({
                        Text = item.name,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Position = UDim2.fromOffset(12, 6),
                        Size = UDim2.new(1, -90, 0, 16),
                        Parent = hit,
                    })
                    label({
                        Text = item.tab.name .. " / " .. item.section,
                        TextSize = 11,
                        TextColor3 = Theme.Muted,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Position = UDim2.fromOffset(12, 24),
                        Size = UDim2.new(1, -90, 0, 13),
                        Parent = hit,
                    })
                    label({
                        Text = item.kind or "",
                        TextSize = 11,
                        TextColor3 = accent,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Position = UDim2.new(1, -82, 0, 0),
                        Size = UDim2.new(0, 70, 1, 0),
                        Parent = hit,
                    })
                    hover(hit, Theme.Card, Theme.Hover)
                    hit.Activated:Connect(function() jumpTo(item) end)
                end
            end
            if found == 0 then
                label({
                    Text = "Không tìm thấy chức năng phù hợp.",
                    TextColor3 = Theme.Muted,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextWrapped = true,
                    Size = UDim2.new(1, 0, 0, 48),
                    Parent = results,
                })
            end
        end)

        local Window = {}

        function Window:SetTitle(newTitle)
            title = tostring(newTitle or title)
            brandLabel.Text = title
            syncHeaderLabels()
        end

        function Window:Toggle(state)
            if state == nil then
                setShown(not shown)
            else
                setShown(state and true or false)
            end
        end

        function Window:Destroy()
            gui:Destroy()
        end

        function Window:AddTab(info)
            info = info or {}
            local tab = { name = tostring(info.Name or ("Tab " .. (#tabNames + 1))) }
            table.insert(tabNames, tab.name)

            tab.button = button({
                BackgroundColor3 = Theme.Item,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 30),
                LayoutOrder = #tabNames,
                Parent = sidebar,
            }, { corner(6) })
            tab.marker = new("Frame", {
                BackgroundColor3 = accent,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.fromOffset(3, 15),
                Visible = false,
                Parent = tab.button,
            }, { corner(2) })
            tab.text = label({
                Text = tab.name,
                TextSize = 12,
                TextColor3 = Theme.Muted,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Position = UDim2.fromOffset(11, 0),
                Size = UDim2.new(1, -14, 1, 0),
                Parent = tab.button,
            })
            tab.page = new("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = content,
            })

            tab.button.MouseEnter:Connect(function()
                if current ~= tab then
                    tween(tab.text, 0.12, { TextColor3 = Theme.Text })
                end
            end)
            tab.button.MouseLeave:Connect(function()
                if current ~= tab then
                    tween(tab.text, 0.12, { TextColor3 = Theme.Muted })
                end
            end)

            local function makeColumn(x, left, right)
                local col = scroller({ Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(0.5, 1), Parent = tab.page })
                local layout = vlist(8)
                layout.Parent = col
                padding(8, right, 8, left).Parent = col
                autoCanvas(col, layout)
                return col
            end
            local leftColumn, rightColumn = makeColumn(0, 8, 4), makeColumn(0.5, 4, 8)

            tab.button.Activated:Connect(function()
                search.Text = ""
                selectTab(tab)
                setConfig("__LastTab", tab.name)
            end)
            if not current or tab.name == lastTab then selectTab(tab) end

            local sectionCount = 0
            local Tab = {}

            function Tab:AddSection(side, data)
                if type(side) == "table" then side, data = "Left", side end
                data = data or {}
                sectionCount = sectionCount + 1
                local sectionName = tostring(data.Name or "Chức năng")
                local column = side == "Right" and rightColumn or leftColumn
                local closedKey = "__Closed:" .. tab.name .. "/" .. sectionName

                local card = new("Frame", {
                    BackgroundColor3 = Theme.Card,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    LayoutOrder = sectionCount,
                    Parent = column,
                }, { corner(8), stroke(Theme.Line, 0.25), vlist(0) })

                local head = button({
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 32),
                    LayoutOrder = 1,
                    Parent = card,
                })
                label({
                    Text = sectionName,
                    Font = Enum.Font.GothamBold,
                    TextSize = 13,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(11, 0),
                    Size = UDim2.new(1, -38, 1, 0),
                    Parent = head,
                })
                local sign = label({
                    Text = "",
                    TextColor3 = Theme.Muted,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Position = UDim2.new(1, -28, 0, 0),
                    Size = UDim2.new(0, 20, 1, 0),
                    Parent = head,
                })
                local divider = new("Frame", {
                    BackgroundColor3 = Theme.Line,
                    BackgroundTransparency = 0.35,
                    Size = UDim2.new(1, 0, 0, 1),
                    LayoutOrder = 2,
                    Parent = card,
                })
                local body = new("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    LayoutOrder = 3,
                    Parent = card,
                }, { padding(6, 7, 7, 7), vlist(5) })

                local function setOpen(open)
                    body.Visible = open
                    divider.Visible = open
                    sign.Text = open and "–" or "+"
                end
                setOpen(not getConfig(closedKey, false))
                head.Activated:Connect(function()
                    setOpen(not body.Visible)
                    setConfig(closedKey, not body.Visible)
                end)

                local order = 0
                local function nextOrder()
                    order = order + 1
                    return order
                end
                local function register(name, frame, kind)
                    table.insert(items, {
                        name = name,
                        section = sectionName,
                        tab = tab,
                        column = column,
                        frame = frame,
                        kind = kind,
                        haystack = foldText(name .. " " .. sectionName .. " " .. tab.name),
                        open = function() setOpen(true) end,
                    })
                end
                local function row(height)
                    return new("Frame", {
                        BackgroundColor3 = Theme.Item,
                        Size = UDim2.new(1, 0, 0, height),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = nextOrder(),
                        Parent = body,
                    }, { corner(6) })
                end
                local function pressRow()
                    return button({
                        BackgroundColor3 = Theme.Item,
                        Size = UDim2.new(1, 0, 0, 34),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = nextOrder(),
                        Parent = body,
                    }, { corner(6) })
                end
                local function rowTitle(parent, text, size)
                    return label({
                        Text = text,
                        TextSize = 12,
                        TextWrapped = true,
                        Position = UDim2.fromOffset(10, 0),
                        Size = size,
                        AutomaticSize = Enum.AutomaticSize.Y,
                        Parent = parent,
                    }, { padding(7, 0) })
                end

                local Section = {}

                function Section:AddDivider()
                    new("Frame", {
                        BackgroundColor3 = Theme.Line,
                        BackgroundTransparency = 0.25,
                        Size = UDim2.new(1, 0, 0, 1),
                        LayoutOrder = nextOrder(),
                        Parent = body,
                    })
                end

                function Section:AddButton(opt)
                    opt = opt or {}
                    local name = tostring(opt.Name or "Button")
                    local r = pressRow()
                    stroke(Theme.Line, 0.2).Parent = r
                    label({
                        Text = name,
                        TextSize = 12,
                        TextWrapped = true,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        Size = UDim2.new(1, 0, 0, 34),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        Parent = r,
                    }, { padding(6, 10) })
                    hover(r, Theme.Item, Theme.Hover)
                    r.Activated:Connect(function()
                        r.BackgroundColor3 = accent:Lerp(Theme.Item, 0.45)
                        tween(r, 0.35, { BackgroundColor3 = Theme.Item })
                        fire(opt.Callback)
                    end)
                    register(name, r, "Button")
                end

                function Section:AddToggle(opt)
                    opt = opt or {}
                    local name = tostring(opt.Name or "Toggle")
                    local r = pressRow()
                    local text = rowTitle(r, name, UDim2.new(1, -58, 0, 34))
                    local track = new("Frame", {
                        BackgroundColor3 = Theme.Off,
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -9, 0, 17),
                        Size = UDim2.fromOffset(36, 18),
                        Parent = r,
                    }, { corner(9) })
                    local knob = new("Frame", {
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        Position = UDim2.fromOffset(2, 2),
                        Size = UDim2.fromOffset(14, 14),
                        Parent = track,
                    }, { corner(7) })
                    hover(r, Theme.Item, Theme.Hover)

                    local Toggle = { Value = false }
                    function Toggle:Set(value)
                        value = value and true or false
                        self.Value = value
                        tween(track, 0.16, { BackgroundColor3 = value and accent or Theme.Off })
                        tween(knob, 0.16, { Position = UDim2.fromOffset(value and 20 or 2, 2) })
                        tween(text, 0.16, { TextColor3 = value and Theme.Text or Theme.Muted })
                        setConfig(name, value)
                        fire(opt.Callback, value)
                    end
                    r.Activated:Connect(function() Toggle:Set(not Toggle.Value) end)
                    Toggle:Set(getConfig(name, opt.Default or false))
                    register(name, r, "Toggle")
                    return Toggle
                end

                function Section:AddSlider(opt)
                    opt = opt or {}
                    local name = tostring(opt.Name or "Slider")
                    local min = tonumber(opt.Min) or 10
                    local max = math.max(tonumber(opt.Max) or 100, min)
                    local step = tonumber(opt.Increment) or 1
                    if step <= 0 then step = 1 end

                    local r = row(0)
                    padding(6, 9, 7, 10).Parent = r
                    vlist(3).Parent = r
                    label({
                        Text = name,
                        TextSize = 12,
                        TextWrapped = true,
                        Size = UDim2.new(1, 0, 0, 16),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = 1,
                        Parent = r,
                    })

                    local line = new("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 24),
                        LayoutOrder = 2,
                        Parent = r,
                    })
                    local track = button({
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, -60, 1, 0),
                        Parent = line,
                    })
                    local rail = new("Frame", {
                        BackgroundColor3 = Theme.Off,
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 0, 0.5, 0),
                        Size = UDim2.new(1, 0, 0, 5),
                        Parent = track,
                    }, { corner(3) })
                    local fill = new("Frame", {
                        BackgroundColor3 = accent,
                        Size = UDim2.fromScale(0, 1),
                        Parent = rail,
                    }, { corner(3) })
                    local thumb = new("Frame", {
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(1, 0.5),
                        Size = UDim2.fromOffset(12, 12),
                        Parent = fill,
                    }, { corner(6), stroke(accent, 0.25, 1.5) })

                    local box = textbox({
                        TextXAlignment = Enum.TextXAlignment.Center,
                        TextColor3 = accent,
                        Font = Enum.Font.GothamBold,
                        ClearTextOnFocus = true,
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, 0, 0.5, 0),
                        Size = UDim2.fromOffset(50, 22),
                        Parent = line,
                    }, { corner(5), stroke(Theme.Line, 0.2) })

                    local Slider = { Value = min }
                    local function apply(value, force)
                        value = math.floor(value / step + 0.5) * step
                        value = tonumber(string.format("%.10g", math.max(min, math.min(value, max))))
                        local changed = value ~= Slider.Value
                        Slider.Value = value
                        box.Text = tostring(value)
                        local alpha = max > min and (value - min) / (max - min) or 0
                        tween(fill, 0.08, { Size = UDim2.fromScale(alpha, 1) })
                        if changed or force then
                            setConfig(name, value)
                            fire(opt.Callback, value)
                        end
                    end
                    function Slider:Set(value)
                        apply(tonumber(value) or self.Value, true)
                    end

                    local function fromX(pos)
                        local alpha = (pos.X - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1)
                        apply(min + (max - min) * math.max(0, math.min(alpha, 1)))
                    end
                    track.InputBegan:Connect(function(press)
                        if not isPress(press) then return end
                        column.ScrollingEnabled = false
                        tween(thumb, 0.12, { Size = UDim2.fromOffset(14, 14) })
                        startDrag(press, fromX, function()
                            column.ScrollingEnabled = true
                            tween(thumb, 0.12, { Size = UDim2.fromOffset(12, 12) })
                        end)
                        fromX(press.Position)
                    end)
                    box.FocusLost:Connect(function()
                        apply(tonumber((box.Text:gsub(",", "."))) or Slider.Value)
                    end)

                    Slider:Set(getConfig(name, opt.Default or 50))
                    register(name, r, "Slider")
                    return Slider
                end

                function Section:AddDropdown(opt)
                    opt = opt or {}
                    local name = tostring(opt.Name or "Dropdown")
                    local isMulti = opt.Multi == true

                    local r = row(34)
                    vlist(0).Parent = r
                    local head = button({
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 34),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = 1,
                        Parent = r,
                    })
                    rowTitle(head, name, UDim2.new(0.54, -10, 0, 34))
                    local chosen = label({
                        Text = "",
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Position = UDim2.new(0.54, 4, 0, 0),
                        Size = UDim2.new(0.46, -26, 0, 34),
                        Parent = head,
                    })
                    local arrow = label({
                        Text = "▾",
                        TextSize = 11,
                        TextColor3 = Theme.Muted,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        Position = UDim2.new(1, -20, 0, 0),
                        Size = UDim2.fromOffset(14, 34),
                        Parent = head,
                    })

                    local panel = new("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        Visible = false,
                        LayoutOrder = 2,
                        Parent = r,
                    }, { padding(2, 6, 6, 6), vlist(4) })

                    local filter = textbox({
                        PlaceholderText = "Lọc danh sách...",
                        Size = UDim2.new(1, 0, 0, 26),
                        LayoutOrder = 1,
                        Visible = false,
                        Parent = panel,
                    }, { corner(5), stroke(Theme.Line, 0.2), padding(0, 8) })

                    local optionList = scroller({ Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2, Parent = panel })
                    local optionLayout = vlist(2)
                    optionLayout.Parent = optionList

                    local function resize()
                        local height = optionLayout.AbsoluteContentSize.Y / scale.Scale
                        optionList.Size = UDim2.new(1, 0, 0, math.min(height, 150))
                        optionList.CanvasSize = UDim2.fromOffset(0, height)
                    end
                    optionLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)

                    local function setOpen(open)
                        if open and closeDropdown then closeDropdown() end
                        panel.Visible = open
                        arrow.Text = open and "▴" or "▾"
                        closeDropdown = open and function() setOpen(false) end or nil
                        if open then task.defer(resize) end
                    end
                    head.Activated:Connect(function() setOpen(not panel.Visible) end)

                    local Dropdown = { Value = isMulti and {} or nil }
                    local entries = {}

                    local function isSelected(text)
                        if isMulti then
                            return type(Dropdown.Value) == "table" and table.find(Dropdown.Value, text) ~= nil
                        end
                        return Dropdown.Value == text
                    end

                    local function paint()
                        for _, e in ipairs(entries) do
                            local on = isSelected(e.text)
                            e.button.BackgroundTransparency = on and 0 or 1
                            e.button.TextColor3 = on and accent or Theme.Text
                        end
                        if isMulti then
                            local count = type(Dropdown.Value) == "table" and #Dropdown.Value or 0
                            chosen.Text = count > 0 and (count == 1 and Dropdown.Value[1] or (count .. " đã chọn")) or "Chọn"
                            chosen.TextColor3 = count > 0 and accent or Theme.Muted
                        else
                            chosen.Text = Dropdown.Value or "Chọn"
                            chosen.TextColor3 = Dropdown.Value and accent or Theme.Muted
                        end
                    end

                    local function choose(text)
                        if isMulti then
                            if type(Dropdown.Value) ~= "table" then Dropdown.Value = {} end
                            local idx = table.find(Dropdown.Value, text)
                            if idx then
                                table.remove(Dropdown.Value, idx)
                            else
                                table.insert(Dropdown.Value, text)
                            end
                        else
                            Dropdown.Value = text
                        end
                        paint()
                        setConfig(name, Dropdown.Value)
                        fire(opt.Callback, Dropdown.Value)
                    end

                    function Dropdown:Add(options)
                        for _, option in pairs(options or {}) do
                            local text = tostring(option)
                            local b = button({
                                Text = text,
                                TextSize = 12,
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextTruncate = Enum.TextTruncate.AtEnd,
                                BackgroundColor3 = Theme.Hover,
                                BackgroundTransparency = 1,
                                Size = UDim2.new(1, 0, 0, 26),
                                LayoutOrder = #entries + 1,
                                Parent = optionList,
                            }, { corner(5), padding(0, 8) })
                            table.insert(entries, { text = text, folded = foldText(text), button = b })
                            b.Activated:Connect(function()
                                choose(text)
                                if not isMulti then setOpen(false) end
                            end)
                        end
                        filter.Visible = #entries > 5
                        paint()
                    end

                    function Dropdown:Set(value)
                        if isMulti then
                            Dropdown.Value = {}
                            if type(value) == "table" then
                                for _, v in ipairs(value) do
                                    local text = tostring(v)
                                    for _, e in ipairs(entries) do
                                        if e.text == text and not table.find(Dropdown.Value, text) then
                                            table.insert(Dropdown.Value, text)
                                        end
                                    end
                                end
                            end
                            paint()
                            setConfig(name, Dropdown.Value)
                            fire(opt.Callback, Dropdown.Value)
                            return
                        end
                        local text = tostring(value)
                        for _, e in ipairs(entries) do
                            if e.text == text then choose(text) return end
                        end
                    end

                    function Dropdown:Refresh(options)
                        for _, e in ipairs(entries) do e.button:Destroy() end
                        entries = {}
                        filter.Text = ""
                        self:Add(options)
                        if isMulti then
                            local kept = {}
                            if type(self.Value) == "table" then
                                for _, v in ipairs(self.Value) do
                                    for _, e in ipairs(entries) do
                                        if e.text == v then table.insert(kept, v) break end
                                    end
                                end
                            end
                            self.Value = kept
                        else
                            local stillThere = false
                            for _, e in ipairs(entries) do
                                if e.text == self.Value then stillThere = true end
                            end
                            if not stillThere then self.Value = nil end
                        end
                        paint()
                    end

                    filter:GetPropertyChangedSignal("Text"):Connect(function()
                        local q = foldText(filter.Text)
                        for _, e in ipairs(entries) do
                            e.button.Visible = q == "" or e.folded:find(q, 1, true) ~= nil
                        end
                    end)

                    Dropdown:Add(opt.Options)
                    local savedVal = getConfig(name, opt.Default)
                    if savedVal ~= nil then Dropdown:Set(savedVal) end
                    register(name, r, "Dropdown")
                    return Dropdown
                end

                function Section:AddParagraph(opt)
                    opt = opt or {}
                    local r = row(0)
                    padding(8, 10).Parent = r
                    vlist(3).Parent = r
                    local heading = label({
                        Text = tostring(opt.Name or "Paragraph"),
                        Font = Enum.Font.GothamBold,
                        TextSize = 12,
                        TextWrapped = true,
                        Size = UDim2.new(1, 0, 0, 16),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = 1,
                        Parent = r,
                    })
                    local desc = label({
                        Text = tostring(opt.Description or ""),
                        TextSize = 12,
                        TextColor3 = Theme.Muted,
                        TextWrapped = true,
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = 2,
                        Parent = r,
                    })
                    desc.Visible = desc.Text ~= ""

                    local Paragraph = {}
                    function Paragraph:Set(data)
                        if type(data) == "string" then data = { Description = data } end
                        data = data or {}
                        if data.Name and data.Name ~= "" then heading.Text = tostring(data.Name) end
                        if data.Description and data.Description ~= "" then
                            desc.Text = tostring(data.Description)
                            desc.Visible = true
                        end
                    end
                    register(heading.Text, r, "Info")
                    return Paragraph
                end

                function Section:AddInput(opt)
                    opt = opt or {}
                    local name = tostring(opt.Name or "Input")
                    local r = row(0)
                    padding(6, 8, 8, 10).Parent = r
                    vlist(4).Parent = r
                    label({
                        Text = name,
                        TextSize = 12,
                        TextWrapped = true,
                        Size = UDim2.new(1, 0, 0, 16),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        LayoutOrder = 1,
                        Parent = r,
                    })
                    local box = textbox({
                        PlaceholderText = tostring(opt.PlaceHolderText or "Nhập ở đây..."),
                        Text = tostring(opt.Default or ""),
                        Size = UDim2.new(1, 0, 0, 28),
                        LayoutOrder = 2,
                        Parent = r,
                    }, { corner(5), padding(0, 8) })
                    local boxStroke = stroke(Theme.Line, 0.15)
                    boxStroke.Parent = box
                    box.Focused:Connect(function() tween(boxStroke, 0.15, { Color = accent, Transparency = 0.15 }) end)
                    box.FocusLost:Connect(function()
                        tween(boxStroke, 0.15, { Color = Theme.Line, Transparency = 0.15 })
                        fire(opt.Callback, box.Text)
                    end)
                    register(name, r, "Input")
                    return {
                        Set = function(_, value)
                            box.Text = tostring(value)
                            fire(opt.Callback, box.Text)
                        end,
                    }
                end

                function Section:AddKeybind(opt)
                    opt = opt or {}
                    local name = tostring(opt.Name or "Keybind")
                    local currentKey = opt.Default or Enum.KeyCode.RightControl
                    local listening = false

                    local r = pressRow()
                    rowTitle(r, name, UDim2.new(1, -86, 0, 34))
                    local badge = label({
                        Text = currentKey.Name,
                        Font = Enum.Font.GothamBold,
                        TextSize = 11,
                        TextColor3 = accent,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        BackgroundColor3 = Theme.Input,
                        BackgroundTransparency = 0,
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -8, 0.5, 0),
                        Size = UDim2.fromOffset(72, 22),
                        Parent = r,
                    }, { corner(5), stroke(Theme.Line, 0.2) })

                    r.Activated:Connect(function()
                        listening = true
                        badge.Text = "..."
                    end)

                    connect(UserInputService.InputBegan, function(i, processed)
                        if listening and i.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            currentKey = i.KeyCode
                            badge.Text = currentKey.Name
                            setConfig(name, currentKey.Name)
                            fire(opt.ChangedCallback, currentKey)
                        elseif not processed and not listening and i.KeyCode == currentKey then
                            fire(opt.Callback, currentKey)
                        end
                    end)

                    register(name, r, "Keybind")
                    return {
                        Set = function(_, keyCode)
                            if typeof(keyCode) == "EnumItem" then
                                currentKey = keyCode
                                badge.Text = currentKey.Name
                            end
                        end,
                    }
                end

                return Section
            end

            return Tab
        end

        local function reveal()
            fab.Visible = true
            setShown(true)
            local how = UserInputService.KeyboardEnabled and "Ctrl phải hoặc bấm logo" or "Bấm logo"
            Library:AddNotify({ Title = title, Content = "Đã tải xong. " .. how .. " để ẩn/hiện menu.", Time = 4 })
        end

        if config.Intro ~= false and Settings.Intro then
            task.spawn(playIntro, gui, title, tabNames, reveal)
        else
            task.defer(reveal)
        end

        return Window
    end

    return Library
end)()

local Window = Library:AddWindows({ Title = "VexReal" })

local Tabs = {
    Status      = Window:AddTab({Name = "Status"}),
    Settings    = Window:AddTab({Name = "Farm Settings"}),
    Main        = Window:AddTab({Name = "Main"}),
    MultiFarm   = Window:AddTab({Name = "Multi Farm"}),
    Quest       = Window:AddTab({Name = "Quests"}),
    Quests      = Window:AddTab({Name = "Items"}),
    Mirage      = Window:AddTab({Name = "Race"}),
    SeaEvent    = Window:AddTab({Name = "Sea Events"}),
    Raids       = Window:AddTab({Name = "Raid"}),
    Dungeons    = Window:AddTab({Name = "Dungeon"}),
    Locations   = Window:AddTab({Name = "Location"}),
    Fruit       = Window:AddTab({Name = "Fruits"}),
    Shop        = Window:AddTab({Name = "Shop"}),
    Combat      = Window:AddTab({Name = "PVP"}),
    Setting     = Window:AddTab({Name = "Settings"})
}

local Info = Tabs.Status:AddSection("Left", {Name = "Trạng thái"})
Info:AddParagraph({Name = "VexReal đã khởi chạy", Description = "Giao diện hoạt động ổn định. Bấm nút ẩn hoặc RightControl để thu gọn."})

local Demo = Tabs.Status:AddSection("Right", {Name = "Thử giao diện"})
Demo:AddToggle({Name = "Công tắc mẫu", Callback = function(on) print("Toggle:", on) end})
Demo:AddSlider({Name = "Thanh kéo mẫu", Min = 0, Max = 100, Default = 50, Callback = function(v) print("Slider:", v) end})
Demo:AddDropdown({Name = "Danh sách mẫu", Options = {"Một", "Hai", "Ba"}, Callback = function(v) print("Chọn:", v) end})
Demo:AddButton({Name = "Thử thông báo", Callback = function()
    Library:AddNotify({Title = "VexReal", Content = "Nút hoạt động bình thường.", Time = 3})
end})

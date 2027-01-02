--[[
    VexReal UI v2
    Thay thẳng cho thư viện cũ, giữ nguyên tên hàm:
      Library:AddWindows / AddNotify
      Window:AddTab  ->  Tab:AddSection("Left" | "Right", {Name = ...})
      Section:AddButton / AddToggle / AddSlider / AddDropdown / AddParagraph / AddInput
    Cài đặt cũ trong phuocdepzai.config vẫn đọc được.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

------------------------------------------------------------------ Tuỳ chỉnh
local Settings = {
    Title      = "VexReal",
    Logo       = "http://www.roblox.com/asset/?id=9681970193",
    Accent     = Color3.fromRGB(80, 210, 255),
    ToggleKey  = Enum.KeyCode.RightControl,
    Intro      = true,
    ConfigFile = "phuocdepzai.config",
}

local Theme = {
    Bg    = Color3.fromRGB(17, 19, 23),
    Card  = Color3.fromRGB(23, 26, 31),
    Item  = Color3.fromRGB(31, 35, 42),
    Hover = Color3.fromRGB(41, 46, 55),
    Line  = Color3.fromRGB(44, 49, 58),
    Off   = Color3.fromRGB(62, 68, 79),
    Text  = Color3.fromRGB(232, 235, 240),
    Muted = Color3.fromRGB(141, 149, 163),
}

------------------------------------------------------------------ Lưu cài đặt
local AllData = {}
pcall(function()
    if isfile and isfile(Settings.ConfigFile) then
        AllData = HttpService:JSONDecode(readfile(Settings.ConfigFile))
    end
end)
local AccountKey = tostring(Player.UserId)
AllData[AccountKey] = AllData[AccountKey] or {}
local Saved = AllData[AccountKey]

local savePending = false
local function setConfig(key, value)
    Saved[key] = value
    if savePending then return end
    savePending = true -- gộp nhiều thay đổi thành 1 lần ghi file
    task.delay(0.5, function()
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

------------------------------------------------------------------ Hàm phụ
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

local function stroke(color, transparency)
    return new("UIStroke", {
        Color = color or Theme.Line,
        Transparency = transparency or 0,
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
        BackgroundColor3 = Theme.Bg,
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

-- chạy callback riêng: 1 chức năng lỗi hay có vòng lặp cũng không làm đứng menu
local function fire(callback, ...)
    if callback then task.spawn(callback, ...) end
end

local function hover(obj, normal, over)
    obj.MouseEnter:Connect(function() tween(obj, 0.12, { BackgroundColor3 = over }) end)
    obj.MouseLeave:Connect(function() tween(obj, 0.12, { BackgroundColor3 = normal }) end)
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch
end

local Library = {}

------------------------------------------------------------------ Thông báo
local toastHolder
local toastCount = 0

function Library:AddNotify(info)
    info = info or {}
    local duration = tonumber(info.Time) or 5

    if not (toastHolder and toastHolder.Parent) then
        local old = PlayerGui:FindFirstChild("VexRealNotify")
        if old then old:Destroy() end
        local gui = new("ScreenGui", { Name = "VexRealNotify", ResetOnSpawn = false, DisplayOrder = 1001, Parent = PlayerGui })
        toastHolder = new("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -12, 1, -12),
            Size = UDim2.new(0, 250, 1, -24),
            Parent = gui,
        }, { new("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
        }) })
    end

    toastCount = toastCount + 1
    local slot = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = toastCount, Parent = toastHolder })
    local card = button({ BackgroundColor3 = Theme.Card, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(1.2, 0, 0, 0), Parent = slot },
        { corner(8), stroke(), padding(10, 12), vlist(5) })
    label({ Text = tostring(info.Title or "Thông báo"), Font = Enum.Font.GothamBold, Size = UDim2.new(1, 0, 0, 15), LayoutOrder = 1, Parent = card })
    label({ Text = tostring(info.Content or ""), TextSize = 12, TextColor3 = Theme.Muted, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = card })
    local timer = new("Frame", { BackgroundColor3 = Settings.Accent, Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 3, Parent = card })

    local closed = false
    local function close()
        if closed then return end
        closed = true
        tween(card, 0.2, { Position = UDim2.new(1.2, 0, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.22, function() slot:Destroy() end)
    end
    card.Activated:Connect(close) -- chạm vào để tắt đúng thông báo đó
    tween(card, 0.28, { Position = UDim2.new() })
    tween(timer, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
    task.delay(duration, close)
    return { Close = close }
end

------------------------------------------------------------------ Intro
local function playIntro(gui, title, tabNames, done)
    local center = Enum.TextXAlignment.Center
    local overlay = button({ BackgroundColor3 = Color3.fromRGB(8, 9, 12), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = gui })
    local stage = new("CanvasGroup", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 190), Parent = overlay })
    local logo = new("ImageLabel", { BackgroundTransparency = 1, Image = Settings.Logo, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 48), Size = UDim2.fromOffset(40, 40), Parent = stage }, { corner(16) })
    local name = label({ Text = title, Font = Enum.Font.GothamBold, TextSize = 28, TextXAlignment = center, Position = UDim2.fromOffset(0, 94), Size = UDim2.new(1, 0, 0, 34), MaxVisibleGraphemes = 0, Parent = stage })
    local rail = new("Frame", { BackgroundColor3 = Theme.Line, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 142), Size = UDim2.fromOffset(0, 3), Parent = stage }, { corner(2) })
    local fill = new("Frame", { BackgroundColor3 = Settings.Accent, Size = UDim2.fromScale(0, 1), Parent = rail }, { corner(2) })
    local status = label({ Text = "", TextSize = 12, TextColor3 = Theme.Muted, TextXAlignment = center, Position = UDim2.fromOffset(0, 156), Size = UDim2.new(1, 0, 0, 18), Parent = stage })
    local hint = label({ Text = "Chạm để bỏ qua", TextSize = 11, TextColor3 = Theme.Muted, TextXAlignment = center, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -20), Size = UDim2.fromOffset(200, 14), Parent = overlay })

    local skipped = false
    overlay.Activated:Connect(function() skipped = true end)
    local function pause(seconds)
        local started = os.clock()
        while not skipped and os.clock() - started < seconds do task.wait() end
    end

    tween(overlay, 0.35, { BackgroundTransparency = 0.08 })
    tween(logo, 0.6, { ImageTransparency = 0, Size = UDim2.fromOffset(76, 76) }, Enum.EasingStyle.Back)
    pause(0.45)
    tween(name, 0.5, { MaxVisibleGraphemes = utf8.len(title) }, Enum.EasingStyle.Linear)
    tween(rail, 0.5, { Size = UDim2.fromOffset(220, 3) })
    pause(0.55)
    -- lướt nhanh qua tên các tab, giống trailer giới thiệu chức năng
    for index, tabName in ipairs(tabNames) do
        if skipped then break end
        status.Text = tabName
        tween(fill, 0.1, { Size = UDim2.fromScale(index / #tabNames, 1) })
        pause(math.min(1.6 / #tabNames, 0.2))
    end
    name.MaxVisibleGraphemes = -1
    if not skipped then
        fill.Size = UDim2.fromScale(1, 1)
        status.Text = "Sẵn sàng"
        pause(0.4)
    end

    tween(stage, 0.25, { GroupTransparency = 1 })
    tween(hint, 0.2, { TextTransparency = 1 })
    tween(overlay, 0.35, { BackgroundTransparency = 1 })
    done()
    task.delay(0.4, function() overlay:Destroy() end)
end

------------------------------------------------------------------ Cửa sổ chính
function Library:AddWindows(config)
    config = config or {}
    local title = tostring(config.Title or Settings.Title)
    local accent = Settings.Accent
    local WIDTH, HEIGHT = 600, 390

    -- chạy lại script thì xoá menu cũ, không bị chồng 2 cái
    local old = PlayerGui:FindFirstChild("VexRealUI")
    if old then old:Destroy() end
    local gui = new("ScreenGui", {
        Name = "VexRealUI",
        ResetOnSpawn = false, -- chết/hồi sinh không mất menu
        IgnoreGuiInset = true,
        DisplayOrder = 1000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PlayerGui,
    })

    local connections = {}
    local function connect(signal, fn)
        table.insert(connections, signal:Connect(fn))
    end
    gui.Destroying:Connect(function()
        for _, c in ipairs(connections) do c:Disconnect() end
    end)

    -- một hệ kéo dùng chung cho cửa sổ, nút nổi và slider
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
    local function fitScale() -- tự thu nhỏ cho vừa màn điện thoại
        local v = camera.ViewportSize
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
    }, { corner(10), stroke() })
    local scale = new("UIScale", { Scale = fitScale(), Parent = window })

    -- cập nhật vùng cuộn khi nội dung đổi (không chạy mỗi khung hình nữa)
    local function autoCanvas(scroll, layout)
        local function update()
            scroll.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y / scale.Scale + 18)
        end
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
        update()
    end

    -- Thanh tiêu đề
    local header = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), Parent = window })
    local grip = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -250, 1, 0), Active = true, Parent = header })
    new("ImageLabel", { BackgroundTransparency = 1, Image = Settings.Logo, Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(28, 28), Parent = grip }, { corner(6) })
    label({ Text = title, Font = Enum.Font.GothamBold, TextSize = 15, Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -48, 1, 0), Parent = grip })
    local search = textbox({ PlaceholderText = "Tìm chức năng...", BackgroundColor3 = Theme.Card, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(200, 28), Parent = header },
        { corner(), stroke(), padding(0, 10) })
    local hideButton = button({ Text = "–", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Theme.Muted, BackgroundColor3 = Theme.Card, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(28, 28), Parent = header }, { corner() })
    new("Frame", { BackgroundColor3 = Theme.Line, Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 1), Parent = window })

    -- Cột tab bên trái
    local sidebar = scroller({ Position = UDim2.fromOffset(0, 47), Size = UDim2.new(0, 134, 1, -47), ScrollBarThickness = 0, Parent = window })
    local sideLayout = vlist(2)
    sideLayout.Parent = sidebar
    padding(8).Parent = sidebar
    autoCanvas(sidebar, sideLayout)
    new("Frame", { BackgroundColor3 = Theme.Line, Position = UDim2.fromOffset(134, 47), Size = UDim2.new(0, 1, 1, -47), Parent = window })

    local content = new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(135, 47), Size = UDim2.new(1, -135, 1, -47), Parent = window })

    local results = scroller({ Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BackgroundColor3 = Theme.Bg, Visible = false, ZIndex = 5, Parent = content })
    local resultLayout = vlist(4)
    resultLayout.Parent = results
    padding(8).Parent = results
    autoCanvas(results, resultLayout)

    local shown = false
    local function setShown(value)
        shown = value
        if value then
            window.Visible = true
            scale.Scale = fitScale() * 0.94
            tween(scale, 0.22, { Scale = fitScale() }, Enum.EasingStyle.Back)
        else
            local t = tween(scale, 0.12, { Scale = fitScale() * 0.94 })
            t.Completed:Connect(function()
                if not shown then window.Visible = false end
            end)
        end
    end

    local function place(x, y) -- giữ thanh tiêu đề luôn nằm trong màn hình
        local v, h = camera.ViewportSize, HEIGHT * scale.Scale
        x = math.max(-v.X / 2, math.min(x, v.X / 2))
        y = math.max(-v.Y / 2 + h / 2, math.min(y, v.Y / 2 + h / 2 - 46 * scale.Scale))
        window.Position = UDim2.new(0.5, x, 0.5, y)
    end

    local savedPos = getConfig("__WindowPos")
    if savedPos then place(savedPos[1], savedPos[2]) end

    grip.InputBegan:Connect(function(press)
        if not isPress(press) then return end
        local from, start = press.Position, window.Position
        startDrag(press, function(pos)
            place(start.X.Offset + pos.X - from.X, start.Y.Offset + pos.Y - from.Y)
        end, function()
            setConfig("__WindowPos", { window.Position.X.Offset, window.Position.Y.Offset })
        end)
    end)

    -- Nút nổi để ẩn/hiện (kéo được, kéo xong không bị bấm nhầm)
    local view = camera.ViewportSize
    local fabPos = getConfig("__ButtonPos", { 14, 110 })
    local fab = new("ImageButton", {
        Image = Settings.Logo,
        AutoButtonColor = false,
        BackgroundColor3 = Theme.Bg,
        Position = UDim2.fromOffset(math.max(0, math.min(fabPos[1], view.X - 46)), math.max(0, math.min(fabPos[2], view.Y - 46))),
        Size = UDim2.fromOffset(46, 46),
        Visible = false,
        Parent = gui,
    }, { corner(12), stroke(accent, 0.45) })

    local fabMoved = false
    fab.InputBegan:Connect(function(press)
        if not isPress(press) then return end
        local from, start = press.Position, fab.Position
        fabMoved = false
        startDrag(press, function(pos)
            local dx, dy = pos.X - from.X, pos.Y - from.Y
            if math.abs(dx) + math.abs(dy) > 8 then fabMoved = true end
            if fabMoved then fab.Position = UDim2.fromOffset(start.X.Offset + dx, start.Y.Offset + dy) end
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
            Library:AddNotify({ Title = "Đã ẩn menu", Content = "Bấm logo trên màn hình để mở lại.", Time = 3 })
        end
    end)
    connect(UserInputService.InputBegan, function(i)
        if i.KeyCode == Settings.ToggleKey and fab.Visible and not UserInputService:GetFocusedTextBox() then
            setShown(not shown)
        end
    end)
    connect(camera:GetPropertyChangedSignal("ViewportSize"), function()
        scale.Scale = fitScale()
        place(window.Position.X.Offset, window.Position.Y.Offset)
    end)

    -- Tab và tìm kiếm
    local items, tabNames = {}, {}
    local current, closeDropdown
    local lastTab = getConfig("__LastTab")

    local function selectTab(tab)
        if current == tab then return end
        if current then
            current.page.Visible = false
            current.marker.Visible = false
            tween(current.button, 0.15, { BackgroundTransparency = 1 })
            tween(current.text, 0.15, { TextColor3 = Theme.Muted })
        end
        current = tab
        tab.page.Visible = true
        tab.marker.Visible = true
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
            item.frame.BackgroundColor3 = accent:Lerp(Theme.Item, 0.45) -- nháy sáng chức năng vừa tìm
            tween(item.frame, 1.2, { BackgroundColor3 = Theme.Item }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        end)
    end

    search:GetPropertyChangedSignal("Text"):Connect(function()
        local query = search.Text:lower()
        for _, child in ipairs(results:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
        results.Visible = query ~= ""
        results.CanvasPosition = Vector2.new(0, 0)
        if query == "" then return end

        local found = 0
        for _, item in ipairs(items) do
            local haystack = (item.name .. " " .. item.section .. " " .. item.tab.name):lower()
            if found < 30 and haystack:find(query, 1, true) then
                found = found + 1
                local hit = button({ Size = UDim2.new(1, 0, 0, 40), LayoutOrder = found, Parent = results }, { corner() })
                label({ Text = item.name, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(10, 5), Size = UDim2.new(1, -20, 0, 16), Parent = hit })
                label({ Text = item.tab.name .. " / " .. item.section, TextSize = 11, TextColor3 = Theme.Muted, Position = UDim2.fromOffset(10, 22), Size = UDim2.new(1, -20, 0, 13), Parent = hit })
                hover(hit, Theme.Item, Theme.Hover)
                hit.Activated:Connect(function() jumpTo(item) end)
            end
        end
        if found == 0 then
            label({ Text = "Không có chức năng nào khớp. Thử gõ ít chữ hơn.", TextColor3 = Theme.Muted, TextWrapped = true, Size = UDim2.new(1, 0, 0, 40), Parent = results })
        end
    end)

    local Window = {}

    function Window:AddTab(info)
        info = info or {}
        local tab = { name = tostring(info.Name or ("Tab " .. (#tabNames + 1))) }
        table.insert(tabNames, tab.name)

        tab.button = button({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = #tabNames, Parent = sidebar }, { corner() })
        tab.marker = new("Frame", { BackgroundColor3 = accent, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 14), Visible = false, Parent = tab.button }, { corner(2) })
        tab.text = label({ Text = tab.name, TextColor3 = Theme.Muted, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -13, 1, 0), Parent = tab.button })
        tab.page = new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = content })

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

            local card = new("Frame", { BackgroundColor3 = Theme.Card, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = sectionCount, Parent = column }, { corner(8), vlist(0) })
            local head = button({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 1, Parent = card })
            label({ Text = sectionName, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -38, 1, 0), Parent = head })
            local sign = label({ Text = "", TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(1, -28, 0, 0), Size = UDim2.new(0, 20, 1, 0), Parent = head })
            local body = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = card }, { padding(0, 6, 6, 6), vlist(5) })

            local function setOpen(open)
                body.Visible = open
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
            local function register(name, frame)
                table.insert(items, { name = name, section = sectionName, tab = tab, column = column, frame = frame, open = function() setOpen(true) end })
            end
            local function row(height)
                return new("Frame", { BackgroundColor3 = Theme.Item, Size = UDim2.new(1, 0, 0, height), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = body }, { corner() })
            end
            local function pressRow()
                return button({ Size = UDim2.new(1, 0, 0, 34), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), Parent = body }, { corner() })
            end
            local function rowTitle(parent, text, size)
                return label({ Text = text, TextWrapped = true, Position = UDim2.fromOffset(10, 0), Size = size, AutomaticSize = Enum.AutomaticSize.Y, Parent = parent }, { padding(6, 0) })
            end

            local Section = {}

            function Section:AddButton(opt)
                opt = opt or {}
                local name = tostring(opt.Name or "Button")
                local r = pressRow()
                stroke().Parent = r
                label({ Text = name, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 34), AutomaticSize = Enum.AutomaticSize.Y, Parent = r }, { padding(6, 8) })
                hover(r, Theme.Item, Theme.Hover)
                r.Activated:Connect(function()
                    r.BackgroundColor3 = accent:Lerp(Theme.Item, 0.45)
                    tween(r, 0.4, { BackgroundColor3 = Theme.Item })
                    fire(opt.Callback)
                end)
                register(name, r)
            end

            function Section:AddToggle(opt)
                opt = opt or {}
                local name = tostring(opt.Name or "Toggle")
                local r = pressRow()
                local text = rowTitle(r, name, UDim2.new(1, -60, 0, 34))
                local track = new("Frame", { BackgroundColor3 = Theme.Off, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0, 17), Size = UDim2.fromOffset(34, 18), Parent = r }, { corner(9) })
                local knob = new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(14, 14), Parent = track }, { corner(7) })

                local Toggle = { Value = false }
                function Toggle:Set(value)
                    value = value and true or false
                    self.Value = value
                    tween(track, 0.16, { BackgroundColor3 = value and accent or Theme.Off })
                    tween(knob, 0.16, { Position = UDim2.fromOffset(value and 18 or 2, 2) })
                    tween(text, 0.16, { TextColor3 = value and Theme.Text or Theme.Muted })
                    setConfig(name, value)
                    fire(opt.Callback, value)
                end
                r.Activated:Connect(function() Toggle:Set(not Toggle.Value) end)
                Toggle:Set(getConfig(name, opt.Default or false))
                register(name, r)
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
                padding(6, 8, 6, 10).Parent = r
                vlist(2).Parent = r
                label({ Text = name, TextWrapped = true, Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = r })
                local line = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 2, Parent = r })
                local track = button({ BackgroundTransparency = 1, Size = UDim2.new(1, -62, 1, 0), Parent = line })
                local rail = new("Frame", { BackgroundColor3 = Theme.Off, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 5), Parent = track }, { corner(3) })
                local fill = new("Frame", { BackgroundColor3 = accent, Size = UDim2.fromScale(0, 1), Parent = rail }, { corner(3) })
                new("Frame", { BackgroundColor3 = Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(12, 12), Parent = fill }, { corner(6) })
                -- bấm vào số để gõ giá trị chính xác
                local box = textbox({ TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = accent, Font = Enum.Font.GothamBold, ClearTextOnFocus = true, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(50, 22), Parent = line }, { corner(5) })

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
                    column.ScrollingEnabled = false -- đang kéo thì không cuộn trang
                    startDrag(press, fromX, function() column.ScrollingEnabled = true end)
                    fromX(press.Position)
                end)
                box.FocusLost:Connect(function()
                    apply(tonumber((box.Text:gsub(",", "."))) or Slider.Value)
                end)

                Slider:Set(getConfig(name, opt.Default or 50))
                register(name, r)
                return Slider
            end

            function Section:AddDropdown(opt)
                opt = opt or {}
                local name = tostring(opt.Name or "Dropdown")
                local r = row(34)
                vlist(0).Parent = r
                local head = button({ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 34), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = r })
                rowTitle(head, name, UDim2.new(0.55, -10, 0, 34))
                local chosen = label({ Text = "", TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.new(0.55, 4, 0, 0), Size = UDim2.new(0.45, -26, 0, 34), Parent = head })
                local arrow = label({ Text = "▼", TextSize = 9, TextColor3 = Theme.Muted, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(1, -20, 0, 0), Size = UDim2.fromOffset(14, 34), Parent = head })

                local panel = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 2, Parent = r }, { padding(0, 6, 6, 6), vlist(4) })
                local filter = textbox({ PlaceholderText = "Lọc danh sách...", Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 1, Visible = false, Parent = panel }, { corner(5), padding(0, 8) })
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
                    if open and closeDropdown then closeDropdown() end -- chỉ mở 1 cái
                    panel.Visible = open
                    arrow.Text = open and "▲" or "▼"
                    closeDropdown = open and function() setOpen(false) end or nil
                    if open then task.defer(resize) end
                end
                head.Activated:Connect(function() setOpen(not panel.Visible) end)

                local Dropdown = { Value = nil }
                local entries = {}
                local function paint()
                    for _, e in ipairs(entries) do
                        local on = e.text == Dropdown.Value
                        e.button.BackgroundTransparency = on and 0 or 1
                        e.button.TextColor3 = on and accent or Theme.Text
                    end
                    chosen.Text = Dropdown.Value or "Chọn"
                    chosen.TextColor3 = Dropdown.Value and accent or Theme.Muted
                end
                local function choose(text)
                    Dropdown.Value = text
                    paint()
                    setConfig(name, text)
                    fire(opt.Callback, text)
                end
                function Dropdown:Add(options)
                    for _, option in pairs(options or {}) do
                        local text = tostring(option)
                        local b = button({ Text = text, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, BackgroundColor3 = Theme.Hover, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = #entries + 1, Parent = optionList }, { corner(5), padding(0, 8) })
                        table.insert(entries, { text = text, button = b })
                        b.Activated:Connect(function()
                            choose(text)
                            setOpen(false)
                        end)
                    end
                    filter.Visible = #entries > 6
                    paint()
                end
                function Dropdown:Set(value)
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
                    local stillThere = false
                    for _, e in ipairs(entries) do
                        if e.text == self.Value then stillThere = true end
                    end
                    if not stillThere then self.Value = nil end
                    paint()
                end
                filter:GetPropertyChangedSignal("Text"):Connect(function()
                    local q = filter.Text:lower()
                    for _, e in ipairs(entries) do
                        e.button.Visible = e.text:lower():find(q, 1, true) ~= nil
                    end
                end)

                Dropdown:Add(opt.Options)
                Dropdown:Set(getConfig(name, opt.Default or ""))
                register(name, r)
                return Dropdown
            end

            function Section:AddParagraph(opt)
                opt = opt or {}
                local r = row(0)
                padding(8, 10).Parent = r
                vlist(3).Parent = r
                local heading = label({ Text = tostring(opt.Name or "Paragraph"), Font = Enum.Font.GothamBold, TextWrapped = true, Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = r })
                local desc = label({ Text = tostring(opt.Description or ""), TextSize = 12, TextColor3 = Theme.Muted, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2, Parent = r })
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
                register(heading.Text, r)
                return Paragraph
            end

            function Section:AddInput(opt)
                opt = opt or {}
                local name = tostring(opt.Name or "Input")
                local r = row(0)
                padding(6, 8, 8, 10).Parent = r
                vlist(4).Parent = r
                label({ Text = name, TextWrapped = true, Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = r })
                local box = textbox({ PlaceholderText = tostring(opt.PlaceHolderText or "Nhập ở đây..."), Text = tostring(opt.Default or ""), Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 2, Parent = r }, { corner(5), stroke(), padding(0, 8) })
                box.FocusLost:Connect(function() fire(opt.Callback, box.Text) end)
                register(name, r)
                return {
                    Set = function(_, value)
                        box.Text = tostring(value)
                        fire(opt.Callback, box.Text)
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

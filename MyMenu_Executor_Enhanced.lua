--[[
    MY MENU • ADMIN PANEL (Enhanced)
    Dùng cho trải nghiệm Roblox do bạn sở hữu/quản trị hoặc được cấp quyền.

    Chạy:
      • Roblox Studio: đặt dưới dạng LocalScript trong StarterPlayerScripts.
      • Executor: chạy ở client trong game của bạn, nếu môi trường cho phép.

    Yêu cầu phía game:
      • LocalPlayer có Attribute IsAdmin = true.
      • ReplicatedStorage có RemoteEvent tên AdminRemote.
      • Server phải tự xác minh quyền admin trong mọi nhánh OnServerEvent.

    Lưu ý: Script này chỉ là giao diện client. Nó không cấp quyền admin,
    không bypass kiểm tra server và không thể tự tạo quyền cho RemoteEvent.
]]

--// Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    warn("[MyMenu] Không tìm thấy LocalPlayer.")
    return
end

--// Permission + remote checks (không bỏ qua xác thực phía server)
local adminState = LocalPlayer:GetAttribute("IsAdmin")
if adminState == nil then
    local gotAttribute = false
    local attributeConnection
    attributeConnection = LocalPlayer:GetAttributeChangedSignal("IsAdmin"):Connect(function()
        if LocalPlayer:GetAttribute("IsAdmin") ~= nil then
            gotAttribute = true
            if attributeConnection then attributeConnection:Disconnect() end
        end
    end)

    local startedAt = os.clock()
    while not gotAttribute and os.clock() - startedAt < 8 do
        task.wait(0.1)
    end
    if attributeConnection then attributeConnection:Disconnect() end
    adminState = LocalPlayer:GetAttribute("IsAdmin")
end

if adminState ~= true then
    warn("[MyMenu] Tài khoản hiện tại không có IsAdmin = true.")
    return
end

local Remote = ReplicatedStorage:WaitForChild("AdminRemote", 10)
if not Remote or not Remote:IsA("RemoteEvent") then
    warn("[MyMenu] Không tìm thấy RemoteEvent ReplicatedStorage.AdminRemote.")
    return
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--// Clean up previous run (tránh tạo nhiều menu khi execute lại)
local oldGui = PlayerGui:FindFirstChild("MyMenu_Enhanced")
if oldGui then oldGui:Destroy() end
local oldBlur = Lighting:FindFirstChild("MyMenu_EnhancedBlur")
if oldBlur then oldBlur:Destroy() end

--// Theme
local Themes = {
    {
        Name = "Violet",
        Accent = Color3.fromRGB(139, 111, 255),
        Accent2 = Color3.fromRGB(72, 205, 255),
        Gradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(139, 111, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(72, 205, 255)),
        }),
    },
    {
        Name = "Sunset",
        Accent = Color3.fromRGB(255, 105, 165),
        Accent2 = Color3.fromRGB(255, 174, 91),
        Gradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 165)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 174, 91)),
        }),
    },
    {
        Name = "Mint",
        Accent = Color3.fromRGB(54, 211, 153),
        Accent2 = Color3.fromRGB(67, 183, 255),
        Gradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(54, 211, 153)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(67, 183, 255)),
        }),
    },
    {
        Name = "Crimson",
        Accent = Color3.fromRGB(255, 83, 105),
        Accent2 = Color3.fromRGB(255, 151, 91),
        Gradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 83, 105)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 151, 91)),
        }),
    },
}

local Theme = Themes[1]
local Palette = {
    Background = Color3.fromRGB(13, 16, 27),
    Sidebar = Color3.fromRGB(19, 23, 38),
    Surface = Color3.fromRGB(27, 32, 50),
    Surface2 = Color3.fromRGB(34, 40, 61),
    SurfaceHover = Color3.fromRGB(42, 49, 73),
    Text = Color3.fromRGB(242, 244, 255),
    Muted = Color3.fromRGB(143, 153, 180),
    Border = Color3.fromRGB(58, 67, 94),
    Track = Color3.fromRGB(48, 56, 80),
    Green = Color3.fromRGB(75, 220, 156),
    Red = Color3.fromRGB(255, 105, 120),
}

local GradientObjects = {}
local Connections = {}
local ActiveTweens = {}
local NotificationsEnabled = true
local BlurEnabled = true
local IsOpen = true
local CurrentTab = 1
local ToastSerial = 0

local function trackConnection(connection)
    table.insert(Connections, connection)
    return connection
end

local function create(className, properties, parent)
    local object = Instance.new(className)
    if object:IsA("GuiObject") then
        object.BorderSizePixel = 0
    end
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function corner(object, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, object)
    return object
end

local function stroke(object, color, thickness, transparency)
    return create("UIStroke", {
        Color = color or Palette.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, object)
end

local function gradient(object, sequence)
    local grad = create("UIGradient", {
        Color = sequence or Theme.Gradient,
        Rotation = 0,
    }, object)
    table.insert(GradientObjects, grad)
    return grad
end

local function animate(object, properties, duration, style, direction)
    if not object or not object.Parent then return end
    if ActiveTweens[object] then
        ActiveTweens[object]:Cancel()
        ActiveTweens[object] = nil
    end
    local info = TweenInfo.new(
        duration or 0.22,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(object, info, properties)
    ActiveTweens[object] = tween
    tween:Play()
    tween.Completed:Connect(function()
        if ActiveTweens[object] == tween then
            ActiveTweens[object] = nil
        end
    end)
    return tween
end

local function makeLabel(parent, value, position, size, textSize, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Position = position,
        Size = size,
        Text = value,
        Font = font or Enum.Font.GothamMedium,
        TextSize = textSize or 13,
        TextColor3 = color or Palette.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end

local function makeButton(parent, value, position, size, options)
    options = options or {}
    local button = create("TextButton", {
        Position = position,
        Size = size,
        BackgroundColor3 = options.Color or Palette.Surface2,
        BackgroundTransparency = options.Transparency or 0,
        Text = value or "",
        TextColor3 = options.TextColor or Palette.Text,
        TextSize = options.TextSize or 12,
        Font = options.Font or Enum.Font.GothamSemibold,
        AutoButtonColor = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
    corner(button, options.Radius or 10)

    trackConnection(button.MouseEnter:Connect(function()
        if options.Hover ~= false then
            animate(button, { BackgroundColor3 = options.HoverColor or Palette.SurfaceHover }, 0.12)
        end
    end))
    trackConnection(button.MouseLeave:Connect(function()
        animate(button, { BackgroundColor3 = options.Color or Palette.Surface2 }, 0.12)
    end))
    return button
end

local function makeCard(parent, height, order)
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = Palette.Surface,
        LayoutOrder = order or 1,
    }, parent)
    corner(card, 14)
    stroke(card, Palette.Border, 1, 0.45)
    return card
end

local function addListLayout(parent, padding)
    return create("UIListLayout", {
        Padding = UDim.new(0, padding or 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function addPagePadding(page, left, right, top, bottom)
    create("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, page)
end

--// ScreenGui + blur
local Gui = create("ScreenGui", {
    Name = "MyMenu_Enhanced",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 100,
}, PlayerGui)

local Blur = create("BlurEffect", {
    Name = "MyMenu_EnhancedBlur",
    Size = 0,
    Enabled = true,
}, Lighting)

--// Main window
local WINDOW_WIDTH, WINDOW_HEIGHT = 570, 390
local Window = corner(create("Frame", {
    Name = "Window",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(WINDOW_WIDTH, WINDOW_HEIGHT),
    BackgroundColor3 = Palette.Background,
    BackgroundTransparency = 0.025,
    ClipsDescendants = true,
    Active = true,
}, Gui), 19)

local WindowStroke = stroke(Window, Theme.Accent, 1.35, 0.12)
grad(WindowStroke, Theme.Gradient)
local WindowScale = create("UIScale", { Scale = 0 }, Window)

local Sidebar = corner(create("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(9, 9),
    Size = UDim2.new(0, 150, 1, -18),
    BackgroundColor3 = Palette.Sidebar,
}, Window), 15)

local Topbar = create("Frame", {
    Name = "Topbar",
    Position = UDim2.fromOffset(171, 9),
    Size = UDim2.new(1, -180, 0, 62),
    BackgroundTransparency = 1,
    Active = true,
}, Window)

local Content = create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(171, 79),
    Size = UDim2.new(1, -180, 1, -88),
    BackgroundTransparency = 1,
}, Window)

--// Sidebar branding
local BrandMark = corner(create("Frame", {
    Position = UDim2.fromOffset(13, 14),
    Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Theme.Accent,
}, Sidebar), 11)
grad(BrandMark, Theme.Gradient)
makeLabel(BrandMark, "M", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), 17, Color3.new(1, 1, 1), Enum.Font.GothamBlack).TextXAlignment = Enum.TextXAlignment.Center
makeLabel(Sidebar, "MY MENU", UDim2.fromOffset(56, 13), UDim2.fromOffset(82, 20), 14, Palette.Text, Enum.Font.GothamBlack)
makeLabel(Sidebar, "ADMIN CONSOLE", UDim2.fromOffset(56, 32), UDim2.fromOffset(82, 15), 8, Palette.Muted, Enum.Font.GothamBold)

local UserCard = corner(create("Frame", {
    Position = UDim2.new(0, 10, 1, -57),
    Size = UDim2.new(1, -20, 0, 44),
    BackgroundColor3 = Palette.Surface,
}, Sidebar), 11)
local Avatar = corner(create("ImageLabel", {
    Position = UDim2.fromOffset(7, 7),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Palette.Surface2,
    Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
}, UserCard), 9)
makeLabel(UserCard, LocalPlayer.DisplayName, UDim2.fromOffset(44, 6), UDim2.new(1, -50, 0, 17), 10, Palette.Text, Enum.Font.GothamBold)
makeLabel(UserCard, "ADMIN ACCESS", UDim2.fromOffset(44, 23), UDim2.new(1, -50, 0, 13), 8, Theme.Accent2, Enum.Font.GothamBold)

local NavHolder = create("Frame", {
    Position = UDim2.fromOffset(9, 76),
    Size = UDim2.new(1, -18, 0, 170),
    BackgroundTransparency = 1,
}, Sidebar)
addListLayout(NavHolder, 7)

local NavItems = {
    { Name = "Tổng quan", Icon = "⌂" },
    { Name = "Di chuyển", Icon = "↗" },
    { Name = "Người chơi", Icon = "◎" },
    { Name = "Cài đặt", Icon = "⚙" },
}
local NavButtons = {}
local Pages = {}

--// Content header
local PageTitle = makeLabel(Topbar, "TỔNG QUAN", UDim2.fromOffset(2, 4), UDim2.new(1, -48, 0, 27), 17, Palette.Text, Enum.Font.GothamBlack)
local PageSubtitle = makeLabel(Topbar, "Bảng điều khiển quản trị", UDim2.fromOffset(3, 31), UDim2.new(1, -48, 0, 18), 10, Palette.Muted)

local CloseButton = makeButton(Topbar, "×", UDim2.new(1, -34, 0, 7), UDim2.fromOffset(30, 30), {
    Color = Palette.Surface,
    HoverColor = Color3.fromRGB(125, 47, 65),
    TextSize = 20,
    Radius = 10,
})

--// Notification toast
local Toast = corner(create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, -62),
    Size = UDim2.fromOffset(300, 42),
    BackgroundColor3 = Palette.Surface2,
    ZIndex = 20,
}, Gui), 12)
local ToastStroke = stroke(Toast, Theme.Accent, 1.2, 0.1)
grad(ToastStroke, Theme.Gradient)
local ToastText = makeLabel(Toast, "", UDim2.fromOffset(14, 0), UDim2.new(1, -28, 1, 0), 11, Palette.Text, Enum.Font.GothamSemibold)
ToastText.ZIndex = 21

local function notify(message)
    if not NotificationsEnabled then return end
    ToastSerial += 1
    local thisToast = ToastSerial
    ToastText.Text = tostring(message)
    animate(Toast, { Position = UDim2.new(0.5, 0, 0, 14) }, 0.28, Enum.EasingStyle.Back)
    task.delay(2.1, function()
        if Toast.Parent and thisToast == ToastSerial then
            animate(Toast, { Position = UDim2.new(0.5, 0, 0, -62) }, 0.22, Enum.EasingStyle.Quad)
        end
    end)
end

--// Server request helper
local function sendAdminRequest(action, value)
    local ok, err = pcall(function()
        if value == nil then
            Remote:FireServer(action)
        else
            Remote:FireServer(action, value)
        end
    end)
    if not ok then
        warn("[MyMenu] Không gửi được yêu cầu:", err)
        notify("Không gửi được yêu cầu tới server")
        return false
    end
    return true
end

--// Pages
for index, item in ipairs(NavItems) do
    local nav = makeButton(NavHolder, "", UDim2.new(), UDim2.new(1, 0, 0, 36), {
        Color = Palette.Sidebar,
        HoverColor = Palette.Surface2,
        Radius = 10,
    })
    nav.LayoutOrder = index
    local icon = makeLabel(nav, item.Icon, UDim2.fromOffset(11, 0), UDim2.fromOffset(22, 36), 17, Palette.Muted, Enum.Font.GothamBold)
    icon.TextXAlignment = Enum.TextXAlignment.Center
    local label = makeLabel(nav, item.Name, UDim2.fromOffset(42, 0), UDim2.new(1, -48, 1, 0), 11, Palette.Muted, Enum.Font.GothamSemibold)
    NavButtons[index] = { Button = nav, Icon = icon, Label = label }

    local page = create("ScrollingFrame", {
        Name = "Page" .. index,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = index == 1,
    }, Content)
    addPagePadding(page, 1, 5, 1, 8)
    addListLayout(page, 9)
    Pages[index] = page

    trackConnection(nav.Activated:Connect(function()
        CurrentTab = index
        for pageIndex, pageObject in ipairs(Pages) do
            pageObject.Visible = pageIndex == index
        end
        PageTitle.Text = string.upper(item.Name)
        PageSubtitle.Text = ({
            "Trạng thái và thao tác nhanh",
            "Tùy chỉnh chỉ số nhân vật",
            "Chọn người chơi để gửi yêu cầu dịch chuyển",
            "Tùy biến giao diện và thông báo",
        })[index]
        for navIndex, navObject in ipairs(NavButtons) do
            local selected = navIndex == index
            navObject.Button.BackgroundColor3 = selected and Palette.Surface2 or Palette.Sidebar
            navObject.Icon.TextColor3 = selected and Theme.Accent2 or Palette.Muted
            navObject.Label.TextColor3 = selected and Palette.Text or Palette.Muted
        end
    end))
end

-- Set active nav visual
NavButtons[1].Button.BackgroundColor3 = Palette.Surface2
NavButtons[1].Icon.TextColor3 = Theme.Accent2
NavButtons[1].Label.TextColor3 = Palette.Text

--// Page 1: Overview
local OverviewPage = Pages[1]
local WelcomeCard = makeCard(OverviewPage, 94, 1)
local WelcomeAccent = corner(create("Frame", {
    Position = UDim2.fromOffset(0, 0),
    Size = UDim2.fromOffset(5, 94),
    BackgroundColor3 = Theme.Accent,
}, WelcomeCard), 4)
grad(WelcomeAccent, Theme.Gradient)
makeLabel(WelcomeCard, "Xin chào, " .. LocalPlayer.DisplayName, UDim2.fromOffset(17, 13), UDim2.new(1, -28, 0, 24), 16, Palette.Text, Enum.Font.GothamBold)
makeLabel(WelcomeCard, "Bảng admin đã sẵn sàng. Chọn một mục ở thanh bên để bắt đầu.", UDim2.fromOffset(17, 42), UDim2.new(1, -32, 0, 34), 10, Palette.Muted)

local StatusCard = makeCard(OverviewPage, 68, 2)
local StatusDot = corner(create("Frame", {
    Position = UDim2.fromOffset(15, 21),
    Size = UDim2.fromOffset(9, 9),
    BackgroundColor3 = Palette.Green,
}, StatusCard), 5)
makeLabel(StatusCard, "KẾT NỐI CLIENT", UDim2.fromOffset(34, 10), UDim2.new(1, -48, 0, 19), 9, Palette.Muted, Enum.Font.GothamBold)
makeLabel(StatusCard, "AdminRemote đã được tìm thấy", UDim2.fromOffset(34, 29), UDim2.new(1, -48, 0, 22), 12, Palette.Text, Enum.Font.GothamSemibold)

local QuickCard = makeCard(OverviewPage, 104, 3)
makeLabel(QuickCard, "THAO TÁC NHANH", UDim2.fromOffset(14, 9), UDim2.new(1, -25, 0, 18), 9, Palette.Muted, Enum.Font.GothamBold)
local QuickMove = makeButton(QuickCard, "Di chuyển", UDim2.fromOffset(13, 39), UDim2.new(0.5, -18, 0, 42), {
    Color = Palette.Surface2,
    Radius = 10,
})
local QuickSettings = makeButton(QuickCard, "Cài đặt", UDim2.new(0.5, 5, 0, 39), UDim2.new(0.5, -18, 0, 42), {
    Color = Palette.Surface2,
    Radius = 10,
})
trackConnection(QuickMove.Activated:Connect(function() NavButtons[2].Button:Activate() end))
trackConnection(QuickSettings.Activated:Connect(function() NavButtons[4].Button:Activate() end))

--// Page 2: Movement sliders
local MovementPage = Pages[2]
local SliderResetters = {}

local function createSlider(parent, title, description, action, minimum, maximum, defaultValue, order)
    local card = makeCard(parent, 86, order)
    makeLabel(card, title, UDim2.fromOffset(14, 8), UDim2.new(1, -85, 0, 18), 12, Palette.Text, Enum.Font.GothamBold)
    makeLabel(card, description, UDim2.fromOffset(14, 27), UDim2.new(1, -28, 0, 14), 9, Palette.Muted)

    local valueLabel = makeLabel(card, tostring(defaultValue), UDim2.new(1, -66, 0, 8), UDim2.fromOffset(52, 18), 12, Theme.Accent2, Enum.Font.GothamBold)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right

    local track = corner(create("Frame", {
        Position = UDim2.fromOffset(14, 60),
        Size = UDim2.new(1, -28, 0, 5),
        BackgroundColor3 = Palette.Track,
    }, card), 4)
    local fill = corner(create("Frame", {
        Size = UDim2.fromScale((defaultValue - minimum) / (maximum - minimum), 1),
        BackgroundColor3 = Theme.Accent,
    }, track), 4)
    gradient(fill, Theme.Gradient)
    local knob = corner(create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Color3.fromRGB(248, 249, 255),
    }, fill), 7)
    stroke(knob, Theme.Accent, 1.2, 0)

    local hitbox = create("TextButton", {
        Position = UDim2.fromOffset(8, 48),
        Size = UDim2.new(1, -16, 0, 29),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, card)

    local currentValue = defaultValue
    local dragging = false
    local function render(value)
        currentValue = math.clamp(math.floor(value + 0.5), minimum, maximum)
        valueLabel.Text = tostring(currentValue)
        local alpha = (currentValue - minimum) / (maximum - minimum)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
    end

    local function updateFromX(x)
        local width = track.AbsoluteSize.X
        if width <= 0 then return end
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        render(minimum + (maximum - minimum) * alpha)
    end

    trackConnection(hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
        end
    end))

    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end))

    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if sendAdminRequest(action, currentValue) then
                notify(title .. ": " .. currentValue .. " (đã gửi yêu cầu)")
            end
        end
    end))

    local resetter = function()
        render(defaultValue)
    end
    table.insert(SliderResetters, resetter)
    render(defaultValue)

    return {
        Set = render,
        Get = function() return currentValue end,
    }
end

createSlider(MovementPage, "Tốc độ chạy", "Giá trị đề xuất mặc định: 16", "speed", 16, 100, 16, 1)
createSlider(MovementPage, "Lực nhảy", "Giá trị đề xuất mặc định: 50", "jump", 50, 200, 50, 2)

local ResetButton = makeButton(MovementPage, "Khôi phục mặc định", UDim2.new(), UDim2.new(1, 0, 0, 40), {
    Color = Theme.Accent,
    HoverColor = Theme.Accent2,
    TextSize = 11,
    Radius = 11,
})
ResetButton.LayoutOrder = 3
grad(ResetButton, Theme.Gradient)
trackConnection(ResetButton.Activated:Connect(function()
    if sendAdminRequest("reset") then
        for _, resetter in ipairs(SliderResetters) do resetter() end
        notify("Đã gửi yêu cầu khôi phục mặc định")
    end
end))

--// Page 3: Player list + search
local PlayerPage = Pages[3]
local SearchCard = makeCard(PlayerPage, 50, 1)
local SearchBox = corner(create("TextBox", {
    Position = UDim2.fromOffset(10, 8),
    Size = UDim2.new(1, -92, 0, 34),
    BackgroundColor3 = Palette.Surface2,
    PlaceholderText = "Tìm theo tên hoặc @username...",
    PlaceholderColor3 = Palette.Muted,
    Text = "",
    ClearTextOnFocus = false,
    TextColor3 = Palette.Text,
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, SearchCard), 9)
create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, SearchBox)
local RefreshButton = makeButton(SearchCard, "↻", UDim2.new(1, -72, 0, 8), UDim2.fromOffset(62, 34), {
    Color = Palette.Surface2,
    TextSize = 18,
    Radius = 9,
})

local PlayerListCard = makeCard(PlayerPage, 48, 2)
local PlayerList = create("Frame", {
    Position = UDim2.fromOffset(9, 8),
    Size = UDim2.new(1, -18, 0, 32),
    BackgroundTransparency = 1,
}, PlayerListCard)
addListLayout(PlayerList, 7)

local function clearPlayerRows()
    for _, child in ipairs(PlayerList:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

local function refreshPlayers()
    if not PlayerList.Parent then return end
    clearPlayerRows()
    local query = string.lower(SearchBox.Text or "")
    local matches = {}

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= LocalPlayer then
            local display = string.lower(target.DisplayName or "")
            local username = string.lower(target.Name or "")
            if query == "" or string.find(display, query, 1, true) or string.find(username, query, 1, true) then
                table.insert(matches, target)
            end
        end
    end

    table.sort(matches, function(a, b)
        return string.lower(a.DisplayName) < string.lower(b.DisplayName)
    end)

    if #matches == 0 then
        local empty = makeLabel(PlayerList, query == "" and "Không có người chơi khác trong server." or "Không tìm thấy người chơi phù hợp.", UDim2.new(), UDim2.new(1, 0, 0, 36), 10, Palette.Muted)
        empty.LayoutOrder = 1
    else
        for index, target in ipairs(matches) do
            local row = corner(create("Frame", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = Palette.Surface2,
                LayoutOrder = index,
            }, PlayerList), 10)
            local avatar = corner(create("ImageLabel", {
                Position = UDim2.fromOffset(7, 7),
                Size = UDim2.fromOffset(34, 34),
                BackgroundColor3 = Palette.Track,
                Image = "rbxthumb://type=AvatarHeadShot&id=" .. target.UserId .. "&w=150&h=150",
            }, row), 8)
            makeLabel(row, target.DisplayName, UDim2.fromOffset(49, 5), UDim2.new(1, -145, 0, 19), 10, Palette.Text, Enum.Font.GothamSemibold)
            makeLabel(row, "@" .. target.Name, UDim2.fromOffset(49, 24), UDim2.new(1, -145, 0, 14), 8, Palette.Muted)
            local teleportButton = makeButton(row, "Dịch chuyển", UDim2.new(1, -91, 0, 9), UDim2.fromOffset(82, 30), {
                Color = Theme.Accent,
                HoverColor = Theme.Accent2,
                TextSize = 9,
                Radius = 8,
            })
            gradient(teleportButton, Theme.Gradient)
            trackConnection(teleportButton.Activated:Connect(function()
                if target.Parent == Players and target ~= LocalPlayer then
                    if sendAdminRequest("teleport", target) then
                        notify("Đã gửi yêu cầu dịch chuyển tới " .. target.DisplayName)
                    end
                else
                    notify("Người chơi không còn trong server")
                    refreshPlayers()
                end
            end))
        end
    end

    task.defer(function()
        if PlayerListCard.Parent then
            local layout = PlayerList:FindFirstChildOfClass("UIListLayout")
            local height = layout and layout.AbsoluteContentSize.Y or 36
            PlayerList.Size = UDim2.new(1, -18, 0, math.max(height, 36))
            PlayerListCard.Size = UDim2.new(1, 0, 0, math.max(height + 16, 52))
        end
    end)
end

trackConnection(SearchBox:GetPropertyChangedSignal("Text"):Connect(refreshPlayers))
trackConnection(RefreshButton.Activated:Connect(function()
    refreshPlayers()
    notify("Đã làm mới danh sách")
end))
trackConnection(Players.PlayerAdded:Connect(refreshPlayers))
trackConnection(Players.PlayerRemoving:Connect(refreshPlayers))
refreshPlayers()

--// Page 4: Settings
local SettingsPage = Pages[4]
local function createToggle(parent, title, description, initialValue, order, callback)
    local card = makeCard(parent, 62, order)
    makeLabel(card, title, UDim2.fromOffset(13, 8), UDim2.new(1, -92, 0, 19), 11, Palette.Text, Enum.Font.GothamBold)
    makeLabel(card, description, UDim2.fromOffset(13, 29), UDim2.new(1, -92, 0, 17), 9, Palette.Muted)

    local toggle = makeButton(card, "", UDim2.new(1, -62, 0, 18), UDim2.fromOffset(48, 26), {
        Color = Palette.Track,
        Hover = false,
        Radius = 13,
    })
    local knob = corner(create("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(20, 20),
        BackgroundColor3 = Color3.fromRGB(245, 247, 255),
    }, toggle), 10)

    local enabled = initialValue
    local function render()
        animate(toggle, { BackgroundColor3 = enabled and Theme.Accent or Palette.Track }, 0.18)
        animate(knob, { Position = UDim2.fromOffset(enabled and 25 or 3, 3) }, 0.2, Enum.EasingStyle.Back)
    end
    render()

    trackConnection(toggle.Activated:Connect(function()
        enabled = not enabled
        render()
        callback(enabled)
        notify((enabled and "Đã bật " or "Đã tắt ") .. title)
    end))
    return {
        Get = function() return enabled end,
        Set = function(value) enabled = value == true; render() end,
    }
end

createToggle(SettingsPage, "Làm mờ nền", "Tạo hiệu ứng blur khi menu mở", true, 1, function(value)
    BlurEnabled = value
    animate(Blur, { Size = (IsOpen and BlurEnabled) and 13 or 0 }, 0.2)
end)

createToggle(SettingsPage, "Thông báo", "Hiện thông báo khi thao tác", true, 2, function(value)
    NotificationsEnabled = value
end)

local ThemeCard = makeCard(SettingsPage, 82, 3)
makeLabel(ThemeCard, "MÀU GIAO DIỆN", UDim2.fromOffset(13, 8), UDim2.new(1, -25, 0, 18), 9, Palette.Muted, Enum.Font.GothamBold)
makeLabel(ThemeCard, "Chọn tông màu bạn muốn sử dụng", UDim2.fromOffset(13, 27), UDim2.new(1, -25, 0, 16), 9, Palette.Muted)

local ThemeButtons = {}
for index, theme in ipairs(Themes) do
    local dot = makeButton(ThemeCard, "", UDim2.fromOffset(14 + (index - 1) * 39, 51), UDim2.fromOffset(27, 22), {
        Color = theme.Accent,
        HoverColor = theme.Accent2,
        Radius = 8,
    })
    create("UIGradient", { Color = theme.Gradient }, dot)
    ThemeButtons[index] = dot
end

local function applyTheme(newTheme)
    Theme = newTheme
    for _, grad in ipairs(GradientObjects) do
        if grad and grad.Parent then grad.Color = Theme.Gradient end
    end
    WindowStroke.Color = Theme.Accent
    ToastStroke.Color = Theme.Accent
    StatusDot.BackgroundColor3 = Palette.Green
    for _, navObject in ipairs(NavButtons) do
        if navObject.Button and navObject.Button.Parent then
            if navObject.Label.Text == NavItems[CurrentTab].Name then
                navObject.Icon.TextColor3 = Theme.Accent2
            end
        end
    end
    for _, page in ipairs(Pages) do
        page.ScrollBarImageColor3 = Theme.Accent
    end
    notify("Đã đổi giao diện: " .. Theme.Name)
end

for index, theme in ipairs(Themes) do
    trackConnection(ThemeButtons[index].Activated:Connect(function()
        applyTheme(theme)
    end))
end

--// Window drag (chỉ kéo từ thanh tiêu đề)
local dragging = false
local dragStart
local startPosition
local activeDragInput

trackConnection(Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Window.Position
        activeDragInput = input
    end
end))

trackConnection(UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        if activeDragInput and input.UserInputType == Enum.UserInputType.Touch and input ~= activeDragInput then
            -- Touch movement được nhận qua InputChanged của cùng thao tác chạm.
        end
        local delta = input.Position - dragStart
        Window.Position = startPosition + UDim2.fromOffset(delta.X, delta.Y)
    end
end))

trackConnection(UserInputService.InputEnded:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
        activeDragInput = nil
    end
end))

--// Open / close + responsive scale
local OpenButton = makeButton(Gui, "M  MENU", UDim2.new(1, -116, 1, -62), UDim2.fromOffset(104, 42), {
    Color = Palette.Surface2,
    HoverColor = Theme.Accent,
    TextSize = 11,
    Radius = 12,
})
stroke(OpenButton, Theme.Accent, 1.2, 0.15)
local OpenGradient = gradient(OpenButton, Theme.Gradient)
OpenButton.Visible = false

local function getFitScale()
    local camera = workspace.CurrentCamera
    if not camera then return 1 end
    local viewport = camera.ViewportSize
    local scaleX = (viewport.X - 24) / WINDOW_WIDTH
    local scaleY = (viewport.Y - 90) / WINDOW_HEIGHT
    return math.clamp(math.min(scaleX, scaleY, 1), 0.42, 1)
end

local function updateScale()
    if IsOpen then
        animate(WindowScale, { Scale = getFitScale() }, 0.18)
    end
end

local function setOpen(value)
    IsOpen = value == true
    if IsOpen then
        Window.Visible = true
        OpenButton.Visible = false
    end
    animate(WindowScale, { Scale = IsOpen and getFitScale() or 0 }, 0.32, IsOpen and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
    animate(Blur, { Size = (IsOpen and BlurEnabled) and 13 or 0 }, 0.25)
    if not IsOpen then
        task.delay(0.34, function()
            if not IsOpen and Window.Parent then
                Window.Visible = false
                OpenButton.Visible = true
            end
        end)
    end
end

trackConnection(CloseButton.Activated:Connect(function() setOpen(false) end))
trackConnection(OpenButton.Activated:Connect(function() setOpen(true) end))
trackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightControl then
        setOpen(not IsOpen)
    end
end))

local cameraConnection
local function bindCamera()
    if cameraConnection then cameraConnection:Disconnect() end
    local camera = workspace.CurrentCamera
    if camera then
        cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        trackConnection(cameraConnection)
        updateScale()
    end
end

trackConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
bindCamera()

--// Cleanup connections when GUI is removed
trackConnection(Gui.Destroying:Connect(function()
    for _, connection in ipairs(Connections) do
        pcall(function() connection:Disconnect() end)
    end
    for object, tween in pairs(ActiveTweens) do
        pcall(function() tween:Cancel() end)
        ActiveTweens[object] = nil
    end
    if Blur and Blur.Parent then Blur:Destroy() end
end))

setOpen(true)
notify("My Menu đã khởi động")
print("[MyMenu] Enhanced Admin Panel loaded for", LocalPlayer.Name)

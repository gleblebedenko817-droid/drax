local Players = game:GetService("Players")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera
local myPallets = {}
local myFolders = {}
local ACTIVE_MODE = "off"
local DEBUG = false
-- Убираем старую копию GUI от предыдущего запуска в этой же сессии.
-- ВАЖНО: стоит ДО создания новых DraxHUD/DraxSplash/gui, иначе cleanup
-- уничтожает свежие (из-за этого пропали HUD со счётчиком и заставка).
do
    local pg = player and player:FindFirstChild("PlayerGui")
    if pg then
        for _, g in ipairs(pg:GetChildren()) do
            if g.Name == "script.drax" or g.Name == "DraxHUD"
                or g.Name == "DraxSplash" or g.Name == "DraxFollowShutter" then
                pcall(function() g:Destroy() end)
            end
        end
    end
end
-- ========================================================
-- SPLASH
-- ========================================================
local splashGui = Instance.new("ScreenGui")
splashGui.Name = "DraxSplash"
splashGui.ResetOnSpawn = false
splashGui.IgnoreGuiInset = true
splashGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
splashGui.DisplayOrder = 2147483647
splashGui.Parent = player:WaitForChild("PlayerGui")
local splashFrame = Instance.new("Frame")
splashFrame.Name = "SplashFrame"
splashFrame.Size = UDim2.new(1, 0, 1, 0)
splashFrame.Position = UDim2.new(0, 0, 0, 0)
splashFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
splashFrame.BackgroundTransparency = 0.75
splashFrame.BorderSizePixel = 0
splashFrame.ZIndex = 1
splashFrame.Parent = splashGui
local splashText = Instance.new("TextLabel")
splashText.Name = "SplashText"
splashText.AnchorPoint = Vector2.new(0.5, 0.5)
splashText.Position = UDim2.new(0.5, 0, 0.5, 0)
splashText.Size = UDim2.new(1, 0, 0, 80)
splashText.BackgroundTransparency = 1
splashText.Text = "drax.project"
splashText.TextColor3 = Color3.fromRGB(255, 255, 255)
splashText.Font = Enum.Font.GothamBold
splashText.TextSize = 56
splashText.TextTransparency = 1
splashText.TextStrokeTransparency = 0.2
splashText.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
splashText.TextXAlignment = Enum.TextXAlignment.Center
splashText.TextYAlignment = Enum.TextYAlignment.Center
splashText.ZIndex = 2
splashText.AutoLocalize = false
splashText.Parent = splashFrame

-- ===== НОВОГОДНЕЕ ОФОРМЛЕНИЕ: нарисовано из UI-элементов, без эмодзи =====
local nyDeco = {}
local function nyPart(parent, w, h, cx, cy, color, radius, rot)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.new(0, w, 0, h)
    f.Position = UDim2.new(0, cx, 0, cy)
    f.BackgroundColor3 = color
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Rotation = rot or 0
    f.ZIndex = 3
    f.Parent = parent
    if radius and radius > 0 then
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius)
        c.Parent = f
    end
    table.insert(nyDeco, f)
    return f
end
local function nyTriangle(parent, cx, top, baseW, height, rows, color)
    local rh = height / rows
    for i = 1, rows do
        local w = baseW * (i / rows)
        nyPart(parent, math.max(3, w), rh + 1.5, cx, top + rh * (i - 0.5), color, 1, 0)
    end
end

-- ширина надписи, чтобы шапка и ёлка стояли вплотную к ней
local nyTextW = 340
pcall(function()
    local ts = game:GetService("TextService")
    local v = ts:GetTextSize("drax.project", 56, Enum.Font.GothamBold, Vector2.new(1200, 200))
    if v and v.X and v.X > 50 then nyTextW = v.X end
end)
local nyGap = nyTextW / 2 + 52

-- ШАПКА Санты (слева)
local nyHat = Instance.new("Frame")
nyHat.Name = "NYHat"
nyHat.AnchorPoint = Vector2.new(0.5, 0.5)
nyHat.Position = UDim2.new(0.5, -nyGap, 0.5, -4)
nyHat.Size = UDim2.new(0, 84, 0, 84)
nyHat.BackgroundTransparency = 1
nyHat.Rotation = -12
nyHat.ZIndex = 3
nyHat.Parent = splashFrame
nyTriangle(nyHat, 44, 8, 50, 44, 11, Color3.fromRGB(206, 32, 44))          -- красный колпак
nyTriangle(nyHat, 44, 8, 30, 30, 9, Color3.fromRGB(228, 52, 62))            -- блик
nyPart(nyHat, 66, 16, 42, 62, Color3.fromRGB(250, 250, 253), 8, 0)          -- белая опушка
nyPart(nyHat, 20, 20, 46, 8, Color3.fromRGB(253, 253, 255), 10, 0)          -- помпон
nyPart(nyHat, 10, 10, 52, 6, Color3.fromRGB(226, 230, 240), 5, 0)           -- тень помпона

-- ЁЛКА (справа)
local nyTree = Instance.new("Frame")
nyTree.Name = "NYTree"
nyTree.AnchorPoint = Vector2.new(0.5, 0.5)
nyTree.Position = UDim2.new(0.5, nyGap, 0.5, 0)
nyTree.Size = UDim2.new(0, 84, 0, 84)
nyTree.BackgroundTransparency = 1
nyTree.ZIndex = 3
nyTree.Parent = splashFrame
nyPart(nyTree, 14, 14, 42, 74, Color3.fromRGB(120, 78, 40), 3, 0)           -- ствол
nyTriangle(nyTree, 42, 10, 30, 24, 7, Color3.fromRGB(38, 148, 66))          -- верхний ярус
nyTriangle(nyTree, 42, 28, 46, 24, 7, Color3.fromRGB(34, 138, 60))          -- средний ярус
nyTriangle(nyTree, 42, 48, 60, 26, 7, Color3.fromRGB(30, 128, 56))          -- нижний ярус
nyPart(nyTree, 15, 15, 42, 12, Color3.fromRGB(255, 214, 74), 2, 45)         -- звезда
nyPart(nyTree, 8, 8, 34, 38, Color3.fromRGB(240, 70, 70), 4, 0)             -- игрушка
nyPart(nyTree, 7, 7, 50, 50, Color3.fromRGB(90, 170, 255), 4, 0)            -- игрушка
nyPart(nyTree, 7, 7, 36, 62, Color3.fromRGB(255, 214, 74), 4, 0)            -- игрушка
nyPart(nyTree, 7, 7, 50, 28, Color3.fromRGB(255, 150, 210), 4, 0)           -- игрушка

task.delay(0.1, function()
    for _, f in ipairs(nyDeco) do
        TweenService:Create(f, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
    end
end)
local splashIn = TweenService:Create(splashText, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { TextTransparency = 0 })
splashIn:Play()

-- ===== СНЕГ на заставке =====
local snowFlakes = {}
local snowHolder = Instance.new("Frame")
snowHolder.Name = "NYSnow"
snowHolder.Size = UDim2.new(1, 0, 1, 0)
snowHolder.Position = UDim2.new(0, 0, 0, 0)
snowHolder.BackgroundTransparency = 1
snowHolder.BorderSizePixel = 0
snowHolder.ZIndex = 4
snowHolder.Parent = splashFrame
for i = 1, 70 do
    local f = Instance.new("Frame")
    local sz = 2 + math.random() * 5
    f.Name = "Flake"
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Size = UDim2.new(0, sz, 0, sz)
    f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    f.BackgroundTransparency = 0.1 + math.random() * 0.55
    f.BorderSizePixel = 0
    f.ZIndex = 4
    local cr = Instance.new("UICorner")
    cr.CornerRadius = UDim.new(1, 0)
    cr.Parent = f
    f.Parent = snowHolder
    table.insert(snowFlakes, {
        obj = f,
        x = math.random(),
        y = -math.random(),
        speed = 0.05 + math.random() * 0.13,
        drift = (math.random() - 0.5) * 0.05,
        phase = math.random() * 6.28,
    })
end
task.spawn(function()
    local t0 = tick()
    local dt = 1 / 30
    while splashGui.Parent do
        local now = tick() - t0
        for _, fl in ipairs(snowFlakes) do
            if fl.obj.Parent then
                fl.y = fl.y + fl.speed * dt
                if fl.y > 1.05 then
                    fl.y = -0.05
                    fl.x = math.random()
                end
                fl.x = fl.x + fl.drift * dt
                if fl.x > 1 then
                    fl.x = fl.x - 1
                elseif fl.x < 0 then
                    fl.x = fl.x + 1
                end
                local sway = math.sin(now * 1.2 + fl.phase) * 0.008
                fl.obj.Position = UDim2.new(fl.x + sway, 0, fl.y, 0)
            end
        end
        task.wait(dt)
    end
end)
task.delay(3.0, function()
    task.spawn(function()
        -- заставка живёт до тех пор, пока меню реально не готово:
        -- меню строится ниже по скрипту и может появиться позже 3 секунд
        local ok, menu = pcall(function()
            local pg = player:WaitForChild("PlayerGui", 10)
            return pg and pg:WaitForChild("script.drax", 20)
        end)
        menu = ok and menu or nil
        if menu then menu.Enabled = true end
        if cursorToMenu then
            pcall(cursorToMenu)
        else
            pcall(function() UserInputService.MouseIconEnabled = true end)
        end
        local splashOut = TweenService:Create(splashText, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1 })
        splashOut:Play()
        for _, f in ipairs(nyDeco) do
            TweenService:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
        end
        for _, fl in ipairs(snowFlakes) do
            pcall(function()
                TweenService:Create(fl.obj, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 }):Play()
            end)
        end
        local frameOut = TweenService:Create(splashFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 1 })
        frameOut:Play()
        frameOut.Completed:Connect(function()
            splashGui:Destroy()
        end)
    end)
end)
local hasMouse1 = (type(mouse1press) == "function") and (type(mouse1release) == "function")
local hasMouseClick = (type(mouse1click) == "function")
clickStats = { sent = 0, via = "-", err = "" }
local function toolActivate()
    -- если в руках игрушка/инструмент — активируем напрямую:
    -- работает даже когда синтетический клик не доходит до игры (античит/фокус окна)
    local ch = player.Character
    local tool = ch and ch:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
    end
end
local function sendClick()
    local done = false
    if hasMouseClick then
        local ok, err = pcall(mouse1click)
        done = ok
        clickStats.via = "mouse1click"
        if not ok then clickStats.err = tostring(err) end
    elseif hasMouse1 then
        local ok, err = pcall(function()
            mouse1press()
            task.wait(0.01)
            mouse1release()
        end)
        done = ok
        clickStats.via = "mouse1press"
        if not ok then clickStats.err = tostring(err) end
    end
    if not done then
        local ok, err = pcall(function()
            local pos = UserInputService:GetMouseLocation()
            VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
            VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
        end)
        done = ok
        clickStats.via = "VIM"
        if not ok then clickStats.err = tostring(err) end
    end
    toolActivate()
    clickStats.sent = clickStats.sent + 1
    return done
end
-- ========================================================
-- FOLLOW SHUTTER NETWORK (ReplicatedStorage)
-- ========================================================
local followShutterEvent
do
    local existing = ReplicatedStorage:FindFirstChild("drax_follow_shutter")
    if existing and existing:IsA("RemoteEvent") then
        followShutterEvent = existing
    else
        -- Ждём, пока сервер создаст событие (до 5 сек)
        followShutterEvent = ReplicatedStorage:WaitForChild("drax_follow_shutter", 5)
        if not followShutterEvent then
            -- Серверного relay нет — создаём локально (шторка у других работать НЕ будет)
            local ev = Instance.new("RemoteEvent")
            ev.Name = "drax_follow_shutter"
            ev.Parent = ReplicatedStorage
            followShutterEvent = ev
            warn("[Drax] Server relay not found — shutter won't work on other players.")
        end
    end
end
local shutterGui = Instance.new("ScreenGui")
shutterGui.Name = "DraxFollowShutter"
shutterGui.ResetOnSpawn = false
shutterGui.IgnoreGuiInset = true
shutterGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
shutterGui.DisplayOrder = 2147483647
shutterGui.Enabled = false
shutterGui.Parent = player:WaitForChild("PlayerGui")
local shutterFrame = Instance.new("Frame")
shutterFrame.Size = UDim2.new(1, 0, 1, 0)
shutterFrame.Position = UDim2.new(0, 0, 0, 0)
shutterFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shutterFrame.BackgroundTransparency = 0
shutterFrame.BorderSizePixel = 0
shutterFrame.ZIndex = 1
shutterFrame.Parent = shutterGui
followShutterEvent.OnClientEvent:Connect(function(targetUserId, enabled)
    if type(targetUserId) == "number" and targetUserId == player.UserId then
        shutterGui.Enabled = enabled and true or false
        if DEBUG then
            print("[Drax] shutter:", enabled)
        end
    end
end)
local function broadcastShutter(targetUserId, enabled)
    pcall(function()
        followShutterEvent:FireServer(targetUserId, enabled)
    end)
end
-- ========================================================
-- HUD
-- ========================================================
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "DraxHUD"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
hudGui.DisplayOrder = 2147483646
hudGui.Parent = player:WaitForChild("PlayerGui")
local hudFrame = Instance.new("Frame")
hudFrame.Name = "HUD"
hudFrame.Position = UDim2.new(0, 12, 0, 60)
hudFrame.Size = UDim2.new(0, 0, 0, 32)
hudFrame.AutomaticSize = Enum.AutomaticSize.X
hudFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
hudFrame.BackgroundTransparency = 0.1
hudFrame.BorderSizePixel = 0
hudFrame.Parent = hudGui
Instance.new("UICorner", hudFrame).CornerRadius = UDim.new(0, 6)
local hudStroke = Instance.new("UIStroke")
hudStroke.Color = Color3.fromRGB(60, 60, 70)
hudStroke.Thickness = 1
hudStroke.Transparency = 0.5
hudStroke.Parent = hudFrame
local hudGradient = Instance.new("UIGradient")
hudGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 12)),
}
hudGradient.Rotation = 90
hudGradient.Parent = hudFrame
local hudPad = Instance.new("UIPadding")
hudPad.PaddingLeft = UDim.new(0, 10)
hudPad.PaddingRight = UDim.new(0, 10)
hudPad.Parent = hudFrame
local hudLabel = Instance.new("TextLabel")
hudLabel.Size = UDim2.new(0, 0, 1, 0)
hudLabel.Position = UDim2.new(0, 0, 0, 0)
hudLabel.AutomaticSize = Enum.AutomaticSize.X
hudLabel.BackgroundTransparency = 1
hudLabel.Text = "☾ drax.project | --:-- MSK | -- fps | -- ms"
hudLabel.TextColor3 = Color3.fromRGB(235, 235, 245)
hudLabel.Font = Enum.Font.GothamMedium
hudLabel.TextSize = 13
hudLabel.TextXAlignment = Enum.TextXAlignment.Left
hudLabel.AutoLocalize = false
hudLabel.Parent = hudFrame
local function getMSKTime()
    return os.date("%H:%M")
end
local fps = 0
local frames = 0
local lastTime = tick()
RunService.RenderStepped:Connect(function()
    frames = frames + 1
    local currentTime = tick()
    if currentTime - lastTime >= 1 then
        fps = math.floor(frames / (currentTime - lastTime) + 0.5)
        frames = 0
        lastTime = currentTime
        local ping = 0
        pcall(function()
            local pingItem = Stats.Network.ServerStatsItem["Data Ping"]
            if pingItem then ping = math.floor(pingItem:GetValue()) end
        end)
        hudLabel.Text = string.format("☾ drax.project  |  %s MSK  |  %d fps  |  %d ms", getMSKTime(), fps, ping)
    end
end)
-- ========================================================
-- TOASTS (3.5 s): линелаг / кик / выход игрока
-- ========================================================
local toastGui = Instance.new("ScreenGui")
toastGui.Name = "DraxToasts"
toastGui.ResetOnSpawn = false
toastGui.IgnoreGuiInset = true
toastGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
toastGui.DisplayOrder = 2147483647
toastGui.Parent = player:WaitForChild("PlayerGui")
local toastHolder = Instance.new("Frame")
toastHolder.Name = "Holder"
toastHolder.AnchorPoint = Vector2.new(1, 0)
toastHolder.Position = UDim2.new(1, -12, 0, 12)
toastHolder.Size = UDim2.new(0, 300, 1, -90)
toastHolder.BackgroundTransparency = 1
toastHolder.BorderSizePixel = 0
toastHolder.Parent = toastGui
local toastLayout = Instance.new("UIListLayout")
toastLayout.Padding = UDim.new(0, 6)
toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Top
toastLayout.SortOrder = Enum.SortOrder.LayoutOrder
toastLayout.Parent = toastHolder
-- левый стек: сообщения о СОИХ действиях (сервер/другие игроки)
local toastHolderL = Instance.new("Frame")
toastHolderL.Name = "HolderLeft"
toastHolderL.AnchorPoint = Vector2.new(0, 0)
toastHolderL.Position = UDim2.new(0, 12, 0, 100) -- ниже HUD фпс/пинг (низ 92)
toastHolderL.Size = UDim2.new(0, 300, 1, -90)
toastHolderL.BackgroundTransparency = 1
toastHolderL.BorderSizePixel = 0
toastHolderL.Parent = toastGui
local toastLayoutL = Instance.new("UIListLayout")
toastLayoutL.Padding = UDim.new(0, 6)
toastLayoutL.HorizontalAlignment = Enum.HorizontalAlignment.Left
toastLayoutL.VerticalAlignment = Enum.VerticalAlignment.Top
toastLayoutL.SortOrder = Enum.SortOrder.LayoutOrder
toastLayoutL.Parent = toastHolderL
-- скрыть/показать левые (свои) сообщения: кнопка справа от стека
local selfToastsHidden = false
local selfToastBtn = Instance.new("TextButton")
selfToastBtn.Name = "SelfToastToggle"
selfToastBtn.Position = UDim2.new(0, 270, 0, 100)
selfToastBtn.Size = UDim2.new(0, 18, 0, 18)
selfToastBtn.BackgroundColor3 = Color3.fromRGB(30, 42, 72)
selfToastBtn.BorderSizePixel = 0
selfToastBtn.Text = "-"
selfToastBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
selfToastBtn.Font = Enum.Font.Code
selfToastBtn.TextSize = 13
selfToastBtn.AutoButtonColor = false
selfToastBtn.AutoLocalize = false
selfToastBtn.Parent = toastGui
Instance.new("UICorner", selfToastBtn).CornerRadius = UDim.new(0, 4)
local selfToastDrag = nil
local selfToastMoved = false
selfToastBtn.MouseButton1Click:Connect(function()
    if selfToastMoved then
        selfToastMoved = false
        return
    end
    selfToastsHidden = not selfToastsHidden
    toastHolderL.Visible = not selfToastsHidden
    selfToastBtn.Text = selfToastsHidden and "+" or "-"
end)
selfToastBtn.MouseButton1Down:Connect(function()
    local m = UserInputService:GetMouseLocation()
    local p = selfToastBtn.Position
    selfToastDrag = {
        off = Vector2.new(m.X - p.X.Offset, m.Y - p.Y.Offset),
        start = Vector2.new(p.X.Offset, p.Y.Offset),
    }
    selfToastMoved = false
end)
UserInputService.InputChanged:Connect(function(input)
    if not selfToastDrag then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    local m = input.Position
    local vs = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
    local x = math.clamp(m.X - selfToastDrag.off.X, 0, math.max(0, vs.X - 18))
    local y = math.clamp(m.Y - selfToastDrag.off.Y, 0, math.max(0, vs.Y - 18))
    if (Vector2.new(x, y) - selfToastDrag.start).Magnitude > 4 then
        selfToastMoved = true
    end
    selfToastBtn.Position = UDim2.new(0, x, 0, y)
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        selfToastDrag = nil
    end
end)

local toastSeq = 0
local function notifyToast(title, body, dur, left)
    dur = dur or 3.5
    if left and selfToastsHidden then return end
    toastSeq = toastSeq + 1
    local holder = left and toastHolderL or toastHolder
    local boxes = {}
    for _, c in ipairs(holder:GetChildren()) do
        if c:IsA("Frame") then table.insert(boxes, c) end
    end
    if #boxes >= 5 then
        table.sort(boxes, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
        pcall(function() boxes[1]:Destroy() end)
    end
    local box = Instance.new("Frame")
    box.Name = "Toast"
    box.LayoutOrder = toastSeq
    if left then
        box.Size = UDim2.new(0, 0, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.XY
    else
        box.Size = UDim2.new(1, 0, 0, 0)
        box.AutomaticSize = Enum.AutomaticSize.Y
    end
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0
    box.Parent = holder
    local inner = Instance.new("Frame")
    inner.Name = "Inner"
    if left then
        inner.Position = UDim2.new(0, 0, 0, 0)
        inner.Size = UDim2.new(0, 0, 0, 0)
        inner.AutomaticSize = Enum.AutomaticSize.XY
    else
        inner.Position = UDim2.new(0, 60, 0, 0)
        inner.Size = UDim2.new(1, 0, 0, 0)
        inner.AutomaticSize = Enum.AutomaticSize.Y
    end
    inner.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    inner.BackgroundTransparency = 1
    inner.BorderSizePixel = 0
    inner.Parent = box
    Instance.new("UICorner", inner).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(40, 44, 52)
    st.Thickness = 1
    st.Transparency = 1
    st.Parent = inner
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = inner
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.Parent = inner
    local tl = Instance.new("TextLabel")
    tl.BackgroundTransparency = 1
    if left then
        tl.Size = UDim2.new(0, 0, 0, 0)
        tl.AutomaticSize = Enum.AutomaticSize.XY
    else
        tl.Size = UDim2.new(1, 0, 0, 0)
        tl.AutomaticSize = Enum.AutomaticSize.Y
    end
    tl.Font = Enum.Font.Code
    tl.TextSize = 13
    tl.RichText = true
    tl.Text = "<b>" .. title .. "</b>"
    tl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tl.TextTransparency = 1
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.TextWrapped = not left
    tl.AutoLocalize = false
    tl.Parent = inner
    local bl = nil
    if body and body ~= "" then
        bl = Instance.new("TextLabel")
        bl.BackgroundTransparency = 1
        bl.Size = UDim2.new(1, 0, 0, 0)
        bl.AutomaticSize = Enum.AutomaticSize.Y
        bl.Font = Enum.Font.Code
        bl.TextSize = 12
        bl.Text = body
        bl.TextColor3 = Color3.fromRGB(180, 180, 190)
        bl.TextTransparency = 1
        bl.TextXAlignment = Enum.TextXAlignment.Left
        bl.TextWrapped = true
        bl.AutoLocalize = false
        bl.Parent = inner
    end
    -- появление: справа — сдвиг+проявление, слева — только проявление
    local inProps = { BackgroundTransparency = 0.05 }
    if not left then inProps.Position = UDim2.new(0, 0, 0, 0) end
    TweenService:Create(inner, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), inProps):Play()
    TweenService:Create(st, TweenInfo.new(0.22), { Transparency = 0.25 }):Play()
    TweenService:Create(tl, TweenInfo.new(0.22), { TextTransparency = 0 }):Play()
    if bl then
        TweenService:Create(bl, TweenInfo.new(0.22), { TextTransparency = 0 }):Play()
    end
    task.delay(dur, function()
        if not inner or not inner.Parent then return end
        local outInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local outProps = { BackgroundTransparency = 1 }
        if not left then outProps.Position = UDim2.new(0, 60, 0, 0) end
        local t1 = TweenService:Create(inner, outInfo, outProps)
        TweenService:Create(st, outInfo, { Transparency = 1 }):Play()
        TweenService:Create(tl, outInfo, { TextTransparency = 1 }):Play()
        if bl then
            TweenService:Create(bl, outInfo, { TextTransparency = 1 }):Play()
        end
        t1:Play()
        t1.Completed:Connect(function()
            pcall(function() box:Destroy() end)
        end)
    end)
end

local function fmtPlayer(p)
    if not p then return "???" end
    local ok, s = pcall(function() return p.DisplayName .. " (@" .. p.Name .. ")" end)
    return ok and s or tostring(p.Name)
end

-- Сообщение о СВОЁМ серверном/чужом действии: "{ник}, {действие}" слева.
local function notifySelf(action)
    local nick = player.DisplayName
    if not nick or nick == "" then nick = player.Name end
    notifyToast(nick .. ", " .. action, "", 3, true)
end

-- ==== 1) Линелаг: порт tbl12.LineLagHandler из референса ====
-- CreateGrabLine.OnClientEvent(sender, part, cframe): считаем события на игрока,
-- порог как в референсе: >=20 за 2 с и (дальние координаты |x|+|y|+|z| > 10000
-- или >=10 смен части или часть с CanQuery=false).
local LineData = {}
local function lineLagHandler(sender, lastPart, cframe)
    if typeof(lastPart) ~= "Instance" or typeof(cframe) ~= "CFrame" or sender == player then
        return
    end
    local data = LineData[sender]
    if not data then
        data = {
            Count = 0, FirstTime = 0, LastPart = nil, PartSwitches = 0,
            IsLagging = false, LastTime = 0, Initialized = false,
            NotificationCooldown = 0, LagCheck = nil, Name = fmtPlayer(sender),
        }
        LineData[sender] = data
    end
    local STOP_DELAY, NOTIF_CD = 2, 3
    local now = tick()
    if not data.Initialized then
        data.FirstTime = now
        data.Initialized = true
        return
    end
    if now - data.FirstTime < 1 then
        return
    end
    local pos = cframe.Position
    local far = math.abs(pos.X) + math.abs(pos.Y) + math.abs(pos.Z) > 10000
    local noQuery = lastPart:IsA("BasePart") and lastPart.CanQuery == false
    if data.LastPart and data.LastPart ~= lastPart then
        data.PartSwitches = data.PartSwitches + 1
    end
    data.LastPart = lastPart
    if now - data.FirstTime > 2 then
        data.FirstTime = now
        data.Count = 0
        data.PartSwitches = 0
    end
    data.Count = data.Count + 1
    data.LastTime = now
    if data.Count >= 20 and (far or data.PartSwitches >= 10 or noQuery)
        and not data.IsLagging and now - data.NotificationCooldown >= NOTIF_CD then
        data.IsLagging = true
        data.NotificationCooldown = now
        print("[Toasts] line-lag START: " .. data.Name)
        notifyToast("Line Lag Detected", data.Name .. " запустил лаги", 3.5)
    end
    if data.LagCheck then
        pcall(task.cancel, data.LagCheck)
        data.LagCheck = nil
    end
    if data.IsLagging then
        data.LagCheck = task.delay(STOP_DELAY, function()
            if LineData[sender] ~= data or not data.IsLagging then return end
            if tick() - (data.LastTime or 0) >= STOP_DELAY then
                data.IsLagging = false
                data.Count = 0
                data.PartSwitches = 0
                if tick() - data.NotificationCooldown >= NOTIF_CD then
                    data.NotificationCooldown = tick()
                    print("[Toasts] line-lag END: " .. data.Name)
                    notifyToast("Line Lag Ended", data.Name .. " прекратил лаги", 3.5)
                end
            end
        end)
    end
end
task.spawn(function()
    local ge = ReplicatedStorage:WaitForChild("GrabEvents", 10)
    local cgl = ge and ge:WaitForChild("CreateGrabLine", 10)
    if cgl then
        cgl.OnClientEvent:Connect(function(a, b, c)
            pcall(lineLagHandler, a, b, c)
        end)
    else
        warn("[Toasts] CreateGrabLine not found — line-lag toasts disabled")
    end
end)

-- ==== 2) Кик: игра спавнит workspace "BlackHoleKick", у кикнутого HRP Anchored ====
local KickLogs = {}
local function tryKickToast()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and not KickLogs[p] then
            local c = p.Character
            local hrp = c and c:FindFirstChild("HumanoidRootPart")
            if hrp and hrp.Anchored then
                KickLogs[p] = true
                print("[Toasts] kicked: " .. fmtPlayer(p))
                notifyToast("Player Kicked", fmtPlayer(p) .. " кикнут", 3.5)
                return true
            end
        end
    end
    return false
end
workspace.ChildAdded:Connect(function(child)
    if child.Name ~= "BlackHoleKick" then return end
    if not tryKickToast() then
        task.delay(0.5, tryKickToast)
    end
end)

-- ==== 3) Выход игрока ====
Players.PlayerRemoving:Connect(function(p)
    if p == player then return end
    if LineData[p] then LineData[p] = nil end
    if KickLogs[p] then
        -- кик уже показан в тосте — «вышел» не дублируем
        task.delay(0.3, function() KickLogs[p] = nil end)
        return
    end
    print("[Toasts] left: " .. fmtPlayer(p))
    notifyToast("Player Left", fmtPlayer(p) .. " вышел", 3.5)
end)

-- ========================================================
-- ОСНОВНОЕ МЕНЮ
-- ========================================================
SC_BG    = Color3.fromRGB(9, 14, 27)
SC_MAIN  = Color3.fromRGB(20, 29, 52)
SC_ACC   = Color3.fromRGB(150, 222, 255)
SC_OUT   = Color3.fromRGB(40, 44, 52)
SC_FONT  = Color3.new(1, 1, 1)
WIN_R    = 6
local TWEEN_I  = TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

-- курсор на меню при открытии
function cursorToMenu()
    pcall(function()
        UserInputService.MouseIconEnabled = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        local vs = (camera and camera.ViewportSize) or Vector2.new(720, 600)
        UserInputService.MouseLocation = Vector2.new(math.floor(vs.X / 2), math.floor(vs.Y / 2))
    end)
end

ICONS = {
    house = { u = "rbxassetid://97854828246256", x = 325, y = 675 },
    paintbrush = { u = "rbxassetid://97854828246256", x = 850, y = 375 },
    sparkles = { u = "rbxassetid://97854828246256", x = 925, y = 600 },
    funnel = { u = "rbxassetid://97854828246256", x = 50, y = 875 },
    users = { u = "rbxassetid://96738291359702", x = 350, y = 0 },
    search = { u = "rbxassetid://97854828246256", x = 850, y = 575 },
    ["mouse-pointer-click"] = { u = "rbxassetid://97854828246256", x = 725, y = 450 },
    focus = { u = "rbxassetid://97854828246256", x = 200, y = 700 },
    shield = { u = "rbxassetid://97854828246256", x = 525, y = 925 },
    rocket = { u = "rbxassetid://97854828246256", x = 575, y = 775 },
    ["brick-wall-shield"] = { u = "rbxassetid://97854828246256", x = 375, y = 150 },
    ["map-pin"] = { u = "rbxassetid://97854828246256", x = 450, y = 650 },
    move = { u = "rbxassetid://97854828246256", x = 300, y = 875 },
    ["hand-grab"] = { u = "rbxassetid://97854828246256", x = 525, y = 450 },
    activity = { u = "rbxassetid://97854828246256", x = 25, y = 25 },
    ["chevron-down"] = { u = "rbxassetid://97854828246256", x = 175, y = 450 },
    maximize = { u = "rbxassetid://97854828246256", x = 250, y = 850 },
    palette = { u = "rbxassetid://97854828246256", x = 825, y = 400 },
    droplets = { u = "rbxassetid://97854828246256", x = 525, y = 300 },
    eye = { u = "rbxassetid://97854828246256", x = 700, y = 150 },
}
function makeIcon(parent, iconName, px, color, transparency)
    local ic = ICONS[iconName]
    if not ic then
        return nil
    end
    local img = Instance.new("ImageLabel")
    img.BackgroundTransparency = 1
    img.BorderSizePixel = 0
    img.Image = ic.u
    img.ImageRectOffset = Vector2.new(ic.x, ic.y)
    img.ImageRectSize = Vector2.new(24, 24)
    img.ImageColor3 = color or Color3.new(1, 1, 1)
    img.ImageTransparency = transparency or 0
    img.Size = UDim2.new(0, px, 0, px)
    img.AutoLocalize = false
    img.Parent = parent
    return img
end

gui = Instance.new("ScreenGui")
gui.Name = "script.drax"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 2147483647
gui.Parent = player:WaitForChild("PlayerGui")
gui.Enabled = false
-- страховка: если заставка уже погасла раньше, чем меню успело создаться,
-- не ждём таймера — открываем сразу
if not splashGui or not splashGui.Parent then
    gui.Enabled = true
end
main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.Size = UDim2.new(0, 720, 0, 600)
main.BackgroundColor3 = SC_BG
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, WIN_R)
mainStroke = Instance.new("UIStroke")
mainStroke.Color = SC_OUT
mainStroke.Thickness = 1
mainStroke.Parent = main

-- ===== TOP BAR (48px, как в референсе) =====
topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 48)
topBar.BackgroundTransparency = 1
topBar.Parent = main
topLine = Instance.new("Frame")
topLine.Position = UDim2.new(0, 0, 0, 48)
topLine.Size = UDim2.new(1, 0, 0, 1)
topLine.BackgroundColor3 = SC_OUT
topLine.BorderSizePixel = 0
topLine.Visible = false
topLine.Parent = main
titleHolder = Instance.new("Frame")
titleHolder.Size = UDim2.new(0, 56, 1, 0)
titleHolder.BackgroundTransparency = 1
titleHolder.Parent = topBar
titleLayout = Instance.new("UIListLayout")
titleLayout.FillDirection = Enum.FillDirection.Horizontal
titleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
titleLayout.Padding = UDim.new(0, 8)
titleLayout.Parent = titleHolder
winIcon = Instance.new("ImageLabel")
winIcon.Size = UDim2.new(0, 32, 0, 32)
winIcon.BackgroundTransparency = 1
winIcon.ImageColor3 = SC_ACC
winIcon.BorderSizePixel = 0
winIcon.Image = "rbxassetid://97854828246256"
winIcon.ImageRectOffset = Vector2.new(750, 925)
winIcon.ImageRectSize = Vector2.new(24, 24)
winIcon.ScaleType = Enum.ScaleType.Fit
winIcon.AutoLocalize = false
winIcon.Parent = titleHolder
Instance.new("UICorner", winIcon).CornerRadius = UDim.new(0, WIN_R)
winTitle = Instance.new("TextLabel")
winTitle.BackgroundTransparency = 1
winTitle.Size = UDim2.new(0, 130, 1, 0)
winTitle.Font = Enum.Font.Code
winTitle.TextSize = 20
winTitle.RichText = true
winTitle.Text = "<b>drax.project</b>"
winTitle.TextColor3 = SC_FONT
winTitle.TextXAlignment = Enum.TextXAlignment.Left
winTitle.AutoLocalize = false
winTitle.Parent = titleHolder
winTitle.Visible = false
-- имя текущей вкладки + описание (правая часть топбара)
tabInfo = Instance.new("Frame")
tabInfo.Position = UDim2.new(0, 56, 0, 0)
tabInfo.Size = UDim2.new(1, -395, 1, 0)
tabInfo.BackgroundTransparency = 1
tabInfo.Parent = topBar
tabInfoLayout = Instance.new("UIListLayout")
tabInfoLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabInfoLayout.Parent = tabInfo
tabInfoPad = Instance.new("UIPadding")
tabInfoPad.PaddingLeft = UDim.new(0, 8)
tabInfoPad.PaddingTop = UDim.new(0, 6)
tabInfoPad.PaddingBottom = UDim.new(0, 6)
tabInfoPad.Parent = tabInfo
currentTabLabel = Instance.new("TextLabel")
currentTabLabel.BackgroundTransparency = 1
currentTabLabel.Size = UDim2.new(1, 0, 0, 0)
currentTabLabel.AutomaticSize = Enum.AutomaticSize.Y
currentTabLabel.Font = Enum.Font.Code
currentTabLabel.TextSize = 16
currentTabLabel.RichText = true
currentTabLabel.Text = "<b>AutoClick</b>"
currentTabLabel.TextColor3 = SC_FONT
currentTabLabel.TextXAlignment = Enum.TextXAlignment.Left
currentTabLabel.AutoLocalize = false
currentTabLabel.Parent = tabInfo
currentTabDesc = Instance.new("TextLabel")
currentTabDesc.BackgroundTransparency = 1
currentTabDesc.Size = UDim2.new(1, 0, 0, 0)
currentTabDesc.AutomaticSize = Enum.AutomaticSize.Y
currentTabDesc.Font = Enum.Font.Code
currentTabDesc.TextSize = 13
currentTabDesc.Text = "AutoClick, CPS & FOV"
currentTabDesc.TextColor3 = SC_FONT
currentTabDesc.TextTransparency = 0.5
currentTabDesc.TextXAlignment = Enum.TextXAlignment.Left
currentTabDesc.TextWrapped = true
currentTabDesc.AutoLocalize = false
currentTabDesc.Parent = tabInfo
-- поиск по вкладкам
local selectTab -- определение ниже (после блока наблюдения)
tabDefs = {}
searchBox = Instance.new("TextBox")
searchBox.Name = "Search"
searchBox.AnchorPoint = Vector2.new(1, 0.5)
searchBox.Position = UDim2.new(1, -51, 0.5, 0)
searchBox.Size = UDim2.new(0, 280, 0, 28)
searchBox.BackgroundColor3 = SC_MAIN
searchBox.BorderSizePixel = 0
searchBox.PlaceholderText = "Search"
searchBox.PlaceholderColor3 = Color3.fromRGB(132, 152, 182)
searchBox.Text = ""
searchBox.Font = Enum.Font.Code
searchBox.TextSize = 14
searchBox.TextXAlignment = Enum.TextXAlignment.Center
searchBox.ClearTextOnFocus = false
searchBox.AutoLocalize = false
searchBox.Parent = topBar
Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, WIN_R)
searchStroke = Instance.new("UIStroke")
searchStroke.Color = SC_OUT
searchStroke.Thickness = 1
searchStroke.Parent = searchBox
searchPad = Instance.new("UIPadding")
searchPad.PaddingLeft = UDim.new(0, 30)
searchPad.PaddingRight = UDim.new(0, 30)
searchPad.Parent = searchBox
searchIcon = makeIcon(searchBox, "search", 16, nil, 0.5)
if searchIcon then
    searchIcon.Position = UDim2.new(0, 8, 0.5, -8)
    searchIcon.ZIndex = 2
end
local moveIcon = makeIcon(topBar, "move", 18, nil, 0.45)
if moveIcon then
    moveIcon.AnchorPoint = Vector2.new(1, 0.5)
    moveIcon.Position = UDim2.new(1, -14, 0.5, 0)
    moveIcon.ZIndex = 2
end
searchBox.Focused:Connect(function()
    TweenService:Create(searchStroke, TWEEN_I, { Color = SC_ACC }):Play()
end)
searchBox.FocusLost:Connect(function(enter)
    TweenService:Create(searchStroke, TWEEN_I, { Color = SC_OUT }):Play()
    if not enter then
        return
    end
    local q = searchBox.Text:lower():gsub("%s+", "")
    if q ~= "" and selectTab then
        for _, d in ipairs(tabDefs) do
            if d.name:lower():find(q, 1, true) then
                selectTab(d.key)
                break
            end
        end
    end
    searchBox.Text = ""
end)

-- ===== САЙДБАР ВКЛАДОК =====
tabsFrame = Instance.new("ScrollingFrame")
tabsFrame.Name = "Tabs"
tabsFrame.Position = UDim2.new(0, 0, 0, 49)
tabsFrame.Size = UDim2.new(0, 56, 1, -70)
tabsFrame.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
tabsFrame.BorderSizePixel = 0
tabsFrame.ScrollBarThickness = 0
tabsFrame.ScrollBarImageTransparency = 1
tabsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
tabsFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabsFrame.Parent = main
tabsLayout = Instance.new("UIListLayout")
tabsLayout.Padding = UDim.new(0, 3)
-- без этого клиент может разложить вкладки по имени, а не по нашему порядку
pcall(function() tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder end)
pcall(function() tabsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center end)
tabsLayout.Parent = tabsFrame
tabsPad = Instance.new("UIPadding")
tabsPad.PaddingTop = UDim.new(0, 8)
tabsPad.PaddingBottom = UDim.new(0, 8)
tabsPad.PaddingLeft = UDim.new(0, 8)
tabsPad.PaddingRight = UDim.new(0, 8)
tabsPad.Parent = tabsFrame
-- вертикальный разделитель (как DividerLine в референсе)
sideDivider = Instance.new("Frame")
sideDivider.Position = UDim2.new(0, 56, 0, 0)
sideDivider.Size = UDim2.new(0, 1, 1, -21)
sideDivider.BackgroundColor3 = SC_OUT
sideDivider.BorderSizePixel = 0
sideDivider.ZIndex = 2
sideDivider.Parent = main
-- контент справа
container = Instance.new("Frame")
container.Name = "Container"
container.Position = UDim2.new(0, 57, 0, 49)
container.Size = UDim2.new(1, -57, 1, -70)
container.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
container.BorderSizePixel = 0
container.ClipsDescendants = true
container.Parent = main
containerPad = Instance.new("UIPadding")
containerPad.PaddingLeft = UDim.new(0, 10)
containerPad.PaddingRight = UDim.new(0, 10)
containerPad.Parent = container
-- футер (20px)
bottomBg = Instance.new("Frame")
bottomBg.AnchorPoint = Vector2.new(0, 1)
bottomBg.Position = UDim2.new(0, 0, 1, 0)
bottomBg.Size = UDim2.new(1, 0, 0, 20)
bottomBg.BackgroundColor3 = Color3.fromRGB(17, 25, 45)
bottomBg.BorderSizePixel = 0
bottomBg.ZIndex = 3
bottomBg.Parent = main
bottomCorner = Instance.new("UICorner")
bottomCorner.TopLeftRadius = UDim.new(0, 0)
bottomCorner.TopRightRadius = UDim.new(0, 0)
bottomCorner.BottomLeftRadius = UDim.new(0, WIN_R)
bottomCorner.BottomRightRadius = UDim.new(0, WIN_R)
bottomCorner.Parent = bottomBg
bottomLine = Instance.new("Frame")
bottomLine.AnchorPoint = Vector2.new(0, 1)
bottomLine.Position = UDim2.new(0, 0, 1, -20)
bottomLine.Size = UDim2.new(1, 0, 0, 1)
bottomLine.BackgroundColor3 = SC_OUT
bottomLine.BorderSizePixel = 0
bottomLine.ZIndex = 3
bottomLine.Parent = main
footerLabel = Instance.new("TextLabel")
footerLabel.BackgroundTransparency = 1
footerLabel.Size = UDim2.new(1, 0, 1, 0)
footerLabel.Font = Enum.Font.Code
footerLabel.TextSize = 14
footerLabel.RichText = true
footerLabel.Text = "<b>script.drax | FTAP</b>"
footerLabel.TextColor3 = SC_FONT
footerLabel.TextTransparency = 0.3
footerLabel.ZIndex = 4
footerLabel.AutoLocalize = false
footerLabel.Parent = bottomBg
local footIcon = makeIcon(main, "maximize", 14, nil, 0.5)
if footIcon then
    footIcon.AnchorPoint = Vector2.new(1, 1)
    footIcon.Position = UDim2.new(1, -8, 1, -5)
    footIcon.ZIndex = 4
end
footHint = Instance.new("TextLabel")
footHint.AnchorPoint = Vector2.new(1, 0.5)
footHint.Position = UDim2.new(1, -32, 0.5, 0)
footHint.Size = UDim2.new(0, 120, 0, 14)
footHint.BackgroundTransparency = 1
footHint.Font = Enum.Font.Code
footHint.TextSize = 11
footHint.Text = "[Tab] — hide"
footHint.TextColor3 = SC_FONT
footHint.TextTransparency = 0.5
footHint.TextXAlignment = Enum.TextXAlignment.Right
footHint.ZIndex = 4
footHint.AutoLocalize = false
footHint.Parent = bottomBg

-- ===== СТРАНИЦЫ =====
function makePage(name)
    local p = Instance.new("ScrollingFrame")
    p.Name = name
    p.Position = UDim2.new(0, 0, 0, 0)
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 4
    p.ScrollBarImageColor3 = SC_ACC
    p.CanvasSize = UDim2.new(0, 0, 0, 0)
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Parent = container
    return p
end
pageMain = makePage("PageMain")
pageColor = makePage("PageColor")
pageProtect = makePage("PageProtect")
pageJokes = makePage("PageJokes")
pageJokes.Name = "PageJokes"
pageOther = makePage("PageOther")
pageOther.Name = "PageOther"
pageGrabs = makePage("PageGrabs")
pageGrabs.Name = "PageGrabs"
pageTarget = makePage("PageTarget")
pageTarget.Name = "PageTarget"
pageFriends = makePage("PageFriends")
pageFriends.Name = "PageFriends"
pageColor.Visible = false
pageProtect.Visible = false
pageJokes.Visible = false
pageOther.Visible = false
pageGrabs.Visible = false
pageTarget.Visible = false
pageFriends.Visible = false

-- groupbox в стиле референса: заголовок с иконкой + линия + контент
function makeGroupBox(parent, y, h, title, iconName)
    local box = Instance.new("Frame")
    box.Position = UDim2.new(0, 0, 0, y)
    box.Size = UDim2.new(1, 0, 0, h)
    box.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    box.BorderSizePixel = 0
    box.Parent = parent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, WIN_R)
    local s = Instance.new("UIStroke")
    s.Color = SC_OUT
    s.Thickness = 1
    s.Parent = box
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -24, 0, 36)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 15
    lbl.RichText = true
    lbl.Text = "<b>" .. title .. "</b>"
    lbl.TextColor3 = SC_FONT
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.AutoLocalize = false
    lbl.Parent = box
    return box
end

-- ===================== PAGE: MAIN =====================
makeGroupBox(pageMain, 0, 144, "Auto Click", "mouse-pointer-click")
statusRow = Instance.new("Frame")
statusRow.Position = UDim2.new(0, 7, 0, 44)
statusRow.Size = UDim2.new(1, -14, 0, 20)
statusRow.BackgroundTransparency = 1
statusRow.Parent = pageMain
statusDot = Instance.new("Frame")
statusDot.AnchorPoint = Vector2.new(0, 0.5)
statusDot.Position = UDim2.new(0, 0, 0.5, 0)
statusDot.Size = UDim2.new(0, 10, 0, 10)
statusDot.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
statusDot.BorderSizePixel = 0
statusDot.Parent = statusRow
Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)
statusText = Instance.new("TextLabel")
statusText.Position = UDim2.new(0, 20, 0, 0)
statusText.Size = UDim2.new(1, -20, 1, 0)
statusText.BackgroundTransparency = 1
statusText.Font = Enum.Font.Code
statusText.TextSize = 13
statusText.Text = "Disabled"
statusText.TextColor3 = Color3.fromRGB(140, 162, 190)
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.AutoLocalize = false
statusText.Parent = statusRow
local pulseTween
function startPulse()
    if pulseTween then pulseTween:Cancel() end
    pulseTween = TweenService:Create(statusDot, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.6 })
    pulseTween:Play()
end
function stopPulse()
    if pulseTween then pulseTween:Cancel() pulseTween = nil end
    statusDot.BackgroundTransparency = 0
end
-- чекбокс в стиле референса (ForceCheckbox)
toggle = Instance.new("Frame")
toggle.Position = UDim2.new(0, 7, 0, 70)
toggle.Size = UDim2.new(0, 20, 0, 20)
toggle.BackgroundColor3 = SC_MAIN
toggle.BorderSizePixel = 0
toggle.ZIndex = 2
toggle.Parent = pageMain
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 6)
toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = SC_OUT
toggleStroke.Thickness = 1
toggleStroke.Parent = toggle
knob = Instance.new("ImageLabel")
knob.Position = UDim2.new(0, 2, 0, 2)
knob.Size = UDim2.new(1, -4, 1, -4)
knob.BackgroundTransparency = 1
knob.Image = "rbxassetid://97682394690683"
knob.ImageColor3 = Color3.fromRGB(12, 18, 34)
knob.ImageTransparency = 1
knob.ScaleType = Enum.ScaleType.Fit
knob.ZIndex = 3
knob.AutoLocalize = false
knob.Parent = toggle
toggleButton = Instance.new("TextButton")
toggleButton.Position = UDim2.new(0, 7, 0, 70)
toggleButton.Size = UDim2.new(0, 20, 0, 20)
toggleButton.BackgroundColor3 = Color3.new(1, 1, 1)
toggleButton.BackgroundTransparency = 1
toggleButton.Text = ""
toggleButton.AutoButtonColor = false
toggleButton.ZIndex = 5
toggleButton.Parent = pageMain
labelHitbox = Instance.new("TextButton")
labelHitbox.Position = UDim2.new(0, 37, 0, 70)
labelHitbox.Size = UDim2.new(1, -48, 0, 24)
labelHitbox.BackgroundColor3 = Color3.new(1, 1, 1)
labelHitbox.BackgroundTransparency = 1
labelHitbox.Text = ""
labelHitbox.AutoButtonColor = false
labelHitbox.ZIndex = 5
labelHitbox.Parent = pageMain
toggleLabel = Instance.new("TextLabel")
toggleLabel.Position = UDim2.new(0, 37, 0, 70)
toggleLabel.Size = UDim2.new(1, -48, 0, 24)
toggleLabel.BackgroundTransparency = 1
toggleLabel.Font = Enum.Font.Code
toggleLabel.TextSize = 14
toggleLabel.Text = "Auto Click"
toggleLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
toggleLabel.ZIndex = 6
toggleLabel.AutoLocalize = false
toggleLabel.Parent = pageMain
cpsLabel = Instance.new("TextLabel")
cpsLabel.Position = UDim2.new(0, 7, 0, 102)
cpsLabel.Size = UDim2.new(0, 100, 0, 14)
cpsLabel.BackgroundTransparency = 1
cpsLabel.Font = Enum.Font.Code
cpsLabel.TextSize = 14
cpsLabel.Text = "Speed"
cpsLabel.TextColor3 = Color3.fromRGB(140, 162, 190)
cpsLabel.TextXAlignment = Enum.TextXAlignment.Left
cpsLabel.AutoLocalize = false
cpsLabel.Parent = pageMain
sliderBg = Instance.new("Frame")
sliderBg.Position = UDim2.new(0, 7, 0, 120)
sliderBg.Size = UDim2.new(1, -14, 0, 15)
sliderBg.BackgroundColor3 = SC_MAIN
sliderBg.BorderSizePixel = 0
sliderBg.Parent = pageMain
Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(0, 3)
sliderStroke = Instance.new("UIStroke")
sliderStroke.Color = SC_OUT
sliderStroke.Thickness = 1
sliderStroke.Parent = sliderBg
sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
sliderFill.BackgroundColor3 = SC_ACC
sliderFill.BorderSizePixel = 0
sliderFill.ZIndex = 2
sliderFill.Parent = sliderBg
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(0, 3)
sliderHandle = Instance.new("Frame")
sliderHandle.AnchorPoint = Vector2.new(0.5, 0.5)
sliderHandle.Position = UDim2.new(0.5, 0, 0.5, 0)
sliderHandle.Size = UDim2.new(0, 12, 0, 12)
sliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderHandle.BorderSizePixel = 0
sliderHandle.ZIndex = 4
sliderHandle.Parent = sliderBg
Instance.new("UICorner", sliderHandle).CornerRadius = UDim.new(1, 0)
cpsValue = Instance.new("TextLabel")
cpsValue.BackgroundTransparency = 1
cpsValue.Position = UDim2.new(0, 0, 0, 0)
cpsValue.Size = UDim2.new(1, 0, 1, 0)
cpsValue.Font = Enum.Font.Code
cpsValue.TextSize = 14
cpsValue.RichText = true
cpsValue.Text = "20 CPS"
cpsValue.TextColor3 = SC_FONT
cpsValue.ZIndex = 3
cpsValue.AutoLocalize = false
cpsValue.Parent = sliderBg
sliderButton = Instance.new("TextButton")
sliderButton.Size = UDim2.new(1, 0, 3, 0)
sliderButton.Position = UDim2.new(0, 0, 0.5, -1.5)
sliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
sliderButton.BackgroundTransparency = 1
sliderButton.Text = ""
sliderButton.AutoButtonColor = false
sliderButton.ZIndex = 5
sliderButton.Parent = sliderBg
-- FOV
makeGroupBox(pageMain, 152, 124, "FOV", "focus")
fovLabel = Instance.new("TextLabel")
fovLabel.Position = UDim2.new(0, 7, 0, 196)
fovLabel.Size = UDim2.new(0, 100, 0, 14)
fovLabel.BackgroundTransparency = 1
fovLabel.Font = Enum.Font.Code
fovLabel.TextSize = 14
fovLabel.Text = "Field of View"
fovLabel.TextColor3 = Color3.fromRGB(140, 162, 190)
fovLabel.TextXAlignment = Enum.TextXAlignment.Left
fovLabel.AutoLocalize = false
fovLabel.Parent = pageMain
FOV_MIN, FOV_MAX = 20, 120
fov = 70
fovSliderBg = Instance.new("Frame")
fovSliderBg.Position = UDim2.new(0, 7, 0, 214)
fovSliderBg.Size = UDim2.new(1, -14, 0, 15)
fovSliderBg.BackgroundColor3 = SC_MAIN
fovSliderBg.BorderSizePixel = 0
fovSliderBg.Parent = pageMain
Instance.new("UICorner", fovSliderBg).CornerRadius = UDim.new(0, 3)
fovSliderStroke = Instance.new("UIStroke")
fovSliderStroke.Color = SC_OUT
fovSliderStroke.Thickness = 1
fovSliderStroke.Parent = fovSliderBg
fovSliderFill = Instance.new("Frame")
fovSliderFill.Size = UDim2.new((70 - FOV_MIN) / (FOV_MAX - FOV_MIN), 0, 1, 0)
fovSliderFill.BackgroundColor3 = SC_ACC
fovSliderFill.BorderSizePixel = 0
fovSliderFill.ZIndex = 2
fovSliderFill.Parent = fovSliderBg
Instance.new("UICorner", fovSliderFill).CornerRadius = UDim.new(0, 3)
fovSliderHandle = Instance.new("Frame")
fovSliderHandle.AnchorPoint = Vector2.new(0.5, 0.5)
fovSliderHandle.Position = UDim2.new((70 - FOV_MIN) / (FOV_MAX - FOV_MIN), 0, 0.5, 0)
fovSliderHandle.Size = UDim2.new(0, 12, 0, 12)
fovSliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
fovSliderHandle.BorderSizePixel = 0
fovSliderHandle.ZIndex = 4
fovSliderHandle.Parent = fovSliderBg
Instance.new("UICorner", fovSliderHandle).CornerRadius = UDim.new(1, 0)
fovValue = Instance.new("TextLabel")
fovValue.BackgroundTransparency = 1
fovValue.Size = UDim2.new(1, 0, 1, 0)
fovValue.Font = Enum.Font.Code
fovValue.TextSize = 14
fovValue.Text = "70°"
fovValue.TextColor3 = SC_FONT
fovValue.ZIndex = 3
fovValue.AutoLocalize = false
fovValue.Parent = fovSliderBg
fovSliderButton = Instance.new("TextButton")
fovSliderButton.Size = UDim2.new(1, 0, 3, 0)
fovSliderButton.Position = UDim2.new(0, 0, 0.5, -1.5)
fovSliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
fovSliderButton.BackgroundTransparency = 1
fovSliderButton.Text = ""
fovSliderButton.AutoButtonColor = false
fovSliderButton.ZIndex = 5
fovSliderButton.Parent = fovSliderBg
fovResetBtn = Instance.new("TextButton")
fovResetBtn.Position = UDim2.new(0, 7, 0, 237)
fovResetBtn.Size = UDim2.new(1, -14, 0, 30)
fovResetBtn.BackgroundColor3 = SC_MAIN
fovResetBtn.BorderSizePixel = 0
fovResetBtn.Font = Enum.Font.Code
fovResetBtn.TextSize = 12
fovResetBtn.Text = "Reset FOV (70°)"
fovResetBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
fovResetBtn.AutoButtonColor = false
fovResetBtn.AutoLocalize = false
fovResetBtn.Parent = pageMain
Instance.new("UICorner", fovResetBtn).CornerRadius = UDim.new(0, WIN_R)
fovResetStroke = Instance.new("UIStroke")
fovResetStroke.Color = SC_OUT
fovResetStroke.Thickness = 1
fovResetStroke.Parent = fovResetBtn
-- Protection (кнопки AntiLag/Gucci создаются в setupJokesPage)
makeGroupBox(pageProtect, 0, 120, "Antis", "brick-wall-shield")
makeGroupBox(pageProtect, 128, 188, "Protection", "shield")

-- ===================== PAGE: COLOR =====================
makeGroupBox(pageColor, 0, 321, "Color Editor", "palette")
editorLabel = Instance.new("TextLabel")
editorLabel.Position = UDim2.new(0, 7, 0, 44)
editorLabel.Size = UDim2.new(1, -14, 0, 18)
editorLabel.BackgroundTransparency = 1
editorLabel.Font = Enum.Font.Code
editorLabel.TextSize = 13
editorLabel.Text = "RGB + contrast · применяется к активной вкладке"
editorLabel.TextColor3 = Color3.fromRGB(140, 162, 190)
editorLabel.TextXAlignment = Enum.TextXAlignment.Left
editorLabel.AutoLocalize = false
editorLabel.Parent = pageColor
COLOR_PRESETS = {
    red    = { r = 168, g = 52,  b = 48,  contrast = 100, label = "Red",    bg = Color3.fromRGB(80, 30, 30),   fg = Color3.fromRGB(255, 220, 220) },
    black  = { r = 34,  g = 33,  b = 36,  contrast = 100, label = "Black",  bg = Color3.fromRGB(35, 35, 40),   fg = Color3.fromRGB(210, 210, 210) },
    blue   = { r = 40,  g = 90,  b = 200, contrast = 110, label = "Blue",   bg = Color3.fromRGB(30, 50, 90),   fg = Color3.fromRGB(200, 220, 255) },
    green  = { r = 40,  g = 160, b = 70,  contrast = 110, label = "Green",  bg = Color3.fromRGB(30, 70, 40),   fg = Color3.fromRGB(200, 255, 210) },
    purple = { r = 120, g = 50,  b = 180, contrast = 110, label = "Purple", bg = Color3.fromRGB(60, 35, 90),   fg = Color3.fromRGB(230, 210, 255) },
    orange = { r = 220, g = 120, b = 30,  contrast = 110, label = "Orange", bg = Color3.fromRGB(90, 55, 25),   fg = Color3.fromRGB(255, 230, 200) },
    cyan   = { r = 30,  g = 180, b = 200, contrast = 110, label = "Cyan",   bg = Color3.fromRGB(25, 70, 80),   fg = Color3.fromRGB(200, 245, 255) },
    pink   = { r = 230, g = 100, b = 170, contrast = 110, label = "Pink",   bg = Color3.fromRGB(90, 40, 70),   fg = Color3.fromRGB(255, 215, 235) },
    yellow = { r = 230, g = 200, b = 40,  contrast = 110, label = "Yellow", bg = Color3.fromRGB(80, 70, 25),   fg = Color3.fromRGB(255, 250, 200) },
    white  = { r = 235, g = 235, b = 240, contrast = 100, label = "White",  bg = Color3.fromRGB(55, 55, 60),   fg = Color3.fromRGB(240, 240, 245) },
}
colorState = {}
for key, preset in pairs(COLOR_PRESETS) do
    colorState[key] = { r = preset.r, g = preset.g, b = preset.b, contrast = preset.contrast }
end
COLOR_ORDER = { "red", "black", "blue", "green", "purple", "orange", "cyan", "pink", "yellow", "white" }
activeColorTab = "red"
flowBaseMode = "black"
function computeColor(state)
    local r, g, b = state.r / 255, state.g / 255, state.b / 255
    local grey = 0.299 * r + 0.587 * g + 0.114 * b
    local c = state.contrast / 100
    r = math.clamp(grey + (r - grey) * c, 0, 1)
    g = math.clamp(grey + (g - grey) * c, 0, 1)
    b = math.clamp(grey + (b - grey) * c, 0, 1)
    return Color3.new(r, g, b)
end
function getActiveColor() return computeColor(colorState[activeColorTab]) end
function getBlackColor()  return computeColor(colorState.black) end
function getRedColor()    return computeColor(colorState[activeColorTab]) end
local refreshPreview = function() end
colorButtons = {}
BTN_W, BTN_H, ROW_GAP, COL_GAP = 0.18, 24, 4, 0.025
for i, key in ipairs(COLOR_ORDER) do
    local preset = COLOR_PRESETS[key]
    local col = (i - 1) % 5
    local row = math.floor((i - 1) / 5)
    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. key
    btn.Position = UDim2.new(0.015 + col * (BTN_W + COL_GAP), 0, 44 + row * (BTN_H + ROW_GAP), 0)
    btn.Size = UDim2.new(BTN_W, 0, 0, BTN_H)
    btn.BackgroundColor3 = preset.bg
    btn.BorderSizePixel = 0
    btn.Text = preset.label
    btn.TextColor3 = preset.fg
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.AutoButtonColor = false
    btn.AutoLocalize = false
    btn.Parent = pageColor
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, WIN_R)
    colorButtons[key] = btn
end
function refreshColorButtons()
    for key, btn in pairs(colorButtons) do
        local preset = COLOR_PRESETS[key]
        if key == activeColorTab then
            btn.BackgroundColor3 = preset.bg:Lerp(Color3.new(1, 1, 1), 0.3)
        else
            btn.BackgroundColor3 = preset.bg
        end
    end
end
function createEditorSlider(parent, yOffset, labelText, minV, maxV, accentColor, onChange)
    local lbl = Instance.new("TextLabel")
    lbl.Position = UDim2.new(0, 7, 0, yOffset)
    lbl.Size = UDim2.new(0, 200, 0, 16)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 13
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(140, 162, 190)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.AutoLocalize = false
    lbl.Parent = parent
    local valLbl = Instance.new("TextLabel")
    valLbl.AnchorPoint = Vector2.new(1, 0)
    valLbl.Position = UDim2.new(1, -7, 0, yOffset)
    valLbl.Size = UDim2.new(0, 80, 0, 16)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.Code
    valLbl.TextSize = 13
    valLbl.Text = tostring(minV)
    valLbl.TextColor3 = accentColor
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.AutoLocalize = false
    valLbl.Parent = parent
    local track = Instance.new("Frame")
    track.Position = UDim2.new(0, 7, 0, yOffset + 18)
    track.Size = UDim2.new(1, -14, 0, 15)
    track.BackgroundColor3 = SC_MAIN
    track.BorderSizePixel = 0
    track.Parent = parent
    Instance.new("UICorner", track).CornerRadius = UDim.new(0, 3)
    local trackStroke = Instance.new("UIStroke")
    trackStroke.Color = SC_OUT
    trackStroke.Thickness = 1
    trackStroke.Parent = track
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = accentColor
    fill.BorderSizePixel = 0
    fill.ZIndex = 2
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
    local handle = Instance.new("Frame")
    handle.AnchorPoint = Vector2.new(0.5, 0.5)
    handle.Position = UDim2.new(0, 0, 0.5, 0)
    handle.Size = UDim2.new(0, 12, 0, 12)
    handle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    handle.BorderSizePixel = 0
    handle.ZIndex = 4
    handle.Parent = track
    Instance.new("UICorner", handle).CornerRadius = UDim.new(1, 0)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 3, 0)
    btn.Position = UDim2.new(0, 0, 0.5, -1.5)
    btn.BackgroundColor3 = Color3.new(1, 1, 1)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 5
    btn.Parent = track
    local comp = { minV = minV, maxV = maxV, value = minV, onChange = onChange, fill = fill, handle = handle, valueLabel = valLbl }
    function comp:setValue(v, silent)
        v = math.clamp(v, self.minV, self.maxV)
        self.value = v
        local alpha = (v - self.minV) / (self.maxV - self.minV)
        self.fill.Size = UDim2.new(alpha, 0, 1, 0)
        self.handle.Position = UDim2.new(alpha, 0, 0.5, 0)
        self.valueLabel.Text = tostring(math.floor(v + 0.5))
        if not silent and self.onChange then self.onChange(v) end
    end
    local dragging = false
    local function setFromX(x)
        local rel = (x - track.AbsolutePosition.X) / track.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        comp:setValue(minV + rel * (maxV - minV))
    end
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return comp
end
local refreshAllPalletsNow = function() end
sliderR = createEditorSlider(pageColor, 130, "R (red channel)",   0, 255, Color3.fromRGB(255, 120, 120), function(v)
    colorState[activeColorTab].r = v refreshPreview() refreshAllPalletsNow()
end)
sliderG = createEditorSlider(pageColor, 170, "G (green channel)", 0, 255, Color3.fromRGB(120, 230, 120), function(v)
    colorState[activeColorTab].g = v refreshPreview() refreshAllPalletsNow()
end)
sliderB = createEditorSlider(pageColor, 210, "B (blue channel)",  0, 255, Color3.fromRGB(120, 160, 255), function(v)
    colorState[activeColorTab].b = v refreshPreview() refreshAllPalletsNow()
end)
sliderC = createEditorSlider(pageColor, 250, "Contrast %",        0, 300, Color3.fromRGB(255, 200, 100), function(v)
    colorState[activeColorTab].contrast = v refreshPreview() refreshAllPalletsNow()
end)
previewFrame = Instance.new("Frame")
previewFrame.Position = UDim2.new(0, 7, 0, 291)
previewFrame.Size = UDim2.new(1, -14, 0, 22)
previewFrame.BackgroundColor3 = Color3.fromRGB(120, 60, 60)
previewFrame.BorderSizePixel = 0
previewFrame.Parent = pageColor
Instance.new("UICorner", previewFrame).CornerRadius = UDim.new(0, WIN_R)
previewText = Instance.new("TextLabel")
previewText.Size = UDim2.new(1, -10, 1, 0)
previewText.Position = UDim2.new(0, 5, 0, 0)
previewText.BackgroundTransparency = 1
previewText.Font = Enum.Font.Code
previewText.TextSize = 11
previewText.Text = "Preview"
previewText.TextColor3 = Color3.fromRGB(255, 255, 255)
previewText.TextXAlignment = Enum.TextXAlignment.Left
previewText.AutoLocalize = false
previewText.Parent = previewFrame
refreshPreview = function()
    local state = colorState[activeColorTab]
    local c = computeColor(state)
    previewFrame.BackgroundColor3 = c
    previewText.Text = string.format("%s · R %d G %d B %d C %d%%",
        COLOR_PRESETS[activeColorTab].label,
        math.floor(state.r), math.floor(state.g), math.floor(state.b), math.floor(state.contrast))
    local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
    previewText.TextColor3 = lum > 0.5 and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(240, 240, 240)
end
for key, btn in pairs(colorButtons) do
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            activeColorTab = key
            sliderR:setValue(colorState[key].r, true)
            sliderG:setValue(colorState[key].g, true)
            sliderB:setValue(colorState[key].b, true)
            sliderC:setValue(colorState[key].contrast, true)
            refreshPreview()
            refreshColorButtons()
            if ACTIVE_MODE == "color" then
                currentColorFn = function(t) return getActiveColor() end
                refreshAllPalletsNow()
            end
        end
    end)
end
refreshColorButtons()
-- Paint & Flow
makeGroupBox(pageColor, 329, 146, "Paint & Flow", "droplets")
applyBtn = Instance.new("TextButton")
applyBtn.Position = UDim2.new(0, 7, 0, 373)
applyBtn.Size = UDim2.new(0.48, -10, 0, 30)
applyBtn.BackgroundColor3 = SC_MAIN
applyBtn.BorderSizePixel = 0
applyBtn.Font = Enum.Font.Code
applyBtn.TextSize = 12
applyBtn.Text = "Paint"
applyBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
applyBtn.AutoButtonColor = false
applyBtn.AutoLocalize = false
applyBtn.Parent = pageColor
Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, WIN_R)
applyStroke = Instance.new("UIStroke")
applyStroke.Color = SC_OUT
applyStroke.Thickness = 1
applyStroke.Parent = applyBtn
flowBtn = Instance.new("TextButton")
flowBtn.Position = UDim2.new(0.52, 3, 0, 373)
flowBtn.Size = UDim2.new(0.48, -10, 0, 30)
flowBtn.BackgroundColor3 = Color3.fromRGB(38, 26, 30)
flowBtn.BorderSizePixel = 0
flowBtn.Font = Enum.Font.Code
flowBtn.TextSize = 12
flowBtn.Text = "Flow"
flowBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
flowBtn.AutoButtonColor = false
flowBtn.AutoLocalize = false
flowBtn.Parent = pageColor
Instance.new("UICorner", flowBtn).CornerRadius = UDim.new(0, WIN_R)
flowStroke = Instance.new("UIStroke")
flowStroke.Color = Color3.fromRGB(90, 50, 55)
flowStroke.Thickness = 1
flowStroke.Parent = flowBtn
flowDot = Instance.new("Frame")
flowDot.AnchorPoint = Vector2.new(1, 0)
flowDot.Position = UDim2.new(1, -6, 0, 6)
flowDot.Size = UDim2.new(0, 8, 0, 8)
flowDot.BackgroundColor3 = Color3.fromRGB(255, 160, 160)
flowDot.BorderSizePixel = 0
flowDot.Visible = false
flowDot.ZIndex = 5
flowDot.Parent = flowBtn
Instance.new("UICorner", flowDot).CornerRadius = UDim.new(1, 0)
flowBaseBtn = Instance.new("TextButton")
flowBaseBtn.Position = UDim2.new(0, 7, 0, 411)
flowBaseBtn.Size = UDim2.new(1, -14, 0, 26)
flowBaseBtn.BackgroundColor3 = SC_MAIN
flowBaseBtn.BorderSizePixel = 0
flowBaseBtn.Font = Enum.Font.Code
flowBaseBtn.TextSize = 11
flowBaseBtn.Text = "Flow base: Black"
flowBaseBtn.TextColor3 = Color3.fromRGB(220, 220, 240)
flowBaseBtn.AutoButtonColor = false
flowBaseBtn.AutoLocalize = false
flowBaseBtn.Parent = pageColor
Instance.new("UICorner", flowBaseBtn).CornerRadius = UDim.new(0, WIN_R)
flowBaseStroke = Instance.new("UIStroke")
flowBaseStroke.Color = SC_OUT
flowBaseStroke.Thickness = 1
flowBaseStroke.Parent = flowBaseBtn
function refreshFlowBaseBtn()
    if flowBaseMode == "black" then
        flowBaseBtn.Text = "Flow base: Black"
        flowBaseBtn.BackgroundColor3 = SC_MAIN
        flowBaseBtn.TextColor3 = Color3.fromRGB(220, 220, 240)
        flowBaseStroke.Color = SC_OUT
    else
        flowBaseBtn.Text = "Flow base: White"
        flowBaseBtn.BackgroundColor3 = Color3.fromRGB(230, 230, 240)
        flowBaseBtn.TextColor3 = Color3.fromRGB(25, 25, 35)
        flowBaseStroke.Color = Color3.fromRGB(255, 255, 255)
    end
end
flowBaseBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        flowBaseMode = (flowBaseMode == "black") and "white" or "black"
        refreshFlowBaseBtn()
    end
end)
refreshFlowBaseBtn()
autoStatus = Instance.new("TextLabel")
autoStatus.Position = UDim2.new(0, 7, 0, 445)
autoStatus.Size = UDim2.new(1, -14, 0, 22)
autoStatus.BackgroundColor3 = SC_MAIN
autoStatus.BorderSizePixel = 0
autoStatus.Font = Enum.Font.Code
autoStatus.TextSize = 11
autoStatus.Text = "Mode: off · Owned: 0"
autoStatus.TextColor3 = Color3.fromRGB(180, 220, 255)
autoStatus.AutoLocalize = false
autoStatus.Parent = pageColor
Instance.new("UICorner", autoStatus).CornerRadius = UDim.new(0, WIN_R)
autoStatusStroke = Instance.new("UIStroke")
autoStatusStroke.Color = SC_OUT
autoStatusStroke.Thickness = 1
autoStatusStroke.Parent = autoStatus
function updateAutoStatus()
    local n = 0
    for _ in pairs(myPallets) do n = n + 1 end
    local modeText = "off"
    if ACTIVE_MODE == "color" then modeText = "paint" end
    if ACTIVE_MODE == "flow" then modeText = "flow (" .. flowBaseMode .. ")" end
    if ACTIVE_MODE == "fun" then modeText = "fx" end
    autoStatus.Text = string.format("Mode: %s · Owned: %d", modeText, n)
end

-- ===================== PAGE: EXTRA COLORS =====================
makeGroupBox(pageColor, 483, 294, "Extra Colors", "sparkles")
FUN_BUTTONS = {}
function makeFunButton(name, text, col, row, color)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Position = UDim2.new(0, 7 + col * 110, 0, 527 + row * 36)
    btn.Size = UDim2.new(0, 100, 0, 30)
    btn.BackgroundColor3 = color
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.AutoLocalize = false
    btn.Parent = pageColor
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, WIN_R)
    local s = Instance.new("UIStroke")
    s.Color = SC_OUT
    s.Thickness = 1
    s.Parent = btn
    FUN_BUTTONS[name] = btn
    return btn
end
makeFunButton("rainbow", "Rainbow",   0, 0, Color3.fromRGB(75, 45, 120))
makeFunButton("disco",   "Disco",     1, 0, Color3.fromRGB(120, 50, 90))
makeFunButton("strobe",  "Strobe",    2, 0, Color3.fromRGB(45, 45, 55))
makeFunButton("pulse",   "Pulse",     0, 1, Color3.fromRGB(120, 55, 55))
makeFunButton("ocean",   "Ocean",     1, 1, Color3.fromRGB(40, 70, 120))
makeFunButton("fire",    "Fire",      2, 1, Color3.fromRGB(130, 55, 25))
makeFunButton("ice",     "Ice",       0, 2, Color3.fromRGB(60, 90, 110))
makeFunButton("gradient","Gradient",  1, 2, Color3.fromRGB(90, 60, 130))
makeFunButton("target",  "Target",    2, 2, Color3.fromRGB(100, 40, 40))
makeFunButton("checker", "Checker",   0, 3, Color3.fromRGB(35, 35, 40))
makeFunButton("neon",    "Neon",      1, 3, Color3.fromRGB(120, 30, 110))
makeFunButton("matrix",  "Matrix",    2, 3, Color3.fromRGB(25, 60, 30))
makeFunButton("candy",   "Candy",     0, 4, Color3.fromRGB(140, 60, 100))
makeFunButton("sunset",  "Sunset",    1, 4, Color3.fromRGB(140, 70, 50))
makeFunButton("marble",  "Marble",    2, 4, Color3.fromRGB(50, 50, 60))
funStop = Instance.new("TextButton")
funStop.Position = UDim2.new(0, 7, 0, 707)
funStop.Size = UDim2.new(1, -14, 0, 30)
funStop.BackgroundColor3 = Color3.fromRGB(110, 32, 32)
funStop.BorderSizePixel = 0
funStop.Font = Enum.Font.Code
funStop.TextSize = 13
funStop.Text = "STOP"
funStop.TextColor3 = Color3.fromRGB(255, 255, 255)
funStop.AutoButtonColor = false
funStop.AutoLocalize = false
funStop.Parent = pageColor
Instance.new("UICorner", funStop).CornerRadius = UDim.new(0, WIN_R)
funStopStroke = Instance.new("UIStroke")
funStopStroke.Color = Color3.fromRGB(190, 90, 90)
funStopStroke.Thickness = 1
funStopStroke.Parent = funStop
funStatus = Instance.new("TextLabel")
funStatus.Position = UDim2.new(0, 7, 0, 745)
funStatus.Size = UDim2.new(1, -14, 0, 22)
funStatus.BackgroundColor3 = SC_MAIN
funStatus.BorderSizePixel = 0
funStatus.Font = Enum.Font.Code
funStatus.TextSize = 11
funStatus.Text = "Mode: off"
funStatus.TextColor3 = Color3.fromRGB(255, 255, 170)
funStatus.AutoLocalize = false
funStatus.Parent = pageColor
Instance.new("UICorner", funStatus).CornerRadius = UDim.new(0, WIN_R)
funStatusStroke = Instance.new("UIStroke")
funStatusStroke.Color = SC_OUT
funStatusStroke.Thickness = 1
funStatusStroke.Parent = funStatus

-- ===================== PAGE: LINE VISUALS (цвет + текстура линии, галочки) =====================
-- Цвет: DataEvents.UpdateLineColorsEvent (как GradientLine референса), шлём
-- каждые 0.5 с, пока включён стиль. Текстура: BeamPart.GrabBeam.Texture =
-- LineTypes (как CustomLine референса) — ставим при создании и на существующие.
local LINE_PALETTES = {
    Purple = {
        colors = {
            Color3.fromRGB(55, 0, 110), Color3.fromRGB(85, 15, 155),
            Color3.fromRGB(120, 40, 205), Color3.fromRGB(155, 90, 255),
            Color3.fromRGB(135, 55, 225), Color3.fromRGB(100, 25, 175),
            Color3.fromRGB(165, 120, 255), Color3.fromRGB(110, 35, 190),
        },
        dot = Color3.fromRGB(210, 180, 255),
    },
    Rainbow = { rainbow = true, dot = Color3.fromRGB(255, 255, 255) },
    Cyan = {
        colors = {
            Color3.fromRGB(0, 40, 60), Color3.fromRGB(0, 90, 120),
            Color3.fromRGB(0, 140, 180), Color3.fromRGB(40, 200, 230),
            Color3.fromRGB(90, 235, 255), Color3.fromRGB(40, 200, 230),
            Color3.fromRGB(0, 150, 190), Color3.fromRGB(0, 100, 140),
        },
        dot = Color3.fromRGB(200, 250, 255),
    },
    Fire = {
        colors = {
            Color3.fromRGB(30, 0, 0), Color3.fromRGB(140, 10, 0),
            Color3.fromRGB(220, 60, 0), Color3.fromRGB(255, 130, 0),
            Color3.fromRGB(255, 200, 30), Color3.fromRGB(255, 110, 0),
            Color3.fromRGB(200, 30, 0), Color3.fromRGB(120, 5, 0),
        },
        dot = Color3.fromRGB(255, 230, 120),
    },
    Gold = {
        colors = {
            Color3.fromRGB(80, 55, 0), Color3.fromRGB(150, 110, 10),
            Color3.fromRGB(220, 175, 30), Color3.fromRGB(255, 225, 90),
            Color3.fromRGB(255, 245, 180), Color3.fromRGB(240, 200, 50),
            Color3.fromRGB(190, 145, 20), Color3.fromRGB(130, 95, 5),
        },
        dot = Color3.fromRGB(255, 250, 210),
    },
    Mono = {
        colors = {
            Color3.fromRGB(60, 60, 65), Color3.fromRGB(110, 110, 115),
            Color3.fromRGB(160, 160, 165), Color3.fromRGB(210, 210, 215),
            Color3.fromRGB(245, 245, 250), Color3.fromRGB(200, 200, 205),
            Color3.fromRGB(140, 140, 145), Color3.fromRGB(90, 90, 95),
        },
        dot = Color3.fromRGB(255, 255, 255),
    },
}
local LINE_TEXTURES = {
    Chain = "rbxassetid://81358145120405",
    Pulse = "rbxassetid://82163767314193",
    Spring = "rbxassetid://18837732116",
    Dots = "rbxassetid://9169659357",
    Rope = "rbxassetid://78999022056924",
    Laser = "rbxassetid://8922958725",
}
local lineColorStyle = nil
local lineTextureStyle = nil
local lineDefault = nil          -- цвета до нашего вмешательства (читаем из луча)
local lineEverOverridden = false
local lineRemote = nil
local lineLagOn = false          -- Line Lags (Grabs): спам CreateGrabLine
local lineLagStrength = 11        -- сила 1..11 (LagLines референса)
local lineLagRemote = nil
local crazyLagOn = false         -- Crazy Lags (Grabs): спам линии на всех игроков
local crazyLagSpeed = 0.04       -- пауза между выстрелами, сек (SoftLagSlider)
local lineRemoteWarned = false
local lineErrWarned = false

local function getLineRemote()
    if lineRemote == false then return nil end
    if not lineRemote then
        local de = ReplicatedStorage:WaitForChild("DataEvents", 3)
        local re = de and de:WaitForChild("UpdateLineColorsEvent", 3)
        lineRemote = re or false
    end
    if lineRemote == false then
        if not lineRemoteWarned then
            lineRemoteWarned = true
            warn("[Line] UpdateLineColorsEvent not found — color toasts off")
        end
        return nil
    end
    return lineRemote
end

local function fireLineColor(style)
    local rem = getLineRemote()
    if not rem then return end
    local pal = LINE_PALETTES[style]
    if not pal then return end
    local cols = {}
    if pal.rainbow then
        local base = tick() * 0.2
        for i = 1, 8 do
            cols[i] = Color3.fromHSV((base + (i - 1) / 8) % 1, 0.9, 1)
        end
    else
        for i = 1, 8 do
            cols[i] = pal.colors[i]
        end
    end
    local dot = pal.dot
    if pal.rainbow then
        dot = Color3.fromHSV((tick() * 0.2) % 1, 0.3, 1)
    end
    local kps = {}
    for i = 1, 8 do
        kps[i] = ColorSequenceKeypoint.new((i - 1) / 8, cols[i])
    end
    kps[9] = ColorSequenceKeypoint.new(1, dot)
    rem:FireServer(ColorSequence.new(kps),
        cols[1], cols[2], cols[3], cols[4],
        cols[5], cols[6], cols[7], cols[8], dot)
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if lineColorStyle then
            local ok, err = pcall(fireLineColor, lineColorStyle)
            if not ok and not lineErrWarned then
                lineErrWarned = true
                warn("[Line] UpdateLineColorsEvent error: " .. tostring(err))
            end
        end
    end
end)

local lineOrigTex = setmetatable({}, { __mode = "k" })
local function applyLineTexture(beam)
    if not (beam and beam:IsA("Beam")) then return end
    local tex = lineTextureStyle and LINE_TEXTURES[lineTextureStyle]
    if not tex then return end
    if lineOrigTex[beam] == nil then
        lineOrigTex[beam] = beam.Texture
    end
    pcall(function() beam.Texture = tex end)
end
local function lineBeamOf(ch)
    local bp = ch:FindFirstChild("BeamPart")
    return bp and bp:FindFirstChild("GrabBeam")
end
-- Снять дефолт можно только ДО первого нашего цвета: дальше луч уже наш.
local function captureLineDefault()
    if lineDefault or lineEverOverridden then return end
    for _, ch in ipairs(workspace:GetChildren()) do
        if ch.Name == "GrabParts" then
            local g = lineBeamOf(ch)
            if g and g:IsA("Beam") then
                local ok, seq = pcall(function() return g.Color end)
                if ok and typeof(seq) == "ColorSequence" then
                    local cols = {}
                    for i = 1, 8 do
                        cols[i] = seq:EvaluateAt((i - 1) / 8)
                    end
                    lineDefault = { colors = cols, dot = seq:EvaluateAt(0.999) }
                    print("[Line] default colors captured")
                    return
                end
            end
        end
    end
end
local function restoreLineDefault()
    if not lineDefault then
        print("[Line] default not captured — restore skipped")
        return
    end
    local rem = getLineRemote()
    if not rem then return end
    local cols = lineDefault.colors
    local dot = lineDefault.dot
    local kps = {}
    for i = 1, 8 do
        kps[i] = ColorSequenceKeypoint.new((i - 1) / 8, cols[i])
    end
    kps[9] = ColorSequenceKeypoint.new(1, dot)
    local ok, err = pcall(function()
        rem:FireServer(ColorSequence.new(kps),
            cols[1], cols[2], cols[3], cols[4],
            cols[5], cols[6], cols[7], cols[8], dot)
    end)
    if ok then
        print("[Line] default colors restored")
    elseif not lineErrWarned then
        lineErrWarned = true
        warn("[Line] restore error: " .. tostring(err))
    end
end
local function setLineTextureOnExisting()
    for _, ch in ipairs(workspace:GetChildren()) do
        if ch.Name == "GrabParts" then
            applyLineTexture(lineBeamOf(ch))
        end
    end
end
local function restoreLineTextures()
    for beam, tex in pairs(lineOrigTex) do
        if beam and beam.Parent then
            pcall(function() beam.Texture = tex end)
        end
        lineOrigTex[beam] = nil
    end
end
workspace.ChildAdded:Connect(function(ch)
    if ch.Name ~= "GrabParts" then return end
    if lineLagOn then return end -- лаг-спам сами не обрабатываем
    if not lineEverOverridden then
        task.spawn(function()
            local bp = ch:WaitForChild("BeamPart", 1.5)
            local g = bp and bp:WaitForChild("GrabBeam", 1.5)
            if g then captureLineDefault() end
        end)
    end
    if not lineTextureStyle then return end
    task.spawn(function()
        local bp = ch:WaitForChild("BeamPart", 1)
        local g = bp and bp:WaitForChild("GrabBeam", 1)
        if g then applyLineTexture(g) end
    end)
end)

local function makeLineOption(name, y)
    local b = Instance.new("TextButton")
    b.Name = "Line_" .. name
    b.Position = UDim2.new(0, 7, 0, y)
    b.Size = UDim2.new(1, -14, 0, 30)
    b.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    b.BorderSizePixel = 0
    b.Text = name
    b.TextColor3 = Color3.fromRGB(178, 198, 220)
    b.Font = Enum.Font.Code
    b.TextSize = 12
    b.AutoButtonColor = false
    b.AutoLocalize = false
    b.Parent = pageColor
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(40, 44, 52)
    st.Thickness = 1
    st.Parent = b
    local chk = Instance.new("Frame")
    chk.Name = "Check"
    chk.AnchorPoint = Vector2.new(1, 0.5)
    chk.Position = UDim2.new(1, -10, 0.5, 0)
    chk.Size = UDim2.new(0, 16, 0, 16)
    chk.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    chk.BorderSizePixel = 0
    chk.ZIndex = 3
    chk.Parent = b
    Instance.new("UICorner", chk).CornerRadius = UDim.new(0, 4)
    local chkSt = Instance.new("UIStroke")
    chkSt.Color = Color3.fromRGB(40, 44, 52)
    chkSt.Thickness = 1
    chkSt.Parent = chk
    local tickLbl = Instance.new("TextLabel")
    tickLbl.BackgroundTransparency = 1
    tickLbl.Size = UDim2.new(1, 0, 1, 0)
    tickLbl.Font = Enum.Font.Code
    tickLbl.TextSize = 13
    tickLbl.Text = "✓"
    tickLbl.TextColor3 = Color3.fromRGB(120, 240, 160)
    tickLbl.Visible = false
    tickLbl.ZIndex = 4
    tickLbl.Parent = chk
    return b, st, chk, chkSt, tickLbl
end

local colorOpts = {}
local textureOpts = {}
local LINE_COLOR_ORDER = { "Purple", "Rainbow", "Cyan", "Fire", "Gold", "Mono" }
local LINE_TEXTURE_ORDER = { "Chain", "Pulse", "Spring", "Dots", "Rope", "Laser" }

local function refreshLineUI()
    for _, o in ipairs(colorOpts) do
        local on = (lineColorStyle == o.key)
        o.btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        o.st.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        o.btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        o.chk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        o.chkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        o.tick.Visible = on
    end
    for _, o in ipairs(textureOpts) do
        local on = (lineTextureStyle == o.key)
        o.btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        o.st.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        o.btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        o.chk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        o.chkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        o.tick.Visible = on
    end
end

makeGroupBox(pageColor, 785, 254, "Line Color", "activity")
for i, key in ipairs(LINE_COLOR_ORDER) do
    local y = 829 + (i - 1) * 34
    local b, st, chk, chkSt, tickLbl = makeLineOption(key, y)
    local opt = { key = key, btn = b, st = st, chk = chk, chkSt = chkSt, tick = tickLbl }
    table.insert(colorOpts, opt)
    b.MouseButton1Click:Connect(function()
        if lineColorStyle == opt.key then
            lineColorStyle = nil
            restoreLineDefault()
        else
            captureLineDefault()
            lineEverOverridden = true
            lineColorStyle = opt.key
            notifySelf("покраска линии: " .. opt.key)
        end
        print("[Line] color=" .. tostring(lineColorStyle))
        refreshLineUI()
    end)
end

makeGroupBox(pageColor, 1047, 254, "Line Texture", "sparkles")
for i, key in ipairs(LINE_TEXTURE_ORDER) do
    local y = 1091 + (i - 1) * 34
    local b, st, chk, chkSt, tickLbl = makeLineOption(key, y)
    local opt = { key = key, btn = b, st = st, chk = chk, chkSt = chkSt, tick = tickLbl }
    table.insert(textureOpts, opt)
    b.MouseButton1Click:Connect(function()
        if lineTextureStyle == opt.key then
            lineTextureStyle = nil
        else
            lineTextureStyle = opt.key
        end
        if lineTextureStyle then
            setLineTextureOnExisting()
        else
            restoreLineTextures()
        end
        print("[Line] texture=" .. tostring(lineTextureStyle))
        refreshLineUI()
    end)
end
refreshLineUI()
task.delay(1, captureLineDefault)

-- ==== LINE LAGS (Grabs): кадровый спам CreateGrabLine как LineLagToggle
-- референса; сила = координата -2^(20+strength): 1 — слабый, 11 — сильнейший.
task.spawn(function()
    while true do
        task.wait()
        if lineLagOn then
            if not lineLagRemote then
                local ge = ReplicatedStorage:WaitForChild("GrabEvents", 5)
                local cgl = ge and ge:WaitForChild("CreateGrabLine", 5)
                if cgl then
                    lineLagRemote = cgl
                else
                    lineLagOn = false
                    warn("[Lags] CreateGrabLine not found — OFF")
                end
            end
            if lineLagRemote then
                local sl = workspace:FindFirstChild("SpawnLocation")
                if sl then
                    local n36 = -2 ^ (20 + lineLagStrength)
                    local cf = CFrame.new(n36, 0, n36)
                    pcall(function()
                        lineLagRemote:FireServer(sl, cf)
                    end)
                end
            end
        end
    end
end)

-- ==== CRAZY LAGS (порт CrazyLineToggle референса, тип выполнения 1:1):
-- пока включено — проходим по списку игроков сервера, себя пропускаем,
-- берём у каждого Torso и шлём CreateGrabLine(torso, CFrame.identity)
-- (линия на нём, ты её не видишь), после КАЖДОГО выстрела ждём
-- fn20(SoftLagSlider.Value) = heartbeat-ожидание Speed секунд.
task.spawn(function()
    while true do
        task.wait()
        if crazyLagOn then
            if not lineLagRemote then
                local ge = ReplicatedStorage:FindFirstChild("GrabEvents")
                local cgl = ge and ge:FindFirstChild("CreateGrabLine")
                if cgl then lineLagRemote = cgl end
            end
            if lineLagRemote then
                for _, v in ipairs(Players:GetPlayers()) do
                    if not crazyLagOn then break end
                    if v ~= player then
                        local vc = v.Character
                        local torso = vc and (vc:FindFirstChild("Torso")
                            or vc:FindFirstChild("UpperTorso")
                            or vc:FindFirstChild("HumanoidRootPart"))
                        if torso then
                            pcall(function()
                                lineLagRemote:FireServer(torso, CFrame.identity)
                            end)
                            local now3 = tick()
                            repeat
                                RunService.Heartbeat:Wait()
                            until crazyLagSpeed <= tick() - now3
                        end
                    end
                end
            else
                crazyLagOn = false
                warn("[Crazy] CreateGrabLine not found — OFF")
            end
        end
    end
end)

-- ===================== PAGE: EXTRAS (хром-боксы, контролы в setupJokesPage) =====================
makeGroupBox(pageJokes, 0, 311, "Movement", "rocket")
makeGroupBox(pageJokes, 319, 141, "Teleport", "map-pin")

-- ===================== PAGE: OTHER =====================
makeGroupBox(pageOther, 0, 527, "Surveillance / Follow", "eye")
spectateStatus = Instance.new("TextLabel")
spectateStatus.Position = UDim2.new(0, 7, 0, 44)
spectateStatus.Size = UDim2.new(1, -14, 0, 20)
spectateStatus.BackgroundColor3 = SC_MAIN
spectateStatus.BorderSizePixel = 0
spectateStatus.Font = Enum.Font.Code
spectateStatus.TextSize = 12
spectateStatus.Text = "Status: Watching nobody"
spectateStatus.TextColor3 = Color3.fromRGB(200, 200, 220)
spectateStatus.AutoLocalize = false
spectateStatus.Parent = pageOther
Instance.new("UICorner", spectateStatus).CornerRadius = UDim.new(0, WIN_R)
spectateStroke = Instance.new("UIStroke")
spectateStroke.Color = SC_OUT
spectateStroke.Thickness = 1
spectateStroke.Parent = spectateStatus
modeBtn = Instance.new("TextButton")
modeBtn.Name = "ModeBtn"
modeBtn.Position = UDim2.new(0, 7, 0, 70)
modeBtn.Size = UDim2.new(1, -14, 0, 22)
modeBtn.BackgroundColor3 = Color3.fromRGB(35, 48, 70)
modeBtn.BorderSizePixel = 0
modeBtn.Font = Enum.Font.Code
modeBtn.TextSize = 12
modeBtn.Text = "Mode: Spectate (Camera)"
modeBtn.TextColor3 = Color3.fromRGB(200, 230, 255)
modeBtn.AutoButtonColor = false
modeBtn.AutoLocalize = false
modeBtn.Parent = pageOther
Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, WIN_R)
modeStroke = Instance.new("UIStroke")
modeStroke.Color = SC_OUT
modeStroke.Thickness = 1
modeStroke.Parent = modeBtn
togglePlayersBtn = Instance.new("TextButton")
togglePlayersBtn.Name = "TogglePlayersBtn"
togglePlayersBtn.Position = UDim2.new(0, 7, 0, 98)
togglePlayersBtn.Size = UDim2.new(1, -14, 0, 20)
togglePlayersBtn.BackgroundColor3 = SC_MAIN
togglePlayersBtn.BorderSizePixel = 0
togglePlayersBtn.Font = Enum.Font.Code
togglePlayersBtn.TextSize = 12
togglePlayersBtn.Text = "▼ Players list"
togglePlayersBtn.TextColor3 = Color3.fromRGB(200, 225, 255)
togglePlayersBtn.AutoButtonColor = false
togglePlayersBtn.AutoLocalize = false
togglePlayersBtn.Parent = pageOther
Instance.new("UICorner", togglePlayersBtn).CornerRadius = UDim.new(0, WIN_R)
togglePlayersStroke = Instance.new("UIStroke")
togglePlayersStroke.Color = SC_OUT
togglePlayersStroke.Thickness = 1
togglePlayersStroke.Parent = togglePlayersBtn
playersCollapsed = false
playerScroll = Instance.new("ScrollingFrame")
playerScroll.Position = UDim2.new(0, 7, 0, 124)
playerScroll.Size = UDim2.new(1, -14, 0, 313)
playerScroll.BackgroundColor3 = SC_MAIN
playerScroll.BorderSizePixel = 0
playerScroll.ScrollBarThickness = 4
playerScroll.ScrollBarImageColor3 = SC_ACC
playerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
playerScroll.Parent = pageOther
Instance.new("UICorner", playerScroll).CornerRadius = UDim.new(0, WIN_R)
playerScrollStroke = Instance.new("UIStroke")
playerScrollStroke.Color = SC_OUT
playerScrollStroke.Thickness = 1
playerScrollStroke.Parent = playerScroll
playerListLayout = Instance.new("UIListLayout")
playerListLayout.Padding = UDim.new(0, 4)
playerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
playerListLayout.Parent = playerScroll
playerListPad = Instance.new("UIPadding", playerScroll)
playerListPad.PaddingTop = UDim.new(0, 4)
playerListPad.PaddingLeft = UDim.new(0, 4)
playerListPad.PaddingRight = UDim.new(0, 4)
playerListPad.PaddingBottom = UDim.new(0, 4)
viewModeBtn = Instance.new("TextButton")
viewModeBtn.Name = "ViewModeBtn"
viewModeBtn.Position = UDim2.new(0, 7, 0, 445)
viewModeBtn.Size = UDim2.new(1, -14, 0, 34)
viewModeBtn.BackgroundColor3 = Color3.fromRGB(35, 48, 70)
viewModeBtn.BorderSizePixel = 0
viewModeBtn.Font = Enum.Font.Code
viewModeBtn.TextSize = 13
viewModeBtn.Text = "View: Third Person"
viewModeBtn.TextColor3 = Color3.fromRGB(200, 230, 255)
viewModeBtn.AutoButtonColor = false
viewModeBtn.AutoLocalize = false
viewModeBtn.Parent = pageOther
Instance.new("UICorner", viewModeBtn).CornerRadius = UDim.new(0, WIN_R)
viewModeStroke = Instance.new("UIStroke")
viewModeStroke.Color = SC_OUT
viewModeStroke.Thickness = 1
viewModeStroke.Parent = viewModeBtn
resetCamBtn = Instance.new("TextButton")
resetCamBtn.Position = UDim2.new(0, 7, 0, 485)
resetCamBtn.Size = UDim2.new(1, -14, 0, 34)
resetCamBtn.BackgroundColor3 = Color3.fromRGB(55, 42, 42)
resetCamBtn.BorderSizePixel = 0
resetCamBtn.Font = Enum.Font.Code
resetCamBtn.TextSize = 13
resetCamBtn.Text = "Stop Surveillance / Reset Camera"
resetCamBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
resetCamBtn.AutoButtonColor = false
resetCamBtn.AutoLocalize = false
resetCamBtn.Parent = pageOther
Instance.new("UICorner", resetCamBtn).CornerRadius = UDim.new(0, WIN_R)
resetCamStroke = Instance.new("UIStroke")
resetCamStroke.Color = SC_OUT
resetCamStroke.Thickness = 1
resetCamStroke.Parent = resetCamBtn
function applyPlayersCollapsedState()
    if playersCollapsed then
        playerScroll.Visible = false
        togglePlayersBtn.Text = "▶ Players list"
        viewModeBtn.Position = UDim2.new(0, 7, 0, 124)
        resetCamBtn.Position = UDim2.new(0, 7, 0, 166)
    else
        playerScroll.Visible = true
        togglePlayersBtn.Text = "▼ Players list"
        viewModeBtn.Position = UDim2.new(0, 7, 0, 445)
        resetCamBtn.Position = UDim2.new(0, 7, 0, 485)
    end
end
togglePlayersBtn.MouseButton1Click:Connect(function()
    playersCollapsed = not playersCollapsed
    applyPlayersCollapsedState()
end)
applyPlayersCollapsedState()

-- ===== ВКЛАДКИ САЙДБАРА (стиль референса: иконка + подпись + индикатор) =====
function makeSidebarTab(key, name, iconName, desc, page, order)
    local btn = Instance.new("TextButton")
    -- префикс с номером: даже если клиент сортирует по Name, порядок остаётся нашим
    btn.Name = string.format("Tab_%02d_%s", tonumber(order) or 0, key)
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.AutoLocalize = false
    btn.LayoutOrder = tonumber(order) or 0
    btn.Parent = tabsFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local ind = Instance.new("Frame")
    ind.Name = "Indicator"
    ind.AnchorPoint = Vector2.new(1, 0.5)
    ind.Position = UDim2.new(0, -4, 0.5, 0)
    ind.Size = UDim2.new(0, 2, 0, 20)
    ind.BackgroundColor3 = SC_ACC
    ind.BorderSizePixel = 0
    ind.BackgroundTransparency = 1
    ind.ZIndex = 3
    ind.Parent = btn
    Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)
    local ic = makeIcon(btn, iconName, 18, SC_ACC, 0.5)
    if ic then
        ic.Position = UDim2.new(0, 11, 0.5, -9)
        ic.ZIndex = 2
    end
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 38, 0, 0)
    lbl.Size = UDim2.new(1, -44, 1, 0)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 16
    lbl.RichText = true
    lbl.Text = "<b>" .. name .. "</b>"
    lbl.TextColor3 = SC_FONT
    lbl.TextTransparency = 0.5
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 2
    lbl.AutoLocalize = false
    lbl.Parent = btn
    lbl.Visible = false
    local entry = { key = key, btn = btn, label = lbl, icon = ic, ind = ind, page = page, name = name, desc = desc, active = false }
    btn.MouseButton1Click:Connect(function()
        if selectTab then
            selectTab(key)
        end
    end)
    return entry
end
table.insert(tabDefs, makeSidebarTab("main",    "AutoClick",  "mouse-pointer-click", "AutoClick, CPS & FOV",               pageMain,    1))
table.insert(tabDefs, makeSidebarTab("color",   "Color",      "paintbrush",          "Palette, paint, flow & effects",     pageColor,   2))
table.insert(tabDefs, makeSidebarTab("protect", "Protection", "shield",              "AntiGrab, AntiWater, AntiLag, Gucci, AntiKick, AntiVoid, AntiExplosion", pageProtect, 3))
table.insert(tabDefs, makeSidebarTab("move",    "Movement",   "move",                "Fly, Invisible, Noclip, Teleport",   pageJokes,   4))
table.insert(tabDefs, makeSidebarTab("grabs",   "Grabs",      "hand-grab",           "",                                  pageGrabs,   5))
table.insert(tabDefs, makeSidebarTab("target",  "Target",     "focus",               "Single/multiple target actions",                                  pageTarget,  6))
table.insert(tabDefs, makeSidebarTab("friends", "Friends",    "users",               "Спектейт, TP за спину",                 pageFriends, 7))
-- ========================================================
-- SPECTATE / FOLLOW LOGIC  (FOLLOW v3 — MAX SPEED)
-- ========================================================
spectatingPlayer = nil
spectateConnection = nil
spectateMode = "third"
followPlayer = nil
followConnection = nil
followPreSimConn = nil
followPreviousShutterTarget = nil
surveillanceMode = "spectate"
justSwitchedMode = false
smoothCamPos = nil
-- ===== Настройки follow v3 (агрессивные) =====
FOLLOW_BEHIND_DIST   = 3.0
FOLLOW_HEIGHT_OFFSET = 0.0
FOLLOW_LERP          = 0.92
FOLLOW_ROT_LERP      = 25
FOLLOW_SNAP_DIST     = 6
FOLLOW_HARD_SNAP     = 25
function updateModeBtn()
    if surveillanceMode == "follow" then
        modeBtn.Text = "Mode: Teleport Follow"
        modeBtn.BackgroundColor3 = Color3.fromRGB(80, 50, 60)
        modeBtn.TextColor3 = Color3.fromRGB(255, 200, 220)
        modeStroke.Color = Color3.fromRGB(200, 120, 160)
    else
        modeBtn.Text = "Mode: Spectate (Camera)"
        modeBtn.BackgroundColor3 = Color3.fromRGB(40, 55, 80)
        modeBtn.TextColor3 = Color3.fromRGB(200, 230, 255)
        modeStroke.Color = Color3.fromRGB(120, 170, 220)
    end
end
function updateViewModeBtn()
    if spectateMode == "first" then
        viewModeBtn.Text = "View: First Person"
        viewModeBtn.BackgroundColor3 = Color3.fromRGB(55, 80, 40)
        viewModeBtn.TextColor3 = Color3.fromRGB(210, 255, 200)
        viewModeStroke.Color = Color3.fromRGB(140, 220, 140)
    else
        viewModeBtn.Text = "View: Third Person"
        viewModeBtn.BackgroundColor3 = Color3.fromRGB(40, 55, 80)
        viewModeBtn.TextColor3 = Color3.fromRGB(200, 230, 255)
        viewModeStroke.Color = Color3.fromRGB(120, 170, 220)
    end
end
function stopSpectate()
    spectatingPlayer = nil
    smoothCamPos = nil
    if spectateConnection then
        spectateConnection:Disconnect()
        spectateConnection = nil
    end
    if not followPlayer then
        spectateStatus.Text = "Status: Watching nobody"
        spectateStatus.TextColor3 = Color3.fromRGB(200, 200, 220)
    end
    camera.CameraType = Enum.CameraType.Custom
    if player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        camera.CameraSubject = hum or player.Character
    end
end
function spectatePlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local targetChar = targetPlayer.Character
    local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
    if not targetHum then return end
    stopSpectate()
    if followPlayer then return end
    spectatingPlayer = targetPlayer
    spectateStatus.Text = "Status: Watching " .. targetPlayer.DisplayName
    spectateStatus.TextColor3 = Color3.fromRGB(140, 255, 180)
    camera.CameraType = Enum.CameraType.Scriptable
    camera.CameraSubject = nil
    justSwitchedMode = true
    spectateConnection = RunService.RenderStepped:Connect(function(dt)
        if not spectatingPlayer or not spectatingPlayer.Character then
            stopSpectate()
            return
        end
        local char = spectatingPlayer.Character
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        if not hrp then return end
        if spectateMode == "first" then
            local referencePart = head or hrp
            local lookDir = referencePart.CFrame.LookVector
            local targetPos = referencePart.Position + (lookDir * 1.2) + Vector3.new(0, 0.5, 0)
            local lookAt = targetPos + lookDir * 10
            camera.CFrame = CFrame.new(targetPos, lookAt)
            smoothCamPos = targetPos
            justSwitchedMode = false
        else
            local flatHRP = Vector3.new(hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
            local offset = Vector3.new(0, 5, 14)
            local targetPos = flatHRP + offset
            local lookAt = flatHRP
            if justSwitchedMode or not smoothCamPos then
                smoothCamPos = targetPos
                camera.CFrame = CFrame.new(targetPos, lookAt)
                justSwitchedMode = false
            else
                local lerpAlpha = math.clamp(dt * 6, 0, 1)
                smoothCamPos = smoothCamPos:Lerp(targetPos, lerpAlpha)
                camera.CFrame = CFrame.new(smoothCamPos, lookAt)
            end
        end
    end)
end
function stopFollow()
    local oldTarget = followPlayer
    followPlayer = nil
    if followConnection then
        followConnection:Disconnect()
        followConnection = nil
    end
    if followPreSimConn then
        followPreSimConn:Disconnect()
        followPreSimConn = nil
    end
    if oldTarget then
        broadcastShutter(oldTarget.UserId, false)
        followPreviousShutterTarget = nil
    end
    local char = player.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hrp then pcall(function() hrp.Anchored = false end) end
        if hum then
            pcall(function() hum.AutoRotate = true end)
            pcall(function() hum.PlatformStand = false end)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
    end
    if not spectatingPlayer then
        spectateStatus.Text = "Status: Watching nobody"
        spectateStatus.TextColor3 = Color3.fromRGB(200, 200, 220)
        camera.CameraType = Enum.CameraType.Custom
        if player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            camera.CameraSubject = hum or player.Character
        end
    end
end
function startFollow(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    stopSpectate()
    stopFollow()
    local myChar = player.Character
    if not myChar then return end
    local myHrp = myChar:FindFirstChild("HumanoidRootPart")
    local myHum = myChar:FindFirstChildOfClass("Humanoid")
    if not myHrp or not myHum then return end
    followPlayer = targetPlayer
    pcall(function() myHum.AutoRotate = false end)
    pcall(function() myHum.PlatformStand = true end)
    pcall(function() myHum:ChangeState(Enum.HumanoidStateType.Physics) end)
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = myHum
    spectateStatus.Text = "Status: Following " .. targetPlayer.DisplayName
    spectateStatus.TextColor3 = Color3.fromRGB(255, 200, 120)
    broadcastShutter(targetPlayer.UserId, true)
    followPreviousShutterTarget = targetPlayer
    local smoothPos = myHrp.Position
    local smoothRot = myHrp.CFrame.LookVector
    local function followStep(dt)
        if not followPlayer then return end
        local targetChar = followPlayer.Character
        if not targetChar then return end
        local tHrp = targetChar:FindFirstChild("HumanoidRootPart")
        if not tHrp then return end
        local myChar2 = player.Character
        if not myChar2 then return end
        local myHrp2 = myChar2:FindFirstChild("HumanoidRootPart")
        if not myHrp2 then return end
        local myHum2 = myChar2:FindFirstChildOfClass("Humanoid")
        if myHum2 then
            if not myHum2.PlatformStand then
                pcall(function() myHum2.PlatformStand = true end)
            end
            if myHum2.AutoRotate then
                pcall(function() myHum2.AutoRotate = false end)
            end
            pcall(function()
                if myHum2:GetState() ~= Enum.HumanoidStateType.Physics then
                    myHum2:ChangeState(Enum.HumanoidStateType.Physics)
                end
            end)
        end
        local lookVec = tHrp.CFrame.LookVector
        local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
        if flatLook.Magnitude < 0.01 then
            flatLook = Vector3.new(0, 0, 1)
        else
            flatLook = flatLook.Unit
        end
        local targetPos = tHrp.Position - flatLook * FOLLOW_BEHIND_DIST
            + Vector3.new(0, FOLLOW_HEIGHT_OFFSET, 0)
        local dist = (targetPos - smoothPos).Magnitude
        if dist > FOLLOW_HARD_SNAP then
            smoothPos = targetPos
        elseif dist > FOLLOW_SNAP_DIST then
            smoothPos = smoothPos:Lerp(targetPos, 0.9)
        else
            local frameAlpha = 1 - (1 - FOLLOW_LERP) ^ (dt * 60)
            smoothPos = smoothPos:Lerp(targetPos, frameAlpha)
        end
        local dirToTarget = tHrp.Position - smoothPos
        local flatDir = Vector3.new(dirToTarget.X, 0, dirToTarget.Z)
        if flatDir.Magnitude > 0.01 then
            smoothRot = smoothRot:Lerp(flatDir.Unit, math.clamp(dt * FOLLOW_ROT_LERP, 0, 1))
        end
        myHrp2.CFrame = CFrame.new(smoothPos, smoothPos + smoothRot)
        pcall(function()
            myHrp2.AssemblyLinearVelocity  = Vector3.zero
            myHrp2.AssemblyAngularVelocity = Vector3.zero
        end)
        pcall(function()
            myHrp2.Velocity    = Vector3.zero
            myHrp2.RotVelocity = Vector3.zero
        end)
    end
    followConnection = RunService.RenderStepped:Connect(function(dt)
        followStep(dt)
    end)
    pcall(function()
        followPreSimConn = RunService.PreSimulation:Connect(function(dt)
            followStep(dt)
        end)
    end)
end
modeBtn.MouseButton1Click:Connect(function()
    surveillanceMode = (surveillanceMode == "spectate") and "follow" or "spectate"
    stopSpectate()
    stopFollow()
    updateModeBtn()
end)
updateModeBtn()
viewModeBtn.MouseButton1Click:Connect(function()
    spectateMode = (spectateMode == "third") and "first" or "third"
    justSwitchedMode = true
    updateViewModeBtn()
end)
updateViewModeBtn()
function createPlayerButton(targetPlayer)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    btn.Text = targetPlayer.DisplayName .. " (@" .. targetPlayer.Name .. ")"
    btn.TextColor3 = Color3.fromRGB(178, 198, 220)
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.AutoLocalize = false
    btn.Parent = playerScroll
    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 8)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        if surveillanceMode == "follow" then
            startFollow(targetPlayer)
        else
            spectatePlayer(targetPlayer)
        end
    end)
    return btn
end
function refreshPlayerList()
    for _, child in ipairs(playerScroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            createPlayerButton(p)
        end
    end
    if #Players:GetPlayers() <= 1 then
        local emptyLabel = Instance.new("TextLabel")
        emptyLabel.Size = UDim2.new(1, 0, 0, 40)
        emptyLabel.BackgroundTransparency = 1
        emptyLabel.Font = Enum.Font.Code
        emptyLabel.TextSize = 12
        emptyLabel.Text = "No other players on server"
        emptyLabel.TextColor3 = Color3.fromRGB(140, 162, 190)
        emptyLabel.AutoLocalize = false
        emptyLabel.Parent = playerScroll
        emptyLabel.Parent = playerScroll
    end
end
refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(function(removingPlayer)
    if spectatingPlayer == removingPlayer then
        stopSpectate()
    end
    if followPlayer == removingPlayer then
        stopFollow()
    end
    refreshPlayerList()
end)
resetCamBtn.MouseButton1Click:Connect(function()
    stopSpectate()
    stopFollow()
end)
-- TAB SWITCHING (стиль референса: активная вкладка — MainColor + индикатор)
selectTab = function(which)
    for _, d in ipairs(tabDefs) do
        local active = (d.key == which)
        d.page.Visible = active
        if active ~= d.active then
            d.active = active
            TweenService:Create(d.btn, TWEEN_I, { BackgroundColor3 = active and SC_MAIN or Color3.fromRGB(12, 18, 34) }):Play()
            TweenService:Create(d.label, TWEEN_I, { TextTransparency = active and 0 or 0.5 }):Play()
            if d.icon then
                TweenService:Create(d.icon, TWEEN_I, { ImageTransparency = active and 0 or 0.5 }):Play()
            end
            if d.ind then
                TweenService:Create(d.ind, TWEEN_I, { BackgroundTransparency = active and 0 or 1 }):Play()
            end
        end
        if active then
            currentTabLabel.Text = "<b>" .. d.name .. "</b>"
            currentTabDesc.Text = d.desc
        end
    end
end
selectTab("main")
-- PALLET DETECTION
function collectPalletParts(pallet)
    local parts = {}
    if not pallet or not pallet.Parent then return parts end
    if pallet:IsA("BasePart") then
        table.insert(parts, pallet)
    else
        for _, d in ipairs(pallet:GetDescendants()) do
            if d:IsA("BasePart") then table.insert(parts, d) end
        end
    end
    return parts
end
function isMyFolder(obj)
    if not obj or not obj.Parent then return false end
    if not (obj:IsA("Folder") or obj:IsA("Model")) then return false end
    local n = obj.Name:lower()
    local myName = player.Name:lower()
    local myId = tostring(player.UserId)
    if not n:find("spawned", 1, true) then return false end
    if n:find(myName, 1, true) then return true end
    if n:find(myId, 1, true) then return true end
    return false
end
-- PAINTING
currentColorFn = nil
livePainting = false
liveTime = 0
LIVE_SPEED = 0.6
activePartTweens = {}
liveCache = {}
function naturalVariation(baseColor, variation)
    variation = variation or 0.04
    local r = math.clamp(baseColor.R + (math.random() - 0.5) * 2 * variation, 0, 1)
    local g = math.clamp(baseColor.G + (math.random() - 0.5) * 2 * variation, 0, 1)
    local b = math.clamp(baseColor.B + (math.random() - 0.5) * 2 * variation, 0, 1)
    return Color3.new(r, g, b)
end
function clearSurfaceAppearance(part)
    pcall(function()
        for _, child in ipairs(part:GetChildren()) do
            if child:IsA("SurfaceAppearance") then child:Destroy() end
        end
        if part:IsA("MeshPart") and part.TextureID and part.TextureID ~= "" then part.TextureID = "" end
    end)
end
function paintPartSmooth(part, targetColor, duration, startDelay)
    if not part or not part.Parent then return end
    duration = duration or 0.35
    startDelay = startDelay or 0
    if activePartTweens[part] then
        pcall(function() activePartTweens[part]:Cancel() end)
        activePartTweens[part] = nil
    end
    local finalColor = naturalVariation(targetColor, 0.04)
    task.delay(startDelay, function()
        if not part or not part.Parent then return end
        clearSurfaceAppearance(part)
        local tween = TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Color = finalColor })
        activePartTweens[part] = tween
        tween:Play()
        tween.Completed:Connect(function()
            if activePartTweens[part] == tween then activePartTweens[part] = nil end
        end)
    end)
end
flowDirty = true
function addPalletEntries(pallet)
    local parts = collectPalletParts(pallet)
    if #parts == 0 then return end
    local minX, maxX = math.huge, -math.huge
    local minY, maxY = math.huge, -math.huge
    local minZ, maxZ = math.huge, -math.huge
    for _, p in ipairs(parts) do
        local pos = p.Position
        if pos.X < minX then minX = pos.X end
        if pos.X > maxX then maxX = pos.X end
        if pos.Y < minY then minY = pos.Y end
        if pos.Y > maxY then maxY = pos.Y end
        if pos.Z < minZ then minZ = pos.Z end
        if pos.Z > maxZ then maxZ = pos.Z end
    end
    local sizeX = maxX - minX
    local sizeY = maxY - minY
    local sizeZ = maxZ - minZ
    local useAxis, axisSize, axisMin = "X", sizeX, minX
    if sizeZ > axisSize then useAxis, axisSize, axisMin = "Z", sizeZ, minZ end
    if sizeY > axisSize then useAxis, axisSize, axisMin = "Y", sizeY, minY end
    local axisRange = math.max(axisSize, 0.001)
    local rangeY = math.max(sizeY, 0.001)
    local cx, cy, cz = (minX + maxX) / 2, (minY + maxY) / 2, (minZ + maxZ) / 2
    local maxRad, maxSq = 0.001, 0.001
    for _, p in ipairs(parts) do
        local dx, dy, dz = p.Position.X - cx, p.Position.Y - cy, p.Position.Z - cz
        local rad = math.sqrt(dx*dx + dy*dy + dz*dz)
        if rad > maxRad then maxRad = rad end
        local sq = math.max(math.abs(dx), math.max(math.abs(dy), math.abs(dz)))
        if sq > maxSq then maxSq = sq end
    end
    for _, p in ipairs(parts) do
        local pos = p.Position
        local coord = useAxis == "X" and pos.X or (useAxis == "Y" and pos.Y or pos.Z)
        local t = math.clamp((coord - axisMin) / axisRange, 0, 1)
        local dx, dy, dz = pos.X - cx, pos.Y - cy, pos.Z - cz
        local rad = math.sqrt(dx*dx + dy*dy + dz*dz)
        local sq = math.max(math.abs(dx), math.max(math.abs(dy), math.abs(dz)))
        table.insert(liveCache, {
            part = p, xN = t,
            yN = math.clamp((pos.Y - minY) / rangeY, 0, 1),
            radN = math.clamp(rad / maxRad, 0, 1),
            sqN = math.clamp(sq / maxSq, 0, 1),
        })
    end
    flowDirty = true
end
function paintSinglePallet(pallet)
    if not currentColorFn then return end
    local parts = collectPalletParts(pallet)
    if #parts == 0 then return end
    local minX, maxX = math.huge, -math.huge
    local minY, maxY = math.huge, -math.huge
    local minZ, maxZ = math.huge, -math.huge
    for _, p in ipairs(parts) do
        local pos = p.Position
        if pos.X < minX then minX = pos.X end
        if pos.X > maxX then maxX = pos.X end
        if pos.Y < minY then minY = pos.Y end
        if pos.Y > maxY then maxY = pos.Y end
        if pos.Z < minZ then minZ = pos.Z end
        if pos.Z > maxZ then maxZ = pos.Z end
    end
    local sizeX, sizeY, sizeZ = maxX - minX, maxY - minY, maxZ - minZ
    local useAxis, axisSize, axisMin = "X", sizeX, minX
    if sizeZ > axisSize then useAxis, axisSize, axisMin = "Z", sizeZ, minZ end
    if sizeY > axisSize then useAxis, axisSize, axisMin = "Y", sizeY, minY end
    local axisRange = math.max(axisSize, 0.001)
    table.sort(parts, function(a, b)
        local ca = useAxis == "X" and a.Position.X or (useAxis == "Y" and a.Position.Y or a.Position.Z)
        local cb = useAxis == "X" and b.Position.X or (useAxis == "Y" and b.Position.Y or b.Position.Z)
        return ca < cb
    end)
    local idx = 0
    for _, p in ipairs(parts) do
        idx = idx + 1
        local coord = useAxis == "X" and p.Position.X or (useAxis == "Y" and p.Position.Y or p.Position.Z)
        local t = math.clamp((coord - axisMin) / axisRange, 0, 1)
        local startDelay = t * 0.8 + (idx - 1) * 0.01
        paintPartSmooth(p, currentColorFn(t), 0.6, startDelay)
    end
end
function rebuildLiveCache()
    liveCache = {}
    local toRemove = {}
    for pallet, _ in pairs(myPallets) do
        if not pallet or not pallet.Parent then table.insert(toRemove, pallet) end
    end
    for _, p in ipairs(toRemove) do myPallets[p] = nil end
    for pallet, _ in pairs(myPallets) do
        if pallet and pallet.Parent then addPalletEntries(pallet) end
    end
    updateAutoStatus()
    flowDirty = true
end
function repaintAllMine()
    if not currentColorFn then return end
    for pallet, _ in pairs(myPallets) do
        if pallet and pallet.Parent then paintSinglePallet(pallet) end
    end
end
function capturePallet(root)
    if not root or not root.Parent then return end
    if myPallets[root] then return end
    myPallets[root] = true
    if DEBUG then print(string.format("[FTAP] CAPTURED: %s", root:GetFullName())) end
    updateAutoStatus()
    if ACTIVE_MODE == "color" then
        paintSinglePallet(root)
    elseif ACTIVE_MODE == "flow" or ACTIVE_MODE == "fun" then
        addPalletEntries(root)
    end
end
function scanFolder(folder)
    for _, child in ipairs(folder:GetChildren()) do
        task.spawn(function()
            task.wait(0.2)
            if child and child.Parent then capturePallet(child) end
        end)
    end
end
function attachFolder(folder)
    if myFolders[folder] then return end
    myFolders[folder] = true
    if DEBUG then print("[FTAP] Tracking folder:", folder:GetFullName()) end
    scanFolder(folder)
    folder.ChildAdded:Connect(function(child)
        task.wait(0.2)
        if child and child.Parent then capturePallet(child) end
    end)
end
for _, c in ipairs(workspace:GetChildren()) do
    if isMyFolder(c) then attachFolder(c) end
end
workspace.ChildAdded:Connect(function(c)
    if isMyFolder(c) then attachFolder(c) end
end)
function rescanAll()
    for folder, _ in pairs(myFolders) do
        if folder and folder.Parent then
            for _, child in ipairs(folder:GetChildren()) do
                if not myPallets[child] then capturePallet(child) end
            end
        end
    end
end
refreshAllPalletsNow = function()
    if ACTIVE_MODE ~= "color" then return end
    if not currentColorFn then return end
    for _, entry in ipairs(liveCache) do
        local part = entry.part
        if part and part.Parent then
            if activePartTweens[part] then
                pcall(function() activePartTweens[part]:Cancel() end)
                activePartTweens[part] = nil
            end
            clearSurfaceAppearance(part)
            part.Color = currentColorFn(entry.xN)
        end
    end
end
-- FLOW
PATTERN_COUNT = 6
PATTERN_DURATION = 5
PATTERN_TRANSITION = 1.0
prevPatternIdx = 1
curPatternIdx = 1
patternTimer = 0
patternBlend = 1
flowParts = {}
FLOW_UPDATE_EVERY = 2
flowFrame = 0
FLOW_QUANT = 127
function rebuildFlowCache()
    flowParts = {}
    for i = 1, #liveCache do
        local e = liveCache[i]
        local p = e.part
        if p and p.Parent then
            clearSurfaceAppearance(p)
            flowParts[#flowParts + 1] = {
                part = p, v1 = e.xN, v2 = 1 - e.xN, v3 = e.yN, v4 = 1 - e.yN, v5 = e.radN, v6 = e.sqN,
                lr = -1, lg = -1, lb = -1,
            }
        end
    end
    flowDirty = false
end
function pickNewPattern()
    prevPatternIdx = curPatternIdx
    local newIdx
    repeat newIdx = math.random(1, PATTERN_COUNT) until newIdx ~= curPatternIdx
    curPatternIdx = newIdx
    patternBlend = 0
end
function patternVal(entry, idx)
    if idx == 1 then return entry.v1
    elseif idx == 2 then return entry.v2
    elseif idx == 3 then return entry.v3
    elseif idx == 4 then return entry.v4
    elseif idx == 5 then return entry.v5
    else return entry.v6 end
end
RunService.Heartbeat:Connect(function(dt)
    if not livePainting then return end
    liveTime = liveTime + dt
    patternTimer = patternTimer + dt
    if patternTimer >= PATTERN_DURATION then
        patternTimer = 0
        pickNewPattern()
    end
    if patternBlend < 1 then patternBlend = math.min(patternBlend + dt / PATTERN_TRANSITION, 1) end
    flowFrame = flowFrame + 1
    if flowFrame % FLOW_UPDATE_EVERY ~= 0 then return end
    if flowDirty then rebuildFlowCache() end
    local st = patternBlend * patternBlend * (3 - 2 * patternBlend)
    local blending = (st < 1) and (prevPatternIdx ~= curPatternIdx)
    local cBase = (flowBaseMode == "white") and Color3.new(1, 1, 1) or getBlackColor()
    local cTarget = getRedColor()
    local br, bg, bb = cBase.R, cBase.G, cBase.B
    local dr, dg, db = cTarget.R - br, cTarget.G - bg, cTarget.B - bb
    local timeOffset = liveTime * LIVE_SPEED
    local twoPi = math.pi * 2
    for i = 1, #flowParts do
        local entry = flowParts[i]
        local part = entry.part
        if part and part.Parent then
            local baseT
            if blending then
                local a = patternVal(entry, prevPatternIdx)
                local b = patternVal(entry, curPatternIdx)
                baseT = a + (b - a) * st
            else
                baseT = patternVal(entry, curPatternIdx)
            end
            local phase = (baseT - timeOffset) % 1
            if phase < 0 then phase = phase + 1 end
            local s = math.sin(phase * twoPi) * 0.5 + 0.5
            local blend = s * s * (3 - 2 * s)
            local nr = br + dr * blend
            local ng = bg + dg * blend
            local nb = bb + db * blend
            local qr = math.floor(nr * FLOW_QUANT + 0.5)
            local qg = math.floor(ng * FLOW_QUANT + 0.5)
            local qb = math.floor(nb * FLOW_QUANT + 0.5)
            if qr ~= entry.lr or qg ~= entry.lg or qb ~= entry.lb then
                entry.lr, entry.lg, entry.lb = qr, qg, qb
                part.Color = Color3.new(qr / FLOW_QUANT, qg / FLOW_QUANT, qb / FLOW_QUANT)
            end
        end
    end
end)
-- FUN COLORS
FUN_MODE = nil
FUN_TIME = 0
funRandomState = {}
FUN_NAMES = {
    rainbow = "Rainbow", disco = "Disco", strobe = "Strobe", pulse = "Pulse",
    ocean = "Ocean", fire = "Fire", ice = "Ice", gradient = "Gradient",
    target = "Target", checker = "Checker", neon = "Neon", matrix = "Matrix",
    candy = "Candy", sunset = "Sunset", marble = "Marble",
}
function setFunMode(mode)
    FUN_MODE = mode
    FUN_TIME = 0
    funRandomState = {}
    if mode then
        livePainting = false
        currentColorFn = nil
        flowDot.Visible = false
        for part, tw in pairs(activePartTweens) do pcall(function() tw:Cancel() end) end
        activePartTweens = {}
        ACTIVE_MODE = "fun"
        rescanAll()
        rebuildLiveCache()
        for _, entry in ipairs(liveCache) do
            if entry.part and entry.part.Parent then clearSurfaceAppearance(entry.part) end
        end
    else
        if ACTIVE_MODE == "fun" then ACTIVE_MODE = "off" end
    end
    funStatus.Text = "Mode: " .. (mode and FUN_NAMES[mode] or "off")
    updateAutoStatus()
end
function funColorFor(mode, entry, part)
    if mode == "rainbow" then
        local hue = (FUN_TIME * 0.3 + entry.xN + entry.yN * 0.3) % 1
        return Color3.fromHSV(hue, 1, 1)
    elseif mode == "disco" then
        local st = funRandomState[part]
        if not st or (FUN_TIME - st.t) > 0.25 then
            funRandomState[part] = { t = FUN_TIME, c = Color3.fromHSV(math.random(), 1, 1) }
        end
        return funRandomState[part].c
    elseif mode == "strobe" then
        local flip = math.floor(FUN_TIME * 10) % 2
        return (flip == 0) and Color3.new(1, 1, 1) or Color3.new(0, 0, 0)
    elseif mode == "pulse" then
        local s = math.sin(FUN_TIME * 4) * 0.5 + 0.5
        return Color3.new(0.2 + s * 0.8, 0, 0)
    elseif mode == "ocean" then
        local phase = (entry.xN + FUN_TIME * 0.4) % 1
        local s = math.sin(phase * math.pi * 2) * 0.5 + 0.5
        return Color3.new(0.05 + s * 0.2, 0.3 + s * 0.5, 0.6 + s * 0.4)
    elseif mode == "fire" then
        local base = 1 - entry.yN
        local t = math.clamp(base + math.random() * 0.3, 0, 1)
        return Color3.new(0.9 + t * 0.1, 0.15 + t * 0.6, t * 0.15)
    elseif mode == "ice" then
        local d = entry.radN
        local pulse = math.sin(FUN_TIME * 2 + d * 6) * 0.05
        return Color3.new(math.clamp(0.85 + d * 0.15 + pulse, 0, 1), math.clamp(0.9 + d * 0.1 + pulse, 0, 1), 1)
    elseif mode == "gradient" then
        return Color3.fromHSV((entry.xN * 0.7 + entry.yN * 0.3) % 1, 0.9, 1)
    elseif mode == "target" then
        return (math.floor(entry.radN * 6) % 2 == 0) and Color3.fromRGB(220, 40, 40) or Color3.fromRGB(240, 240, 240)
    elseif mode == "checker" then
        local cx = math.floor(entry.xN * 5)
        local cy = math.floor(entry.yN * 5)
        return ((cx + cy) % 2 == 0) and Color3.fromRGB(20, 20, 25) or Color3.fromRGB(240, 240, 245)
    elseif mode == "neon" then
        local flip = math.floor(FUN_TIME * 6) % 2
        local hue = ((flip == 0 and 0.85 or 0.5) + entry.xN * 0.1) % 1
        return Color3.fromHSV(hue, 1, 1)
    elseif mode == "matrix" then
        local col = math.floor(entry.xN * 8)
        local row = (FUN_TIME * 1.5 + col * 0.3) % 1
        local dist = math.abs(entry.yN - row)
        if dist < 0.08 then return Color3.fromRGB(180, 255, 180)
        elseif dist < 0.25 then return Color3.fromRGB(30, 200, 60)
        else return Color3.fromRGB(5, 25, 10) end
    elseif mode == "candy" then
        local phase = (entry.xN * 4 + FUN_TIME * 0.8) % 1
        local stripe = math.floor(phase * 4) % 2
        return (stripe == 0) and Color3.fromRGB(255, 180, 210) or Color3.fromRGB(255, 255, 255)
    elseif mode == "sunset" then
        local t = (entry.yN + math.sin(FUN_TIME * 0.3) * 0.1) % 1
        return Color3.new(1, 0.4 + t * 0.3, 0.2 + t * 0.5)
    elseif mode == "marble" then
        local noise = (math.sin(entry.xN * 20 + FUN_TIME * 0.5) + math.cos(entry.yN * 15 - FUN_TIME * 0.3)) * 0.25
        local v = math.clamp(0.3 + noise + entry.radN * 0.2, 0, 1)
        return Color3.new(v * 0.9, v * 0.9, v)
    end
    return Color3.new(1, 0, 1)
end
RunService.Heartbeat:Connect(function(dt)
    if not FUN_MODE then return end
    FUN_TIME = FUN_TIME + dt
    for i = 1, #liveCache do
        local entry = liveCache[i]
        local part = entry.part
        if part and part.Parent then
            part.Color = funColorFor(FUN_MODE, entry, part)
        end
    end
end)
for name, btn in pairs(FUN_BUTTONS) do
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if FUN_MODE == name then setFunMode(nil) else setFunMode(name) end
        end
    end)
end
funStop.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        setFunMode(nil)
    end
end)
-- CLEANUP
task.spawn(function()
    while true do
        task.wait(2)
        local toRemove = {}
        for pallet, _ in pairs(myPallets) do
            if not pallet or not pallet.Parent then table.insert(toRemove, pallet) end
        end
        for _, p in ipairs(toRemove) do myPallets[p] = nil end
        if #toRemove > 0 then updateAutoStatus() end
    end
end)
-- MODE BUTTONS
applyBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if FUN_MODE then setFunMode(nil) end
        if ACTIVE_MODE == "color" then
            ACTIVE_MODE = "off" currentColorFn = nil livePainting = false flowDot.Visible = false
            updateAutoStatus()
        else
            ACTIVE_MODE = "color" livePainting = false flowDot.Visible = false
            currentColorFn = function(t) return getActiveColor() end
            rescanAll() rebuildLiveCache() repaintAllMine() updateAutoStatus()
        end
    end
end)
flowBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if FUN_MODE then setFunMode(nil) end
        if ACTIVE_MODE == "flow" then
            ACTIVE_MODE = "off" livePainting = false currentColorFn = nil flowDot.Visible = false
            updateAutoStatus()
        else
            for part, tw in pairs(activePartTweens) do pcall(function() tw:Cancel() end) end
            activePartTweens = {}
            ACTIVE_MODE = "flow" currentColorFn = nil
            rescanAll() rebuildLiveCache()
            liveTime = 0 patternTimer = 0
            curPatternIdx = math.random(1, PATTERN_COUNT)
            prevPatternIdx = curPatternIdx
            patternBlend = 1 flowDirty = true flowFrame = 0
            livePainting = true flowDot.Visible = true
            updateAutoStatus()
        end
    end
end)
-- FOV
DEFAULT_FOV = 70
fovLocked = false
targetFov = DEFAULT_FOV
function applyFov(value)
    value = math.clamp(value, FOV_MIN, FOV_MAX)
    fov = math.floor(value + 0.5)
    targetFov = fov
    fovValue.Text = fov .. "°"
    if camera then pcall(function() camera.FieldOfView = fov end) end
end
function updateFovSliderUI()
    local alpha = (fov - FOV_MIN) / (FOV_MAX - FOV_MIN)
    fovSliderFill.Size = UDim2.new(alpha, 0, 1, 0)
    fovSliderHandle.Position = UDim2.new(alpha, 0, 0.5, 0)
    fovValue.Text = fov .. "°"
end
RunService.RenderStepped:Connect(function()
    if not fovLocked then return end
    if camera and math.abs(camera.FieldOfView - targetFov) > 0.1 then
        pcall(function() camera.FieldOfView = targetFov end)
    end
end)
fovDragging = false
function setFovFromX(x)
    local rel = (x - fovSliderBg.AbsolutePosition.X) / fovSliderBg.AbsoluteSize.X
    rel = math.clamp(rel, 0, 1)
    applyFov(FOV_MIN + rel * (FOV_MAX - FOV_MIN))
    updateFovSliderUI()
    fovLocked = true
end
fovSliderButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fovDragging = true setFovFromX(input.Position.X)
    end
end)
fovSliderButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fovDragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if fovDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setFovFromX(input.Position.X)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fovDragging = false
    end
end)
fovResetBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fovLocked = false fov = DEFAULT_FOV targetFov = DEFAULT_FOV
        if camera then pcall(function() camera.FieldOfView = DEFAULT_FOV end) end
        updateFovSliderUI()
    end
end)
-- CPS + CLICKER
CPS_MIN, CPS_MAX = 5, 100
cps = 20
clicking = false
windowFocused = true
function updateCPSUI()
    local alpha = (cps - CPS_MIN) / (CPS_MAX - CPS_MIN)
    sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
    sliderHandle.Position = UDim2.new(alpha, 0, 0.5, 0)
    cpsValue.Text = cps .. " CPS"
end
updateCPSUI()
dragging = false
function setFromX(x)
    local rel = (x - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X
    rel = math.clamp(rel, 0, 1)
    cps = math.floor(CPS_MIN + rel * (CPS_MAX - CPS_MIN) + 0.5)
    updateCPSUI()
    if clicking then
        statusText.Text = "Active — " .. cps .. " CPS · " .. tostring(clickStats.via)
    end
end
sliderButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true setFromX(input.Position.X)
    end
end)
sliderButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setFromX(input.Position.X)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
function clickerLoop()
    while clicking do
        sendClick()
        if clickStats.sent % 10 == 0 and statusText then
            statusText.Text = "Active — " .. cps .. " CPS · " .. clickStats.via .. " (" .. clickStats.sent .. ")"
            statusText.TextColor3 = windowFocused and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(255, 200, 120)
        end
        task.wait(1 / cps)
    end
end
local toggleTween, knobTween
function renderToggleState()
    if toggleTween then toggleTween:Cancel() end
    if knobTween then knobTween:Cancel() end
    if clicking then
        toggleTween = TweenService:Create(toggle, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(245, 245, 245) })
        knobTween = TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { ImageTransparency = 0 })
        pcall(function() toggleStroke.Color = Color3.fromRGB(96, 178, 132) end)
        statusText.Text = "Active — " .. cps .. " CPS · " .. tostring(clickStats.via)
        statusText.TextColor3 = windowFocused and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(255, 200, 120)
        statusDot.BackgroundColor3 = windowFocused and Color3.fromRGB(80, 230, 130) or Color3.fromRGB(255, 190, 90)
        if windowFocused then startPulse() else stopPulse() end
    else
        toggleTween = TweenService:Create(toggle, TweenInfo.new(0.18), { BackgroundColor3 = Color3.fromRGB(20, 29, 52) })
        knobTween = TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { ImageTransparency = 1 })
        pcall(function() toggleStroke.Color = Color3.fromRGB(40, 44, 52) end)
        statusText.Text = "Disabled"
        statusText.TextColor3 = Color3.fromRGB(140, 162, 190)
        statusDot.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        stopPulse()
    end
    toggleTween:Play()
    knobTween:Play()
end
toggleDebounce = false
function tryToggle()
    if toggleDebounce then return end
    toggleDebounce = true
    clicking = not clicking
    if clicking then task.spawn(clickerLoop) end
    renderToggleState()
    task.delay(0.15, function() toggleDebounce = false end)
end
function bindClick(btn)
    btn.MouseButton1Click:Connect(function() tryToggle() end)
end
bindClick(toggleButton)
bindClick(labelHitbox)
UserInputService.WindowFocused:Connect(function()
    windowFocused = true
    if clicking then renderToggleState() end
end)
UserInputService.WindowFocusReleased:Connect(function()
    windowFocused = false
    if clicking then renderToggleState() end
end)
task.spawn(function()
    while true do task.wait(0.5) pcall(updateAutoStatus) end
end)
-- TAB KEY
tabHeld = false
UserInputService.InputBegan:Connect(function(input, gpe)
    if input.KeyCode == Enum.KeyCode.Tab and not tabHeld then
        tabHeld = true
        main.Visible = not main.Visible
        if main.Visible then
            if cursorToMenu then cursorToMenu() end
        else
            pcall(function() UserInputService.MouseIconEnabled = true end)
        end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Tab then tabHeld = false end
end)
task.spawn(function()
    while true do
        task.wait(0.5)
        if main.Visible then
            pcall(function()
                UserInputService.MouseIconEnabled = true
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
            end)
        end
    end
end)
-- V KEY
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.V and spectatingPlayer then
        spectateMode = (spectateMode == "third") and "first" or "third"
        justSwitchedMode = true
        updateViewModeBtn()
    end
end)
-- THIRD PERSON (кнопка 3)
thirdPersonEnabled = false
function setThirdPerson(v)
    thirdPersonEnabled = v
    if v then
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = 12
        player.CameraMaxZoomDistance = 128
        print("[FTAP] Camera -> Third Person ON")
    else
        player.CameraMode = Enum.CameraMode.LockFirstPerson
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 0.5
        print("[FTAP] Camera -> First Person OFF")
    end
end
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Three then
        setThirdPerson(not thirdPersonEnabled)
    end
end)
-- ========================================================
-- EXTRAS PAGE
-- ========================================================
function setupJokesPage()
    -- (заголовок Extras даёт groupbox-хром страницы)
    local function makeBindBtn(parent, x, y, w, h, name)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Position = UDim2.new(x, 0, y, 0)
        b.Size = UDim2.new(w, 0, 0, h)
        b.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
        b.BorderSizePixel = 0
        b.Text = "Bind: none"
        b.TextColor3 = Color3.fromRGB(178, 198, 220)
        b.Font = Enum.Font.Code
        b.TextSize = 10
        b.TextWrapped = true
        b.AutoButtonColor = false
        b.AutoLocalize = false
        b.Parent = parent
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local s = Instance.new("UIStroke")
        s.Color = Color3.fromRGB(40, 44, 52)
        s.Thickness = 1
        s.Parent = b
        return b, s
    end
    -- FLY
    local flyBtn = Instance.new("TextButton")
    flyBtn.Name = "FlyBtn"
    flyBtn.Position = UDim2.new(0, 7, 0, 44)
    flyBtn.Size = UDim2.new(0.7, -10, 0, 30)
    flyBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    flyBtn.BorderSizePixel = 0
    flyBtn.Text = "Fly: OFF"
    flyBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    flyBtn.Font = Enum.Font.Code
    flyBtn.TextSize = 12
    flyBtn.AutoButtonColor = false
    flyBtn.AutoLocalize = false
    flyBtn.Parent = pageJokes
    Instance.new("UICorner", flyBtn).CornerRadius = UDim.new(0, 6)
    local flyBtnStroke = Instance.new("UIStroke")
    flyBtnStroke.Color = Color3.fromRGB(40, 44, 52)
    flyBtnStroke.Thickness = 1
    flyBtnStroke.Parent = flyBtn
    local flyBindBtn, flyBindStroke = makeBindBtn(pageJokes, 0.72, 44, 0.28, 30, "FlyBindBtn")
    local flySpeedLabel = Instance.new("TextLabel")
    flySpeedLabel.Position = UDim2.new(0, 7, 0, 82)
    flySpeedLabel.Size = UDim2.new(0, 100, 0, 12)
    flySpeedLabel.BackgroundTransparency = 1
    flySpeedLabel.Font = Enum.Font.Code
    flySpeedLabel.TextSize = 12
    flySpeedLabel.Text = "Speed"
    flySpeedLabel.TextColor3 = Color3.fromRGB(140, 162, 190)
    flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
    flySpeedLabel.AutoLocalize = false
    flySpeedLabel.Parent = pageJokes
    local flySpeedValue = Instance.new("TextLabel")
    flySpeedValue.AnchorPoint = Vector2.new(1, 0)
    flySpeedValue.Position = UDim2.new(1, -7, 0, 82)
    flySpeedValue.Size = UDim2.new(0, 80, 0, 12)
    flySpeedValue.BackgroundTransparency = 1
    flySpeedValue.Font = Enum.Font.Code
    flySpeedValue.TextSize = 12
    flySpeedValue.Text = "50"
    flySpeedValue.TextColor3 = Color3.fromRGB(255, 220, 120)
    flySpeedValue.TextXAlignment = Enum.TextXAlignment.Right
    flySpeedValue.AutoLocalize = false
    flySpeedValue.Parent = pageJokes
    local flySliderBg = Instance.new("Frame")
    flySliderBg.Position = UDim2.new(0, 7, 0, 98)
    flySliderBg.Size = UDim2.new(1, -14, 0, 15)
    flySliderBg.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    flySliderBg.BorderSizePixel = 0
    flySliderBg.Parent = pageJokes
    Instance.new("UICorner", flySliderBg).CornerRadius = UDim.new(0, 3)
    local flySliderStroke = Instance.new("UIStroke")
    flySliderStroke.Color = Color3.fromRGB(40, 44, 52)
    flySliderStroke.Thickness = 1
    flySliderStroke.Parent = flySliderBg
    local flySliderFill = Instance.new("Frame")
    flySliderFill.Size = UDim2.new(0.045, 0, 1, 0)
    flySliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
    flySliderFill.BorderSizePixel = 0
    flySliderFill.ZIndex = 2
    flySliderFill.Parent = flySliderBg
    Instance.new("UICorner", flySliderFill).CornerRadius = UDim.new(0, 3)
    local flySliderHandle = Instance.new("Frame")
    flySliderHandle.AnchorPoint = Vector2.new(0.5, 0.5)
    flySliderHandle.Position = UDim2.new(0.045, 0, 0.5, 0)
    flySliderHandle.Size = UDim2.new(0, 12, 0, 12)
    flySliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    flySliderHandle.BorderSizePixel = 0
    flySliderHandle.ZIndex = 4
    flySliderHandle.Parent = flySliderBg
    Instance.new("UICorner", flySliderHandle).CornerRadius = UDim.new(1, 0)
    local flySliderButton = Instance.new("TextButton")
    flySliderButton.Size = UDim2.new(1, 0, 3, 0)
    flySliderButton.Position = UDim2.new(0, 0, 0.5, -1.5)
    flySliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
    flySliderButton.BackgroundTransparency = 1
    flySliderButton.Text = ""
    flySliderButton.AutoButtonColor = false
    flySliderButton.ZIndex = 5
    flySliderButton.Parent = flySliderBg
    -- INVIS
    local invisBtn = Instance.new("TextButton")
    invisBtn.Name = "InvisBtn"
    invisBtn.Position = UDim2.new(0, 7, 0, 235)
    invisBtn.Size = UDim2.new(1, -14, 0, 30)
    invisBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    invisBtn.BorderSizePixel = 0
    invisBtn.Text = "Invisible: OFF"
    invisBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    invisBtn.Font = Enum.Font.Code
    invisBtn.TextSize = 12
    invisBtn.AutoButtonColor = false
    invisBtn.AutoLocalize = false
    invisBtn.Parent = pageJokes
    Instance.new("UICorner", invisBtn).CornerRadius = UDim.new(0, 6)
    local invisBtnStroke = Instance.new("UIStroke")
    invisBtnStroke.Color = Color3.fromRGB(40, 44, 52)
    invisBtnStroke.Thickness = 1
    invisBtnStroke.Parent = invisBtn
    -- NOCLIP
    local noclipBtn = Instance.new("TextButton")
    noclipBtn.Name = "NoclipBtn"
    noclipBtn.Position = UDim2.new(0, 7, 0, 273)
    noclipBtn.Size = UDim2.new(0.7, -10, 0, 30)
    noclipBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    noclipBtn.BorderSizePixel = 0
    noclipBtn.Text = "Noclip: OFF"
    noclipBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    noclipBtn.Font = Enum.Font.Code
    noclipBtn.TextSize = 12
    noclipBtn.TextWrapped = true
    noclipBtn.AutoButtonColor = false
    noclipBtn.AutoLocalize = false
    noclipBtn.Parent = pageJokes
    Instance.new("UICorner", noclipBtn).CornerRadius = UDim.new(0, 6)
    local noclipBtnStroke = Instance.new("UIStroke")
    noclipBtnStroke.Color = Color3.fromRGB(40, 44, 52)
    noclipBtnStroke.Thickness = 1
    noclipBtnStroke.Parent = noclipBtn
    local noclipBindBtn, noclipBindStroke = makeBindBtn(pageJokes, 0.72, 273, 0.28, 30, "NoclipBindBtn")
    -- ANTIWATER
    local antiWaterBtn = Instance.new("TextButton")
    antiWaterBtn.Name = "AntiWaterBtn"
    antiWaterBtn.Position = UDim2.new(0, 7, 0, 82)
    antiWaterBtn.Size = UDim2.new(0.7, -10, 0, 30)
    antiWaterBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    antiWaterBtn.BorderSizePixel = 0
    antiWaterBtn.Text = "AntiWater: OFF"
    antiWaterBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    antiWaterBtn.Font = Enum.Font.Code
    antiWaterBtn.TextSize = 12
    antiWaterBtn.TextWrapped = true
    antiWaterBtn.AutoButtonColor = false
    antiWaterBtn.AutoLocalize = false
    antiWaterBtn.Parent = pageProtect
    Instance.new("UICorner", antiWaterBtn).CornerRadius = UDim.new(0, 6)
    local antiWaterStroke = Instance.new("UIStroke")
    antiWaterStroke.Color = Color3.fromRGB(40, 44, 52)
    antiWaterStroke.Thickness = 1
    antiWaterStroke.Parent = antiWaterBtn
    local antiWaterBindBtn, antiWaterBindStroke = makeBindBtn(pageProtect, 0.72, 82, 0.28, 30, "AntiWaterBindBtn")
    -- ANTI-GRAB
    local antiGrabBtn = Instance.new("TextButton")
    antiGrabBtn.Name = "AntiGrabBtn"
    antiGrabBtn.Position = UDim2.new(0, 7, 0, 44)
    antiGrabBtn.Size = UDim2.new(0.7, -10, 0, 30)
    antiGrabBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    antiGrabBtn.BorderSizePixel = 0
    antiGrabBtn.Text = "AntiGrab: OFF"
    antiGrabBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    antiGrabBtn.Font = Enum.Font.Code
    antiGrabBtn.TextSize = 12
    antiGrabBtn.TextWrapped = true
    antiGrabBtn.AutoButtonColor = false
    antiGrabBtn.AutoLocalize = false
    antiGrabBtn.Parent = pageProtect
    Instance.new("UICorner", antiGrabBtn).CornerRadius = UDim.new(0, 6)
    local antiGrabStroke = Instance.new("UIStroke")
    antiGrabStroke.Color = Color3.fromRGB(40, 44, 52)
    antiGrabStroke.Thickness = 1
    antiGrabStroke.Parent = antiGrabBtn
    local antiGrabBindBtn, antiGrabBindStroke = makeBindBtn(pageProtect, 0.72, 44, 0.28, 30, "AntiGrabBindBtn")
    -- Значения антиватера без слайдеров: 0.10 s и 200 studs (зафиксированы)
    local fallTimeThreshold = 0.1
    local groundScanDist = 200
    -- TELEPORT BUTTONS
    local TELEPORT_MIN, TELEPORT_MAX = 10, 1000
    local teleportRadius = 1000 -- дефолт = максимум (как просили: 1000)
    local teleportBtn = Instance.new("TextButton")
    teleportBtn.Name = "TeleportBtn"
    teleportBtn.Position = UDim2.new(0, 7, 0, 363)
    teleportBtn.Size = UDim2.new(0.7, -10, 0, 30)
    teleportBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    teleportBtn.BorderSizePixel = 0
    teleportBtn.Font = Enum.Font.Code
    teleportBtn.TextSize = 12
    teleportBtn.Text = "Teleport to cursor"
    teleportBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    teleportBtn.TextWrapped = true
    teleportBtn.AutoButtonColor = false
    teleportBtn.AutoLocalize = false
    teleportBtn.Parent = pageJokes
    Instance.new("UICorner", teleportBtn).CornerRadius = UDim.new(0, 6)
    local teleportStroke = Instance.new("UIStroke")
    teleportStroke.Color = Color3.fromRGB(40, 44, 52)
    teleportStroke.Thickness = 1
    teleportStroke.Parent = teleportBtn
    local teleportBindBtn, teleportBindStroke = makeBindBtn(pageJokes, 0.72, 363, 0.28, 30, "TeleportBindBtn")
    local radiusLabel = Instance.new("TextLabel")
    radiusLabel.Position = UDim2.new(0, 7, 0, 401)
    radiusLabel.Size = UDim2.new(0, 80, 0, 12)
    radiusLabel.BackgroundTransparency = 1
    radiusLabel.Font = Enum.Font.Code
    radiusLabel.TextSize = 12
    radiusLabel.Text = "Radius"
    radiusLabel.TextColor3 = Color3.fromRGB(140, 162, 190)
    radiusLabel.TextXAlignment = Enum.TextXAlignment.Left
    radiusLabel.AutoLocalize = false
    radiusLabel.Parent = pageJokes
    local radiusValue = Instance.new("TextLabel")
    radiusValue.AnchorPoint = Vector2.new(1, 0)
    radiusValue.Position = UDim2.new(1, -7, 0, 401)
    radiusValue.Size = UDim2.new(0, 80, 0, 12)
    radiusValue.BackgroundTransparency = 1
    radiusValue.Font = Enum.Font.Code
    radiusValue.TextSize = 12
    radiusValue.Text = tostring(teleportRadius)
    radiusValue.TextColor3 = Color3.fromRGB(120, 220, 255)
    radiusValue.TextXAlignment = Enum.TextXAlignment.Right
    radiusValue.AutoLocalize = false
    radiusValue.Parent = pageJokes
    local radiusSliderBg = Instance.new("Frame")
    radiusSliderBg.Position = UDim2.new(0, 7, 0, 417)
    radiusSliderBg.Size = UDim2.new(1, -14, 0, 15)
    radiusSliderBg.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    radiusSliderBg.BorderSizePixel = 0
    radiusSliderBg.Parent = pageJokes
    Instance.new("UICorner", radiusSliderBg).CornerRadius = UDim.new(0, 3)
    local radiusSliderStroke = Instance.new("UIStroke")
    radiusSliderStroke.Color = Color3.fromRGB(40, 44, 52)
    radiusSliderStroke.Thickness = 1
    radiusSliderStroke.Parent = radiusSliderBg
    local radiusSliderFill = Instance.new("Frame")
    radiusSliderFill.Size = UDim2.new((teleportRadius - TELEPORT_MIN) / (TELEPORT_MAX - TELEPORT_MIN), 0, 1, 0)
    radiusSliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
    radiusSliderFill.BorderSizePixel = 0
    radiusSliderFill.ZIndex = 2
    radiusSliderFill.Parent = radiusSliderBg
    Instance.new("UICorner", radiusSliderFill).CornerRadius = UDim.new(0, 3)
    local radiusSliderHandle = Instance.new("Frame")
    radiusSliderHandle.AnchorPoint = Vector2.new(0.5, 0.5)
    radiusSliderHandle.Position = UDim2.new((teleportRadius - TELEPORT_MIN) / (TELEPORT_MAX - TELEPORT_MIN), 0, 0.5, 0)
    radiusSliderHandle.Size = UDim2.new(0, 12, 0, 12)
    radiusSliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    radiusSliderHandle.BorderSizePixel = 0
    radiusSliderHandle.ZIndex = 4
    radiusSliderHandle.Parent = radiusSliderBg
    Instance.new("UICorner", radiusSliderHandle).CornerRadius = UDim.new(1, 0)
    local radiusSliderButton = Instance.new("TextButton")
    radiusSliderButton.Size = UDim2.new(1, 0, 3, 0)
    radiusSliderButton.Position = UDim2.new(0, 0, 0.5, -1.5)
    radiusSliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
    radiusSliderButton.BackgroundTransparency = 1
    radiusSliderButton.Text = ""
    radiusSliderButton.AutoButtonColor = false
    radiusSliderButton.ZIndex = 5
    radiusSliderButton.Parent = radiusSliderBg
    local teleportHint = Instance.new("TextLabel")
    teleportHint.Position = UDim2.new(0, 7, 0, 440)
    teleportHint.Size = UDim2.new(1, -14, 0, 12)
    teleportHint.BackgroundTransparency = 1
    teleportHint.Font = Enum.Font.Code
    teleportHint.TextSize = 10
    teleportHint.Text = "Aim at surface, press key"
    teleportHint.TextColor3 = Color3.fromRGB(150, 168, 194)
    teleportHint.TextXAlignment = Enum.TextXAlignment.Left
    teleportHint.AutoLocalize = false
    teleportHint.Parent = pageJokes
    local radiusDragging = false
    local function setRadiusFromX(x)
        local rel = (x - radiusSliderBg.AbsolutePosition.X) / radiusSliderBg.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        teleportRadius = math.floor(TELEPORT_MIN + rel * (TELEPORT_MAX - TELEPORT_MIN) + 0.5)
        local alpha = (teleportRadius - TELEPORT_MIN) / (TELEPORT_MAX - TELEPORT_MIN)
        radiusSliderFill.Size = UDim2.new(alpha, 0, 1, 0)
        radiusSliderHandle.Position = UDim2.new(alpha, 0, 0.5, 0)
        radiusValue.Text = tostring(teleportRadius)
    end
    radiusSliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            radiusDragging = true
            setRadiusFromX(input.Position.X)
        end
    end)
    radiusSliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            radiusDragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if radiusDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setRadiusFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            radiusDragging = false
        end
    end)
    -- ============ STATE ============
    flyEnabled = false
    flyKey = nil
    flyBV, flyBG = nil, nil
    noclipEnabled = false
    noclipKey = nil
    noclipConnection = nil
    noclipOriginalCollide = {}
    antiWaterEnabled = false
    antiWaterKey = nil
    antiGrabEnabled = false
    antiGrabKey = nil
    antiLagEnabled = false
    antiLagKey = nil
    gucciEnabled = false
    gucciKey = nil
    -- ============ FLY ============
    local FLY_MIN, FLY_MAX = 5, 1000
    flySpeed = 50
    local function destroyFlyObjects()
        if flyBV then flyBV:Destroy() flyBV = nil end
        if flyBG then flyBG:Destroy() flyBG = nil end
    end
    local function startFly()
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        destroyFlyObjects()
        flyBV = Instance.new("BodyVelocity")
        flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        flyBV.Velocity = Vector3.zero
        flyBV.P = 1250
        flyBV.Parent = hrp
        flyBG = Instance.new("BodyGyro")
        flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
        flyBG.P = 10000
        flyBG.D = 200
        flyBG.CFrame = hrp.CFrame
        flyBG.Parent = hrp
        hum.PlatformStand = true
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
    end
    local function stopFly()
        destroyFlyObjects()
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.PlatformStand = false
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end
    end
    local function setFlyEnabled(v)
        flyEnabled = v
        if v then
            startFly()
            flyBtn.Text = "Fly: ON"
            flyBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            flyBtnStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            stopFly()
            flyBtn.Text = "Fly: OFF"
            flyBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            flyBtnStroke.Color = Color3.fromRGB(40, 44, 52)
        end
    end
    flyBtn.MouseButton1Click:Connect(function() setFlyEnabled(not flyEnabled) end)
    local flyDragging = false
    local function setFlySpeedFromX(x)
        local rel = (x - flySliderBg.AbsolutePosition.X) / flySliderBg.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        flySpeed = math.floor(FLY_MIN + rel * (FLY_MAX - FLY_MIN) + 0.5)
        local alpha = (flySpeed - FLY_MIN) / (FLY_MAX - FLY_MIN)
        flySliderFill.Size = UDim2.new(alpha, 0, 1, 0)
        flySliderHandle.Position = UDim2.new(alpha, 0, 0.5, 0)
        flySpeedValue.Text = tostring(flySpeed)
    end
    flySliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flyDragging = true
            setFlySpeedFromX(input.Position.X)
        end
    end)
    flySliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flyDragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if flyDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFlySpeedFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flyDragging = false
        end
    end)
    -- ============ WALK SPEED / JUMP POWER ============
    local defaultWalk = 16
    local defaultJump = 50
    local defaultUseJP = false
    pcall(function()
        local c = player.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h then
            defaultWalk = h.WalkSpeed
            defaultJump = h.JumpPower
            defaultUseJP = h.UseJumpPower
        end
    end)
    local walkEnabled = false
    local jumpEnabled = false
    local WALK_MIN, WALK_MAX = 16, 1000
    local walkSpeedVal = 16
    local walkBtn = Instance.new("TextButton")
    walkBtn.Name = "WalkBtn"
    walkBtn.Position = UDim2.new(0, 7, 0, 121)
    walkBtn.Size = UDim2.new(0.7, -10, 0, 30)
    walkBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    walkBtn.BorderSizePixel = 0
    walkBtn.Text = "Walk: OFF"
    walkBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    walkBtn.Font = Enum.Font.Code
    walkBtn.TextSize = 12
    walkBtn.TextWrapped = true
    walkBtn.AutoButtonColor = false
    walkBtn.AutoLocalize = false
    walkBtn.Parent = pageJokes
    Instance.new("UICorner", walkBtn).CornerRadius = UDim.new(0, 6)
    local walkBtnStroke = Instance.new("UIStroke")
    walkBtnStroke.Color = Color3.fromRGB(40, 44, 52)
    walkBtnStroke.Thickness = 1
    walkBtnStroke.Parent = walkBtn
    local walkValue = Instance.new("TextLabel")
    walkValue.Position = UDim2.new(0.72, 0, 0, 121)
    walkValue.Size = UDim2.new(0.28, 0, 0, 30)
    walkValue.BackgroundTransparency = 1
    walkValue.Font = Enum.Font.Code
    walkValue.TextSize = 12
    walkValue.Text = tostring(walkSpeedVal)
    walkValue.TextColor3 = Color3.fromRGB(150, 240, 150)
    walkValue.TextXAlignment = Enum.TextXAlignment.Right
    walkValue.AutoLocalize = false
    walkValue.Parent = pageJokes
    local walkSliderBg = Instance.new("Frame")
    walkSliderBg.Position = UDim2.new(0, 7, 0, 155)
    walkSliderBg.Size = UDim2.new(1, -14, 0, 15)
    walkSliderBg.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    walkSliderBg.BorderSizePixel = 0
    walkSliderBg.Parent = pageJokes
    Instance.new("UICorner", walkSliderBg).CornerRadius = UDim.new(0, 3)
    local walkSliderStroke = Instance.new("UIStroke")
    walkSliderStroke.Color = Color3.fromRGB(40, 44, 52)
    walkSliderStroke.Thickness = 1
    walkSliderStroke.Parent = walkSliderBg
    local walkSliderFill = Instance.new("Frame")
    walkSliderFill.Size = UDim2.new(0, 0, 1, 0)
    walkSliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
    walkSliderFill.BorderSizePixel = 0
    walkSliderFill.ZIndex = 2
    walkSliderFill.Parent = walkSliderBg
    Instance.new("UICorner", walkSliderFill).CornerRadius = UDim.new(0, 3)
    local walkSliderHandle = Instance.new("Frame")
    walkSliderHandle.AnchorPoint = Vector2.new(0.5, 0.5)
    walkSliderHandle.Position = UDim2.new(0, 0, 0.5, 0)
    walkSliderHandle.Size = UDim2.new(0, 12, 0, 12)
    walkSliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    walkSliderHandle.BorderSizePixel = 0
    walkSliderHandle.ZIndex = 4
    walkSliderHandle.Parent = walkSliderBg
    Instance.new("UICorner", walkSliderHandle).CornerRadius = UDim.new(1, 0)
    local walkSliderButton = Instance.new("TextButton")
    walkSliderButton.Size = UDim2.new(1, 0, 3, 0)
    walkSliderButton.Position = UDim2.new(0, 0, 0.5, -1.5)
    walkSliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
    walkSliderButton.BackgroundTransparency = 1
    walkSliderButton.Text = ""
    walkSliderButton.AutoButtonColor = false
    walkSliderButton.ZIndex = 5
    walkSliderButton.Parent = walkSliderBg
    local walkDragging = false
    local function setWalkFromX(x)
        local rel = (x - walkSliderBg.AbsolutePosition.X) / walkSliderBg.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        walkSpeedVal = math.floor(WALK_MIN + rel * (WALK_MAX - WALK_MIN) + 0.5)
        local alpha = (walkSpeedVal - WALK_MIN) / (WALK_MAX - WALK_MIN)
        walkSliderFill.Size = UDim2.new(alpha, 0, 1, 0)
        walkSliderHandle.Position = UDim2.new(alpha, 0, 0.5, 0)
        walkValue.Text = tostring(walkSpeedVal)
        if walkEnabled then
            pcall(function()
                local c = player.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h then h.WalkSpeed = walkSpeedVal end
            end)
        end
    end
    walkSliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            walkDragging = true
            setWalkFromX(input.Position.X)
        end
    end)
    walkSliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            walkDragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if walkDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setWalkFromX(input.Position.X)
        end
    end)
    local function setWalkEnabled(v)
        walkEnabled = v
        if v then
            walkBtn.Text = "Walk: ON"
            walkBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            walkBtnStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            walkBtn.Text = "Walk: OFF"
            walkBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            walkBtnStroke.Color = Color3.fromRGB(40, 44, 52)
        end
        pcall(function()
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not h then return end
            if v then
                h.WalkSpeed = walkSpeedVal
            elseif h.WalkSpeed == walkSpeedVal then
                h.WalkSpeed = defaultWalk
            end
        end)
    end
    walkBtn.MouseButton1Click:Connect(function() setWalkEnabled(not walkEnabled) end)
    -- JUMP POWER
    local JUMP_MIN, JUMP_MAX = 50, 1000
    local jumpPowerVal = 50
    local jumpBtn = Instance.new("TextButton")
    jumpBtn.Name = "JumpBtn"
    jumpBtn.Position = UDim2.new(0, 7, 0, 178)
    jumpBtn.Size = UDim2.new(0.7, -10, 0, 30)
    jumpBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    jumpBtn.BorderSizePixel = 0
    jumpBtn.Text = "Jump: OFF"
    jumpBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    jumpBtn.Font = Enum.Font.Code
    jumpBtn.TextSize = 12
    jumpBtn.TextWrapped = true
    jumpBtn.AutoButtonColor = false
    jumpBtn.AutoLocalize = false
    jumpBtn.Parent = pageJokes
    Instance.new("UICorner", jumpBtn).CornerRadius = UDim.new(0, 6)
    local jumpBtnStroke = Instance.new("UIStroke")
    jumpBtnStroke.Color = Color3.fromRGB(40, 44, 52)
    jumpBtnStroke.Thickness = 1
    jumpBtnStroke.Parent = jumpBtn
    local jumpValue = Instance.new("TextLabel")
    jumpValue.Position = UDim2.new(0.72, 0, 0, 178)
    jumpValue.Size = UDim2.new(0.28, 0, 0, 30)
    jumpValue.BackgroundTransparency = 1
    jumpValue.Font = Enum.Font.Code
    jumpValue.TextSize = 12
    jumpValue.Text = tostring(jumpPowerVal)
    jumpValue.TextColor3 = Color3.fromRGB(255, 170, 120)
    jumpValue.TextXAlignment = Enum.TextXAlignment.Right
    jumpValue.AutoLocalize = false
    jumpValue.Parent = pageJokes
    local jumpSliderBg = Instance.new("Frame")
    jumpSliderBg.Position = UDim2.new(0, 7, 0, 212)
    jumpSliderBg.Size = UDim2.new(1, -14, 0, 15)
    jumpSliderBg.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    jumpSliderBg.BorderSizePixel = 0
    jumpSliderBg.Parent = pageJokes
    Instance.new("UICorner", jumpSliderBg).CornerRadius = UDim.new(0, 3)
    local jumpSliderStroke = Instance.new("UIStroke")
    jumpSliderStroke.Color = Color3.fromRGB(40, 44, 52)
    jumpSliderStroke.Thickness = 1
    jumpSliderStroke.Parent = jumpSliderBg
    local jumpSliderFill = Instance.new("Frame")
    jumpSliderFill.Size = UDim2.new(0, 0, 1, 0)
    jumpSliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
    jumpSliderFill.BorderSizePixel = 0
    jumpSliderFill.ZIndex = 2
    jumpSliderFill.Parent = jumpSliderBg
    Instance.new("UICorner", jumpSliderFill).CornerRadius = UDim.new(0, 3)
    local jumpSliderHandle = Instance.new("Frame")
    jumpSliderHandle.AnchorPoint = Vector2.new(0.5, 0.5)
    jumpSliderHandle.Position = UDim2.new(0, 0, 0.5, 0)
    jumpSliderHandle.Size = UDim2.new(0, 12, 0, 12)
    jumpSliderHandle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    jumpSliderHandle.BorderSizePixel = 0
    jumpSliderHandle.ZIndex = 4
    jumpSliderHandle.Parent = jumpSliderBg
    Instance.new("UICorner", jumpSliderHandle).CornerRadius = UDim.new(1, 0)
    local jumpSliderButton = Instance.new("TextButton")
    jumpSliderButton.Size = UDim2.new(1, 0, 3, 0)
    jumpSliderButton.Position = UDim2.new(0, 0, 0.5, -1.5)
    jumpSliderButton.BackgroundColor3 = Color3.new(1, 1, 1)
    jumpSliderButton.BackgroundTransparency = 1
    jumpSliderButton.Text = ""
    jumpSliderButton.AutoButtonColor = false
    jumpSliderButton.ZIndex = 5
    jumpSliderButton.Parent = jumpSliderBg
    local jumpDragging = false
    local function setJumpFromX(x)
        local rel = (x - jumpSliderBg.AbsolutePosition.X) / jumpSliderBg.AbsoluteSize.X
        rel = math.clamp(rel, 0, 1)
        jumpPowerVal = math.floor(JUMP_MIN + rel * (JUMP_MAX - JUMP_MIN) + 0.5)
        local alpha = (jumpPowerVal - JUMP_MIN) / (JUMP_MAX - JUMP_MIN)
        jumpSliderFill.Size = UDim2.new(alpha, 0, 1, 0)
        jumpSliderHandle.Position = UDim2.new(alpha, 0, 0.5, 0)
        jumpValue.Text = tostring(jumpPowerVal)
        if jumpEnabled then
            pcall(function()
                local c = player.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h then
                    h.UseJumpPower = true
                    h.JumpPower = jumpPowerVal
                end
            end)
        end
    end
    jumpSliderButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            jumpDragging = true
            setJumpFromX(input.Position.X)
        end
    end)
    jumpSliderButton.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            jumpDragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if jumpDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setJumpFromX(input.Position.X)
        end
    end)
    local function setJumpEnabled(v)
        jumpEnabled = v
        if v then
            jumpBtn.Text = "Jump: ON"
            jumpBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            jumpBtnStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            jumpBtn.Text = "Jump: OFF"
            jumpBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            jumpBtnStroke.Color = Color3.fromRGB(40, 44, 52)
        end
        pcall(function()
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not h then return end
            if v then
                h.UseJumpPower = true
                h.JumpPower = jumpPowerVal
            elseif h.UseJumpPower and h.JumpPower == jumpPowerVal then
                h.UseJumpPower = defaultUseJP
                h.JumpPower = defaultJump
            end
        end)
    end
    jumpBtn.MouseButton1Click:Connect(function() setJumpEnabled(not jumpEnabled) end)
    -- переживают респаун: применяем только если значение меняли
    player.CharacterAdded:Connect(function()
        task.wait(0.15)
        pcall(function()
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not h then return end
            if walkEnabled then
                h.WalkSpeed = walkSpeedVal
            end
            if jumpEnabled then
                h.UseJumpPower = true
                h.JumpPower = jumpPowerVal
            end
        end)
    end)
    RunService.RenderStepped:Connect(function()
        if not flyEnabled or not flyBV or not flyBG then return end
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local moveDir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 1, 0) end
        if moveDir.Magnitude > 0 then moveDir = moveDir.Unit end
        flyBV.Velocity = moveDir * flySpeed
        flyBG.CFrame = CFrame.new(hrp.Position) * (cam.CFrame - cam.CFrame.Position)
    end)
    player.CharacterAdded:Connect(function()
        flyBV = nil
        flyBG = nil
        if flyEnabled then
            task.wait(1)
            startFly()
        end
    end)
    player.CharacterRemoving:Connect(function()
        flyBV = nil
        flyBG = nil
    end)
    -- ============ INVIS ============
    invisibleEnabled = false
    savedTransparency = {}
    savedHumanoidProps = {}
    local function setHumanoidProps(hum, state)
        if not hum then return end
        if state then
            savedHumanoidProps = {
                NameDisplayDistance = hum.NameDisplayDistance,
                HealthDisplayDistance = hum.HealthDisplayDistance,
                DisplayDistanceType = hum.DisplayDistanceType,
            }
            pcall(function() hum.NameDisplayDistance = 0 end)
            pcall(function() hum.HealthDisplayDistance = 0 end)
            pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end)
        else
            if savedHumanoidProps.NameDisplayDistance ~= nil then
                pcall(function() hum.NameDisplayDistance = savedHumanoidProps.NameDisplayDistance end)
                pcall(function() hum.HealthDisplayDistance = savedHumanoidProps.HealthDisplayDistance end)
                pcall(function() hum.DisplayDistanceType = savedHumanoidProps.DisplayDistanceType end)
            else
                pcall(function() hum.NameDisplayDistance = 100 end)
                pcall(function() hum.HealthDisplayDistance = 100 end)
                pcall(function() hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer end)
            end
        end
    end
    local function applyInvisibleToDescendants(char, state)
        if not char then return end
        for _, d in ipairs(char:GetDescendants()) do
            if d:IsA("BasePart") then
                if state then
                    if savedTransparency[d] == nil then savedTransparency[d] = d.Transparency end
                    d.Transparency = 1
                    pcall(function() d.LocalTransparencyModifier = 1 end)
                else
                    if savedTransparency[d] ~= nil then
                        d.Transparency = savedTransparency[d]
                        savedTransparency[d] = nil
                    else
                        d.Transparency = 0
                    end
                    pcall(function() d.LocalTransparencyModifier = 0 end)
                end
            elseif d:IsA("Decal") or d:IsA("Texture") then
                if state then
                    if savedTransparency[d] == nil then savedTransparency[d] = d.Transparency end
                    d.Transparency = 1
                else
                    if savedTransparency[d] ~= nil then
                        d.Transparency = savedTransparency[d]
                        savedTransparency[d] = nil
                    else
                        d.Transparency = 0
                    end
                end
            end
        end
        pcall(setHumanoidProps, char:FindFirstChildOfClass("Humanoid"), state)
    end
    local function setInvisible(v)
        invisibleEnabled = v
        savedTransparency = {}
        savedHumanoidProps = {}
        pcall(applyInvisibleToDescendants, player.Character, v)
        if v then
            invisBtn.Text = "Invisible: ON"
            invisBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            invisBtnStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            invisBtn.Text = "Invisible: OFF"
            invisBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            invisBtnStroke.Color = Color3.fromRGB(40, 44, 52)
        end
    end
    invisBtn.MouseButton1Click:Connect(function() setInvisible(not invisibleEnabled) end)
    player.CharacterAdded:Connect(function(char)
        savedTransparency = {}
        savedHumanoidProps = {}
        if invisibleEnabled then
            task.wait(0.6)
            pcall(applyInvisibleToDescendants, char, true)
        end
        char.DescendantAdded:Connect(function(d)
            if invisibleEnabled and (d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture")) then
                task.wait(0.1)
                if invisibleEnabled and d and d.Parent then
                    savedTransparency[d] = d.Transparency
                    d.Transparency = 1
                    if d:IsA("BasePart") then
                        pcall(function() d.LocalTransparencyModifier = 1 end)
                    end
                end
            end
        end)
    end)
    -- ============ NOCLIP ============
    local function restoreNoclipCollide()
        local char = player.Character
        if char then
            for part, orig in pairs(noclipOriginalCollide) do
                if part and part.Parent then
                    pcall(function() part.CanCollide = orig end)
                end
            end
        end
        noclipOriginalCollide = {}
    end
    local function setNoclip(v)
        noclipEnabled = v
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        if v then
            noclipOriginalCollide = {}
            noclipConnection = RunService.Stepped:Connect(function()
                local char = player.Character
                if not char then return end
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("BasePart") then
                        if noclipOriginalCollide[d] == nil then
                            noclipOriginalCollide[d] = d.CanCollide
                        end
                        if d.CanCollide then
                            pcall(function() d.CanCollide = false end)
                        end
                    end
                end
            end)
            noclipBtn.Text = "Noclip: ON"
            noclipBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            noclipBtnStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            local char = player.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local hum = char:FindFirstChildOfClass("Humanoid")
                restoreNoclipCollide()
                if hrp then
                    pcall(function()
                        hrp.AssemblyLinearVelocity  = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                    end)
                    pcall(function()
                        hrp.Velocity    = Vector3.zero
                        hrp.RotVelocity = Vector3.zero
                    end)
                end
                if hum then
                    pcall(function() hum.PlatformStand = false end)
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end
                task.defer(function()
                    if hrp and hrp.Parent then
                        pcall(function()
                            hrp.AssemblyLinearVelocity  = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                        end)
                    end
                end)
            end
            noclipBtn.Text = "Noclip: OFF"
            noclipBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            noclipBtnStroke.Color = Color3.fromRGB(40, 44, 52)
        end
    end
    noclipBtn.MouseButton1Click:Connect(function() setNoclip(not noclipEnabled) end)
    player.CharacterAdded:Connect(function(char)
        if noclipEnabled then
            task.wait(0.5)
            noclipOriginalCollide = {}
            setNoclip(false)
            setNoclip(true)
        end
    end)
    -- ==========================================
    -- SMOOTH PARABOLIC TELEPORT (AntiWater)
    -- ==========================================
    activeTeleport = nil
    local function cancelActiveTeleport()
        if not activeTeleport then return end
        local t = activeTeleport
        activeTeleport = nil
        t.cancelled = true
        if t.conn then pcall(function() t.conn:Disconnect() end) end
        if t.hrp and t.hrp.Parent then
            pcall(function() t.hrp.Anchored = t.wasAnchored end)
        end
        if t.hum and t.hum.Parent then
            pcall(function() t.hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            pcall(function() t.hum.PlatformStand = false end)
        end
    end
    local function smoothTeleport(hrp, hum, targetPos, opts)
        if not hrp or not targetPos then return false end
        opts = opts or {}
        cancelActiveTeleport()
        pcall(function()
            hrp.AssemblyLinearVelocity  = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        pcall(function()
            hrp.Velocity    = Vector3.zero
            hrp.RotVelocity = Vector3.zero
        end)
        local startPos = hrp.Position
        local startCF  = hrp.CFrame
        local lookDir  = startCF.LookVector
        local endCF    = CFrame.new(targetPos, targetPos + lookDir)
        local dist = (targetPos - startPos).Magnitude
        if dist < 0.5 then return false end
        local duration = opts.duration or math.clamp(dist / 120, 0.18, 0.9)
        local arcHeight = opts.arcHeight or math.clamp(dist * 0.18, 3, 30)
        local wasAnchored = hrp.Anchored
        hrp.Anchored = true
        local state = {
            cancelled   = false,
            conn        = nil,
            hrp         = hrp,
            hum         = hum,
            wasAnchored = wasAnchored,
            t0          = tick(),
        }
        activeTeleport = state
        if hum and hum.Parent then
            pcall(function() hum.PlatformStand = true end)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
        end
        local function finish()
            if state.cancelled then return end
            state.cancelled = true
            if state.conn then pcall(function() state.conn:Disconnect() end) end
            if hrp and hrp.Parent then
                hrp.Anchored = wasAnchored
                hrp.CFrame = endCF
            end
            if hum and hum.Parent then
                pcall(function() hum.PlatformStand = false end)
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
            if activeTeleport == state then
                activeTeleport = nil
            end
        end
        local function step()
            if state.cancelled then return end
            if not hrp or not hrp.Parent then
                state.cancelled = true
                if activeTeleport == state then activeTeleport = nil end
                return
            end
            local raw = (tick() - state.t0) / duration
            if raw >= 1 then
                finish()
                return
            end
            local et = 1 - (1 - raw) * (1 - raw) * (1 - raw)
            local basePos = startPos:Lerp(targetPos, et)
            local hump = 4 * arcHeight * raw * (1 - raw)
            local newPos = basePos + Vector3.new(0, hump, 0)
            local rotCF = startCF:Lerp(endCF, et)
            hrp.CFrame = CFrame.new(newPos, newPos + rotCF.LookVector)
        end
        state.conn = RunService.Heartbeat:Connect(step)
        return true
    end
    -- ==========================================
    -- SMOOTH STRAIGHT TELEPORT
    -- ==========================================
    activeStraightTeleport = nil
    local function cancelActiveStraightTeleport()
        if not activeStraightTeleport then return end
        local t = activeStraightTeleport
        activeStraightTeleport = nil
        t.cancelled = true
        if t.conn then pcall(function() t.conn:Disconnect() end) end
        if t.hrp and t.hrp.Parent then
            pcall(function() t.hrp.Anchored = t.wasAnchored end)
        end
        if t.hum and t.hum.Parent then
            pcall(function() t.hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            pcall(function() t.hum.PlatformStand = false end)
        end
    end
    local function smoothTeleportStraight(hrp, hum, targetPos, opts)
        if not hrp or not targetPos then return false end
        opts = opts or {}
        cancelActiveStraightTeleport()
        pcall(function()
            hrp.AssemblyLinearVelocity  = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end)
        pcall(function()
            hrp.Velocity    = Vector3.zero
            hrp.RotVelocity = Vector3.zero
        end)
        local startPos = hrp.Position
        local startCF  = hrp.CFrame
        local lookDir  = startCF.LookVector
        local endCF    = CFrame.new(targetPos, targetPos + lookDir)
        local dist = (targetPos - startPos).Magnitude
        if dist < 0.5 then return false end
        local duration = opts.duration or math.clamp(dist / 260, 0.08, 0.45)
        local wasAnchored = hrp.Anchored
        hrp.Anchored = true
        local state = {
            cancelled   = false,
            conn        = nil,
            hrp         = hrp,
            hum         = hum,
            wasAnchored = wasAnchored,
            t0          = tick(),
        }
        activeStraightTeleport = state
        if hum and hum.Parent then
            pcall(function() hum.PlatformStand = true end)
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
        end
        local function finish()
            if state.cancelled then return end
            state.cancelled = true
            if state.conn then pcall(function() state.conn:Disconnect() end) end
            if hrp and hrp.Parent then
                hrp.CFrame = endCF
                pcall(function()
                    hrp.AssemblyLinearVelocity  = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end)
                pcall(function()
                    hrp.Velocity    = Vector3.zero
                    hrp.RotVelocity = Vector3.zero
                end)
                hrp.Anchored = wasAnchored
            end
            if hum and hum.Parent then
                pcall(function() hum.PlatformStand = false end)
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Landed) end)
                task.delay(0.05, function()
                    if not hrp or not hrp.Parent or not hum or not hum.Parent then return end
                    pcall(function()
                        hrp.AssemblyLinearVelocity  = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                    end)
                    pcall(function()
                        hrp.Velocity    = Vector3.zero
                        hrp.RotVelocity = Vector3.zero
                    end)
                    pcall(function() hum.PlatformStand = false end)
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end)
            end
            if activeStraightTeleport == state then
                activeStraightTeleport = nil
            end
        end
        local function step()
            if state.cancelled then return end
            if not hrp or not hrp.Parent then
                state.cancelled = true
                if activeStraightTeleport == state then activeStraightTeleport = nil end
                return
            end
            local raw = (tick() - state.t0) / duration
            if raw >= 1 then
                finish()
                return
            end
            local et = raw * raw * (3 - 2 * raw)
            local newPos = startPos:Lerp(targetPos, et)
            local rotCF = startCF:Lerp(endCF, et)
            hrp.CFrame = CFrame.new(newPos, newPos + rotCF.LookVector)
        end
        state.conn = RunService.Heartbeat:Connect(step)
        return true
    end
    -- ==========================================
    -- ANTIWATER
    -- ==========================================
    lastSafeData = nil
    lastTeleport = 0
    lastTrigger = "—"
    fallTimer = 0
    rescueCount = 0
    rescueWindowStart = 0
    local KILL_WORDS = {
        "kill", "damage", "death", "dead", "hurt", "hurtpart",
        "lava", "acid", "poison", "toxic", "poisonhurt",
        "fire", "burn", "flame",
        "water", "swamp", "sea", "ocean", "river", "lake", "pool", "circlewater",
        "fluid", "liquid", "aqua", "h2o", "swim",
        "trap", "void", "danger", "hazard",
    }
    local killPartsCache = {}
    local lastKillCacheRefresh = 0
    local function isKillPart(part)
        if not part then return false end
        local n = part.Name:lower()
        for _, w in ipairs(KILL_WORDS) do
            if n:find(w, 1, true) then return true end
        end
        local p = part.Parent
        for i = 1, 2 do
            if not p then break end
            local pn = p.Name:lower()
            for _, w in ipairs(KILL_WORDS) do
                if pn:find(w, 1, true) then return true end
            end
            p = p.Parent
        end
        return false
    end
    local function rebuildKillCache()
        killPartsCache = {}
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local params = OverlapParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char}
        local parts = workspace:GetPartBoundsInRadius(hrp.Position, 80, params)
        for _, p in ipairs(parts) do
            if isKillPart(p) then
                table.insert(killPartsCache, p)
            end
        end
        lastKillCacheRefresh = tick()
    end
    local function probeDown(pos, distance)
        local char = player.Character
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = char and {char} or {}
        params.IgnoreWater = false
        local ray = workspace:Raycast(pos, Vector3.new(0, -distance, 0), params)
        if not ray then return false, nil, false end
        local mat = ray.Material
        local isWater = (mat == Enum.Material.Water)
        local isKill  = isKillPart(ray.Instance)
        local noCollide = ray.Instance:IsA("BasePart") and ray.Instance.CanCollide == false
        local isSolid = (not isWater) and (not isKill) and (not noCollide)
        return isSolid, ray, isWater
    end
    local function findSolidGroundBelow(pos, maxDistance)
        local origin = pos
        local remaining = maxDistance
        for _ = 1, 8 do
            if remaining <= 0 then break end
            local isSolid, ray = probeDown(origin, remaining)
            if not ray then return nil end
            if isSolid then return ray.Position end
            local dist = (ray.Position - origin).Magnitude
            if dist < 0.1 then break end
            remaining = remaining - dist - 0.5
            origin = ray.Position - Vector3.new(0, 0.5, 0)
        end
        return nil
    end
    local function hasGround(pos, distance)
        return findSolidGroundBelow(pos + Vector3.new(0, 2, 0), distance) ~= nil
    end
    local function isInWater(hrp, hum)
        if not hrp then return false end
        if hum then
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Swimming then return true end
        end
        local ok, region = pcall(function()
            return Region3.new(
                hrp.Position - Vector3.new(2, 2, 2),
                hrp.Position + Vector3.new(2, 2, 2)
            )
        end)
        if ok and region then
            local ok2, mat = pcall(function()
                return workspace.Terrain:ReadVoxels(region, 4)
            end)
            if ok2 and mat then
                for x = 1, mat.Size.X do
                    for y = 1, mat.Size.Y do
                        for z = 1, mat.Size.Z do
                            if mat[x][y][z] == Enum.Material.Water then
                                return true
                            end
                        end
                    end
                end
            end
        end
        return false
    end
    local function findShoreNear(pos, maxRadius)
        local char = player.Character
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = char and {char} or {}
        params.IgnoreWater = false
        local step = 15
        local r = step
        while r <= maxRadius do
            for i = 1, 8 do
                local a = (i - 1) * math.pi / 4
                local dir = Vector3.new(math.cos(a), 0, math.sin(a))
                local probePos = pos + dir * r
                local ray = workspace:Raycast(
                    probePos + Vector3.new(0, 40, 0),
                    Vector3.new(0, -100, 0),
                    params
                )
                if ray and ray.Instance then
                    local mat = ray.Material
                    local isWater = (mat == Enum.Material.Water)
                    local isKill = isKillPart(ray.Instance)
                    local noCollide = ray.Instance:IsA("BasePart") and ray.Instance.CanCollide == false
                    if not isWater and not isKill and not noCollide then
                        return ray.Position + Vector3.new(0, 3, 0), r
                    end
                end
            end
            r = r + step
        end
        return nil
    end
    local function trySaveSafe(hrp, hum)
        if not hrp or not hum then return end
        if hum.Health <= 0 then return end
        if hum.FloorMaterial == Enum.Material.Air then return end
        local vel = hrp.AssemblyLinearVelocity
        if math.abs(vel.Y) > 3 then return end
        local isSolid, ray = probeDown(hrp.Position, 6)
        if not isSolid or not ray then return end
        if ray.Material == Enum.Material.Water then return end
        lastSafeData = {
            hrpPos = hrp.Position,
            groundPos = ray.Position,
            time = tick(),
        }
    end
    local function doRescue(reason)
        if tick() - lastTeleport < 0.35 then return end
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        if tick() - rescueWindowStart > 5 then
            rescueCount = 0
            rescueWindowStart = tick()
        end
        rescueCount = rescueCount + 1
        lastTeleport = tick()
        lastTrigger = tostring(reason)
        fallTimer = 0
        local groundPos = findSolidGroundBelow(hrp.Position + Vector3.new(0, 2, 0), 400)
        if groundPos then
            smoothTeleport(hrp, hum, groundPos + Vector3.new(0, 4, 0), {
                duration = 0.08,
                arcHeight = 1.5,
            })
            warn(string.format("[AntiWater] Rescue (%s) -> ground below me", tostring(reason)))
            return
        end
        if lastSafeData and (tick() - lastSafeData.time) < 5.0 then
            if hasGround(lastSafeData.groundPos, 6) then
                smoothTeleport(hrp, hum, lastSafeData.groundPos + Vector3.new(0, 4, 0), {
                    duration = 0.10,
                    arcHeight = 2,
                })
                warn(string.format("[AntiWater] Rescue (%s) -> safe point", tostring(reason)))
                return
            end
        end
        local searchFrom = (lastSafeData and lastSafeData.groundPos) or hrp.Position
        local shorePos, shoreR = findShoreNear(searchFrom, 200)
        if shorePos then
            smoothTeleport(hrp, hum, shorePos, {
                duration = 0.12,
                arcHeight = 2.5,
            })
            warn(string.format("[AntiWater] Rescue (%s) -> shore (r=%.0f)", tostring(reason), shoreR or 0))
            rescueCount = 0
            return
        end
        warn(string.format("[AntiWater] Rescue (%s) - no safe point found", tostring(reason)))
    end
    local function isOnVehicle(hum, hrp)
        if hum.Sit then return true end
        if hum.SeatPart then return true end
        return false
    end
    RunService.Heartbeat:Connect(function(dt)
        if not antiWaterEnabled then return end
        if followPlayer then fallTimer = 0 return end
        pcall(function()
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end
        if flyEnabled then fallTimer = 0 return end
        if isOnVehicle(hum, hrp) then fallTimer = 0 return end
        if tick() - lastKillCacheRefresh > 10 then
            rebuildKillCache()
        end
        local vel = hrp.AssemblyLinearVelocity
        if isInWater(hrp, hum) then
            doRescue("in_water")
            return
        end
        if vel.Y < -10 then
            for _, p in ipairs(killPartsCache) do
                if p and p.Parent then
                    local dy = hrp.Position.Y - p.Position.Y
                    if dy > 3 and dy < 40 then
                        local dx = p.Position.X - hrp.Position.X
                        local dz = p.Position.Z - hrp.Position.Z
                        if dx*dx + dz*dz < 900 then
                            doRescue("kill_below")
                            return
                        end
                    end
                end
            end
        end
        local groundBelow = hasGround(hrp.Position, groundScanDist)
        if vel.Y < -50 and not groundBelow then
            fallTimer = fallTimer + dt
            if fallTimer >= fallTimeThreshold then
                doRescue("void_fall")
                return
            end
        else
            fallTimer = 0
        end
        if lastSafeData and (lastSafeData.groundPos.Y - hrp.Position.Y) > 60 and not groundBelow then
            doRescue("below_safe")
        end
        end)
    end)
    RunService.Heartbeat:Connect(function()
        if not antiWaterEnabled then return end
        if followPlayer then return end
        pcall(function()
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hrp and hum and hum.Health > 0 then
            trySaveSafe(hrp, hum)
        end
        end)
    end)
    local function setAntiWaterEnabled(v)
        antiWaterEnabled = v
        if v then
            antiWaterBtn.Text = "AntiWater: ON"
            antiWaterBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            antiWaterStroke.Color = Color3.fromRGB(120, 240, 160)
            lastSafeData = nil
            fallTimer = 0
            rescueCount = 0
            rescueWindowStart = tick()
            lastTrigger = "—"
            rebuildKillCache()
        else
            antiWaterBtn.Text = "AntiWater: OFF"
            antiWaterBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            antiWaterStroke.Color = Color3.fromRGB(40, 44, 52)
            fallTimer = 0
        end
    end
    antiWaterBtn.MouseButton1Click:Connect(function()
        setAntiWaterEnabled(not antiWaterEnabled)
    end)
    -- ============ ANTI-GRAB ============
    -- Разрывает чужие хватки/сварки, не даёт держать персонажа
    local lastGrabScan = 0
    local isHeldValue = nil      -- LocalPlayer.IsHeld — флаг удержания самой игры
    local struggleEvent = nil    -- ReplicatedStorage.CharacterEvents.Struggle
    local ragdollEvent = nil     -- ReplicatedStorage.CharacterEvents.RagdollRemote (Gucci)
    local heldConn = nil
    local startHeldEscape = function() end  -- реализация ниже (нужна setAntiGrabEnabled)
    local function grabConstraintEnds(d)
        if d:IsA("JointInstance") then
            return d.Part0, d.Part1
        elseif d:IsA("Constraint") then
            local a0 = d.Attachment0
            local a1 = d.Attachment1
            return a0 and a0.Parent, a1 and a1.Parent
        end
        return nil, nil
    end
    local function isForeignGrab(d, char)
        if d:IsA("BodyMover") then
            -- BodyPosition / BodyVelocity / BodyGyro и пр. — это НЕ Constraint,
            -- старые песочницы держат жертв ими. Свои (от Fly) не трогаем.
            if d == flyBV or d == flyBG then return false end
            return d.Parent ~= nil and d.Parent:IsDescendantOf(char)
        end
        local a, b = grabConstraintEnds(d)
        if not a or not b then return false end
        local inA = a:IsDescendantOf(char)
        local inB = b:IsDescendantOf(char)
        if inA == inB then return false end
        local foreign = inA and b or a
        local model = foreign:FindFirstAncestorOfClass("Model")
        if model and model:FindFirstChildOfClass("Humanoid") then return true end
        -- Чужой инструмент = хватка. СВОЙ инструмент (игрушка в руке) — не трогаем:
        -- иначе антиграб разбирал сварку рука-игрушка и игрушка падала.
        local tool = foreign:FindFirstAncestorOfClass("Tool")
        if tool then
            return not tool:IsDescendantOf(char)
        end
        -- Имена: самой сварки, её родителя (GrabPart!), чужой части и её родителя.
        -- Игра держит через workspace.GrabParts.GrabPart.WeldConstraint —
        -- имя сварки ничем не выдаётся, а вот имя части содержит "grab".
        local names = { d.Name, foreign.Name }
        if d.Parent then names[#names + 1] = d.Parent.Name end
        if foreign.Parent then names[#names + 1] = foreign.Parent.Name end
        for _, nm in ipairs(names) do
            local n = tostring(nm):lower()
            if n:find("grab", 1, true) or n:find("carry", 1, true)
                or n:find("hold", 1, true) or n:find("pick", 1, true) then
                return true
            end
        end
        return false
    end
    -- Раньше здесь на каждый вызов создавался OverlapParams и у КАЖДОЙ
    -- попавшей в радиус части перебирались все потомки. Пока нас держали,
    -- это крутилось ~33 раза в секунду и давало рывок на секунду.
    -- Теперь: параметры кэшируются, радиус меньше, смотрим только саму часть,
    -- её прямых детей и детей её родителя (сварки/констрейнты живут там).
    local AG_PARAMS = nil
    local AG_SEEN = {}
    local function scanOne(d, char)
        if not d then return 0 end
        local cls = d.ClassName
        if (cls == "WeldConstraint" or cls == "Weld" or cls == "ManualWeld" or cls == "Motor6D"
            or cls == "AlignPosition" or cls == "AlignOrientation" or cls == "HingeConstraint"
            or cls == "RopeConstraint" or cls == "BodyVelocity" or cls == "BodyPosition"
            or cls == "BodyGyro" or cls == "BodyForce" or cls == "LinearVelocity") then
            if isForeignGrab(d, char) then
                local ok = pcall(function() d:Destroy() end)
                if ok then return 1 end
            end
        end
        return 0
    end
    local function breakForeignGrabs(char, hrp)
        local destroyed = 0
        for _, d in ipairs(char:GetDescendants()) do
            destroyed = destroyed + scanOne(d, char)
        end
        if not AG_PARAMS then
            AG_PARAMS = OverlapParams.new()
            AG_PARAMS.FilterType = Enum.RaycastFilterType.Exclude
        end
        AG_PARAMS.FilterDescendantsInstances = { char }
        local ok, nearParts = pcall(function()
            return workspace:GetPartBoundsInRadius(hrp.Position, 18, AG_PARAMS)
        end)
        if not ok or not nearParts then return destroyed end
        for k in next, AG_SEEN do AG_SEEN[k] = nil end
        for _, p in ipairs(nearParts) do
            destroyed = destroyed + scanOne(p, char)
            for _, d in ipairs(p:GetChildren()) do
                destroyed = destroyed + scanOne(d, char)
            end
            local par = p.Parent
            if par and not AG_SEEN[par] then
                AG_SEEN[par] = true
                for _, d in ipairs(par:GetChildren()) do
                    destroyed = destroyed + scanOne(d, char)
                end
            end
        end
        return destroyed
    end
    local function setAntiGrabEnabled(v)
        antiGrabEnabled = v
        if v then
            if isHeldValue and isHeldValue.Value then startHeldEscape() end
            antiGrabBtn.Text = "AntiGrab: ON"
            antiGrabBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            antiGrabStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            antiGrabBtn.Text = "AntiGrab: OFF"
            antiGrabBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            antiGrabStroke.Color = Color3.fromRGB(40, 44, 52)
        end
    end
    antiGrabBtn.MouseButton1Click:Connect(function()
        setAntiGrabEnabled(not antiGrabEnabled)
    end)
    local lastWideScan = 0
    local lastGrabWarn = 0
    local function otherPlayerNear(pos, radius)
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local oh = p.Character:FindFirstChild("HumanoidRootPart")
                if oh and (oh.Position - pos).Magnitude <= radius then return true end
            end
        end
        return false
    end
    -- ===== сетевой владелец: не чаще 3 раз/с и только если владелец не мы =====
    -- SetNetworkOwner — блокирующий вызов (синхронизация с сервером). Раньше он
    -- дёргался каждый кадр, пока нас держали, и клиент подвисал ~на секунду.
    AG_LAST_SNO = 0
    local function takeOwnership(hrp)
        if not hrp or not hrp.Parent then return end
        local now = tick()
        if now - (AG_LAST_SNO or 0) < 0.33 then return end
        AG_LAST_SNO = now
        pcall(function()
            local owner = nil
            local ok = pcall(function() owner = hrp:GetNetworkOwner() end)
            if ok and owner == player then return end
            hrp:SetNetworkOwner(player)
        end)
    end
    AG_TAKE = takeOwnership

    -- ===== Побег из хватки: обнуляем HeldTimer + спам Struggle (механика самой игры) =====
    -- Портировано из рабочего антиграба: пока IsHeld=true, игра тащит персонажа,
    -- мы же забираем управление Torso и заставляем сервер отпустить.
    startHeldEscape = function()
        if heldConn then return end
        local char = player.Character
        local torso = char and (char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart"))
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not torso or not hum then return end
        local position = torso.Position
        local lv = (torso.CFrame and torso.CFrame.LookVector) or Vector3.new(0, 0, 1)
        local unit = Vector3.new(lv.X, 0, lv.Z)
        if unit.Magnitude < 0.01 then unit = Vector3.new(0, 0, 1) else unit = unit.Unit end
        local nextStruggle = 0
        local nextGag = 0
        pcall(function() hum.RequiresNeck = false end)
        if DEBUG then print("[AntiGrab] escape loop started (IsHeld)") end
        heldConn = RunService.RenderStepped:Connect(function(dt)
            if not antiGrabEnabled or not isHeldValue or not isHeldValue.Value then
                if heldConn then heldConn:Disconnect() heldConn = nil end
                -- Уборка при ОТПУСКЕ — только если реально есть «остаток».
                -- Раньше здесь был безусловный GettingUp: он прерывал нашу
                -- же хватку, когда IsHeld мигал во время захвата цели
                -- («не могу брать людей во время гуччи»).
                pcall(function()
                    local cc = player.Character
                    local hh = cc and cc:FindFirstChildOfClass("Humanoid")
                    local rr = cc and cc:FindFirstChild("HumanoidRootPart")
                    if hh and hh.Parent then
                        local gs = hh:GetState()
                        local bad = hh.Sit or hh.PlatformStand
                            or gs == Enum.HumanoidStateType.Physics
                            or gs == Enum.HumanoidStateType.FallingDown
                            or gs == Enum.HumanoidStateType.PlatformStanding
                        if hh.Sit then hh.Sit = false end
                        pcall(function() hh.PlatformStand = false end)
                        pcall(function() hh.RequiresNeck = true end)
                        if bad then
                            pcall(function() hh:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                        end
                    end
                    local rag = hh and hh:FindFirstChild("Ragdolled")
                    if rr and rr.Parent and ragdollEvent and rag and rag.Value == true then
                        pcall(function() ragdollEvent:FireServer(rr, 0) end)
                    end
                end)
                if DEBUG then print("[AntiGrab] escape loop stopped") end
                return
            end
            local c = player.Character
            local t = c and (c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart"))
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not t or not h then return end
            local now = tick()
            -- Сервер проверяет HeldTimer: обнуляем его и дёргаем Struggle (~30 раз/с)
            if now >= nextStruggle then
                nextStruggle = now + 0.05
                pcall(function()
                    local ht = player:FindFirstChild("HeldTimer")
                    if ht then ht.Value = 0 end
                end)
                pcall(function()
                    if struggleEvent then struggleEvent:FireServer(player) end
                end)
            end
            -- Пока держат — не даём утащить: держим свою позицию и идём сами
            local handsOff = flyEnabled or activeTeleport or activeStraightTeleport
            if not handsOff then
                pcall(function() h.Sit = false end)
                pcall(function()
                    t.AssemblyLinearVelocity = Vector3.zero
                    t.AssemblyAngularVelocity = Vector3.zero
                end)
                pcall(function()
                    t.Velocity = Vector3.zero
                    t.RotVelocity = Vector3.zero
                end)
                local moveDir = h.MoveDirection
                if moveDir.Magnitude > 0 then
                    position = position + moveDir * math.max(h.WalkSpeed, 16) * dt
                end
                local cam = workspace.CurrentCamera
                if cam and (cam.CFrame.Position - cam.Focus.Position).Magnitude < 1 then
                    moveDir = cam.CFrame.LookVector
                end
                local flat = Vector3.new(moveDir.X, 0, moveDir.Z)
                if flat.Magnitude > 0.01 then
                    unit = unit:Lerp(flat.Unit, math.min(dt * 12, 1)).Unit
                end
                pcall(function()
                    t.CFrame = CFrame.lookAt(position, position + unit)
                end)
            end
            -- Глушим анимацию удержания и крик
            if now >= nextGag then
                nextGag = now + 0.4
                pcall(function()
                    for _, tr in ipairs(h:GetPlayingAnimationTracks()) do
                        if tr.Animation and tr.Animation.AnimationId == "rbxassetid://7047322890" then
                            tr:Stop()
                        end
                    end
                end)
                pcall(function()
                    local scream = c:FindFirstChild("Scream")
                    if scream and scream:IsA("Sound") and scream.Playing then
                        scream.Playing = false
                    end
                end)
            end
        end)
    end
    task.spawn(function()
        isHeldValue = player:WaitForChild("IsHeld", 30)
        local folder = ReplicatedStorage:WaitForChild("CharacterEvents", 10)
        if folder then
            struggleEvent = folder:WaitForChild("Struggle", 10)
            ragdollEvent = folder:WaitForChild("RagdollRemote", 10)
        end
        if not isHeldValue then
            warn("[AntiGrab] LocalPlayer.IsHeld not found — struggle escape unavailable")
            return
        end
        local function tryStart()
            if antiGrabEnabled and isHeldValue.Value then
                startHeldEscape()
            end
        end
        isHeldValue:GetPropertyChangedSignal("Value"):Connect(function()
            if DEBUG then print("[AntiGrab] IsHeld -> " .. tostring(isHeldValue.Value)) end
            tryStart()
        end)
        tryStart()
        if DEBUG then print("[AntiGrab] IsHeld + Struggle hooked") end
    end)
    AG_STATE_T = 0
    RunService.Heartbeat:Connect(function()
        if not antiGrabEnabled then return end
        if flyEnabled or followPlayer or activeTeleport or activeStraightTeleport then return end
        local __now = tick()
        if __now - (AG_STATE_T or 0) < 0.1 then return end
        AG_STATE_T = __now
        pcall(function()
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return end
        local st = hum:GetState()
        local heldNow = (isHeldValue ~= nil and isHeldValue.Value == true)
        local wasHeld = false
        -- Не даём держать в лежачем / «тряпичной кукле» / PlatformStand
        if hum.PlatformStand then
            pcall(function() hum.PlatformStand = false end)
            wasHeld = true
        end
        if st == Enum.HumanoidStateType.FallingDown
            or st == Enum.HumanoidStateType.Physics
            or st == Enum.HumanoidStateType.PlatformStanding then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            -- Само-излечение: залипший ragdoll/Physics (held=false) не даёт
            -- брать людей — отменяем ragdoll и забираем сетевого владельца.
            if not heldNow then
                if ragdollEvent then
                    pcall(function() ragdollEvent:FireServer(hrp, 0) end)
                end
                takeOwnership(hrp)
            end
            wasHeld = true
        end
        -- Carry через «посадку» в чужое сиденье — встаём (VehicleSeat не трогаем)
        if hum.Sit and hum.SeatPart and not hum.SeatPart:IsA("VehicleSeat") then
            local seat = hum.SeatPart
            local seatModel = seat:FindFirstAncestorOfClass("Model")
            local holderHum = seatModel and seatModel:FindFirstChildOfClass("Humanoid")
            if holderHum and holderHum ~= hum then
                pcall(function() hum.Sit = false end)
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                wasHeld = true
            end
        end
        -- Хватка часто гасит AutoRotate — включаем обратно (пока не держат)
        if not hum.AutoRotate and not heldNow then
            pcall(function() hum.AutoRotate = true end)
        end
        local kills = 0
        -- Сканы ТОЛЬКО когда нас держат (IsHeld = жертва) или нас уронили.
        local nearThreat = heldNow or wasHeld
        if nearThreat and tick() - lastGrabScan > 0.22 then
            lastGrabScan = tick()
            kills = breakForeignGrabs(char, hrp)
            if AG_TAKE then pcall(AG_TAKE, hrp) end
        end
        -- Полный обход workspace ТОЛЬКО пока нас держат (GrabParts живёт рядом),
        -- раз в 2 с — так микрофризы от GetDescendants() исчезают
        if nearThreat and tick() - lastWideScan > 4 then
            lastWideScan = tick()
            for _, d in ipairs(workspace:GetDescendants()) do
                if (d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("BodyMover")) and isForeignGrab(d, char) then
                    pcall(function() d:Destroy() end)
                    kills = kills + 1
                end
            end
        end
        -- Диагностика: пишем в консоль, ЧЕМ именно нас держат (раз в 2 с)
        if (kills > 0 or wasHeld or heldNow) and tick() - lastGrabWarn > 2 then
            lastGrabWarn = tick()
            local ownerStr = "?"
            pcall(function()
                local o = hrp:GetNetworkOwner()
                ownerStr = (o == nil) and "server" or tostring(o.Name)
            end)
            local nearestName, nearestDist = "-", math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player and p.Character then
                    local oh = p.Character:FindFirstChild("HumanoidRootPart")
                    if oh then
                        local dd = (oh.Position - hrp.Position).Magnitude
                        if dd < nearestDist then
                            nearestDist = dd
                            nearestName = p.Name
                        end
                    end
                end
            end
            local ndStr = (nearestDist == math.huge) and "-" or string.format("%.1f", nearestDist)
            warn(string.format(
                "[AntiGrab] HOLD: state=%s held=%s sit=%s plat=%s owner=%s kills=%d nearest=%s (%s studs)",
                st.Name, tostring(heldNow), tostring(hum.Sit), tostring(hum.PlatformStand),
                ownerStr, kills, nearestName, ndStr
            ))
        end
        end)
    end)
    -- ============ ANTI-GRAB ULTRA (x10) ============
    -- Слой поверх основного Antigrab:
    --  * реагирует на КАЖДУЮ новую чужую сварку/констрейнт (DescendantAdded),
    --    а не опросом раз в 0.1 с — убийство в том же кадре;
    --  * пока нас держат — каждый кадр забирает назад сетевого владельца,
    --    снимает чужой Anchor и возвращает PartOwner;
    --  * добивает захват прыжком + Struggle/HeldTimer 20 раз/с;
    --  * считает блокировки и один раз на атаку пишет тост «сбросил хватку».
    AG_ULTRA = {
        breaks = 0, hookKills = 0, restores = 0,
        lastToast = 0, lastLog = 0, lastScan = 0,
        lastStruggle = 0, lastJump = 0, lastHeldT = 0,
    }
    AG_ULTRA.char = function()
        local c = player.Character
        if not c or not c.Parent then return nil end
        local hrp = c:FindFirstChild("HumanoidRootPart")
        local hum = c:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then return nil end
        return c
    end
    AG_ULTRA.blocked = function(reason)
        AG_ULTRA.breaks = AG_ULTRA.breaks + 1
        local now = tick()
        if now - AG_ULTRA.lastToast > 5 then
            AG_ULTRA.lastToast = now
            pcall(function() notifySelf("сбросил хватку") end)
        end
        if DEBUG then print("[AntiGrab+] " .. tostring(reason)) end
    end
    AG_ULTRA.onChild = function(d)
        if not antiGrabEnabled then return end
        if d == flyBV or d == flyBG then return end
        -- свои инструменты не разбираем (сварка рука-игрушка иначе падала)
        if d:FindFirstAncestorOfClass("Tool") then return end
        -- ВАЖНО: работаем только когда держат НАС (IsHeld) или держали только
        -- что (мигание флага). Иначе хук сносил игровые объекты нашего
        -- собственного захвата (workspace.GrabParts.GrabPart + его сварку) —
        -- и Grabs/Kill переставали работать при включённом AntiGrab.
        local heldNow = (isHeldValue ~= nil and isHeldValue.Value == true)
        if not heldNow and (AG_ULTRA.lastHeldT == 0 or tick() - AG_ULTRA.lastHeldT > 1.5) then return end
        local char = AG_ULTRA.char()
        if not char then return end
        if isForeignGrab(d, char) then
            pcall(function() d:Destroy() end)
            AG_ULTRA.hookKills = AG_ULTRA.hookKills + 1
            AG_ULTRA.blocked("hook: " .. tostring(d.ClassName) .. " " .. tostring(d.Name))
        end
    end
    -- Вместо task.defer на каждый новый объект — очередь: при хватке игра
    -- создаёт десятки сварк/констрейнтов сразу, и разбор «всё в один кадр» давал
    -- рывок. Теперь обрабатываем максимум 20 объектов за кадр.
    AG_QUEUE = {}
    AG_QI, AG_QN = 1, 0
    AG_ULTRA.enqueue = function(d)
        if AG_QN > 300 then return end
        AG_QN = AG_QN + 1
        AG_QUEUE[AG_QN] = d
    end
    AG_ULTRA.drain = function()
        local budget = 20
        while AG_QI <= AG_QN and budget > 0 do
            local d = AG_QUEUE[AG_QI]
            AG_QUEUE[AG_QI] = nil
            AG_QI = AG_QI + 1
            budget = budget - 1
            if d and d.Parent then pcall(AG_ULTRA.onChild, d) end
        end
        if AG_QI > AG_QN then
            AG_QUEUE = {}
            AG_QI, AG_QN = 1, 0
        end
    end
    AG_ULTRA.hookTree = function(root)
        if not root then return end
        root.DescendantAdded:Connect(function(d)
            if not antiGrabEnabled then return end
            if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("BodyMover") then
                AG_ULTRA.enqueue(d)
            end
        end)
    end
    RunService.Heartbeat:Connect(function()
        if not antiGrabEnabled then
            if AG_QN > 0 then AG_QUEUE = {}; AG_QI, AG_QN = 1, 0 end
            return
        end
        pcall(AG_ULTRA.drain)
    end)
    AG_ULTRA.hookTree(workspace)
    AG_ULTRA.hookTree(player.Character)
    player.CharacterAdded:Connect(function(c)
        task.defer(function() AG_ULTRA.hookTree(c) end)
    end)
    RunService.Heartbeat:Connect(function()
        if not antiGrabEnabled then return end
        local char = AG_ULTRA.char()
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return end
        local heldNow = (isHeldValue ~= nil and isHeldValue.Value == true)
        local now = tick()
        if heldNow then AG_ULTRA.lastHeldT = now end
        -- пока держат — каждый кадр, иначе 10 раз/с
        if not heldNow and now - AG_ULTRA.lastScan < 0.1 then return end
        AG_ULTRA.lastScan = now
        if heldNow then
            if AG_TAKE then pcall(AG_TAKE, hrp) end
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") then
                    if p.Anchored then
                        pcall(function() p.Anchored = false end)
                        AG_ULTRA.restores = AG_ULTRA.restores + 1
                        AG_ULTRA.blocked("unanchor: " .. tostring(p.Name))
                    end
                    local po = p:FindFirstChild("PartOwner")
                    if po then
                        local okv, v = pcall(function() return po.Value end)
                        if okv and type(v) == "string" and v ~= player.Name then
                            pcall(function() po.Value = player.Name end)
                            AG_ULTRA.restores = AG_ULTRA.restores + 1
                            AG_ULTRA.blocked("partowner: " .. tostring(p.Name) .. " <- " .. tostring(v))
                        end
                    end
                end
            end
            if now - AG_ULTRA.lastStruggle > 0.05 then
                AG_ULTRA.lastStruggle = now
                pcall(function()
                    local ht = player:FindFirstChild("HeldTimer")
                    if ht then ht.Value = 0 end
                end)
                pcall(function()
                    if struggleEvent then struggleEvent:FireServer(player) end
                end)
            end
            if now - AG_ULTRA.lastJump > 0.4 then
                AG_ULTRA.lastJump = now
                pcall(function() hum.Jump = true end)
            end
            pcall(function()
                if hum.PlatformStand then hum.PlatformStand = false end
                local gs = hum:GetState()
                if gs == Enum.HumanoidStateType.Physics
                    or gs == Enum.HumanoidStateType.FallingDown
                    or gs == Enum.HumanoidStateType.PlatformStanding then
                    hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                    if ragdollEvent then ragdollEvent:FireServer(hrp, 0) end
                end
            end)
        end
        if (AG_ULTRA.breaks > 0 or AG_ULTRA.hookKills > 0) and now - AG_ULTRA.lastLog > 5 then
            AG_ULTRA.lastLog = now
            print(string.format("[AntiGrab+] breaks=%d hooks=%d restores=%d",
                AG_ULTRA.breaks, AG_ULTRA.hookKills, AG_ULTRA.restores))
            pcall(function()
                if antiGrabEnabled then
                    antiGrabBtn.Text = string.format("AntiGrab: ON (%d)", AG_ULTRA.breaks)
                end
            end)
        end
    end)

    -- ============ ANTI-LAG ============
    -- Снижает нагрузку на КЛИЕНТ, пока чужой чит лагает сервер:
    -- минимум качества рендера, без теней и пост-эффектов.
        local antiLagBtn = Instance.new("TextButton")
    antiLagBtn.Name = "AntiLagBtn"
    antiLagBtn.Position = UDim2.new(0, 7, 0, 172)
    antiLagBtn.Size = UDim2.new(0.7, -10, 0, 30)
    antiLagBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    antiLagBtn.BorderSizePixel = 0
    antiLagBtn.Text = "AntiLag: OFF"
    antiLagBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    antiLagBtn.Font = Enum.Font.Code
    antiLagBtn.TextSize = 12
    antiLagBtn.AutoButtonColor = false
    antiLagBtn.AutoLocalize = false
    antiLagBtn.Parent = pageProtect
    Instance.new("UICorner", antiLagBtn).CornerRadius = UDim.new(0, 6)
    local antiLagStroke = Instance.new("UIStroke")
    antiLagStroke.Color = Color3.fromRGB(40, 44, 52)
    antiLagStroke.Thickness = 1
    antiLagStroke.Parent = antiLagBtn
    local antiLagBindBtn, antiLagBindStroke = makeBindBtn(pageProtect, 0.72, 172, 0.28, 30, "AntiLagBindBtn")
    local antiLagHint = Instance.new("TextLabel")
    antiLagHint.Position = UDim2.new(0, 7, 0, 208)
    antiLagHint.Size = UDim2.new(1, -14, 0, 34)
    antiLagHint.BackgroundTransparency = 1
    antiLagHint.Font = Enum.Font.Code
    antiLagHint.TextSize = 10
    antiLagHint.Text = "Anti Line-Lag & Sticky-Lag: turns off the game's beam/sticky scripts. Auto-enables below 10 FPS, auto-restores after 15s stable. Manual OFF pauses auto 15s."
    antiLagHint.TextColor3 = Color3.fromRGB(150, 168, 194)
    antiLagHint.TextWrapped = true
    antiLagHint.TextXAlignment = Enum.TextXAlignment.Left
    antiLagHint.TextYAlignment = Enum.TextYAlignment.Top
    antiLagHint.AutoLocalize = false
    antiLagHint.Parent = pageProtect
    -- ==== AntiLag: порт из Antis референса ("Anti Line-Lag & Sticky-Lag") ====
    -- Когда другой софтер включает Line-Lag, наш клиент лагает от PlayerScripts,
    -- анимирующих линии/липкие детали. Включаем = гасим их, вырываем StickyWeld
    -- и убираем уже накопленные GrabParts. Выключаем = всё возвращаем.
    local antiLagWatchConn = nil
    local antiLagDetached = {}
    local autoGraceUntil = 0
    local antiLagAutoOn = false
    local function antiLagToggleScripts(enabled)
        local ps = player:FindFirstChild("PlayerScripts") or player:WaitForChild("PlayerScripts", 3)
        if not ps then return -1 end
        local found = 0
        for _, name in ipairs({ "CharacterAndBeamMove", "StickyPartsTouchDetection" }) do
            local item = ps:FindFirstChild(name)
            if item then
                pcall(function() item.Enabled = enabled end)
                found = found + 1
            end
        end
        return found
    end
    local function antiLagDetachSticky(d)
        if not (d and d:IsA("WeldConstraint") and d.Name == "StickyWeld" and d.Parent) then
            return
        end
        if antiLagDetached[d] then return end
        antiLagDetached[d] = d.Parent
        pcall(function() d.Parent = nil end)
    end
    local function setAntiLagEnabled(v)
        antiLagEnabled = v
        if v then
            local n = antiLagToggleScripts(false)
            print(string.format("[AntiLag] ON — beam/sticky scripts disabled (found %s/2)", tostring(n)))
            if not antiLagWatchConn then
                antiLagWatchConn = workspace.DescendantAdded:Connect(function(d)
                    if not antiLagEnabled then return end
                    if d:IsA("WeldConstraint") and d.Name == "StickyWeld" then
                        task.defer(function()
                            if antiLagEnabled then antiLagDetachSticky(d) end
                        end)
                    end
                end)
            end
            for _, d in ipairs(workspace:GetDescendants()) do
                antiLagDetachSticky(d)
            end
            task.delay(1.5, function()
                if not antiLagEnabled then return end
                for _, p in ipairs(Players:GetPlayers()) do
                    local c = p.Character
                    if c then
                        for _, ch in ipairs(c:GetChildren()) do
                            if ch.Name == "GrabParts" then pcall(function() ch:Destroy() end) end
                        end
                    end
                end
                for _, ch in ipairs(workspace:GetChildren()) do
                    if ch.Name == "GrabParts" then pcall(function() ch:Destroy() end) end
                end
            end)
            antiLagBtn.Text = "AntiLag: ON"
            antiLagBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            antiLagStroke.Color = Color3.fromRGB(120, 240, 160)
        else
            local n = antiLagToggleScripts(true)
            print(string.format("[AntiLag] OFF — scripts restored (found %s/2)", tostring(n)))
            if antiLagWatchConn then
                antiLagWatchConn:Disconnect()
                antiLagWatchConn = nil
            end
            for w, par in pairs(antiLagDetached) do
                if w and not w.Parent and par and par.Parent then
                    pcall(function() w.Parent = par end)
                end
            end
            antiLagDetached = {}
            antiLagBtn.Text = "AntiLag: OFF"
            antiLagBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            antiLagStroke.Color = Color3.fromRGB(40, 44, 52)
        end
    end
    local function toggleAntiLagManual()
        local nv = not antiLagEnabled
        antiLagAutoOn = false
        if not nv then
            autoGraceUntil = tick() + 15
        end
        setAntiLagEnabled(nv)
    end
    antiLagBtn.MouseButton1Click:Connect(function()
        toggleAntiLagManual()
    end)
    -- ==== AutoAntiLag (порт из референса: Default=true) ====
    -- Сила линелага 7 даёт стабильные ~4 FPS — порог референса (3) их не ловит,
    -- поэтому порог 10 и оконный FPS за 1 с. Warmup 2.5 s как flag12.
    -- Если включили сами и FPS держится >=30 ещё 15 с — сами выключаем.
    local ANTI_LAG_SENS = 10
    local autoReady = false
    local lastScriptAssert = 0
    local goodSince = nil
    local autoFrames, autoWin = 0, tick()
    task.delay(2.5, function() autoReady = true end)
    RunService.Heartbeat:Connect(function()
        autoFrames = autoFrames + 1
        local now = tick()
        local fpsNow = nil
        if now - autoWin >= 1 then
            fpsNow = autoFrames / (now - autoWin)
            autoFrames, autoWin = 0, now
        end
        if not autoReady then return end
        if antiLagEnabled then
            -- страховка: если игра перезапустила скрипты — гасим снова (раз в 1 с)
            if now - lastScriptAssert > 1 then
                lastScriptAssert = now
                task.spawn(antiLagToggleScripts, false)
            end
            -- авто-выключение после стабильного восстановления
            if antiLagAutoOn and fpsNow then
                if fpsNow >= 30 then
                    if not goodSince then goodSince = now end
                    if now - goodSince >= 15 then
                        print(string.format("[AntiLag] auto-OFF: %.0f fps stable 15s — scripts back", fpsNow))
                        antiLagAutoOn = false
                        goodSince = nil
                        setAntiLagEnabled(false)
                    end
                else
                    goodSince = nil
                end
            end
            return
        end
        goodSince = nil
        if now < autoGraceUntil then return end
        if fpsNow and fpsNow < ANTI_LAG_SENS then
            print(string.format("[AntiLag] auto: %.0f fps < %d — line-lag detected, AntiLag ON", fpsNow, ANTI_LAG_SENS))
            setAntiLagEnabled(true)
            antiLagAutoOn = true
        end
    end)

    -- ============ GUCCI ANTI-GRAB (порт из референса: SetGucciAntiGrab / fn24) ============
    -- Дефолт референса — GucciType "CreatureBlobman": спавним игрушку через
    -- MenuToys.SpawnToyRemoteFunction, делаем её невидимой (fn26), «танец»: гасим
    -- SeatWeld, отменяем ragdoll каждый кадр (RagdollRemote), садимся, ставим
    -- GucciBP на корень игрушки — он уносит игрушку подальше. Мониторинг
    -- IsHeld/Ragdolled: при хватке — мягкая очистка (fn22) + sit-bounce (fn21)
    -- + перетанцовка (аналог exitTo=2). Fallback, если игрушку не спавнить:
    -- поезд карты (Map.AlwaysHereTweenedObjects.Train).
        local gucciBtn = Instance.new("TextButton")
    gucciBtn.Name = "GucciBtn"
    gucciBtn.Position = UDim2.new(0, 7, 0, 248)
    gucciBtn.Size = UDim2.new(0.7, -10, 0, 30)
    gucciBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    gucciBtn.BorderSizePixel = 0
    gucciBtn.Text = "Gucci: OFF"
    gucciBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
    gucciBtn.Font = Enum.Font.Code
    gucciBtn.TextSize = 12
    gucciBtn.AutoButtonColor = false
    gucciBtn.AutoLocalize = false
    gucciBtn.Parent = pageProtect
    Instance.new("UICorner", gucciBtn).CornerRadius = UDim.new(0, 6)
    local gucciStroke = Instance.new("UIStroke")
    gucciStroke.Color = Color3.fromRGB(40, 44, 52)
    gucciStroke.Thickness = 1
    gucciStroke.Parent = gucciBtn
    local gucciHint = Instance.new("TextLabel")
    gucciHint.Position = UDim2.new(0, 7, 0, 284)
    gucciHint.Size = UDim2.new(1, -14, 0, 26)
    gucciHint.BackgroundTransparency = 1
    gucciHint.Font = Enum.Font.Code
    gucciHint.TextSize = 10
    gucciHint.Text = "Gucci AntiGrab: spawns a hidden toy, cancels ragdoll every frame, sit-bounces holds — can't be touched"
    gucciHint.TextColor3 = Color3.fromRGB(150, 168, 194)
    gucciHint.TextWrapped = true
    gucciHint.TextXAlignment = Enum.TextXAlignment.Left
    gucciHint.TextYAlignment = Enum.TextYAlignment.Top
    gucciHint.Name = "GucciHint"
    gucciHint.AutoLocalize = false
    gucciHint.Parent = pageProtect
    local gucciBindBtn, gucciBindStroke = makeBindBtn(pageProtect, 0.72, 248, 0.28, 30, "GucciBindBtn")
function setGucciEnabled(v)
        gucciEnabled = v
        if v then
            gucciBtn.Text = "Gucci: ON"
            gucciBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 100)
            gucciStroke.Color = Color3.fromRGB(130, 235, 160)
        else
            gucciBtn.Text = "Gucci: OFF"
            gucciBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            gucciStroke.Color = Color3.fromRGB(40, 44, 52)
        end
    end

    -- Ремоуты игры (как fn21 в референсе): MenuToys без суффикса "Events"
    local gucciSpawnRF = nil   -- false = уже пробовали и не нашли
    local gucciDestroyRE = nil
    local function getSpawnRF()
        if gucciSpawnRF == nil then
            local rs = game:GetService("ReplicatedStorage")
            local folder = rs:FindFirstChild("MenuToys") or rs:WaitForChild("MenuToys", 5)
            local rf = folder and folder:WaitForChild("SpawnToyRemoteFunction", 3)
            gucciSpawnRF = rf or false
        end
        if gucciSpawnRF == false then
            return nil
        end
        return gucciSpawnRF
    end
    local function getDestroyRE()
        if gucciDestroyRE == nil then
            local rs = game:GetService("ReplicatedStorage")
            local folder = rs:FindFirstChild("MenuToys") or rs:WaitForChild("MenuToys", 5)
            local re = folder and folder:WaitForChild("DestroyToy", 3)
            gucciDestroyRE = re or false
        end
        if gucciDestroyRE == false then
            return nil
        end
        return gucciDestroyRE
    end
    local function gucciDestroyToy(model, immediate)
        if not model or not model:IsA("Model") then
            return
        end
        local re = getDestroyRE()
        if re then
            pcall(function() re:FireServer(model) end)
        end
        -- Прямое удаление на клиенте — ТОЛЬКО когда гуччи выключают:
        -- так после OFF не остаётся невидимая игушка (не нужен ресет).
        -- Внутренние пересоздания игрушку локально НЕ удаляют: игра думает,
        -- что игушка ещё заспавнена (CanSpawnToy=false), следующий спавн
        -- уходит в длинное ожидание — и главный цикл гуччи в это время
        -- молчит: не работает реакция на хватку («берут на секунду») и
        -- вставание («не могу брать людей»).
        if immediate then
            pcall(function() model:Destroy() end)
        end
    end

    -- Спавн игрушки: как tbl12.SpawnToy из референса (упрощённо) —
    -- InvokeServer(name, CFrame подальше, rotation), ждём появления в
    -- workspace.<Player>SpawnedInToys (≤1.5 с). Переиспользуем уже спавненную.
    local function gucciSpawnToy(name)
        local rf = getSpawnRF()
        if not rf then
            return nil, "SpawnToyRemoteFunction missing"
        end
        if not player.Character then
            return nil, "no character"
        end
        local canSpawn = player:FindFirstChild("CanSpawnToy")
        local t0 = os.clock()
        while canSpawn and canSpawn.Value == false and os.clock() - t0 < 3 do
            if not gucciEnabled or (isHeldValue and isHeldValue.Value) then
                return nil, "interrupted"
            end
            task.wait()
        end
        if canSpawn and canSpawn.Value == false then
            return nil, "CanSpawnToy=false"
        end
        local folder = workspace:FindFirstChild(player.Name .. "SpawnedInToys")
            or workspace:WaitForChild(player.Name .. "SpawnedInToys", 5)
        if not folder then
            return nil, "SpawnedInToys folder missing"
        end
        local existing = folder:FindFirstChild(name)
        if existing then
            return existing
        end
        local rotation = Vector3.zero
        local rotPart = workspace:FindFirstChild("RotateOrientPart")
        if rotPart then
            rotation = rotPart.Rotation
        end
        -- референс спавнит игрушку подальше: (100000, 500000, 0) + 20 по z
        local spawnCF = CFrame.new(Vector3.new(100000, 500000, 0)) + Vector3.new(0, 0, 20)
        local found = nil
        local conn = nil
        conn = folder.ChildAdded:Connect(function(ch)
            if ch.Name == name then
                found = ch
                if conn then
                    conn:Disconnect()
                end
            end
        end)
        local invOk, invErr, invDone = false, nil, false
        task.spawn(function()
            invOk, invErr = pcall(function()
                rf:InvokeServer(name, spawnCF, rotation)
            end)
            invDone = true
        end)
        local ti = os.clock()
        while not invDone and os.clock() - ti < 5 do
            task.wait(0.05)
        end
        if not invDone or not invOk then
            if conn then
                conn:Disconnect()
            end
            if not invDone then
                return nil, "InvokeServer timeout"
            end
            return nil, "InvokeServer error: " .. tostring(invErr)
        end
        local t1 = os.clock()
        while not found and os.clock() - t1 < 1.5 do
            if not gucciEnabled or (isHeldValue and isHeldValue.Value) then
                break
            end
            task.wait(0.05)
        end
        if conn then
            conn:Disconnect()
        end
        if not found then
            return nil, "toy did not appear"
        end
        return found
    end

    -- tbl12.FindNicePart: незакреплённый BasePart с CanQuery (корень для GucciBP)
    local function gucciFindNicePart(model)
        if not model then
            return nil
        end
        local fallback = nil
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") and p.CanQuery and not p.Anchored and p.Name ~= "Button" then
                fallback = fallback or p
                if (p.AssemblyRootPart or p) == p then
                    return p
                end
            end
        end
        return fallback
    end

    -- fn26 из референса: невидимая игушка
    local function gucciMakeInvisible(model)
        local function invis(d)
            if d:IsA("BasePart") then
                d.Transparency = 1
                d.CanCollide = false
                -- исключаем игрушку из ВСЕХ лучей (Mouse.Target, raycast,
                -- FindPartOnRay): невидимая игушка не должна перехватывать
                -- прицел, даже если луч заденет её часть
                d.CanQuery = false
            elseif d:IsA("Decal") or d:IsA("Texture") then
                d.Transparency = 1
            elseif d.Name == "ItemSpawnSound" then
                pcall(function() d:Destroy() end)
            end
        end
        for _, d in ipairs(model:GetDescendants()) do
            invis(d)
        end
        return model.DescendantAdded:Connect(invis)
    end

    local gucciRunning = false
    local function startGucciLoop()
        if gucciRunning then
            return
        end
        gucciRunning = true
        task.spawn(function()
            -- Убийца control-скриптов захвата: срабатывает ТОЛЬКО когда нас
            -- реально держат (isHeld) — в этот момент игра кидает свой
            -- control-скрипт жертвы. Пока мы не в хватке, никакие control-
            -- скрипты в персонаже не трогаем: среди них наш собственный
            -- прицел/захват — их убийство ломает наведение («прицел не видит
            -- цель») и запрещает брать людей/вещи.
            local charConn = nil
            local function attachCharWatcher(char)
                if charConn then
                    pcall(function() charConn:Disconnect() end)
                    charConn = nil
                end
                if not char then
                    return
                end
                -- Убийца control-скриптов ОТКЛЮЧЁН: он уничтожал игровые
                -- скрипты в нашем персонаже во время хваток — персонаж
                -- «ломался» до самого ресета. Защита и без него работает:
                -- HeldTimer + Struggle + sit-bounce + разрыв сварок.
                charConn = nil
            end
            attachCharWatcher(player.Character)
            local caConn = player.CharacterAdded:Connect(function(ch)
                attachCharWatcher(ch)
            end)

            -- ===== БЫСТРЫЙ ЗАЩИТНИК (каждый кадр) =====
            -- «Сильная защита»: берут/двигают невозможно. Три уровня:
            --  1) анти-ragdoll в ТОМ ЖЕ кадре — линия рвалась, а ragdoll
            --     оставался, потому что ждали IsHeld или опрос раз в 0.1 с;
            --  2) полная защита ещё 0.6 с после отпускания (линия рвалась,
            --     но игра продолжала дёргать/рагdollить);
            --  3) сетевая власть у нас + якорь позиции — сдвинуть нельзя.
            local fastFrame = 0
            local fastHeldPos = nil
            local lastHeldT = 0
            local lastOwnerT = 0
            local ragGraceUntil = 0
            local isDancingNow = function() return false end
            local fastConn = RunService.RenderStepped:Connect(function()
                if not gucciEnabled then return end
                pcall(function()
                local c = player.Character
                local hrpF = c and c:FindFirstChild("HumanoidRootPart")
                local humF = c and c:FindFirstChildOfClass("Humanoid")
                if not hrpF or not humF then return end
                local held = (isHeldValue ~= nil and isHeldValue.Value == true)
                if held then lastHeldT = tick() end
                local grace = held or (tick() - lastHeldT) < 0.6
                local handsOff = flyEnabled or activeTeleport
                    or activeStraightTeleport or followPlayer
                local dancing = isDancingNow()
                local inRagGrace = os.clock() < ragGraceUntil

                -- 1) Мгновенный анти-ragdoll/Physics: жертву роняют —
                --    поднимаем в том же кадре, даже если IsHeld уже сброшен.
                local ragChild = humF:FindFirstChild("Ragdolled")
                local ragOn = (ragChild ~= nil and ragChild.Value == true)
                local stNow = humF:GetState()
                local physicsy = stNow == Enum.HumanoidStateType.Physics
                    or stNow == Enum.HumanoidStateType.FallingDown
                    or stNow == Enum.HumanoidStateType.PlatformStanding
                if not handsOff and not dancing and not inRagGrace
                    and (ragOn or physicsy) then
                    if ragdollEvent then
                        pcall(function() ragdollEvent:FireServer(hrpF, 0) end)
                    end
                    pcall(function() humF.PlatformStand = false end)
                    pcall(function() humF.Sit = false end)
                    pcall(function() humF:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end

                -- 2) Пока держат + 0.6 с после — не даём сдвинуть
                if grace then
                    if held then
                        pcall(function()
                            local ht = player:FindFirstChild("HeldTimer")
                            if ht then ht.Value = 0 end
                        end)
                        fastFrame = fastFrame + 1
                        if fastFrame % 2 == 0 then
                            pcall(function()
                                if struggleEvent then struggleEvent:FireServer(player) end
                            end)
                        end
                    end
                    pcall(function() humF.RequiresNeck = false end)
                    -- Сетевая власть у нас, иначе сервер перетаскивает
                    if tick() - lastOwnerT > 0.1 then
                        lastOwnerT = tick()
                        pcall(function() hrpF:SetNetworkOwner(player) end)
                    end
                    if held and not fastHeldPos then
                        fastHeldPos = hrpF.CFrame
                    end
                    if not handsOff then
                        pcall(function() humF.Sit = false end)
                        pcall(function()
                            hrpF.AssemblyLinearVelocity = Vector3.zero
                            hrpF.AssemblyAngularVelocity = Vector3.zero
                            hrpF.Velocity = Vector3.zero
                            hrpF.RotVelocity = Vector3.zero
                        end)
                        -- Якорь: с работающим AntiGrab-escape его держит
                        -- escape, иначе — держим сами.
                        if fastHeldPos
                            and (not antiGrabEnabled or heldConn == nil) then
                            pcall(function()
                                hrpF.CFrame = CFrame.new(
                                    fastHeldPos.Position,
                                    fastHeldPos.Position + hrpF.CFrame.LookVector)
                            end)
                        end
                    end
                else
                    fastHeldPos = nil
                    pcall(function() humF.RequiresNeck = true end)
                end
                end)
            end)

            -- fn21: sit-bounce референса
            local function gucciBounce(hum)
                if not hum or not hum.Parent then
                    return
                end
                pcall(function() hum.Sit = true end)
                task.wait(0.05)
                if hum.Parent then
                    pcall(function() hum.Sit = false end)
                end
                task.wait(0.05)
            end

            -- fn22: мягкая очистка (коннекты, GucciBP, прыжки, Sit, ragdoll-хвост)
            local function gucciSoftCleanup(st)
                if not st then
                    return
                end
                st.alive = false
                st.dancing = false
                -- st.danced НЕ трогаем: сброс давал бесконечный цикл
                -- «танец → реакция → танец заново» и ломал захват людей
                for _, c in ipairs(st.conns) do
                    pcall(function() c:Disconnect() end)
                end
                st.conns = {}
                if st.BP then
                    pcall(function() st.BP:Destroy() end)
                    st.BP = nil
                end
                local hum = st.hum
                if hum and hum.Parent then
                    pcall(function()
                        hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, st.jumping)
                    end)
                    if hum.SeatPart == st.seat or not hum.SeatPart then
                        pcall(function() hum.Sit = false end)
                    end
                end
                if st.Ragdoll and st.hrp and st.hrp.Parent and ragdollEvent then
                    -- при уборке только ОТМЕНА ragdoll (0). Раньше здесь ставился
                    -- 0.15 (ragdoll включался) и никто его не отменял — пока гуччи
                    -- включён, персонаж оставался заблокированным и нельзя было
                    -- взять человека; после выключения мой сброс это чинил.
                    pcall(function() ragdollEvent:FireServer(st.hrp, 0) end)
                end
                st.Ragdoll = false
                st.Hum = nil
                st.HRP = nil
            end

            -- fn23: полная очистка (удалить игрушку / вернуть поезд)
            local function gucciFullCleanup(st, immediate)
                if not st then
                    return
                end
                gucciSoftCleanup(st)
                if st.invConn then
                    pcall(function() st.invConn:Disconnect() end)
                    st.invConn = nil
                end
                local v = st.vehicle
                if v then
                    if st.kind == "Train" then
                        if st.seat and st.seat.Parent then
                            pcall(function()
                                st.seat.Transparency = st.savedTransparency
                                st.seat.CanCollide = st.savedCanCollide
                            end)
                        end
                    else
                        gucciDestroyToy(v, immediate)
                    end
                end
            end

            -- «Танец» референса (асинхронно): SeatWeld гасим, ragdoll-отмена
            -- каждый кадр, садимся, ждём фиксацию ≤0.75 с, встаём, GucciBP.
            local function gucciStartDance(st)
                st.alive = true
                st.dancing = true
                warn("[Gucci] dance start")
                st.failed = false
                st.danced = false
                st.savedCF = st.hrp.CFrame
                st.jumping = st.hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)
                st.Hum = st.hum
                st.HRP = st.hrp
                st.Ragdoll = true
                pcall(function()
                    st.seat.Transparency = 1
                    st.seat.CanCollide = false
                end)
                st.flag14 = false
                table.insert(st.conns, st.seat.ChildAdded:Connect(function(ch)
                    if st.alive and ch.Name == "SeatWeld" then
                        pcall(function() ch.Enabled = false end)
                        pcall(function() ch:Destroy() end)
                        st.flag14 = true
                    end
                end))
                st.n37 = nil
                local hb = nil
                hb = RunService.Heartbeat:Connect(function()
                    if not st.alive or not gucciEnabled then
                        hb:Disconnect()
                    elseif st.n37 and os.clock() >= st.n37 then
                        st.Ragdoll = false
                        -- пауза для нашего же ragdoll-окна танца (0.15→0)
                        ragGraceUntil = os.clock() + 0.4
                        if ragdollEvent and st.hrp and st.hrp.Parent then
                            pcall(function() ragdollEvent:FireServer(st.hrp, 0.15) end)
                            -- 0.15 в этой игре НЕ снимается само — гасим сами
                            -- через 0.3 с, иначе ragdoll залипает (state=Physics)
                            -- и нельзя взять человека, пока гуччи включён.
                            task.delay(0.3, function()
                                if ragdollEvent and st.hrp and st.hrp.Parent then
                                    pcall(function() ragdollEvent:FireServer(st.hrp, 0) end)
                                end
                            end)
                        end
                        hb:Disconnect()
                    elseif ragdollEvent and st.hrp and st.hrp.Parent then
                        pcall(function() ragdollEvent:FireServer(st.hrp, 0) end)
                    end
                end)
                table.insert(st.conns, hb)
                if ragdollEvent and st.hrp and st.hrp.Parent then
                    pcall(function() ragdollEvent:FireServer(st.hrp, 0) end)
                end

                task.spawn(function()
                    task.wait()
                    if not st.alive or not gucciEnabled then
                        st.dancing = false
                        return
                    end
                    local t0 = os.clock()
                    while st.alive and gucciEnabled and not st.flag14 and os.clock() - t0 < 0.75 do
                        if st.seat and st.seat.Parent then
                            local occ = st.seat.Occupant
                            if occ and occ ~= st.hum then
                                -- чужой сел на наше невидимое сиденье — посадки не будет
                                st.flag14 = true
                                break
                            end
                            pcall(function() st.hum.PlatformStand = false end)
                            pcall(function() st.hum.Sit = false end)
                            local ok, err = pcall(function() st.seat:Sit(st.hum) end)
                            if not ok then
                                warn("[Gucci] Sit error: " .. tostring(err))
                            end
                        end
                        task.wait(0.1)
                    end
                    if not st.alive or not gucciEnabled then
                        st.dancing = false
                        return
                    end
                    if not st.flag14 then
                        warn("[Gucci] dance FAILED: no SeatWeld (flag14) — graceful continue")
                        st.danced = true
                        gucciSoftCleanup(st)
                        return
                    end
                    pcall(function() st.hum.Sit = false end)
                    -- если игушка/поезд стащил — возвращаем на место
                    if st.hrp and st.hrp.Parent then
                        local off = (st.hrp.Position - st.savedCF.Position).Magnitude
                        if off > 6 then
                            pcall(function() st.hrp.CFrame = st.savedCF end)
                        end
                    end
                    if not st.alive or not gucciEnabled then
                        st.dancing = false
                        return
                    end
                    st.n37 = os.clock() + 0.15
                    -- GucciBP: утаскиваем корень игрушки на (±1e5, 1e5, ±1e5)
                    local root = st.root
                    if root and root.Parent then
                        local bp = Instance.new("BodyPosition")
                        bp.Name = "GucciBP"
                        bp.D = 200
                        bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bp.Position = Vector3.new(
                            math.random(-100000, 100000), 100000,
                            math.random(-100000, 100000))
                        bp.Parent = root
                        st.BP = bp
                        if st.kind ~= "Train" then
                            pcall(function() st.vehicle.Name = "GucciRSC" end)
                        end
                    end
                    pcall(function()
                        st.hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                    end)
                    st.dancing = false
                    st.danced = true
                end)
            end

            local state = nil
            local gucciLastSeat = nil
            local spawning = false
            local lastFail = 0
            local lastGucciScan = 0
            local lastGucciWide = 0
            local wasHeldG = false
            local warnedNoVehicle = false
            -- fastConn (выше) читает состояние танца через эту функцию
            isDancingNow = function()
                return state ~= nil and state.dancing == true
            end
            while gucciEnabled do
                task.wait(0.1)
                pcall(function()
                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local ragdolled = hum and hum:FindFirstChild("Ragdolled")
                local held = (isHeldValue ~= nil and isHeldValue.Value == true)
                local validChar = hrp ~= nil and hum ~= nil and hum.Health > 0 and ragdolled ~= nil

                -- Само-излечение: ragdoll без хватки (залип от танца/игры) →
                -- отмена + встать. Иначе state=Physics и нельзя взять человека.
                if not held and ragdolled and ragdolled.Value == true then
                    if ragdollEvent and hrp and hrp.Parent then
                        pcall(function() ragdollEvent:FireServer(hrp, 0) end)
                    end
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                    pcall(function() hrp:SetNetworkOwner(player) end)
                end

                -- Автосадка на свою невидимую игрушку: сидя нельзя брать ни
                -- людей, ни вещи. Встаём сразу (кроме самого танца) — даже
                -- если состояние уже убрано, но сиденье наше (gucciLastSeat).
                if hum.Sit and not (state and state.dancing) then
                    local sp = hum.SeatPart
                    if sp and ((state and state.seat and sp == state.seat)
                        or sp == gucciLastSeat) then
                        pcall(function() hum.Sit = false end)
                    end
                end

                -- stale-check референса (21632): персонаж/транспорт сменился
                if state and (state.char ~= char or not state.vehicle.Parent
                    or not state.seat.Parent) then
                    gucciFullCleanup(state)
                    state = nil
                end

                if not validChar then
                    if state then
                        gucciFullCleanup(state)
                        state = nil
                    end
                    wasHeldG = false
                elseif held then
                    -- НАС ВЗЯЛИ: IsHeld — флаг жертвы (так же в референсе).
                    -- Попытка дополнительно требовать ragdoll сломала защиту:
                    -- жертву держат и без ragdoll, и тогда «меня могут».
                    if not wasHeldG then
                        warn("[Gucci] react: held-edge")
                        wasHeldG = true
                        pcall(function() hrp:SetNetworkOwner(player) end)
                        if state then
                            gucciSoftCleanup(state)
                        end
                        if not antiGrabEnabled then
                            gucciBounce(hum)
                        end
                    end
                    pcall(function()
                        local ht = player:FindFirstChild("HeldTimer")
                        if ht then
                            ht.Value = 0
                        end
                    end)
                    pcall(function()
                        if struggleEvent then
                            struggleEvent:FireServer(player)
                        end
                    end)
                    -- Рвём чужие сварки/хватки сразу (раньше это делал только
                    -- включённый AntiGrab — без него удержание держали ~секунду)
                    if tick() - lastGucciScan > 0.1 then
                        lastGucciScan = tick()
                        pcall(function() breakForeignGrabs(char, hrp) end)
                        pcall(function() hrp:SetNetworkOwner(player) end)
                    end
                    if tick() - lastGucciWide > 2 then
                        lastGucciWide = tick()
                        for _, d in ipairs(workspace:GetDescendants()) do
                            if (d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("BodyMover"))
                                and isForeignGrab(d, char) then
                                pcall(function() d:Destroy() end)
                            end
                        end
                    end
                else
                    wasHeldG = false
                    if state and state.dancing then
                        -- танец ещё идёт — ждём
                    elseif state and state.danced then
                        -- Мониторинг (fn25): если кто-то сел в наше сиденье —
                        -- защита сломана, полная очистка и повтор
                        local occupant = state.seat.Occupant
                        if occupant and occupant ~= hum then
                            warn("[Gucci] Someone sat on your gucci!")
                            gucciFullCleanup(state)
                            state = nil
                            lastFail = os.clock() + 0.5
                        end
                    elseif state and state.failed then
                        gucciFullCleanup(state)
                        state = nil
                        lastFail = os.clock() + 1.0
                    elseif state then
                        -- перетанцовка после хватки (аналог exitTo=2)
                        gucciStartDance(state)
                    elseif os.clock() >= lastFail and not spawning then
                        spawning = true
                        task.spawn(function()
                        local spawnOk, spawnErr = pcall(function()
                        -- exitTo-нет-состояния: спавним транспорт. В ФОНЕ:
                        -- раньше блокировал главный цикл до ~4.5 с (ожидания
                        -- CanSpawnToy/игрушки) — реакция на хватку и вставание
                        -- в эти секунды молчали: брали на секунду и сажали.
                        local vehicle, seat, root, kind
                        local toy, toyErr = gucciSpawnToy("CreatureBlobman")
                        if toy then
                            local tseat = toy:WaitForChild("VehicleSeat", 1.25)
                            if tseat then
                                vehicle, seat, kind = toy, tseat, "Toy"
                                root = gucciFindNicePart(toy)
                            else
                                gucciDestroyToy(toy)
                            end
                        end
                        if not seat then
                            -- fallback: поезд карты (GucciType "Train" референса)
                            local map = workspace:FindFirstChild("Map")
                            local ah = map and map:FindFirstChild("AlwaysHereTweenedObjects")
                            local train = ah and ah:FindFirstChild("Train")
                            local obj = train and train:FindFirstChild("Object")
                            obj = obj and obj:FindFirstChild("ObjectModel")
                            local tseat = obj and obj:FindFirstChildWhichIsA("Seat")
                            if tseat then
                                vehicle, seat, root, kind = obj, tseat, nil, "Train"
                            end
                        end
                        if not seat then
                            if not warnedNoVehicle then
                                warnedNoVehicle = true
                                warn("[Gucci] Vehicle unavailable ("
                                    .. tostring(toyErr or "no train seat")
                                    .. ") — will retry")
                            end
                            lastFail = os.clock() + 3
                        else
                            local savedT = seat.Transparency
                            local savedCC = seat.CanCollide
                            local invConn = nil
                            if kind == "Toy" then
                                invConn = gucciMakeInvisible(vehicle)
                            end
                            gucciLastSeat = seat
                            state = {
                                vehicle = vehicle,
                                seat = seat,
                                root = root,
                                kind = kind,
                                char = char,
                                hrp = hrp,
                                hum = hum,
                                savedTransparency = savedT,
                                savedCanCollide = savedCC,
                                conns = {},
                                invConn = invConn,
                                BP = nil,
                                flag14 = false,
                                dancing = false,
                                danced = false,
                                failed = false,
                                alive = false,
                                Ragdoll = false,
                                Hum = nil,
                                HRP = nil,
                                jumping = true,
                            }
                            gucciStartDance(state)
                        end
                        if not gucciEnabled then
                            if state then
                                gucciFullCleanup(state, true)
                                state = nil
                            end
                        end
                        end)
                        if not spawnOk then
                            warn("[Gucci] spawn error: " .. tostring(spawnErr))
                        end
                        spawning = false
                        end)
                    end
                end
                end)
            end

            -- флаг свободен ДО уборки: повторное включение не блокируется
            gucciRunning = false
            if gucciEnabled then
                return
            end
            if state then
                pcall(function() gucciFullCleanup(state, true) end)
                state = nil
            end
            if charConn then
                pcall(function() charConn:Disconnect() end)
            end
            if caConn then
                pcall(function() caConn:Disconnect() end)
            end
            if fastConn then
                pcall(function() fastConn:Disconnect() end)
            end
            -- Лечение после выключения гуччи — 3 прохода (сразу, +0.3 с,
            -- +1 с): отмена ragdoll, вставание, обычные настройки. Раньше
            -- хватало одного прохода — состояние успевало «прилипнуть»
            -- заново и требовался ресет.
            local function gucciNormalize()
                if gucciEnabled then return end
                pcall(function()
                    local c = player.Character
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    local r = c and c:FindFirstChild("HumanoidRootPart")
                    if h and h.Parent then
                        h.Sit = false
                        pcall(function() h.PlatformStand = false end)
                        pcall(function() h.RequiresNeck = true end)
                        pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true) end)
                        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                        pcall(function() h.AutoRotate = true end)
                    end
                    if r and r.Parent then
                        if ragdollEvent then
                            pcall(function() ragdollEvent:FireServer(r, 0) end)
                        end
                        pcall(function() r:SetNetworkOwner(player) end)
                    end
                end)
            end
            gucciNormalize()
            task.delay(0.3, gucciNormalize)
            task.delay(1.0, gucciNormalize)
            -- Сторож на 8 секунд после выключения: встать из кресла, снять
            -- PlatformStand, отменить ragdoll — если что-то «прилипнет»
            -- позже (раньше чинило только ресетом).
            task.spawn(function()
                for _ = 1, 16 do
                    task.wait(0.5)
                    if gucciEnabled then break end
                    pcall(function()
                        local c = player.Character
                        local h = c and c:FindFirstChildOfClass("Humanoid")
                        local r = c and c:FindFirstChild("HumanoidRootPart")
                        if h and h.Parent then
                            if h.SeatPart then h.Sit = false end
                            if h.PlatformStand then h.PlatformStand = false end
                        end
                        if r and r.Parent and ragdollEvent then
                            ragdollEvent:FireServer(r, 0)
                        end
                    end)
                end
            end)
            if charConn then
                pcall(function() charConn:Disconnect() end)
            end
            if caConn then
                pcall(function() caConn:Disconnect() end)
            end
            if fastConn then
                pcall(function() fastConn:Disconnect() end)
            end
            if gucciEnabled then
                return
            end
            -- Мгновенный АВТО-РЕСЕТ: выключил гуччи — уборка (игрушки,
            -- normalize) уже сделана, дальше персонаж умирает сам (ровно
            -- то же, что твой ресет) и игра выдаёт новый чистый персонаж —
            -- никаких остатков, ресет руками больше не нужен.
            pcall(function()
                local c = player.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then
                    h.Health = 0
                end
                if c then
                    pcall(function() c:BreakJoints() end)
                end
                warn("[Gucci] auto-reset: персонаж пересоздаётся")
            end)
            -- На случай если игра запретила смерть: форсируем respawn
            task.delay(1.5, function()
                pcall(function()
                    if gucciEnabled then return end
                    local c = player.Character
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    if c and h and h.Health > 0 then
                        player:LoadCharacter()
                        warn("[Gucci] auto-reset: форс-LoadCharacter")
                    end
                end)
            end)
            gucciRunning = false
        end)
    end

    gucciBtn.MouseButton1Click:Connect(function()
        if not gucciEnabled then
            setGucciEnabled(true)
            startGucciLoop()
        else
            setGucciEnabled(false)
        end
    end)
    -- ============ TELEPORT (manual) ============
    local function doTeleport()
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local mpos = UserInputService:GetMouseLocation()
        local unitRay = cam:ViewportPointToRay(mpos.X, mpos.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {char}
        params.IgnoreWater = false
        local ray = workspace:Raycast(unitRay.Origin, unitRay.Direction * 2000, params)
        if not ray or not ray.Instance then return end
        local targetPos = ray.Position + Vector3.new(0, 3, 0)
        local delta = targetPos - hrp.Position
        local dist = delta.Magnitude
        local finalPos
        if dist <= teleportRadius then
            finalPos = targetPos
        else
            finalPos = hrp.Position + delta.Unit * teleportRadius
        end
        local dir = finalPos - hrp.Position
        local check = workspace:Raycast(hrp.Position, dir, params)
        if check and (check.Position - hrp.Position).Magnitude < dist - 2 then
            finalPos = check.Position + Vector3.new(0, 3, 0)
        end
        smoothTeleportStraight(hrp, hum, finalPos)
    end
    teleportBtn.MouseButton1Click:Connect(doTeleport)
    -- ============ BIND SYSTEM ============
    bindMode = nil
    teleportKey = Enum.KeyCode.Z
    local BIND_BLACKLIST = {
        [Enum.KeyCode.W] = true, [Enum.KeyCode.A] = true,
        [Enum.KeyCode.S] = true, [Enum.KeyCode.D] = true,
        [Enum.KeyCode.Space] = true,
        [Enum.KeyCode.LeftShift] = true, [Enum.KeyCode.LeftControl] = true,
        [Enum.KeyCode.LeftAlt] = true, [Enum.KeyCode.Tab] = true,
    }
    local function setBindLabel(btn, key)
        btn.Text = "Bind: " .. (key and key.Name or "none")
    end
    local function startBind(which)
        bindMode = which
        local lbl = "Press key..."
        if which == "fly" then flyBindBtn.Text = lbl
        elseif which == "noclip" then noclipBindBtn.Text = lbl
        elseif which == "antiwater" then antiWaterBindBtn.Text = lbl
        elseif which == "antigrab" then antiGrabBindBtn.Text = lbl
        elseif which == "antilag" then antiLagBindBtn.Text = lbl
        elseif which == "gucci" then gucciBindBtn.Text = lbl
        elseif which == "teleport" then teleportBindBtn.Text = lbl
        end
    end
    local function cancelBind()
        bindMode = nil
        setBindLabel(flyBindBtn, flyKey)
        setBindLabel(noclipBindBtn, noclipKey)
        setBindLabel(antiWaterBindBtn, antiWaterKey)
        setBindLabel(antiGrabBindBtn, antiGrabKey)
        setBindLabel(antiLagBindBtn, antiLagKey)
        setBindLabel(gucciBindBtn, gucciKey)
        setBindLabel(teleportBindBtn, teleportKey)
    end
    flyBindBtn.MouseButton1Click:Connect(function() startBind("fly") end)
    noclipBindBtn.MouseButton1Click:Connect(function() startBind("noclip") end)
    antiWaterBindBtn.MouseButton1Click:Connect(function() startBind("antiwater") end)
    antiGrabBindBtn.MouseButton1Click:Connect(function() startBind("antigrab") end)
    antiLagBindBtn.MouseButton1Click:Connect(function() startBind("antilag") end)
    gucciBindBtn.MouseButton1Click:Connect(function() startBind("gucci") end)
    teleportBindBtn.MouseButton1Click:Connect(function() startBind("teleport") end)
    task.defer(function()
        setBindLabel(flyBindBtn, flyKey)
        setBindLabel(noclipBindBtn, noclipKey)
        setBindLabel(antiWaterBindBtn, antiWaterKey)
        setBindLabel(antiGrabBindBtn, antiGrabKey)
        setBindLabel(antiLagBindBtn, antiLagKey)
        setBindLabel(gucciBindBtn, gucciKey)
        setBindLabel(teleportBindBtn, teleportKey)
    end)
    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if bindMode then
            if input.KeyCode == Enum.KeyCode.Escape then
                cancelBind()
                return
            end
            if BIND_BLACKLIST[input.KeyCode] then return end
            if bindMode == "fly" then
                flyKey = input.KeyCode
            elseif bindMode == "noclip" then
                noclipKey = input.KeyCode
            elseif bindMode == "antiwater" then
                antiWaterKey = input.KeyCode
            elseif bindMode == "antigrab" then
                antiGrabKey = input.KeyCode
            elseif bindMode == "antilag" then
                antiLagKey = input.KeyCode
            elseif bindMode == "gucci" then
                gucciKey = input.KeyCode
            elseif bindMode == "teleport" then
                teleportKey = input.KeyCode
            end
            bindMode = nil
            setBindLabel(flyBindBtn, flyKey)
            setBindLabel(noclipBindBtn, noclipKey)
            setBindLabel(antiWaterBindBtn, antiWaterKey)
            setBindLabel(antiGrabBindBtn, antiGrabKey)
            setBindLabel(antiLagBindBtn, antiLagKey)
            setBindLabel(gucciBindBtn, gucciKey)
            setBindLabel(teleportBindBtn, teleportKey)
            return
        end
        if flyKey and input.KeyCode == flyKey then
            setFlyEnabled(not flyEnabled)
        elseif noclipKey and input.KeyCode == noclipKey then
            setNoclip(not noclipEnabled)
        elseif antiWaterKey and input.KeyCode == antiWaterKey then
            setAntiWaterEnabled(not antiWaterEnabled)
        elseif antiGrabKey and input.KeyCode == antiGrabKey then
            setAntiGrabEnabled(not antiGrabEnabled)
        elseif antiLagKey and input.KeyCode == antiLagKey then
            toggleAntiLagManual()
        elseif gucciKey and input.KeyCode == gucciKey then
            if not gucciEnabled then
                setGucciEnabled(true)
                startGucciLoop()
            else
                setGucciEnabled(false)
            end
        elseif teleportKey and input.KeyCode == teleportKey then
            doTeleport()
        end
    end)
    -- ============ ANTI VOID ============
    -- Защита от чужого читера: чтобы нас не забросило в пустоту (телепорт/SNO ниже
    -- мира, флинг скоростью, подвешенные BodyMover'ы на нашем персонаже).
    -- Логика: помним последнюю безопасную точку на земле; если нас унесло ниже
    -- порога (baseY - 150, но не выше -30) или разогнало вниз — гасим скорость и
    -- возвращаемся в эту точку. Своим полётам/телепортам не мешаем.
    AV = {
        on = false, backs = 0, lastWhy = "-", lastT = 0, tries = 0,
        SAFE = CFrame.new(0, 15, 0),   -- точка из референса: CFrame.new(0, 15, 0)
    }
    makeGroupBox(pageProtect, 482, 182, "Anti Void", "shield")
    AV.btn = Instance.new("TextButton")
    AV.btn.Name = "AntiVoidBtn"
    AV.btn.Position = UDim2.new(0, 7, 0, 526)
    AV.btn.Size = UDim2.new(1, -14, 0, 30)
    AV.btn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    AV.btn.BorderSizePixel = 0
    AV.btn.Text = "Anti Void: OFF"
    AV.btn.TextColor3 = Color3.fromRGB(178, 198, 220)
    AV.btn.Font = Enum.Font.Code
    AV.btn.TextSize = 12
    AV.btn.AutoButtonColor = false
    AV.btn.AutoLocalize = false
    AV.btn.Parent = pageProtect
    Instance.new("UICorner", AV.btn).CornerRadius = UDim.new(0, 6)
    AV.st = Instance.new("UIStroke")
    AV.st.Color = Color3.fromRGB(40, 44, 52)
    AV.st.Thickness = 1
    AV.st.Parent = AV.btn
    AV.stat = Instance.new("TextLabel")
    AV.stat.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    AV.stat.BorderSizePixel = 0
    AV.stat.Position = UDim2.new(0, 7, 0, 562)
    AV.stat.Size = UDim2.new(1, -14, 0, 22)
    AV.stat.Font = Enum.Font.Code
    AV.stat.TextSize = 11
    AV.stat.TextColor3 = Color3.fromRGB(140, 162, 190)
    AV.stat.TextXAlignment = Enum.TextXAlignment.Left
    AV.stat.AutoLocalize = false
    AV.stat.Text = "  возвратов: 0 · причина: - · порог Y: -30"
    AV.stat.Parent = pageProtect
    Instance.new("UICorner", AV.stat).CornerRadius = UDim.new(0, 4)
    AV.hint = Instance.new("TextLabel")
    AV.hint.BackgroundTransparency = 1
    AV.hint.Position = UDim2.new(0, 7, 0, 590)
    AV.hint.Size = UDim2.new(1, -14, 0, 62)
    AV.hint.Font = Enum.Font.Code
    AV.hint.TextSize = 10
    AV.hint.TextWrapped = true
    AV.hint.TextXAlignment = Enum.TextXAlignment.Left
    AV.hint.TextYAlignment = Enum.TextYAlignment.Top
    AV.hint.TextColor3 = Color3.fromRGB(140, 162, 190)
    AV.hint.AutoLocalize = false
    AV.hint.Text = "Из референса: проверка каждые 0.03 с — если Y выше 10000 или ниже -500, персонаж возвращается в CFrame.new(0, 15, 0) со сбросом скорости. Если и там пусто — на спавн карты. Свои флаи/телепорты игнорируются."
    AV.hint.Parent = pageProtect
    AV.refresh = function()
        local on = AV.on
        pcall(function()
            AV.btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
            AV.st.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        end)
        AV.btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        AV.btn.Text = on and "Anti Void: ON" or "Anti Void: OFF"
        AV.stat.Text = string.format("  возвратов: %d · Y в [10000; -500] · %s",
            AV.backs or 0, tostring(AV.lastWhy))
        AV.stat.TextColor3 = on and Color3.fromRGB(160, 220, 180) or Color3.fromRGB(140, 162, 190)
    end
    -- снимаем чужие движки с персонажа (свои не трогаем)
    -- ===== логика 1:1 из референса =====
    -- Оригинал (reference_script.lua):
    --   task.spawn(function() while task.wait(0.03) do
    --       local char, hrp = tbl12.Char()
    --       local void = hrp.Position.Y >= 10000 or hrp.Position.Y <= -500
    --       void = void and not ((hrp.Position - part3.Position).Magnitude < 150)
    --       if void then tbl12.Teleport(hrp, CFrame.new(0, 15, 0)) end
    --   end end)
    -- tbl12.Teleport = CFrame + сброс скоростей (ResetVelocity).
    AV.voidNow = function(hrp)
        local y = nil
        pcall(function() y = hrp.Position.Y end)
        if type(y) ~= "number" then return false end
        return (y >= 10000) or (y <= -500)
    end
    AV.portTo = function(hrp, hum, cf)
        pcall(function() if hrp.CFrame ~= cf then hrp.CFrame = cf end end)
        pcall(function() hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end)
        pcall(function() hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0) end)
        pcall(function() hrp.Velocity = Vector3.new(0, 0, 0) end)
        pcall(function() hrp.RotVelocity = Vector3.new(0, 0, 0) end)
        pcall(function()
            local st = hum:GetState()
            if st == Enum.HumanoidStateType.Physics
                or st == Enum.HumanoidStateType.FallingDown
                or st == Enum.HumanoidStateType.PlatformStanding then
                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end)
    end
    -- запасная точка, если (0,15,0) в этой карте тоже пустота: спавн карты
    AV.spawnCF = function()
        local sp = nil
        pcall(function() sp = workspace:FindFirstChildWhichIsA("SpawnLocation", true) end)
        if not sp then return nil end
        local cf = nil
        pcall(function() cf = sp.CFrame + Vector3.new(0, 10, 0) end)
        return cf
    end
    AV.check = function()
        local char = player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum and hum.Health > 0) then return end
        local handsOff = false
        pcall(function() handsOff = flyEnabled or activeTeleport or followPlayer or spectatingPlayer or activeStraightTeleport end)
        if handsOff then return end
        if not AV.voidNow(hrp) then
            AV.tries = 0
            return
        end
        local now = tick()
        if now - (AV.lastT or 0) < 0.12 then return end
        AV.lastT = now
        AV.tries = (AV.tries or 0) + 1
        local cf = AV.SAFE
        if AV.tries >= 3 then
            cf = AV.spawnCF() or AV.SAFE
        end
        AV.portTo(hrp, hum, cf)
        AV.backs = (AV.backs or 0) + 1
        AV.lastWhy = (AV.tries >= 3) and "на спавн" or "вверх 0,15,0"
        AV.refresh()
    end
    AV.refresh()
    AV.btn.MouseButton1Click:Connect(function()
        AV.on = not AV.on
        AV.tries = 0
        AV.lastT = 0
        AV.refresh()
        print(string.format("[AntiVoid] %s", AV.on and "ON" or "OFF"))
    end)
    pcall(function()
        player.CharacterAdded:Connect(function()
            AV.tries = 0
            AV.lastT = 0
        end)
    end)
    -- цикл как в референсе: каждые 0.03 с
    task.spawn(function()
        while true do
            task.wait(0.03)
            if AV.on then pcall(AV.check) end
        end
    end)
    -- ============ ANTI EXPLOSION ============
    -- 1:1 из референса (reference_script.lua):
    --   workspace.ChildAdded:Connect(function(child)
    --       local char, hrp, hum = tbl12.Char()
    --       if child.Name == "Part" and tbl8.AntiExplosion and hrp and hum then
    --           if (child.Position - hrp.Position).Magnitude <= 20 then
    --               hrp.Anchored = true
    --               task.wait(0.02)
    --               if not hum.SeatPart then hum.Sit = false end
    --               for _, p in pairs(char:QueryDescendants("#RagdollLimbPart")) do
    --                   p.CanCollide = false
    --               end
    --               tbl12.ResetVelocity(hrp)
    --               hrp.Anchored = false
    --           end
    --       end
    --   end)
    -- tbl12.ResetVelocity = AssemblyAngularVelocity/AssemblyLinearVelocity в zero.
    AE = { on = false, blocked = 0, busy = false, lastWhy = "-" }
    makeGroupBox(pageProtect, 672, 124, "Anti Explosion", "shield")
    AE.btn = Instance.new("TextButton")
    AE.btn.Name = "AntiExplosionBtn"
    AE.btn.Position = UDim2.new(0, 7, 0, 716)
    AE.btn.Size = UDim2.new(1, -14, 0, 30)
    AE.btn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    AE.btn.BorderSizePixel = 0
    AE.btn.Text = "Anti Explosion: OFF"
    AE.btn.TextColor3 = Color3.fromRGB(178, 198, 220)
    AE.btn.Font = Enum.Font.Code
    AE.btn.TextSize = 12
    AE.btn.AutoButtonColor = false
    AE.btn.AutoLocalize = false
    AE.btn.Parent = pageProtect
    Instance.new("UICorner", AE.btn).CornerRadius = UDim.new(0, 6)
    AE.st = Instance.new("UIStroke")
    AE.st.Color = Color3.fromRGB(40, 44, 52)
    AE.st.Thickness = 1
    AE.st.Parent = AE.btn
    AE.stat = Instance.new("TextLabel")
    AE.stat.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    AE.stat.BorderSizePixel = 0
    AE.stat.Position = UDim2.new(0, 7, 0, 752)
    AE.stat.Size = UDim2.new(1, -14, 0, 22)
    AE.stat.Font = Enum.Font.Code
    AE.stat.TextSize = 11
    AE.stat.TextColor3 = Color3.fromRGB(140, 162, 190)
    AE.stat.TextXAlignment = Enum.TextXAlignment.Left
    AE.stat.AutoLocalize = false
    AE.stat.Text = "  сработало: 0 · радиус 20"
    AE.stat.Parent = pageProtect
    Instance.new("UICorner", AE.stat).CornerRadius = UDim.new(0, 4)
    AE.hint = Instance.new("TextLabel")
    AE.hint.BackgroundTransparency = 1
    AE.hint.Position = UDim2.new(0, 7, 0, 778)
    AE.hint.Size = UDim2.new(1, -14, 0, 44)
    AE.hint.Font = Enum.Font.Code
    AE.hint.TextSize = 10
    AE.hint.TextWrapped = true
    AE.hint.TextXAlignment = Enum.TextXAlignment.Left
    AE.hint.TextYAlignment = Enum.TextYAlignment.Top
    AE.hint.TextColor3 = Color3.fromRGB(140, 162, 190)
    AE.hint.AutoLocalize = false
    AE.hint.Text = "Из референса: новая часть с именем \"Part\" в 20 студах от тебя -> RootPart на 0.02 с якорится, сбрасываются скорости, отключается коллизия у #RagdollLimbPart. Тебя не отбрасывает взрывом."
    AE.hint.Parent = pageProtect
    AE.refresh = function()
        local on = AE.on
        pcall(function()
            AE.btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
            AE.st.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        end)
        AE.btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        AE.btn.Text = on and "Anti Explosion: ON" or "Anti Explosion: OFF"
        AE.stat.Text = string.format("  сработало: %d · радиус 20 · %s", AE.blocked or 0, tostring(AE.lastWhy))
        AE.stat.TextColor3 = on and Color3.fromRGB(160, 220, 180) or Color3.fromRGB(140, 162, 190)
    end
    -- tbl12.ResetVelocity
    AE.resetVelocity = function(part)
        if not part then return end
        pcall(function()
            if part.AssemblyAngularVelocity ~= Vector3.zero then
                part.AssemblyAngularVelocity = Vector3.zero
            end
        end)
        pcall(function()
            if part.AssemblyLinearVelocity ~= Vector3.zero then
                part.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end
    -- char:QueryDescendants("#RagdollLimbPart") с фолбэком на CollectionService
    AE.ragdollLimbs = function(char)
        local out = {}
        pcall(function()
            local q = char:QueryDescendants("#RagdollLimbPart")
            if q then
                for _, p in ipairs(q) do out[#out + 1] = p end
            end
        end)
        if #out == 0 then
            pcall(function()
                local cs = game:GetService("CollectionService")
                for _, p in ipairs(cs:GetTagged("RagdollLimbPart")) do
                    if p:IsDescendantOf(char) then out[#out + 1] = p end
                end
            end)
        end
        return out
    end
    AE.handle = function(child)
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not (hrp and hum) then return end
        local d = math.huge
        pcall(function() d = (child.Position - hrp.Position).Magnitude end)
        if d > 20 then return end
        if AE.busy then return end
        AE.busy = true
        pcall(function() hrp.Anchored = true end)
        task.wait(0.02)
        pcall(function()
            if not hum.SeatPart then hum.Sit = false end
        end)
        for _, p in ipairs(AE.ragdollLimbs(char)) do
            pcall(function() p.CanCollide = false end)
        end
        AE.resetVelocity(hrp)
        pcall(function() hrp.Anchored = false end)
        AE.busy = false
        AE.blocked = (AE.blocked or 0) + 1
        AE.lastWhy = string.format("часть в %.0f ст.", d)
        AE.refresh()
    end
    AE.refresh()
    AE.btn.MouseButton1Click:Connect(function()
        AE.on = not AE.on
        AE.refresh()
        print(string.format("[AntiExplosion] %s", AE.on and "ON" or "OFF"))
    end)
    workspace.ChildAdded:Connect(function(child)
        if not AE.on then return end
        if child.Name ~= "Part" then return end
        task.spawn(function() pcall(AE.handle, child) end)
    end)

    -- ============ ANTI KICK ============
    -- Логика из референса (AntiKick): игра кикает через детекторы
    -- PlayerCharacterLocationDetector ("Resonance"), которые сервер
    -- привязывает к игроку. Мы отводим такие детекторы от себя, гасим у них
    -- CanTouch/CanQuery, а у своей RagdollTouchedHitbox отключаем касания —
    -- тогда сработать детекции гораздо тяжелее. Плюс, если исполнитель умеет
    -- hookfunction, перехватываем локальные вызовы Kick.
    AK = { on = false, moved = 0, blocked = 0, hooked = false, near = 0 }
    AK.seen = setmetatable({}, { __mode = "k" })
    makeGroupBox(pageProtect, 324, 150, "Anti Kick", "shield")
    AK.btn = Instance.new("TextButton")
    AK.btn.Name = "AntiKickBtn"
    AK.btn.Position = UDim2.new(0, 7, 0, 368)
    AK.btn.Size = UDim2.new(1, -14, 0, 30)
    AK.btn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    AK.btn.BorderSizePixel = 0
    AK.btn.Text = "Anti Kick: OFF"
    AK.btn.TextColor3 = Color3.fromRGB(178, 198, 220)
    AK.btn.Font = Enum.Font.Code
    AK.btn.TextSize = 12
    AK.btn.AutoButtonColor = false
    AK.btn.AutoLocalize = false
    AK.btn.Parent = pageProtect
    Instance.new("UICorner", AK.btn).CornerRadius = UDim.new(0, 6)
    AK.st = Instance.new("UIStroke")
    AK.st.Color = Color3.fromRGB(40, 44, 52)
    AK.st.Thickness = 1
    AK.st.Parent = AK.btn
    AK.stat = Instance.new("TextLabel")
    AK.stat.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    AK.stat.BorderSizePixel = 0
    AK.stat.Position = UDim2.new(0, 7, 0, 404)
    AK.stat.Size = UDim2.new(1, -14, 0, 22)
    AK.stat.Font = Enum.Font.Code
    AK.stat.TextSize = 11
    AK.stat.TextColor3 = Color3.fromRGB(140, 162, 190)
    AK.stat.TextXAlignment = Enum.TextXAlignment.Left
    AK.stat.AutoLocalize = false
    AK.stat.Text = "  детекторов: 0 · kick-хук: нет"
    AK.stat.Parent = pageProtect
    Instance.new("UICorner", AK.stat).CornerRadius = UDim.new(0, 4)
    AK.hint = Instance.new("TextLabel")
    AK.hint.BackgroundTransparency = 1
    AK.hint.Position = UDim2.new(0, 7, 0, 432)
    AK.hint.Size = UDim2.new(1, -14, 0, 36)
    AK.hint.Font = Enum.Font.Code
    AK.hint.TextSize = 10
    AK.hint.TextWrapped = true
    AK.hint.TextXAlignment = Enum.TextXAlignment.Left
    AK.hint.TextYAlignment = Enum.TextYAlignment.Top
    AK.hint.TextColor3 = Color3.fromRGB(140, 162, 190)
    AK.hint.AutoLocalize = false
    AK.hint.Text = "Гасит CanTouch/CanQuery у детекторов рядом с тобой и у своей RagdollTouchedHitbox (только локальные свойства, ничего не перемещается). Плюс блокировка локальных Kick-вызовов."
    AK.hint.Parent = pageProtect
    AK.refresh = function()
        local on = AK.on
        AK.btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        AK.st.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        AK.btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        AK.btn.Text = on and "Anti Kick: ON" or "Anti Kick: OFF"
        AK.stat.Text = string.format("  детекторов: %d · убрано: %d · kick-хук: %s",
            AK.near or 0, AK.moved or 0, AK.hooked and "да" or "нет")
        AK.stat.TextColor3 = on and Color3.fromRGB(160, 220, 180) or Color3.fromRGB(140, 162, 190)
    end
    -- Только локальные свойства (флаги не реплицируются на сервер).
    -- НИКАКОГО переноса CFrame: у частей, которыми владеет наш клиент,
    -- перемещение реплицируется — сервер видел «детектор переехал» и, судя
    -- по всему, включал свою реакцию (персонаж становился невидимым).
    AK.neutralize = function(part)
        local ok = pcall(function()
            part.CanTouch = false
            part.CanCollide = false
            part.CanQuery = false
            part.CastShadow = false
            part.Transparency = 1
        end)
        if ok and not (AK.seen and AK.seen[part]) then
            if AK.seen then AK.seen[part] = true end
            AK.moved = AK.moved + 1
        end
        return ok
    end
    -- своя RagdollTouchedHitbox не должна ничего задевать
    AK.quietHitbox = function()
        local ch = player.Character
        if not ch then return end
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") and (d.Name == "RagdollTouchedHitbox" or string.find(d.Name, "Hitbox") ~= nil) then
                if d.CanTouch ~= false then
                    pcall(function()
                        d.CanTouch = false
                        d.CanQuery = false
                    end)
                end
            end
        end
    end
    -- перехват локальных Kick (работает только там, где исполнитель даёт hookfunction)
    AK.hook = function()
        if AK.hooked then return true end
        local ok = pcall(function()
            local hookfn = hookfunction
            if type(hookfn) ~= "function" then error("нет hookfunction") end
            hookfn(player.Kick, function(_, msg)
                AK.blocked = AK.blocked + 1
                print("[AntiKick] локальный Kick заблокирован: " .. tostring(msg))
                AK.refresh()
            end)
        end)
        AK.hooked = ok
        if not ok then
            print("[AntiKick] hookfunction недоступен — остаётся защита от детекторов")
        end
        return ok
    end
    task.spawn(function()
        local tickScan = 0
        local deepAt = 0
        while true do
            task.wait(0.1)
            if AK.on then
                pcall(AK.quietHitbox)
                if tick() - tickScan > 0.4 then
                    tickScan = tick()
                    local ch = player.Character
                    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                    local near = 0
                    local myName = player.Name
                    pcall(function()
                        local function handle(d)
                            if d.Name ~= "PlayerCharacterLocationDetector" then return end
                            -- никогда не трогаем части, которые лежат в чьём-то персонаже
                            local okModel, model = pcall(function()
                                return d:FindFirstAncestorOfClass("Model")
                            end)
                            if okModel and model then
                                local okPl, pl = pcall(function() return Players:GetPlayerFromCharacter(model) end)
                                if okPl and pl then return end
                            end
                            local assigned = nil
                            pcall(function() assigned = d:GetAttribute("CurrentlyAssignedTo") end)
                            local close = false
                            if hrp and d.Position then
                                local ok, dist = pcall(function()
                                    return (d.Position - hrp.Position).Magnitude
                                end)
                                close = ok and dist and dist < 60
                            end
                            if assigned == myName or close then
                                near = near + 1
                                if AK.neutralize(d) then
                                    print("[AntiKick] детектор обезврежен (assigned=" ..
                                        tostring(assigned) .. ")")
                                end
                            end
                        end
                        -- быстрый скан: дети workspace и их дети
                        for _, d in ipairs(workspace:GetChildren()) do
                            handle(d)
                            for _, c2 in ipairs(d:GetChildren()) do
                                handle(c2)
                            end
                        end
                        -- раз в ~4 c — полный обход на случай, если детекторы глубже
                        if deepAt and (tick() - deepAt) > 4 then
                            deepAt = tick()
                            for _, d in ipairs(workspace:GetDescendants()) do
                                handle(d)
                            end
                        end
                    end)
                    AK.near = near
                    AK.refresh()
                end
            end
        end
    end)
    AK.btn.MouseButton1Click:Connect(function()
        AK.on = not AK.on
        if AK.on then
            pcall(AK.hook)
            pcall(AK.quietHitbox)
            notifySelf("включил Anti Kick")
        else
            notifySelf("выключил Anti Kick")
        end
        print(string.format("[AntiKick] on=%s hooked=%s", tostring(AK.on), tostring(AK.hooked)))
        AK.refresh()
    end)
    AK.refresh()

    -- ============ GRABS: сверток Void / Kill ============
    local grabSel = { void = false, kill = false }
    local grabExpanded = false
    local grabBox = Instance.new("TextButton")
    grabBox.Name = "GrabBox"
    grabBox.Position = UDim2.new(0, 7, 0, 7)
    grabBox.Size = UDim2.new(1, -14, 0, 36)
    grabBox.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    grabBox.BorderSizePixel = 0
    grabBox.Text = ""
    grabBox.AutoButtonColor = false
    grabBox.AutoLocalize = false
    grabBox.Parent = pageGrabs
    Instance.new("UICorner", grabBox).CornerRadius = UDim.new(0, 6)
    local grabBoxStroke = Instance.new("UIStroke")
    grabBoxStroke.Color = Color3.fromRGB(40, 44, 52)
    grabBoxStroke.Thickness = 1
    grabBoxStroke.Parent = grabBox
    local grabTitle = Instance.new("TextLabel")
    grabTitle.BackgroundTransparency = 1
    grabTitle.Position = UDim2.new(0, 12, 0, 0)
    grabTitle.Size = UDim2.new(1, -60, 1, 0)
    grabTitle.Font = Enum.Font.Code
    grabTitle.TextSize = 15
    grabTitle.RichText = true
    grabTitle.Text = "<b>Grab Actions</b>"
    grabTitle.TextColor3 = SC_FONT
    grabTitle.TextXAlignment = Enum.TextXAlignment.Left
    grabTitle.ZIndex = 2
    grabTitle.AutoLocalize = false
    grabTitle.Parent = grabBox
    local grabModeLbl = Instance.new("TextLabel")
    grabModeLbl.BackgroundTransparency = 1
    grabModeLbl.AnchorPoint = Vector2.new(1, 0.5)
    grabModeLbl.Position = UDim2.new(1, -34, 0.5, 0)
    grabModeLbl.Size = UDim2.new(0, 90, 0, 16)
    grabModeLbl.Font = Enum.Font.Code
    grabModeLbl.TextSize = 12
    grabModeLbl.Text = "OFF"
    grabModeLbl.TextColor3 = Color3.fromRGB(140, 162, 190)
    grabModeLbl.TextXAlignment = Enum.TextXAlignment.Right
    grabModeLbl.ZIndex = 2
    grabModeLbl.AutoLocalize = false
    grabModeLbl.Parent = grabBox
    local grabChev = makeIcon(grabBox, "chevron-down", 16, Color3.fromRGB(178, 198, 220), 0.25)
    if grabChev then
        grabChev.AnchorPoint = Vector2.new(1, 0.5)
        grabChev.Position = UDim2.new(1, -10, 0.5, 0)
        grabChev.Rotation = -90
        grabChev.ZIndex = 2
    end
    -- hideChk=true — кнопка-режим без галочки (Void/Kill в референсе);
    -- без флага галочка есть (её используют Line Lags / Crazy Lags)
    local function makeGrabOption(name, y, hideChk)
        local b = Instance.new("TextButton")
        b.Name = name .. "Btn"
        b.Position = UDim2.new(0, 7, 0, y)
        b.Size = UDim2.new(1, -14, 0, 30)
        b.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
        b.BorderSizePixel = 0
        b.Text = name
        b.TextColor3 = Color3.fromRGB(178, 198, 220)
        b.Font = Enum.Font.Code
        b.TextSize = 12
        b.AutoButtonColor = false
        b.Visible = false
        b.AutoLocalize = false
        b.Parent = pageGrabs
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local st = Instance.new("UIStroke")
        st.Color = Color3.fromRGB(40, 44, 52)
        st.Thickness = 1
        st.Parent = b
        if hideChk then
            return b, st, nil, nil, nil
        end
        local chk = Instance.new("Frame")
        chk.Name = "Check"
        chk.AnchorPoint = Vector2.new(1, 0.5)
        chk.Position = UDim2.new(1, -10, 0.5, 0)
        chk.Size = UDim2.new(0, 16, 0, 16)
        chk.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
        chk.BorderSizePixel = 0
        chk.ZIndex = 3
        chk.AutoLocalize = false
        chk.Parent = b
        Instance.new("UICorner", chk).CornerRadius = UDim.new(0, 4)
        local chkSt = Instance.new("UIStroke")
        chkSt.Color = Color3.fromRGB(40, 44, 52)
        chkSt.Thickness = 1
        chkSt.Parent = chk
        local tickLbl = Instance.new("TextLabel")
        tickLbl.BackgroundTransparency = 1
        tickLbl.Size = UDim2.new(1, 0, 1, 0)
        tickLbl.Font = Enum.Font.Code
        tickLbl.TextSize = 13
        tickLbl.Text = "✓"
        tickLbl.TextColor3 = Color3.fromRGB(120, 240, 160)
        tickLbl.Visible = false
        tickLbl.ZIndex = 4
        tickLbl.AutoLocalize = false
        tickLbl.Parent = chk
        return b, st, chk, chkSt, tickLbl
    end
    local voidBtn, voidStroke, voidChk, voidChkSt, voidTick = makeGrabOption("Void", 47)
    local killBtn, killStroke, killChk, killChkSt, killTick = makeGrabOption("Kill", 81)
    local function refreshGrabUI()
        local onV = grabSel.void
        local onK = grabSel.kill
        voidBtn.BackgroundColor3 = onV and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        voidStroke.Color = onV and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        voidBtn.TextColor3 = onV and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        voidChk.BackgroundColor3 = onV and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        voidChkSt.Color = onV and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        voidTick.Visible = onV
        killBtn.BackgroundColor3 = onK and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        killStroke.Color = onK and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        killBtn.TextColor3 = onK and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        killChk.BackgroundColor3 = onK and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        killChkSt.Color = onK and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        killTick.Visible = onK
        if onV and onK then
            grabModeLbl.Text = "Void+Kill"
            grabModeLbl.TextColor3 = Color3.fromRGB(120, 240, 160)
        elseif onV then
            grabModeLbl.Text = "Void"
            grabModeLbl.TextColor3 = Color3.fromRGB(120, 240, 160)
        elseif onK then
            grabModeLbl.Text = "Kill"
            grabModeLbl.TextColor3 = Color3.fromRGB(120, 240, 160)
        else
            grabModeLbl.Text = "OFF"
            grabModeLbl.TextColor3 = Color3.fromRGB(140, 162, 190)
        end
    end
    grabBox.MouseButton1Click:Connect(function()
        grabExpanded = not grabExpanded
        voidBtn.Visible = grabExpanded
        killBtn.Visible = grabExpanded
        if grabChev then
            grabChev.Rotation = grabExpanded and 0 or -90
        end
    end)
    voidBtn.MouseButton1Click:Connect(function()
        grabSel.void = not grabSel.void
        if grabSel.void then notifySelf("включил Void") end
        refreshGrabUI()
    end)
    killBtn.MouseButton1Click:Connect(function()
        grabSel.kill = not grabSel.kill
        if grabSel.kill then notifySelf("включил Kill") end
        refreshGrabUI()
    end)

    -- ==== LINE LAGS + CRAZY LAGS: галочки + СЛАЙДЕРЫ (тянуть мышкой) ====
    -- локальных переменных в setupJokesPage в обрез (200) — всё в таблице lagUI
    local lagUI = {}
    lagUI.sl = {}
    lagUI.clamp = function(v, a, b)
        if v < a then return a end
        if v > b then return b end
        return v
    end

    -- перетаскиваемая полоса: track + fill + knob + значение
    lagUI.makeSlider = function(kind, y, txt, minV, maxV, isInt, withChk)
        local d = {}
        d.kind = kind
        d.min = minV
        d.max = maxV
        d.int = isInt
        d.drag = false
        d.row = Instance.new("Frame")
        d.row.Name = "SliderRow_" .. kind
        d.row.Position = UDim2.new(0, 7, 0, y)
        d.row.Size = UDim2.new(1, -14, 0, 30)
        d.row.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
        d.row.BorderSizePixel = 0
        d.row.Parent = pageGrabs
        Instance.new("UICorner", d.row).CornerRadius = UDim.new(0, 6)
        local rst = Instance.new("UIStroke")
        rst.Color = Color3.fromRGB(40, 44, 52)
        rst.Thickness = 1
        rst.Parent = d.row
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.Size = UDim2.new(0, 106, 1, 0)
        lbl.Font = Enum.Font.Code
        lbl.TextSize = 12
        lbl.Text = txt
        lbl.TextColor3 = Color3.fromRGB(178, 198, 220)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.AutoLocalize = false
        lbl.Parent = d.row
        d.track = Instance.new("Frame")
        d.track.Name = "SliderTrack"
        d.track.Position = UDim2.new(0, 122, 0.5, -3)
        d.track.Size = UDim2.new(1, -180, 0, 6)
        d.track.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        d.track.BorderSizePixel = 0
        d.track.Parent = d.row
        Instance.new("UICorner", d.track).CornerRadius = UDim.new(1, 0)
        d.fill = Instance.new("Frame")
        d.fill.Size = UDim2.new(0.5, 0, 1, 0)
        d.fill.BackgroundColor3 = Color3.fromRGB(120, 240, 160)
        d.fill.BorderSizePixel = 0
        d.fill.Parent = d.track
        Instance.new("UICorner", d.fill).CornerRadius = UDim.new(1, 0)
        d.val = Instance.new("TextLabel")
        d.val.Name = "SliderValue"
        d.val.AnchorPoint = Vector2.new(1, 0.5)
        d.val.Position = UDim2.new(1, withChk and -34 or -10, 0.5, 0)
        d.val.Size = UDim2.new(0, 44, 0, 16)
        d.val.BackgroundTransparency = 1
        d.val.Font = Enum.Font.Code
        d.val.TextSize = 13
        d.val.Text = "0"
        d.val.TextColor3 = Color3.fromRGB(245, 245, 245)
        d.val.TextXAlignment = Enum.TextXAlignment.Right
        d.val.AutoLocalize = false
        d.val.Parent = d.row
        -- зона захвата: тянем в любом месте строки справа от подписи
        d.zone = Instance.new("TextButton")
        d.zone.Name = "SliderZone_" .. kind
        d.zone.Position = UDim2.new(0, 108, 0, 0)
        d.zone.Size = UDim2.new(1, withChk and -140 or -108, 1, 0)
        d.zone.BackgroundTransparency = 1
        d.zone.Text = ""
        d.zone.AutoButtonColor = false
        d.zone.ZIndex = 5
        d.zone.AutoLocalize = false
        d.zone.Parent = d.row
        lagUI.sl[kind] = d
        d.zone.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                d.drag = true
                lagUI.slideTo(kind, inp.Position.X)
            end
        end)
        d.zone.InputChanged:Connect(function(inp)
            if d.drag and inp.UserInputType == Enum.UserInputType.MouseMovement then
                lagUI.slideTo(kind, inp.Position.X)
            end
        end)
        d.zone.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                d.drag = false
            end
        end)
        if withChk then
            d.on = false
            d.chk = Instance.new("TextButton")
            d.chk.Name = "Check"
            d.chk.AnchorPoint = Vector2.new(1, 0.5)
            d.chk.Position = UDim2.new(1, -10, 0.5, 0)
            d.chk.Size = UDim2.new(0, 16, 0, 16)
            d.chk.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
            d.chk.BorderSizePixel = 0
            d.chk.Text = ""
            d.chk.AutoButtonColor = false
            d.chk.ZIndex = 7
            d.chk.AutoLocalize = false
            d.chk.Parent = d.row
            Instance.new("UICorner", d.chk).CornerRadius = UDim.new(0, 4)
            d.chkSt = Instance.new("UIStroke")
            d.chkSt.Color = Color3.fromRGB(40, 44, 52)
            d.chkSt.Thickness = 1
            d.chkSt.Parent = d.chk
            d.tick = Instance.new("TextLabel")
            d.tick.BackgroundTransparency = 1
            d.tick.Size = UDim2.new(1, 0, 1, 0)
            d.tick.Font = Enum.Font.Code
            d.tick.TextSize = 13
            d.tick.Text = "✓"
            d.tick.TextColor3 = Color3.fromRGB(120, 240, 160)
            d.tick.Visible = false
            d.tick.ZIndex = 8
            d.tick.AutoLocalize = false
            d.tick.Parent = d.chk
            d.chk.MouseButton1Click:Connect(function()
                d.on = not d.on
                if d.onToggle then d.onToggle(d.on) end
                if GRAB_TUNE and GRAB_TUNE.refresh then GRAB_TUNE.refresh() end
            end)
        end
        return d
    end

    lagUI.applySlider = function(kind)
        local d = lagUI.sl[kind]
        if not d then return end
        local v
        if kind == "strength" then
            v = lineLagStrength
        elseif kind == "speed" then
            v = crazyLagSpeed
        else
            v = GRAB_TUNE.power
        end
        local frac = lagUI.clamp((v - d.min) / (d.max - d.min), 0, 1)
        d.fill.Size = UDim2.new(frac, 0, 1, 0)
        if d.int then
            d.val.Text = tostring(math.floor(v + 0.5))
        else
            d.val.Text = string.format("%.2f", v)
        end
    end

    lagUI.slideTo = function(kind, mouseX)
        local d = lagUI.sl[kind]
        if not d then return end
        local abs = d.track.AbsolutePosition
        local w = d.track.AbsoluteSize.X
        if not abs or not w or w <= 0 then return end
        local frac = lagUI.clamp((mouseX - abs.X) / w, 0, 1)
        local v = d.min + frac * (d.max - d.min)
        if kind == "power" then
            GRAB_TUNE.power = lagUI.clamp(math.floor(v + 0.5), d.min, d.max)
        elseif d.int then
            lineLagStrength = lagUI.clamp(math.floor(v + 0.5), d.min, d.max)
        else
            crazyLagSpeed = lagUI.clamp(math.floor(v * 100 + 0.5) / 100, d.min, d.max)
        end
        lagUI.applySlider(kind)
    end

    -- ---- LINE LAGS ----
    makeGroupBox(pageGrabs, 119, 118, "Line Lags", "activity")
    lagUI.btn, lagUI.st, lagUI.chk, lagUI.chkSt, lagUI.tick = makeGrabOption("Line-Lag Server", 163)
    lagUI.btn.Visible = true
    lagUI.makeSlider("strength", 197, "Lag Strength", 1, 11, true)
    local function refreshLagUI()
        local on = lineLagOn
        lagUI.btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        lagUI.st.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        lagUI.btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        lagUI.chk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        lagUI.chkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        lagUI.tick.Visible = on
        if lagUI.uRefresh then lagUI.uRefresh() end
    end
    lagUI.btn.MouseButton1Click:Connect(function()
        lineLagOn = not lineLagOn
        if lineLagOn then notifySelf("запуск лагов") end
        print(string.format("[Lags] on=%s strength=%d", tostring(lineLagOn), lineLagStrength))
        if not lineLagOn then
            -- референс при выключении шлёт пустой CreateGrabLine (сброс линии)
            task.delay(0.1, function()
                if lineLagRemote then
                    pcall(function() lineLagRemote:FireServer() end)
                end
            end)
        end
        refreshLagUI()
    end)
    refreshLagUI()

    -- ---- CRAZY LAGS: спам линии на всех игроков сервера ----
    makeGroupBox(pageGrabs, 245, 118, "Crazy Lags", "zap")
    lagUI.cBtn, lagUI.cSt, lagUI.cChk, lagUI.cChkSt, lagUI.cTick = makeGrabOption("Crazy Lags", 289)
    lagUI.cBtn.Visible = true
    lagUI.makeSlider("speed", 323, "Speed (sec)", 0, 0.5, false)
    lagUI.cRefresh = function()
        local on = crazyLagOn
        lagUI.cBtn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        lagUI.cSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        lagUI.cBtn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        lagUI.cChk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        lagUI.cChkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        lagUI.cTick.Visible = on
        lagUI.applySlider("speed")
        if lagUI.uRefresh then lagUI.uRefresh() end
    end
    lagUI.cBtn.MouseButton1Click:Connect(function()
        crazyLagOn = not crazyLagOn
        if crazyLagOn then notifySelf("включил Crazy Lags") end
        print(string.format("[Crazy] on=%s speed=%.2f", tostring(crazyLagOn), crazyLagSpeed))
        lagUI.cRefresh()
    end)
    lagUI.applySlider("strength")
    lagUI.cRefresh()

    -- ---- GRAB TUNE: сила броска (1..10000) + дальность линии (1..15) ----
    -- в setupJokesPage лимит на локальные переменные (200) — всё держим в GRAB_TUNE
    GRAB_TUNE = { power = 300, heldFolder = nil, heldPart = nil, heldAt = 0,
        throwOn = false, lineOn = false, lineDist = 60 }
    makeGroupBox(pageGrabs, 510, 160, "Grab Tune", "hand-grab")
    lagUI.makeSlider("power", 554, "Throw Power", 1, 10000, true, true)
    -- вместо слайдера — просто кнопка «бесконечная линия» с галочкой.
    -- Включил: держим DragPart на любой дистанции по взгляду (колесо мыши
    -- отдаляет/приближает без верхнего предела), 1 = как в игре.
    GRAB_TUNE.lineBtn, GRAB_TUNE.lineSt, GRAB_TUNE.lineChk, GRAB_TUNE.lineChkSt, GRAB_TUNE.lineTick =
        makeGrabOption("InfiniteLine", 588)
    GRAB_TUNE.lineBtn.Visible = true
    GRAB_TUNE.lineBtn.Text = "∞ Бесконечная линия"
    GRAB_TUNE.refresh = function()
        local d = lagUI.sl.power
        if d and d.chk then
            local on = GRAB_TUNE.throwOn
            d.chk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
            d.chkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
            d.tick.Visible = on
        end
        local onL = GRAB_TUNE.lineOn
        GRAB_TUNE.lineBtn.BackgroundColor3 = onL and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        GRAB_TUNE.lineSt.Color = onL and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        GRAB_TUNE.lineBtn.TextColor3 = onL and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        GRAB_TUNE.lineChk.BackgroundColor3 = onL and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        GRAB_TUNE.lineChkSt.Color = onL and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        GRAB_TUNE.lineTick.Visible = onL
        if onL then
            GRAB_TUNE.lineBtn.Text = string.format("∞ Линия: %d", math.floor(GRAB_TUNE.lineDist or 60))
        else
            GRAB_TUNE.lineBtn.Text = "∞ Бесконечная линия"
        end
    end
    lagUI.sl.power.onToggle = function(on)
        GRAB_TUNE.throwOn = on
        GRAB_TUNE.refresh()
        notifySelf(on and ("включил Throw " .. tostring(GRAB_TUNE.power)) or "выключил Throw")
        print(string.format("[Throw] on=%s power=%d", tostring(on), GRAB_TUNE.power))
    end
    GRAB_TUNE.lineBtn.MouseButton1Click:Connect(function()
        GRAB_TUNE.lineOn = not GRAB_TUNE.lineOn
        if GRAB_TUNE.lineOn then
            GRAB_TUNE.lineReset(GRAB_TUNE.heldFolder)   -- с игровой длины, а не с прошлой
        else
            GRAB_TUNE.lineTeardown()  -- вернуть оригинальный AlignPosition
        end
        GRAB_TUNE.refresh()
        notifySelf(GRAB_TUNE.lineOn and "включил бесконечную линию" or "выключил бесконечную линию")
        print(string.format("[Line] on=%s dist=%d", tostring(GRAB_TUNE.lineOn), math.floor(GRAB_TUNE.lineDist or 60)))
    end)
    -- колесо мыши: дистанция линии без верхнего предела
    UserInputService.InputChanged:Connect(function(inp)
        if inp.UserInputType ~= Enum.UserInputType.MouseWheel then return end
        if not GRAB_TUNE.lineOn then return end
        local z = 0
        pcall(function() z = inp.Position.Z end)
        if z == 0 then z = 1 end
        local d = GRAB_TUNE.lineDist or 60
        if z > 0 then
            d = d * 1.35
        else
            d = math.max(4, d / 1.35)
        end
        GRAB_TUNE.lineDist = d
        GRAB_TUNE.refresh()
    end)
    GRAB_TUNE.hint = Instance.new("TextLabel")
    GRAB_TUNE.hint.BackgroundTransparency = 1
    GRAB_TUNE.hint.Position = UDim2.new(0, 12, 0, 620)
    GRAB_TUNE.hint.Size = UDim2.new(1, -24, 0, 40)
    GRAB_TUNE.hint.Font = Enum.Font.Code
    GRAB_TUNE.hint.TextSize = 10
    GRAB_TUNE.hint.TextWrapped = true
    GRAB_TUNE.hint.TextXAlignment = Enum.TextXAlignment.Left
    GRAB_TUNE.hint.TextYAlignment = Enum.TextYAlignment.Top
    GRAB_TUNE.hint.TextColor3 = Color3.fromRGB(140, 162, 190)
    GRAB_TUNE.hint.AutoLocalize = false
    GRAB_TUNE.hint.Text = "Throw Power — сила броска по ПКМ, пока держишь предмет (свои части и то, что приварено к тебе, пропускается). ∞ Бесконечная линия — держи объект по взгляду на любой дистанции, колесо мыши отдаляет/приближает."
    GRAB_TUNE.hint.Parent = pageGrabs
    -- какую часть реально бросаем: НЕ нашу собственную и не в одной с нами
    -- сборке. Иначе BodyVelocity улетал в нашу руку/HRP (игрушка приварена
    -- к персонажу) — и меня тепало под землю до перезахода.
    -- «это часть моего персонажа» — вот такое не бросаем НИКОГДА
    GRAB_TUNE.myBodyPart = function(part)
        if not part then return true end
        local myChar = player.Character
        if not myChar then return false end
        return part:IsDescendantOf(myChar)
    end
    -- «объект сейчас в одной сборке со мной» (приварен к руке, пока держу):
    -- это НЕ повод отказываться от броска, а повод дождаться, пока игра отпустит
    GRAB_TUNE.sameAssembly = function(part)
        if not part then return false end
        local myChar = player.Character
        if not myChar then return false end
        local ok, same = pcall(function()
            local myHrp = myChar:FindFirstChild("HumanoidRootPart")
            return myHrp and part.AssemblyRootPart == myHrp
        end)
        return ok and same or false
    end
    GRAB_TUNE.ownPart = function(part)
        if GRAB_TUNE.myBodyPart(part) then return true end
        return GRAB_TUNE.sameAssembly(part)
    end
    GRAB_TUNE.pickPart = function(folder)
        local found = nil
        pcall(function()
            local gp = folder:FindFirstChild("GrabPart")
            local weld = gp and gp:FindFirstChild("WeldConstraint")
            if weld then
                local a = weld.Part1
                if a and a:IsA("BasePart") and not GRAB_TUNE.myBodyPart(a) then found = a end
                local b = weld.Part0
                if not found and b and b:IsA("BasePart") and not GRAB_TUNE.myBodyPart(b)
                    and b.Name ~= "GrabPart" and b.Name ~= "DragPart" then
                    found = b
                end
            end
            -- запасной путь: объект, к которому тянется линия (Constraint.Attachment*)
            if not found then
                for _, d in ipairs(folder:GetDescendants()) do
                    if d:IsA("Constraint") then
                        for _, att in ipairs({d.Attachment0, d.Attachment1}) do
                            local p = att and att.Parent
                            if p and p:IsA("BasePart") and not p:IsDescendantOf(folder)
                                and not GRAB_TUNE.myBodyPart(p) then
                                found = p
                                break
                            end
                        end
                    end
                    if found then break end
                end
            end
            if not found then
                for _, d in ipairs(folder:GetDescendants()) do
                    if d:IsA("BasePart") and d.Name ~= "GrabPart" and d.Name ~= "DragPart"
                        and d.Name ~= "DraxLineDrag" and not GRAB_TUNE.myBodyPart(d) then
                        found = d
                        break
                    end
                end
            end
        end)
        return found
    end
    -- если игра не отпустила предмет сама (нет своего броска на ПКМ),
    -- аккуратно рвём связь с моим персонажем, чтобы импульс не ушёл в меня
    GRAB_TUNE.detach = function(part)
        local myChar = player.Character
        if not myChar or not part then return end
        pcall(function()
            for _, j in ipairs(part:GetJoints()) do
                local a, b = j.Part0, j.Part1
                local other = (a == part) and b or a
                if other and other:IsDescendantOf(myChar) then
                    if j:IsA("Constraint") then
                        j.Enabled = false
                    else
                        pcall(function() j:Destroy() end)
                    end
                end
            end
        end)
        -- плюс сварки в папке хватки, которые держат объект за мою руку
        pcall(function()
            local folder = GRAB_TUNE.heldFolder
            if folder and folder.Parent then
                for _, d in ipairs(folder:GetDescendants()) do
                    if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                        local p0, p1 = d.Part0, d.Part1
                        if (p0 and p0:IsDescendantOf(myChar)) or (p1 and p1:IsDescendantOf(myChar)) then
                            pcall(function() d:Destroy() end)
                        end
                    end
                end
            end
        end)
    end
    GRAB_TUNE.throwPart = function(part)
        if not part or not part.Parent then return end
        if GRAB_TUNE.myBodyPart(part) then
            print("[Throw] пропуск: это моя собственная часть")
            return
        end
        if part.Anchored then
            print("[Throw] пропуск: часть закреплена")
            return
        end
        local power = GRAB_TUNE.power or 300
        local cam = workspace.CurrentCamera
        local dir = (cam and cam.CFrame.LookVector) or Vector3.new(0, 1, 0)
        if dir.Magnitude < 0.01 then dir = Vector3.new(0, 1, 0) end
        dir = dir.Unit
        -- Пока предмет в руках, он приварен к персонажу. Импульс в этот момент
        -- ушёл бы в мою же сборку (меня закидывало под пол), поэтому ждём, пока
        -- игра реально отпустит объект, и только тогда бросаем.
        task.spawn(function()
            for i = 1, 20 do
                task.wait(0.05)
                if i == 4 then
                    -- 0.2 c прошло, игра не отпустила — рвём связь сами
                    if GRAB_TUNE.sameAssembly(part) then
                        print("[Throw] игра не отпустила — отцепляю от себя")
                        GRAB_TUNE.detach(part)
                        task.wait(0.05)
                    end
                end
                if not part.Parent then
                    print("[Throw] объект исчез до броска")
                    return
                end
                if GRAB_TUNE.myBodyPart(part) then
                    print("[Throw] пропуск: стало частью моего персонажа")
                    return
                end
                if not GRAB_TUNE.sameAssembly(part) then
                    pcall(function()
                        local bv = Instance.new("BodyVelocity")
                        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bv.Velocity = dir * power
                        bv.Parent = part
                        task.delay(0.6, function()
                            pcall(function() bv:Destroy() end)
                        end)
                    end)
                    pcall(function() part.AssemblyLinearVelocity = dir * power end)
                    print(string.format("[Throw] power=%d part=%s", power, part.Name))
                    return
                end
            end
            print("[Throw] объект так и остался приварен ко мне — бросок отменён")
        end)
    end
    -- следим за своей хваткой: запоминаем объект, на отпускании — бросаем
    task.spawn(function()
        while true do
            task.wait(0.08)
            local folder = nil
            pcall(function()
                for _, c in ipairs(workspace:GetChildren()) do
                    if c.Name == "GrabParts" then
                        folder = c
                        break
                    end
                end
            end)
            if folder then
                if GRAB_TUNE.heldFolder ~= folder then
                    GRAB_TUNE.lineReset(folder)   -- новый предмет в руках: дефолтная длина
                end
                local part = GRAB_TUNE.pickPart(folder)
                if part then
                    GRAB_TUNE.heldPart = part
                    GRAB_TUNE.heldAt = tick()
                end
                GRAB_TUNE.heldFolder = folder
            elseif GRAB_TUNE.heldFolder then
                -- хватку отпустили: НИЧЕГО не бросаем, бросок только по ПКМ
                GRAB_TUNE.heldFolder = nil
                GRAB_TUNE.heldPart = nil
            end
        end
    end)
    -- Расширение линии как в референсе (MoreLineExtend): клонируем DragPart,
    -- переводим клону Attachment1 на его же DragAttach, ГАСИМ AlignPosition
    -- у оригинала — иначе игровой AlignPosition тянет объект обратно к руке,
    -- из-за этого и был «предел», сколько ни отдаляй.
    GRAB_TUNE.lineSetup = function(folder)
        if GRAB_TUNE.lineClone and GRAB_TUNE.lineClone.Parent then return true end
        local drag = folder:FindFirstChild("DragPart")
        if not drag then return false end
        local clone = nil
        pcall(function() clone = drag:Clone() end)
        if not clone then return false end
        pcall(function() clone.Name = "DraxLineDrag" end)
        pcall(function()
            local ap = clone:FindFirstChild("AlignPosition") or clone:FindFirstChildOfClass("AlignPosition")
            local att = clone:FindFirstChild("DragAttach")
            if ap and att then ap.Attachment1 = att end
            local ao = clone:FindFirstChild("AlignOrientation") or clone:FindFirstChildOfClass("AlignOrientation")
            if ao then ao.Enabled = false end
        end)
        pcall(function()
            local ap0 = drag:FindFirstChild("AlignPosition") or drag:FindFirstChildOfClass("AlignPosition")
            if ap0 then ap0.Enabled = false end
        end)
        clone.Parent = folder
        GRAB_TUNE.lineClone = clone
        GRAB_TUNE.lineOrigin = drag
        print("[Line] расширение активно (клон DragPart)")
        return true
    end
    GRAB_TUNE.lineTeardown = function()
        local clone = GRAB_TUNE.lineClone
        GRAB_TUNE.lineClone = nil
        if clone then pcall(function() clone:Destroy() end) end
        local drag = GRAB_TUNE.lineOrigin
        GRAB_TUNE.lineOrigin = nil
        if drag then
            pcall(function()
                local ap0 = drag:FindFirstChild("AlignPosition") or drag:FindFirstChildOfClass("AlignPosition")
                if ap0 then ap0.Enabled = true end
            end)
        end
    end
    -- новая хватка = длина линии как в игре: берём реальное расстояние
    -- камера -> DragPart в момент захвата (как в референсе: LineDistance =
    -- (clone.Position - camera.CFrame.Position).Magnitude), чтобы предмет
    -- не улетал сразу на прошлую дистанцию
    GRAB_TUNE.lineReset = function(folder)
        GRAB_TUNE.lineTeardown()
        local cam = workspace.CurrentCamera
        local drag = folder and folder:FindFirstChild("DragPart")
        local d = 60
        if cam and drag then
            local ok, v = pcall(function()
                return (drag.Position - cam.CFrame.Position).Magnitude
            end)
            if ok and v and v > 4 then d = v end
        end
        GRAB_TUNE.lineDist = d
        if GRAB_TUNE.refresh then GRAB_TUNE.refresh() end
        print(string.format("[Line] новая хватка: длина линии по умолчанию %.1f", d))
    end
    -- СИЛА БРОСКА срабатывает ТОЛЬКО по правой кнопке мыши, пока предмет в руках.
    -- На отпускание хватки не бросаем: иначе игрока откидывало просто при выпуске.
    UserInputService.InputBegan:Connect(function(inp, gpe)
        if not GRAB_TUNE.throwOn then return end
        if inp.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
        local folder = GRAB_TUNE.heldFolder
        local part = nil
        if folder and folder.Parent then
            part = GRAB_TUNE.pickPart(folder)
        end
        if not part then
            -- игра уже снесла папку хватки своим броском — берём запомненный объект
            local cached = GRAB_TUNE.heldPart
            if cached and cached.Parent and (tick() - (GRAB_TUNE.heldAt or 0)) < 3 then
                part = cached
            end
        end
        if not part then
            print("[Throw] ПКМ: нет предмета в руках")
            return
        end
        GRAB_TUNE.throwPart(part)
    end)
    -- бесконечная линия: держим DragPart на текущей дистанции по направлению взгляда
    RunService.Heartbeat:Connect(function()
        local folder = GRAB_TUNE.heldFolder
        if not folder or not folder.Parent or not GRAB_TUNE.lineOn then
            if GRAB_TUNE.lineClone then GRAB_TUNE.lineTeardown() end
            return
        end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local target = cam.CFrame.Position + cam.CFrame.LookVector * (GRAB_TUNE.lineDist or 60)
        local drag = GRAB_TUNE.lineClone
        if not drag or not drag.Parent then
            local ok = false
            pcall(function() ok = GRAB_TUNE.lineSetup(folder) end)
            drag = ok and GRAB_TUNE.lineClone or folder:FindFirstChild("DragPart")
        end
        if drag and drag:IsA("BasePart") and not GRAB_TUNE.ownPart(drag) then
            pcall(function() drag.Position = target end)
        end
    end)
    lagUI.applySlider("power")
    GRAB_TUNE.refresh()

    -- ============ ULTRA LAG (пресет + предохранитель) ============
    -- НЕ новый механизм: одна кнопка выставляет уже существующие настройки
    -- в ультра-режим, ПРОЧИСТНО СИЛЬНЕЕ чем Line-Lags + Crazy Lags вместе:
    -- Line-Lags strength поднимается за пределы бегунка (11) до OVERDRIVE
    -- strength = 20 → координата -2^(20+20) = -2^40, что в 512 раз дальше
    -- от точки, чем максимум Line-Lags (strength 11 → -2^31). Crazy Lags
    -- идёт на своих максимумах (speed 0.00 — выстрел каждый heartbeat).
    -- Поэтому Ultra = Line(20) + Crazy(0) > Line(11) + Crazy(0) вместе.
    -- Выключение возвращает то, что было до нажатия.
    -- Плюс предохранитель: если мой собственный FPS проваливается ниже
    -- 12 на 4 секунды, пресет сам выключается и пишет тост — чтобы не
    -- вылетел я сам.
    lagUI.uOn = false
    lagUI.uPrev = { strength = lineLagStrength, speed = crazyLagSpeed, lag = lineLagOn, crazy = crazyLagOn }
    lagUI.uBox = makeGroupBox(pageGrabs, 371, 152, "Ultra Lag", "zap")
    lagUI.uTitle = lagUI.uBox:FindFirstChildOfClass("TextLabel")
    if lagUI.uTitle then
        lagUI.uTitle.TextColor3 = Color3.fromRGB(255, 70, 70)
    end
    lagUI.uBtn, lagUI.uBtnSt, lagUI.uChk, lagUI.uChkSt, lagUI.uTick = makeGrabOption("Ultra Lag", 415)
    lagUI.uBtn.Visible = true
    lagUI.uBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
    lagUI.uBtnSt.Color = Color3.fromRGB(150, 45, 45)
    lagUI.uHint = Instance.new("TextLabel")
    lagUI.uHint.BackgroundTransparency = 1
    lagUI.uHint.Position = UDim2.new(0, 12, 0, 449)
    lagUI.uHint.Size = UDim2.new(1, -24, 0, 26)
    lagUI.uHint.Font = Enum.Font.Code
    lagUI.uHint.TextSize = 10
    lagUI.uHint.TextWrapped = true
    lagUI.uHint.TextXAlignment = Enum.TextXAlignment.Left
    lagUI.uHint.TextYAlignment = Enum.TextYAlignment.Top
    lagUI.uHint.TextColor3 = Color3.fromRGB(190, 90, 90)
    lagUI.uHint.AutoLocalize = false
    lagUI.uHint.Text = "Preset: Strength 20 (OVERDRIVE, above slider max 11) + Crazy Speed 0.00, both ON — stronger than Line + Crazy combined. Fuse: auto-off at FPS < 15 for 3s or ping > 1500 ms."
    lagUI.uHint.Parent = pageGrabs
    lagUI.uStat = Instance.new("TextLabel")
    lagUI.uStat.BackgroundColor3 = Color3.fromRGB(20, 14, 14)
    lagUI.uStat.BorderSizePixel = 0
    lagUI.uStat.Position = UDim2.new(0, 12, 0, 478)
    lagUI.uStat.Size = UDim2.new(1, -24, 0, 22)
    lagUI.uStat.Font = Enum.Font.Code
    lagUI.uStat.TextSize = 11
    lagUI.uStat.TextColor3 = Color3.fromRGB(220, 130, 130)
    lagUI.uStat.TextXAlignment = Enum.TextXAlignment.Left
    lagUI.uStat.AutoLocalize = false
    lagUI.uStat.Text = "  FPS -- · ping -- ms · fuse armed"
    lagUI.uStat.Parent = pageGrabs
    Instance.new("UICorner", lagUI.uStat).CornerRadius = UDim.new(0, 4)
    lagUI.uFps = 0
    lagUI.uPing = 0
    lagUI.uStatRefresh = function()
        if not lagUI.uStat then return end
        local fuseText
        if lagUI.uOn then
            fuseText = "fuse armed"
            if lagUI.uStateNote then fuseText = lagUI.uStateNote end
        else
            fuseText = "preset off"
        end
        local fpsTxt = lagUI.uFps > 0 and string.format("%d", math.floor(lagUI.uFps + 0.5)) or "--"
        local pingTxt = lagUI.uPing > 0 and string.format("%d", lagUI.uPing) or "--"
        lagUI.uStat.Text = string.format("  FPS %s · ping %s ms · %s", fpsTxt, pingTxt, fuseText)
        lagUI.uStat.TextColor3 = (lagUI.uFps > 0 and lagUI.uFps < 15) or lagUI.uPing > 1500
            and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(220, 130, 130)
    end
    lagUI.uRefresh = function()
        local on = lagUI.uOn
        lagUI.uBtn.BackgroundColor3 = on and Color3.fromRGB(90, 25, 25) or Color3.fromRGB(20, 29, 52)
        lagUI.uBtn.TextColor3 = on and Color3.fromRGB(255, 140, 140) or Color3.fromRGB(255, 90, 90)
        lagUI.uBtnSt.Color = on and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(150, 45, 45)
        lagUI.uChk.BackgroundColor3 = on and Color3.fromRGB(90, 25, 25) or Color3.fromRGB(12, 18, 34)
        lagUI.uChkSt.Color = on and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(40, 44, 52)
        lagUI.uTick.TextColor3 = Color3.fromRGB(255, 120, 120)
        lagUI.uTick.Visible = on
        lagUI.uBtn.Text = on and "Ultra Lag: ON" or "Ultra Lag"
    end
    lagUI.uSet = function(on, silent)
        if on then
            lagUI.uPrev.strength = lineLagStrength
            lagUI.uPrev.speed = crazyLagSpeed
            lagUI.uPrev.lag = lineLagOn
            lagUI.uPrev.crazy = crazyLagOn
            lineLagStrength = 20
            crazyLagSpeed = 0
            lineLagOn = true
            crazyLagOn = true
            if not silent then notifySelf("включил Ultra Lag") end
        else
            lineLagStrength = lagUI.uPrev.strength or 11
            crazyLagSpeed = lagUI.uPrev.speed or 0.04
            lineLagOn = lagUI.uPrev.lag and true or false
            crazyLagOn = lagUI.uPrev.crazy and true or false
            if not silent then notifySelf("выключил Ultra Lag") end
            if not lineLagOn then
                task.delay(0.1, function()
                    if lineLagRemote then
                        pcall(function() lineLagRemote:FireServer() end)
                    end
                end)
            end
        end
        lagUI.uOn = on
        lagUI.applySlider("strength")
        lagUI.applySlider("speed")
        if refreshLagUI then refreshLagUI() end
        lagUI.cRefresh()
        lagUI.uRefresh()
        lagUI.uStatRefresh()
        print(string.format("[Ultra] on=%s strength=%d speed=%.2f", tostring(on), lineLagStrength, crazyLagSpeed))
    end
    lagUI.uBtn.MouseButton1Click:Connect(function()
        lagUI.uSet(not lagUI.uOn, false)
    end)
    lagUI.uRefresh()
    -- предохранитель: FPS < 15 три секунды ИЛИ пинг > 1500 мс две секунды —
    -- пресет выключается сам (чтобы не вылетал я), со тостом и логом причины.
    task.spawn(function()
        local frames, win = 0, tick()
        local lowSince, lagSince = nil, nil
        local lastPing = 0
        RunService.Heartbeat:Connect(function()
            frames = frames + 1
            local now = tick()
            if now - win < 1 then return end
            local fpsNow = frames / (now - win)
            frames, win = 0, now
            local pingNow = 0
            pcall(function()
                local item = Stats.Network.ServerStatsItem["Data Ping"]
                if item then pingNow = math.floor(item:GetValue()) end
            end)
            lastPing = pingNow
            -- живой статус в боксе (FPS / пинг / состояние предохранителя)
            lagUI.uFps = fpsNow
            lagUI.uPing = pingNow
            lagUI.uStatRefresh()
            if not lagUI.uOn then
                lowSince, lagSince, lagUI.uStateNote = nil, nil, nil
                return
            end
            if fpsNow < 15 then
                lowSince = lowSince or now
            else
                lowSince = nil
            end
            if pingNow > 1500 then
                lagSince = lagSince or now
            else
                lagSince = nil
            end
            if lowSince and now - lowSince >= 3 then
                lagUI.uStateNote = "auto-off (fps)"
                lagUI.uSet(false, true)
                lagUI.uStatRefresh()
                notifySelf("Ultra Lag: авто-стоп, FPS ниже 15")
                print(string.format("[Ultra] auto-off: %.0f fps", fpsNow))
            elseif lagSince and now - lagSince >= 2 then
                lagUI.uStateNote = "auto-off (ping)"
                lagUI.uSet(false, true)
                lagUI.uStatRefresh()
                notifySelf("Ultra Lag: авто-стоп, пинг выше 1500")
                print(string.format("[Ultra] auto-off: ping %d ms", lastPing))
            end
        end)
    end)

    -- ==== механика: порт tbl12.Kill / tbl12.Void / SNO / RNO + Auras-цикл из референса ====
    local killCd = {}
    local voidCd = {}
    local snoRemote = nil
    local rnoRemote = nil
    local function grabRemote(name)
        local ok, remote = pcall(function()
            local folder = ReplicatedStorage:WaitForChild("GrabEvents", 0.5)
            return folder and folder:WaitForChild(name, 0.5)
        end)
        return ok and remote or nil
    end
    local function grabCharOf(victimChar)
        local hrp = victimChar:FindFirstChild("realHrp") or victimChar:FindFirstChild("HumanoidRootPart")
        local hum = victimChar:FindFirstChildOfClass("Humanoid")
        return hrp, hum
    end
    local function nearSpawn(hrp)
        local sp = workspace.SpawnLocation
        if not sp then return true end
        return (hrp.Position - sp.Position).Magnitude < 15000
    end
    -- tbl12.IsPartOwner: владение в игре = ObjectValue "PartOwner" (а не IsNetworkOwner)
    local function isOwner(part)
        if not part or not part:IsA("BasePart") then return false end
        local ok, res = pcall(function()
            local parent = part.Parent
            if part.Name == "HumanoidRootPart" and parent then
                local head = parent:FindFirstChild("Head")
                local po = head and head:FindFirstChild("PartOwner")
                if po and po.Value == player then return true end
            end
            local po2 = part:FindFirstChild("PartOwner")
            if po2 and po2.Value == player then return true end
            if parent then
                local po3 = parent:FindFirstChild("PartOwner", true)
                if po3 and po3.Value == player then return true end
            end
            return part:IsNetworkOwner(player)
        end)
        return ok and res or false
    end
    -- SNO: tbl12.Grab -> SetNetworkOwner:FireServer(part, cframe); успех = isOwner.
    -- В референсе Grab() шлётся КАЖДЫЙ Heartbeat, пока владение не придёт,
    -- а не один раз — одиночный выстрел сервер почти всегда игнорирует,
    -- из-за этого sno() возвращал false и Void молча не срабатывал.
    local function sno(part, timeout)
        if not part or not part:IsA("BasePart") then return false end
        if isOwner(part) then return true end
        if not snoRemote then snoRemote = grabRemote("SetNetworkOwner") end
        if not snoRemote then return false end
        local myChar = player.Character
        local myHrp = myChar and (myChar:FindFirstChild("realHrp") or myChar:FindFirstChild("HumanoidRootPart"))
        local deadline = tick() + (timeout or 0.65)
        while tick() < deadline do
            if not part.Parent then return false end
            local target = part.CFrame
            local fp = myHrp and myHrp.Position or target.Position
            fp = fp + Vector3.new(0, 1.593, 0)
            if (fp - target.Position).Magnitude < 1 then
                fp = target.Position + Vector3.new(0, 2, 0)
            end
            pcall(function()
                snoRemote:FireServer(part, CFrame.new(fp, target.Position))
            end)
            for _ = 1, 2 do
                task.wait(0.03)
                if not part.Parent then return false end
                if isOwner(part) then return true end
            end
        end
        return isOwner(part)
    end
    -- RNO: DestroyGrabLine:FireServer(part)
    local function rno(part)
        if not rnoRemote then rnoRemote = grabRemote("DestroyGrabLine") end
        if rnoRemote then pcall(function() rnoRemote:FireServer(part) end) end
    end
    -- tbl12.Kill: BreakJointsOnDeath=false -> ChangeState(Dead) -> SNO -> PivotTo(-11111) -> RNO@0.5
    local function doKill(victimChar)
        if killCd[victimChar] then return false end
        local hrp, hum = grabCharOf(victimChar)
        if not (hrp and hum and hum.Health > 0 and hrp.Parent) then return false end
        if not nearSpawn(hrp) then return false end
        killCd[victimChar] = true
        pcall(function() hum.BreakJointsOnDeath = false end)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Dead) end)
        if sno(hrp) then
            pcall(function()
                victimChar:PivotTo(CFrame.new(0, -11111, 0) * hrp.CFrame:Inverse() * victimChar:GetPivot())
            end)
        end
        task.delay(0.5, rno, hrp)
        task.delay(1, function() killCd[victimChar] = nil end)
        return true
    end
    -- tbl12.Void: SNO -> PivotTo(0,9e9,0) -> Teleport hrp -> Velocity 9e9 -> RNO@0.35
    local function doVoid(victimChar)
        if voidCd[victimChar] then return false end
        local hrp, hum = grabCharOf(victimChar)
        if not (hrp and hum and hum.Health > 0 and hrp.Parent) then
            print("[Void] нет живого hrp у жертвы")
            return false
        end
        if not nearSpawn(hrp) then
            print("[Void] жертва дальше 15000 от SpawnLocation")
            return false
        end
        voidCd[victimChar] = true
        local owned = sno(hrp, 0.7)
        local cf = CFrame.new(0, 9e9, 0)
        local startPos = hrp.Position
        local attempts, moved = 0, false
        for i = 1, 8 do
            attempts = i
            -- на каждой попытке заново просим владение: сервер может отдать его
            -- не с первого раза, а без владения телепорт откатывает игровой корректор
            if not snoRemote then snoRemote = grabRemote("SetNetworkOwner") end
            if snoRemote then
                pcall(function()
                    snoRemote:FireServer(hrp, CFrame.new(startPos + Vector3.new(0, 1.593, 0), hrp.Position))
                end)
            end
            pcall(function()
                victimChar:PivotTo(cf * hrp.CFrame:Inverse() * victimChar:GetPivot())
            end)
            pcall(function() hrp.CFrame = cf end)
            pcall(function()
                hrp.Velocity = Vector3.new(0, 9e9, 0)
                hrp.AssemblyLinearVelocity = Vector3.new(0, 9e9, 0)
            end)
            task.wait(0.06)
            if hrp.Parent and ((hrp.Position - startPos).Magnitude > 5000 or hrp.Position.Y > 1e5) then
                moved = true
                break
            end
        end
        task.delay(0.35, rno, hrp)
        task.delay(2, function() voidCd[victimChar] = nil end)
        print(string.format("[Void] owned=%s attempts=%d moved=%s y=%s",
            tostring(owned), attempts, tostring(moved), tostring(math.floor(hrp.Position.Y))))
        return true
    end
    -- API механики наружу: им пользуется вкладка Target
    GRAB_API = { sno = sno, rno = rno, doKill = doKill, doVoid = doVoid,
        grabCharOf = grabCharOf, isOwner = isOwner }
    -- ГРАБ-ТРИГГЕР (tbl7.Grabs): мой захват = новая папка workspace "GrabParts".
    -- ПОРЯДОК РЕФЕРЕНСА: сначала child:Destroy() — иначе AlignPosition захвата
    -- затирает телепорт (void не работал, kill цеплялся только при коротком тапе),
    -- затем действие.
    workspace.ChildAdded:Connect(function(child)
        if child.Name ~= "GrabParts" then return end
        if not (grabSel.void or grabSel.kill) then return end
        pcall(function()
            local grabPart = child:WaitForChild("GrabPart", 0.6)
            if not grabPart then
                print("[Grabs] нет GrabPart в папке")
                return
            end
            local weldConstraint = grabPart:WaitForChild("WeldConstraint", 0.6)
            -- Part1 в этой игре появляется НЕ сразу: игра привязывает часть
            -- жертвы на кадр-два позже папки. Одиночное чтение давало nil и
            -- триггер молча выходил — поэтому ждём до 0.8 c и подстраховываемся
            -- любой связкой внутри GrabPart.
            local part1
            local t0 = tick()
            while tick() - t0 < 0.8 do
                if weldConstraint then part1 = weldConstraint.Part1 end
                if not part1 then
                    for _, d in ipairs(grabPart:GetDescendants()) do
                        if d:IsA("JointInstance") and d.Part1 then
                            part1 = d.Part1
                            break
                        elseif d:IsA("Constraint") and d.Attachment1 and d.Attachment1.Parent then
                            part1 = d.Attachment1.Parent
                            break
                        end
                    end
                end
                if part1 then break end
                task.wait(0.03)
            end
            if not (part1 and part1:IsA("BasePart")) then
                print("[Grabs] trigger: Part1 не найден (weld=" .. tostring(weldConstraint ~= nil) .. ")")
                return
            end
            local parentModel = part1.Parent
            local victim = parentModel and Players:FindFirstChild(parentModel.Name)
            if not victim or victim == player then
                print("[Grabs] trigger: жертва=" .. tostring(parentModel and parentModel.Name) .. " не резолвится")
                return
            end
            local vchar = victim.Character
            if not vchar then
                print("[Grabs] trigger: у жертвы нет Character")
                return
            end
            -- Владение забираем ПОКА хватка активна (иначе сервер не отдаёт
            -- PartOwner и sno() в doKill/doVoid сразу возвращает false —
            -- это и было «ни воид ни килл не работает»).
            local vhrp = grabCharOf(vchar)
            local preOwned = false
            if vhrp then preOwned = sno(vhrp, 0.9) end
            task.wait()
            if GRAB_TUNE then GRAB_TUNE.heldPart = nil end   -- Void/Kill не должны ещё и бросать
            pcall(function() child:Destroy() end)
            -- Void ИДЁТ ПЕРВЫМ: doKill() переводит Humanoid в Dead, после чего
            -- doVoid() упирался в проверку hum.Health > 0 и молча выходил
            local rk, rv = nil, nil
            if grabSel.void then rv = doVoid(vchar) end
            if grabSel.kill then rk = doKill(vchar) end
            print(string.format("[Grabs] victim=%s owned=%s kill=%s void=%s rk=%s rv=%s",
                victim.Name, tostring(preOwned), tostring(grabSel.kill), tostring(grabSel.void),
                tostring(rk), tostring(rv)))
        end)
    end)

    -- ============ DEBUG PANEL ============
end
-- (dup removed)

-- ========================================================
-- TARGET TAB (отдельная функция: свой лимит локальных)
-- ========================================================
function setupTargetPage()
-- ============ TARGET TAB ============
-- Порт вкладки Target из референса: выбор игроков, Apply + Loop,
-- Method Settings (Void / Kill / Bring / Remove Invis).
-- Кик-методы (Kick, Kick Height, Remove Anti-Kick, Kick Server Method,
-- TP To Void Platform) НЕ переносятся: это выкидывание других игроков
-- с сервера — я такое не строю.
TGT = { selected = {},
    methods = { void = false, kill = false, bring = false, uninvis = false,
        removegucci = false, destroyfood = false },
    applied = 0, loopOn = false, bringDist = 8, query = "" }
TGT.count = function()
    local n = 0
    for pl, on in pairs(TGT.selected) do
        if on and pl.Parent then n = n + 1 end
    end
    return n
end
TGT.methodCount = function()
    local n = 0
    for _, on in pairs(TGT.methods) do
        if on then n = n + 1 end
    end
    return n
end
TGT.methodNames = function()
    local t = {}
    if TGT.methods.void then table.insert(t, "Void") end
    if TGT.methods.kill then table.insert(t, "Kill") end
    if TGT.methods.bring then table.insert(t, "Bring") end
    if TGT.methods.uninvis then table.insert(t, "Uninvis") end
    if TGT.methods.removegucci then table.insert(t, "RGucci") end
    if TGT.methods.destroyfood then table.insert(t, "Food") end
    if #t == 0 then return "нет" end
    return table.concat(t, "+")
end
-- ---------- группа Target: список игроков с галочками ----------
makeGroupBox(pageTarget, 0, 300, "Target", "focus")
TGT.scroll = Instance.new("ScrollingFrame")
TGT.scroll.Name = "TargetPlayers"
TGT.scroll.Position = UDim2.new(0, 7, 0, 76)
TGT.scroll.Size = UDim2.new(1, -14, 0, 160)
TGT.scroll.BackgroundColor3 = Color3.fromRGB(16, 23, 43)
TGT.scroll.BorderSizePixel = 0
TGT.scroll.ScrollBarThickness = 4
TGT.scroll.ScrollBarImageColor3 = SC_ACC
TGT.scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TGT.scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
TGT.scroll.Parent = pageTarget
Instance.new("UICorner", TGT.scroll).CornerRadius = UDim.new(0, 6)
-- ---------- поиск по нику ----------
TGT.search = Instance.new("TextBox")
TGT.search.Name = "TargetSearch"
TGT.search.Position = UDim2.new(0, 7, 0, 44)
TGT.search.Size = UDim2.new(1, -14, 0, 26)
TGT.search.BackgroundColor3 = Color3.fromRGB(16, 23, 43)
TGT.search.BorderSizePixel = 0
TGT.search.Text = ""
TGT.search.PlaceholderText = "  поиск по нику (Name / DisplayName)"
TGT.search.PlaceholderColor3 = Color3.fromRGB(110, 110, 110)
TGT.search.TextColor3 = Color3.fromRGB(206, 220, 238)
TGT.search.Font = Enum.Font.Code
TGT.search.TextSize = 12
TGT.search.TextXAlignment = Enum.TextXAlignment.Left
TGT.search.ClearTextOnFocus = false
TGT.search.AutoLocalize = false
TGT.search.Parent = pageTarget
Instance.new("UICorner", TGT.search).CornerRadius = UDim.new(0, 6)
TGT.setQuery = function(q)
    q = q or ""
    if TGT.query == q then return end
    TGT.query = q
    TGT.rebuild()
end
pcall(function()
    TGT.search:GetPropertyChangedSignal("Text"):Connect(function()
        TGT.setQuery(TGT.search.Text)
    end)
end)
pcall(function()
    TGT.search.FocusLost:Connect(function()
        TGT.setQuery(TGT.search.Text)
    end)
end)
TGT.matches = function(pl)
    local q = string.lower(TGT.query or "")
    if q == "" then return true end
    if string.find(string.lower(tostring(pl.Name)), q, 1, true) then return true end
    local d = ""
    pcall(function() d = string.lower(tostring(pl.DisplayName)) end)
    return string.find(d, q, 1, true) ~= nil
end
TGT.visible = function()
    local t = {}
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= player and TGT.matches(pl) then table.insert(t, pl) end
    end
    return t
end
TGT.layout = Instance.new("UIListLayout")
TGT.layout.Padding = UDim.new(0, 4)
TGT.layout.SortOrder = Enum.SortOrder.LayoutOrder
TGT.layout.Parent = TGT.scroll
TGT.pad = Instance.new("UIPadding", TGT.scroll)
TGT.pad.PaddingTop = UDim.new(0, 4)
TGT.pad.PaddingLeft = UDim.new(0, 4)
TGT.pad.PaddingRight = UDim.new(0, 4)
TGT.pad.PaddingBottom = UDim.new(0, 4)
TGT.makeRow = function(pl, order)
    local row = Instance.new("TextButton")
    row.Name = "TargetRow"
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -8, 0, 28)
    row.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    row.BorderSizePixel = 0
    local shown = pl.Name
    pcall(function()
        local d = pl.DisplayName
        if d and d ~= pl.Name then shown = pl.Name .. "  ·  " .. d end
    end)
    row.Text = "  " .. shown
    row.TextColor3 = Color3.fromRGB(198, 214, 234)
    row.Font = Enum.Font.Code
    row.TextSize = 12
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.AutoButtonColor = false
    row.AutoLocalize = false
    row.Parent = TGT.scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)
    local chk = Instance.new("Frame")
    chk.Name = "Check"
    chk.AnchorPoint = Vector2.new(1, 0.5)
    chk.Position = UDim2.new(1, -8, 0.5, 0)
    chk.Size = UDim2.new(0, 16, 0, 16)
    chk.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    chk.BorderSizePixel = 0
    chk.ZIndex = 3
    chk.AutoLocalize = false
    chk.Parent = row
    Instance.new("UICorner", chk).CornerRadius = UDim.new(0, 4)
    local chkSt = Instance.new("UIStroke")
    chkSt.Color = Color3.fromRGB(40, 44, 52)
    chkSt.Thickness = 1
    chkSt.Parent = chk
    local tick = Instance.new("TextLabel")
    tick.BackgroundTransparency = 1
    tick.Size = UDim2.new(1, 0, 1, 0)
    tick.Font = Enum.Font.Code
    tick.TextSize = 13
    tick.Text = "✓"
    tick.TextColor3 = Color3.fromRGB(120, 240, 160)
    tick.Visible = false
    tick.ZIndex = 4
    tick.AutoLocalize = false
    tick.Parent = chk
    row.MouseButton1Click:Connect(function()
        local on = not (TGT.selected[pl] == true)
        TGT.selected[pl] = on or nil
        chk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        chkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        row.BackgroundColor3 = on and Color3.fromRGB(30, 50, 40) or Color3.fromRGB(20, 29, 52)
        row.TextColor3 = on and Color3.fromRGB(225, 255, 235) or Color3.fromRGB(198, 214, 234)
        tick.Visible = on
        TGT.refreshStatus()
    end)
    return row
end
TGT.rebuild = function()
    for _, c in ipairs(TGT.scroll:GetChildren()) do
        if c:IsA("TextButton") or c.Name == "EmptyLabel" then c:Destroy() end
    end
    local i = 0
    for _, pl in ipairs(TGT.visible()) do
        i = i + 1
        TGT.makeRow(pl, i)
    end
    if i == 0 then
        local empty = Instance.new("TextLabel")
        empty.Name = "EmptyLabel"
        empty.Size = UDim2.new(1, -8, 0, 30)
        empty.BackgroundTransparency = 1
        empty.Font = Enum.Font.Code
        empty.TextSize = 12
        local q = TGT.query or ""
        empty.Text = (q ~= "" and ("  никто не найден по \"" .. q .. "\"")
            or "  на сервере больше никого нет")
        empty.TextColor3 = Color3.fromRGB(132, 152, 182)
        empty.TextXAlignment = Enum.TextXAlignment.Left
        empty.AutoLocalize = false
        empty.Parent = TGT.scroll
    end
    TGT.refreshStatus()
end
TGT.stat = Instance.new("TextLabel")
TGT.stat.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
TGT.stat.BorderSizePixel = 0
TGT.stat.Position = UDim2.new(0, 7, 0, 242)
TGT.stat.Size = UDim2.new(1, -14, 0, 22)
TGT.stat.Font = Enum.Font.Code
TGT.stat.TextSize = 11
TGT.stat.TextColor3 = Color3.fromRGB(140, 162, 190)
TGT.stat.TextXAlignment = Enum.TextXAlignment.Left
TGT.stat.AutoLocalize = false
TGT.stat.Text = "  выбрано: 0 · методы: нет · применил: 0"
TGT.stat.Parent = pageTarget
Instance.new("UICorner", TGT.stat).CornerRadius = UDim.new(0, 4)
TGT.refreshStatus = function()
    local extra = ""
    if (TGT.query or "") ~= "" then
        extra = string.format(" · найдено: %d", #TGT.visible())
    end
    TGT.stat.Text = string.format("  выбрано: %d · методы: %s · применил: %d%s",
        TGT.count(), TGT.methodNames(), TGT.applied, extra)
    TGT.stat.TextColor3 = TGT.count() > 0 and Color3.fromRGB(160, 220, 180) or Color3.fromRGB(140, 162, 190)
end
-- кнопки Все / Никто
TGT.allBtn = Instance.new("TextButton")
TGT.allBtn.Name = "TargetAllBtn"
TGT.allBtn.Position = UDim2.new(0, 7, 0, 270)
TGT.allBtn.Size = UDim2.new(0.5, -10, 0, 26)
TGT.allBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
TGT.allBtn.BorderSizePixel = 0
TGT.allBtn.Text = "Все"
TGT.allBtn.TextColor3 = Color3.fromRGB(206, 220, 238)
TGT.allBtn.Font = Enum.Font.Code
TGT.allBtn.TextSize = 12
TGT.allBtn.AutoButtonColor = false
TGT.allBtn.AutoLocalize = false
TGT.allBtn.Parent = pageTarget
Instance.new("UICorner", TGT.allBtn).CornerRadius = UDim.new(0, 5)
TGT.noneBtn = Instance.new("TextButton")
TGT.noneBtn.Name = "TargetNoneBtn"
TGT.noneBtn.Position = UDim2.new(0.5, 3, 0, 270)
TGT.noneBtn.Size = UDim2.new(0.5, -10, 0, 26)
TGT.noneBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
TGT.noneBtn.BorderSizePixel = 0
TGT.noneBtn.Text = "Никто"
TGT.noneBtn.TextColor3 = Color3.fromRGB(206, 220, 238)
TGT.noneBtn.Font = Enum.Font.Code
TGT.noneBtn.TextSize = 12
TGT.noneBtn.AutoButtonColor = false
TGT.noneBtn.AutoLocalize = false
TGT.noneBtn.Parent = pageTarget
Instance.new("UICorner", TGT.noneBtn).CornerRadius = UDim.new(0, 5)
TGT.allBtn.MouseButton1Click:Connect(function()
    for _, pl in ipairs(TGT.visible()) do TGT.selected[pl] = true end
    TGT.rebuild()
end)
TGT.noneBtn.MouseButton1Click:Connect(function()
    for _, pl in ipairs(TGT.visible()) do TGT.selected[pl] = nil end
    TGT.rebuild()
end)

-- ---------- группа Apply ----------
makeGroupBox(pageTarget, 308, 118, "Apply", "zap")
TGT.loopBtn = Instance.new("TextButton")
TGT.loopBtn.Name = "TargetLoopBtn"
TGT.loopBtn.Position = UDim2.new(0, 7, 0, 352)
TGT.loopBtn.Size = UDim2.new(1, -14, 0, 28)
TGT.loopBtn.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
TGT.loopBtn.BorderSizePixel = 0
TGT.loopBtn.Text = "Loop (каждые 0.35 c)"
TGT.loopBtn.TextColor3 = Color3.fromRGB(178, 198, 220)
TGT.loopBtn.Font = Enum.Font.Code
TGT.loopBtn.TextSize = 12
TGT.loopBtn.AutoButtonColor = false
TGT.loopBtn.AutoLocalize = false
TGT.loopBtn.Parent = pageTarget
Instance.new("UICorner", TGT.loopBtn).CornerRadius = UDim.new(0, 5)
TGT.applyBtn = Instance.new("TextButton")
TGT.applyBtn.Name = "TargetApplyBtn"
TGT.applyBtn.Position = UDim2.new(0, 7, 0, 386)
TGT.applyBtn.Size = UDim2.new(1, -14, 0, 30)
TGT.applyBtn.BackgroundColor3 = Color3.fromRGB(45, 110, 75)
TGT.applyBtn.BorderSizePixel = 0
TGT.applyBtn.Text = "Применить"
TGT.applyBtn.TextColor3 = Color3.fromRGB(235, 255, 240)
TGT.applyBtn.Font = Enum.Font.Code
TGT.applyBtn.TextSize = 13
TGT.applyBtn.AutoButtonColor = false
TGT.applyBtn.AutoLocalize = false
TGT.applyBtn.Parent = pageTarget
Instance.new("UICorner", TGT.applyBtn).CornerRadius = UDim.new(0, 6)

-- ---------- группа Method Settings ----------
makeGroupBox(pageTarget, 434, 310, "Method Settings", "activity")
TGT.methodBtn = {}
TGT.methodOrder = { "void", "kill", "bring", "uninvis", "removegucci", "destroyfood" }
TGT.methodLabel = {
    void = "Void (9e9)",
    kill = "Kill",
    bring = "Bring",
    uninvis = "Remove Invisibility (локально)",
    removegucci = "Remove Gucci",
    destroyfood = "Destroy Food",
}
for i, key in ipairs(TGT.methodOrder) do
    local b = Instance.new("TextButton")
    b.Name = "Method_" .. key
    b.Position = UDim2.new(0, 7, 0, 478 + (i - 1) * 34)
    b.Size = UDim2.new(1, -14, 0, 28)
    b.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
    b.BorderSizePixel = 0
    b.Text = "  " .. TGT.methodLabel[key]
    b.TextColor3 = Color3.fromRGB(178, 198, 220)
    b.Font = Enum.Font.Code
    b.TextSize = 12
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.AutoButtonColor = false
    b.AutoLocalize = false
    b.Parent = pageTarget
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    local chk = Instance.new("Frame")
    chk.Name = "Check"
    chk.AnchorPoint = Vector2.new(1, 0.5)
    chk.Position = UDim2.new(1, -8, 0.5, 0)
    chk.Size = UDim2.new(0, 16, 0, 16)
    chk.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
    chk.BorderSizePixel = 0
    chk.ZIndex = 3
    chk.AutoLocalize = false
    chk.Parent = b
    Instance.new("UICorner", chk).CornerRadius = UDim.new(0, 4)
    local chkSt = Instance.new("UIStroke")
    chkSt.Color = Color3.fromRGB(40, 44, 52)
    chkSt.Thickness = 1
    chkSt.Parent = chk
    local tick = Instance.new("TextLabel")
    tick.BackgroundTransparency = 1
    tick.Size = UDim2.new(1, 0, 1, 0)
    tick.Font = Enum.Font.Code
    tick.TextSize = 13
    tick.Text = "✓"
    tick.TextColor3 = Color3.fromRGB(120, 240, 160)
    tick.Visible = false
    tick.ZIndex = 4
    tick.AutoLocalize = false
    tick.Parent = chk
    b.MouseButton1Click:Connect(function()
        local on = not (TGT.methods[key] == true)
        TGT.methods[key] = on
        b.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
        b.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        chk.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
        chkSt.Color = on and Color3.fromRGB(120, 240, 160) or Color3.fromRGB(40, 44, 52)
        tick.Visible = on
        TGT.refreshStatus()
        print(string.format("[Target] method %s=%s", key, tostring(on)))
    end)
    TGT.methodBtn[key] = b
end
TGT.hint = Instance.new("TextLabel")
TGT.hint.BackgroundTransparency = 1
TGT.hint.Position = UDim2.new(0, 12, 0, 682)
TGT.hint.Size = UDim2.new(1, -24, 0, 60)
TGT.hint.Font = Enum.Font.Code
TGT.hint.TextSize = 10
TGT.hint.TextWrapped = true
TGT.hint.TextXAlignment = Enum.TextXAlignment.Left
TGT.hint.TextYAlignment = Enum.TextYAlignment.Top
TGT.hint.TextColor3 = Color3.fromRGB(140, 162, 190)
TGT.hint.AutoLocalize = false
TGT.hint.Text = "Void/Kill/Bring — через SNO граба. Remove Invisibility меняет только твой экран. Destroy Food пробует снять предмет с левой руки (HoldItem/DropItem) и откатывает визуал, если сервер предмет не отдал — лог в консоль. Remove Gucci ломает сиденье-защиту в её игрушках/плоте: садится и рвёт SeatWeld. Поиск фильтрует список по Name и DisplayName; Все/Никто работают по найденным."
TGT.hint.Parent = pageTarget

-- ---------- реализация методов ----------
TGT.doBring = function(vchar)
    local vhrp = GRAB_API.grabCharOf(vchar)
    local myChar = player.Character
    local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not (vhrp and myHrp) then return false end
    GRAB_API.sno(vhrp, 0.5)
    local target = myHrp.CFrame * CFrame.new(0, 0, -(TGT.bringDist or 8))
    pcall(function()
        vchar:PivotTo(target * vhrp.CFrame:Inverse() * vchar:GetPivot())
    end)
    pcall(function() vhrp.CFrame = target end)
    return true
end
TGT.doUninvis = function(vchar)
    local n = 0
    for _, d in ipairs(vchar:GetDescendants()) do
        if d:IsA("BasePart") then
            if d.Transparency > 0 then
                pcall(function() d.Transparency = 0 end)
                n = n + 1
            end
            pcall(function() d.LocalTransparencyModifier = 0 end)
        end
    end
    return n > 0
end
-- ===== Destroy Food: порт tbl12.EatAntiInput + tbl12.BreakHoldable =====
-- Важно: в референсе BreakHoldable сверяется с МОИМ LeftGripAttachment, а у
-- чужого предмета Attachment1 — грипп жертвы. Поэтому проверяем любой грипп
-- (мой или жертвы) и, если сервер не отпустил предмет, ОТКАТЫВАЕМ локальные
-- изменения — иначе остаётся фантом: «еды в руках нет», а она есть.
TGT.breakHoldable = function(model, timeout, holderChar)
    local myChar = player.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local myArm = myChar and myChar:FindFirstChild("Left Arm")
    local myGrip = myArm and myArm:FindFirstChild("LeftGripAttachment")
    local holdPart = model and model:FindFirstChild("HoldPart")
    if not (myChar and myHum and myHum.Health > 0 and myGrip and holdPart) then
        return false, "нет своего персонажа/гриппа/HoldPart"
    end
    local function grab(name)
        local v = holdPart:FindFirstChild(name)
        if not v then pcall(function() v = holdPart:WaitForChild(name, 0.45) end) end
        return v
    end
    local holdFn = grab("HoldItemRemoteFunction")
    local dropFn = grab("DropItemRemoteFunction")
    local rigid = grab("RigidConstraint")
    if not (holdFn and dropFn and rigid) then
        return false, "нет HoldItem/DropItem/RigidConstraint"
    end
    local grips = { myGrip }
    if holderChar and holderChar ~= myChar then
        local a = holderChar:FindFirstChild("Left Arm")
        local g = a and a:FindFirstChild("LeftGripAttachment")
        if g then table.insert(grips, g) end
    end
    local function isHeld()
        local a1 = nil
        pcall(function() a1 = rigid.Attachment1 end)
        if not a1 then return false end
        for _, g in ipairs(grips) do
            if a1 == g then return true end
        end
        return a1.Name == "LeftGripAttachment"
    end
    local wasEnabled, origA1 = nil, nil
    pcall(function() wasEnabled = rigid.Enabled end)
    pcall(function() origA1 = rigid.Attachment1 end)
    local function released()
        local alive = nil
        pcall(function() alive = rigid.Parent end)
        if not alive then return true end
        local a1 = nil
        pcall(function() a1 = rigid.Attachment1 end)
        if a1 ~= origA1 then return true end
        return not isHeld()
    end
    pcall(function() rigid.Enabled = false end)
    local limit = timeout or 0.7
    local t0 = tick()
    while myChar.Parent and model.Parent and myGrip.Parent and rigid.Parent and not isHeld() do
        if tick() - t0 > limit then break end
        local who = holderChar or myChar
        task.spawn(function()
            pcall(function() holdFn:InvokeServer(holdPart, who) end)
        end)
        task.wait(0.05)
    end
    local dropped = false
    if isHeld() then
        task.spawn(function()
            pcall(function() dropFn:InvokeServer(holdPart) end)
        end)
        local t1 = tick()
        while rigid.Parent and not released() and tick() - t1 < 0.45 do task.wait(0.05) end
        dropped = released()
        if dropped then pcall(function() dropFn:Destroy() end) end
    end
    if not dropped then
        -- прямая попытка Drop без условия по гриппу
        local okCall = pcall(function() dropFn:InvokeServer(holdPart) end)
        local t2 = tick()
        while rigid.Parent and not released() and tick() - t2 < 0.4 do task.wait(0.05) end
        dropped = released()
        if not dropped then
            if wasEnabled ~= nil then
                pcall(function() rigid.Enabled = wasEnabled end)
            end
            return false, (okCall and "сервер не отпустил предмет (визуал откатил)"
                or "InvokeServer упал (визуал откатил)")
        end
    end
    return true, "ок"
end
TGT.destroyFood = function(pl)
    local vchar = pl and pl.Character
    local myChar = player.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not (myHum and myHum.Health > 0) then return false end
    local leftArm = vchar and vchar:FindFirstChild("Left Arm")
    local name = tostring(pl and pl.Name)
    if not leftArm then
        print("[Target] DestroyFood " .. name .. ": нет Left Arm (персонаж не прогрузился)")
        return false
    end
    local found, n, reason = 0, 0, "HoldPart не найден"
    pcall(function()
        for _, part in pairs(leftArm:GetConnectedParts()) do
            if part and part.Name == "HoldPart" and part.Parent and not part:IsDescendantOf(myChar) then
                found = found + 1
                local ok, why = TGT.breakHoldable(part.Parent, 0.7, vchar)
                if ok then n = n + 1 end
                if why then reason = why end
            end
        end
    end)
    if found == 0 then
        print("[Target] DestroyFood " .. name .. ": в левой руке нет HoldPart (еда не в руке или не прогрузилась)")
        return false
    end
    print(string.format("[Target] DestroyFood %s: снято %d из %d — %s", name, n, found, tostring(reason)))
    return n > 0
end

-- ===== Remove Gucci: порт tbl12.GetInventory + ResetGucciSeat + RemoveGucci =====
TGT.gucciDone = setmetatable({}, { __mode = "k" })
TGT.gucciBusy = setmetatable({}, { __mode = "k" })
TGT.resetGucciSeat = function(seat)
    TGT.gucciDone[seat] = nil
end
TGT.getInventory = function(pl)
    local spawned, plot = nil, nil
    pcall(function() spawned = workspace:FindFirstChild(pl.Name .. "SpawnedInToys") end)
    pcall(function()
        local plots = workspace:FindFirstChild("Plots")
        local items = workspace:FindFirstChild("PlotItems")
        if not (plots and items) then return end
        for _, plotModel in ipairs(plots:GetChildren()) do
            local sign = plotModel:FindFirstChild("PlotSign")
            local owners = sign and sign:FindFirstChild("ThisPlotsOwners")
            if owners then
                for _, sv in ipairs(owners:GetChildren()) do
                    if sv:IsA("StringValue") and sv.Value == pl.Name then
                        plot = items:FindFirstChild(plotModel.Name)
                    end
                end
            end
        end
    end)
    return spawned, plot
end
TGT.removeGucci = function(pl)
    local myChar = player.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local vchar = pl and pl.Character
    local vhum = vchar and vchar:FindFirstChildOfClass("Humanoid")
    local spawned, plot = TGT.getInventory(pl)
    if not (myChar and myHum and myHum.Health > 0 and spawned) then return false end
    local broken = 0
    local function trySeat(seat)
        if not (seat and seat.Parent) then return end
        if TGT.gucciBusy[seat] or TGT.gucciDone[seat] then return end
        local isSeat = false
        pcall(function() isSeat = seat:IsA("VehicleSeat") or seat:IsA("Seat") end)
        if not isSeat then return end
        if seat.Occupant then return end
        TGT.gucciBusy[seat] = true
        local gotWeld, controlKilled = false, false
        local charConn = myChar.ChildAdded:Connect(function(ch)
            if ch:IsA("LocalScript") and string.find(string.lower(ch.Name), "control") ~= nil then
                pcall(function() ch.Enabled = false end)
                pcall(function() ch:Destroy() end)
                controlKilled = true
            end
        end)
        local weldConn = seat.ChildAdded:Connect(function(ch)
            if ch.Name == "SeatWeld" then
                pcall(function() ch.Enabled = false end)
                pcall(function() ch:Destroy() end)
                gotWeld = true
            end
        end)
        local t0 = tick()
        repeat
            pcall(function() seat:Sit(myHum) end)
            task.wait(0.05)
        until gotWeld or (tick() - t0 > 0.5) or not seat.Parent or (vhum and vhum.Health <= 0)
        pcall(function() myHum.Sit = false end)
        if gotWeld then
            local t1 = tick()
            while not controlKilled and myChar.Parent and tick() - t1 < 0.5 do
                task.wait(0.05)
            end
        end
        pcall(function() weldConn:Disconnect() end)
        pcall(function() charConn:Disconnect() end)
        TGT.gucciBusy[seat] = nil
        if gotWeld then
            TGT.gucciDone[seat] = true
            return true
        end
        pcall(function() myHum.Sit = true end)
        task.wait(0.05)
        pcall(function() myHum.Sit = false end)
        return false
    end
    if vhum then
        local seatPart = nil
        pcall(function() seatPart = vhum.SeatPart end)
        if seatPart and not vhum.Sit then
            TGT.gucciDone[seatPart] = nil
            if trySeat(seatPart) then broken = broken + 1 end
        end
    end
    local function scan(container)
        if not container then return end
        for _, m in ipairs(container:GetChildren()) do
            if m:IsA("Model") then
                local seat = nil
                pcall(function()
                    seat = m:FindFirstChildWhichIsA("VehicleSeat") or m:FindFirstChildWhichIsA("Seat")
                end)
                if seat and trySeat(seat) then broken = broken + 1 end
            end
        end
    end
    scan(spawned)
    scan(plot)
    print(string.format("[Target] RemoveGucci %s: сломано сидений %d", tostring(pl and pl.Name), broken))
    return broken > 0
end

TGT.apply = function(silent)
    local hit = 0
    local list = {}
    for pl, on in pairs(TGT.selected) do
        if on then table.insert(list, pl) end
    end
    for _, pl in ipairs(list) do
        if pl and pl.Parent and pl ~= player and pl.Character then
            local vchar = pl.Character
            if TGT.methods.void then pcall(GRAB_API.doVoid, vchar) end
            if TGT.methods.kill then pcall(GRAB_API.doKill, vchar) end
            if TGT.methods.bring then pcall(TGT.doBring, vchar) end
            if TGT.methods.uninvis then pcall(TGT.doUninvis, vchar) end
        if TGT.methods.destroyfood then
            task.spawn(function() pcall(TGT.destroyFood, pl) end)
        end
        if TGT.methods.removegucci then
            task.spawn(function() pcall(TGT.removeGucci, pl) end)
        end
            hit = hit + 1
        end
    end
    TGT.applied = TGT.applied + 1
    TGT.refreshStatus()
    if not silent then
        if hit > 0 then
            notifySelf("Target: " .. TGT.methodNames() .. " → " .. hit)
        else
            notifySelf("Target: некому применять")
        end
    end
    print(string.format("[Target] apply methods=%s targets=%d", TGT.methodNames(), hit))
    return hit
end
TGT.applyBtn.MouseButton1Click:Connect(function()
    TGT.apply(false)
end)
TGT.loopBtn.MouseButton1Click:Connect(function()
    TGT.loopOn = not TGT.loopOn
    TGT.loopBtn.BackgroundColor3 = TGT.loopOn and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
    TGT.loopBtn.TextColor3 = TGT.loopOn and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
    TGT.loopBtn.Text = TGT.loopOn and "Loop: ON (0.35 c)" or "Loop (каждые 0.35 c)"
    print(string.format("[Target] loop=%s", tostring(TGT.loopOn)))
    if TGT.loopOn then
        task.spawn(function()
            while TGT.loopOn do
                pcall(TGT.apply, true)
                task.wait(0.35)
            end
        end)
    end
end)
TGT.rebuild()
Players.PlayerAdded:Connect(function() task.delay(0.5, TGT.rebuild) end)
Players.PlayerRemoving:Connect(function() task.delay(0.2, TGT.rebuild) end)

end


-- ========================================================
-- НОВОГОДНЕЕ ОФОРМЛЕНИЕ МЕНЮ
-- ночное небо, иней, золото, гирлянда под топбаром, снег в контенте
-- ========================================================
function applyNewYearMenu()
    local GOLD  = Color3.fromRGB(255, 209, 130)
    local FROST = Color3.fromRGB(150, 222, 255)
    local EDGE  = Color3.fromRGB(40, 44, 52)
    local NIGHT = Color3.fromRGB(8, 13, 26)

    -- градиент создаётся только если исполнитель умеет ColorSequence;
    -- иначе фон остаётся обычным тёмным цветом (не белым)
    local function grad(parent, c1, c2, rot, t1, t2)
        local g = Instance.new("UIGradient")
        local ok = pcall(function()
            g.Color = ColorSequence.new(c1, c2)
            if t1 or t2 then
                g.Transparency = NumberSequence.new(t1 or 0, t2 or 0)
            end
            g.Rotation = rot or 90
        end)
        if not ok then
            pcall(function() g:Destroy() end)
            return nil
        end
        g.Parent = parent
        return g
    end
    local function strokeOn(obj, color, thickness, transparency)
        local ok, st = pcall(function()
            local s = Instance.new("UIStroke")
            s.Color = color or EDGE
            s.Thickness = thickness or 1
            s.Transparency = transparency or 0
            s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            s.Parent = obj
            return s
        end)
        if ok then return st end
        return nil
    end

    -- ---------- фон окна: зимний градиент ----------
    pcall(function()
        main.BackgroundColor3 = Color3.fromRGB(9, 14, 27)
        grad(main, Color3.fromRGB(27, 40, 74), Color3.fromRGB(8, 12, 24), 90)
        if mainStroke then mainStroke.Color = EDGE; mainStroke.Thickness = 1 end
    end)

    -- ---------- топбар: свечение + гирлянда ----------
    pcall(function()
        local glow = Instance.new("Frame")
        glow.Name = "NYTopGlow"
        glow.Size = UDim2.new(1, 0, 1, 0)
        glow.BackgroundColor3 = Color3.fromRGB(46, 74, 128)
        glow.BorderSizePixel = 0
        glow.ZIndex = 0
        glow.Parent = topBar
        grad(glow, Color3.fromRGB(52, 84, 142), NIGHT, 90, 0.1, 1)
    end)
    pcall(function()
        local garland = Instance.new("Frame")
        garland.Name = "NYGarland"
        garland.Position = UDim2.new(0, 0, 1, -4)
        garland.Size = UDim2.new(1, 0, 0, 6)
        garland.BackgroundTransparency = 1
        garland.BorderSizePixel = 0
        garland.ZIndex = 3
        garland.Parent = topBar
        local palette = { FROST, GOLD, Color3.fromRGB(255, 150, 175), Color3.fromRGB(176, 236, 200) }
        local bulbs = {}
        for i = 1, 32 do
            local b = Instance.new("Frame")
            b.Name = "Bulb"
            b.AnchorPoint = Vector2.new(0.5, 0.5)
            b.Position = UDim2.new((i - 0.5) / 32, 0, 0.5, 0)
            b.Size = UDim2.new(0, 3, 0, 3)
            b.BackgroundColor3 = palette[(i % #palette) + 1]
            b.BorderSizePixel = 0
            b.ZIndex = 3
            b.Parent = garland
            Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
            table.insert(bulbs, { obj = b, phase = i * 0.55 })
        end
        task.spawn(function()
            local t0 = tick()
            while garland.Parent do
                local t = tick() - t0
                for _, bl in ipairs(bulbs) do
                    if bl.obj.Parent then
                        local k = (math.sin(t * 2.2 + bl.phase) + 1) / 2
                        bl.obj.BackgroundTransparency = 0.12 + k * 0.5
                    end
                end
                task.wait(0.08)
            end
        end)
    end)
    pcall(function()
        topLine.Visible = false
    end)

    -- ---------- сайдбар ----------
    pcall(function()
        tabsFrame.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
        grad(tabsFrame, Color3.fromRGB(20, 30, 56), NIGHT, 90)
    end)
    pcall(function()
        sideDivider.BackgroundColor3 = Color3.fromRGB(40, 44, 52)
    end)
    for _, d in ipairs(tabDefs) do
        pcall(function()
            if d.ind then d.ind.BackgroundColor3 = FROST end
            -- вкладки: без обводки, только мягкая подсветка фона через обработчик ниже
        end)
    end

    -- ---------- контент: градиент + снег ----------
    pcall(function()
        container.BackgroundColor3 = Color3.fromRGB(10, 16, 31)
        grad(container, Color3.fromRGB(17, 26, 48), Color3.fromRGB(10, 16, 31), 90)
    end)
    -- ---------- новогодний фон за контентом (ZIndex 0 — под панелями) ----------
    pcall(function()
        local back = Instance.new("Frame")
        back.Name = "NYBackdrop"
        back.Size = UDim2.new(1, 0, 1, 0)
        back.BackgroundTransparency = 1
        back.BorderSizePixel = 0
        back.ZIndex = 2
        back.Parent = container
        -- звёзды
        for i = 1, 28 do
            local st = Instance.new("Frame")
            st.Name = "Star"
            st.AnchorPoint = Vector2.new(0.5, 0.5)
            local sz = 1 + math.random() * 2
            st.Size = UDim2.new(0, sz, 0, sz)
            st.Position = UDim2.new(math.random(), 0, math.random() * 0.75, 0)
            st.BackgroundColor3 = Color3.fromRGB(222, 240, 255)
            st.BackgroundTransparency = 0.55 + math.random() * 0.3
            st.BorderSizePixel = 0
            st.ZIndex = 2
            Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
            st.Parent = back
        end
        -- снежинки-орнаменты
        local function flake(x, y, px, tr, thick)
            local holder = Instance.new("Frame")
            holder.Name = "Snowflake"
            holder.AnchorPoint = Vector2.new(0.5, 0.5)
            holder.Position = UDim2.new(x, 0, y, 0)
            holder.Size = UDim2.new(0, px, 0, px)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.ZIndex = 2
            holder.Parent = back
            for k = 1, 3 do
                local arm = Instance.new("Frame")
                arm.Name = "Arm"
                arm.AnchorPoint = Vector2.new(0.5, 0.5)
                arm.Position = UDim2.new(0.5, 0, 0.5, 0)
                arm.Size = UDim2.new(0, thick or 1, 1, 0)
                arm.Rotation = (k - 1) * 60
                arm.BackgroundColor3 = Color3.fromRGB(186, 226, 255)
                arm.BackgroundTransparency = tr or 0.86
                arm.BorderSizePixel = 0
                arm.ZIndex = 2
                arm.Parent = holder
            end
            return holder
        end
        flake(0.93, 0.10, 70, 0.84, 2)
        flake(0.07, 0.34, 52, 0.86, 1)
        flake(0.88, 0.62, 62, 0.85, 2)
        flake(0.18, 0.80, 44, 0.88, 1)
        flake(0.52, 0.94, 38, 0.89, 1)
        -- ёлки: ярусы + игрушки + гирлянда на ветках
        local baubleCols = {
            Color3.fromRGB(255, 214, 140), Color3.fromRGB(232, 104, 112),
            Color3.fromRGB(150, 222, 255), Color3.fromRGB(250, 170, 200),
            Color3.fromRGB(190, 245, 210),
        }
        local function tree(fracX, pxH, pxW, tr, bottomOff, rot)
            local holder = Instance.new("Frame")
            holder.Name = "Tree"
            holder.AnchorPoint = Vector2.new(0.5, 0.5)
            holder.Position = UDim2.new(fracX, 0, bottomOff or 0.9, 0)
            holder.Size = UDim2.new(0, pxW, 0, pxH)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.Rotation = rot or 0
            holder.ZIndex = 2
            holder.Parent = back
            local rows = 7
            local rowH = pxH / rows
            for i = 1, rows do
                local w = pxW * (rows - i + 1) / rows
                local r = Instance.new("Frame")
                r.Name = "Tier"
                r.AnchorPoint = Vector2.new(0.5, 1)
                r.Position = UDim2.new(0.5, 0, 1, -(i - 1) * rowH)
                r.Size = UDim2.new(0, w, 0, rowH + 1)
                r.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(58, 134, 106) or Color3.fromRGB(46, 116, 90)
                r.BackgroundTransparency = tr or 0.8
                r.BorderSizePixel = 0
                r.ZIndex = 2
                Instance.new("UICorner", r).CornerRadius = UDim.new(0, 3)
                r.Parent = holder
            end
            local trunk = Instance.new("Frame")
            trunk.Name = "Trunk"
            trunk.AnchorPoint = Vector2.new(0.5, 1)
            trunk.Position = UDim2.new(0.5, 0, 1, 0)
            trunk.Size = UDim2.new(0, math.max(6, pxW * 0.14), 0, math.max(6, pxH * 0.1))
            trunk.BackgroundColor3 = Color3.fromRGB(112, 82, 58)
            trunk.BackgroundTransparency = tr or 0.8
            trunk.BorderSizePixel = 0
            trunk.ZIndex = 2
            Instance.new("UICorner", trunk).CornerRadius = UDim.new(0, 2)
            trunk.Parent = holder
            local star = Instance.new("Frame")
            star.Name = "TreeStar"
            star.AnchorPoint = Vector2.new(0.5, 0.5)
            star.Position = UDim2.new(0.5, 0, 0, 2)
            star.Size = UDim2.new(0, math.max(6, pxW * 0.16), 0, math.max(6, pxW * 0.16))
            star.Rotation = 45
            star.BackgroundColor3 = Color3.fromRGB(255, 214, 140)
            star.BackgroundTransparency = math.max(0.2, (tr or 0.8) - 0.18)
            star.BorderSizePixel = 0
            star.ZIndex = 2
            Instance.new("UICorner", star).CornerRadius = UDim.new(0, 1)
            star.Parent = holder
            -- игрушки по ярусам
            local nb = 0
            for i = 2, rows do
                local w = pxW * (rows - i + 1) / rows
                local count = (i % 2 == 0) and 2 or 1
                for b = 1, count do
                    nb = nb + 1
                    local off = ((b == 1) and -1 or 1) * (0.20 + math.random() * 0.20) * (w / pxW)
                    local bb = Instance.new("Frame")
                    bb.Name = "Bauble"
                    bb.AnchorPoint = Vector2.new(0.5, 0.5)
                    bb.Position = UDim2.new(0.5 + off, 0, 1, -((i - 1) * rowH + rowH * 0.55))
                    local sz = 3 + math.random() * 2.5
                    bb.Size = UDim2.new(0, sz, 0, sz)
                    bb.BackgroundColor3 = baubleCols[(nb % #baubleCols) + 1]
                    bb.BackgroundTransparency = math.max(0.3, (tr or 0.8) - 0.25)
                    bb.BorderSizePixel = 0
                    bb.ZIndex = 2
                    Instance.new("UICorner", bb).CornerRadius = UDim.new(1, 0)
                    bb.Parent = holder
                end
            end
            -- гирлянда-зигзаг по ёлке
            for k = 1, 9 do
                local t = k / 10
                local dx = ((k % 2 == 0) and 0.24 or -0.24) * (1 - t * 0.55)
                local dot = Instance.new("Frame")
                dot.Name = "GarlandDot"
                dot.AnchorPoint = Vector2.new(0.5, 0.5)
                dot.Position = UDim2.new(0.5 + dx, 0, 1, -(t * pxH * 0.9 + rowH * 0.35))
                dot.Size = UDim2.new(0, 2, 0, 2)
                dot.BackgroundColor3 = Color3.fromRGB(255, 228, 165)
                dot.BackgroundTransparency = math.max(0.25, (tr or 0.8) - 0.28)
                dot.BorderSizePixel = 0
                dot.ZIndex = 2
                Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                dot.Parent = holder
            end
            return holder
        end
        local function gift(fracX, px, col, tr, bottomOff, rot)
            local g = Instance.new("Frame")
            g.Name = "Gift"
            g.AnchorPoint = Vector2.new(0.5, 0.5)
            g.Position = UDim2.new(fracX, 0, bottomOff or 0.9, 0)
            g.Size = UDim2.new(0, px, 0, px * 0.82)
            g.BackgroundColor3 = col
            g.BackgroundTransparency = tr or 0.78
            g.BorderSizePixel = 0
            g.Rotation = rot or 0
            g.ZIndex = 2
            Instance.new("UICorner", g).CornerRadius = UDim.new(0, 3)
            g.Parent = back
            local rb = Instance.new("Frame")
            rb.Name = "RibbonV"
            rb.AnchorPoint = Vector2.new(0.5, 0.5)
            rb.Position = UDim2.new(0.5, 0, 0.5, 0)
            rb.Size = UDim2.new(0, math.max(3, px * 0.12), 1, 0)
            rb.BackgroundColor3 = Color3.fromRGB(255, 214, 140)
            rb.BackgroundTransparency = tr or 0.78
            rb.BorderSizePixel = 0
            rb.ZIndex = 2
            rb.Parent = g
            local rh = Instance.new("Frame")
            rh.Name = "RibbonH"
            rh.AnchorPoint = Vector2.new(0.5, 0.5)
            rh.Position = UDim2.new(0.5, 0, 0.5, 0)
            rh.Size = UDim2.new(1, 0, 0, math.max(3, px * 0.12))
            rh.BackgroundColor3 = Color3.fromRGB(255, 214, 140)
            rh.BackgroundTransparency = tr or 0.78
            rh.BorderSizePixel = 0
            rh.ZIndex = 2
            rh.Parent = g
            return g
        end
        -- ёлки ровно там, где ты обвёл на скриншоте (координаты по контенту)
        tree(0.21, 0.26, 104, 74, 0.70, -3)
        tree(0.49, 0.31, 96, 68, 0.70, 1)
        tree(0.79, 0.31, 112, 78, 0.68, 2)
        tree(0.49, 0.52, 88, 62, 0.72, -2)
        tree(0.15, 0.65, 100, 70, 0.70, 3)
        tree(0.37, 0.74, 108, 76, 0.68, -3)
        tree(0.87, 0.74, 104, 74, 0.70, 2)
        -- добор по краям, чтобы не было пусто
        tree(0.07, 0.10, 46, 32, 0.84, -2)
        tree(0.66, 0.12, 40, 28, 0.85, 3)
        tree(0.93, 0.16, 50, 34, 0.83, -4)
        tree(0.06, 0.42, 54, 38, 0.82, 2)
        tree(0.94, 0.46, 48, 34, 0.83, -2)
        tree(0.26, 0.92, 70, 48, 0.80, 1)
        tree(0.68, 0.92, 66, 46, 0.81, -3)
        -- подарки рядом с ёлками
        gift(0.28, 0.30, 28, Color3.fromRGB(150, 62, 66), 0.55, -6)
        gift(0.56, 0.36, 24, Color3.fromRGB(60, 106, 150), 0.58, 4)
        gift(0.44, 0.78, 30, Color3.fromRGB(140, 96, 58), 0.55, -3)
        gift(0.80, 0.80, 22, Color3.fromRGB(90, 130, 90), 0.6, 7)
        gift(0.20, 0.72, 26, Color3.fromRGB(170, 90, 130), 0.58, -5)
        -- сугробы внизу
        local drifts = { {0.18, 300, 110, 0.84}, {0.52, 240, 86, 0.86}, {0.84, 280, 120, 0.85} }
        for _, dr in ipairs(drifts) do
            local d = Instance.new("Frame")
            d.Name = "Drift"
            d.AnchorPoint = Vector2.new(0.5, 0.5)
            d.Position = UDim2.new(dr[1], 0, 1, 14)
            d.Size = UDim2.new(0, dr[2], 0, dr[3])
            d.BackgroundColor3 = Color3.fromRGB(206, 230, 255)
            d.BackgroundTransparency = dr[4]
            d.BorderSizePixel = 0
            d.ZIndex = 2
            Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
            d.Parent = back
        end
    end)
    -- ---------- лёгкий мороз ПОВЕРХ панелей (виден на любой вкладке) ----------
    pcall(function()
        local frost = Instance.new("Frame")
        frost.Name = "NYFrost"
        frost.Size = UDim2.new(1, 0, 1, 0)
        frost.BackgroundTransparency = 1
        frost.BorderSizePixel = 0
        frost.ZIndex = 5
        frost.Parent = container
        for _, o in ipairs({
            { 0.50, 0.02, 30 }, { 0.03, 0.36, 38 }, { 0.97, 0.66, 40 },
            { 0.30, 0.98, 34 }, { 0.72, 0.98, 30 },
        }) do
            local holder = Instance.new("Frame")
            holder.Name = "Snowflake"
            holder.AnchorPoint = Vector2.new(0.5, 0.5)
            holder.Position = UDim2.new(o[1], 0, o[2], 0)
            holder.Size = UDim2.new(0, o[3], 0, o[3])
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.ZIndex = 5
            holder.Parent = frost
            for k = 1, 3 do
                local arm = Instance.new("Frame")
                arm.Name = "Arm"
                arm.AnchorPoint = Vector2.new(0.5, 0.5)
                arm.Position = UDim2.new(0.5, 0, 0.5, 0)
                arm.Size = UDim2.new(0, 1, 1, 0)
                arm.Rotation = (k - 1) * 60
                arm.BackgroundColor3 = Color3.fromRGB(196, 230, 255)
                arm.BackgroundTransparency = 0.82
                arm.BorderSizePixel = 0
                arm.ZIndex = 5
                arm.Parent = holder
            end
        end
        local strip = Instance.new("Frame")
        strip.Name = "FrostEdge"
        strip.AnchorPoint = Vector2.new(0, 1)
        strip.Position = UDim2.new(0, 0, 1, 0)
        strip.Size = UDim2.new(1, 0, 0, 64)
        strip.BackgroundColor3 = Color3.fromRGB(206, 232, 255)
        strip.BorderSizePixel = 0
        strip.ZIndex = 5
        strip.Parent = frost
        grad(strip, Color3.fromRGB(206, 232, 255), Color3.fromRGB(206, 232, 255), 90, 1, 0.88)
    end)
    pcall(function()
        local holder = Instance.new("Frame")
        holder.Name = "NYMenuSnow"
        holder.Size = UDim2.new(1, 0, 1, 0)
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.ZIndex = 6
        holder.Parent = container
        local flakes = {}
        for i = 1, 16 do
            local f = Instance.new("Frame")
            f.Name = "Flake"
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            local sz = 2 + math.random() * 3
            f.Size = UDim2.new(0, sz, 0, sz)
            f.BackgroundColor3 = Color3.fromRGB(228, 245, 255)
            f.BackgroundTransparency = 0.62 + math.random() * 0.3
            f.BorderSizePixel = 0
            f.ZIndex = 6
            Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
            f.Parent = holder
            table.insert(flakes, {
                obj = f, x = math.random(), y = math.random(),
                speed = 0.02 + math.random() * 0.05,
                drift = (math.random() - 0.5) * 0.03,
                phase = math.random() * 6.28,
            })
        end
        task.spawn(function()
            local t0 = tick()
            local dt = 1 / 30
            while holder.Parent do
                local now = tick() - t0
                for _, fl in ipairs(flakes) do
                    if fl.obj.Parent then
                        fl.y = fl.y + fl.speed * dt
                        if fl.y > 1.02 then
                            fl.y = -0.02
                            fl.x = math.random()
                        end
                        fl.x = fl.x + fl.drift * dt
                        if fl.x > 1 then fl.x = fl.x - 1 elseif fl.x < 0 then fl.x = fl.x + 1 end
                        local sway = math.sin(now * 0.9 + fl.phase) * 0.01
                        fl.obj.Position = UDim2.new(fl.x + sway, 0, fl.y, 0)
                    end
                end
                task.wait(dt)
            end
        end)
    end)

    -- ---------- футер ----------
    pcall(function()
        bottomBg.BackgroundColor3 = Color3.fromRGB(17, 25, 45)
        grad(bottomBg, Color3.fromRGB(22, 33, 60), Color3.fromRGB(12, 19, 37), 90)
        footerLabel.RichText = true
        footerLabel.Text = "<b>script.drax | FTAP</b>   <font color=\"#ffd180\" face=\"GothamMedium\">🎄 Happy New Year 2027 🎄</font>"
        footerLabel.TextTransparency = 0.2
    end)

    -- ---------- уголки: иней по четырём углам меню, ёлка в сайдбаре, снег в футере ----------
    pcall(function()
        local function flakeAt(parent, x, y, px, tr, z, thick)
            local holder = Instance.new("Frame")
            holder.Name = "Snowflake"
            holder.AnchorPoint = Vector2.new(0.5, 0.5)
            holder.Position = UDim2.new(x, 0, y, 0)
            holder.Size = UDim2.new(0, px, 0, px)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.ZIndex = z or 5
            holder.Parent = parent
            for k = 1, 3 do
                local arm = Instance.new("Frame")
                arm.Name = "Arm"
                arm.AnchorPoint = Vector2.new(0.5, 0.5)
                arm.Position = UDim2.new(0.5, 0, 0.5, 0)
                arm.Size = UDim2.new(0, thick or 1, 1, 0)
                arm.Rotation = (k - 1) * 60
                arm.BackgroundColor3 = Color3.fromRGB(196, 230, 255)
                arm.BackgroundTransparency = tr or 0.86
                arm.BorderSizePixel = 0
                arm.ZIndex = z or 5
                arm.Parent = holder
            end
            return holder
        end
        -- по углам контента
        flakeAt(container, 0.02, 0.03, 42, 0.84, 5)
        flakeAt(container, 0.98, 0.03, 34, 0.86, 5)
        flakeAt(container, 0.02, 0.97, 36, 0.85, 5)
        flakeAt(container, 0.98, 0.97, 44, 0.84, 5)
        -- по углам топбара (справа, слева у логотипа не трогаем)
        flakeAt(topBar, 0.995, 0.5, 22, 0.8, 3)
        -- маленькая ёлка внизу сайдбара
        local mini = Instance.new("Frame")
        mini.Name = "NYMiniTree"
        mini.AnchorPoint = Vector2.new(0.5, 1)
        mini.Position = UDim2.new(0.5, 0, 1, -6)
        mini.Size = UDim2.new(0, 34, 0, 46)
        mini.BackgroundTransparency = 1
        mini.BorderSizePixel = 0
        mini.ZIndex = 4
        mini.Parent = main
        mini.Position = UDim2.new(0, 28, 1, -26)
        mini.AnchorPoint = Vector2.new(0.5, 1)
        local mrows = 6
        local mrh = 46 / mrows
        for i = 1, mrows do
            local w = 34 * (mrows - i + 1) / mrows
            local r = Instance.new("Frame")
            r.Name = "Tier"
            r.AnchorPoint = Vector2.new(0.5, 1)
            r.Position = UDim2.new(0.5, 0, 1, -(i - 1) * mrh)
            r.Size = UDim2.new(0, w, 0, mrh + 1)
            r.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(58, 134, 106) or Color3.fromRGB(46, 116, 90)
            r.BackgroundTransparency = 0.35
            r.BorderSizePixel = 0
            r.ZIndex = 3
            Instance.new("UICorner", r).CornerRadius = UDim.new(0, 2)
            r.Parent = mini
        end
        local mstar = Instance.new("Frame")
        mstar.Name = "TreeStar"
        mstar.AnchorPoint = Vector2.new(0.5, 0.5)
        mstar.Position = UDim2.new(0.5, 0, 0, 1)
        mstar.Size = UDim2.new(0, 7, 0, 7)
        mstar.Rotation = 45
        mstar.BackgroundColor3 = Color3.fromRGB(255, 214, 140)
        mstar.BackgroundTransparency = 0.2
        mstar.BorderSizePixel = 0
        mstar.ZIndex = 4
        Instance.new("UICorner", mstar).CornerRadius = UDim.new(0, 1)
        mstar.Parent = mini
        -- снежинки в футере по краям
        flakeAt(bottomBg, 0.025, 0.5, 16, 0.7, 5)
        flakeAt(bottomBg, 0.975, 0.5, 16, 0.7, 5)
    end)
    -- ============ FRIENDS / WHITELIST ============
    -- Из референса:
    --   Spectate Player   (35801)       : камера на выбранного игрока
    --   TP за спину — НАШ follow (startFollow), референсный LoopTPToPlayer не берём
    -- Вайтлист / Immunity / Auto Whitelist Friends не переносим — только наблюдение.
    FRN = { lists = {}, spectOn = false, spectConn = nil }
    -- выбранный для наблюдения игрок: РОВНО ОДИН
    PICK = { target = nil }
    PICK.get = function()
        local t = PICK.target
        if t and t.Parent then return t end
        return nil
    end

    FRN.toast = function(msg)
        pcall(function() notifySelf(msg) end)
        print("[Friends] " .. tostring(msg))
    end
    FRN.players = function()
        local t = {}
        pcall(function()
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= player then table.insert(t, pl) end
            end
        end)
        table.sort(t, function(a, b) return tostring(a.Name):lower() < tostring(b.Name):lower() end)
        return t
    end
    FRN.nameOf = function(pl)
        local dn = nil
        pcall(function() dn = pl.DisplayName end)
        if dn and dn ~= "" and dn ~= pl.Name then return pl.Name .. "  (" .. dn .. ")" end
        return tostring(pl.Name)
    end
    FRN.focusText = function()
        local f = PICK.get()
        if f then return "Наблюдение: " .. FRN.nameOf(f) end
        return "Наблюдение: никого не выбрано"
    end

    -- groupbox без обводок (UIStroke на новых элементах не добавляем)
    local function frnBox(pos, size, title)
        local box = Instance.new("Frame")
        box.Position = pos
        box.Size = size
        box.BackgroundColor3 = Color3.fromRGB(12, 18, 34)
        box.BorderSizePixel = 0
        box.Parent = pageFriends
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, WIN_R)
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.Size = UDim2.new(1, -20, 0, 34)
        lbl.Font = Enum.Font.Code
        lbl.TextSize = 14
        lbl.RichText = true
        lbl.Text = "<b>" .. title .. "</b>"
        lbl.TextColor3 = SC_FONT
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.AutoLocalize = false
        lbl.Parent = box
        return box
    end
    local function frnButton(parent, name, y, h, text)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Position = UDim2.new(0, 7, 0, y)
        b.Size = UDim2.new(1, -14, 0, h or 28)
        b.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
        b.BorderSizePixel = 0
        b.Text = text or ""
        b.TextColor3 = Color3.fromRGB(178, 198, 220)
        b.Font = Enum.Font.Code
        b.TextSize = 11
        b.TextWrapped = true
        b.AutoButtonColor = false
        b.AutoLocalize = false
        b.Parent = parent
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        return b
    end
    local function frnPaint(btn, on, onText, offText)
        pcall(function()
            btn.BackgroundColor3 = on and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(20, 29, 52)
            btn.TextColor3 = on and Color3.fromRGB(235, 255, 240) or Color3.fromRGB(178, 198, 220)
        end)
        if onText and offText then btn.Text = on and onText or offText end
    end

    -- ===== список игроков: чекбокс «в списке» + кнопка фокуса =====
    FRN.makeList = function(parent, o)
        local st = { query = "", rows = 0 }
        local search = Instance.new("TextBox")
        search.Name = o.searchName
        search.Position = UDim2.new(0, 7, 0, 38)
        search.Size = UDim2.new(1, -14, 0, 24)
        search.BackgroundColor3 = Color3.fromRGB(16, 23, 43)
        search.BorderSizePixel = 0
        search.Text = ""
        search.PlaceholderText = "  поиск по нику"
        search.PlaceholderColor3 = Color3.fromRGB(110, 110, 110)
        search.TextColor3 = Color3.fromRGB(206, 220, 238)
        search.Font = Enum.Font.Code
        search.TextSize = 11
        search.TextXAlignment = Enum.TextXAlignment.Left
        search.ClearTextOnFocus = false
        search.AutoLocalize = false
        search.Parent = parent
        Instance.new("UICorner", search).CornerRadius = UDim.new(0, 6)

        local scroll = Instance.new("ScrollingFrame")
        scroll.Name = o.scrollName
        scroll.Position = UDim2.new(0, 7, 0, 66)
        scroll.Size = UDim2.new(1, -14, 0, o.listHeight or 150)
        scroll.BackgroundColor3 = Color3.fromRGB(16, 23, 43)
        scroll.BorderSizePixel = 0
        scroll.ScrollBarThickness = 4
        scroll.ScrollBarImageColor3 = SC_ACC
        scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        scroll.Parent = parent
        Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 6)

        st.makeRow = function(pl, i)
            local row = Instance.new("TextButton")
            row.Name = "FR_" .. tostring(pl.Name)
            row.Position = UDim2.new(0, 4, 0, 2 + (i - 1) * 26)
            row.Size = UDim2.new(1, -8, 0, 24)
            row.BackgroundColor3 = Color3.fromRGB(20, 29, 52)
            row.BorderSizePixel = 0
            row.Text = ""
            row.AutoButtonColor = false
            row.AutoLocalize = false
            row.Parent = scroll
            local chk = Instance.new("Frame")
            chk.Size = UDim2.new(0, 14, 0, 14)
            chk.Position = UDim2.new(0, 6, 0.5, -7)
            chk.BorderSizePixel = 0
            chk.Parent = row
            Instance.new("UICorner", chk).CornerRadius = UDim.new(0, 3)
            local tick = Instance.new("TextLabel")
            tick.BackgroundTransparency = 1
            tick.Size = UDim2.new(1, 0, 1, 0)
            tick.Font = Enum.Font.Code
            tick.TextSize = 12
            tick.Text = "✓"
            tick.TextColor3 = Color3.fromRGB(120, 240, 160)
            tick.AutoLocalize = false
            tick.Parent = chk
            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Position = UDim2.new(0, 26, 0, 0)
            lbl.Size = UDim2.new(1, -56, 1, 0)
            lbl.Font = Enum.Font.Code
            lbl.TextSize = 11
            lbl.TextXAlignment = Enum.TextXAlignment.Left
            lbl.TextTruncate = Enum.TextTruncate.AtEnd
            lbl.AutoLocalize = false
            lbl.Text = FRN.nameOf(pl)
            lbl.Parent = row

            -- НАБЛЮДЕНИЕ: выбор строго по одному. Отмечен ровно один игрок.
            local selected = (PICK.target == pl)
            chk.BackgroundColor3 = selected and Color3.fromRGB(60, 160, 100) or Color3.fromRGB(12, 18, 34)
            tick.Visible = selected
            row.BackgroundColor3 = selected and Color3.fromRGB(30, 50, 40) or Color3.fromRGB(20, 29, 52)
            lbl.TextColor3 = selected and Color3.fromRGB(225, 255, 235) or Color3.fromRGB(198, 214, 234)

            row.MouseButton1Click:Connect(function()
                -- радио: отмечаем этого и снимаем со всех остальных
                if PICK.target == pl then
                    PICK.target = nil
                else
                    PICK.target = pl
                end
                pcall(function() FRN.rebuildAll() end)
            end)
            return row
        end
        st.rebuild = function()
            for _, c in ipairs(scroll:GetChildren()) do
                if c:IsA("TextButton") or c.Name == "EmptyLabel" then c:Destroy() end
            end
            local i = 0
            for _, pl in ipairs(FRN.players()) do
                local needle = (tostring(pl.Name) .. " " .. tostring(FRN.nameOf(pl))):lower()
                if st.query == "" or needle:find(st.query, 1, true) then
                    i = i + 1
                    pcall(st.makeRow, pl, i)
                end
            end
            if i == 0 then
                local empty = Instance.new("TextLabel")
                empty.Name = "EmptyLabel"
                empty.Position = UDim2.new(0, 6, 0, 6)
                empty.Size = UDim2.new(1, -12, 0, 18)
                empty.BackgroundTransparency = 1
                empty.Font = Enum.Font.Code
                empty.TextSize = 11
                empty.Text = "нет игроков"
                empty.TextColor3 = Color3.fromRGB(120, 140, 165)
                empty.TextXAlignment = Enum.TextXAlignment.Left
                empty.AutoLocalize = false
                empty.Parent = scroll
            end
            st.rows = i
            scroll.CanvasSize = UDim2.new(0, 0, 0, 6 + i * 26)
        end
        pcall(function()
            search:GetPropertyChangedSignal("Text"):Connect(function()
                st.query = string.lower(search.Text or "")
                pcall(st.rebuild)
            end)
        end)
        st.scroll = scroll
        st.search = search
        table.insert(FRN.lists, st)
        return st
    end
    FRN.rebuildAll = function()
        for _, st in ipairs(FRN.lists) do pcall(st.rebuild) end
        pcall(function()
            FRN.focusLbl.Text = FRN.focusText()
        end)
    end

    -- ===== колонка 1: список игроков (выбор одного) =====
    local wlBox = frnBox(UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -3, 0, 300), "Игроки")
    FRN.wlList = FRN.makeList(wlBox, { searchName = "PlayerSearch",
        scrollName = "PlayerRows", listHeight = 200 })
    local wlHint = Instance.new("TextLabel")
    wlHint.BackgroundTransparency = 1
    wlHint.Position = UDim2.new(0, 9, 0, 274)
    wlHint.Size = UDim2.new(1, -18, 0, 20)
    wlHint.Font = Enum.Font.Code
    wlHint.TextSize = 9
    wlHint.TextWrapped = true
    wlHint.TextColor3 = Color3.fromRGB(128, 148, 172)
    wlHint.TextXAlignment = Enum.TextXAlignment.Left
    wlHint.TextYAlignment = Enum.TextYAlignment.Top
    wlHint.AutoLocalize = false
    wlHint.Text = "Клик по нику — выбирает ОДНОГО для наблюдения, остальные снимаются."
    wlHint.Parent = wlBox

    -- ===== правая колонка: PLAYERS =====
    local plBox = frnBox(UDim2.new(0.5, 3, 0, 0), UDim2.new(0.5, -3, 0, 152), "Наблюдение")
    FRN.spectBtn = frnButton(plBox, "SpectateBtn", 38, 28, "Spectate: OFF")
    FRN.tpBtn = frnButton(plBox, "TpToPlayerBtn", 72, 28, "TP за спину (наш follow)")
    FRN.loopTpBtn = frnButton(plBox, "StopFollowBtn", 106, 28, "Стоп follow")
    FRN.focusLbl = Instance.new("TextLabel")
    FRN.focusLbl.BackgroundTransparency = 1
    FRN.focusLbl.Position = UDim2.new(0, 9, 0, 138)
    FRN.focusLbl.Size = UDim2.new(1, -18, 0, 12)
    FRN.focusLbl.Font = Enum.Font.Code
    FRN.focusLbl.TextSize = 10
    FRN.focusLbl.Text = "Наблюдение: никого не выбрано"
    FRN.focusLbl.TextColor3 = Color3.fromRGB(150, 172, 198)
    FRN.focusLbl.TextXAlignment = Enum.TextXAlignment.Left
    FRN.focusLbl.AutoLocalize = false
    FRN.focusLbl.Parent = plBox

    -- ===== Spectate Player (референс LoopSpectatePlayer, 35801) =====
    FRN.setSpectate = function(on)
        FRN.spectOn = on
        if FRN.spectConn then pcall(function() FRN.spectConn:Disconnect() end) FRN.spectConn = nil end
        frnPaint(FRN.spectBtn, on, "Spectate: ON", "Spectate: OFF")
        local cam = workspace.CurrentCamera
        if not on then
            local myHum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if cam and myHum then pcall(function() cam.CameraSubject = myHum end) end
            return
        end
        FRN.spectConn = RunService.RenderStepped:Connect(function()
            if not FRN.spectOn then return end
            local target = PICK.get()
            local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
            local cam2 = workspace.CurrentCamera
            if cam2 and hum then pcall(function() cam2.CameraSubject = hum end) end
        end)
        print("[Friends] spectate=" .. tostring(on))
    end
    FRN.spectBtn.MouseButton1Click:Connect(function() FRN.setSpectate(not FRN.spectOn) end)

    -- ===== TP за спину: наш FOLLOW v3 (startFollow / stopFollow) =====
    -- Референсный LoopTPToPlayer (CFrame * CFrame.new(0,0,2)) не переносим —
    -- у нас свой follow: плавный подлёт за спину через PlatformStand + Physics.
    FRN.paintFollow = function(on, target)
        frnPaint(FRN.tpBtn, on, "Follow: ON" .. (target and (" (" .. tostring(target.Name) .. ")") or ""),
            "TP за спину (наш follow)")
    end
    FRN.followTarget = function(silent)
        local target = PICK.get()
        if not target then
            if not silent then FRN.toast("Друзья: выбери игрока в списке") end
            return false
        end
        if not target.Character then
            if not silent then FRN.toast("Друзья: нет персонажа цели") end
            return false
        end
        local tchar = target.Character
        if not (tchar:FindFirstChild("HumanoidRootPart") or tchar:FindFirstChild("Torso")) then
            if not silent then FRN.toast("Друзья: у цели нет HRP") end
            return false
        end
        pcall(startFollow, target)
        local ok = (followPlayer == target)
        if not ok then
            FRN.paintFollow(false)
            if not silent then FRN.toast("Друзья: follow не запустился") end
            return false
        end
        FRN.paintFollow(true, target)
        if not silent then FRN.toast("Follow -> " .. tostring(target.Name)) end
        return true
    end
    FRN.stopFollowNow = function()
        pcall(stopFollow)
        FRN.paintFollow(false)
        print("[Friends] follow stopped")
    end
    -- псевдоним для консоли/проверок
    FRN.tpTo = FRN.followTarget
    FRN.tpBtn.MouseButton1Click:Connect(function()
        if followPlayer then FRN.stopFollowNow() else pcall(FRN.followTarget, false) end
    end)
    FRN.loopTpBtn.MouseButton1Click:Connect(function() FRN.stopFollowNow() end)

    -- обновляем список при входе/выходе игроков
    pcall(function()
        Players.PlayerAdded:Connect(function() task.delay(0.5, function() pcall(FRN.rebuildAll) end) end)
        Players.PlayerRemoving:Connect(function(pl)
            if PICK.target == pl then PICK.target = nil end
            pcall(function() FRN.rebuildAll() end)
            task.delay(0.2, function() pcall(FRN.rebuildAll) end)
        end)
    end)
    pcall(FRN.rebuildAll)
    pcall(function()
        -- для проверок/консоли
        print("[Friends] page ready: lists=" .. tostring(#FRN.lists))
    end)

    -- ---------- мягкое переключение вкладок: контент плавно проявляется ----------
    pcall(function()
        local softTab = TweenInfo.new(0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
        local pages = { pageMain, pageColor, pageProtect, pageJokes, pageGrabs, pageTarget, pageFriends }
        local groups = {}
        local any = false
        for _, pg in ipairs(pages) do
            if pg then
                local ok, g = pcall(function()
                    local cg = Instance.new("CanvasGroup")
                    cg.Name = "NYFade_" .. tostring(pg.Name)
                    cg.Size = UDim2.new(1, 0, 1, 0)
                    cg.Position = UDim2.new(0, 0, 0, 0)
                    cg.BackgroundTransparency = 1
                    cg.GroupTransparency = 0
                    cg.Parent = container
                    pg.Parent = cg
                    return cg
                end)
                if ok and g then
                    groups[pg] = g
                    any = true
                end
            end
        end
        if not any then return end
        local prevSelect = selectTab
        selectTab = function(which)
            if prevSelect then prevSelect(which) end
            local page = nil
            for _, d in ipairs(tabDefs) do
                if d.key == which then page = d.page end
            end
            local g = page and groups[page]
            if g then
                g.GroupTransparency = 1
                TweenService:Create(g, softTab, { GroupTransparency = 0 }):Play()
            end
        end
        -- текущая вкладка тоже вводится мягко, без «вспышки»
        local g0 = groups[pageMain]
        if g0 then
            g0.GroupTransparency = 1
            TweenService:Create(g0, softTab, { GroupTransparency = 0 }):Play()
        end
    end)

    -- ---------- нежные взаимодействия без обводок: мягкое затемнение ----------
    local soft = TweenInfo.new(0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    local press = TweenInfo.new(0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
    for _, o in ipairs(main:GetDescendants()) do
        if o:IsA("TextButton") then
            local base = nil
            local down = false
            local function tint(k)
                if base == nil then return end
                pcall(function()
                    TweenService:Create(o, o._nyDown and press or soft, {
                        BackgroundTransparency = math.min(0.88, base + k),
                    }):Play()
                end)
            end
            o.MouseEnter:Connect(function()
                if down then return end
                base = o.BackgroundTransparency or 0
                tint(0.1)
            end)
            o.MouseLeave:Connect(function()
                down = false
                if base == nil then base = 0 end
                pcall(function() TweenService:Create(o, soft, { BackgroundTransparency = base }):Play() end)
            end)
            pcall(function()
                o.MouseButton1Down:Connect(function()
                    down = true
                    o._nyDown = true
                    if base == nil then base = o.BackgroundTransparency or 0 end
                    tint(0.2)
                end)
            end)
            pcall(function()
                o.MouseButton1Up:Connect(function()
                    down = false
                    o._nyDown = false
                    tint(0.1)
                end)
            end)
            pcall(function()
                o.MouseButton1Click:Connect(function()
                    task.delay(0.22, function()
                        if not down and base ~= nil then
                            pcall(function() TweenService:Create(o, soft, { BackgroundTransparency = base }):Play() end)
                        end
                    end)
                end)
            end)
        end
    end
    -- ни одной обводки в меню: всё, что осталось, гасим
    for _, d in ipairs(main:GetDescendants()) do
        if d:IsA("UIStroke") then
            pcall(function() d.Transparency = 1 end)
            pcall(function() d.Enabled = false end)
        end
    end

end

setupJokesPage()
setupTargetPage()
applyNewYearMenu()


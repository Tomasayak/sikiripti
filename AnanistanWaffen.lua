Luau Obfuscator
Enter Luau Code:
-- [[ ϟϟ ACC HUB // COMMAND CENTER EDITION ϟϟ ]] --

UIS = game:GetService("UserInputService")
TweenService = game:GetService("TweenService")
CoreGui = game:GetService("CoreGui")
Players = game:GetService("Players")
RunService = game:GetService("RunService")
HttpService = game:GetService("HttpService")
TeleportService = game:GetService("TeleportService")
TextChatService = game:GetService("TextChatService")

-- ACC AUTO FPS UNLOCKER
-- Executor destekliyorsa FPS sınırını 1000'e ayarlar ve script açık kaldığı sürece
-- periyodik olarak yeniden uygular. Gerçek FPS donanım/oyun yüküne bağlıdır.
_G.ACC_AutoFPSUnlockerToken = (_G.ACC_AutoFPSUnlockerToken or 0) + 1
local ACC_AutoFPSUnlockerToken = _G.ACC_AutoFPSUnlockerToken
local ACC_FPSUnlockerAvailable = type(setfpscap) == "function"
local function ACC_ApplyFPSUnlock()
    if not ACC_FPSUnlockerAvailable then return false end
    local ok = pcall(function() setfpscap(1000) end)
    return ok
end
ACC_ApplyFPSUnlock()
task.spawn(function()
    while _G.ACC_AutoFPSUnlockerToken == ACC_AutoFPSUnlockerToken do
        ACC_ApplyFPSUnlock()
        task.wait(8)
    end
end)
-- LocalPlayer bazı istemcilerde script ilk çalıştığında henüz hazır olmayabilir.-
player = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- Önceki çalıştırmadan kalan arayüzleri/bağlantıları temizle; çift yükleme bellek ve FPS çökmesine yol açabilir.
pcall(function()
    if type(_G.ananistancommandcenterCleanup) == "function" then
        _G.ananistancommandcenterCleanup()
    end
end)
pcall(function()
    local containers = {CoreGui, player:FindFirstChildOfClass("PlayerGui")}
    for _, container in ipairs(containers) do
        if container then
            for _, child in ipairs(container:GetChildren()) do
                if child.Name == "ananistancommandcenterUI"
                    or child.Name == "ACC_OptimizedIntro"
                    or child.Name == "ACC_FullscreenIntro"
                    or child.Name == "ACC_PresenceConsent" then
                    pcall(function() child:Destroy() end)
                end
            end
        end
    end
end)

-- ACC HUB: kalıcı kullanıcı dizini izni + dil tercihi. İzin sürümü değişirse tekrar sorulur.
local ACC_CONSENT_FILE = "ACC_PRESENCE_CONSENT_V2.txt"
local ACC_LANGUAGE_FILE = "ACC_LANGUAGE_V1.txt"
local ACC_Language = "Türkçe"
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(ACC_LANGUAGE_FILE) then
        local saved = tostring(readfile(ACC_LANGUAGE_FILE))
        if saved == "English" or saved == "Türkçe" then ACC_Language = saved end
    end
end)
local ACC_ConsentAcceptedThisRun = false
local function ACC_HasSavedConsent()
    local ok, accepted = pcall(function()
        return type(isfile) == "function" and type(readfile) == "function"
            and isfile(ACC_CONSENT_FILE) and tostring(readfile(ACC_CONSENT_FILE)) == "ACC_CONSENT_V2_ACCEPTED"
    end)
    return ok and accepted == true
end
local function ACC_SaveConsent()
    local ok = pcall(function()
        assert(type(writefile) == "function", "writefile desteklenmiyor")
        writefile(ACC_CONSENT_FILE, "ACC_CONSENT_V2_ACCEPTED")
    end)
    return ok
end
local function ACC_ShowPresenceConsent()
    local english = ACC_Language == "English"
    local consentGui = Instance.new("ScreenGui")
    consentGui.Name = "ACC_PresenceConsent"
    consentGui.ResetOnSpawn = false
    consentGui.IgnoreGuiInset = true
    consentGui.DisplayOrder = 1000000
    pcall(function() consentGui.Parent = CoreGui end)
    if not consentGui.Parent then pcall(function() consentGui.Parent = player:WaitForChild("PlayerGui") end) end
    if not consentGui.Parent then return false end

    local backdrop = Instance.new("Frame")
    backdrop.Size = UDim2.fromScale(1, 1)
    backdrop.BackgroundColor3 = Color3.fromRGB(4, 7, 13)
    backdrop.BackgroundTransparency = 0.22
    backdrop.BorderSizePixel = 0
    backdrop.Parent = consentGui

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(500, 350)
    panel.Position = UDim2.new(0.5, -250, 0.5, -175)
    panel.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    panel.BorderSizePixel = 0
    panel.Parent = backdrop
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)
    local stroke = Instance.new("UIStroke", panel)
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.08
    stroke.Thickness = 1.2

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(1, 0, 0, 4)
    accent.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
    accent.BorderSizePixel = 0
    accent.Parent = panel
    Instance.new("UICorner", accent).CornerRadius = UDim.new(0, 18)

    local eyebrow = Instance.new("TextLabel")
    eyebrow.Size = UDim2.new(1, -40, 0, 18)
    eyebrow.Position = UDim2.fromOffset(22, 20)
    eyebrow.BackgroundTransparency = 1
    eyebrow.Font = Enum.Font.GothamBold
    eyebrow.Text = "ACC HUB  /  PRIVACY CENTER"
    eyebrow.TextColor3 = Color3.fromRGB(190, 190, 190)
    eyebrow.TextSize = 10
    eyebrow.TextXAlignment = Enum.TextXAlignment.Left
    eyebrow.Parent = panel

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -40, 0, 34)
    title.Position = UDim2.fromOffset(22, 45)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = english and "USER DIRECTORY PERMISSION" or "KULLANICI DİZİNİ İZNİ"
    title.TextColor3 = Color3.fromRGB(242, 246, 255)
    title.TextSize = 19
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, -44, 0, 150)
    info.Position = UDim2.fromOffset(22, 91)
    info.BackgroundTransparency = 1
    info.Font = Enum.Font.Gotham
    info.Text = english
        and "By accepting, this session will be listed in the ACC HUB user directory while the hub is running. Your Roblox UserId, username, experience/place ID and server session ID are sent to the Cloudflare Worker. Your Roblox username is shown unmasked to other opted-in ACC users in the directory. Game presence observations may be kept in their local session history. Participants with the command password can send you a pager message or a leave-game request; the request is only handled by this opted-in ACC client. Choose Decline if you do not want to participate."
        or "‘Okudum, kabul ediyorum’ seçersen ACC HUB açık olduğu sürece bu oturum ACC HUB kullanıcı dizininde listelenir. Roblox UserId'n, kullanıcı adın, oyun/place ID ve sunucu oturum ID bilgilerin Cloudflare Worker'a gönderilir. Roblox kullanıcı adın, dizine katılan diğer ACC kullanıcılarına sansürsüz gösterilir. Görüldüğü oyunlar yalnızca diğer istemcilerin yerel oturum geçmişinde tutulabilir. Parolayı bilen katılımcılar sana pager bildirimi veya oyundan ayrılma isteği gönderebilir; bu istek sadece rıza veren ACC istemcisinde işlenir. Katılmak istemiyorsan Reddet'i seç."
    info.TextColor3 = Color3.fromRGB(181, 193, 213)
    info.TextSize = 12
    info.TextWrapped = true
    info.TextYAlignment = Enum.TextYAlignment.Top
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.Parent = panel

    local note = Instance.new("TextLabel")
    note.Size = UDim2.new(1, -44, 0, 20)
    note.Position = UDim2.fromOffset(22, 250)
    note.BackgroundTransparency = 1
    note.Font = Enum.Font.Gotham
    note.Text = english and "Your choice is saved on this device." or "Tercihin bu cihazda saklanır."
    note.TextColor3 = Color3.fromRGB(125, 140, 164)
    note.TextSize = 10
    note.TextXAlignment = Enum.TextXAlignment.Left
    note.Parent = panel

    local accept = Instance.new("TextButton")
    accept.Size = UDim2.new(0.58, -8, 0, 44)
    accept.Position = UDim2.new(0, 22, 1, -62)
    accept.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
    accept.BorderSizePixel = 0
    accept.Font = Enum.Font.GothamBold
    accept.Text = english and "I UNDERSTAND & ACCEPT" or "OKUDUM, KABUL EDİYORUM"
    accept.TextColor3 = Color3.new(1, 1, 1)
    accept.TextSize = 11
    accept.Parent = panel
    Instance.new("UICorner", accept).CornerRadius = UDim.new(0, 10)

    local decline = Instance.new("TextButton")
    decline.Size = UDim2.new(0.42, -8, 0, 44)
    decline.Position = UDim2.new(0.58, 0, 1, -62)
    decline.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    decline.BorderSizePixel = 0
    decline.Font = Enum.Font.GothamBold
    decline.Text = english and "DECLINE" or "REDDET"
    decline.TextColor3 = Color3.fromRGB(230, 235, 245)
    decline.TextSize = 12
    decline.Parent = panel
    Instance.new("UICorner", decline).CornerRadius = UDim.new(0, 10)

    local termsBtn = Instance.new("TextButton")
    termsBtn.Size = UDim2.fromOffset(112, 22)
    termsBtn.Position = UDim2.new(1, -134, 0, 248)
    termsBtn.BackgroundTransparency = 1
    termsBtn.Font = Enum.Font.GothamBold
    termsBtn.Text = "TERMS OF SERVICE"
    termsBtn.TextColor3 = Color3.fromRGB(190, 190, 190)
    termsBtn.TextSize = 9
    termsBtn.Parent = panel
    local showingTerms = false
    local originalInfoText = info.Text
    termsBtn.MouseButton1Click:Connect(function()
        showingTerms = not showingTerms
        if showingTerms then
            info.Text = "TERMS OF SERVICE\n\nACC Bu hizmet şartlarını kabul ederek bilgilerinin elde edilebileceğini kabul etmiş olursun (Şuan oynadığın oyun, cihaz detayların VB.). HUB arayüzündeki özellikleri kendi sorumluluğunda kullan. Oyun deneyimini, diğer oyuncuları veya Roblox hizmetlerini olumsuz etkileyebilecek kullanımlardan kaçın. Üçüncü taraf executor, ağ bağlantısı ve oyun güncellemelerinden kaynaklanan hatalar garanti kapsamında değildir. Kullanıcı dizinine katılım yalnızca bu formdaki açık rızanla etkinleşir. İstediğin zaman HUB'ı kapatabilirsin. "
            termsBtn.Text = "GERİ DÖN"
        else
            info.Text = originalInfoText
            termsBtn.Text = "TERMS OF SERVICE"
        end
    end)

    local choice = nil
    accept.MouseButton1Click:Connect(function() choice = true; ACC_SaveConsent() end)
    decline.MouseButton1Click:Connect(function() choice = false end)
    repeat task.wait() until choice ~= nil or not consentGui.Parent
    pcall(function() consentGui:Destroy() end)
    return choice == true
end

if ACC_HasSavedConsent() then
    ACC_ConsentAcceptedThisRun = true
else
    ACC_ConsentAcceptedThisRun = ACC_ShowPresenceConsent()
    if not ACC_ConsentAcceptedThisRun then return end
    -- If executor file APIs are unavailable, the session still works but consent cannot persist across executions.
    ACC_SaveConsent()
end
if not ACC_ConsentAcceptedThisRun then return end
_G.ACC_PresenceConsentAccepted = true

-- Kullanıcı dizini izni bu cihazda kaydedildi; presence kaydı aşağıdaki modülde başlatılır.

-- Başlangıçta kullanılmayan HTTP isteği kaldırıldı.
-- Gereksiz ağ beklemesi ve executor yükü oluşturuyordu.

-- [[ ϟϟ ACC HUB INTRO // OVERDRIVE v2 (legacy, inactive) ]] --
function accShowIntroLegacy()
    local parentGui = CoreGui
    pcall(function() parentGui = game:GetService("CoreGui") end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "ACC_Intro"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    pcall(function() gui.Parent = parentGui end)
    if not gui.Parent then
        pcall(function() gui.Parent = player:WaitForChild("PlayerGui", 5) end)
    end
    if not gui.Parent then return end

    local function tw(o, props, duration, style, direction)
        local ok, tween = pcall(function()
            return TweenService:Create(
                o,
                TweenInfo.new(
                    duration or 0.35,
                    style or Enum.EasingStyle.Quint,
                    direction or Enum.EasingDirection.Out
                ),
                props
            )
        end)
        if ok and tween then
            tween:Play()
            return tween
        end
    end

    local function make(class, props, parent)
        local obj = Instance.new(class)
        for k, v in pairs(props or {}) do
            pcall(function() obj[k] = v end)
        end
        obj.Parent = parent
        return obj
    end

    local bg = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(2, 2, 6),
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
    }, gui)

    local vig = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, bg)

    local grid = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, bg)

    local gridLines = {}
    for i = 0, 20 do
        local x = make("Frame", {
            Size = UDim2.new(0, 1, 1, 0),
            Position = UDim2.new(i / 20, 0, 0, 0),
            BackgroundColor3 = Color3.fromRGB(50, 60, 90),
            BackgroundTransparency = 0.92,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, grid)
        table.insert(gridLines, x)
        tw(x, {BackgroundTransparency = 0.97}, 1.6 + i * 0.03, Enum.EasingStyle.Sine)
    end
    for i = 0, 12 do
        local y = make("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, i / 12, 0),
            BackgroundColor3 = Color3.fromRGB(50, 60, 90),
            BackgroundTransparency = 0.94,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, grid)
        table.insert(gridLines, y)
        tw(y, {BackgroundTransparency = 0.98}, 1.4 + i * 0.04, Enum.EasingStyle.Sine)
    end

    local function makeScan(delay, speed, thick, alpha)
        local scan = make("Frame", {
            Size = UDim2.new(1, 0, 0, thick or 2),
            Position = UDim2.new(0, 0, -0.08, 0),
            BackgroundColor3 = Color3.fromRGB(220, 230, 255),
            BackgroundTransparency = alpha or 0.75,
            BorderSizePixel = 0,
            ZIndex = 5,
        }, bg)
        task.delay(delay or 0, function()
            if not gui.Parent then return end
            tw(scan, {Position = UDim2.new(0, 0, 1.1, 0)}, speed or 1.4, Enum.EasingStyle.Linear)
        end)
        return scan
    end
    makeScan(0.05, 1.35, 2, 0.72)
    makeScan(0.55, 1.15, 1, 0.85)
    makeScan(1.1, 1.55, 3, 0.88)

    local topBar = make("Frame", {
        Size = UDim2.new(0, 0, 0, 2),
        Position = UDim2.new(0.5, 0, 0, 24),
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = Color3.fromRGB(240, 245, 255),
        BorderSizePixel = 0,
        ZIndex = 20,
    }, bg)
    local bottomBar = make("Frame", {
        Size = UDim2.new(0, 0, 0, 1),
        Position = UDim2.new(0.5, 0, 1, -24),
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundColor3 = Color3.fromRGB(120, 130, 160),
        BorderSizePixel = 0,
        ZIndex = 20,
    }, bg)
    tw(topBar, {Size = UDim2.new(0.78, 0, 0, 2)}, 0.7, Enum.EasingStyle.Quint)
    tw(bottomBar, {Size = UDim2.new(0.55, 0, 0, 1)}, 0.85, Enum.EasingStyle.Quint)

    local center = make("Frame", {
        Size = UDim2.new(1, -40, 1, -80),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, bg)

    local rings = {}
    local ringSpecs = {
        {size = 280, stroke = Color3.fromRGB(140, 150, 180), thick = 1, t = 0.72, rotSpeed = 18},
        {size = 200, stroke = Color3.fromRGB(230, 235, 255), thick = 1.5, t = 0.45, rotSpeed = -28},
        {size = 130, stroke = Color3.fromRGB(180, 200, 255), thick = 1, t = 0.55, rotSpeed = 36},
    }
    for i, spec in ipairs(ringSpecs) do
        local ring = make("Frame", {
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0.5, 0, 0.46, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 6 + i,
            Rotation = 0,
        }, center)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
        make("UIStroke", {
            Thickness = spec.thick,
            Color = spec.stroke,
            Transparency = spec.t,
        }, ring)
        table.insert(rings, {obj = ring, speed = spec.rotSpeed, target = spec.size})
        tw(ring, {Size = UDim2.new(0, spec.size, 0, spec.size)}, 0.75 + i * 0.08, Enum.EasingStyle.Back)
    end

    local crossH = make("Frame", {
        Size = UDim2.new(0, 0, 0, 1),
        Position = UDim2.new(0.5, 0, 0.46, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(210, 220, 245),
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        ZIndex = 9,
    }, center)
    local crossV = make("Frame", {
        Size = UDim2.new(0, 1, 0, 0),
        Position = UDim2.new(0.5, 0, 0.46, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(210, 220, 245),
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        ZIndex = 9,
    }, center)
    tw(crossH, {Size = UDim2.new(0, 340, 0, 1), BackgroundTransparency = 0.15}, 0.55, Enum.EasingStyle.Quart)
    tw(crossV, {Size = UDim2.new(0, 1, 0, 340), BackgroundTransparency = 0.15}, 0.55, Enum.EasingStyle.Quart)

    local core = make("Frame", {
        Size = UDim2.new(0, 4, 0, 4),
        Position = UDim2.new(0.5, 0, 0.46, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(250, 252, 255),
        BorderSizePixel = 0,
        ZIndex = 15,
    }, center)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, core)
    tw(core, {Size = UDim2.new(0, 14, 0, 14)}, 0.45, Enum.EasingStyle.Back)

    local logoShadow = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 90),
        Position = UDim2.new(0, 4, 0.46, -48),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack,
        TextSize = 64,
        TextColor3 = Color3.fromRGB(10, 12, 22),
        TextTransparency = 1,
        Text = "",
        ZIndex = 16,
    }, center)

    local logo = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 90),
        Position = UDim2.new(0, 0, 0.46, -52),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack,
        TextSize = 64,
        TextColor3 = Color3.fromRGB(248, 250, 255),
        TextStrokeTransparency = 0.5,
        TextTransparency = 1,
        Text = "",
        ZIndex = 17,
    }, center)

    local sub = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0.62, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(170, 180, 210),
        TextTransparency = 1,
        Text = "",
        ZIndex = 17,
    }, center)

    local status = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.new(0, 0, 0.69, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(100, 115, 145),
        TextTransparency = 1,
        Text = "",
        ZIndex = 17,
    }, center)

    local progressBack = make("Frame", {
        Size = UDim2.new(0, 380, 0, 3),
        Position = UDim2.new(0.5, 0, 0.78, 0),
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = Color3.fromRGB(40, 45, 60),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 17,
    }, center)
    local progress = make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(240, 245, 255),
        BorderSizePixel = 0,
        ZIndex = 18,
    }, progressBack)

    make("TextLabel", {
        Size = UDim2.new(0, 240, 0, 18),
        Position = UDim2.new(0, 22, 1, -42),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(85, 95, 120),
        Text = "ACC // SECURE SESSION",
        ZIndex = 18,
    }, bg)
    local rightTag = make("TextLabel", {
        Size = UDim2.new(0, 280, 0, 18),
        Position = UDim2.new(1, -300, 1, -42),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(85, 95, 120),
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "LOCAL // BOOT SEQUENCE",
        ZIndex = 18,
    }, bg)

    task.spawn(function()
        while gui and gui.Parent do
            for _, r in ipairs(rings) do
                if r.obj and r.obj.Parent then
                    tw(r.obj, {Rotation = r.obj.Rotation + r.speed}, 0.2, Enum.EasingStyle.Linear)
                end
            end
            task.wait(0.2)
        end
    end)

    task.spawn(function()
        while gui and gui.Parent do
            tw(core, {Size = UDim2.new(0, 18, 0, 18)}, 0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            task.wait(0.35)
            if not (gui and gui.Parent) then break end
            tw(core, {Size = UDim2.new(0, 10, 0, 10)}, 0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
            task.wait(0.35)
        end
    end)

    tw(progress, {Size = UDim2.new(0.18, 0, 1, 0)}, 0.3, Enum.EasingStyle.Quint)
    task.wait(0.25)
    tw(progress, {Size = UDim2.new(0.42, 0, 1, 0)}, 0.38, Enum.EasingStyle.Quint)
    task.wait(0.28)
    tw(progress, {Size = UDim2.new(0.68, 0, 1, 0)}, 0.4, Enum.EasingStyle.Quint)
    task.wait(0.2)

    local full = "ϟϟ ACC HUB ϟϟ"
    logo.Text = ""
    logoShadow.Text = ""
    for i = 1, #full do
        local part = string.sub(full, 1, i)
        logo.Text = part
        logoShadow.Text = part
        if i == 1 then
            tw(logo, {TextTransparency = 0}, 0.2, Enum.EasingStyle.Quad)
            tw(logoShadow, {TextTransparency = 0.7}, 0.2, Enum.EasingStyle.Quad)
        end
        task.wait(0.038)
    end

    for _ = 1, 3 do
        logo.TextTransparency = 0.35
        task.wait(0.04)
        logo.TextTransparency = 0
        task.wait(0.05)
    end

    sub.Text = "ANANISTAN COMMAND CENTER"
    status.Text = "SYSTEM LINK  //  READY  //  OVERDRIVE"
    rightTag.Text = "LOCAL // READY"
    tw(sub, {TextTransparency = 0}, 0.4, Enum.EasingStyle.Quint)
    tw(status, {TextTransparency = 0}, 0.35, Enum.EasingStyle.Quint)
    tw(progress, {Size = UDim2.new(1, 0, 1, 0)}, 0.5, Enum.EasingStyle.Quint)
    tw(core, {Size = UDim2.new(0, 22, 0, 22)}, 0.3, Enum.EasingStyle.Back)
    task.wait(0.55)

    local flash = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(245, 248, 255),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 60,
    }, bg)
    tw(flash, {BackgroundTransparency = 1}, 0.5, Enum.EasingStyle.Quint)

    tw(logo, {TextSize = 40, TextTransparency = 1, Position = UDim2.new(0, 0, 0.46, -18)}, 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    tw(logoShadow, {TextSize = 40, TextTransparency = 1, Position = UDim2.new(0, 4, 0.46, -14)}, 0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    tw(sub, {TextTransparency = 1}, 0.28, Enum.EasingStyle.Quad)
    tw(status, {TextTransparency = 1}, 0.25, Enum.EasingStyle.Quad)
    tw(progressBack, {BackgroundTransparency = 1}, 0.3)
    tw(progress, {BackgroundTransparency = 1}, 0.3)
    for _, r in ipairs(rings) do
        if r.obj then
            tw(r.obj, {Size = UDim2.new(0, r.target * 2.2, 0, r.target * 2.2), BackgroundTransparency = 1}, 0.55, Enum.EasingStyle.Quint)
            local stroke = r.obj:FindFirstChildOfClass("UIStroke")
            if stroke then tw(stroke, {Transparency = 1}, 0.45) end
        end
    end
    tw(crossH, {Size = UDim2.new(0, 900, 0, 1), BackgroundTransparency = 1}, 0.5, Enum.EasingStyle.Quint)
    tw(crossV, {Size = UDim2.new(0, 1, 0, 900), BackgroundTransparency = 1}, 0.5, Enum.EasingStyle.Quint)
    tw(core, {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}, 0.4, Enum.EasingStyle.Quint)
    tw(bg, {BackgroundTransparency = 1}, 0.55, Enum.EasingStyle.Quint)
    tw(vig, {BackgroundTransparency = 1}, 0.5)
    task.wait(0.65)
    pcall(function() gui:Destroy() end)
end

-- [[ ACC HUB INTRO // NEON GATE v3 (legacy, inactive) ]] --
function accShowIntroLegacyV3()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ACC_NeonGateIntro"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then pcall(function() gui.Parent = player:WaitForChild("PlayerGui", 5) end) end
    if not gui.Parent then return end

    local function make(class, props, parent)
        local object = Instance.new(class)
        for key, value in pairs(props or {}) do object[key] = value end
        object.Parent = parent
        return object
    end
    local function tween(object, props, seconds, style, direction)
        local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
        t:Play()
        return t
    end

    local stage = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0}, gui)
    local leftDoor = make("Frame", {Size = UDim2.new(.5, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(4, 4, 7), BorderSizePixel = 0, ZIndex = 2}, stage)
    local rightDoor = make("Frame", {Size = UDim2.new(.5, 0, 1, 0), Position = UDim2.new(.5, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(4, 4, 7), BorderSizePixel = 0, ZIndex = 2}, stage)
    local seam = make("Frame", {Size = UDim2.new(0, 2, .72, 0), Position = UDim2.new(.5, -1, .14, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4}, stage)
    local seamGlow = make("UIStroke", {Color = Color3.fromRGB(120, 175, 255), Thickness = 2, Transparency = 1}, seam)

    local card = make("Frame", {Size = UDim2.new(0, 0, 0, 170), Position = UDim2.new(.5, 0, .5, 0), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = .06, BorderSizePixel = 0, ZIndex = 5}, stage)
    make("UICorner", {CornerRadius = UDim.new(0, 18)}, card)
    make("UIStroke", {Color = Color3.fromRGB(155, 185, 255), Thickness = 1, Transparency = .4}, card)
    local title = make("TextLabel", {Size = UDim2.new(1, -30, 0, 52), Position = UDim2.new(0, 15, 0, 28), BackgroundTransparency = 1, Text = "ACC HUB", TextColor3 = Color3.fromRGB(245, 248, 255), TextTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 38, ZIndex = 6}, card)
    local subtitle = make("TextLabel", {Size = UDim2.new(1, -30, 0, 24), Position = UDim2.new(0, 15, 0, 80), BackgroundTransparency = 1, Text = "ANANISTAN COMMAND CENTER", TextColor3 = Color3.fromRGB(155, 185, 255), TextTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, ZIndex = 6}, card)
    local state = make("TextLabel", {Size = UDim2.new(1, -30, 0, 20), Position = UDim2.new(0, 15, 0, 118), BackgroundTransparency = 1, Text = "SİSTEM HAZIRLANIYOR", TextColor3 = Color3.fromRGB(175, 175, 180), TextTransparency = 1, Font = Enum.Font.Code, TextSize = 12, ZIndex = 6}, card)
    local rail = make("Frame", {Size = UDim2.new(1, -58, 0, 3), Position = UDim2.new(0, 29, 1, -25), BackgroundColor3 = Color3.fromRGB(35, 35, 40), BorderSizePixel = 0, ZIndex = 6}, card)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, rail)
    local fill = make("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(190, 215, 255), BorderSizePixel = 0, ZIndex = 7}, rail)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    tween(seam, {BackgroundTransparency = .1}, .35)
    tween(seamGlow, {Transparency = .15}, .35)
    task.wait(.18)
    tween(leftDoor, {Position = UDim2.new(0, -260, 0, 0)}, .75, Enum.EasingStyle.Quint)
    tween(rightDoor, {Position = UDim2.new(.5, 260, 0, 0)}, .75, Enum.EasingStyle.Quint)
    tween(card, {Size = UDim2.new(0, 430, 0, 170)}, .72, Enum.EasingStyle.Back)
    task.wait(.32)
    tween(title, {TextTransparency = 0}, .3)
    tween(subtitle, {TextTransparency = 0}, .36)
    tween(state, {TextTransparency = 0}, .36)
    local stages = {"KAYNAKLAR BAĞLANIYOR", "ARAYÜZ YÜKLENİYOR", "HAZIR"}
    for index, text in ipairs(stages) do
        state.Text = text
        tween(fill, {Size = UDim2.new(index / #stages, 0, 1, 0)}, .38, Enum.EasingStyle.Quint)
        task.wait(.42)
    end
    tween(card, {Position = UDim2.new(.5, 0, .5, -16), BackgroundTransparency = 1}, .35, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    tween(title, {TextTransparency = 1}, .25)
    tween(subtitle, {TextTransparency = 1}, .2)
    tween(state, {TextTransparency = 1}, .2)
    tween(seam, {BackgroundTransparency = 1}, .3)
    task.wait(.4)
    pcall(function() gui:Destroy() end)
end

-- [[ ACC HUB INTRO // SIGNAL VAULT v4 (legacy, inactive) ]] --
function accShowIntroLegacyV4()
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "ACC_SignalVault", false, true
    gui.DisplayOrder, gui.ZIndexBehavior = 999999, Enum.ZIndexBehavior.Global
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then pcall(function() gui.Parent = player:WaitForChild("PlayerGui", 5) end) end
    if not gui.Parent then return end
    local function new(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props or {}) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function tw(o, p, t, style, direction)
        local a = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), p)
        a:Play(); return a
    end
    local root = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0}, gui)
    local halo = new("Frame", {Size = UDim2.new(0, 620, 0, 620), Position = UDim2.fromScale(.5, .5), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(45, 50, 85), BackgroundTransparency = 1, BorderSizePixel = 0}, root)
    new("UICorner", {CornerRadius = UDim.new(1, 0)}, halo)
    local haloGradient = new("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(65, 75, 125), Color3.fromRGB(0, 0, 0)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .62), NumberSequenceKeypoint.new(1, 1)})}, halo)
    local rail = new("Frame", {Size = UDim2.new(0, 0, 0, 1), Position = UDim2.new(.5, 0, .5, 0), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(210, 220, 255), BorderSizePixel = 0, ZIndex = 3}, root)
    local left = new("Frame", {Size = UDim2.new(.5, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(2, 2, 4), BorderSizePixel = 0, ZIndex = 2}, root)
    local right = new("Frame", {Size = UDim2.new(.5, 0, 1, 0), Position = UDim2.new(.5, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(2, 2, 4), BorderSizePixel = 0, ZIndex = 2}, root)
    local vault = new("Frame", {Size = UDim2.new(0, 500, 0, 220), Position = UDim2.fromScale(.5, .5), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(8, 8, 12), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5}, root)
    new("UICorner", {CornerRadius = UDim.new(0, 22)}, vault)
    local stroke = new("UIStroke", {Color = Color3.fromRGB(185, 200, 255), Thickness = 1, Transparency = 1}, vault)
    local mark = new("TextLabel", {Size = UDim2.new(1, 0, 0, 36), Position = UDim2.new(0, 0, 0, 35), BackgroundTransparency = 1, Text = "//  ACC  //", TextColor3 = Color3.fromRGB(170, 190, 255), TextTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 16, ZIndex = 6}, vault)
    local title = new("TextLabel", {Size = UDim2.new(1, 0, 0, 68), Position = UDim2.new(0, 0, 0, 67), BackgroundTransparency = 1, Text = "SIGNAL VAULT", TextColor3 = Color3.fromRGB(250, 251, 255), TextTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 38, ZIndex = 6}, vault)
    local sub = new("TextLabel", {Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0, 132), BackgroundTransparency = 1, Text = "ANANISTAN COMMAND CENTER", TextColor3 = Color3.fromRGB(155, 165, 205), TextTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, ZIndex = 6}, vault)
    local status = new("TextLabel", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 174), BackgroundTransparency = 1, Text = "KİLİT AÇILIYOR", TextColor3 = Color3.fromRGB(185, 195, 220), TextTransparency = 1, Font = Enum.Font.Code, TextSize = 12, ZIndex = 6}, vault)
    tw(rail, {Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = .25}, .45)
    tw(halo, {BackgroundTransparency = .2, Rotation = 35}, .8, Enum.EasingStyle.Sine)
    task.wait(.15)
    tw(left, {Position = UDim2.new(0, -300, 0, 0)}, .82)
    tw(right, {Position = UDim2.new(.5, 300, 0, 0)}, .82)
    tw(vault, {BackgroundTransparency = .05}, .5)
    tw(stroke, {Transparency = .25}, .5)
    task.wait(.25)
    tw(mark, {TextTransparency = 0}, .25); tw(title, {TextTransparency = 0}, .38); tw(sub, {TextTransparency = 0}, .42); tw(status, {TextTransparency = 0}, .42)
    for _, text in ipairs({"SİNYAL DOĞRULANIYOR", "MODÜLLER YÜKLENİYOR", "ERİŞİM AÇILDI"}) do status.Text = text; task.wait(.42) end
    tw(vault, {Size = UDim2.new(0, 580, 0, 255), BackgroundTransparency = 1}, .38, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    tw(mark, {TextTransparency = 1}, .2); tw(title, {TextTransparency = 1}, .2); tw(sub, {TextTransparency = 1}, .2); tw(status, {TextTransparency = 1}, .2)
    tw(halo, {BackgroundTransparency = 1, Size = UDim2.new(0, 900, 0, 900)}, .45)
    task.wait(.48); pcall(function() gui:Destroy() end)
end

-- [[ ACC HUB INTRO // NIGHT DRIVE v5 (legacy, inactive) ]] --
function accShowIntroLegacyV5()
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "ACC_NightDriveIntro", false, true
    gui.DisplayOrder, gui.ZIndexBehavior = 999999, Enum.ZIndexBehavior.Global
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then pcall(function() gui.Parent = player:WaitForChild("PlayerGui", 5) end) end
    if not gui.Parent then return end
    local function make(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props or {}) do o[k] = v end
        o.Parent = parent; return o
    end
    local function go(o, props, time, style, dir)
        local t = TweenService:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
        t:Play(); return t
    end
    local bg = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(1, 1, 3), BorderSizePixel = 0}, gui)
    local aura = make("Frame", {Size = UDim2.new(0, 720, 0, 430), Position = UDim2.fromScale(.5, .5), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(55, 65, 125), BackgroundTransparency = 1, BorderSizePixel = 0}, bg)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, aura)
    make("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(80, 100, 180), Color3.fromRGB(2, 2, 4)), Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .55), NumberSequenceKeypoint.new(1, 1)}), Rotation = 90}, aura)
    local horizon = make("Frame", {Size = UDim2.new(0, 0, 0, 1), Position = UDim2.new(.5, 0, .5, 0), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(195, 210, 255), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3}, bg)
    local leftPanel = make("Frame", {Size = UDim2.new(.5, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(3, 3, 6), BorderSizePixel = 0, ZIndex = 2}, bg)
    local rightPanel = make("Frame", {Size = UDim2.new(.5, 0, 1, 0), Position = UDim2.new(.5, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(3, 3, 6), BorderSizePixel = 0, ZIndex = 2}, bg)
    local frame = make("Frame", {Size = UDim2.new(0, 460, 0, 190), Position = UDim2.new(.5, 0, .5, 18), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(9, 10, 16), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5}, bg)
    make("UICorner", {CornerRadius = UDim.new(0, 18)}, frame)
    local border = make("UIStroke", {Color = Color3.fromRGB(180, 195, 255), Thickness = 1, Transparency = 1}, frame)
    local badge = make("TextLabel", {Size = UDim2.new(0, 74, 0, 26), Position = UDim2.new(.5, -37, 0, 24), BackgroundColor3 = Color3.fromRGB(200, 210, 255), BackgroundTransparency = 1, Text = "ACC", TextColor3 = Color3.fromRGB(12, 15, 26), TextTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 12, ZIndex = 6}, frame)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, badge)
    local title = make("TextLabel", {Size = UDim2.new(1, 0, 0, 48), Position = UDim2.new(0, 0, 0, 65), BackgroundTransparency = 1, Text = "NIGHT DRIVE", TextColor3 = Color3.fromRGB(248, 249, 255), TextTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 34, ZIndex = 6}, frame)
    local desc = make("TextLabel", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 111), BackgroundTransparency = 1, Text = "ACC HUB  •  SESSION INITIALIZED", TextColor3 = Color3.fromRGB(170, 180, 220), TextTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, ZIndex = 6}, frame)
    local dots = {}
    for i = 1, 3 do
        local d = make("Frame", {Size = UDim2.new(0, 5, 0, 5), Position = UDim2.new(.5, (i - 2) * 14, 1, -29), AnchorPoint = Vector2.new(.5, .5), BackgroundColor3 = Color3.fromRGB(190, 205, 255), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6}, frame)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, d); dots[i] = d
    end
    go(aura, {BackgroundTransparency = .16, Size = UDim2.new(0, 840, 0, 520)}, .65, Enum.EasingStyle.Sine)
    go(horizon, {Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = .25}, .42)
    task.wait(.13)
    go(leftPanel, {Position = UDim2.new(0, -320, 0, 0)}, .78)
    go(rightPanel, {Position = UDim2.new(.5, 320, 0, 0)}, .78)
    go(frame, {Position = UDim2.new(.5, 0, .5, 0), BackgroundTransparency = .04}, .5, Enum.EasingStyle.Back)
    go(border, {Transparency = .18}, .45)
    task.wait(.26)
    go(badge, {BackgroundTransparency = 0, TextTransparency = 0}, .25)
    go(title, {TextTransparency = 0}, .35); go(desc, {TextTransparency = 0}, .4)
    for round = 1, 2 do
        for i, d in ipairs(dots) do go(d, {BackgroundTransparency = 0, Size = UDim2.new(0, 8, 0, 8)}, .12); task.wait(.1); go(d, {BackgroundTransparency = .62, Size = UDim2.new(0, 5, 0, 5)}, .16) end
    end
    desc.Text = "ERİŞİM AÇILDI  •  HOŞ GELDİN"
    task.wait(.38)
    go(frame, {Size = UDim2.new(0, 560, 0, 225), BackgroundTransparency = 1}, .36, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
    go(border, {Transparency = 1}, .24); go(title, {TextTransparency = 1}, .2); go(desc, {TextTransparency = 1}, .2); go(badge, {TextTransparency = 1, BackgroundTransparency = 1}, .2)
    go(horizon, {BackgroundTransparency = 1}, .3); go(aura, {BackgroundTransparency = 1}, .36)
    task.wait(.42); pcall(function() gui:Destroy() end)
end

-- [[ ϟϟ ACC HUB // FULLSCREEN INTRO v6 — COMMAND CENTER ϟϟ ]] --
ACC_ENABLE_FULLSCREEN_INTRO = false

function accShowFullscreenIntro()
    local parentGui = CoreGui
    pcall(function() parentGui = game:GetService("CoreGui") end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "ACC_FullscreenIntro"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 2147483647
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    pcall(function() gui.Parent = parentGui end)
    if not gui.Parent then
        pcall(function() gui.Parent = player:WaitForChild("PlayerGui", 5) end)
    end
    if not gui.Parent then return end

    -- Intro boyunca çalacak açılış sesi
    local introSound
    pcall(function()
        introSound = Instance.new("Sound")
        introSound.Name = "ACC_IntroSound"
        introSound.SoundId = "rbxassetid://127997181362733"
        introSound.Volume = 1
        introSound.Looped = false
        introSound.Parent = game:GetService("SoundService")
        introSound:Play()
    end)

    local finished = false
    local skipConn

    local function finish()
        if finished then return end
        finished = true
        if skipConn then pcall(function() skipConn:Disconnect() end); skipConn = nil end
        if introSound then
            pcall(function()
                introSound:Stop()
                introSound:Destroy()
            end)
            introSound = nil
        end
        local fade = Instance.new("Frame")
        fade.Size = UDim2.fromScale(1, 1)
        fade.BackgroundColor3 = Color3.new(0, 0, 0)
        fade.BackgroundTransparency = 0
        fade.BorderSizePixel = 0
        fade.ZIndex = 999
        fade.Parent = gui
        TweenService:Create(fade, TweenInfo.new(0.32), {BackgroundTransparency = 1}):Play()
        task.delay(0.36, function() pcall(function() gui:Destroy() end) end)
    end

    local function make(class, props, parent)
        local obj = Instance.new(class)
        for k, v in pairs(props or {}) do pcall(function() obj[k] = v end) end
        obj.Parent = parent
        return obj
    end

    local function tw(o, props, duration, style, direction)
        local ok, t = pcall(function()
            return TweenService:Create(o, TweenInfo.new(duration or 0.4, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
        end)
        if ok and t then t:Play(); return t end
    end

    local bg = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(2, 3, 8), BorderSizePixel = 0, ZIndex = 1}, gui)
    local vig = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 2}, bg)
    local vigGrad = Instance.new("UIGradient", vig)
    vigGrad.Rotation = 90
    vigGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 20, 38)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(2, 3, 8)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 10, 22))
    })
    vigGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(0.5, 0.55),
        NumberSequenceKeypoint.new(1, 0.30)
    })

    local grid = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3}, bg)
    for i = 0, 24 do
        local v = make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(i / 24, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(45, 80, 130), BackgroundTransparency = 0.94, BorderSizePixel = 0, ZIndex = 3}, grid)
        tw(v, {BackgroundTransparency = 0.97}, 1.4 + i * 0.02, Enum.EasingStyle.Sine)
    end
    for i = 0, 14 do
        local h = make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, i / 14, 0), BackgroundColor3 = Color3.fromRGB(45, 80, 130), BackgroundTransparency = 0.94, BorderSizePixel = 0, ZIndex = 3}, grid)
        tw(h, {BackgroundTransparency = 0.97}, 1.2 + i * 0.03, Enum.EasingStyle.Sine)
    end

    local orbA = make("Frame", {Size = UDim2.fromOffset(520, 520), Position = UDim2.new(0.5, -260, 0.5, -260), BackgroundColor3 = Color3.fromRGB(70, 130, 220), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4}, bg)
    Instance.new("UICorner", orbA).CornerRadius = UDim.new(1, 0)
    local orbAGrad = Instance.new("UIGradient", orbA)
    orbAGrad.Rotation = 45
    orbAGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.55, 0.88), NumberSequenceKeypoint.new(1, 1)})
    tw(orbA, {BackgroundTransparency = 0.86, Size = UDim2.fromOffset(760, 760), Position = UDim2.new(0.5, -380, 0.5, -380)}, 1.8, Enum.EasingStyle.Sine)

    local rings = {}
    for i, spec in ipairs({{300, 0.70, 20}, {210, 0.50, -28}, {145, 0.60, 38}}) do
        local ring = make("Frame", {Size = UDim2.fromOffset(0, 0), Position = UDim2.new(0.5, 0, 0.46, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 5 + i}, bg)
        Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
        local stroke = Instance.new("UIStroke", ring)
        stroke.Color = Color3.fromRGB(180, 210, 255)
        stroke.Thickness = 1.4
        stroke.Transparency = spec[2]
        table.insert(rings, {obj = ring, target = spec[1], speed = spec[3]})
        tw(ring, {Size = UDim2.fromOffset(spec[1], spec[1])}, 0.85, Enum.EasingStyle.Back)
    end

    local crossH = make("Frame", {Size = UDim2.new(0, 0, 0, 1), Position = UDim2.new(0.5, 0, 0.46, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(220, 230, 255), BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 9}, bg)
    local crossV = make("Frame", {Size = UDim2.new(0, 1, 0, 0), Position = UDim2.new(0.5, 0, 0.46, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(220, 230, 255), BackgroundTransparency = 0.85, BorderSizePixel = 0, ZIndex = 9}, bg)
    tw(crossH, {Size = UDim2.new(0, 440, 0, 1), BackgroundTransparency = 0.15}, 0.55, Enum.EasingStyle.Quart)
    tw(crossV, {Size = UDim2.new(0, 1, 0, 440), BackgroundTransparency = 0.15}, 0.55, Enum.EasingStyle.Quart)

    local core = make("Frame", {Size = UDim2.fromOffset(4, 4), Position = UDim2.new(0.5, 0, 0.46, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 10}, bg)
    Instance.new("UICorner", core).CornerRadius = UDim.new(1, 0)
    tw(core, {Size = UDim2.fromOffset(16, 16)}, 0.5, Enum.EasingStyle.Back)

    local logo = make("TextLabel", {Size = UDim2.new(1, 0, 0, 100), Position = UDim2.new(0, 0, 0.46, -60), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 72, TextColor3 = Color3.fromRGB(250, 250, 255), TextStrokeTransparency = 0.5, TextTransparency = 1, Text = "", ZIndex = 12}, bg)
    local sub = make("TextLabel", {Size = UDim2.new(1, 0, 0, 28), Position = UDim2.new(0, 0, 0.63, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = Color3.fromRGB(170, 185, 220), TextTransparency = 1, Text = "ANANISTAN COMMAND CENTER", ZIndex = 12}, bg)
    local status = make("TextLabel", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0.70, 0), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 12, TextColor3 = Color3.fromRGB(110, 130, 165), TextTransparency = 1, Text = "", ZIndex = 12}, bg)

    local progressBack = make("Frame", {Size = UDim2.fromOffset(440, 3), Position = UDim2.new(0.5, 0, 0.80, 0), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(45, 55, 80), BackgroundTransparency = 0.2, BorderSizePixel = 0, ZIndex = 12}, bg)
    local progress = make("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(245, 250, 255), BorderSizePixel = 0, ZIndex = 13}, progressBack)

    make("TextLabel", {Size = UDim2.new(0, 280, 0, 18), Position = UDim2.new(0, 24, 1, -44), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 11, TextColor3 = Color3.fromRGB(95, 110, 140), Text = "ACC  //  SECURE SESSION", ZIndex = 12}, bg)
    make("TextLabel", {Size = UDim2.new(0, 300, 0, 18), Position = UDim2.new(1, -324, 1, -44), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 11, TextColor3 = Color3.fromRGB(95, 110, 140), TextXAlignment = Enum.TextXAlignment.Right, Text = "LOCAL  //  BOOT SEQUENCE", ZIndex = 12}, bg)

    local skipLbl = make("TextLabel", {Size = UDim2.new(0, 260, 0, 22), Position = UDim2.new(0.5, -130, 1, -78), BackgroundTransparency = 1, Font = Enum.Font.Code, TextSize = 11, TextColor3 = Color3.fromRGB(120, 135, 165), Text = "PRESS  [SPACE]  TO SKIP", TextTransparency = 1, ZIndex = 14}, bg)
    tw(skipLbl, {TextTransparency = 0}, 0.45)

    skipConn = UIS.InputBegan:Connect(function(input, processed)
        if processed then return end
        if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Escape or input.UserInputType == Enum.UserInputType.MouseButton1 then
            finish()
        end
    end)

    task.spawn(function()
        while gui.Parent and not finished do
            for _, r in ipairs(rings) do
                if r.obj and r.obj.Parent then
                    tw(r.obj, {Rotation = r.obj.Rotation + r.speed * 0.2}, 0.2, Enum.EasingStyle.Linear)
                end
            end
            task.wait(0.2)
        end
    end)

    tw(progress, {Size = UDim2.new(0.25, 0, 1, 0)}, 0.35)
    task.wait(0.3)
    tw(progress, {Size = UDim2.new(0.55, 0, 1, 0)}, 0.4)
    task.wait(0.25)
    tw(progress, {Size = UDim2.new(0.82, 0, 1, 0)}, 0.4)
    task.wait(0.2)

    local full = "ϟϟ ACC COMPHUB ϟϟ"
    logo.Text = ""
    for i = 1, #full do
        if finished then return end
        logo.Text = string.sub(full, 1, i)
        if i == 1 then tw(logo, {TextTransparency = 0}, 0.2) end
        task.wait(0.04)
    end
    if finished then return end

    for _ = 1, 3 do
        logo.TextTransparency = 0.3
        task.wait(0.04)
        logo.TextTransparency = 0
        task.wait(0.05)
    end

    sub.Text = "ANANISTAN COMMAND CENTER"
    status.Text = "SYSTEM LINK  //  READY  //  COMMAND CENTER"
    tw(sub, {TextTransparency = 0}, 0.4)
    tw(status, {TextTransparency = 0}, 0.35)
    tw(progress, {Size = UDim2.new(1, 0, 1, 0)}, 0.45)
    tw(core, {Size = UDim2.fromOffset(24, 24)}, 0.3, Enum.EasingStyle.Back)
    task.wait(0.65)

    finish()
end

-- [[ SINGLETON: AYNI SCRIPTİN ÖNCEKİ KOPYASINI KAPAT ]] --
if type(_G.ananistancommandcenterCleanup) == "function" then
    pcall(_G.ananistancommandcenterCleanup)
end

-- [[ SCOPING İÇİN GEREKLİ ÖN TANIMLAMALAR ]] --
bgImageLabel = nil
blurOverlay = nil

-- [[ ORİJİNAL TÜM FONKSİYONLAR ]] --

parachuteEnabled = false
parachuteConnection = nil
parachuteTrack = nil

function runParachute(button)
    local player = game.Players.LocalPlayer
    local char = player.Character or player.CharacterAdded:Wait()
    local humanoid = char:WaitForChild("Humanoid")
    local root = char:WaitForChild("HumanoidRootPart")
    local RunService = game:GetService("RunService")
 
    parachuteEnabled = not parachuteEnabled
    button.Text = parachuteEnabled and "Parachute: ON" or "Parachute: OFF"
 
    if not parachuteTrack then
        local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://507766666"
        parachuteTrack = animator:LoadAnimation(anim)
    end
 
    if parachuteEnabled then
        parachuteConnection = RunService.RenderStepped:Connect(function()
            if humanoid.FloorMaterial == Enum.Material.Air then
                if not parachuteTrack.IsPlaying then
                    parachuteTrack:Play()
                end
                local vel = root.Velocity
                if vel.Y < -20 then
                    root.Velocity = Vector3.new(vel.X, -10, vel.Z)
                end
            else
                if parachuteTrack.IsPlaying then
                    parachuteTrack:Stop()
                end
            end
        end)
    else
        if parachuteConnection then
            parachuteConnection:Disconnect()
            parachuteConnection = nil
        end
        if parachuteTrack and parachuteTrack.IsPlaying then
            parachuteTrack:Stop()
        end
    end
end

fullbrightEnabled = false
oldLighting = {}

function runFullbright(button)
    local Lighting = game:GetService("Lighting")
    fullbrightEnabled = not fullbrightEnabled
    button.Text = fullbrightEnabled and "FullBright: ON" or "FullBright: OFF"
 
    if fullbrightEnabled then
        oldLighting.Brightness = Lighting.Brightness
        oldLighting.ClockTime = Lighting.ClockTime
        oldLighting.FogEnd = Lighting.FogEnd
        oldLighting.GlobalShadows = Lighting.GlobalShadows
        oldLighting.OutdoorAmbient = Lighting.OutdoorAmbient
 
        Lighting.Brightness = 1
        Lighting.ClockTime = 12
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
    else
        Lighting.Brightness = oldLighting.Brightness
        Lighting.ClockTime = oldLighting.ClockTime
        Lighting.FogEnd = oldLighting.FogEnd
        Lighting.GlobalShadows = oldLighting.GlobalShadows
        Lighting.OutdoorAmbient = oldLighting.OutdoorAmbient
    end
end

function runGrapple()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/0Ben1/fe/main/obf_E872F3ky4888TSVdj6Adgi1hSLtM038AyxVpTVw07QA3QUDcI3sxmuD869hYR4id.lua.txt"))()
end

espObjects = {}
espEnabled = false
espExpanded = false
espShowNames = false
espShowChams = false
espShowBoxes = false
espShowInventory = false
espUseCustomColor = false
espUseTeamColor = false
espUseFriendColor = false
espCustomColor = Color3.fromRGB(255, 255, 255)
espFriendColor = Color3.fromRGB(0, 255, 0)
espNameColor = Color3.fromRGB(255, 255, 255)
espBoxColor = Color3.fromRGB(255, 255, 255)
espInventoryColor = Color3.fromRGB(255, 255, 255)
espShowHealth = false
espFilterDead = false
espWallCheck = false
clickTPEnabled = false
antiAFKEnabled = false
antiAFKConn = nil
espLoopThread = nil
espMaxDistance = 5000
espConnections = {}
colorPresets = {
    Color3.fromRGB(255,255,255), Color3.fromRGB(255,255,255), Color3.fromRGB(0,255,0),
    Color3.fromRGB(0,120,255), Color3.fromRGB(255,255,0), Color3.fromRGB(255,0,255),
    Color3.fromRGB(0,255,255), Color3.fromRGB(255,165,0),
}
friendCache = {}

function isFriend(target)
    if friendCache[target.UserId] ~= nil then
        return friendCache[target.UserId]
    end
    local ok, result = pcall(function()
        return player:IsFriendsWith(target.UserId)
    end)
    friendCache[target.UserId] = ok and result or false
    return friendCache[target.UserId]
end

function getESPColor(target)
    if espUseFriendColor and isFriend(target) then
        return espFriendColor
    end
    if espUseTeamColor and target.Team then
        return target.TeamColor.Color
    elseif espUseCustomColor then
        return espCustomColor
    end
    return Color3.fromRGB(255, 255, 255)
end

function clearESP()
    for _, obj in pairs(espObjects) do
        if obj.box then pcall(game.Destroy, obj.box) end
        if obj.billboard then pcall(game.Destroy, obj.billboard) end
        if obj.highlight then pcall(game.Destroy, obj.highlight) end
    end
    espObjects = {}
end

function buildESP(target, useChams)
    if not espEnabled or target == player then return end
    local char = target.Character
    if not char then return end
    if espFilterDead then
        local hum = char:FindFirstChildOfClass("Humanoid") or char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then
            local obj = espObjects[target]
            if obj then
                if obj.box then pcall(game.Destroy, obj.box) end
                if obj.billboard then pcall(game.Destroy, obj.billboard) end
                if obj.highlight then pcall(game.Destroy, obj.highlight) end
                espObjects[target] = nil
            end
            return
        end
    end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
    if not root then return end
 
    local obj = espObjects[target] or {}
    local espColor = getESPColor(target)
 
    if espShowChams then
        if not obj.highlight or not obj.highlight.Parent then
            local hl = Instance.new("Highlight")
            hl.Adornee = char
            hl.FillTransparency = 0.7
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Parent = char
            obj.highlight = hl
        end
        obj.highlight.FillColor = espColor
        obj.highlight.OutlineColor = espColor
    else
        if obj.highlight then pcall(game.Destroy, obj.highlight); obj.highlight = nil end
    end
 
    if espShowBoxes then
        if not obj.box or not obj.box.Parent then
            local bb = Instance.new("BillboardGui")
            bb.Name = "BoxESP"
            bb.Adornee = root
            bb.Size = UDim2.new(4.5, 0, 6, 0)
            bb.AlwaysOnTop = true
            bb.MaxDistance = 0
            bb.Parent = char
 
            local frame = Instance.new("Frame", bb)
            frame.Name = "BoxFrame"
            frame.Size = UDim2.new(1, 0, 1, 0)
            frame.BackgroundTransparency = 1
 
            local stroke = Instance.new("UIStroke", frame)
            stroke.Thickness = 2
            stroke.Color = espColor
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
 
            obj.box = bb
            obj.stroke = stroke
        end
        if obj.stroke then obj.stroke.Color = espColor end
    else
        if obj.box then pcall(game.Destroy, obj.box); obj.box = nil; obj.stroke = nil end
    end
 
    if espShowNames or espShowInventory then
        if not obj.billboard or not obj.billboard.Parent then
            local bb = Instance.new("BillboardGui")
            bb.Name = "InfoESP"
            bb.Adornee = char:FindFirstChild("Head") or root
            bb.Size = UDim2.new(0, 300, 0, 70)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.MaxDistance = 0
            bb.Parent = char
 
            local wallTop = Instance.new("TextLabel", bb)
            wallTop.Name = "WALL_TOP"
            wallTop.Size = UDim2.new(1, 0, 0, 14)
            wallTop.Position = UDim2.new(0, 0, 0, -14)
            wallTop.BackgroundTransparency = 1
            wallTop.Font = Enum.Font.GothamBold
            wallTop.TextSize = 12
            wallTop.Text = "🧱"
            wallTop.Visible = false
            wallTop.TextStrokeTransparency = 0.3

            local nl = Instance.new("TextLabel", bb)
            nl.Name = "NL"; nl.Size = UDim2.new(1, 0, 0, 22)
            nl.BackgroundTransparency = 1; nl.Font = Enum.Font.GothamBold
            nl.TextSize = 16; nl.TextStrokeTransparency = 0.3; nl.Text = ""
 
            local wallBot = Instance.new("TextLabel", bb)
            wallBot.Name = "WALL_BOT"
            wallBot.Size = UDim2.new(1, 0, 0, 14)
            wallBot.Position = UDim2.new(0, 0, 0, 22)
            wallBot.BackgroundTransparency = 1
            wallBot.Font = Enum.Font.GothamBold
            wallBot.TextSize = 12
            wallBot.Text = "🧱"
            wallBot.Visible = false
            wallBot.TextStrokeTransparency = 0.3

            local dl = Instance.new("TextLabel", bb)
            dl.Name = "DL"; dl.Size = UDim2.new(1, 0, 0, 16)
            dl.Position = UDim2.new(0, 0, 0, 36)
            dl.BackgroundTransparency = 1; dl.Font = Enum.Font.Gotham
            dl.TextSize = 13; dl.TextStrokeTransparency = 0.4; dl.Text = ""
 
            local il = Instance.new("TextLabel", bb)
            il.Name = "IL"; il.Size = UDim2.new(1, 0, 0, 28)
            il.Position = UDim2.new(0, 0, 0, 38); il.BackgroundTransparency = 1
            il.Font = Enum.Font.Gotham; il.TextSize = 12
            il.TextStrokeTransparency = 0.5; il.TextWrapped = true
            il.TextYAlignment = Enum.TextYAlignment.Top; il.Text = ""
 
            local hb = Instance.new("Frame", bb)
            hb.Name = "HB"; hb.Size = UDim2.new(0.4, 0, 0, 4)
            hb.Position = UDim2.new(0.3, 0, 0, 66)
            hb.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            hb.BorderSizePixel = 0
 
            local hf = Instance.new("Frame", hb)
            hf.Name = "HF"; hf.Size = UDim2.new(1, 0, 1, 0)
            hf.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
            hf.BorderSizePixel = 0
 
            obj.billboard = bb
        end
 
        local nl = obj.billboard:FindFirstChild("NL")
        local dl = obj.billboard:FindFirstChild("DL")
        if nl then
            if espShowNames then
                nl.Text = target.Name
                nl.TextColor3 = espColor; nl.Visible = true
            else nl.Visible = false end
        end
        if dl then
            if espShowNames then
                local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                local d = myRoot and math.floor((root.Position - myRoot.Position).Magnitude) or 0
                dl.Text = "[" .. d .. "m]"
                dl.TextColor3 = espColor; dl.Visible = true
            else dl.Visible = false end
        end
        -- ESP Duvar Kontrolü emojileri (sabit konum; kaldırılınca diğeri kaymaz)
        local wallTop = obj.billboard:FindFirstChild("WALL_TOP")
        local wallBot = obj.billboard:FindFirstChild("WALL_BOT")
        if wallTop and wallBot then
            if espWallCheck and espShowNames then
                local head = char:FindFirstChild("Head")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local headVis = head and AA and AA.isPartVisible and AA.isPartVisible(head)
                local hrpVis = hrp and AA and AA.isPartVisible and AA.isPartVisible(hrp)
                local aimPart = (AA and AA.targetPart) or "Head"
                local showTop = true
                local showBot = true
                if aimPart == "Head" and headVis then
                    showTop = false
                elseif aimPart == "HumanoidRootPart" and hrpVis and not headVis then
                    showBot = false
                end
                -- Her iki parça da görünürse emojileri gizle
                if headVis and hrpVis then
                    showTop = false
                    showBot = false
                end
                wallTop.Visible = showTop
                wallBot.Visible = showBot
                wallTop.TextColor3 = espColor
                wallBot.TextColor3 = espColor
            else
                wallTop.Visible = false
                wallBot.Visible = false
            end
        end
 
        local il = obj.billboard:FindFirstChild("IL")
        if il then
            if espShowInventory then
                local items = {}
                for _, t in pairs(char:GetChildren()) do
                    if t:IsA("Tool") then table.insert(items, "[E] " .. t.Name) end
                end
                local bp = target:FindFirstChild("Backpack")
                if bp then
                    for _, t in pairs(bp:GetChildren()) do
                        if t:IsA("Tool") then table.insert(items, t.Name) end
                    end
                end
                il.Text = #items > 0 and table.concat(items, ", ") or ""
                il.TextColor3 = espColor; il.Visible = true
            else il.Visible = false end
        end
    elseif obj.billboard then
        pcall(game.Destroy, obj.billboard); obj.billboard = nil
    end
 
    espObjects[target] = obj
end

function updateAllESP()
    if not espEnabled then return end
    for p, obj in pairs(espObjects) do
        pcall(function()
            if not p or not p.Parent then 
                if obj.box then pcall(game.Destroy, obj.box) end
                if obj.billboard then pcall(game.Destroy, obj.billboard) end
                if obj.highlight then pcall(game.Destroy, obj.highlight) end
                espObjects[p] = nil
                return 
            end
        end)
    end
    local myChar = player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
 
    local playersByDist = {}
    for _, t in pairs(Players:GetPlayers()) do
        if t ~= player then
            pcall(function()
                local char = t.Character
                if not char then return end
                local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
                if not root then return end
                local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 999999
                table.insert(playersByDist, {plr = t, dist = dist})
            end)
        end
    end
    table.sort(playersByDist, function(a, b) return a.dist < b.dist end)
 
    for i, data in ipairs(playersByDist) do
        pcall(function()
            local p = data.plr
            local d = data.dist
            local isTop31 = i <= 31
            local visible = d <= espMaxDistance
 
            buildESP(p, isTop31)
 
            local obj = espObjects[p]
            if obj then
                if obj.box then obj.box.Enabled = (visible and espShowBoxes) end
                if obj.highlight then obj.highlight.Enabled = (visible and espShowChams and isTop31) end
                if obj.billboard then 
                obj.billboard.Enabled = (visible and (espShowNames or espShowInventory or espShowHealth)) 
 
                local hum = p.Character and p.Character:FindFirstChild("Humanoid")
                local hb = obj.billboard:FindFirstChild("HB")
                if hb then
                    if espShowHealth and hum then
                        hb.Visible = true
                        local healthPercent = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        local hf = hb:FindFirstChild("HF")
                        if hf then
                            hf.Size = UDim2.new(healthPercent, 0, 1, 0)
                            hf.BackgroundColor3 = Color3.fromHSV(healthPercent * 0.35, 1, 1)
                        end
                    else hb.Visible = false end
                end
 
                if obj.billboard.Enabled and espShowNames then
                        local nl = obj.billboard:FindFirstChild("NL")
                        if nl then nl.Text = p.Name end
                        local dl = obj.billboard:FindFirstChild("DL")
                        if dl then dl.Text = "[" .. math.floor(d) .. "m]" end
                    end
                end
            end
        end)
    end
end

function runFly()
    local UserInputService = game:GetService("UserInputService")
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
 
    if isMobile then
        loadstring(game:HttpGet("https://raw.githubusercontent.com/396abc/Script/refs/heads/main/MobileFly.lua"))()
    else
        loadstring(game:HttpGet("https://pastebin.com/raw/ByKS7S6k"))()
    end
end

function runInfiniteYield()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
end

function runananistancommandcenterAI()
    pcall(function()
        loadstring(game:HttpGet("https://pastebin.com/raw/x6G1dmEZ"))()
    end)
end

function runananistancommandcenterPew()
    local ok, err = pcall(function()
        local source = game:HttpGet("https://pastebin.com/raw/fsZRgdrB")
        local fn = loadstring(source)
        if not fn then
            error("ACC Hub Pew loadstring oluşturulamadı")
        end
        fn()
    end)
    if not ok then
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "ACC Hub Pew",
                Text = "Yükleme başarısız: " .. tostring(err),
                Duration = 5
            })
        end)
    end
end

function runSpiderWeb1()
    local player = game.Players.LocalPlayer
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return end
    if backpack:FindFirstChild("Grapple 1") then return end
 
    local tool = Instance.new("Tool")
    tool.Name = "Grapple 1"
    tool.RequiresHandle = false
    tool.Parent = backpack
 
    local UserInputService = game:GetService("UserInputService")
    local connection
    local attachment0, attachment1, rope
 
    tool.Equipped:Connect(function(mouse)
        connection = mouse.Button1Down:Connect(function()
            local char = player.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
 
            local targetPos = mouse.Hit.Position
 
            if rope then rope:Destroy() end
            if attachment0 then attachment0:Destroy() end
            if attachment1 then attachment1:Destroy() end
 
            attachment0 = Instance.new("Attachment", root)
 
            local hookPart = Instance.new("Part")
            hookPart.Size = Vector3.new(0.5, 0.5, 0.5)
            hookPart.Position = targetPos
            hookPart.Anchored = true
            hookPart.CanCollide = false
            hookPart.Transparency = 1
            hookPart.Parent = workspace
 
            attachment1 = Instance.new("Attachment", hookPart)
 
            rope = Instance.new("SpringConstraint")
            rope.Attachment0 = attachment0
            rope.Attachment1 = attachment1
            rope.Visible = true
            rope.Thickness = 0.05
            rope.Color = BrickColor.new("Institutional white")
            rope.FreeLength = 1
            rope.MaxForce = 100000
            rope.Damping = 2
            rope.Stiffness = 500
            rope.Parent = root
 
            task.delay(4, function()
                if rope then rope:Destroy() end
                if hookPart then hookPart:Destroy() end
            end)
        end)
    end)
 
    tool.Unequipped:Connect(function()
        if connection then connection:Disconnect() end
        if rope then rope:Destroy() end
        if attachment0 then attachment0:Destroy() end
        if attachment1 then attachment1:Destroy() end
    end)
end

function runSpiderWeb2()
    local player = game.Players.LocalPlayer
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return end
    if backpack:FindFirstChild("Grapple 2") then return end
 
    local tool = Instance.new("Tool")
    tool.Name = "Grapple 2"
    tool.RequiresHandle = false
    tool.Parent = backpack
 
    local connection
    local attachment0, attachment1, rope
    local isHanging = false
    local rsConn = nil
 
    tool.Equipped:Connect(function(mouse)
        connection = mouse.Button1Down:Connect(function()
            local char = player.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
 
            if isHanging then
                if rope then rope:Destroy() end
                if attachment0 then attachment0:Destroy() end
                if attachment1 then attachment1:Destroy() end
                isHanging = false
                if rsConn then rsConn:Disconnect(); rsConn = nil end
            else
                local targetPos = mouse.Hit.Position
 
                attachment0 = Instance.new("Attachment", root)
 
                local hookPart = Instance.new("Part")
                hookPart.Size = Vector3.new(0.5, 0.5, 0.5)
                hookPart.Position = targetPos
                hookPart.Anchored = true
                hookPart.CanCollide = false
                hookPart.Transparency = 1
                hookPart.Parent = workspace
 
                attachment1 = Instance.new("Attachment", hookPart)
 
                rope = Instance.new("RopeConstraint")
                rope.Attachment0 = attachment0
                rope.Attachment1 = attachment1
                rope.Visible = true
                rope.Thickness = 0.05
                rope.Color = BrickColor.new("Institutional white")
                rope.Length = (root.Position - targetPos).Magnitude * 0.5
                rope.Parent = root
 
                isHanging = true
 
                local uis = game:GetService("UserInputService")
                rsConn = game:GetService("RunService").RenderStepped:Connect(function()
                    if isHanging and rope then
                        if UIS:IsKeyDown(Enum.KeyCode.E) then
                            rope.Length = math.max(1, rope.Length - 0.5)
                        elseif UIS:IsKeyDown(Enum.KeyCode.Q) then
                            rope.Length = rope.Length + 0.5
                        end
                    end
                end)
            end
        end)
    end)
 
    tool.Unequipped:Connect(function()
        if connection then connection:Disconnect() end
        if rope then rope:Destroy() end
        if attachment0 then attachment0:Destroy() end
        if attachment1 then attachment1:Destroy() end
        isHanging = false
        if rsConn then rsConn:Disconnect(); rsConn = nil end
    end)
end
-- [[ OYUNCU / ULAŞIM EKSTRA SİSTEMLERİ ]]
movementWalkSpeed = 16
movementJumpPower = 50
movementGravity = workspace.Gravity
infiniteJumpEnabled = false
noclipEnabled = false
freezeCharacterEnabled = false
infiniteJumpConn = nil
noclipConn = nil
freezeSavedStates = {}
savedLocations = {}
selectedWorkspaceObject = nil
workspaceExplorerRoot = workspace
workspaceExplorerFrame = nil
workspaceExplorerSearch = nil

function getCharacterHumanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

function getCharacterRoot()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end


-- [[ KOSATKA / PERİSKOP MODU ]] --
kosatkaEnabled = false
kosatkaConn = nil
kosatkaSavedCollision = {}
kosatkaSavedCharacter = nil
kosatkaAntiFall = nil
kosatkaHeight = 0.5

function setKosatkaHeight(value)
    kosatkaHeight = math.clamp(tonumber(value) or 0.5, 0, 8)
end

function saveKosatkaCollision(char)
    kosatkaSavedCollision = {}
    if not char then return end
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            kosatkaSavedCollision[obj] = obj.CanCollide
            obj.CanCollide = false
        end
    end
end

function forceKosatkaNoclip(char)
    if not char then return end
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.CanCollide = false
            obj.CanTouch = false
            obj.CanQuery = true
        end
    end
end

function restoreKosatkaCollision()
    for obj, oldState in pairs(kosatkaSavedCollision) do
        if obj and obj.Parent then
            pcall(function()
                obj.CanCollide = oldState
                obj.CanTouch = true
            end)
        end
    end
    kosatkaSavedCollision = {}
    kosatkaSavedCharacter = nil
end

function stopKosatka()
    kosatkaEnabled = false

    if kosatkaConn then
        kosatkaConn:Disconnect()
        kosatkaConn = nil
    end

    if kosatkaAntiFall then
        kosatkaAntiFall:Destroy()
        kosatkaAntiFall = nil
    end

    restoreKosatkaCollision()

    local root = getCharacterRoot()
    local hum = getCharacterHumanoid()
    if hum then
        hum.PlatformStand = false
        hum.AutoRotate = true
    end

end

function getKosatkaSurfaceY(root, char)
    if not root then return nil end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    params.IgnoreWater = false

    local origin = Vector3.new(root.Position.X, root.Position.Y + 100, root.Position.Z)
    local result = workspace:Raycast(origin, Vector3.new(0, -1000, 0), params)
    return result and result.Position.Y or nil
end

function startKosatka()
    local char = player.Character
    local root = getCharacterRoot()
    local head = char and char:FindFirstChild("Head")
    local hum = getCharacterHumanoid()
    if not char or not root or not head or not hum then return end

    if kosatkaEnabled then return end

    kosatkaSavedCharacter = char
    saveKosatkaCollision(char)
    forceKosatkaNoclip(char)
    kosatkaEnabled = true

    local attachment = Instance.new("Attachment")
    attachment.Name = "ANANISTAN_KosatkaAntiFall"
    attachment.Parent = root

    local vectorForce = Instance.new("VectorForce")
    vectorForce.Name = "ANANISTAN_KosatkaAntiFall"
    vectorForce.Attachment0 = attachment
    vectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
    vectorForce.ApplyAtCenterOfMass = true
    vectorForce.Force = Vector3.new(0, root.AssemblyMass * workspace.Gravity, 0)
    vectorForce.Parent = root
    kosatkaAntiFall = vectorForce

    hum.PlatformStand = false
    hum.AutoRotate = true

    kosatkaConn = RunService.Heartbeat:Connect(function()
        if not kosatkaEnabled then return end

        local currentChar = player.Character
        local currentRoot = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
        local currentHead = currentChar and currentChar:FindFirstChild("Head")
        local currentHum = currentChar and currentChar:FindFirstChildOfClass("Humanoid")
        if not currentChar or not currentRoot or not currentHead or not currentHum then return end

        if currentChar ~= kosatkaSavedCharacter then
            restoreKosatkaCollision()
            kosatkaSavedCharacter = currentChar
            saveKosatkaCollision(currentChar)
            forceKosatkaNoclip(currentChar)

            if kosatkaAntiFall then
                kosatkaAntiFall:Destroy()
            end
            local newAttachment = Instance.new("Attachment")
            newAttachment.Name = "ANANISTAN_KosatkaAntiFall"
            newAttachment.Parent = currentRoot

            local newForce = Instance.new("VectorForce")
            newForce.Name = "ANANISTAN_KosatkaAntiFall"
            newForce.Attachment0 = newAttachment
            newForce.RelativeTo = Enum.ActuatorRelativeTo.World
            newForce.ApplyAtCenterOfMass = true
            newForce.Parent = currentRoot
            kosatkaAntiFall = newForce
        end

        forceKosatkaNoclip(currentChar)

        if kosatkaAntiFall and kosatkaAntiFall.Parent == currentRoot then
            kosatkaAntiFall.Force = Vector3.new(0, currentRoot.AssemblyMass * workspace.Gravity, 0)
        end

        local surfaceY = getKosatkaSurfaceY(currentRoot, currentChar)
        if surfaceY then
            local headOffsetY = currentHead.Position.Y - currentRoot.Position.Y
            local headHalfY = currentHead.Size.Y * 0.5
            local targetRootY = surfaceY + kosatkaHeight + headHalfY - headOffsetY
            local pos = currentRoot.Position

            currentRoot.CFrame = CFrame.new(pos.X, targetRootY, pos.Z) * CFrame.Angles(
                0,
                math.rad(currentRoot.Orientation.Y),
                0
            )

            local v = currentRoot.AssemblyLinearVelocity
            currentRoot.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
            currentRoot.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end

function toggleKosatka(state)
    if state then
        startKosatka()
    else
        stopKosatka()
    end
end

function setWalkSpeed(value)
    movementWalkSpeed = value
    local hum = getCharacterHumanoid()
    if hum and not freezeCharacterEnabled then
        hum.WalkSpeed = value
    end
end

function setJumpPower(value)
    movementJumpPower = value
    local hum = getCharacterHumanoid()
    if hum and not freezeCharacterEnabled then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end

function setGravity(value)
    movementGravity = value
    workspace.Gravity = value
end

function toggleInfiniteJump(state)
    infiniteJumpEnabled = state
    if infiniteJumpConn then
        infiniteJumpConn:Disconnect()
        infiniteJumpConn = nil
    end
    if state then
        infiniteJumpConn = UIS.JumpRequest:Connect(function()
            if not infiniteJumpEnabled then return end
            local hum = getCharacterHumanoid()
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

function toggleNoclip(state)
    noclipEnabled = state
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    if state then
        noclipConn = RunService.Stepped:Connect(function()
            if not noclipEnabled then return end
            local char = player.Character
            if not char then return end
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then
                    obj.CanCollide = false
                end
            end
        end)
    else
        local char = player.Character
        if char then
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then
                    obj.CanCollide = true
                end
            end
        end
    end
end

function toggleFreezeCharacter(state)
    freezeCharacterEnabled = state
    local char = player.Character
    local hum = getCharacterHumanoid()
    if state then
        freezeSavedStates = {}
        if hum then
            hum.WalkSpeed = 0
            hum.JumpPower = 0
            hum.AutoRotate = false
        end
        if char then
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then
                    freezeSavedStates[obj] = obj.Anchored
                    obj.Anchored = true
                end
            end
        end
    else
        if char then
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") then
                    if freezeSavedStates[obj] ~= nil then
                        obj.Anchored = freezeSavedStates[obj]
                    else
                        obj.Anchored = false
                    end
                end
            end
        end
        freezeSavedStates = {}
        if hum then
            hum.WalkSpeed = movementWalkSpeed
            hum.UseJumpPower = true
            hum.JumpPower = movementJumpPower
            hum.AutoRotate = true
        end
    end
end

function resetCharacter()
    local hum = getCharacterHumanoid()
    if hum then
        hum.Health = 0
    else
        local char = player.Character
        if char then char:BreakJoints() end
    end
end

function teleportToInstance(instance)
    if not instance then return false end
    local root = getCharacterRoot()
    if not root then return false end
    local targetPart = nil
    if instance:IsA("BasePart") then
        targetPart = instance
    elseif instance:IsA("Model") then
        targetPart = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
    elseif instance:IsA("Folder") then
        targetPart = instance:FindFirstChildWhichIsA("BasePart", true)
    else
        local model = instance:FindFirstAncestorOfClass("Model")
        if model then
            targetPart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    if targetPart then
        root.CFrame = targetPart.CFrame + Vector3.new(0, 3, 0)
        return true
    end
    return false
end

function bringInstanceToPlayer(instance)
    if not instance then return false end
    local root = getCharacterRoot()
    if not root then return false end
    local targetPart = nil
    if instance:IsA("BasePart") then
        targetPart = instance
    elseif instance:IsA("Model") then
        targetPart = instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart", true)
    elseif instance:IsA("Folder") then
        targetPart = instance:FindFirstChildWhichIsA("BasePart", true)
    else
        local model = instance:FindFirstAncestorOfClass("Model")
        if model then
            targetPart = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    if targetPart then
        local offset = root.CFrame * CFrame.new(0, 0, -5)
        if instance:IsA("Model") then
            pcall(function() instance:PivotTo(offset) end)
        elseif instance:IsA("BasePart") then
            targetPart.CFrame = offset
        elseif instance:IsA("Folder") then
            local model = instance:FindFirstChildWhichIsA("Model", true)
            if model then
                pcall(function() model:PivotTo(offset) end)
            else
                targetPart.CFrame = offset
            end
        else
            targetPart.CFrame = offset
        end
        return true
    end
    return false
end

function saveCurrentLocation(name)
    local root = getCharacterRoot()
    if not root or not name or name == "" then return false end
    savedLocations[name] = root.CFrame
    return true
end

function teleportToSavedLocation(name)
    local root = getCharacterRoot()
    local cf = savedLocations[name]
    if root and cf then
        root.CFrame = cf
        return true
    end
    return false
end
antiVoidEnabled = false
antiVoidConn = nil
lastSafePos = nil

function startAntiVoid()
    if antiVoidConn then antiVoidConn:Disconnect() end
    antiVoidConn = RunService.Heartbeat:Connect(function()
        if not antiVoidEnabled then return end
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        if root.Position.Y > -100 then
            lastSafePos = root.Position
        else
            if lastSafePos then
                root.CFrame = CFrame.new(lastSafePos + Vector3.new(0, 5, 0))
            else
                root.CFrame = CFrame.new(0, 100, 0)
            end
        end
    end)
end

function stopAntiVoid()
    if antiVoidConn then antiVoidConn:Disconnect(); antiVoidConn = nil end
end

function toggleAntiAFK(state)
    antiAFKEnabled = state
    if antiAFKEnabled then
        if antiAFKConn then antiAFKConn:Disconnect() end
        antiAFKConn = player.Idled:Connect(function()
            pcall(function()
                local vu = game:GetService("VirtualUser")
                vu:CaptureController()
                vu:ClickButton2(Vector2.new())
            end)
            pcall(function()
                local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.CFrame = root.CFrame * CFrame.new(0, 0, 0.01)
                    task.wait(0.1)
                    root.CFrame = root.CFrame * CFrame.new(0, 0, -0.01)
                end
            end)
        end)
    else
        if antiAFKConn then antiAFKConn:Disconnect(); antiAFKConn = nil end
    end
end

player.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if hum then
        hum.UseJumpPower = true
        hum.WalkSpeed = movementWalkSpeed
        hum.JumpPower = movementJumpPower
        if freezeCharacterEnabled then
            task.defer(function() toggleFreezeCharacter(true) end)
        end
    end
end)

-- [[ TEMA SİSTEMİ VERİ YAPISI (TOPLAM 20 BENZERSİZ TEMA) ]] --

themeData = {
  ["ϟϟ Theme"] = {
        MainBG = Color3.fromRGB(8, 8, 8),
        TopbarBG = Color3.fromRGB(15, 15, 15),
        ButtonBG = Color3.fromRGB(35, 35, 35),
        Accent = Color3.fromRGB(235, 235, 235),
        Text = Color3.fromRGB(235, 235, 235),
        UnselectedTabBtn = Color3.fromRGB(22, 22, 22),
        MainTrans = 0, TopbarTrans = 0, ButtonTrans = 0
    },
    ["Kırmızı theme"] = {
        MainBG = Color3.fromRGB(16, 5, 5),
        TopbarBG = Color3.fromRGB(32, 10, 10),
        ButtonBG = Color3.fromRGB(50, 15, 15),
        Accent = Color3.fromRGB(255, 50, 50),
        Text = Color3.fromRGB(255, 220, 220),
        UnselectedTabBtn = Color3.fromRGB(40, 12, 12),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Yeşil theme"] = {
        MainBG = Color3.fromRGB(5, 15, 8),
        TopbarBG = Color3.fromRGB(10, 30, 15),
        ButtonBG = Color3.fromRGB(15, 45, 20),
        Accent = Color3.fromRGB(50, 255, 50),
        Text = Color3.fromRGB(220, 255, 220),
        UnselectedTabBtn = Color3.fromRGB(12, 40, 18),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Cyberpunk"] = {
        MainBG = Color3.fromRGB(15, 15, 10),
        TopbarBG = Color3.fromRGB(25, 25, 10),
        ButtonBG = Color3.fromRGB(30, 30, 15),
        Accent = Color3.fromRGB(255, 243, 0),
        Text = Color3.fromRGB(0, 240, 255),
        UnselectedTabBtn = Color3.fromRGB(20, 20, 12),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Matrix"] = {
        MainBG = Color3.fromRGB(2, 8, 2),
        TopbarBG = Color3.fromRGB(4, 18, 4),
        ButtonBG = Color3.fromRGB(6, 28, 6),
        Accent = Color3.fromRGB(0, 255, 70),
        Text = Color3.fromRGB(120, 255, 120),
        UnselectedTabBtn = Color3.fromRGB(3, 14, 3),
        MainTrans = 0.05, TopbarTrans = 0.1, ButtonTrans = 0
    },
    ["Minecraft"] = {
        MainBG = Color3.fromRGB(45, 34, 25),
        TopbarBG = Color3.fromRGB(74, 57, 42),
        ButtonBG = Color3.fromRGB(94, 73, 54),
        Accent = Color3.fromRGB(92, 179, 44),
        Text = Color3.fromRGB(240, 240, 230),
        UnselectedTabBtn = Color3.fromRGB(61, 46, 34),
        MainTrans = 0.1, TopbarTrans = 0.1, ButtonTrans = 0
    },
    ["Half-Life"] = {
        MainBG = Color3.fromRGB(20, 20, 20),
        TopbarBG = Color3.fromRGB(30, 30, 30),
        ButtonBG = Color3.fromRGB(40, 40, 40),
        Accent = Color3.fromRGB(247, 134, 14),
        Text = Color3.fromRGB(235, 235, 235),
        UnselectedTabBtn = Color3.fromRGB(28, 28, 28),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Aero Glass"] = {
        MainBG = Color3.fromRGB(220, 235, 255),
        TopbarBG = Color3.fromRGB(200, 220, 255),
        ButtonBG = Color3.fromRGB(180, 205, 245),
        Accent = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(30, 60, 90),
        UnselectedTabBtn = Color3.fromRGB(195, 215, 250),
        MainTrans = 0.4, TopbarTrans = 0.45, ButtonTrans = 0.3
    },
    ["Space Void"] = {
        MainBG = Color3.fromRGB(10, 5, 20),
        TopbarBG = Color3.fromRGB(20, 10, 38),
        ButtonBG = Color3.fromRGB(30, 15, 55),
        Accent = Color3.fromRGB(0, 190, 255),
        Text = Color3.fromRGB(240, 220, 255),
        UnselectedTabBtn = Color3.fromRGB(16, 8, 30),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Sakura"] = {
        MainBG = Color3.fromRGB(30, 15, 22),
        TopbarBG = Color3.fromRGB(55, 25, 40),
        ButtonBG = Color3.fromRGB(75, 35, 55),
        Accent = Color3.fromRGB(255, 170, 200),
        Text = Color3.fromRGB(255, 230, 240),
        UnselectedTabBtn = Color3.fromRGB(45, 20, 32),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Desert Gold"] = {
        MainBG = Color3.fromRGB(22, 18, 12),
        TopbarBG = Color3.fromRGB(40, 32, 22),
        ButtonBG = Color3.fromRGB(60, 48, 32),
        Accent = Color3.fromRGB(240, 190, 80),
        Text = Color3.fromRGB(245, 235, 215),
        UnselectedTabBtn = Color3.fromRGB(32, 25, 18),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Ocean Deep"] = {
        MainBG = Color3.fromRGB(3, 12, 24),
        TopbarBG = Color3.fromRGB(6, 24, 45),
        ButtonBG = Color3.fromRGB(10, 38, 70),
        Accent = Color3.fromRGB(0, 235, 210),
        Text = Color3.fromRGB(210, 245, 255),
        UnselectedTabBtn = Color3.fromRGB(5, 18, 35),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Toxic Waste"] = {
        MainBG = Color3.fromRGB(12, 16, 10),
        TopbarBG = Color3.fromRGB(22, 30, 18),
        ButtonBG = Color3.fromRGB(32, 45, 26),
        Accent = Color3.fromRGB(170, 255, 0),
        Text = Color3.fromRGB(215, 245, 200),
        UnselectedTabBtn = Color3.fromRGB(18, 24, 15),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Bloodlust"] = {
        MainBG = Color3.fromRGB(10, 0, 0),
        TopbarBG = Color3.fromRGB(22, 0, 0),
        ButtonBG = Color3.fromRGB(38, 0, 0),
        Accent = Color3.fromRGB(180, 0, 0),
        Text = Color3.fromRGB(240, 180, 180),
        UnselectedTabBtn = Color3.fromRGB(16, 0, 0),
        MainTrans = 0.05, TopbarTrans = 0.1, ButtonTrans = 0
    },
    ["Midnight Gold"] = {
        MainBG = Color3.fromRGB(10, 10, 10),
        TopbarBG = Color3.fromRGB(20, 20, 20),
        ButtonBG = Color3.fromRGB(30, 30, 30),
        Accent = Color3.fromRGB(218, 165, 32),
        Text = Color3.fromRGB(235, 235, 235),
        UnselectedTabBtn = Color3.fromRGB(15, 15, 15),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Plague"] = {
        MainBG = Color3.fromRGB(14, 15, 12),
        TopbarBG = Color3.fromRGB(28, 30, 24),
        ButtonBG = Color3.fromRGB(42, 45, 36),
        Accent = Color3.fromRGB(128, 140, 80),
        Text = Color3.fromRGB(200, 205, 185),
        UnselectedTabBtn = Color3.fromRGB(22, 24, 19),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Dracula"] = {
        MainBG = Color3.fromRGB(40, 42, 54),
        TopbarBG = Color3.fromRGB(33, 34, 44),
        ButtonBG = Color3.fromRGB(55, 58, 75),
        Accent = Color3.fromRGB(255, 121, 198),
        Text = Color3.fromRGB(248, 248, 242),
        UnselectedTabBtn = Color3.fromRGB(45, 47, 60),
        MainTrans = 0.05, TopbarTrans = 0.1, ButtonTrans = 0
    },
    ["One Dark"] = {
        MainBG = Color3.fromRGB(40, 44, 52),
        TopbarBG = Color3.fromRGB(33, 37, 43),
        ButtonBG = Color3.fromRGB(50, 56, 66),
        Accent = Color3.fromRGB(97, 175, 239),
        Text = Color3.fromRGB(171, 178, 191),
        UnselectedTabBtn = Color3.fromRGB(44, 49, 58),
        MainTrans = 0.05, TopbarTrans = 0.1, ButtonTrans = 0
    },
    ["Synthwave"] = {
        MainBG = Color3.fromRGB(20, 10, 28),
        TopbarBG = Color3.fromRGB(35, 15, 45),
        ButtonBG = Color3.fromRGB(50, 20, 65),
        Accent = Color3.fromRGB(255, 0, 127),
        Text = Color3.fromRGB(0, 240, 255),
        UnselectedTabBtn = Color3.fromRGB(28, 12, 38),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0
    },
    ["Custom Designer"] = {
        MainBG = Color3.fromRGB(10, 10, 15),
        TopbarBG = Color3.fromRGB(18, 18, 25),
        ButtonBG = Color3.fromRGB(28, 28, 40),
        Accent = Color3.fromRGB(0, 160, 255),
        Text = Color3.fromRGB(240, 240, 250),
        UnselectedTabBtn = Color3.fromRGB(20, 20, 30),
        MainTrans = 0.1, TopbarTrans = 0.15, ButtonTrans = 0,
        BGImage = "",
        BGImageTrans = 1,
        BlurTrans = 1
    }
}

registry = {
    MainBG = {},
    TopbarBG = {},
    ButtonBG = {},
    Accent = {},
    Text = {},
    TabBtns = {},
    TabIcons = {},
    ScrollFrames = {}
}

currentTheme = "ϟϟ Theme"

function registerObj(obj, category)
    if registry[category] then
        table.insert(registry[category], obj)
    end
end

function ACC_GetThemeColor(cfg, key, fallback)
    local value = cfg and cfg[key]
    return typeof(value) == "Color3" and value or fallback
end

function ACC_MixColor(a, b, alpha)
    return a:Lerp(b, math.clamp(alpha or 0, 0, 1))
end

function ACC_ThemeTextColor(cfg)
    return ACC_GetThemeColor(cfg, "Text", Color3.fromRGB(235, 235, 235))
end

function applyTheme(themeName)
    local cfg = themeData[themeName]
    if not cfg then return end
    currentTheme = themeName

    -- Preset seçimleri Custom Designer'a başlangıç değerlerini aktarır.
    -- Custom Designer'ın kendi değerleri ise özel olarak korunur.
    if themeName ~= "Custom Designer" then
        local custom = themeData["Custom Designer"]
        if custom then
            for _, key in ipairs({
                "MainBG", "TopbarBG", "ButtonBG", "Accent", "Text",
                "UnselectedTabBtn", "MainTrans", "TopbarTrans", "ButtonTrans",
                "BGImage", "BGImageTrans", "BlurTrans"
            }) do
                if cfg[key] ~= nil then custom[key] = cfg[key] end
            end
        end
        if type(_G.ananistancommandcenterOnThemeApplied) == "function" then
            pcall(_G.ananistancommandcenterOnThemeApplied, themeName, cfg)
        end
    end

    local main = ACC_GetThemeColor(cfg, "MainBG", Color3.fromRGB(12, 12, 16))
    local top = ACC_GetThemeColor(cfg, "TopbarBG", main)
    local button = ACC_GetThemeColor(cfg, "ButtonBG", top)
    local accent = ACC_GetThemeColor(cfg, "Accent", Color3.fromRGB(180, 190, 210))
    local text = ACC_ThemeTextColor(cfg)
    local tabBase = ACC_GetThemeColor(cfg, "UnselectedTabBtn", top)
    local tabHover = ACC_MixColor(tabBase, accent, 0.12)
    local tabSelected = ACC_MixColor(button, accent, 0.18)

    local function tween(obj, props, duration)
        if not obj or not obj.Parent then return end
        pcall(function()
            if type(smoothTween) == "function" then
                smoothTween(obj, props, duration or 0.28)
            else
                TweenService:Create(
                    obj,
                    TweenInfo.new(duration or 0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    props
                ):Play()
            end
        end)
    end

    if bgImageLabel and blurOverlay then
        if cfg.BGImage and cfg.BGImage ~= "" then
            bgImageLabel.Image = cfg.BGImage
            tween(bgImageLabel, {ImageTransparency = cfg.BGImageTrans or 0.3})
        else
            bgImageLabel.Image = ""
            tween(bgImageLabel, {ImageTransparency = 1})
        end
        tween(blurOverlay, {BackgroundTransparency = cfg.BlurTrans or 1})
    end

    for _, obj in ipairs(registry.MainBG or {}) do
        if obj and obj.Parent and obj:IsA("Frame") then
            tween(obj, {
                BackgroundColor3 = main,
                BackgroundTransparency = cfg.MainTrans or 0
            })
        end
    end

    for _, obj in ipairs(registry.TopbarBG or {}) do
        if obj and obj.Parent then
            tween(obj, {
                BackgroundColor3 = top,
                BackgroundTransparency = cfg.TopbarTrans or 0
            })
        end
    end

    -- TOP BAR COLOR FIX:
    -- Eski gradient topbar rengini MainBG ve Accent ile karıştırdığı için
    -- seçilen tema rengi ekranda farklı/siyaha yakın görünüyordu.
    -- Üst şerit artık her noktada doğrudan TopbarBG rengini kullanır.
    local topMid = top
    local topDark = top
    if topbar then
        tween(topbar, {
            BackgroundColor3 = top,
            BackgroundTransparency = 0
        })
    end
    if topbarGradient then
        topbarGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, top),
            ColorSequenceKeypoint.new(0.5, top),
            ColorSequenceKeypoint.new(1, top)
        })
    end
    -- Header dekoru her preset'te aynı aktif paletten türetilir.
    if topAccentGradient then
        local accentGradient = topAccentGradient:FindFirstChildOfClass("UIGradient")
        if accentGradient then
            accentGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, ACC_MixColor(top, accent, 0.18)),
                ColorSequenceKeypoint.new(0.5, ACC_MixColor(top, accent, 0.72)),
                ColorSequenceKeypoint.new(1, ACC_MixColor(top, accent, 0.18))
            })
        end
    end
    if headerDivider then
        tween(headerDivider, {BackgroundColor3 = ACC_MixColor(top, accent, 0.38)})
    end
    if bottomBar then
        tween(bottomBar, {
            BackgroundColor3 = top,
            BackgroundTransparency = cfg.TopbarTrans or 0
        })
    end
    if bottomGradient then
        bottomGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, topMid),
            ColorSequenceKeypoint.new(1, topDark)
        })
    end
    if bottomStroke then
        tween(bottomStroke, {
            Color = ACC_MixColor(top, accent, 0.35),
            Transparency = 0.62
        })
    end

    for _, obj in ipairs(registry.ButtonBG or {}) do
        if obj and obj.Parent then
            local isToggle = obj:GetAttribute("IsToggleBg")
            local active = obj:GetAttribute("ToggleActive")
            if isToggle then
                if not active then
                    tween(obj, {BackgroundColor3 = button, BackgroundTransparency = cfg.ButtonTrans or 0})
                end
            else
                local hovered = obj:GetAttribute("ACC_Hovered") == true
                tween(obj, {
                    BackgroundColor3 = hovered and ACC_MixColor(button, accent, 0.13) or button,
                    BackgroundTransparency = cfg.ButtonTrans or 0
                })
            end
        end
    end

    for _, obj in ipairs(registry.Accent or {}) do
        if obj and obj.Parent and obj:IsA("GuiObject") then
            tween(obj, {BackgroundColor3 = accent})
        end
    end

    for _, obj in ipairs(registry.Text or {}) do
        if obj and obj.Parent and (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
            if not obj:GetAttribute("IsCloseButton") then
                tween(obj, {TextColor3 = text})
            end
        end
    end

    for _, obj in ipairs(registry.ScrollFrames or {}) do
        if obj and obj.Parent and obj:IsA("ScrollingFrame") then
            tween(obj, {ScrollBarImageColor3 = accent})
        end
    end

    -- Sol sekme paneli de artık aktif temanın parçası.
    if tabNav and tabNav.Parent then
        tween(tabNav, {
            BackgroundColor3 = top,
            BackgroundTransparency = cfg.TopbarTrans or 0
        })
        if sideStroke then tween(sideStroke, {Color = accent, Transparency = 0.68}) end
        if sideGlassGradient then
            sideGlassGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, ACC_MixColor(top, accent, 0.10)),
                ColorSequenceKeypoint.new(0.5, top),
                ColorSequenceKeypoint.new(1, ACC_MixColor(main, accent, 0.05))
            })
        end
    end

    -- Sekmelerde siyah sabit renk kullanılmaz; seçili/hover/normal durumları
    -- aynı tema paletinden üretilir. Yazı rengi hover sırasında değiştirilmez.
    for _, item in ipairs(registry.TabBtns or {}) do
        local btn = item.Btn
        local indicator = item.Indicator
        if btn and btn.Parent then
            local selected = indicator and indicator.Visible
            local hovered = btn:GetAttribute("ACC_Hovered") == true
            local bg = selected and tabSelected or (hovered and tabHover or tabBase)
            tween(btn, {
                BackgroundColor3 = bg,
                BackgroundTransparency = cfg.ButtonTrans or 0
            })
            if item.Label and item.Label.Parent then tween(item.Label, {TextColor3 = text}) end
            local stroke = btn:FindFirstChildOfClass("UIStroke")
            if stroke then
                tween(stroke, {
                    Color = selected and accent or ACC_MixColor(top, accent, 0.35),
                    Transparency = selected and 0.92 or (hovered and 0.58 or 0.86)
                })
            end
            if indicator then
                local outline = indicator:FindFirstChildOfClass("UIStroke")
                if outline then
                    outline.Color = accent
                    outline.Transparency = selected and 0.32 or 1
                end
            end
        end
    end

    for _, parts in ipairs(registry.TabIcons or {}) do
        for _, part in ipairs(parts) do
            if part and part.Parent then tween(part, {BackgroundColor3 = accent}) end
        end
    end

    -- Tema dışı dekoratif katmanlar da ana palete bağlanır.
    if headerAccent then tween(headerAccent, {BackgroundColor3 = accent}) end
    if headerDivider then tween(headerDivider, {BackgroundColor3 = accent}) end
    if ambientWash then tween(ambientWash, {BackgroundColor3 = main}) end
    if ambientRail then tween(ambientRail, {BackgroundColor3 = accent}) end
    if ambientTopLine then tween(ambientTopLine, {BackgroundColor3 = accent}) end
    if glassRim then tween(glassRim, {Color = accent}) end
    if silverStroke then tween(silverStroke, {Color = accent}) end

    if ambientLayer then ambientLayer.Visible = true end
end

-- [[ YENİ UI - SMOOTH, COOL, KAPANMA SORUNU ÇÖZÜLDÜ, SİMGELER GÜNCELLENDİ ]] --

screenGui = Instance.new("ScreenGui")
screenGui.Name = "ananistancommandcenterUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local _accGuiParented = pcall(function() screenGui.Parent = CoreGui end)
if not _accGuiParented or not screenGui.Parent then
    local _accPlayerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 8)
    if _accPlayerGui then
        local _accFallbackOk = pcall(function() screenGui.Parent = _accPlayerGui end)
        if not _accFallbackOk or not screenGui.Parent then
            error("ACC HUB arayüzü CoreGui veya PlayerGui içine yerleştirilemedi.")
        end
    else
        error("ACC HUB yüklenemedi: PlayerGui bulunamadı.")
    end
end

local ACC_Panic, ACC_SetPanicMode
_G.ananistancommandcenterCleanup = function()
    pcall(function()
        if type(_G.ACC_LeavePresence) == "function" then _G.ACC_LeavePresence() end
    end)
    pcall(function()
        if _G.ananistancommandcenterBodycamStopPlayback then _G.ananistancommandcenterBodycamStopPlayback() end
    end)
    pcall(function()
        if _G.AnanistanInsert then
            _G.AnanistanInsert:Disconnect()
            _G.AnanistanInsert = nil
        end
    end)
    pcall(function()
        if type(stopAimbot) == "function" then stopAimbot() end
    end)
    pcall(function()
        if type(stopKosatka) == "function" then stopKosatka() end
    end)
    pcall(function()
        if parachuteConnection then parachuteConnection:Disconnect(); parachuteConnection = nil end
        if parachuteTrack then parachuteTrack:Stop(); parachuteTrack = nil end
    end)
    pcall(function()
        if infiniteJumpConn then infiniteJumpConn:Disconnect(); infiniteJumpConn = nil end
        if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
        if espLoopThread then task.cancel(espLoopThread); espLoopThread = nil end
        for _, conn in pairs(espConnections or {}) do if conn then conn:Disconnect() end end
        espConnections = {}
    end)
    pcall(function()
        if ACC_Panic and ACC_Panic.connection then ACC_Panic.connection:Disconnect(); ACC_Panic.connection = nil end
        if ACC_Panic and ACC_Panic.active then ACC_SetPanicMode(false) end
        if ACC_CursorGuardConnection then ACC_CursorGuardConnection:Disconnect(); ACC_CursorGuardConnection = nil end
        if ACC_CursorFree then ACC_SetCursorFree(false) end
    end)
    pcall(function()
        if AA and AA.fovRenderConnection then AA.fovRenderConnection:Disconnect(); AA.fovRenderConnection = nil end
        if _G.ACCFovCircle then _G.ACCFovCircle:Remove(); _G.ACCFovCircle = nil end
    end)
    pcall(function()
        if screenGui then screenGui:Destroy() end
    end)
    _G.ananistancommandcenterCleanup = nil
end

mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 1020, 0, 680)
mainFrame.Position = UDim2.new(0.5, -510, 0.5, -340)
mainFrame.AnchorPoint = Vector2.new(0, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(8, 11, 18)
mainFrame.BackgroundTransparency = 0.075
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui
-- Intro görevi başlayana kadar hub hiçbir karede görünmez.
mainFrame.Visible = false
registerObj(mainFrame, "MainBG")

silverStroke = Instance.new("UIStroke")
silverStroke.Name = "SilverOutline"
silverStroke.Thickness = 1.25
silverStroke.Color = Color3.fromRGB(104, 143, 198)
silverStroke.Transparency = 0.34
silverStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
silverStroke.Parent = mainFrame

bgImageLabel = Instance.new("ImageLabel")
bgImageLabel.Name = "CustomBGImage"
bgImageLabel.Size = UDim2.new(1, 0, 1, 0)
bgImageLabel.Position = UDim2.new(0, 0, 0, 0)
bgImageLabel.BackgroundTransparency = 1
bgImageLabel.Image = ""
bgImageLabel.ImageTransparency = 1
bgImageLabel.ScaleType = Enum.ScaleType.Crop
bgImageLabel.ZIndex = 2
bgImageLabel.Parent = mainFrame

blurOverlay = Instance.new("Frame")
blurOverlay.Name = "BlurOverlay"
blurOverlay.Size = UDim2.new(1, 0, 1, 0)
blurOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
blurOverlay.BackgroundTransparency = 1
blurOverlay.ZIndex = 3
blurOverlay.Parent = mainFrame

ambientLayer = Instance.new("Frame")
ambientLayer.Name = "ACC_AmbientVisualLayer"
ambientLayer.Size = UDim2.fromScale(1, 1)
ambientLayer.BackgroundTransparency = 1
ambientLayer.BorderSizePixel = 0
ambientLayer.ZIndex = 4
ambientLayer.ClipsDescendants = true
ambientLayer.Parent = mainFrame
ambientWash = Instance.new("Frame")
ambientWash.Name = "AmbientWash"
ambientWash.Size = UDim2.fromScale(1, 1)
ambientWash.BackgroundColor3 = Color3.fromRGB(24, 43, 69)
ambientWash.BackgroundTransparency = 0.91
ambientWash.BorderSizePixel = 0
ambientWash.ZIndex = 4
ambientWash.Parent = ambientLayer
ambientGradient = Instance.new("UIGradient")
ambientGradient.Rotation = 28
ambientGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 67, 105)),
    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(12, 20, 33)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(42, 34, 72))
})
ambientGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.25),
    NumberSequenceKeypoint.new(0.5, 0.92),
    NumberSequenceKeypoint.new(1, 0.28)
})
ambientGradient.Parent = ambientWash
ambientRail = Instance.new("Frame")
ambientRail.Name = "AmbientSweep"
ambientRail.AnchorPoint = Vector2.new(0.5, 0.5)
ambientRail.Position = UDim2.new(-0.25, 0, 0.5, 0)
ambientRail.Size = UDim2.new(0, 2, 1.35, 0)
ambientRail.Rotation = 18
ambientRail.BackgroundColor3 = Color3.fromRGB(118, 171, 235)
ambientRail.BackgroundTransparency = 0.78
ambientRail.BorderSizePixel = 0
ambientRail.ZIndex = 4
ambientRail.Parent = ambientLayer
railGradient = Instance.new("UIGradient")
railGradient.Rotation = 90
railGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.5, 0.12),
    NumberSequenceKeypoint.new(1, 1)
})
railGradient.Parent = ambientRail
ambientTopLine = Instance.new("Frame")
ambientTopLine.Name = "AmbientTopLine"
ambientTopLine.Position = UDim2.new(0, 0, 0, 72)
ambientTopLine.Size = UDim2.new(1, 0, 0, 1)
ambientTopLine.BackgroundColor3 = Color3.fromRGB(111, 155, 211)
ambientTopLine.BackgroundTransparency = 0.72
ambientTopLine.BorderSizePixel = 0
ambientTopLine.ZIndex = 4
ambientTopLine.Parent = ambientLayer

-- [[ ACC GLASSMORPHISM // MULTI-LAYER FROSTED PANELS ]] --
glassFrost = Instance.new("Frame")
glassFrost.Name = "ACC_GlassFrost"
glassFrost.Size = UDim2.new(1, -28, 1, -126)
glassFrost.Position = UDim2.new(0, 14, 0, 88)
glassFrost.BackgroundColor3 = Color3.fromRGB(180, 205, 240)
glassFrost.BackgroundTransparency = 0.94
glassFrost.BorderSizePixel = 0
glassFrost.ZIndex = 4
glassFrost.Parent = ambientLayer
Instance.new("UICorner", glassFrost).CornerRadius = UDim.new(0, 14)
local frostGradient = Instance.new("UIGradient", glassFrost)
frostGradient.Rotation = 118
frostGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 165, 235)),
    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(60, 90, 140)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 30, 50))
})
frostGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.35),
    NumberSequenceKeypoint.new(0.5, 0.92),
    NumberSequenceKeypoint.new(1, 0.60)
})
frostGradient.Parent = glassFrost

glassSpecular = Instance.new("Frame")
glassSpecular.Name = "ACC_GlassSpecular"
glassSpecular.Size = UDim2.new(0, 260, 0, 2)
glassSpecular.Position = UDim2.new(0.08, 0, 0, 92)
glassSpecular.BackgroundColor3 = Color3.fromRGB(230, 240, 255)
glassSpecular.BackgroundTransparency = 0.55
glassSpecular.BorderSizePixel = 0
glassSpecular.ZIndex = 5
glassSpecular.Parent = ambientLayer
Instance.new("UICorner", glassSpecular).CornerRadius = UDim.new(1, 0)
local specGrad = Instance.new("UIGradient", glassSpecular)
specGrad.Rotation = 0
specGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(0.5, 0.0),
    NumberSequenceKeypoint.new(1, 1)
})
specGrad.Parent = glassSpecular

glassChip = Instance.new("Frame")
glassChip.Name = "ACC_GlassChip"
glassChip.Size = UDim2.new(0, 210, 0, 3)
glassChip.Position = UDim2.new(0, 14, 1, -60)
glassChip.BackgroundColor3 = Color3.fromRGB(155, 185, 230)
glassChip.BackgroundTransparency = 0.85
glassChip.BorderSizePixel = 0
glassChip.ZIndex = 6
glassChip.Parent = ambientLayer
Instance.new("UICorner", glassChip).CornerRadius = UDim.new(1, 0)
local chipGrad = Instance.new("UIGradient", glassChip)
chipGrad.Rotation = 0
chipGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.25),
    NumberSequenceKeypoint.new(0.7, 0.85),
    NumberSequenceKeypoint.new(1, 1)
})
chipGrad.Parent = glassChip

-- [[ ACC GLASSMORPHISM // MULTI-LAYERED SURFACES ]] --
glassSheen = Instance.new("Frame")
glassSheen.Name = "ACC_GlassSheen"
glassSheen.Size = UDim2.fromScale(1, 1)
glassSheen.BackgroundColor3 = Color3.fromRGB(170, 205, 255)
glassSheen.BackgroundTransparency = 0.965
glassSheen.BorderSizePixel = 0
glassSheen.ZIndex = 4
glassSheen.Parent = ambientLayer
glassSheenGradient = Instance.new("UIGradient")
glassSheenGradient.Rotation = 112
glassSheenGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 175, 245)),
    ColorSequenceKeypoint.new(0.34, Color3.fromRGB(34, 57, 86)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 14, 24))
})
glassSheenGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.30),
    NumberSequenceKeypoint.new(0.42, 0.92),
    NumberSequenceKeypoint.new(1, 0.55)
})
glassSheenGradient.Parent = glassSheen

function makeAmbientOrb(name, size, position, color, transparency)
    local orb = Instance.new("Frame")
    orb.Name = name
    orb.AnchorPoint = Vector2.new(0.5, 0.5)
    orb.Size = UDim2.fromOffset(size, size)
    orb.Position = position
    orb.BackgroundColor3 = color
    orb.BackgroundTransparency = transparency
    orb.BorderSizePixel = 0
    orb.ZIndex = 4
    orb.Parent = ambientLayer
    Instance.new("UICorner", orb).CornerRadius = UDim.new(1, 0)
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 35
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.22),
        NumberSequenceKeypoint.new(0.45, 0.68),
        NumberSequenceKeypoint.new(1, 1)
    })
    gradient.Parent = orb
    return orb, gradient
end

ambientOrbA, ambientOrbAGradient = makeAmbientOrb(
    "ACC_AmbientOrb_A", 310, UDim2.new(0.12, 0, 0.18, 0),
    Color3.fromRGB(44, 104, 180), 0.90
)
ambientOrbB, ambientOrbBGradient = makeAmbientOrb(
    "ACC_AmbientOrb_B", 250, UDim2.new(0.88, 0, 0.78, 0),
    Color3.fromRGB(90, 72, 175), 0.92
)
ambientOrbC, ambientOrbCGradient = makeAmbientOrb(
    "ACC_AmbientOrb_C", 190, UDim2.new(0.72, 0, 0.12, 0),
    Color3.fromRGB(40, 135, 155), 0.94
)

glassRim = Instance.new("UIStroke")
glassRim.Name = "ACC_GlassRim"
glassRim.Color = Color3.fromRGB(154, 190, 238)
glassRim.Thickness = 1
glassRim.Transparency = 0.76
glassRim.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
glassRim.Parent = mainFrame

imgCorner = Instance.new("UICorner", bgImageLabel)
imgCorner.CornerRadius = UDim.new(0, 22)

overlayCorner = Instance.new("UICorner", blurOverlay)
overlayCorner.CornerRadius = UDim.new(0, 22)

-- BlurEffect kullanılmıyor; her zaman 0 olan Lighting efekti gereksizdi.
blurEffect = nil

blurHolder = Instance.new("Frame")
blurHolder.Size = mainFrame.Size
blurHolder.Position = mainFrame.Position
blurHolder.BackgroundTransparency = 1
blurHolder.Parent = screenGui
blurHolder.Name = "BlurHolder"

function updateBlur()
    if not mainFrame or not blurHolder then return end
    pcall(function()
        local absPos = mainFrame.AbsolutePosition
        local absSize = mainFrame.AbsoluteSize
        if blurHolder then
            blurHolder.Position = UDim2.new(0, absPos.X, 0, absPos.Y)
            blurHolder.Size = UDim2.new(0, absSize.X, 0, absSize.Y)
        end
    end)
end

mainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateBlur)
mainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateBlur)
task.delay(0.1, updateBlur)

corner = Instance.new("UICorner", mainFrame)
corner.CornerRadius = UDim.new(0, 20)
sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(820, 540)
sizeConstraint.MaxSize = Vector2.new(1320, 900)
sizeConstraint.Parent = mainFrame

shadow = Instance.new("ImageLabel", mainFrame)
shadow.Size = UDim2.new(1, 60, 1, 60)
shadow.Position = UDim2.new(0, -30, 0, -30)
shadow.BackgroundTransparency = 1
shadow.Image = "rbxassetid://1316115263"
shadow.ImageColor3 = Color3.new(0,0,0)
shadow.ImageTransparency = 1
shadow.ZIndex = -1

topbar = Instance.new("Frame", mainFrame)
topbar.Size = UDim2.new(1, 0, 0, 72)
-- Topbar tek bir düz yüzeydir. Eski alt kaplama (topFix) ve UIGradient
-- üst/alt bölgelerde farklı renkler oluşturarak barı ortadan bölüyordu.
topbar.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
topbar.BackgroundTransparency = 0
topbar.BorderSizePixel = 0
topbar.ZIndex = 5
registerObj(topbar, "TopbarBG")

topCorner = Instance.new("UICorner", topbar)
topCorner.CornerRadius = UDim.new(0, 22)

topbarGradient = nil
topFix = nil

title = Instance.new("TextLabel", topbar)
title.Size = UDim2.new(1, -470, 0, 29)
title.Position = UDim2.new(0, 20, 0, 10)
title.BackgroundTransparency = 1
title.Text = "Ananistan Command Center"
title.TextColor3 = Color3.fromRGB(242, 246, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 6
registerObj(title, "Text")

brandTile = Instance.new("Frame", topbar)
brandTile.Name = "ACC_BrandTile"
brandTile.Size = UDim2.new(0, 34, 0, 34)
brandTile.Position = UDim2.new(0, 16, 0, 9)
brandTile.BackgroundColor3 = Color3.fromRGB(190, 205, 230)
brandTile.BorderSizePixel = 0
brandTile.ZIndex = 7
Instance.new("UICorner", brandTile).CornerRadius = UDim.new(0, 10)
brandGlyph = Instance.new("TextLabel", brandTile)
brandGlyph.Size = UDim2.fromScale(1, 1)
brandGlyph.BackgroundTransparency = 1
brandGlyph.Text = "◎"
brandGlyph.TextColor3 = Color3.fromRGB(9, 13, 20)
brandGlyph.Font = Enum.Font.GothamBlack
brandGlyph.TextSize = 19
brandGlyph.ZIndex = 8
-- Sol üstteki gri kare/daire markası kaldırıldı; başlık sola hizalandı.
brandTile:Destroy()

headerSub = Instance.new("TextLabel", topbar)
headerSub.Name = "ACC_HeaderSubtitle"
headerSub.Size = UDim2.new(1, -470, 0, 16)
headerSub.Position = UDim2.new(0, 20, 0, 39)
headerSub.BackgroundTransparency = 1
headerSub.Text = "ANANISTAN COMMAND CENTER     /     LOCAL SESSION"
headerSub.TextColor3 = Color3.fromRGB(116, 132, 153)
headerSub.TextSize = 9
headerSub.Font = Enum.Font.Code
headerSub.TextXAlignment = Enum.TextXAlignment.Left
headerSub.ZIndex = 7

sessionBadge = Instance.new("Frame", topbar)
sessionBadge.Name = "ACC_SessionBadge"
sessionBadge.Size = UDim2.new(0, 108, 0, 25)
sessionBadge.Position = UDim2.new(1, -316, 0, 23)
sessionBadge.BackgroundColor3 = Color3.fromRGB(16, 34, 30)
sessionBadge.BorderSizePixel = 0
sessionBadge.ZIndex = 8
Instance.new("UICorner", sessionBadge).CornerRadius = UDim.new(1, 0)
sessionDot = Instance.new("Frame", sessionBadge)
sessionDot.Size = UDim2.new(0, 6, 0, 6)
sessionDot.Position = UDim2.new(0, 11, 0.5, -3)
sessionDot.BackgroundColor3 = Color3.fromRGB(105, 220, 165)
sessionDot.BorderSizePixel = 0
sessionDot.ZIndex = 9
Instance.new("UICorner", sessionDot).CornerRadius = UDim.new(1, 0)
sessionText = Instance.new("TextLabel", sessionBadge)
sessionText.Size = UDim2.new(1, -26, 1, 0)
sessionText.Position = UDim2.new(0, 23, 0, 0)
sessionText.BackgroundTransparency = 1
sessionText.Text = "SESSION LIVE"
sessionText.TextColor3 = Color3.fromRGB(151, 213, 184)
sessionText.TextSize = 9
sessionText.Font = Enum.Font.GothamBold
sessionText.TextXAlignment = Enum.TextXAlignment.Left
sessionText.ZIndex = 9

buildTag = Instance.new("TextLabel", topbar)
buildTag.Name = "ACC_BuildTag"
buildTag.Size = UDim2.new(0, 62, 0, 18)
buildTag.Position = UDim2.new(1, -386, 0, 26)
buildTag.BackgroundColor3 = Color3.fromRGB(22, 29, 40)
buildTag.BackgroundTransparency = 0.08
buildTag.Text = "BUILD  /  02"
buildTag.TextColor3 = Color3.fromRGB(142, 159, 184)
buildTag.TextSize = 8
buildTag.Font = Enum.Font.Code
buildTag.BorderSizePixel = 0
buildTag.ZIndex = 9
Instance.new("UICorner", buildTag).CornerRadius = UDim.new(1, 0)

headerAccent = Instance.new("Frame", topbar)
headerAccent.Name = "ACC_HeaderAccent"
headerAccent.Size = UDim2.new(0, 2, 0, 30)
headerAccent.Position = UDim2.new(0, 7, 0.5, -15)
headerAccent.BackgroundColor3 = Color3.fromRGB(130, 165, 220)
headerAccent.BorderSizePixel = 0
headerAccent.ZIndex = 8
Instance.new("UICorner", headerAccent).CornerRadius = UDim.new(1, 0)

headerDivider = Instance.new("Frame", mainFrame)
headerDivider.Name = "ACC_HeaderDivider"
headerDivider.Position = UDim2.new(0, 0, 0, 71)
headerDivider.Size = UDim2.new(1, 0, 0, 1)
headerDivider.BackgroundColor3 = Color3.fromRGB(95, 112, 140)
headerDivider.BackgroundTransparency = 0.65
headerDivider.BorderSizePixel = 0
headerDivider.ZIndex = 8

-- [[ ACC LAYERED DESIGN // DEPTH + GRADIENT BORDERS + FLOATING CHIPS ]] --
depthShadowA = Instance.new("Frame")
depthShadowA.Name = "ACC_DepthShadowA"
depthShadowA.Size = UDim2.new(1, 0, 1, 0)
depthShadowA.Position = UDim2.new(0, 6, 0, 6)
depthShadowA.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
depthShadowA.BackgroundTransparency = 0.72
depthShadowA.BorderSizePixel = 0
depthShadowA.ZIndex = 3
depthShadowA.Parent = mainFrame
Instance.new("UICorner", depthShadowA).CornerRadius = UDim.new(0, 22)

depthShadowB = Instance.new("Frame")
depthShadowB.Name = "ACC_DepthShadowB"
depthShadowB.Size = UDim2.new(1, 0, 1, 0)
depthShadowB.Position = UDim2.new(0, 14, 0, 14)
depthShadowB.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
depthShadowB.BackgroundTransparency = 0.86
depthShadowB.BorderSizePixel = 0
depthShadowB.ZIndex = 2
depthShadowB.Parent = mainFrame
Instance.new("UICorner", depthShadowB).CornerRadius = UDim.new(0, 22)

topAccentGradient = Instance.new("Frame")
topAccentGradient.Name = "ACC_TopAccentGradient"
topAccentGradient.Size = UDim2.new(1, -32, 0, 1)
topAccentGradient.Position = UDim2.new(0, 16, 0, 71)
topAccentGradient.BackgroundColor3 = Color3.new(1, 1, 1)
topAccentGradient.BorderSizePixel = 0
topAccentGradient.ZIndex = 9
topAccentGradient.Parent = mainFrame
local topAccentGrad = Instance.new("UIGradient", topAccentGradient)
topAccentGrad.Rotation = 0
topAccentGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 110, 200)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 220, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 80, 180))
})
topAccentGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.9),
    NumberSequenceKeypoint.new(0.5, 0.15),
    NumberSequenceKeypoint.new(1, 0.9)
})
topAccentGrad.Parent = topAccentGradient

-- V2 / LIVE dekoratif rozetleri kaldırıldı.

accMotionMultiplier = 1
-- Kullanıcının seçtiği ölçek açılış/kapanış tween'lerinden bağımsız tutulur.
-- Böylece Insert ile tekrar açıldığında slider değeri sıfırlanmaz.
menuUserScale = 1
-- Bir objede yeni animasyon başladığında önceki tween iptal edilir.
-- Böylece eski tab hover rengi, başka bir sekmeye geçtikten sonra geri yazılamaz.
local ACC_ActiveTweens = setmetatable({}, {__mode = "k"})
function smoothTween(obj, props, duration)
    if not obj then return end
    pcall(function()
        local baseDuration = duration or 0.35
        local oldTween = ACC_ActiveTweens[obj]
        if oldTween then oldTween:Cancel() end
        local tween = TweenService:Create(obj, TweenInfo.new(math.max(0.04, baseDuration * accMotionMultiplier), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
        ACC_ActiveTweens[obj] = tween
        tween.Completed:Connect(function()
            if ACC_ActiveTweens[obj] == tween then ACC_ActiveTweens[obj] = nil end
        end)
        tween:Play()
    end)
end

closeBtn = Instance.new("TextButton", topbar)
closeBtn.Name = "ACC_CloseButton"
closeBtn.Size = UDim2.new(0, 42, 0, 38)
closeBtn.Position = UDim2.new(1, -50, 0, 17)
closeBtn.BackgroundColor3 = Color3.fromRGB(42, 22, 28)
closeBtn.BackgroundTransparency = 0.12
closeBtn.Text = ""
closeBtn.TextColor3 = Color3.fromRGB(255, 132, 145)
closeBtn.TextSize = 29
closeBtn.Font = Enum.Font.GothamMedium
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 9
closeBtn:SetAttribute("IsCloseButton", true)
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 11)
closeStroke = Instance.new("UIStroke", closeBtn)
closeStroke.Color = Color3.fromRGB(255, 100, 120)
closeStroke.Transparency = 0.72
closeStroke.Thickness = 1

isClosing = false
menuScale = Instance.new("UIScale")
menuScale.Name = "ACC_MenuScale"
menuScale.Scale = menuUserScale
menuScale.Parent = mainFrame

-- Referanstaki ACC işareti: metin/emoji değil, ayrı çizgi parçalarından çizilir.
local function accLogoStroke(parent, size, position, rotation)
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.Size = size
    line.Position = position
    line.Rotation = rotation or 0
    line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    line.BorderSizePixel = 0
    line.ZIndex = 10
    line.Parent = parent
    return line
end
local accCloseMark = Instance.new("Frame")
accCloseMark.Name = "ACC_LineLogo"
accCloseMark.Size = UDim2.fromOffset(27, 29)
accCloseMark.Position = UDim2.new(0.5, 0, 0.5, 0)
accCloseMark.AnchorPoint = Vector2.new(0.5, 0.5)
accCloseMark.BackgroundTransparency = 1
accCloseMark.ZIndex = 10
accCloseMark.Parent = closeBtn
-- Referanstaki sembol: üç üst sütun, tam orta şerit, tek orta gövde ve alt kaide.
-- Keskin kenarlar referanstaki piksel formunu küçük butonda da korur.
accLogoStroke(accCloseMark, UDim2.fromOffset(4, 12), UDim2.new(0.17, 0, 0.31, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(4, 12), UDim2.new(0.50, 0, 0.31, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(4, 12), UDim2.new(0.83, 0, 0.31, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(24, 4), UDim2.new(0.50, 0, 0.52, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(4, 10), UDim2.new(0.50, 0, 0.75, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(19, 4), UDim2.new(0.50, 0, 0.95, 0), 0)
-- Üst kapaklar özellikle düz bırakıldı.
accLogoStroke(accCloseMark, UDim2.fromOffset(6, 2), UDim2.new(0.17, 0, 0.08, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(6, 2), UDim2.new(0.50, 0, 0.08, 0), 0)
accLogoStroke(accCloseMark, UDim2.fromOffset(6, 2), UDim2.new(0.83, 0, 0.08, 0), 0)

function playCloseAnimation()
    if isClosing or not screenGui.Enabled or not mainFrame.Visible then return end
    isClosing = true

    local center = UDim2.fromScale(0.5, 0.5)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.Position = center

    smoothTween(closeBtn, {BackgroundColor3 = Color3.fromRGB(75, 27, 39)}, 0.08)
    smoothTween(menuScale, {Scale = 0.035}, 0.32)
    pcall(function()
        if blurEffect then
            TweenService:Create(blurEffect, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0}):Play()
        end
    end)
    smoothTween(mainFrame, {BackgroundTransparency = 1}, 0.24)
    smoothTween(topbar, {BackgroundTransparency = 1}, 0.20)
    smoothTween(silverStroke, {Transparency = 1}, 0.18)
    if glassFrost then smoothTween(glassFrost, {BackgroundTransparency = 1}, 0.18) end
    if glassSpecular then smoothTween(glassSpecular, {BackgroundTransparency = 1}, 0.15) end
    if glassChip then smoothTween(glassChip, {BackgroundTransparency = 1}, 0.18) end

    task.delay(0.34, function()
        if not mainFrame.Parent then return end
        mainFrame.Visible = false
        mainFrame.AnchorPoint = Vector2.new(0, 0)
        mainFrame.Position = UDim2.new(0.5, -510, 0.5, -340)
        mainFrame.BackgroundTransparency = 0.015
        topbar.BackgroundTransparency = 0
        silverStroke.Transparency = 0.34
        menuScale.Scale = menuUserScale
        closeBtn.BackgroundColor3 = Color3.fromRGB(42, 22, 28)
        if glassFrost then glassFrost.BackgroundTransparency = 0.94 end
        if glassSpecular then glassSpecular.BackgroundTransparency = 0.55; glassSpecular.Position = UDim2.new(0.08, 0, 0, 92) end
        if glassChip then glassChip.BackgroundTransparency = 0.85 end
        isClosing = false
        pcall(function()
            game.StarterGui:SetCore("SendNotification", {
                Title = "ACC Hub",
                Text = "Menü gizlendi  /  INSERT ile geri aç",
                Duration = 3
            })
        end)
    end)
end

closeBtn.MouseButton1Click:Connect(playCloseAnimation)

paletteTopButton = Instance.new("TextButton", topbar)
paletteTopButton.Name = "ACC_CommandPaletteButton"
paletteTopButton.Size = UDim2.new(0, 92, 0, 30)
paletteTopButton.Position = UDim2.new(1, -200, 0, 21)
paletteTopButton.BackgroundColor3 = Color3.fromRGB(23, 31, 45)
paletteTopButton.Text = "C.B"
paletteTopButton.TextColor3 = Color3.fromRGB(175, 195, 222)
paletteTopButton.Font = Enum.Font.Code
paletteTopButton.TextSize = 10
paletteTopButton.AutoButtonColor = false
paletteTopButton.ZIndex = 9
Instance.new("UICorner", paletteTopButton).CornerRadius = UDim.new(0, 8)
paletteTopButton.MouseButton1Click:Connect(function()
    if _G.ACC_OpenCommandPalette then _G.ACC_OpenCommandPalette() end
end)
paletteTopButton.MouseEnter:Connect(function() smoothTween(paletteTopButton, {BackgroundColor3 = Color3.fromRGB(42, 59, 83)}, 0.12) end)
paletteTopButton.MouseLeave:Connect(function() smoothTween(paletteTopButton, {BackgroundColor3 = Color3.fromRGB(23, 31, 45)}, 0.14) end)
closeBtn.MouseEnter:Connect(function()
    smoothTween(closeBtn, {BackgroundColor3 = Color3.fromRGB(75, 27, 39)}, 0.14)
    smoothTween(closeStroke, {Transparency = 0.28}, 0.14)
end)
closeBtn.MouseLeave:Connect(function()
    smoothTween(closeBtn, {BackgroundColor3 = Color3.fromRGB(42, 22, 28)}, 0.16)
    smoothTween(closeStroke, {Transparency = 0.72}, 0.16)
end)

-- Küçültme düğmesi kaldırıldı; pencere tek boyutlu ana görünümde kalır.


_G.ACC_FreeDesignMode = false
dragging = false
topbar.InputBegan:Connect(function(input)
    if _G.ACC_FreeDesignMode then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
topbar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging and not _G.ACC_FreeDesignMode then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        updateBlur()
    end
end)

-- Windows'taki pencere gibi sağ alt köşeden boyutlandırma.
local resizeGrip = Instance.new("TextButton", mainFrame)
resizeGrip.Name = "ACC_ResizeGrip"
resizeGrip.Size = UDim2.fromOffset(22, 22)
resizeGrip.Position = UDim2.new(1, -2, 1, -2)
resizeGrip.AnchorPoint = Vector2.new(1, 1)
resizeGrip.BackgroundTransparency = 1
resizeGrip.BorderSizePixel = 0
-- Tutma alanı çalışır ama köşede taşan/şeffaf bir ikon görünmez.
resizeGrip.Text = ""
resizeGrip.TextTransparency = 1
resizeGrip.Font = Enum.Font.GothamBold
resizeGrip.AutoButtonColor = false
resizeGrip.ZIndex = 30

local resizing, resizeStart, resizeStartSize = false, nil, nil
resizeGrip.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    resizing = true
    resizeStart = input.Position
    resizeStartSize = mainFrame.AbsoluteSize
    input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then resizing = false end
    end)
end)
UIS.InputChanged:Connect(function(input)
    if not resizing or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end
    local delta = input.Position - resizeStart
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
    local available = viewport - mainFrame.AbsolutePosition - Vector2.new(12, 12)
    local width = math.clamp(resizeStartSize.X + delta.X, 820, math.max(820, math.min(1320, available.X)))
    local height = math.clamp(resizeStartSize.Y + delta.Y, 540, math.max(540, math.min(900, available.Y)))
    mainFrame.Size = UDim2.fromOffset(width, height)
    updateBlur()
end)

sidebarWidth = 172

tabNav = Instance.new("ScrollingFrame", mainFrame)
tabNav.Name = "ACC_Sidebar"
tabNav.Size = UDim2.new(0, sidebarWidth, 1, -114)
tabNav.Position = UDim2.new(0, 14, 0, 76)
tabNav.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
tabNav.BackgroundTransparency = 0.18
tabNav.BorderSizePixel = 0
tabNav.ZIndex = 5
tabNav.ScrollingDirection = Enum.ScrollingDirection.Y
tabNav.ScrollBarThickness = 3
tabNav.ScrollBarImageColor3 = Color3.fromRGB(115, 115, 140)
tabNav.CanvasSize = UDim2.new(0, 0, 0, 0)
tabNav.AutomaticCanvasSize = Enum.AutomaticSize.Y
tabNav.ClipsDescendants = true
registerObj(tabNav, "TopbarBG")
sideCorner = Instance.new("UICorner", tabNav)
sideCorner.CornerRadius = UDim.new(0, 13)
sideStroke = Instance.new("UIStroke", tabNav)
sideStroke.Color = Color3.fromRGB(112, 112, 112)
sideStroke.Transparency = 0.70
sideStroke.Thickness = 1
sideGlassGradient = Instance.new("UIGradient", tabNav)
sideGlassGradient.Rotation = 90
sideGlassGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(27, 27, 27)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(16, 16, 16)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 10))
})
tabLayout = Instance.new("UIListLayout", tabNav)
tabLayout.FillDirection = Enum.FillDirection.Vertical
tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabLayout.Padding = UDim.new(0, 0)
sidePadding = Instance.new("UIPadding", tabNav)
sidePadding.PaddingTop = UDim.new(0, 2)
sidePadding.PaddingBottom = UDim.new(0, 2)
sidePadding.PaddingLeft = UDim.new(0, 4)
sidePadding.PaddingRight = UDim.new(0, 4)

navCaption = Instance.new("TextLabel", tabNav)
navCaption.Name = "ACC_NavigationCaption"
navCaption.Size = UDim2.new(1, 0, 0, 16)
navCaption.BackgroundTransparency = 1
navCaption.Text = "WORKSPACE  /  PAGES"
navCaption.TextColor3 = Color3.fromRGB(94, 111, 137)
navCaption.TextSize = 9
navCaption.Font = Enum.Font.Code
navCaption.TextXAlignment = Enum.TextXAlignment.Left
navCaption.LayoutOrder = -100
navCaption.ZIndex = 6

bottomBar = Instance.new("Frame", mainFrame)
bottomBar.Name = "ACC_StatusBar"
bottomBar.Size = UDim2.new(1, -28, 0, 26)
bottomBar.Position = UDim2.new(0, 14, 1, -34)
bottomBar.BackgroundColor3 = Color3.fromRGB(15, 23, 35)
bottomBar.BackgroundTransparency = 0.16
bottomBar.BorderSizePixel = 0
bottomBar.ZIndex = 7
Instance.new("UICorner", bottomBar).CornerRadius = UDim.new(0, 7)
bottomGradient = Instance.new("UIGradient", bottomBar)
bottomGradient.Rotation = 0
bottomGradient.Color = ColorSequence.new(Color3.fromRGB(16, 22, 32), Color3.fromRGB(9, 12, 18))
bottomStroke = Instance.new("UIStroke", bottomBar)
bottomStroke.Color = Color3.fromRGB(75, 91, 116)
bottomStroke.Transparency = 0.82
bottomStroke.Thickness = 1

function makeStatusText(name, textValue, x, width, color)
    local label = Instance.new("TextLabel", bottomBar)
    label.Name = name
    label.Size = UDim2.new(0, width, 1, 0)
    label.Position = UDim2.new(0, x, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = textValue
    label.TextColor3 = color or Color3.fromRGB(125, 142, 165)
    label.TextSize = 9
    label.Font = Enum.Font.Code
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 8
    return label
end

statusUser = makeStatusText("ACC_StatusUser", "USER  /  " .. tostring(player and player.Name or "LOCAL"), 10, 190, Color3.fromRGB(160, 174, 195))
statusPlace = makeStatusText("ACC_StatusPlace", "PLACE  /  " .. tostring(game.PlaceId), 210, 220)
statusFPS = makeStatusText("ACC_StatusFPS", "FPS  /  --", 0, 90, Color3.fromRGB(135, 210, 175))
statusFPS.Position = UDim2.new(1, -100, 0, 0)
statusFPS.TextXAlignment = Enum.TextXAlignment.Right

fpsFrames, fpsElapsed = 0, 0
fpsConnection = RunService.Heartbeat:Connect(function(dt)
    fpsFrames += 1
    fpsElapsed += dt
    if fpsElapsed >= 0.5 then
        statusFPS.Text = "FPS  /  " .. tostring(math.floor(fpsFrames / math.max(fpsElapsed, 0.001)))
        fpsFrames, fpsElapsed = 0, 0
    end
end)

-- [[ ACC PANIC MODE // FPS GUARD + RESTORE ]] --
-- Roblox LocalScripts cannot force the client's global Graphics Quality slider. This guard
-- temporarily disables expensive visual effects and restores their exact prior states.
ACC_Panic = {active = false, lowTime = 0, recoverTime = 0, saved = {}, connection = nil}
ACC_SetPanicMode = function(enabled)
    if ACC_Panic.active == enabled then return end
    ACC_Panic.active = enabled
    local Lighting = game:GetService("Lighting")
    local Terrain = workspace:FindFirstChildOfClass("Terrain")
    if enabled then
        ACC_Panic.saved.globalShadows = Lighting.GlobalShadows
        ACC_Panic.saved.terrainDecoration = Terrain and Terrain.Decoration
        ACC_Panic.saved.effects = {}
        for _, obj in ipairs(Lighting:GetDescendants()) do
            if obj:IsA("PostEffect") then
                ACC_Panic.saved.effects[obj] = obj.Enabled
                pcall(function() obj.Enabled = false end)
            end
        end
        pcall(function() Lighting.GlobalShadows = false end)
        if Terrain then pcall(function() Terrain.Decoration = false end) end
        pcall(function() notify("PANİK MODU", "Performans koruması etkinleştirildi.") end)
    else
        if ACC_Panic.saved.globalShadows ~= nil then pcall(function() Lighting.GlobalShadows = ACC_Panic.saved.globalShadows end) end
        if Terrain and ACC_Panic.saved.terrainDecoration ~= nil then pcall(function() Terrain.Decoration = ACC_Panic.saved.terrainDecoration end) end
        for obj, oldEnabled in pairs(ACC_Panic.saved.effects or {}) do
            if obj and obj.Parent then pcall(function() obj.Enabled = oldEnabled end) end
        end
        ACC_Panic.saved = {}
        pcall(function() notify("PANİK MODU", "Performans normale döndü; grafik ayarları geri yüklendi.") end)
    end
end
ACC_Panic.connection = RunService.Heartbeat:Connect(function(dt)
    if not screenGui or not screenGui.Parent then return end
    local currentFPS = 1 / math.max(dt, 0.001)
    if currentFPS < 15 then
        ACC_Panic.lowTime += dt
        ACC_Panic.recoverTime = 0
        if ACC_Panic.lowTime >= 2.0 then ACC_SetPanicMode(true) end
    elseif currentFPS > 28 then
        ACC_Panic.recoverTime += dt
        ACC_Panic.lowTime = 0
        if ACC_Panic.recoverTime >= 7.0 then ACC_SetPanicMode(false) end
    else
        ACC_Panic.lowTime = math.max(0, ACC_Panic.lowTime - dt * 0.5)
        ACC_Panic.recoverTime = 0
    end
end)
screenGui.AncestryChanged:Connect(function(_, parent)
    if parent == nil then
        if fpsConnection then fpsConnection:Disconnect(); fpsConnection = nil end
        if ACC_Panic and ACC_Panic.connection then ACC_Panic.connection:Disconnect(); ACC_Panic.connection = nil end
    end
end)

contentArea = Instance.new("Frame", mainFrame)
contentArea.Name = "ACC_ContentArea"
contentArea.Size = UDim2.new(1, -(sidebarWidth + 46), 1, -126)
contentArea.Position = UDim2.new(0, sidebarWidth + 32, 0, 88)
contentArea.BackgroundTransparency = 1
contentArea.ClipsDescendants = true
contentArea.ZIndex = 5

-- [[ LAYERED DESIGN: content overlay (glass) + side overlay ]] --
sideOverlay = Instance.new("Frame")
sideOverlay.Name = "ACC_SideOverlay"
sideOverlay.Size = tabNav.Size
sideOverlay.Position = tabNav.Position
sideOverlay.BackgroundColor3 = Color3.new(1, 1, 1)
sideOverlay.BackgroundTransparency = 1
sideOverlay.BorderSizePixel = 0
sideOverlay.ZIndex = 5
-- Sidebar overlay ScrollingFrame icinde olursa UIListLayout bunu tam ekranlik bir tab gibi sayar ve butonlari asagi iter.
-- Overlay artik ana frame uzerinde ayri katmanda; tab listesinin layoutunu etkilemez.
sideOverlay.Parent = mainFrame
local sideOverlayGrad = Instance.new("UIGradient", sideOverlay)
sideOverlayGrad.Rotation = 90
sideOverlayGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 100, 160)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 30, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 50, 90))
})
sideOverlayGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.85),
    NumberSequenceKeypoint.new(0.5, 0.98),
    NumberSequenceKeypoint.new(1, 0.92)
})
sideOverlayGrad.Parent = sideOverlay
Instance.new("UICorner", sideOverlay).CornerRadius = UDim.new(0, 13)

contentOverlay = Instance.new("Frame")
contentOverlay.Name = "ACC_ContentOverlay"
contentOverlay.Size = UDim2.new(1, 0, 1, 0)
contentOverlay.BackgroundColor3 = Color3.new(1, 1, 1)
contentOverlay.BackgroundTransparency = 1
contentOverlay.BorderSizePixel = 0
contentOverlay.ZIndex = 5
contentOverlay.Parent = contentArea
local contentOverlayGrad = Instance.new("UIGradient", contentOverlay)
contentOverlayGrad.Rotation = 135
contentOverlayGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(40, 60, 95)),
    ColorSequenceKeypoint.new(0.6, Color3.fromRGB(15, 22, 35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 35, 55))
})
contentOverlayGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.92),
    NumberSequenceKeypoint.new(0.5, 0.99),
    NumberSequenceKeypoint.new(1, 0.94)
})
contentOverlayGrad.Parent = contentOverlay

tabs = {}
activeTab = nil
tabSwitchToken = 0

-- Custom tab glyphs: 20x20 vector-like line art built from UI Frames.
-- All coordinates are local to the icon holder; no glyph relies on text glyphs or emoji.
local ACC_TabGlyphShapes = {
    ["Ana Sayfa"] = { {"l",10,2,17,8},{"l",17,8,17,18},{"l",17,18,3,18},{"l",3,18,3,8},{"l",3,8,10,2},{"l",8,18,8,12},{"l",8,12,12,12},{"l",12,12,12,18} },
    ["Oyuncu"] = { {"o",10,6,3},{"l",4,19,5,15},{"l",5,15,8,12},{"l",8,12,12,12},{"l",12,12,15,15},{"l",15,15,16,19},{"l",4,19,16,19} },
    ["Ulaşım"] = { {"l",3,12,5,7},{"l",5,7,15,7},{"l",15,7,17,12},{"l",17,12,17,17},{"l",17,17,3,17},{"l",3,17,3,12},{"l",2,12,18,12},{"o",6,17,1.5},{"o",14,17,1.5} },
    ["Studio"] = { {"r",2,3,16,11},{"l",10,14,10,17},{"l",6,18,14,18},{"l",7,14,13,14} },
    ["Oyunlar"] = { {"l",4,7,7,4},{"l",7,4,13,4},{"l",13,4,16,7},{"l",16,7,16,13},{"l",16,13,13,16},{"l",13,16,7,16},{"l",7,16,4,13},{"l",4,13,4,7},{"l",7,10,13,10},{"l",10,7,10,13} },
    ["Görseller"] = { {"r",2,3,16,13},{"l",4,14,8,9},{"l",8,9,11,12},{"l",11,12,14,8},{"o",6,7,1.3} },
    ["Aimbot"] = { {"o",10,10,8},{"o",10,10,4.5},{"o",10,10,1.3},{"l",10,0.8,10,4},{"l",10,16,10,19.2},{"l",0.8,10,4,10},{"l",16,10,19.2,10} },
    ["Ayarlar"] = { {"o",10,10,4.2},{"l",10,1,10,4},{"l",10,16,10,19},{"l",1,10,4,10},{"l",16,10,19,10},{"l",3.6,3.6,5.8,5.8},{"l",14.2,14.2,16.4,16.4},{"l",3.6,16.4,5.8,14.2},{"l",14.2,5.8,16.4,3.6} },
    ["Dizayn"] = { {"l",4,15,14,5},{"l",14,5,17,2},{"l",17,2,18,3},{"l",18,3,15,6},{"l",15,6,5,16},{"l",5,16,2,18},{"l",2,18,4,15},{"l",11,8,14,11} },
    ["Oyuncular"] = { {"o",6,7,2.5},{"o",14,7,2.5},{"l",1,17,2,13},{"l",2,13,5,11},{"l",5,11,8,13},{"l",8,13,9,17},{"l",11,17,12,13},{"l",12,13,15,11},{"l",15,11,18,13},{"l",18,13,19,17} },
    ["Kullanıcılar"] = { {"o",6,5,2.4},{"o",14,5,2.4},{"l",2,16,3,12},{"l",3,12,6,10},{"l",6,10,9,12},{"l",11,12,14,10},{"l",14,10,17,12},{"l",17,12,18,16},{"l",2,16,18,16} },
    ["Mesajlar"] = { {"l",3,3,17,3},{"l",17,3,17,14},{"l",17,14,8,14},{"l",8,14,4,18},{"l",4,18,4,14},{"l",4,14,3,14},{"l",3,14,3,3},{"l",6,7,14,7},{"l",6,10,12,10} },
    ["Scriptler"] = { {"l",7,4,3,10},{"l",3,10,7,16},{"l",13,4,17,10},{"l",17,10,13,16},{"l",11,3,9,17} },
    ["Tarama"] = { {"o",8,8,5.5},{"l",12,12,18,18},{"l",4,8,12,8},{"l",8,4,8,12} },
    ["Changelogs"] = { {"l",5,2,13,2},{"l",13,2,17,6},{"l",17,6,17,18},{"l",17,18,5,18},{"l",5,18,5,2},{"l",13,2,13,6},{"l",13,6,17,6},{"l",8,10,14,10},{"l",8,13,14,13},{"l",8,16,12,16} },
    ["Gizlilik"] = { {"l",10,1,17,4},{"l",17,4,16,12},{"l",16,12,10,19},{"l",10,19,4,12},{"l",4,12,3,4},{"l",3,4,10,1},{"l",7,9,7,8},{"l",7,8,8,7},{"l",8,7,12,7},{"l",12,7,13,8},{"l",13,8,13,9},{"l",7,9,13,9},{"l",8,9,8,13},{"l",8,13,12,13},{"l",12,13,12,9} },
    ["Stil"] = { {"l",3,17,5,5},{"l",5,5,10,2},{"l",10,2,15,5},{"l",15,5,17,17},{"l",17,17,3,17},{"l",6,12,14,12},{"l",8,15,12,15} }
}

-- Fully local icon set: no emoji, Unicode characters, image assets or copied glyphs.
local function ACC_CreateTabGlyph(button, name)
    local holder = Instance.new("Frame")
    holder.Name = "ACC_CustomTabIcon"
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.fromOffset(26, 26)
    holder.Position = UDim2.new(0, 9, 0.5, -13)
    holder.ZIndex = 9
    holder.Active = false
    holder.Parent = button
    local parts = {}
    local accent = (themeData[currentTheme] and themeData[currentTheme].Accent) or Color3.fromRGB(235, 235, 245)
    local function piece(x, y, w, h, radius)
        local p = Instance.new("Frame")
        p.Name, p.BorderSizePixel, p.BackgroundColor3 = "ACC_IconPart", 0, accent
        p.Position, p.Size, p.ZIndex, p.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 9, holder
        if radius and radius > 0 then Instance.new("UICorner", p).CornerRadius = UDim.new(0, radius) end
        table.insert(parts, p)
        return p
    end
    local function dot(x, y, s) piece(x, y, s, s, math.floor(s / 2)) end
    local function line(x1, y1, x2, y2, t)
        local dx, dy = x2 - x1, y2 - y1
        local p = piece((x1 + x2) / 2, (y1 + y2) / 2, math.max(math.sqrt(dx * dx + dy * dy), t), t, math.floor(t / 2))
        p.AnchorPoint, p.Rotation = Vector2.new(0.5, 0.5), math.deg(math.atan2(dy, dx))
    end
    local function ring(x, y, w, h, t, r)
        piece(x, y, w, t, r); piece(x, y + h - t, w, t, r)
        piece(x, y, t, h, r); piece(x + w - t, y, t, h, r)
    end
    if name == "Ana Sayfa" then
        dot(8, 7, 5); dot(13, 7, 5); dot(8, 12, 5); dot(13, 12, 5)
    elseif name == "Oyuncu" then
        dot(10, 3, 6); ring(5, 11, 16, 11, 2, 6); piece(7, 15, 12, 7, 4)
    elseif name == "Ulaşım" then
        dot(4, 5, 5); line(8, 10, 14, 12, 2.5); line(11, 11, 19, 7, 2.5); line(13, 12, 20, 18, 2.5); line(13, 12, 9, 20, 2.5)
    elseif name == "Studio" then
        ring(3, 4, 20, 14, 2, 2); piece(11, 18, 4, 4, 1); piece(7, 22, 12, 2, 1)
    elseif name == "Oyunlar" then
        piece(2, 9, 22, 10, 5); piece(6, 7, 5, 4, 2); piece(15, 7, 5, 4, 2); piece(6, 13, 6, 2, 1); piece(8, 11, 2, 6, 1); dot(17, 12, 3); dot(19, 15, 3)
    elseif name == "Görseller" then
        ring(3, 4, 20, 18, 2, 2); dot(6, 7, 4); line(5, 19, 11, 13, 2); line(11, 13, 15, 17, 2); line(15, 17, 20, 11, 2)
    elseif name == "Aimbot" then
        ring(5, 5, 16, 16, 2, 8); ring(9, 9, 8, 8, 2, 4); dot(11, 11, 4); piece(11, 1, 4, 4, 1); piece(11, 21, 4, 4, 1); piece(1, 11, 4, 4, 1); piece(21, 11, 4, 4, 1)
    elseif name == "Dizayn" then
        line(5, 21, 14, 12, 3); piece(12, 8, 6, 6, 1); piece(16, 3, 6, 8, 2)
    elseif name == "Oyuncular" then
        dot(4, 4, 6); dot(16, 4, 6); ring(1, 12, 11, 9, 2, 4); ring(14, 12, 11, 9, 2, 4)
    elseif name == "Kullanıcılar" then
        dot(10, 3, 6); ring(5, 11, 16, 11, 2, 5); dot(2, 8, 4); dot(20, 8, 4)
    elseif name == "Mesajlar" then
        ring(3, 5, 20, 15, 2, 3); line(7, 19, 5, 23, 2); piece(7, 9, 12, 2, 1); piece(7, 13, 8, 2, 1)
    elseif name == "Scriptler" then
        line(9, 5, 5, 13, 2); line(5, 13, 9, 21, 2); line(17, 5, 21, 13, 2); line(21, 13, 17, 21, 2); line(15, 4, 11, 22, 2)
    elseif name == "Tarama" then
        ring(3, 3, 14, 14, 2, 7); line(15, 15, 22, 22, 3); dot(8, 8, 4)
    elseif name == "Changelogs" then
        ring(5, 3, 16, 20, 2, 2); piece(9, 8, 8, 2, 1); piece(9, 12, 8, 2, 1); piece(9, 16, 5, 2, 1)
    elseif name == "Gizlilik" then
        ring(5, 11, 16, 12, 2, 3); ring(8, 4, 10, 10, 2, 5); piece(11, 15, 4, 5, 2)
    elseif name == "Stil" then
        ring(4, 4, 18, 18, 2, 8); dot(8, 8, 3); dot(15, 8, 3); dot(8, 15, 3); piece(15, 15, 5, 5, 3)
    elseif name == "Ayarlar" then
        ring(8, 8, 10, 10, 2, 5); dot(11, 11, 4); piece(11, 2, 4, 5, 1); piece(11, 19, 4, 5, 1); piece(2, 11, 5, 4, 1); piece(19, 11, 5, 4, 1); piece(5, 5, 4, 4, 1); piece(17, 5, 4, 4, 1); piece(5, 17, 4, 4, 1); piece(17, 17, 4, 4, 1)
    else
        ring(5, 5, 16, 16, 2, 3)
    end
    return parts
end

function CreateTab(name)
    local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
    local tabBase = ACC_GetThemeColor(cfg, "UnselectedTabBtn", ACC_GetThemeColor(cfg, "TopbarBG", Color3.fromRGB(18, 18, 22)))
    local tabText = ACC_ThemeTextColor(cfg)
    local tabAccent = ACC_GetThemeColor(cfg, "Accent", Color3.fromRGB(180, 190, 210))

    local tabBtn = Instance.new("TextButton", tabNav)
    tabBtn.Name = "Nav_" .. name:gsub("%W", "")
    tabBtn.Size = UDim2.new(1, 0, 0, 42)
    tabBtn.BackgroundColor3 = tabBase
    tabBtn.BackgroundTransparency = cfg.ButtonTrans or 0
    tabBtn.Text = ""
    tabBtn.BorderSizePixel = 0
    tabBtn.AutoButtonColor = false
    tabBtn.ZIndex = 6
    local tabLabel = Instance.new("TextLabel")
    tabLabel.Name = "TabTitle"
    tabLabel.BackgroundTransparency = 1
    tabLabel.Position = UDim2.new(0, 31, 0, 0)
    tabLabel.Size = UDim2.new(1, -39, 1, 0)
    tabLabel.Font = Enum.Font.GothamMedium
    tabLabel.Text = name
    tabLabel.TextSize = 14
    tabLabel.TextColor3 = tabText
    tabLabel.TextXAlignment = Enum.TextXAlignment.Left
    tabLabel.TextYAlignment = Enum.TextYAlignment.Center
    tabLabel.TextTruncate = Enum.TextTruncate.AtEnd
    tabLabel.ZIndex = 8
    tabLabel.Active = false
    tabLabel.Parent = tabBtn
    registerObj(tabLabel, "Text")
    -- Minimal marker: one small, vertically centered dot for every tab.
    local tabDot = Instance.new("Frame")
    tabDot.Name = "TabMarker"
    tabDot.Size = UDim2.fromOffset(5, 5)
    tabDot.Position = UDim2.new(0, 16, 0.5, -2)
    tabDot.BackgroundColor3 = tabAccent
    tabDot.BorderSizePixel = 0
    tabDot.ZIndex = 9
    tabDot.Active = false
    tabDot.Parent = tabBtn
    Instance.new("UICorner", tabDot).CornerRadius = UDim.new(1, 0)
    local glyphParts = {tabDot}
    table.insert(registry.TabIcons, glyphParts)

    local tabCorner = Instance.new("UICorner", tabBtn)
    tabCorner.CornerRadius = UDim.new(0, 10)

    local tabStroke = Instance.new("UIStroke", tabBtn)
    tabStroke.Color = tabAccent
    tabStroke.Transparency = 0.86
    tabStroke.Thickness = 0.8

    local indicator = Instance.new("Frame", tabBtn)
    indicator.Name = "ActiveOutline"
    indicator.Size = UDim2.new(1, -2, 1, -2)
    indicator.Position = UDim2.new(0, 1, 0, 1)
    indicator.BackgroundTransparency = 1
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.ZIndex = 7
    local outline = Instance.new("UIStroke", indicator)
    outline.Color = tabAccent
    outline.Thickness = 0.8
    outline.Transparency = 0.32
    local indCorner = Instance.new("UICorner", indicator)
    indCorner.CornerRadius = UDim.new(0, 8)

    local scroll = Instance.new("ScrollingFrame", contentArea)
    scroll.Name = "Page_" .. name:gsub("%W", "")
    scroll.Size = UDim2.new(1, 0, 1, 0)
    scroll.Position = UDim2.new(0, 0, 0, 8)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 3
    scroll.ScrollBarImageColor3 = tabAccent
    scroll.Visible = false
    scroll.ZIndex = 6
    scroll.ClipsDescendants = true
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    registerObj(scroll, "ScrollFrames")

    local list = Instance.new("UIListLayout", scroll)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Padding = UDim.new(0, 8)
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 28)
    end)

    local tabData = {Btn = tabBtn, Label = tabLabel, Frame = scroll, Indicator = indicator, IconParts = glyphParts}
    table.insert(tabs, tabData)
    table.insert(registry.TabBtns, tabData)

    local function paintTab(state)
        local theme = themeData[currentTheme] or themeData["ϟϟ Theme"]
        local base = ACC_GetThemeColor(theme, "UnselectedTabBtn", ACC_GetThemeColor(theme, "TopbarBG", Color3.fromRGB(18, 18, 22)))
        local accent = ACC_GetThemeColor(theme, "Accent", Color3.fromRGB(180, 190, 210))
        for _, glyphPart in ipairs(glyphParts) do
            if glyphPart and glyphPart.Parent then smoothTween(glyphPart, {BackgroundColor3 = accent}, 0.16) end
        end
        local textColor = ACC_ThemeTextColor(theme)
        local selected = state == "selected"
        local hovered = state == "hover"
        local fill = selected
            and ACC_MixColor(ACC_GetThemeColor(theme, "ButtonBG", base), accent, 0.18)
            or (hovered and ACC_MixColor(base, accent, 0.12) or base)

        smoothTween(tabBtn, {
            BackgroundColor3 = fill,
            BackgroundTransparency = theme.ButtonTrans or 0
        }, 0.16)
        smoothTween(tabLabel, {TextColor3 = textColor}, 0.16)
        smoothTween(tabStroke, {
            Color = accent,
            Transparency = selected and 0.92 or (hovered and 0.58 or 0.86)
        }, 0.16)
        local outlineStroke = indicator:FindFirstChildOfClass("UIStroke")
        if outlineStroke then
            outlineStroke.Color = accent
            outlineStroke.Transparency = selected and 0.32 or 1
        end
    end

    local function selectTab()
        if activeTab == tabData then return end
        activeTab = tabData
        tabSwitchToken += 1
        for _, t in ipairs(tabs) do
            local selected = (t == tabData)
            t.Indicator.Visible = selected
            t.Btn:SetAttribute("ACC_Hovered", false)
            local stroke = t.Btn:FindFirstChildOfClass("UIStroke")
            if stroke then
                local theme = themeData[currentTheme] or themeData["ϟϟ Theme"]
                smoothTween(stroke, {
                    Color = ACC_GetThemeColor(theme, "Accent", Color3.fromRGB(180, 190, 210)),
                    Transparency = selected and 0.92 or 0.86
                }, 0.16)
            end
            local theme = themeData[currentTheme] or themeData["ϟϟ Theme"]
            local base = ACC_GetThemeColor(theme, "UnselectedTabBtn", ACC_GetThemeColor(theme, "TopbarBG", Color3.fromRGB(18, 18, 22)))
            local accent = ACC_GetThemeColor(theme, "Accent", Color3.fromRGB(180, 190, 210))
            local fill = selected
                and ACC_MixColor(ACC_GetThemeColor(theme, "ButtonBG", base), accent, 0.18)
                or base
            smoothTween(t.Btn, {
                BackgroundColor3 = fill,
                BackgroundTransparency = theme.ButtonTrans or 0
            }, 0.18)
            if t.Label and t.Label.Parent then
                smoothTween(t.Label, {TextColor3 = ACC_ThemeTextColor(theme)}, 0.18)
            end
            if t ~= tabData and t.Frame.Visible then t.Frame.Visible = false end
        end

        scroll.Visible = true
        scroll.Position = UDim2.new(0, 10, 0, 5)
        scroll.ZIndex = 6
        smoothTween(scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.28)
    end

    tabBtn.MouseButton1Click:Connect(selectTab)
    tabBtn.MouseEnter:Connect(function()
        if activeTab ~= tabData then
            tabBtn:SetAttribute("ACC_Hovered", true)
            paintTab("hover")
        end
    end)
    tabBtn.MouseLeave:Connect(function()
        tabBtn:SetAttribute("ACC_Hovered", false)
        paintTab(activeTab == tabData and "selected" or "normal")
    end)

    tabData.Select = selectTab
    tabData.Paint = paintTab
    return scroll, tabData
end

-- UI localization registry. Existing control callbacks and values are not modified by language switching.
local ACC_LocalizedObjects = {}
local ACC_Translations = {
    ["Ayarlar"] = "Settings", ["Ana Sayfa"] = "Home", ["Oyuncu"] = "Player", ["Ulaşım"] = "Travel",
    ["Studio"] = "Studio", ["Oyunlar"] = "Games", ["Grapple"] = "Grapple", ["Görseller"] = "Visuals",
    ["Aimbot"] = "Aimbot", ["Dizayn"] = "Design", ["Oyuncular"] = "Players", ["Kullanıcılar"] = "Users",
    ["Scriptler"] = "Scripts", ["Ananistan Basics"] = "Ananistan Basics", ["Stil"] = "Style", ["Menü Bilgileri"] = "Menu Information",
    ["Seçtiğin Tuşlar:"] = "Your Keybinds:", ["ACC Config Manager"] = "ACC Config Manager",
    ["Kayıtlı Configler (tıkla = yükle)"] = "Saved Configs (click to load)", ["Kaydet"] = "Save",
    ["Yükle"] = "Load", ["Sil"] = "Delete", ["Listeyi Yenile"] = "Refresh List",
    ["Auto Execute"] = "Auto Execute", ["Ekstra"] = "Extras",
    ["Executor Açılınca Hub Otomatik Çalışsın"] = "Run Hub Automatically When Executor Starts",
    ["Tüm Aimbot + ESP Kapat"] = "Disable All Aimbot + ESP",
    ["Ayarlar ve Profil Yönetimi"] = "Settings and Profile Management",
    ["Dil Ayarları"] = "Language Settings", ["Arayüz dili"] = "Interface language",
    ["Changelogs"] = "Changelogs", ["Sürüm Bilgileri"] = "Version Information",
    ["Mevcut sürüm"] = "Current Version", ["Arayüz ve gezinme"] = "Interface and Navigation",
    ["Tema ve görünüm"] = "Theme and Appearance", ["Araçlar ve sistemler"] = "Tools and Systems",
    ["Güvenlik ve kararlılık"] = "Safety and Stability",
    ["Sekmeli ACC Hub arayüzü ve animasyonlu sekme geçişleri."] = "Tabbed ACC Hub interface with animated tab transitions.",
    ["Birden fazla tema seçeneği ve arayüz dili tercihi."] = "Multiple themes and an interface language preference.",
    ["Oyuncu, ulaşım, Studio, oyun, görsel ve script araçları."] = "Player, travel, Studio, game, visual and script tools.",
    ["FPS unlocker desteği, tarama raporu ve yapılandırma araçları."] = "FPS unlocker support, scan reports and configuration tools.",
    ["Kullanıcı dizini katılımı açık rızaya bağlıdır; izin tercihi cihazda saklanabilir."] = "User directory participation requires consent; the choice can be saved on this device.",
    ["Not: Bu liste, dosyada bulunan özelliklerin özetidir; önceki sürümlere ait değişiklik geçmişi değildir."] = "Note: This summarizes features present in this file; it is not a historical list of changes from earlier versions.",
    ["Türkçe"] = "Turkish", ["İngilizce"] = "English"
}
local function ACC_Localize(text)
    if ACC_Language ~= "English" then return text end
    local leading, body = tostring(text):match("^(%s*)(.*)$")
    return leading .. (ACC_Translations[body] or body)
end
local function ACC_RegisterLocalized(object, original)
    table.insert(ACC_LocalizedObjects, {object = object, original = tostring(original or "")})
    object.Text = ACC_Localize(original)
end
local function ACC_ApplyLanguage(language)
    ACC_Language = language == "English" and "English" or "Türkçe"
    for _, item in ipairs(ACC_LocalizedObjects) do
        if item.object and item.object.Parent then item.object.Text = ACC_Localize(item.original) end
    end
    pcall(function() if writefile then writefile(ACC_LANGUAGE_FILE, ACC_Language) end end)
    if _G.ACC_ApplyTabLanguage then _G.ACC_ApplyTabLanguage() end
end

-- Reset registry on each load to avoid stale controls from the previous GUI.
ACC_ControlRegistry = {}
-- Config yüklemesinde oyun içindeki değer kadar kontrolün kendi görünümü de güncellenir.
ACC_ControlUpdaters = ACC_ControlUpdaters or {}
ACC_SliderUpdaters = ACC_SliderUpdaters or {}
ACC_ColorUpdaters = ACC_ColorUpdaters or {}
function ACC_SyncControl(name, value)
    local updater = ACC_ControlUpdaters[tostring(name)]
    if updater then pcall(updater, value) end
end
function ACC_SyncSlider(name, value)
    local updater = ACC_SliderUpdaters[tostring(name)]
    if updater then pcall(updater, value) end
end
function ACC_SyncColor(name, value)
    local updater = ACC_ColorUpdaters[tostring(name)]
    if updater then pcall(updater, value) end
end
function AddButton(parent, text, callback)
    table.insert(ACC_ControlRegistry, {kind = "Button", name = tostring(text), callback = callback, parent = parent})
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -12, 0, 46)
    btn.BackgroundColor3 = Color3.fromRGB(17, 21, 29)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 7
    btn.LayoutOrder = #parent:GetChildren()
    registerObj(btn, "ButtonBG")
    
    local cornerBtn = Instance.new("UICorner", btn)
    cornerBtn.CornerRadius = UDim.new(0, 12)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Color3.fromRGB(92, 112, 143)
    stroke.Transparency = 0.58
    stroke.Thickness = 1.1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    local accent = Instance.new("Frame", btn)
    accent.Size = UDim2.new(0, 3, 0, 18)
    accent.Position = UDim2.new(0, 7, 0.5, -9)
    accent.BackgroundColor3 = Color3.fromRGB(175, 190, 255)
    accent.BackgroundTransparency = 0.78
    accent.BorderSizePixel = 0
    accent.ZIndex = 8
    local accentCorner = Instance.new("UICorner", accent)
    accentCorner.CornerRadius = UDim.new(1, 0)
    
    local label = Instance.new("TextLabel", btn)
    label.Size = UDim2.new(1, -12, 1, 0)
    label.Position = UDim2.new(0, 17, 0, 0)
    label.BackgroundTransparency = 1
    label.BackgroundColor3 = Color3.new(0, 0, 0)
    ACC_RegisterLocalized(label, text)
    label.TextColor3 = Color3.fromRGB(224, 231, 243)
    label.TextSize = 16
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextStrokeTransparency = 1
    label.ZIndex = 8
    registerObj(label, "Text")
    
    local isHovered = false
    btn.MouseEnter:Connect(function()
        isHovered = true
        btn:SetAttribute("ACC_Hovered", true)
        local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
        local base = (cfg and cfg.ButtonBG) or Color3.fromRGB(17, 21, 29)
        smoothTween(btn, {BackgroundColor3 = base:Lerp(Color3.fromRGB(125, 125, 125), 0.22)}, 0.12)
        smoothTween(stroke, {Transparency = 0.12, Color = (cfg and cfg.Accent) or Color3.fromRGB(185, 195, 255)}, 0.12)
        smoothTween(accent, {BackgroundTransparency = 0.05, Size = UDim2.new(0, 3, 0, 24), Position = UDim2.new(0, 7, 0.5, -12)}, 0.12)
    end)
    btn.MouseLeave:Connect(function()
        isHovered = false
        btn:SetAttribute("ACC_Hovered", false)
        local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
        smoothTween(btn, {
            BackgroundColor3 = (cfg and cfg.ButtonBG) or Color3.fromRGB(17, 21, 29),
            BackgroundTransparency = (cfg and cfg.ButtonTrans) or 0
        }, 0.16)
        smoothTween(stroke, {Transparency = 0.58, Color = Color3.fromRGB(92, 112, 143)}, 0.16)
        smoothTween(accent, {BackgroundTransparency = 0.78, Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 7, 0.5, -9)}, 0.16)
    end)
    btn.MouseButton1Down:Connect(function() smoothTween(btn, {Size = UDim2.new(1, -14, 0, 42)}, 0.08) end)
    btn.MouseButton1Up:Connect(function() smoothTween(btn, {Size = UDim2.new(1, -12, 0, 46)}, 0.1) end)
    btn.MouseButton1Click:Connect(function() pcall(callback) end)
    return btn
end

function AddToggle(parent, text, defaultState, callback)
    table.insert(ACC_ControlRegistry, {kind = "Toggle", name = tostring(text), callback = callback, parent = parent})
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 38)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.ZIndex = 7
    frame.LayoutOrder = #parent:GetChildren()
    registerObj(frame, "ButtonBG")
    
    local cornerFrame = Instance.new("UICorner", frame)
    cornerFrame.CornerRadius = UDim.new(0, 10)
    local frameStroke = Instance.new("UIStroke", frame)
    frameStroke.Color = Color3.fromRGB(100, 105, 128)
    frameStroke.Transparency = 0.62
    frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.BackgroundColor3 = Color3.new(0, 0, 0)
    ACC_RegisterLocalized(label, text)
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 15
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextStrokeTransparency = 1
    label.ZIndex = 8
    registerObj(label, "Text")

    local togBg = Instance.new("Frame", frame)
    togBg.Size = UDim2.new(0, 45, 0, 22)
    togBg.Position = UDim2.new(1, -55, 0.5, -11)
    -- Kapalı durumda gri ray her zaman görünür; tema register edilmez (griye ezilmesin)
    togBg.BackgroundColor3 = defaultState and Color3.fromRGB(80, 220, 80) or Color3.fromRGB(90, 90, 98)
    togBg.BackgroundTransparency = 0
    togBg:SetAttribute("IsToggleBg", true)
    togBg:SetAttribute("ToggleActive", defaultState == true)
    togBg.ZIndex = 7
    -- registerObj(togBg, "ButtonBG") -- bilinçli: tema sweep toggle rayını bozmasın
    
    local togCorner = Instance.new("UICorner", togBg)
    togCorner.CornerRadius = UDim.new(0, 11)

    local togCircle = Instance.new("Frame", togBg)
    togCircle.Size = UDim2.new(0, 18, 0, 18)
    togCircle.Position = UDim2.new(defaultState and 0.55 or 0.05, 0, 0.5, -9)
    togCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    togCircle.BackgroundTransparency = 0
    togCircle.ZIndex = 8
    local circleCorner = Instance.new("UICorner", togCircle)
    circleCorner.CornerRadius = UDim.new(0, 9)

    local btn = Instance.new("TextButton", frame)
    btn.Size = UDim2.new(1,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 8

    local state = defaultState
    local function UpdateVis()
        pcall(function()
            local activeColor = (currentTheme == "Custom Designer") and themeData["Custom Designer"].Accent
                             or (currentTheme == "Kırmızı theme" or currentTheme == "Bloodlust") and Color3.fromRGB(255, 50, 50) 
                             or (currentTheme == "Yeşil theme" or currentTheme == "Matrix" or currentTheme == "Toxic Waste" or currentTheme == "Minecraft") and Color3.fromRGB(50, 255, 50)
                             or (currentTheme == "Cyberpunk") and Color3.fromRGB(255, 243, 0)
                             or (currentTheme == "Space Void" or currentTheme == "Ocean Deep") and Color3.fromRGB(0, 190, 255)
                             or (currentTheme == "Sakura") and Color3.fromRGB(255, 170, 200)
                             or (currentTheme == "Half-Life") and Color3.fromRGB(247, 134, 14)
                             or (currentTheme == "Desert Gold" or currentTheme == "Midnight Gold") and Color3.fromRGB(218, 165, 32)
                             or Color3.fromRGB(80, 220, 80)
            
            togBg:SetAttribute("ToggleActive", state)
            TweenService:Create(togBg, TweenInfo.new(0.2), {BackgroundColor3 = state and activeColor or Color3.fromRGB(90, 90, 98)}):Play()
            TweenService:Create(togCircle, TweenInfo.new(0.2), {Position = UDim2.new(state and 0.55 or 0.05, 0, 0.5, -9)}):Play()
        end)
    end

    btn.MouseButton1Click:Connect(function()
        state = not state
        UpdateVis()
        pcall(function() callback(state) end)
    end)
    btn.MouseEnter:Connect(function()
        frame:SetAttribute("ACC_Hovered", true)
        local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
        local base = (cfg and cfg.ButtonBG) or Color3.fromRGB(35, 35, 50)
        smoothTween(frame, {BackgroundColor3 = base:Lerp(Color3.fromRGB(125, 125, 125), 0.2)}, 0.12)
        smoothTween(frameStroke, {Transparency = 0.16, Color = (cfg and cfg.Accent) or Color3.fromRGB(145, 165, 205)}, 0.12)
    end)
    btn.MouseLeave:Connect(function()
        frame:SetAttribute("ACC_Hovered", false)
        local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
        smoothTween(frame, {BackgroundColor3 = (cfg and cfg.ButtonBG) or Color3.fromRGB(35, 35, 50)}, 0.16)
        smoothTween(frameStroke, {Transparency = 0.62, Color = Color3.fromRGB(100, 105, 128)}, 0.16)
    end)

    local updateControl = function(forceState)
        if forceState ~= nil then state = forceState end
        UpdateVis()
    end
    ACC_ControlUpdaters[tostring(text)] = updateControl
    -- İlk yüklemede kapalı switch rayını doğru renkte çiz
    UpdateVis()
    return updateControl
end

-- Referanstaki düzeni koruyan tema uyumlu renk seçici.
colorPickerFrame = Instance.new("Frame", screenGui)
colorPickerFrame.Name = "ACC_ColorPicker"
colorPickerFrame.Size = UDim2.fromOffset(510, 390)
colorPickerFrame.Position = UDim2.new(0.5, -255, 0.5, -195)
colorPickerFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 29)
colorPickerFrame.Visible = false
colorPickerFrame.ZIndex = 100
colorPickerFrame.Active = true
registerObj(colorPickerFrame, "TopbarBG")
Instance.new("UICorner", colorPickerFrame).CornerRadius = UDim.new(0, 12)
local pickerStroke = Instance.new("UIStroke", colorPickerFrame)
pickerStroke.Color = Color3.fromRGB(116, 143, 184)
pickerStroke.Transparency = 0.35

local pTitle = Instance.new("TextLabel", colorPickerFrame)
pTitle.Size = UDim2.new(1, -50, 0, 38)
pTitle.Position = UDim2.fromOffset(16, 0)
pTitle.BackgroundTransparency = 1
pTitle.Text = "RENK SEÇİCİ"
pTitle.TextColor3 = Color3.fromRGB(240, 244, 255)
pTitle.TextSize = 15
pTitle.Font = Enum.Font.GothamBold
pTitle.TextXAlignment = Enum.TextXAlignment.Left
pTitle.ZIndex = 101
local pSub = Instance.new("TextLabel", colorPickerFrame)
pSub.Size = UDim2.new(1, -50, 0, 18)
pSub.Position = UDim2.fromOffset(16, 28)
pSub.BackgroundTransparency = 1
pSub.Text = "alan: ton / doygunluk / parlaklık  •  son 6 renk saklanır"
pSub.TextColor3 = Color3.fromRGB(140, 158, 187)
pSub.TextSize = 10
pSub.Font = Enum.Font.Gotham
pSub.TextXAlignment = Enum.TextXAlignment.Left
pSub.ZIndex = 101
local closeColorBtn = Instance.new("TextButton", colorPickerFrame)
closeColorBtn.Size = UDim2.fromOffset(34, 34)
closeColorBtn.Position = UDim2.new(1, -42, 0, 4)
closeColorBtn.BackgroundTransparency = 1
closeColorBtn.Text = "×"
closeColorBtn.TextColor3 = Color3.fromRGB(255, 145, 155)
closeColorBtn.Font = Enum.Font.GothamBold
closeColorBtn.TextSize = 25
closeColorBtn.ZIndex = 102
closeColorBtn.MouseButton1Click:Connect(function() colorPickerFrame.Visible = false end)

local colorArea = Instance.new("TextButton", colorPickerFrame)
colorArea.Size = UDim2.fromOffset(294, 218)
colorArea.Position = UDim2.fromOffset(16, 58)
colorArea.Text = ""
colorArea.AutoButtonColor = false
colorArea.BorderSizePixel = 0
colorArea.ZIndex = 101
Instance.new("UICorner", colorArea).CornerRadius = UDim.new(0, 8)
local areaHue = Instance.new("UIGradient", colorArea)
areaHue.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
local areaShade = Instance.new("Frame", colorArea)
areaShade.Size = UDim2.fromScale(1, 1)
areaShade.BackgroundColor3 = Color3.new(0, 0, 0)
areaShade.BorderSizePixel = 0
areaShade.ZIndex = 102
Instance.new("UICorner", areaShade).CornerRadius = UDim.new(0, 8)
local shadeGradient = Instance.new("UIGradient", areaShade)
shadeGradient.Rotation = 90
shadeGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)
})
local saturationShade = Instance.new("Frame", colorArea)
saturationShade.Size = UDim2.fromScale(1, 1)
saturationShade.BackgroundColor3 = Color3.new(1, 1, 1)
saturationShade.BorderSizePixel = 0
saturationShade.ZIndex = 103
Instance.new("UICorner", saturationShade).CornerRadius = UDim.new(0, 8)
local satGradient = Instance.new("UIGradient", saturationShade)
satGradient.Rotation = 0
satGradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1))
satGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)
})
local colorCursor = Instance.new("Frame", colorArea)
colorCursor.Size = UDim2.fromOffset(12, 12)
colorCursor.AnchorPoint = Vector2.new(0.5, 0.5)
colorCursor.BackgroundTransparency = 1
colorCursor.BorderSizePixel = 0
colorCursor.ZIndex = 105
Instance.new("UICorner", colorCursor).CornerRadius = UDim.new(1, 0)
local cursorStroke = Instance.new("UIStroke", colorCursor)
cursorStroke.Color = Color3.new(1, 1, 1)
cursorStroke.Thickness = 2

local hueBar = Instance.new("TextButton", colorPickerFrame)
hueBar.Size = UDim2.fromOffset(294, 18)
hueBar.Position = UDim2.fromOffset(16, 286)
hueBar.Text = ""
hueBar.AutoButtonColor = false
hueBar.BorderSizePixel = 0
hueBar.ZIndex = 101
Instance.new("UICorner", hueBar).CornerRadius = UDim.new(0, 6)
local hueGradient = Instance.new("UIGradient", hueBar)
hueGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
})
local hueCursor = Instance.new("Frame", hueBar)
hueCursor.Size = UDim2.fromOffset(6, 24)
hueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
hueCursor.Position = UDim2.new(0, 0, 0.5, 0)
hueCursor.BackgroundColor3 = Color3.new(1, 1, 1)
hueCursor.BorderSizePixel = 0
hueCursor.ZIndex = 104
Instance.new("UICorner", hueCursor).CornerRadius = UDim.new(0, 3)

local preview = Instance.new("Frame", colorPickerFrame)
preview.Size = UDim2.fromOffset(154, 84)
preview.Position = UDim2.fromOffset(330, 58)
preview.BackgroundColor3 = Color3.new(1, 0, 0)
preview.BorderSizePixel = 0
preview.ZIndex = 101
Instance.new("UICorner", preview).CornerRadius = UDim.new(0, 8)
local previewStroke = Instance.new("UIStroke", preview)
previewStroke.Color = Color3.fromRGB(215, 225, 245)
previewStroke.Transparency = 0.3
local previewCaption = Instance.new("TextLabel", colorPickerFrame)
previewCaption.Size = UDim2.fromOffset(154, 18)
previewCaption.Position = UDim2.fromOffset(330, 145)
previewCaption.BackgroundTransparency = 1
previewCaption.Text = "GEÇERLİ RENK"
previewCaption.TextColor3 = Color3.fromRGB(180, 194, 220)
previewCaption.TextSize = 9
previewCaption.Font = Enum.Font.GothamBold
previewCaption.TextXAlignment = Enum.TextXAlignment.Left
previewCaption.ZIndex = 101

local function pickerField(labelText, y)
    local label = Instance.new("TextLabel", colorPickerFrame)
    label.Size = UDim2.fromOffset(54, 22)
    label.Position = UDim2.fromOffset(330, y)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(174, 190, 218)
    label.TextSize = 10
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 101
    local box = Instance.new("TextBox", colorPickerFrame)
    box.Size = UDim2.fromOffset(92, 26)
    box.Position = UDim2.fromOffset(392, y - 2)
    box.BackgroundColor3 = Color3.fromRGB(27, 33, 46)
    box.BorderSizePixel = 0
    box.TextColor3 = Color3.fromRGB(236, 241, 255)
    box.TextSize = 11
    box.Font = Enum.Font.GothamMedium
    box.ClearTextOnFocus = false
    box.ZIndex = 101
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    return box
end
local redBox = pickerField("KIRMIZI", 176)
local greenBox = pickerField("YEŞİL", 208)
local blueBox = pickerField("MAVİ", 240)
local hexBox = pickerField("HEX", 272)

local presetLabel = Instance.new("TextLabel", colorPickerFrame)
presetLabel.Size = UDim2.fromOffset(294, 17)
presetLabel.Position = UDim2.fromOffset(16, 312)
presetLabel.BackgroundTransparency = 1
presetLabel.Text = "HAZIR RENKLER"
presetLabel.TextColor3 = Color3.fromRGB(180, 194, 220)
presetLabel.TextSize = 9
presetLabel.Font = Enum.Font.GothamBold
presetLabel.TextXAlignment = Enum.TextXAlignment.Left
presetLabel.ZIndex = 101
local recentLabel = Instance.new("TextLabel", colorPickerFrame)
recentLabel.Size = UDim2.fromOffset(154, 17)
recentLabel.Position = UDim2.fromOffset(330, 312)
recentLabel.BackgroundTransparency = 1
recentLabel.Text = "SON 6 RENK"
recentLabel.TextColor3 = Color3.fromRGB(180, 194, 220)
recentLabel.TextSize = 9
recentLabel.Font = Enum.Font.GothamBold
recentLabel.TextXAlignment = Enum.TextXAlignment.Left
recentLabel.ZIndex = 101

local applyPickedColorCallback = nil
local pickerState = {h = 0, s = 1, v = 1, dragging = nil}
local pickerLastCallback = 0
local recentColors = {}
local recentButtons = {}
local function colorToHex(color)
    return string.format("#%02X%02X%02X", math.floor(color.R * 255 + .5), math.floor(color.G * 255 + .5), math.floor(color.B * 255 + .5))
end
local function refreshRecent()
    for i, button in ipairs(recentButtons) do
        button.BackgroundColor3 = recentColors[i] or Color3.fromRGB(38, 45, 60)
        button.BackgroundTransparency = recentColors[i] and 0 or 0.45
    end
end
local function refreshPicker(color, notifyCallback)
    pickerState.h, pickerState.s, pickerState.v = Color3.toHSV(color)
    colorArea.BackgroundColor3 = Color3.fromHSV(pickerState.h, 1, 1)
    colorCursor.Position = UDim2.new(pickerState.s, 0, 1 - pickerState.v, 0)
    hueCursor.Position = UDim2.new(pickerState.h, 0, 0.5, 0)
    preview.BackgroundColor3 = color
    redBox.Text = tostring(math.floor(color.R * 255 + .5))
    greenBox.Text = tostring(math.floor(color.G * 255 + .5))
    blueBox.Text = tostring(math.floor(color.B * 255 + .5))
    hexBox.Text = colorToHex(color)
    -- Tasarım temasını her mouse pikselinde yüzlerce tween ile yeniden çizme.
    -- Seçici yine canlı görünür; ağır dış callback en fazla saniyede 12 kez çalışır.
    local now = os.clock()
    if notifyCallback and applyPickedColorCallback and (not pickerState.dragging or now - pickerLastCallback >= 0.08) then
        pickerLastCallback = now
        applyPickedColorCallback(color)
    end
end
local function selectPickerColor(color, remember)
    if remember then
        for i = #recentColors, 1, -1 do
            if colorToHex(recentColors[i]) == colorToHex(color) then table.remove(recentColors, i) end
        end
        table.insert(recentColors, 1, color)
        while #recentColors > 6 do table.remove(recentColors) end
        refreshRecent()
    end
    refreshPicker(color, true)
end
local function parsePickerFields()
    local r, g, b = tonumber(redBox.Text), tonumber(greenBox.Text), tonumber(blueBox.Text)
    if r and g and b then selectPickerColor(Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255)), true) end
end
for _, box in ipairs({redBox, greenBox, blueBox}) do box.FocusLost:Connect(parsePickerFields) end
hexBox.FocusLost:Connect(function()
    local hex = hexBox.Text:gsub("#", "")
    if #hex == 6 then
        local r, g, b = tonumber(hex:sub(1,2), 16), tonumber(hex:sub(3,4), 16), tonumber(hex:sub(5,6), 16)
        if r and g and b then selectPickerColor(Color3.fromRGB(r, g, b), true) end
    end
end)
local presets = {Color3.fromRGB(255,255,255), Color3.fromRGB(0,0,0), Color3.fromRGB(255,60,70), Color3.fromRGB(255,151,48), Color3.fromRGB(255,232,55), Color3.fromRGB(59,220,95), Color3.fromRGB(38,184,255), Color3.fromRGB(82,92,255), Color3.fromRGB(191,75,255), Color3.fromRGB(255,105,184)}
for i, color in ipairs(presets) do
    local b = Instance.new("TextButton", colorPickerFrame)
    b.Size = UDim2.fromOffset(25, 25)
    b.Position = UDim2.fromOffset(16 + ((i - 1) % 10) * 29, 336)
    b.BackgroundColor3 = color
    b.BackgroundTransparency = 0
    b.Text = ""
    b.BorderSizePixel = 0
    b.ZIndex = 101
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    -- Bazı executor/theme kombinasyonları TextButton'ın kendi rengini griye çekiyor.
    -- Ayrı Frame swatch gerçek RGB rengini sabit tutar.
    b.ClipsDescendants = true
    local swatch = Instance.new("Frame", b)
    swatch.Name = "ACC_PresetSwatch"
    swatch.Size = UDim2.fromScale(1, 1)
    swatch.BackgroundColor3 = color
    swatch.BorderSizePixel = 0
    swatch.ZIndex = 102
    Instance.new("UICorner", swatch).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(function() selectPickerColor(color, true) end)
end
for i = 1, 6 do
    local b = Instance.new("TextButton", colorPickerFrame)
    b.Size = UDim2.fromOffset(22, 22)
    b.Position = UDim2.fromOffset(330 + (i - 1) * 26, 336)
    b.Text = ""
    b.BorderSizePixel = 0
    b.ZIndex = 101
    b.BackgroundColor3 = Color3.fromRGB(38, 45, 60)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(function() if recentColors[i] then selectPickerColor(recentColors[i], false) end end)
    recentButtons[i] = b
end
local function dragPicker(kind, input)
    local pos = input.Position
    if kind == "area" then
        local x = math.clamp((pos.X - colorArea.AbsolutePosition.X) / colorArea.AbsoluteSize.X, 0, 1)
        local y = math.clamp((pos.Y - colorArea.AbsolutePosition.Y) / colorArea.AbsoluteSize.Y, 0, 1)
        pickerState.s, pickerState.v = x, 1 - y
    else
        pickerState.h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
    end
    selectPickerColor(Color3.fromHSV(pickerState.h, pickerState.s, pickerState.v), false)
end
colorArea.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then pickerState.dragging = "area"; dragPicker("area", input) end
end)
hueBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then pickerState.dragging = "hue"; dragPicker("hue", input) end
end)
UIS.InputChanged:Connect(function(input)
    if pickerState.dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then dragPicker(pickerState.dragging, input) end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local wasDragging = pickerState.dragging
        pickerState.dragging = nil
        if wasDragging then selectPickerColor(Color3.fromHSV(pickerState.h, pickerState.s, pickerState.v), false) end
    end
end)

function AddColorPicker(parent, text, defaultColor, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 38)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.ZIndex = 7
    frame.LayoutOrder = #parent:GetChildren()
    registerObj(frame, "ButtonBG")
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, -66, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 15
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.ZIndex = 8
    registerObj(label, "Text")
    local cBtn = Instance.new("TextButton", frame)
    cBtn.Size = UDim2.fromOffset(39, 24)
    cBtn.Position = UDim2.new(1, -49, 0.5, -12)
    cBtn.BackgroundColor3 = defaultColor
    cBtn.Text = ""
    cBtn.BorderSizePixel = 0
    cBtn.ZIndex = 8
    Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 6)
    local cStroke = Instance.new("UIStroke", cBtn)
    cStroke.Color = Color3.fromRGB(230, 235, 250)
    cStroke.Transparency = 0.35
    cBtn.MouseButton1Click:Connect(function()
        colorPickerFrame.Visible = true
        pTitle.Text = tostring(text):upper()
        applyPickedColorCallback = function(col) cBtn.BackgroundColor3 = col; callback(col) end
        refreshPicker(cBtn.BackgroundColor3, false)
    end)
    local updateColor = function(col) if typeof(col) == "Color3" then cBtn.BackgroundColor3 = col end end
    ACC_ColorUpdaters[tostring(text)] = updateColor
    return updateColor
end

function AddTextBox(parent, placeholder, callback)
    local box = Instance.new("TextBox", parent)
    box.Size = UDim2.new(1, -10, 0, 35)
    box.BackgroundColor3 = Color3.fromRGB(18, 18, 23)
    box.TextColor3 = Color3.fromRGB(220, 220, 240)
    box.PlaceholderText = placeholder
    box.Text = ""
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 15
    box.ClearTextOnFocus = false
    box.ZIndex = 7
    box.LayoutOrder = #parent:GetChildren()
    box.TextStrokeTransparency = 1
    registerObj(box, "ButtonBG")
    registerObj(box, "Text")
    
    local boxCorner = Instance.new("UICorner", box)
    boxCorner.CornerRadius = UDim.new(0, 10)
    local boxStroke = Instance.new("UIStroke", box)
    boxStroke.Color = Color3.fromRGB(100, 105, 128)
    boxStroke.Transparency = 0.58
    boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    box.Focused:Connect(function()
        smoothTween(boxStroke, {Transparency = 0.05, Color = Color3.fromRGB(185, 195, 255)}, 0.15)
        smoothTween(box, {BackgroundColor3 = Color3.fromRGB(28, 29, 38)}, 0.15)
    end)
    box.FocusLost:Connect(function()
        smoothTween(boxStroke, {Transparency = 0.58, Color = Color3.fromRGB(100, 105, 128)}, 0.15)
        smoothTween(box, {BackgroundColor3 = Color3.fromRGB(18, 18, 23)}, 0.15)
    end)
    box.FocusLost:Connect(function() pcall(function() callback(box.Text) end) end)
    return box
end

function AddSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 58)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    frame.ZIndex = 7
    frame.LayoutOrder = #parent:GetChildren()
    registerObj(frame, "ButtonBG")
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    local frameStroke = Instance.new("UIStroke", frame)
    frameStroke.Color = Color3.fromRGB(100, 105, 128)
    frameStroke.Transparency = 0.62
    frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(0.55, 0, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 2)
    label.BackgroundTransparency = 1
    label.BackgroundColor3 = Color3.new(0, 0, 0)
    label.Text = text
    label.TextColor3 = Color3.fromRGB(220, 220, 240)
    label.TextSize = 14
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextStrokeTransparency = 1
    label.ZIndex = 8
    registerObj(label, "Text")

    local valueBox = Instance.new("TextBox", frame)
    valueBox.Size = UDim2.new(0, 70, 0, 20)
    valueBox.Position = UDim2.new(1, -80, 0, 2)
    valueBox.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    valueBox.TextColor3 = Color3.fromRGB(220, 220, 240)
    valueBox.Text = tostring(math.floor(default * 100) / 100)
    valueBox.TextSize = 14
    valueBox.Font = Enum.Font.GothamMedium
    valueBox.ClearTextOnFocus = false
    valueBox.ZIndex = 8
    valueBox.TextStrokeTransparency = 1
    Instance.new("UICorner", valueBox).CornerRadius = UDim.new(0, 4)
    registerObj(valueBox, "ButtonBG")
    registerObj(valueBox, "Text")

    local sliderBg = Instance.new("Frame", frame)
    sliderBg.Size = UDim2.new(1, -20, 0, 5)
    sliderBg.Position = UDim2.new(0, 10, 1, -16)
    sliderBg.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
    sliderBg.ZIndex = 7
    Instance.new("UICorner", sliderBg).CornerRadius = UDim.new(0, 3)

    local sliderFill = Instance.new("Frame", sliderBg)
    sliderFill.Size = UDim2.new(math.clamp((default - min) / (max - min), 0, 1), 0, 1, 0)
    sliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sliderFill.ZIndex = 8
    registerObj(sliderFill, "Accent")
    Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(0, 3)

    local sliderBtn = Instance.new("TextButton", sliderBg)
    sliderBtn.Size = UDim2.new(0, 14, 0, 14)
    sliderBtn.Position = UDim2.new(math.clamp((default - min) / (max - min), 0, 1), -7, 0.5, -7)
    sliderBtn.BackgroundColor3 = Color3.new(1,1,1)
    sliderBtn.Text = ""
    sliderBtn.ZIndex = 9
    Instance.new("UICorner", sliderBtn).CornerRadius = UDim.new(0, 7)

    local current = default
    local function applyVisual(val)
        current = val
        local pos = math.clamp((val - min) / (max - min), 0, 1)
        sliderFill.Size = UDim2.new(pos, 0, 1, 0)
        sliderBtn.Position = UDim2.new(pos, -7, 0.5, -7)
        valueBox.Text = tostring(math.floor(val * 100 + 0.5) / 100)
    end

    local function setFromVal(val, fire)
        val = math.clamp(tonumber(val) or current, min, max)
        applyVisual(val)
        if fire ~= false and callback then callback(val) end
    end

    local function update(input)
        local pos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        local val = min + (max - min) * pos
        setFromVal(val, true)
    end

    local dragging = false
    sliderBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    valueBox.FocusLost:Connect(function(enter)
        setFromVal(valueBox.Text, true)
    end)

    local updateSlider = function(val)
        setFromVal(val, false)
    end
    ACC_SliderUpdaters[tostring(text)] = updateSlider
    return updateSlider, frame
end


function AddLabel(parent, text, tall)
    local box = Instance.new("TextLabel", parent)
    box.Size = UDim2.new(1, 0, 0, tall and 60 or 28)
    box.BackgroundTransparency = 1
    box.BackgroundColor3 = Color3.new(0, 0, 0)
    ACC_RegisterLocalized(box, " " .. text)
    box.TextColor3 = Color3.fromRGB(200, 200, 220)
    box.TextSize = 15
    box.Font = Enum.Font.GothamBold
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextStrokeTransparency = 1
    box.ZIndex = 7
    box.LayoutOrder = #parent:GetChildren()
    registerObj(box, "Text")
    
    if tall then 
        box.TextYAlignment = Enum.TextYAlignment.Top
        box.TextWrapped = true
    end
    return box
end


-- ═══════════════════════════════════════════
-- ANANISTAN AIMBOT — register-safe (single table)
-- ═══════════════════════════════════════════
AA = {
    silentAim = false, wallhack = false, aimLock = false, triggerBot = false,
    aimLockKey = Enum.UserInputType.MouseButton2, triggerKey = Enum.KeyCode.V,
    aimLockMode = "hold", triggerMode = "toggle",
    ignoreDead = true, ignoreFriends = false, ignoreTeam = false, ignoreNames = "",
    targetPart = "Head", lockMethod = "Mouse",
    stickyTarget = nil, stickyUntil = 0,
    fov = 120,
    prediction = false,
    predictionAmount = 0.12,
    smartCalc = false, -- Akıllı Hesaplama (AI Prediction ile karşılıklı dışlayıcı)
    aimPartRandomizer = false,
    autoAimPart = false,
    wallCheck = false, -- AIMBOT duvar kontrolü
    -- Script açıldığında FOV çemberi gizli kalır; Aimbot sekmesinden açılabilir.
    fovVisible = false,
    fovColor = Color3.fromRGB(65, 190, 255),
    fovThickness = 1.5,
    fovTransparency = 0.18,
    hold = {aimLock = false, triggerBot = false},
    loopConn = nil, silentSetup = false, triggerCd = 0, settingKey = false,
    _smartHistory = {}, -- UserId -> {positions, lastSeen}
    _randomPartTimer = 0,
}

function AA.sync() end

-- FOV HUD: seçilen Aim FOV değeri ekranın tam ortasında çember olarak görünür.
-- Drawing API yoksa diğer aimbot özellikleri çalışmaya devam eder; HUD sadece kapalı kalır.
pcall(function()
    if _G.ACCFovCircle then _G.ACCFovCircle:Remove() end
end)
function AA.ensureFovCircle()
    if AA.fovCircle then return AA.fovCircle end
    local ok, circle = pcall(function()
        if not Drawing or type(Drawing.new) ~= "function" then return nil end
        local item = Drawing.new("Circle")
        item.Filled = false
        item.NumSides = 96
        item.Visible = false
        return item
    end)
    if ok and circle then
        AA.fovCircle = circle
        _G.ACCFovCircle = circle
    end
    return AA.fovCircle
end
function AA.updateFovCircle()
    local circle = AA.ensureFovCircle()
    local camera = workspace.CurrentCamera
    if not circle or not camera then return end
    local viewport = camera.ViewportSize
    circle.Position = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    circle.Radius = math.max(1, tonumber(AA.fov) or 120)
    circle.Color = AA.fovColor or Color3.fromRGB(65, 190, 255)
    circle.Thickness = math.clamp(tonumber(AA.fovThickness) or 1.5, 1, 4)
    circle.Transparency = math.clamp(1 - (tonumber(AA.fovTransparency) or 0.18), 0, 1)
    circle.Visible = AA.fovVisible == true
end
AA.fovRenderConnection = RunService.RenderStepped:Connect(function()
    pcall(AA.updateFovCircle)
end)

-- Aim Part Randomizer + Oto Aim Part yardımcı döngüsü
task.spawn(function()
    local parts = {"Head", "HumanoidRootPart"}
    while true do
        task.wait(1)
        if AA.aimPartRandomizer and not AA.autoAimPart then
            AA.targetPart = parts[math.random(1, #parts)]
        end
    end
end)

function AA.isPartVisible(part)
    if not part then return false end
    local cam = workspace.CurrentCamera
    if not cam then return false end
    local origin = cam.CFrame.Position
    local dir = part.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = {player.Character}
    pcall(function()
        local tp = Players:GetPlayerFromCharacter(part.Parent)
        if tp and tp.Character then table.insert(ignore, tp.Character) end
    end)
    params.FilterDescendantsInstances = ignore
    local result = workspace:Raycast(origin, dir, params)
    if not result then return true end
    -- Engel karakter parçası değilse duvar kabul et
    local hitModel = result.Instance and result.Instance:FindFirstAncestorOfClass("Model")
    if hitModel and Players:GetPlayerFromCharacter(hitModel) then return true end
    return false
end

function AA.predictPos(part, targetPlayer)
    if not part then return nil end
    local base = part.Position
    local vel = Vector3.zero
    pcall(function()
        if part.AssemblyLinearVelocity then
            vel = part.AssemblyLinearVelocity
        elseif part.Velocity then
            vel = part.Velocity
        end
    end)

    -- AI Prediction: sadece ivme/hız
    if AA.prediction and not AA.smartCalc then
        local amount = tonumber(AA.predictionAmount) or 0.12
        return base + vel * amount
    end

    -- Akıllı Hesaplama: yakınlık, hız, hareket sıklığı, hareket amacı
    if AA.smartCalc then
        local cam = workspace.CurrentCamera
        local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local dist = myRoot and (base - myRoot.Position).Magnitude or 50
        local speed = vel.Magnitude
        local uid = targetPlayer and targetPlayer.UserId or 0
        local hist = AA._smartHistory[uid]
        local now = tick()
        if not hist then
            hist = {samples = {}, lastDir = Vector3.zero}
            AA._smartHistory[uid] = hist
        end
        table.insert(hist.samples, {pos = base, t = now, vel = vel})
        while #hist.samples > 12 do table.remove(hist.samples, 1) end

        local moveFreq = 0
        local intent = Vector3.zero
        if #hist.samples >= 3 then
            local changes = 0
            for i = 2, #hist.samples do
                local d = hist.samples[i].pos - hist.samples[i-1].pos
                if d.Magnitude > 0.35 then
                    changes = changes + 1
                    intent = intent + d.Unit
                end
            end
            moveFreq = changes / math.max(1, #hist.samples - 1)
            if intent.Magnitude > 0.01 then intent = intent.Unit end
        end

        -- Yakın hedef: daha az lead; uzak + hızlı: daha fazla
        local distFactor = math.clamp(dist / 80, 0.25, 1.6)
        local speedFactor = math.clamp(speed / 28, 0, 2.2)
        local freqFactor = 0.55 + moveFreq * 0.9
        local leadTime = 0.045 * distFactor * (0.7 + speedFactor * 0.55) * freqFactor
        leadTime = math.clamp(leadTime, 0.02, 0.28)

        local predicted = base + vel * leadTime
        if intent.Magnitude > 0.01 and speed > 4 then
            predicted = predicted + intent * (speed * leadTime * 0.35)
        end
        return predicted
    end

    return base
end

function AA.getTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil, nil end
    local myChar = player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil end
    local ignoreList = {}
    if AA.ignoreNames ~= "" then
        for name in AA.ignoreNames:gmatch("[^,]+") do
            local t = name:match("^%s*(.-)%s*$")
            if t and t ~= "" then ignoreList[t] = true end
        end
    end
    local fov = tonumber(AA.fov) or 120
    local centerPos
    if AA.lockMethod == "Camera" then
        local vp = cam.ViewportSize
        centerPos = Vector2.new(vp.X / 2, vp.Y / 2)
    else
        local mousePos = UIS:GetMouseLocation()
        centerPos = Vector2.new(mousePos.X, mousePos.Y)
    end
    local best, bestDist = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local valid = true
            local char = p.Character
            local hum = char:FindFirstChildOfClass("Humanoid") or char:FindFirstChild("Humanoid")
            if AA.ignoreDead and (not hum or hum.Health <= 0) then valid = false end
            if AA.ignoreFriends and isFriend(p) then valid = false end
            if AA.ignoreTeam and player.Team and p.Team and player.Team == p.Team then valid = false end
            if ignoreList[p.Name] or ignoreList[p.DisplayName] then valid = false end
            if valid then
                local partName = AA.targetPart
                if AA.autoAimPart then
                    local head = char:FindFirstChild("Head")
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if head and AA.isPartVisible(head) then
                        partName = "Head"
                    elseif hrp and AA.isPartVisible(hrp) then
                        partName = "HumanoidRootPart"
                    elseif head then
                        partName = "Head"
                    else
                        partName = "HumanoidRootPart"
                    end
                end
                local part = char:FindFirstChild(partName) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
                if part then
                    if AA.wallCheck and not AA.isPartVisible(part) then
                        -- duvar arkasında; atla
                    else
                        local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen and screenPos.Z > 0 then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - centerPos).Magnitude
                            if dist <= fov and dist < bestDist then
                                bestDist = dist
                                best = {player = p, part = part}
                            end
                        end
                    end
                end
            end
        end
    end
    local now = tick()
    if best then
        AA.stickyTarget = best
        AA.stickyUntil = now + 0.4
        return best.player, best.part
    end
    if AA.stickyTarget and now < AA.stickyUntil then
        local st = AA.stickyTarget
        local char = st.player and st.player.Character
        if char then
            local part = char:FindFirstChild(AA.targetPart) or char:FindFirstChild("Head") or st.part
            local hum = char:FindFirstChildOfClass("Humanoid") or char:FindFirstChild("Humanoid")
            if part and hum and hum.Health > 0 then
                return st.player, part
            end
        end
    end
    AA.stickyTarget = nil
    return nil, nil
end

function AA.active(feature)
    if feature == "silentAim" then return AA.silentAim
    elseif feature == "wallhack" then return AA.wallhack
    elseif feature == "aimLock" then return AA.aimLock and AA.hold.aimLock
    elseif feature == "triggerBot" then return AA.triggerBot and AA.hold.triggerBot
    end
    return false
end

function AA.setupSilent()
    if AA.silentSetup then return end
    AA.silentSetup = true
    pcall(function()
        if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" then return end
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if AA.active("silentAim") or AA.active("wallhack") then
                local targetPlr, targetPart = AA.getTarget()
                if targetPart then
                    if method == "FindPartOnRayWithIgnoreList" then
                        local args = {...}
                        local origin = workspace.CurrentCamera.CFrame.Position
                        local dir = ((AA.predictPos(targetPart, targetPlr) or targetPart.Position) - origin).Unit * 5000
                        local newRay = Ray.new(origin, dir)
                        if AA.active("wallhack") then
                            local ignoreWalls = {}
                            for _, v in pairs(workspace:GetChildren()) do
                                local isChar = false
                                for _, pl in pairs(Players:GetPlayers()) do
                                    if pl.Character == v then isChar = true break end
                                end
                                if not isChar then table.insert(ignoreWalls, v) end
                            end
                            return oldNamecall(self, newRay, ignoreWalls, table.unpack(args, 3))
                        end
                        return oldNamecall(self, newRay, args[2] or {}, table.unpack(args, 3))
                    elseif method == "FindPartOnRay" then
                        local args = {...}
                        local origin = workspace.CurrentCamera.CFrame.Position
                        local dir = ((AA.predictPos(targetPart, targetPlr) or targetPart.Position) - origin).Unit * 5000
                        return oldNamecall(self, Ray.new(origin, dir), table.unpack(args, 2))
                    elseif method == "Raycast" then
                        local args = {...}
                        local origin = args[1] or workspace.CurrentCamera.CFrame.Position
                        local dir = ((AA.predictPos(targetPart, targetPlr) or targetPart.Position) - origin).Unit * 5000
                        if AA.active("wallhack") then
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Include
                            local chars = {}
                            for _, pl in pairs(Players:GetPlayers()) do
                                if pl ~= player and pl.Character then table.insert(chars, pl.Character) end
                            end
                            params.FilterDescendantsInstances = chars
                            return oldNamecall(self, origin, dir, params)
                        end
                        return oldNamecall(self, origin, dir, args[3])
                    end
                end
            end
            return oldNamecall(self, ...)
        end))
    end)
end

function AA.startLoop()
    if AA.loopConn then return end
    AA.loopConn = RunService.RenderStepped:Connect(function()
        if AA.active("aimLock") then
            local targetPlr, targetPart = AA.getTarget()
            if targetPart then
                local aimPos = AA.predictPos(targetPart, targetPlr) or targetPart.Position
                pcall(function()
                    local cam = workspace.CurrentCamera
                    if not cam then return end
                    if AA.lockMethod == "Camera" then
                        cam.CFrame = CFrame.new(cam.CFrame.Position, aimPos)
                    else
                        local screenPos, onScreen = cam:WorldToViewportPoint(aimPos)
                        if onScreen and screenPos.Z > 0 then
                            local mousePos = UIS:GetMouseLocation()
                            local dx = screenPos.X - mousePos.X
                            local dy = screenPos.Y - mousePos.Y
                            local dist = math.sqrt(dx * dx + dy * dy)

                            if dist > 2.5 then
                                local strength
                                if dist > 120 then
                                    strength = 0.62
                                elseif dist > 50 then
                                    strength = 0.48
                                else
                                    strength = 0.35
                                end

                                dx = dx * strength
                                dy = dy * strength

                                local maxStep = 38
                                local ax, ay = math.abs(dx), math.abs(dy)
                                if ax > maxStep or ay > maxStep then
                                    local s = maxStep / math.max(ax, ay)
                                    dx, dy = dx * s, dy * s
                                end

                                if type(mousemoverel) == "function" then
                                    pcall(function()
                                        mousemoverel(dx, dy)
                                    end)
                                elseif type(mousemoveabs) == "function" then
                                    pcall(function()
                                        mousemoveabs(mousePos.X + dx, mousePos.Y + dy)
                                    end)
                                else
                                    pcall(function()
                                        game:GetService("VirtualInputManager"):SendMouseMoveEvent(mousePos.X + dx, mousePos.Y + dy, game)
                                    end)
                                end
                            end
                        end
                    end
                end)
            end
        end
        if AA.active("triggerBot") and tick() - AA.triggerCd > 0.1 then
            local mouse = player:GetMouse()
            local target = mouse and mouse.Target
            if target then
                local model = target:FindFirstAncestorOfClass("Model")
                if model then
                    local tp = Players:GetPlayerFromCharacter(model)
                    if tp and tp ~= player then
                        local hum = model:FindFirstChildOfClass("Humanoid") or model:FindFirstChild("Humanoid")
                        if hum and hum.Health > 0 then
                            AA.triggerCd = tick()
                            pcall(function()
                                if type(mouse1click) == "function" then mouse1click()
                                else
                                    local vim = game:GetService("VirtualInputManager")
                                    vim:SendMouseButtonEvent(mouse.X, mouse.Y, 0, true, game, 1)
                                    task.defer(function()
                                        vim:SendMouseButtonEvent(mouse.X, mouse.Y, 0, false, game, 1)
                                    end)
                                end
                            end)
                        end
                    end
                end
            end
        end
    end)
end

function AA.stopLoop()
    if AA.loopConn then AA.loopConn:Disconnect(); AA.loopConn = nil end
end

function stopAimbot()
    AA.silentAim = false; AA.wallhack = false; AA.aimLock = false; AA.triggerBot = false
    AA.hold.aimLock = false; AA.hold.triggerBot = false
    AA.stopLoop()
end

function AA.matchesKey(input, key)
    if typeof(key) ~= "EnumItem" then return false end
    if key.EnumType == Enum.KeyCode and input.UserInputType == Enum.UserInputType.Keyboard then
        return input.KeyCode == key
    elseif key.EnumType == Enum.UserInputType then
        return input.UserInputType == key
    end
    return false
end

function AA.isKeyDown(key)
    if typeof(key) ~= "EnumItem" then return false end
    if key.EnumType == Enum.KeyCode then
        return UIS:IsKeyDown(key)
    elseif key == Enum.UserInputType.MouseButton1 then
        return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    elseif key == Enum.UserInputType.MouseButton2 then
        return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    elseif key == Enum.UserInputType.MouseButton3 then
        return UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
    end
    return false
end

function AA.handleKey(input, began)
    if AA.settingKey then return end
    if AA.matchesKey(input, AA.aimLockKey) then
        if not AA.aimLock then return end
        if AA.aimLockMode == "toggle" and began then
            AA.hold.aimLock = not AA.hold.aimLock
            if AA.hold.aimLock then AA.startLoop() elseif not AA.active("triggerBot") then AA.stopLoop() end
        elseif AA.aimLockMode == "hold" then
            AA.hold.aimLock = began and true or false
            if AA.hold.aimLock then
                AA.startLoop()
            elseif not AA.active("triggerBot") then
                AA.stopLoop()
            end
        end
    end
    if AA.matchesKey(input, AA.triggerKey) then
        if not AA.triggerBot then return end
        if AA.triggerMode == "toggle" and began then
            AA.hold.triggerBot = not AA.hold.triggerBot
            if AA.hold.triggerBot then AA.startLoop() elseif not AA.active("aimLock") then AA.stopLoop() end
        elseif AA.triggerMode == "hold" then
            AA.hold.triggerBot = began and true or false
            if AA.hold.triggerBot then
                AA.startLoop()
            elseif not AA.active("aimLock") then
                AA.stopLoop()
            end
        end
    end
end

UIS.InputBegan:Connect(function(input)
    AA.handleKey(input, true)
end)
UIS.InputEnded:Connect(function(input)
    AA.handleKey(input, false)
end)

if not AA._holdPoll then
    AA._holdPoll = RunService.RenderStepped:Connect(function()
        if AA.settingKey then return end
        if AA.aimLock and AA.aimLockMode == "hold" then
            local down = AA.isKeyDown(AA.aimLockKey)
            if AA.hold.aimLock ~= down then
                AA.hold.aimLock = down
                if down then
                    AA.startLoop()
                elseif not AA.active("triggerBot") then
                    AA.stopLoop()
                end
            end
        end
        if AA.triggerBot and AA.triggerMode == "hold" then
            local down = AA.isKeyDown(AA.triggerKey)
            if AA.hold.triggerBot ~= down then
                AA.hold.triggerBot = down
                if down then
                    AA.startLoop()
                elseif not AA.active("aimLock") then
                    AA.stopLoop()
                end
            end
        end
    end)
end

function AnanistanAimSetupSilentHook() AA.setupSilent() end
function AnanistanAimStopLoop() AA.stopLoop() end
function AnanistanAimFeatureActive(f) return AA.active(f) end
function AnanistanAimSyncAliases() end

menuToggleKey = Enum.KeyCode.Insert
espToggleKey = Enum.KeyCode.T
settingESPKey = false
settingMenuKey = false


-- [[ SERVER / REJOIN / SERVER HOP / SERVER FINDER / USER SNIPE ]] --
function notify(title, text, duration)
    if type(_G.ACC_AddACCMessage) == "function" then
        pcall(_G.ACC_AddACCMessage, title, text)
    end
    if ACC_MessageDoNotDisturb then return end

    duration = math.floor(tonumber(duration) or 4)
    duration = math.max(1, math.min(60, duration))

    pcall(function()
        game.StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration
        })
    end)
end

function getRequestFunction()
    local synRequest = nil
    pcall(function()
        if syn then synRequest = syn.request end
    end)
    if type(synRequest) == "function" then return synRequest end
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    return nil
end

-- Roblox API yanıtını tek sefer decode eder; executor request yoksa HttpGet/GetAsync dener.
function requestJson(url)
    local req = getRequestFunction()
    local body, requestError

    if req then
        local ok, response = pcall(function()
            return req({
                Url = url,
                URL = url,
                Method = "GET",
                Headers = {["Accept"] = "application/json"}
            })
        end)

        if ok and response then
            local statusCode = tonumber(response.StatusCode or response.Status or response.status_code)
            body = response.Body or response.body
            if statusCode and statusCode >= 400 then
                requestError = "HTTP " .. tostring(statusCode) .. ": " .. tostring(body or "")
                body = nil
            end
        else
            requestError = tostring(response or "HTTP isteği başarısız")
        end
    end

    if not body then
        local ok, result = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(result) == "string" then
            body = result
        else
            local getOk, getResult = pcall(function()
                return HttpService:GetAsync(url)
            end)
            if getOk and type(getResult) == "string" then
                body = getResult
            elseif not requestError then
                requestError = tostring(getResult or result or "HTTP isteği desteklenmiyor")
            end
        end
    end

    if type(body) ~= "string" or body == "" then
        return nil, requestError or "Sunucudan boş yanıt alındı"
    end

    local decodeOk, decoded = pcall(function()
        return HttpService:JSONDecode(body)
    end)
    if not decodeOk or type(decoded) ~= "table" then
        return nil, "Roblox API JSON yanıtı çözümlenemedi"
    end
    if decoded.errors and decoded.errors[1] then
        return nil, tostring(decoded.errors[1].message or "Roblox API hatası")
    end
    return decoded
end

function rejoinServer()
    if not player or not TeleportService then
        notify("Rejoin", "Teleport servisi veya LocalPlayer bulunamadı.")
        return
    end
    if not game.JobId or game.JobId == "" then
        notify("Rejoin", "Sunucu kimliği alınamadı; normal teleport deneniyor.")
        local ok, err = pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        if not ok then notify("Rejoin başarısız", tostring(err)) end
        return
    end
    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end)
    if ok then
        notify("Rejoin", "Mevcut sunucuya yeniden bağlanma isteği gönderildi.")
    else
        notify("Rejoin", "Aynı sunucuya katılma başarısız; normal teleport deneniyor.")
        local fallbackOk, fallbackErr = pcall(function()
            TeleportService:Teleport(game.PlaceId, player)
        end)
        if not fallbackOk then notify("Rejoin başarısız", tostring(fallbackErr or err)) end
    end
end

pcall(function()
    TeleportService.TeleportInitFailed:Connect(function(failedPlayer, result, message)
        if failedPlayer == player then
            notify("Teleport başarısız", tostring(message or result or "Bilinmeyen teleport hatası"))
        end
    end)
end)

function getPublicServers(placeId, cursor)
    placeId = tonumber(placeId)
    if not placeId then return nil, "Geçersiz PlaceId" end

    local url = string.format(
        "https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100",
        tostring(math.floor(placeId))
    )
    if cursor and cursor ~= "" then
        url = url .. "&cursor=" .. HttpService:UrlEncode(tostring(cursor))
    end
    return requestJson(url)
end

local function ACC_TeleportToServer(placeId, instanceId, featureName)
    placeId = tonumber(placeId)
    instanceId = tostring(instanceId or "")
    if not placeId or instanceId == "" then
        notify(featureName or "ACC Hub", "Sunucu bilgileri geçersiz.")
        return false
    end

    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(placeId, instanceId, player)
    end)
    if not ok then
        notify(featureName or "ACC Hub", "Teleport başlatılamadı: " .. tostring(err))
        return false
    end

    notify(featureName or "ACC Hub", "Sunucuya katılma isteği gönderildi.")
    return true
end

function serverHop(targetMaxPlayers)
    task.spawn(function()
        local placeId = game.PlaceId
        local cursor = nil
        local candidates = {}
        local lastError

        for _ = 1, 5 do
            local data, err = getPublicServers(placeId, cursor)
            if not data or type(data.data) ~= "table" then
                lastError = err or "Public server listesi alınamadı"
                break
            end

            for _, server in ipairs(data.data) do
                local playing = tonumber(server.playing)
                local maxPlayers = tonumber(server.maxPlayers)
                if server.id and server.id ~= game.JobId and playing
                    and (not maxPlayers or playing < maxPlayers)
                    and (not targetMaxPlayers or playing <= tonumber(targetMaxPlayers)) then
                    table.insert(candidates, server)
                end
            end

            cursor = data.nextPageCursor
            if not cursor or cursor == "" then break end
        end

        if #candidates == 0 then
            notify("ACC Hub", lastError and ("Server listesi alınamadı: " .. tostring(lastError)) or "Uygun public server bulunamadı.")
            return
        end

        table.sort(candidates, function(a, b)
            return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0)
        end)

        ACC_TeleportToServer(placeId, candidates[1].id, "Serverhop")
    end)
end

function findServerByPlayerCount(count)
    count = tonumber(count)
    if not count or count < 0 or count % 1 ~= 0 then
        notify("Server Bulucu", "0 veya daha büyük tam sayı bir oyuncu sayısı gir.")
        return
    end

    task.spawn(function()
        local placeId = game.PlaceId
        local cursor = nil
        local best, bestDiff
        local lastError

        for _ = 1, 10 do
            local data, err = getPublicServers(placeId, cursor)
            if not data or type(data.data) ~= "table" then
                lastError = err or "Public server listesi alınamadı"
                break
            end

            for _, server in ipairs(data.data) do
                local playing = tonumber(server.playing)
                local maxPlayers = tonumber(server.maxPlayers)
                if server.id and server.id ~= game.JobId and playing
                    and (not maxPlayers or playing < maxPlayers) then
                    local diff = math.abs(playing - count)
                    if not bestDiff or diff < bestDiff then
                        best, bestDiff = server, diff
                    end
                end
            end

            cursor = data.nextPageCursor
            if not cursor or cursor == "" or bestDiff == 0 then break end
        end

        if best then
            notify("Server Bulucu", string.format("%d oyunculu server bulundu; bağlanılıyor...", tonumber(best.playing) or 0))
            ACC_TeleportToServer(placeId, best.id, "Server Bulucu")
        else
            notify("Server Bulucu", lastError and ("API hatası: " .. tostring(lastError)) or "Uygun server bulunamadı.")
        end
    end)
end

function userSnipe(placeId, username)
    placeId = tonumber(placeId)
    username = tostring(username or ""):gsub("^%s+", ""):gsub("%s+$", "")

    if not placeId or placeId <= 0 or username == "" then
        notify("Kullanıcı Snipe", "Geçerli PlaceId ve kullanıcı adı gerekli.")
        return
    end

    task.spawn(function()
        -- Kullanıcı adı yerine doğrudan sayısal UserId girilmesini de destekle.
        local userId = tonumber(username)
        if not userId then
            local okId, result = pcall(function()
                return Players:GetUserIdFromNameAsync(username)
            end)
            if not okId or not result then
                notify("Kullanıcı Snipe", "Kullanıcı bulunamadı. Kullanıcı adını kontrol et.")
                return
            end
            userId = tonumber(result)
        end

        if not userId then
            notify("Kullanıcı Snipe", "Geçerli UserId alınamadı.")
            return
        end

        notify("Kullanıcı Snipe", "Oyuncunun aktif sunucusu sorgulanıyor...")

        -- ÖNEMLİ: GetPlayerPlaceInstanceAsync üç değer döndürür:
        -- canTeleport, placeId, instanceId. Eski kod ilk dönüşü PlaceId sanıyordu.
        local callOk, canTeleport, targetPlaceId, instanceId = pcall(function()
            return TeleportService:GetPlayerPlaceInstanceAsync(userId)
        end)

        if not callOk then
            notify("Kullanıcı Snipe", "Oyuncu sunucusu sorgulanamadı: " .. tostring(canTeleport))
            return
        end

        if canTeleport ~= true or not tonumber(targetPlaceId) or not instanceId or tostring(instanceId) == "" then
            notify("Kullanıcı Snipe", "Oyuncu çevrimdışı, sunucusu gizli veya katılmaya uygun değil.")
            return
        end

        targetPlaceId = tonumber(targetPlaceId)
        if targetPlaceId ~= placeId then
            notify("Kullanıcı Snipe", "Oyuncu girdiğin PlaceId'de değil. Bulunan PlaceId: " .. tostring(targetPlaceId))
            return
        end

        ACC_TeleportToServer(targetPlaceId, instanceId, "Kullanıcı Snipe")
    end)
end

function getServerInfoText()
    return string.format(
        "PlaceId: %s\nOyuncular: %d/%d\nJobId: %s",
        tostring(game.PlaceId),
        #Players:GetPlayers(),
        Players.MaxPlayers,
        tostring(game.JobId)
    )
end

-- Tabs oluştur
tabMain, tD1 = CreateTab("Ana Sayfa")
tabPlayer, tD2 = CreateTab("Oyuncu")
tabUlasim, tD6 = CreateTab("Ulaşım")
tabStudio, tDStudio = CreateTab("Studio")
tabGames, tDGames = CreateTab("Oyunlar")
tabVisuals, tD3 = CreateTab("Görseller")
tabAimbot, tDAimbot = CreateTab("Aimbot")
tabSettings, tD4 = CreateTab("Ayarlar")
tabDesigner, tD8 = CreateTab("Dizayn")
tabSlots, tD9 = tabDesigner, tD8
_G.ananistancommandcenterTabPlayers, _G.ananistancommandcenterTabPlayersData = CreateTab("Oyuncular")
tabUsers, tDUsers = CreateTab("Kullanıcılar")
tabAnanistanBasics, tDAnanistanBasics = CreateTab("Ananistan Basics")
tabMessages, tDMessages = CreateTab("Mesajlar")
tabScripts, tDScripts = CreateTab("Scriptler")
tabScan, tDScan = CreateTab("Tarama")
tabChangelogs, tDChangelogs = CreateTab("Changelogs")
tabPrivacy, tDPrivacy = CreateTab("Gizlilik")
_G.ananistancommandcenterTabPlayersData.Label.TextSize = 12
tD1.Btn.LayoutOrder, tD2.Btn.LayoutOrder, tD6.Btn.LayoutOrder = 1, 2, 3
tDStudio.Btn.LayoutOrder, tDGames.Btn.LayoutOrder = 4, 5
tD3.Btn.LayoutOrder, tDAimbot.Btn.LayoutOrder = 6, 7
tD8.Btn.LayoutOrder, _G.ananistancommandcenterTabPlayersData.Btn.LayoutOrder, tDScripts.Btn.LayoutOrder = 8, 9, 10
tDUsers.Btn.LayoutOrder, tDAnanistanBasics.Btn.LayoutOrder, tDMessages.Btn.LayoutOrder = 11, 12, 13
tDScan.Btn.LayoutOrder = 14
tDChangelogs.Btn.LayoutOrder = 16
tDPrivacy.Btn.LayoutOrder = 17
tD4.Btn.LayoutOrder = 99

-- [[ CHANGELOGS TAB ]] --
AddLabel(tabChangelogs, "Sürüm Bilgileri")
AddLabel(tabChangelogs, "Mevcut sürüm", false)
AddLabel(tabChangelogs, "ACC HUB // COMMAND CENTER EDITION", false)
AddLabel(tabChangelogs, "Arayüz ve gezinme", false)
AddLabel(tabChangelogs, "Sekmeli ACC Hub arayüzü ve animasyonlu sekme geçişleri.", true)
AddLabel(tabChangelogs, "Tema ve görünüm", false)
AddLabel(tabChangelogs, "Birden fazla tema seçeneği ve arayüz dili tercihi.", true)
AddLabel(tabChangelogs, "Araçlar ve sistemler", false)
AddLabel(tabChangelogs, "Oyuncu, ulaşım, Studio, oyun, görsel ve script araçları.", true)
AddLabel(tabChangelogs, "FPS unlocker desteği, tarama raporu ve yapılandırma araçları.", true)
AddLabel(tabChangelogs, "Güvenlik ve kararlılık", false)
AddLabel(tabChangelogs, "Kullanıcı dizini katılımı açık rızaya bağlıdır; izin tercihi cihazda saklanabilir.", true)
AddLabel(tabChangelogs, "Not: Bu liste, dosyada bulunan özelliklerin özetidir; önceki sürümlere ait değişiklik geçmişi değildir.", true)

-- [[ MESAJLAR: ACC + OYUN İÇİ CHAT LOG ]] --
ACC_MessageDoNotDisturb = false
local ACC_ACCMessages, ACC_GameMessages = {}, {}
local ACC_ActiveMessageLog = "acc"
local ACC_MessageLogBox

local function ACC_RenderMessageLog()
    if not ACC_MessageLogBox or not ACC_MessageLogBox.Parent then return end
    local source = ACC_ActiveMessageLog == "acc" and ACC_ACCMessages or ACC_GameMessages
    ACC_MessageLogBox.Text = #source > 0 and table.concat(source, "\n") or "Henüz mesaj yok."
    ACC_MessageLogBox.CursorPosition = -1
end

local function ACC_AddMessage(kind, text)
    local target = kind == "acc" and ACC_ACCMessages or ACC_GameMessages
    table.insert(target, os.date("[%H:%M] ") .. tostring(text))
    if #target > 120 then table.remove(target, 1) end
    if ACC_ActiveMessageLog == kind then ACC_RenderMessageLog() end
end

_G.ACC_AddACCMessage = function(title, text)
    ACC_AddMessage("acc", "[" .. tostring(title or "ACC") .. "] " .. tostring(text or ""))
end

AddLabel(tabMessages, "MESAJLAR")
AddLabel(tabMessages, "ACC bildirimleri ve oyun içi sohbet burada tutulur.", true)
AddToggle(tabMessages, "Mesajları gizleme (rahatsız etme)", false, function(state)
    ACC_MessageDoNotDisturb = state and true or false
end)
AddButton(tabMessages, "ACC", function()
    ACC_ActiveMessageLog = "acc"
    ACC_RenderMessageLog()
end)
AddButton(tabMessages, "Oyun İçi", function()
    ACC_ActiveMessageLog = "game"
    ACC_RenderMessageLog()
end)
ACC_MessageLogBox = Instance.new("TextBox")
ACC_MessageLogBox.Name = "ACCMessageLog"
ACC_MessageLogBox.Size = UDim2.new(1, -12, 0, 330)
ACC_MessageLogBox.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
ACC_MessageLogBox.BorderSizePixel = 0
ACC_MessageLogBox.ClearTextOnFocus = false
ACC_MessageLogBox.MultiLine = true
ACC_MessageLogBox.TextEditable = false
ACC_MessageLogBox.TextXAlignment = Enum.TextXAlignment.Left
ACC_MessageLogBox.TextYAlignment = Enum.TextYAlignment.Top
ACC_MessageLogBox.TextWrapped = true
ACC_MessageLogBox.Font = Enum.Font.Code
ACC_MessageLogBox.TextSize = 12
ACC_MessageLogBox.TextColor3 = Color3.fromRGB(235, 235, 235)
ACC_MessageLogBox.Text = "Henüz mesaj yok."
ACC_MessageLogBox.LayoutOrder = 9999
ACC_MessageLogBox.Parent = tabMessages
Instance.new("UICorner", ACC_MessageLogBox).CornerRadius = UDim.new(0, 8)
local ACC_MessageLogPadding = Instance.new("UIPadding", ACC_MessageLogBox)
ACC_MessageLogPadding.PaddingTop = UDim.new(0, 8)
ACC_MessageLogPadding.PaddingBottom = UDim.new(0, 8)
ACC_MessageLogPadding.PaddingLeft = UDim.new(0, 8)
ACC_MessageLogPadding.PaddingRight = UDim.new(0, 8)

-- Mesajlar sekmesi içindeki Ayarlar alt bölümü.
local ACC_MessageSettingsFrame = Instance.new("Frame")
ACC_MessageSettingsFrame.Name = "ACCMessageSettings"
ACC_MessageSettingsFrame.Size = UDim2.new(1, -12, 0, 176)
ACC_MessageSettingsFrame.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
ACC_MessageSettingsFrame.BorderSizePixel = 0
ACC_MessageSettingsFrame.Visible = false
ACC_MessageSettingsFrame.LayoutOrder = -999
ACC_MessageSettingsFrame.Parent = tabMessages
Instance.new("UICorner", ACC_MessageSettingsFrame).CornerRadius = UDim.new(0, 10)

local ACC_MessageSettingsTitle = Instance.new("TextLabel")
ACC_MessageSettingsTitle.Size = UDim2.new(1, -20, 0, 24)
ACC_MessageSettingsTitle.Position = UDim2.fromOffset(10, 8)
ACC_MessageSettingsTitle.BackgroundTransparency = 1
ACC_MessageSettingsTitle.Text = "BANA GELEN BİLDİRİM SESİ"
ACC_MessageSettingsTitle.TextColor3 = Color3.fromRGB(225, 230, 245)
ACC_MessageSettingsTitle.Font = Enum.Font.GothamBold
ACC_MessageSettingsTitle.TextSize = 13
ACC_MessageSettingsTitle.TextXAlignment = Enum.TextXAlignment.Left
ACC_MessageSettingsTitle.Parent = ACC_MessageSettingsFrame

local ACC_IncomingSoundModeButton = Instance.new("TextButton")
ACC_IncomingSoundModeButton.Size = UDim2.new(1, -20, 0, 34)
ACC_IncomingSoundModeButton.Position = UDim2.fromOffset(10, 38)
ACC_IncomingSoundModeButton.BackgroundColor3 = Color3.fromRGB(35, 75, 115)
ACC_IncomingSoundModeButton.BorderSizePixel = 0
ACC_IncomingSoundModeButton.Font = Enum.Font.GothamBold
ACC_IncomingSoundModeButton.TextColor3 = Color3.new(1, 1, 1)
ACC_IncomingSoundModeButton.TextSize = 11
ACC_IncomingSoundModeButton.Parent = ACC_MessageSettingsFrame
Instance.new("UICorner", ACC_IncomingSoundModeButton).CornerRadius = UDim.new(0, 7)

local ACC_IncomingSoundIdBox = Instance.new("TextBox")
ACC_IncomingSoundIdBox.Size = UDim2.new(1, -20, 0, 32)
ACC_IncomingSoundIdBox.Position = UDim2.fromOffset(10, 80)
ACC_IncomingSoundIdBox.BackgroundColor3 = Color3.fromRGB(28, 32, 42)
ACC_IncomingSoundIdBox.BorderSizePixel = 0
ACC_IncomingSoundIdBox.ClearTextOnFocus = false
ACC_IncomingSoundIdBox.PlaceholderText = "Custom notification sound ID"
ACC_IncomingSoundIdBox.Text = tostring(ACC_IncomingCustomSoundId or "")
ACC_IncomingSoundIdBox.TextColor3 = Color3.new(1, 1, 1)
ACC_IncomingSoundIdBox.Font = Enum.Font.Gotham
ACC_IncomingSoundIdBox.TextSize = 12
ACC_IncomingSoundIdBox.Parent = ACC_MessageSettingsFrame
Instance.new("UICorner", ACC_IncomingSoundIdBox).CornerRadius = UDim.new(0, 7)

local ACC_IncomingSoundStatus = Instance.new("TextLabel")
ACC_IncomingSoundStatus.Size = UDim2.new(1, -20, 0, 20)
ACC_IncomingSoundStatus.Position = UDim2.fromOffset(10, 116)
ACC_IncomingSoundStatus.BackgroundTransparency = 1
ACC_IncomingSoundStatus.Text = "Main ses: 18595195017"
ACC_IncomingSoundStatus.TextColor3 = Color3.fromRGB(155, 165, 185)
ACC_IncomingSoundStatus.Font = Enum.Font.Gotham
ACC_IncomingSoundStatus.TextSize = 10
ACC_IncomingSoundStatus.TextXAlignment = Enum.TextXAlignment.Left
ACC_IncomingSoundStatus.Parent = ACC_MessageSettingsFrame

local function ACC_RefreshIncomingSoundControls()
    ACC_IncomingSoundModeButton.Text = ACC_IncomingSoundMode == "custom"
        and "CUSTOM NOTIFICATION SOUND  •  AÇIK"
        or "MAIN NOTIFICATION SOUND  •  AÇIK"
    ACC_IncomingSoundModeButton.BackgroundColor3 = ACC_IncomingSoundMode == "custom"
        and Color3.fromRGB(105, 75, 35) or Color3.fromRGB(35, 75, 115)
    ACC_IncomingSoundIdBox.Visible = ACC_IncomingSoundMode == "custom"
    ACC_IncomingSoundStatus.Text = ACC_IncomingSoundMode == "custom"
        and "Özel ses ID'si bu cihazda gelen mesajlarda kullanılır."
        or "Varsayılan ses: 18595195017"
end
ACC_IncomingSoundModeButton.MouseButton1Click:Connect(function()
    ACC_IncomingSoundMode = ACC_IncomingSoundMode == "main" and "custom" or "main"
    ACC_RefreshIncomingSoundControls()
    ACC_SaveIncomingSoundSettings()
end)
ACC_IncomingSoundIdBox.FocusLost:Connect(function()
    local id = tostring(ACC_IncomingSoundIdBox.Text or ""):gsub("%D", ""):sub(1, 20)
    ACC_IncomingSoundIdBox.Text = id
    ACC_IncomingCustomSoundId = id
    ACC_SaveIncomingSoundSettings()
    if ACC_IncomingSoundMode == "custom" and id == "" then
        ACC_IncomingSoundStatus.Text = "Özel ses için geçerli bir ID girmen gerekiyor."
    end
end)
ACC_RefreshIncomingSoundControls()

local ACC_MessageSettingsButton = AddButton(tabMessages, "Ayarlar • Bana gelen bildirim sesi", function()
    ACC_MessageSettingsFrame.Visible = not ACC_MessageSettingsFrame.Visible
end)
ACC_MessageSettingsButton.LayoutOrder = -1000

local function ACC_LogLegacyChat(speaker)
    speaker.Chatted:Connect(function(message)
        ACC_AddMessage("game", tostring(speaker.DisplayName or speaker.Name) .. ": " .. tostring(message))
    end)
end

if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    TextChatService.MessageReceived:Connect(function(message)
        local source = message.TextSource
        local speaker = source and Players:GetPlayerByUserId(source.UserId)
        local speakerName = speaker and (speaker.DisplayName or speaker.Name) or "Oyuncu"
        ACC_AddMessage("game", speakerName .. ": " .. tostring(message.Text or ""))
    end)
else
    for _, chatPlayer in ipairs(Players:GetPlayers()) do ACC_LogLegacyChat(chatPlayer) end
    Players.PlayerAdded:Connect(ACC_LogLegacyChat)
end


-- [[ ACC UI STYLES: layout + visual presets ]] --
-- ANA UI is the untouched default layout. All navigation labels remain text-only.
local accStyleNames = {
    "ANA UI", "Altta Tablar", "Üstte Tablar", "Cam UI", "Modern UI",
    "Future UI", "EkranÜstü Tablar", "Sağda Tablar", "Solda Tablar",
    "Efektli UI", "Minimal UI", "Kompakt UI", "Geniş Panel",
    "Kart UI", "Terminal UI", "Neon UI", "Çift Sıra Tablar", "Köşeli UI"
}
local accStylePath = "ACC_HUB_UI_STYLE_V3.txt"
local accSelectedStyle = "ANA UI"
pcall(function()
    if isfile and readfile and isfile(accStylePath) then
        local saved = tostring(readfile(accStylePath))
        for _, name in ipairs(accStyleNames) do
            if name == saved then accSelectedStyle = saved break end
        end
    end
end)

local accOriginalVisual = {
    navColor = tabNav.BackgroundColor3, navTransparency = tabNav.BackgroundTransparency,
    strokeColor = sideStroke.Color, strokeTransparency = sideStroke.Transparency,
    strokeThickness = sideStroke.Thickness, corner = sideCorner.CornerRadius,
    mainColor = mainFrame.BackgroundColor3, mainTransparency = mainFrame.BackgroundTransparency
}

local function accNavFlow(horizontal, compact, twoRows)
    tabLayout.FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
    tabLayout.Padding = UDim.new(0, (compact and 2) or (twoRows and 5) or 4)
    navCaption.Visible = not horizontal
    if horizontal then
        navCaption.Size = UDim2.new(0, 0, 0, 0)
        tabNav.ScrollingDirection = Enum.ScrollingDirection.X
        tabNav.AutomaticCanvasSize = Enum.AutomaticSize.X
        sidePadding.PaddingTop, sidePadding.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
        sidePadding.PaddingLeft, sidePadding.PaddingRight = UDim.new(0, 5), UDim.new(0, 5)
        for _, t in ipairs(tabs) do
            t.Btn.TextXAlignment = Enum.TextXAlignment.Center
            t.Btn.Text = t.Btn.Text:gsub("^%s+", "")
            t.Btn.Size = UDim2.new(0, compact and 92 or 116, 1, -8)
        end
    else
        navCaption.Size = UDim2.new(1, 0, 0, 16)
        tabNav.ScrollingDirection = Enum.ScrollingDirection.Y
        tabNav.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidePadding.PaddingTop, sidePadding.PaddingBottom = UDim.new(0, 3), UDim.new(0, 3)
        sidePadding.PaddingLeft, sidePadding.PaddingRight = UDim.new(0, 4), UDim.new(0, 4)
        for _, t in ipairs(tabs) do
            t.Btn.TextXAlignment = Enum.TextXAlignment.Left
            if not t.Btn.Text:match("^   ") then t.Btn.Text = "   " .. t.Btn.Text end
            t.Btn.Size = UDim2.new(1, 0, 0, compact and 34 or 42)
        end
    end
end

local function accApplyVisual(style)
    -- Reset to the hub's original material before applying each preset.
    tabNav.BackgroundColor3, tabNav.BackgroundTransparency = accOriginalVisual.navColor, accOriginalVisual.navTransparency
    sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = accOriginalVisual.strokeColor, accOriginalVisual.strokeTransparency, accOriginalVisual.strokeThickness
    sideCorner.CornerRadius = accOriginalVisual.corner
    mainFrame.BackgroundColor3, mainFrame.BackgroundTransparency = accOriginalVisual.mainColor, accOriginalVisual.mainTransparency
    sideGlassGradient.Enabled = true
    if style == "Cam UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(115, 145, 185), 0.66
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(190, 220, 255), 0.35, 1.4
        sideCorner.CornerRadius = UDim.new(0, 19)
        sideGlassGradient.Enabled = true
    elseif style == "Modern UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(25, 29, 39), 0.02
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(90, 105, 130), 0.35, 1
        sideCorner.CornerRadius = UDim.new(0, 8)
        sideGlassGradient.Enabled = false
    elseif style == "Future UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(8, 22, 39), 0.08
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(45, 190, 255), 0.18, 1.6
        sideCorner.CornerRadius = UDim.new(0, 5)
        sideGlassGradient.Enabled = false
    elseif style == "Efektli UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(24, 18, 42), 0.12
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(165, 100, 255), 0.12, 2
        sideCorner.CornerRadius = UDim.new(0, 17)
        sideGlassGradient.Enabled = true
    elseif style == "Minimal UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(10, 13, 18), 0.02
        sideStroke.Transparency, sideStroke.Thickness = 1, 0
        sideCorner.CornerRadius = UDim.new(0, 3)
        sideGlassGradient.Enabled = false
    elseif style == "Kompakt UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(15, 21, 30), 0.04
        sideStroke.Transparency, sideStroke.Thickness = 0.8, 1
        sideCorner.CornerRadius = UDim.new(0, 7)
        sideGlassGradient.Enabled = false
    elseif style == "Geniş Panel" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(17, 27, 42), 0.05
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(100, 145, 195), 0.55, 1
        sideCorner.CornerRadius = UDim.new(0, 16)
        sideGlassGradient.Enabled = true
    elseif style == "Kart UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(28, 34, 46), 0.02
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(115, 130, 155), 0.55, 1
        sideCorner.CornerRadius = UDim.new(0, 22)
        sideGlassGradient.Enabled = false
    elseif style == "Terminal UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(3, 19, 13), 0.02
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(55, 190, 115), 0.25, 1
        sideCorner.CornerRadius = UDim.new(0, 2)
        sideGlassGradient.Enabled = false
    elseif style == "Neon UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(20, 10, 34), 0.05
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(255, 65, 205), 0.08, 2
        sideCorner.CornerRadius = UDim.new(0, 13)
        sideGlassGradient.Enabled = true
    elseif style == "Köşeli UI" then
        tabNav.BackgroundColor3, tabNav.BackgroundTransparency = Color3.fromRGB(18, 24, 34), 0.02
        sideStroke.Color, sideStroke.Transparency, sideStroke.Thickness = Color3.fromRGB(100, 115, 140), 0.4, 1
        sideCorner.CornerRadius = UDim.new(0, 0)
        sideGlassGradient.Enabled = false
    end
end

local function applyUILayout(styleName)
    local style = styleName or "ANA UI"
    local horizontal = false
    local compact = false
    local twoRows = false
    local navPos, navSize, contentPos, contentSize
    local w = mainFrame.AbsoluteSize.X
    if style == "ANA UI" or style == "Solda Tablar" then
        navPos, navSize = UDim2.new(0,14,0,76), UDim2.new(0,172,1,-114)
        contentPos, contentSize = UDim2.new(0,204,0,88), UDim2.new(1,-218,1,-126)
    elseif style == "Altta Tablar" then
        horizontal = true
        navPos, navSize = UDim2.new(0,14,1,-78), UDim2.new(1,-28,0,48)
        contentPos, contentSize = UDim2.new(0,14,0,76), UDim2.new(1,-28,1,-164)
    elseif style == "Üstte Tablar" then
        horizontal = true
        navPos, navSize = UDim2.new(0,14,0,66), UDim2.new(1,-28,0,48)
        contentPos, contentSize = UDim2.new(0,14,0,124), UDim2.new(1,-28,1,-162)
    elseif style == "Cam UI" then
        horizontal = true
        navPos, navSize = UDim2.new(0,22,0,70), UDim2.new(1,-44,0,50)
        contentPos, contentSize = UDim2.new(0,22,0,132), UDim2.new(1,-44,1,-170)
    elseif style == "Modern UI" then
        horizontal = true
        navPos, navSize = UDim2.new(0,14,0,76), UDim2.new(1,-28,0,42)
        contentPos, contentSize = UDim2.new(0,14,0,130), UDim2.new(1,-28,1,-168)
        compact = true
    elseif style == "Future UI" then
        horizontal = true
        navPos, navSize = UDim2.new(0,14,0,58), UDim2.new(1,-28,0,56)
        contentPos, contentSize = UDim2.new(0,14,0,128), UDim2.new(1,-28,1,-166)
    elseif style == "EkranÜstü Tablar" then
        horizontal = true
        navPos, navSize = UDim2.new(0,0,0,0), UDim2.new(1,0,0,52)
        contentPos, contentSize = UDim2.new(0,14,0,66), UDim2.new(1,-28,1,-104)
    elseif style == "Sağda Tablar" then
        navPos, navSize = UDim2.new(1,-186,0,76), UDim2.new(0,172,1,-114)
        contentPos, contentSize = UDim2.new(0,14,0,88), UDim2.new(1,-218,1,-126)
    elseif style == "Efektli UI" then
        navPos, navSize = UDim2.new(0,18,0,84), UDim2.new(0,190,1,-130)
        contentPos, contentSize = UDim2.new(0,226,0,84), UDim2.new(1,-244,1,-130)
    elseif style == "Minimal UI" then
        horizontal = true
        navPos, navSize = UDim2.new(0,14,0,72), UDim2.new(1,-28,0,34)
        contentPos, contentSize = UDim2.new(0,14,0,118), UDim2.new(1,-28,1,-156)
        compact = true
    elseif style == "Kompakt UI" then
        navPos, navSize = UDim2.new(0,10,0,76), UDim2.new(0,142,1,-114)
        contentPos, contentSize = UDim2.new(0,172,0,88), UDim2.new(1,-186,1,-126)
        compact = true
    elseif style == "Geniş Panel" then
        navPos, navSize = UDim2.new(0,14,0,76), UDim2.new(0,220,1,-114)
        contentPos, contentSize = UDim2.new(0,252,0,88), UDim2.new(1,-266,1,-126)
    elseif style == "Kart UI" then
        navPos, navSize = UDim2.new(0,20,0,92), UDim2.new(0,188,1,-146)
        contentPos, contentSize = UDim2.new(0,230,0,76), UDim2.new(1,-244,1,-114)
    elseif style == "Terminal UI" then
        navPos, navSize = UDim2.new(0,14,0,76), UDim2.new(0,184,1,-114)
        contentPos, contentSize = UDim2.new(0,216,0,88), UDim2.new(1,-230,1,-126)
    elseif style == "Neon UI" then
        horizontal = true
        navPos, navSize = UDim2.new(0.04,0,0,68), UDim2.new(0.92,0,0,48)
        contentPos, contentSize = UDim2.new(0,14,0,128), UDim2.new(1,-28,1,-166)
    elseif style == "Çift Sıra Tablar" then
        horizontal, twoRows = true, true
        navPos, navSize = UDim2.new(0,14,0,60), UDim2.new(1,-28,0,66)
        contentPos, contentSize = UDim2.new(0,14,0,138), UDim2.new(1,-28,1,-176)
    elseif style == "Köşeli UI" then
        navPos, navSize = UDim2.new(0,14,0,76), UDim2.new(0,172,1,-114)
        contentPos, contentSize = UDim2.new(0,204,0,88), UDim2.new(1,-218,1,-126)
    end
    accNavFlow(horizontal, compact, twoRows)
    if twoRows then
        local half = math.ceil(#tabs / 2)
        for _, t in ipairs(tabs) do t.Btn.Size = UDim2.new(0, math.max(84, math.floor((w-52)/half)), 0, 26) end
    elseif horizontal then
        local count = math.max(#tabs, 1)
        local width = math.max(compact and 78 or 92, math.floor((w-54) / math.min(count, 7)))
        for _, t in ipairs(tabs) do t.Btn.Size = UDim2.new(0, width, 1, -8) end
    end
    tabNav.Position, tabNav.Size = navPos, navSize
    tabNav.AutomaticSize = Enum.AutomaticSize.None
    tabNav.ClipsDescendants, tabNav.ScrollingEnabled = true, true
    contentArea.Position, contentArea.Size = contentPos, contentSize
    sideOverlay.Position, sideOverlay.Size, sideOverlay.Visible = navPos, navSize, true
    for _, t in ipairs(tabs) do t.Frame.Position, t.Frame.Size = UDim2.new(0,0,0,0), UDim2.new(1,0,1,0) end
    bottomBar.Position = UDim2.new(0,14,1,-34)
    bottomBar.Visible = true
    accApplyVisual(style)
    accSelectedStyle = style
end

local stylePage, styleTabData = CreateTab("Stil")
styleTabData.Btn.LayoutOrder = 14
AddLabel(stylePage, "ARAYÜZ STİLLERİ", false)
AddLabel(stylePage, "Sekmelerin konumunu ve arayüzün görünümünü değiştiren stillerden birini seç. ANA UI orijinal tasarımdır.", true)
for index, styleName in ipairs(accStyleNames) do
    local button = AddButton(stylePage, styleName, function()
        applyUILayout(styleName)
        pcall(function() if writefile then writefile(accStylePath, styleName) end end)
        if notify then notify("Arayüz Stili", styleName .. " uygulandı") end
    end)
    button.LayoutOrder = index + 10
end
applyUILayout(accSelectedStyle)

StatsService = game:GetService("Stats")
paletteKey = Enum.KeyCode.K
paletteCapture = false

-- Cursor unlock keybind (persisted independently from profile configs).
local ACC_CURSOR_KEY_FILE = "ACC_CURSOR_UNLOCK_KEY_V1.txt"
local ACC_CursorUnlockKey = Enum.KeyCode.P
local ACC_CursorKeyCapture = false
local ACC_CursorFree = false
local ACC_CursorSavedBehavior = nil
local ACC_CursorSavedIcon = nil
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(ACC_CURSOR_KEY_FILE) then
        local keyName = tostring(readfile(ACC_CURSOR_KEY_FILE)):gsub("%s+", "")
        local keyCode = Enum.KeyCode[keyName]
        if keyCode and keyCode ~= Enum.KeyCode.Unknown then ACC_CursorUnlockKey = keyCode end
    end
end)

local function ACC_IsMainUIVisible()
    return screenGui and screenGui.Parent and screenGui.Enabled and mainFrame and mainFrame.Visible
end

local function ACC_SetCursorFree(enabled)
    enabled = enabled == true
    if enabled and not ACC_CursorFree then
        ACC_CursorSavedBehavior = UIS.MouseBehavior
        ACC_CursorSavedIcon = UIS.MouseIconEnabled
    end
    ACC_CursorFree = enabled
    if enabled then
        pcall(function()
            UIS.MouseBehavior = Enum.MouseBehavior.Default
            UIS.MouseIconEnabled = true
        end)
    else
        pcall(function()
            if ACC_CursorSavedBehavior then UIS.MouseBehavior = ACC_CursorSavedBehavior end
            UIS.MouseIconEnabled = ACC_CursorSavedIcon ~= false
        end)
        ACC_CursorSavedBehavior, ACC_CursorSavedIcon = nil, nil
    end
end

-- Keep the pointer free while the hub is visible; restore the prior game state when hidden.
local ACC_CursorGuardConnection = RunService.RenderStepped:Connect(function()
    if not ACC_CursorFree then return end
    if ACC_IsMainUIVisible() then
        pcall(function()
            UIS.MouseBehavior = Enum.MouseBehavior.Default
            UIS.MouseIconEnabled = true
        end)
    else
        ACC_SetCursorFree(false)
    end
end)

accNotificationHistory = {}
accDeveloperLog = {}
paletteCommands = {}

function accLog(message, kind)
    local stamp = os.date("%H:%M:%S")
    table.insert(accDeveloperLog, 1, "[" .. stamp .. "] [" .. tostring(kind or "INFO") .. "] " .. tostring(message))
    while #accDeveloperLog > 35 do table.remove(accDeveloperLog) end
end

function accNotify(title, message, duration)
    local item = {time = os.date("%H:%M:%S"), title = tostring(title or "ACC Hub"), message = tostring(message or "")}
    table.insert(accNotificationHistory, 1, item)
    while #accNotificationHistory > 30 do table.remove(accNotificationHistory) end
    accLog(item.title .. ": " .. item.message, "NOTICE")
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = item.title,
            Text = item.message,
            Duration = duration or 3
        })
    end)
end

function accMakePanel(parent, name, size, position, z)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = Color3.fromRGB(13, 18, 27)
    frame.BorderSizePixel = 0
    frame.ZIndex = z or 30
    frame.Visible = false
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(95, 125, 170)
    stroke.Transparency = 0.45
    stroke.Thickness = 1
    return frame
end

-- [[ ANA SAYFA // KULLANICI PROFİL KARTI ]] --
local function accCreateProfileHeader(parent)
    local card = Instance.new("Frame")
    card.Name = "ACC_UserProfileHeader"
    card.Size = UDim2.new(1, 0, 0, 174)
    card.BackgroundColor3 = Color3.fromRGB(13, 13, 13)
    card.BorderSizePixel = 0
    card.LayoutOrder = -100
    card.ZIndex = 8
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

    local border = Instance.new("UIStroke")
    border.Color = Color3.fromRGB(85, 85, 85)
    border.Thickness = 1
    border.Transparency = 0.2
    border.Parent = card

    local avatar = Instance.new("ImageLabel")
    avatar.Name = "UserAvatar"
    avatar.Size = UDim2.fromOffset(112, 112)
    avatar.Position = UDim2.fromOffset(16, 27)
    avatar.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
    avatar.BorderSizePixel = 0
    avatar.ScaleType = Enum.ScaleType.Crop
    avatar.ZIndex = 9
    avatar.Parent = card
    Instance.new("UICorner", avatar).CornerRadius = UDim.new(0, 10)
    local avatarStroke = Instance.new("UIStroke", avatar)
    avatarStroke.Color = Color3.fromRGB(145, 145, 145)
    avatarStroke.Thickness = 1

    local welcome = Instance.new("TextLabel")
    welcome.Name = "WelcomeText"
    welcome.BackgroundTransparency = 1
    welcome.Position = UDim2.fromOffset(144, 16)
    welcome.Size = UDim2.new(1, -160, 0, 29)
    welcome.Font = Enum.Font.GothamBold
    welcome.Text = "Welcome, " .. tostring(player.Name)
    welcome.TextColor3 = Color3.fromRGB(245, 245, 245)
    welcome.TextSize = 21
    welcome.TextXAlignment = Enum.TextXAlignment.Left
    welcome.TextTruncate = Enum.TextTruncate.AtEnd
    welcome.ZIndex = 9
    welcome.Parent = card

    local username = Instance.new("TextLabel")
    username.Name = "UsernameText"
    username.BackgroundTransparency = 1
    username.Position = UDim2.fromOffset(145, 45)
    username.Size = UDim2.new(1, -160, 0, 18)
    username.Font = Enum.Font.Gotham
    username.Text = "@" .. tostring(player.Name)
    username.TextColor3 = Color3.fromRGB(160, 160, 160)
    username.TextSize = 12
    username.TextXAlignment = Enum.TextXAlignment.Left
    username.ZIndex = 9
    username.Parent = card

    local sharingStatus = Instance.new("TextLabel")
    sharingStatus.Name = "UserSharingStatus"
    sharingStatus.BackgroundTransparency = 1
    sharingStatus.Position = UDim2.fromOffset(145, 69)
    sharingStatus.Size = UDim2.new(1, -160, 0, 20)
    sharingStatus.Font = Enum.Font.GothamBold
    sharingStatus.Text = "KULLANICILAR PAYLAŞILIYOR: HAYIR"
    sharingStatus.TextColor3 = Color3.fromRGB(225, 170, 95)
    sharingStatus.TextSize = 10
    sharingStatus.TextXAlignment = Enum.TextXAlignment.Left
    sharingStatus.TextTruncate = Enum.TextTruncate.AtEnd
    sharingStatus.ZIndex = 9
    sharingStatus.Parent = card
    _G.ACC_SharingStatusLabel = sharingStatus

    local stats = Instance.new("Frame")
    stats.Name = "ProfileStats"
    stats.BackgroundTransparency = 1
    stats.Position = UDim2.fromOffset(144, 96)
    stats.Size = UDim2.new(1, -160, 0, 66)
    stats.ZIndex = 9
    stats.Parent = card
    local grid = Instance.new("UIGridLayout", stats)
    grid.CellSize = UDim2.new(0.5, -5, 0, 29)
    grid.CellPadding = UDim2.fromOffset(8, 4)
    grid.SortOrder = Enum.SortOrder.LayoutOrder

    local statLabels = {}
    local statData = {
        {key = "Age", title = "ACCOUNT AGE", value = tostring(player.AccountAge) .. " days"},
        {key = "Friends", title = "FRIENDS", value = "Loading..."},
        {key = "Followers", title = "FOLLOWERS", value = "Loading..."},
        {key = "Following", title = "FOLLOWING", value = "Loading..."},
    }
    for index, item in ipairs(statData) do
        local tile = Instance.new("Frame")
        tile.Name = item.key .. "Stat"
        tile.BackgroundColor3 = Color3.fromRGB(27, 27, 27)
        tile.BorderSizePixel = 0
        tile.LayoutOrder = index
        tile.ZIndex = 9
        tile.Parent = stats
        Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 6)

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(8, 3)
        title.Size = UDim2.new(1, -12, 0, 12)
        title.Font = Enum.Font.GothamBold
        title.Text = item.title
        title.TextColor3 = Color3.fromRGB(145, 145, 145)
        title.TextSize = 8
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.ZIndex = 10
        title.Parent = tile

        local value = Instance.new("TextLabel")
        value.Name = "Value"
        value.BackgroundTransparency = 1
        value.Position = UDim2.fromOffset(8, 15)
        value.Size = UDim2.new(1, -12, 0, 16)
        value.Font = Enum.Font.GothamSemibold
        value.Text = item.value
        value.TextColor3 = Color3.fromRGB(235, 235, 235)
        value.TextSize = 12
        value.TextXAlignment = Enum.TextXAlignment.Left
        value.ZIndex = 10
        value.Parent = tile
        statLabels[item.key] = value
    end

    task.spawn(function()
        local ok, image = pcall(function()
            return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if ok and avatar and avatar.Parent then avatar.Image = image end
    end)

    -- Count endpoints are fetched independently so a slow endpoint cannot freeze UI creation.
    local function fetchCount(endpoint, key)
        task.spawn(function()
            local ok, result = pcall(function()
                local body = game:HttpGet("https://friends.roblox.com/v1/users/" .. tostring(player.UserId) .. "/" .. endpoint .. "/count")
                local decoded = HttpService:JSONDecode(body)
                return tonumber(decoded.count)
            end)
            if statLabels[key] and statLabels[key].Parent then
                statLabels[key].Text = (ok and result) and tostring(result) or "Unavailable"
            end
        end)
    end
    fetchCount("friends", "Friends")
    fetchCount("followers", "Followers")
    fetchCount("followings", "Following")
    return card
end

accCreateProfileHeader(tabMain)
AddLabel(tabMain, "Ananistan Command Center", false)
AddLabel(tabMain, "Kontrol paneli • canlı oturum bilgileri • hızlı erişim", true)
dashboardStats = AddLabel(tabMain, "Yükleniyor...", true)
dashboardQuick = AddLabel(tabMain, "QUICK ACCESS", false)
AddButton(tabMain, "Komut Paletini Aç  [Ctrl + K]", function()
    if _G.ACC_OpenCommandPalette then _G.ACC_OpenCommandPalette() end
end)
AddButton(tabMain, "Tema Stüdyosuna Git", function() if tD8 and tD8.Select then tD8.Select() end end)
AddButton(tabMain, "Ayarlar ve Profil Yönetimi", function() if tD4 and tD4.Select then tD4.Select() end end)
AddButton(tabMain, "Oyuncu Araçlarına Git", function() if tD2 and tD2.Select then tD2.Select() end end)

paletteShade = Instance.new("TextButton")
paletteShade.Name = "ACC_PaletteShade"
paletteShade.Size = UDim2.fromScale(1, 1)
paletteShade.BackgroundColor3 = Color3.new(0, 0, 0)
paletteShade.BackgroundTransparency = 0.42
paletteShade.Text = ""
paletteShade.AutoButtonColor = false
paletteShade.Visible = false
paletteShade.ZIndex = 29
paletteShade.Parent = screenGui
palette = accMakePanel(screenGui, "ACC_CommandPalette", UDim2.new(0, 470, 0, 430), UDim2.new(0.5, -235, 0.5, -215), 30)
paletteShade.MouseButton1Click:Connect(function() palette.Visible = false; paletteShade.Visible = false end)
paletteTitle = Instance.new("TextLabel", palette)
paletteTitle.Size = UDim2.new(1, -28, 0, 30)
paletteTitle.Position = UDim2.new(0, 14, 0, 10)
paletteTitle.BackgroundTransparency = 1
paletteTitle.Text = "COMMAND PALETTE"
paletteTitle.TextColor3 = Color3.fromRGB(230, 238, 250)
paletteTitle.Font = Enum.Font.GothamBold
paletteTitle.TextSize = 14
paletteTitle.TextXAlignment = Enum.TextXAlignment.Left
paletteTitle.ZIndex = 31
paletteHint = Instance.new("TextLabel", palette)
paletteHint.Size = UDim2.new(1, -28, 0, 18)
paletteHint.Position = UDim2.new(0, 14, 0, 37)
paletteHint.BackgroundTransparency = 1
paletteHint.Text = "Sekme veya araç ara • ESC ile kapat"
paletteHint.TextColor3 = Color3.fromRGB(125, 145, 170)
paletteHint.Font = Enum.Font.Gotham
paletteHint.TextSize = 10
paletteHint.TextXAlignment = Enum.TextXAlignment.Left
paletteHint.ZIndex = 31
paletteSearch = Instance.new("TextBox", palette)
paletteSearch.Size = UDim2.new(1, -28, 0, 42)
paletteSearch.Position = UDim2.new(0, 14, 0, 64)
paletteSearch.BackgroundColor3 = Color3.fromRGB(22, 29, 42)
paletteSearch.TextColor3 = Color3.fromRGB(240, 245, 255)
paletteSearch.PlaceholderColor3 = Color3.fromRGB(120, 135, 158)
paletteSearch.PlaceholderText = "Ara: sekme, tema, ayar..."
paletteSearch.Text = ""
paletteSearch.ClearTextOnFocus = false
paletteSearch.Font = Enum.Font.Gotham
paletteSearch.TextSize = 13
paletteSearch.TextXAlignment = Enum.TextXAlignment.Left
paletteSearch.ZIndex = 32
Instance.new("UICorner", paletteSearch).CornerRadius = UDim.new(0, 9)
paletteSearchPad = Instance.new("UIPadding", paletteSearch)
paletteSearchPad.PaddingLeft = UDim.new(0, 12)
paletteResults = Instance.new("ScrollingFrame", palette)
paletteResults.Size = UDim2.new(1, -28, 1, -126)
paletteResults.Position = UDim2.new(0, 14, 0, 116)
paletteResults.BackgroundTransparency = 1
paletteResults.BorderSizePixel = 0
paletteResults.ScrollBarThickness = 3
paletteResults.CanvasSize = UDim2.new(0, 0, 0, 0)
paletteResults.AutomaticCanvasSize = Enum.AutomaticSize.Y
paletteResults.ZIndex = 31
paletteLayout = Instance.new("UIListLayout", paletteResults)
paletteLayout.Padding = UDim.new(0, 6)
paletteLayout.SortOrder = Enum.SortOrder.LayoutOrder
palettePad = Instance.new("UIPadding", paletteResults)
palettePad.PaddingBottom = UDim.new(0, 6)

function accAddPaletteCommand(label, category, callback)
    table.insert(paletteCommands, {label = label, category = category or "ACTION", callback = callback})
end
for _, tab in ipairs(tabs) do
    local captured = tab
    local tabName = captured.Btn.Text:gsub("^%s+", "")
    accAddPaletteCommand("Sekmeye Git: " .. tabName, "NAVIGATION", function()
        if captured.Select then captured.Select() end
        palette.Visible = false; paletteShade.Visible = false
    end)
end
accAddPaletteCommand("Tema: Varsayılan", "THEME", function() applyTheme("ϟϟ Theme"); palette.Visible = false; paletteShade.Visible = false end)
accAddPaletteCommand("Tema: Cyberpunk", "THEME", function() applyTheme("Cyberpunk"); palette.Visible = false; paletteShade.Visible = false end)
accAddPaletteCommand("Tema: Ocean Deep", "THEME", function() applyTheme("Ocean Deep"); palette.Visible = false; paletteShade.Visible = false end)
accAddPaletteCommand("Tema: Dracula", "THEME", function() applyTheme("Dracula"); palette.Visible = false; paletteShade.Visible = false end)
accAddPaletteCommand("Tema Stüdyosunu Aç", "DESIGN", function() tD8.Select(); palette.Visible = false; paletteShade.Visible = false end)
accAddPaletteCommand("Bildirim Geçmişini Aç", "SYSTEM", function() tD4.Select(); palette.Visible = false; paletteShade.Visible = false end)

function refreshPalette(query)
    for _, child in ipairs(paletteResults:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
    local q = string.lower(tostring(query or ""))
    local shown = 0
    for _, item in ipairs(paletteCommands) do
        if q == "" or string.find(string.lower(item.label), q, 1, true) or string.find(string.lower(item.category), q, 1, true) then
            shown += 1
            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, -4, 0, 38)
            row.BackgroundColor3 = Color3.fromRGB(22, 29, 42)
            row.Text = ""
            row.AutoButtonColor = false
            row.LayoutOrder = shown
            row.ZIndex = 32
            row.Parent = paletteResults
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
            local name = Instance.new("TextLabel", row)
            name.Size = UDim2.new(1, -100, 1, 0)
            name.Position = UDim2.new(0, 11, 0, 0)
            name.BackgroundTransparency = 1
            name.Text = item.label
            name.TextColor3 = Color3.fromRGB(220, 230, 245)
            name.TextSize = 12
            name.Font = Enum.Font.GothamMedium
            name.TextXAlignment = Enum.TextXAlignment.Left
            name.ZIndex = 33
            local tag = Instance.new("TextLabel", row)
            tag.Size = UDim2.new(0, 82, 1, 0)
            tag.Position = UDim2.new(1, -90, 0, 0)
            tag.BackgroundTransparency = 1
            tag.Text = item.category
            tag.TextColor3 = Color3.fromRGB(115, 145, 185)
            tag.TextSize = 9
            tag.Font = Enum.Font.Code
            tag.TextXAlignment = Enum.TextXAlignment.Right
            tag.ZIndex = 33
            row.MouseEnter:Connect(function() smoothTween(row, {BackgroundColor3 = Color3.fromRGB(38, 52, 73)}, 0.1) end)
            row.MouseLeave:Connect(function() smoothTween(row, {BackgroundColor3 = Color3.fromRGB(22, 29, 42)}, 0.12) end)
            row.MouseButton1Click:Connect(function() pcall(item.callback); accLog("Command executed: " .. item.label) end)
        end
    end
    if shown == 0 then
        local empty = Instance.new("TextLabel", paletteResults)
        empty.Size = UDim2.new(1, 0, 0, 38)
        empty.BackgroundTransparency = 1
        empty.Text = "Sonuç bulunamadı"
        empty.TextColor3 = Color3.fromRGB(140, 150, 170)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.ZIndex = 32
    end
end
paletteSearch:GetPropertyChangedSignal("Text"):Connect(function() refreshPalette(paletteSearch.Text) end)
refreshPalette("")
function openPalette()
    palette.Visible = true
    paletteShade.Visible = true
    paletteSearch.Text = ""
    refreshPalette("")
    task.defer(function() pcall(function() paletteSearch:CaptureFocus() end) end)
end
_G.ACC_OpenCommandPalette = openPalette

UIS.InputBegan:Connect(function(input, processed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if ACC_CursorKeyCapture then
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            ACC_CursorUnlockKey = input.KeyCode
            ACC_CursorKeyCapture = false
            pcall(function() if type(writefile) == "function" then writefile(ACC_CURSOR_KEY_FILE, ACC_CursorUnlockKey.Name) end end)
            if _G.ACC_CursorKeyLabel then _G.ACC_CursorKeyLabel.Text = "İmleç serbest bırakma: " .. ACC_CursorUnlockKey.Name end
            accNotify("Keybind güncellendi", "İmleç tuşu: " .. ACC_CursorUnlockKey.Name, 2)
        end
        return
    end
    if input.KeyCode == ACC_CursorUnlockKey and ACC_IsMainUIVisible() then
        ACC_SetCursorFree(not ACC_CursorFree)
        accNotify("İmleç", ACC_CursorFree and "Serbest: imleç görünür ve hareket ettirilebilir." or "Oyun imleç davranışı geri yüklendi.", 2)
        return
    end
    if paletteCapture then
        if input.KeyCode ~= Enum.KeyCode.Unknown then
            paletteKey = input.KeyCode
            paletteCapture = false
            if _G.ACC_PaletteKeyLabel then _G.ACC_PaletteKeyLabel.Text = "Komut paleti: " .. paletteKey.Name end
            accNotify("Keybind güncellendi", "Komut paleti: " .. paletteKey.Name, 2)
        end
        return
    end
    if input.KeyCode == Enum.KeyCode.Escape and palette.Visible then
        palette.Visible = false; paletteShade.Visible = false
        return
    end
    if input.KeyCode == paletteKey and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
        openPalette()
    end
end)

-- Free Designing: drag the major UI surfaces and persist their positions.
local ACC_FREE_DESIGN_FILE = "ACC_FREE_DESIGN_LAYOUT_V1.json"
local accFreeDesignMode = false
local accFreeDesignTargets = {
    {id = "topbar", object = topbar},
    {id = "headerDivider", object = headerDivider}, {id = "tabNav", object = tabNav},
    {id = "contentArea", object = contentArea}, {id = "bottomBar", object = bottomBar},
    {id = "sideOverlay", object = sideOverlay},
}
local accFreeDesignDefaults = {}
for _, item in ipairs(accFreeDesignTargets) do
    if item.object then
        local p = item.object.Position
        accFreeDesignDefaults[item.id] = {p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset}
    end
end
local accFreeDesignStrokes = {}
local accFreeDesignKnown = {}
for _, item in ipairs(accFreeDesignTargets) do accFreeDesignKnown[item.id] = true end
local accFreeDesignPrepared = false
local function accFreeDesignAttach(item)
    local object = item.object
    if object:GetAttribute("ACC_FreeDesignBound") then return end
    object:SetAttribute("ACC_FreeDesignBound", true)
    local dragging, startInput, startPosition = false, nil, nil
    object.InputBegan:Connect(function(input)
        if not accFreeDesignMode or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        dragging, startInput, startPosition = true, input.Position, object.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - startInput
        object.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end)
end
local function accFreeDesignPrepareAll()
    if accFreeDesignPrepared then return end
    accFreeDesignPrepared = true
    local function freezeChildren(parent, prefix)
        local layout = parent:FindFirstChildOfClass("UIListLayout")
        if layout then layout.Enabled = false end
        local index = 0
        for _, object in ipairs(parent:GetChildren()) do
            if object:IsA("GuiObject") and object.Visible then
                index += 1
                local id = prefix .. "_" .. tostring(index)
                if not accFreeDesignKnown[id] then
                    -- Preserve the rendered location before disabling the layout.
                    local x = object.AbsolutePosition.X - parent.AbsolutePosition.X + (parent:IsA("ScrollingFrame") and parent.CanvasPosition.X or 0)
                    local y = object.AbsolutePosition.Y - parent.AbsolutePosition.Y + (parent:IsA("ScrollingFrame") and parent.CanvasPosition.Y or 0)
                    object.Position = UDim2.fromOffset(x, y)
                    local item = {id = id, object = object, dynamic = true}
                    table.insert(accFreeDesignTargets, item)
                    accFreeDesignKnown[id] = true
                    accFreeDesignAttach(item)
                end
            end
        end
    end
    freezeChildren(tabNav, "tab")
    for i, tab in ipairs(tabs) do
        if tab.Frame then freezeChildren(tab.Frame, "page" .. tostring(i)) end
    end
end
local function accFreeDesignSet(enabled)
    accFreeDesignMode = enabled == true
    _G.ACC_FreeDesignMode = accFreeDesignMode
    if accFreeDesignMode then
        -- Cancel any regular window drag that started before design mode opened.
        dragging, dragInput = false, nil
        accFreeDesignPrepareAll()
    end
    for _, item in ipairs(accFreeDesignTargets) do
        local object = item.object
        if object and object.Parent then
            object.Active = accFreeDesignMode
            local stroke = accFreeDesignStrokes[item.id]
            if not stroke then
                stroke = Instance.new("UIStroke")
                stroke.Name = "ACC_FreeDesignOutline"
                stroke.Thickness = 1
                stroke.Color = Color3.fromRGB(255, 255, 255)
                stroke.Transparency = 0.2
                stroke.Parent = object
                accFreeDesignStrokes[item.id] = stroke
            end
            stroke.Enabled = accFreeDesignMode
        end
    end
end
local function accFreeDesignSave(skipDynamic)
    local layout = {version = 1, items = {}}
    for _, item in ipairs(accFreeDesignTargets) do
        local object = item.object
        if object and object.Parent and not (skipDynamic and item.dynamic) then
            local p = object.Position
            layout.items[item.id] = {p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset}
        end
    end
    local ok = pcall(function()
        assert(type(writefile) == "function", "writefile desteklenmiyor")
        writefile(ACC_FREE_DESIGN_FILE, HttpService:JSONEncode(layout))
    end)
    accNotify("Free Designing", ok and "Düzen kaydedildi." or "Kaydetme desteği yok.", 3)
end
local function accFreeDesignLoad(silent)
    local ok, layout = pcall(function()
        assert(type(isfile) == "function" and type(readfile) == "function" and isfile(ACC_FREE_DESIGN_FILE), "kayıt yok")
        return HttpService:JSONDecode(readfile(ACC_FREE_DESIGN_FILE))
    end)
    if not ok or type(layout) ~= "table" or type(layout.items) ~= "table" then
        if not silent then accNotify("Free Designing", "Kayıtlı düzen bulunamadı.", 3) end
        return
    end
    for id in pairs(layout.items) do
        if tostring(id):match("^tab_") or tostring(id):match("^page") then
            accFreeDesignPrepareAll()
            break
        end
    end
    for _, item in ipairs(accFreeDesignTargets) do
        local p = layout.items[item.id]
        if item.object and item.object.Parent and type(p) == "table" then
            item.object.Position = UDim2.new(tonumber(p[1]) or 0, tonumber(p[2]) or 0, tonumber(p[3]) or 0, tonumber(p[4]) or 0)
        end
    end
    accNotify("Free Designing", "Kaydedilen düzen yüklendi.", 3)
end
local function accFreeDesignReset()
    for _, item in ipairs(accFreeDesignTargets) do
        local p = accFreeDesignDefaults[item.id]
        if item.object and item.object.Parent and p then
            item.object.Position = UDim2.new(p[1], p[2], p[3], p[4])
        end
    end
    -- Layout-driven controls return to their original automatic placement.
    if tabLayout then tabLayout.Enabled = true end
    for _, tab in ipairs(tabs) do
        local layout = tab.Frame and tab.Frame:FindFirstChildOfClass("UIListLayout")
        if layout then layout.Enabled = true end
    end
    for i = #accFreeDesignTargets, 1, -1 do
        if accFreeDesignTargets[i].dynamic then
            accFreeDesignKnown[accFreeDesignTargets[i].id] = nil
            table.remove(accFreeDesignTargets, i)
        end
    end
    accFreeDesignPrepared = false
    accFreeDesignSave(true)
    accNotify("Düzen", "Varsayılan yerleşim geri yüklendi.", 3)
end
for _, item in ipairs(accFreeDesignTargets) do
    local object = item.object
    if object then
        local dragging, startInput, startPosition = false, nil, nil
        object.InputBegan:Connect(function(input)
            if not accFreeDesignMode or input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            dragging, startInput, startPosition = true, input.Position, object.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging or input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            local delta = input.Position - startInput
            object.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end)
    end
end
local accFreeDesignButton
accFreeDesignButton = AddButton(tabDesigner, "DÜZENLEME MODU: KAPALI", function()
    accFreeDesignSet(not accFreeDesignMode)
    local label = accFreeDesignButton and accFreeDesignButton:FindFirstChildWhichIsA("TextLabel")
    if label then label.Text = accFreeDesignMode and "DÜZENLEME MODU: AÇIK" or "DÜZENLEME MODU: KAPALI" end
end)
AddButton(tabDesigner, "YERLERİ KAYDET", accFreeDesignSave)
AddButton(tabDesigner, "YERLERİ SIFIRLA", accFreeDesignReset)
task.defer(function() accFreeDesignLoad(true) end)

AddLabel(tabDesigner, "THEME STUDIO / LIVE CUSTOMIZATION", false)
AddLabel(tabDesigner, "Özel vurgu rengi, arayüz ölçeği ve animasyon hızını canlı düzenle.", true)
AddColorPicker(tabDesigner, "Özel vurgu rengi", themeData["Custom Designer"].Accent, function(color)
    themeData["Custom Designer"].Accent = color
    -- otomatik uygulama kaldırıldı; Apply butonu kullan
    accLog("Custom accent updated")
end)

AddColorPicker(tabDesigner, "Özel ana arka plan", themeData["Custom Designer"].MainBG, function(color)
    themeData["Custom Designer"].MainBG = color
    -- otomatik uygulama kaldırıldı; Apply butonu kullan
end)
AddColorPicker(tabDesigner, "Özel üst çubuk / sekme paneli", themeData["Custom Designer"].TopbarBG, function(color)
    themeData["Custom Designer"].TopbarBG = color
    -- otomatik uygulama kaldırıldı; Apply butonu kullan
end)
AddColorPicker(tabDesigner, "Özel buton rengi", themeData["Custom Designer"].ButtonBG, function(color)
    themeData["Custom Designer"].ButtonBG = color
    -- otomatik uygulama kaldırıldı; Apply butonu kullan
end)
AddColorPicker(tabDesigner, "Özel yazı rengi", themeData["Custom Designer"].Text, function(color)
    themeData["Custom Designer"].Text = color
    -- otomatik uygulama kaldırıldı; Apply butonu kullan
end)
AddColorPicker(tabDesigner, "Özel pasif sekme rengi", themeData["Custom Designer"].UnselectedTabBtn, function(color)
    themeData["Custom Designer"].UnselectedTabBtn = color
    -- otomatik uygulama kaldırıldı; Apply butonu kullan
end)
setScale = AddSlider(tabDesigner, "Arayüz ölçeği", 0.82, 1.18, 1, function(value)
    menuUserScale = value
    if menuScale then menuScale.Scale = value end
end)
setMotion = AddSlider(tabDesigner, "Animasyon hızı", 0.45, 1.8, 1, function(value)
    -- Slider sağa gittikçe tween süresi kısalır: büyük değer = daha hızlı animasyon.
    accMotionMultiplier = 1 / math.max(0.05, value)
end)
AddButton(tabDesigner, "Arayüz ölçeğini sıfırla", function() menuUserScale = 1; setScale(1); menuScale.Scale = 1 end)
AddButton(tabDesigner, "Animasyon hızını sıfırla", function() setMotion(1); accMotionMultiplier = 1 end)
AddButton(tabDesigner, "Tema Stüdyosu: Özel temayı uygula", function() applyTheme("Custom Designer"); accNotify("Tema uygulandı", "Custom Designer aktif", 2) end)

AddLabel(tabDesigner, "WIDGET SYSTEM", false)
AddToggle(tabDesigner, "Canlı alt durum çubuğu", true, function(state)
    bottomBar.Visible = state
end)
AddToggle(tabDesigner, "Ambient arka plan efektleri", true, function(state)
    if ambientLayer then ambientLayer.Visible = state end
end)
AddToggle(tabDesigner, "Blur efekti", true, function(state)
    if blurEffect then blurEffect.Size = state and 8 or 0 end
end)

-- Gelen TELL bildirimi sesi: ilk kurulumda açık, tercih cihazda saklanır.
local ACC_TellSoundEnabled = true
local ACC_TellSoundSettingsFile = "ACC_TELL_SOUND_SETTINGS_V1.txt"
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function"
        and isfile(ACC_TellSoundSettingsFile) then
        ACC_TellSoundEnabled = tostring(readfile(ACC_TellSoundSettingsFile)) ~= "0"
    end
end)
local function ACC_SaveTellSoundSetting()
    pcall(function()
        if type(writefile) == "function" then
            writefile(ACC_TellSoundSettingsFile, ACC_TellSoundEnabled and "1" or "0")
        end
    end)
end

-- Mesajlar > Ayarlar: bu cihazda çalacak varsayılan gelen TELL sesi.
-- Gönderen CUSTOM ses seçerse, gönderenin sesi yerel tercihin üzerine geçer.
local ACC_IncomingSoundMode = "main"
local ACC_IncomingCustomSoundId = ""
local ACC_IncomingSoundSettingsFile = "ACC_INCOMING_SOUND_SETTINGS_V1.json"
local function ACC_LoadIncomingSoundSettings()
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function"
            and isfile(ACC_IncomingSoundSettingsFile) then
            local data = HttpService:JSONDecode(readfile(ACC_IncomingSoundSettingsFile))
            if type(data) == "table" then
                ACC_IncomingSoundMode = data.mode == "custom" and "custom" or "main"
                ACC_IncomingCustomSoundId = tostring(data.soundId or ""):gsub("%D", ""):sub(1, 20)
            end
        end
    end)
end
local function ACC_SaveIncomingSoundSettings()
    pcall(function()
        if type(writefile) == "function" then
            writefile(ACC_IncomingSoundSettingsFile, HttpService:JSONEncode({
                mode = ACC_IncomingSoundMode,
                soundId = ACC_IncomingCustomSoundId
            }))
        end
    end)
end
ACC_LoadIncomingSoundSettings()

AddLabel(tabSettings, "NOTIFICATION CENTER", false)
notificationSummary = AddLabel(tabSettings, "Henüz bildirim yok.", true)
AddButton(tabSettings, "Bildirim geçmişini yenile", function()
    local lines = {}
    for i = 1, math.min(#accNotificationHistory, 8) do
        local n = accNotificationHistory[i]
        table.insert(lines, n.time .. "  " .. n.title .. " — " .. n.message)
    end
    notificationSummary.Text = #lines > 0 and table.concat(lines, "\n") or "Henüz bildirim yok."
end)
AddButton(tabSettings, "Test bildirimi gönder", function() accNotify("ACC Hub", "Bildirim merkezi düzgün çalışıyor.", 3) end)
AddToggle(tabSettings, "Gelen TELL mesaj sesi (18595195017)", ACC_TellSoundEnabled, function(state)
    ACC_TellSoundEnabled = state and true or false
    ACC_SaveTellSoundSetting()
    accNotify("ACC Pager", ACC_TellSoundEnabled and "Mesaj sesi açıldı." or "Mesaj sesi kapatıldı.", 3)
end)
AddButton(tabSettings, "Bildirim geçmişini temizle", function()
    for i = #accNotificationHistory, 1, -1 do table.remove(accNotificationHistory, i) end
    notificationSummary.Text = "Bildirim geçmişi temizlendi."
end)
AddLabel(tabSettings, "AUTO FPS UNLOCKER: HER ZAMAN AÇIK", false)
AddLabel(tabSettings, type(setfpscap) == "function" and "Durum: Executor FPS kilidi kaldırma desteği algılandı | hedef: 1000 FPS" or "Durum: setfpscap desteği bulunamadı; bu executor FPS kilidini kaldıramıyor.", true)
AddLabel(tabSettings, "Not: 400+ FPS garanti değildir; gerçek FPS cihaz, ekran ve oyun yüküne bağlıdır. Bu özellik script çalışırken otomatik uygulanır.", true)

AddLabel(tabSettings, "KEYBIND MANAGER", false)
paletteKeyLabel = AddLabel(tabSettings, "Komut paleti: LeftControl + " .. paletteKey.Name, false)
_G.ACC_PaletteKeyLabel = paletteKeyLabel
AddButton(tabSettings, "Komut paleti tuşunu değiştir", function()
    paletteCapture = true
    paletteKeyLabel.Text = "Komut paleti için bir tuşa bas..."
    accNotify("Keybind", "Şimdi yeni tuşa bas.", 3)
end)
_G.ACC_CursorKeyLabel = AddLabel(tabSettings, "İmleç serbest bırakma: " .. ACC_CursorUnlockKey.Name, false)
AddButton(tabSettings, "İmleç serbest bırakma tuşunu değiştir", function()
    ACC_CursorKeyCapture = true
    _G.ACC_CursorKeyLabel.Text = "İmleç tuşu için yeni bir tuşa bas..."
    accNotify("Keybind", "İmleç serbest bırakma için yeni tuşa bas.", 3)
end)
AddLabel(tabSettings, "Kullanım: UI açıkken atanmış tuşa basınca imleç serbest kalır; tekrar basınca önceki davranışına döner.", true)
AddLabel(tabSettings, "DEVELOPER CONSOLE", false)
developerLogLabel = AddLabel(tabSettings, "Kayıt bekleniyor...", true)
AddButton(tabSettings, "Son sistem kayıtlarını göster", function()
    developerLogLabel.Text = #accDeveloperLog > 0 and table.concat(accDeveloperLog, "\n") or "Henüz kayıt yok."
end)
AddButton(tabSettings, "Sistem kayıtlarını temizle", function()
    for i = #accDeveloperLog, 1, -1 do table.remove(accDeveloperLog, i) end
    developerLogLabel.Text = "Kayıtlar temizlendi."
end)
AddLabel(tabSettings, "PROFILE SYSTEM", false)
AddLabel(tabSettings, "Mevcut ACC Config Manager; profil kaydetme, yükleme, silme ve liste yenileme işlemlerini yönetir.", true)

dashboardRunning = true
task.spawn(function()
    while dashboardRunning and screenGui and screenGui.Parent do
        task.wait(2)
        local fpsText = statusFPS and statusFPS.Text or "FPS / --"
        local memoryText = "-- MB"
        pcall(function() memoryText = string.format("%.1f MB", StatsService:GetTotalMemoryUsageMb()) end)
        local playerCount = #Players:GetPlayers()
        if dashboardStats and dashboardStats.Parent then
            dashboardStats.Text = "LIVE SESSION\nOyuncu: " .. playerCount .. "/" .. tostring(Players.MaxPlayers)
                .. "\n" .. fpsText .. "\nBellek: " .. memoryText
                .. "\nPlace ID: " .. tostring(game.PlaceId)
        end
    end
end)
screenGui.AncestryChanged:Connect(function(_, parent)
    if parent == nil then dashboardRunning = false end
end)
accLog("ACC Command Center initialized")

task.defer(function() if tabs[1] and tabs[1].Select then tabs[1].Select() end end)


-- [[ ANANISTAN BODYCAM / OYUNCULAR SİSTEMİ ]] --
_G.ananistancommandcenterBodycamState = _G.ananistancommandcenterBodycamState or {
    recordings = {},
    recording = false,
    recordingFrames = nil,
    recordingStarted = 0,
    recordingConn = nil,
    playbackConn = nil,
    selectedUserId = nil,
    playerListFrame = nil,
    bodycamListFrame = nil,
    statusLabel = nil,
    selectedPlayerLabel = nil,
}

_G.ananistancommandcenterBodycamState.selectedUserId = _G.ananistancommandcenterBodycamState.selectedUserId or player.UserId

_G.ananistancommandcenterBodycamCreateHUD = _G.ananistancommandcenterBodycamCreateHUD or function()
    local st = _G.ananistancommandcenterBodycamState
    if st.hud and st.hud.Parent then return st.hud end
    local hud = Instance.new("ScreenGui")
    hud.Name = "ANANISTAN_BodycamHUD"
    hud.IgnoreGuiInset = true
    hud.ResetOnSpawn = false
    hud.DisplayOrder = 999999
    hud.Enabled = false
    hud.Parent = CoreGui

    local top = Instance.new("Frame")
    top.Size = UDim2.new(1,0,0,42)
    top.BackgroundTransparency = 1
    top.Parent = hud

    local brand = Instance.new("TextLabel")
    brand.Size = UDim2.new(0,190,0,34)
    brand.Position = UDim2.new(0,18,0,10)
    brand.BackgroundTransparency = 1
    brand.Text = "ANANISTAN  BODYCAM"
    brand.TextColor3 = Color3.fromRGB(235,235,235)
    brand.TextStrokeTransparency = 0.35
    brand.Font = Enum.Font.GothamBold
    brand.TextSize = 17
    brand.TextXAlignment = Enum.TextXAlignment.Left
    brand.Parent = top

    local rec = Instance.new("TextLabel")
    rec.Size = UDim2.new(0,170,0,30)
    rec.Position = UDim2.new(0.5,-85,0,10)
    rec.BackgroundTransparency = 1
    rec.Text = "●  REC 00:00:00"
    rec.TextColor3 = Color3.fromRGB(255,70,70)
    rec.TextStrokeTransparency = 0.25
    rec.Font = Enum.Font.GothamBold
    rec.TextSize = 16
    rec.Parent = top

    local cam = Instance.new("TextLabel")
    cam.Size = UDim2.new(0,210,0,30)
    cam.Position = UDim2.new(1,-228,0,10)
    cam.BackgroundTransparency = 1
    cam.Text = "CAM 01  •  LIVE"
    cam.TextColor3 = Color3.fromRGB(220,220,220)
    cam.TextStrokeTransparency = 0.3
    cam.Font = Enum.Font.GothamBold
    cam.TextSize = 13
    cam.TextXAlignment = Enum.TextXAlignment.Right
    cam.Parent = top

    local bottom = Instance.new("Frame")
    bottom.Size = UDim2.new(1,0,0,72)
    bottom.Position = UDim2.new(0,0,1,-72)
    bottom.BackgroundTransparency = 1
    bottom.Parent = hud

    local leftInfo = Instance.new("TextLabel")
    leftInfo.Size = UDim2.new(0,340,0,55)
    leftInfo.Position = UDim2.new(0,18,0,4)
    leftInfo.BackgroundTransparency = 1
    leftInfo.Text = "MIC  ON  •  AUDIO  ON\nSTATUS  RECORDING"
    leftInfo.TextColor3 = Color3.fromRGB(220,220,220)
    leftInfo.TextStrokeTransparency = 0.35
    leftInfo.Font = Enum.Font.Code
    leftInfo.TextSize = 12
    leftInfo.TextXAlignment = Enum.TextXAlignment.Left
    leftInfo.TextYAlignment = Enum.TextYAlignment.Top
    leftInfo.Parent = bottom

    local rightInfo = Instance.new("TextLabel")
    rightInfo.Size = UDim2.new(0,360,0,55)
    rightInfo.Position = UDim2.new(1,-378,0,4)
    rightInfo.BackgroundTransparency = 1
    rightInfo.Text = "ANANISTAN UNIT\n00.000000, 00.000000"
    rightInfo.TextColor3 = Color3.fromRGB(220,220,220)
    rightInfo.TextStrokeTransparency = 0.35
    rightInfo.Font = Enum.Font.Code
    rightInfo.TextSize = 12
    rightInfo.TextXAlignment = Enum.TextXAlignment.Right
    rightInfo.TextYAlignment = Enum.TextYAlignment.Top
    rightInfo.Parent = bottom

    local frameTag = Instance.new("TextLabel")
    frameTag.Size = UDim2.new(0,230,0,24)
    frameTag.Position = UDim2.new(0.5,-115,1,-30)
    frameTag.BackgroundTransparency = 1
    frameTag.Text = "BODYCAM • 1080P • ANANISTAN"
    frameTag.TextColor3 = Color3.fromRGB(180,180,180)
    frameTag.TextStrokeTransparency = 0.45
    frameTag.Font = Enum.Font.GothamMedium
    frameTag.TextSize = 10
    frameTag.Parent = bottom

    st.hud = hud
    st.hudRec = rec
    st.hudCam = cam
    st.hudLeft = leftInfo
    st.hudRight = rightInfo
    st.hudFrameTag = frameTag
    return hud
end

_G.ananistancommandcenterBodycamSetHUD = _G.ananistancommandcenterBodycamSetHUD or function(enabled, mode, elapsed)
    local hud = _G.ananistancommandcenterBodycamCreateHUD()
    local st = _G.ananistancommandcenterBodycamState
    hud.Enabled = enabled == true
    if not hud.Enabled then return end
    elapsed = tonumber(elapsed) or 0
    local total = math.max(0, math.floor(elapsed))
    local h = math.floor(total/3600)
    local m = math.floor((total%3600)/60)
    local sec = total%60
    local stamp = string.format("%02d:%02d:%02d", h,m,sec)
    if st.hudRec then
        st.hudRec.Text = (mode == "PLAYBACK" and "●  PLAY  " or "●  REC  ") .. stamp
        st.hudRec.TextColor3 = mode == "PLAYBACK" and Color3.fromRGB(255,195,70) or Color3.fromRGB(255,70,70)
    end
    if st.hudCam then st.hudCam.Text = mode == "PLAYBACK" and "CAM 01  •  PLAYBACK" or "CAM 01  •  LIVE" end
    if st.hudLeft then st.hudLeft.Text = mode == "PLAYBACK" and "MIC  --  •  AUDIO  --\nSTATUS  PLAYBACK" or "MIC  ON  •  AUDIO  ON\nSTATUS  RECORDING" end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local pos = root and root.Position or Vector3.zero
    if st.hudRight then
        st.hudRight.Text = string.format("ANANISTAN UNIT\n%+.3f, %+.3f, %+.3f", pos.X, pos.Y, pos.Z)
    end
end

_G.ananistancommandcenterBodycamSetHUD(false)

_G.ananistancommandcenterBodycamFileName = _G.ananistancommandcenterBodycamFileName or "ananistancommandcenter_Bodycams.json"

_G.ananistancommandcenterBodycamSerializeCFrame = function(cf)
    local a,b,c,d,e,f,g,h,i,j,k,l = cf:GetComponents()
    return {a,b,c,d,e,f,g,h,i,j,k,l}
end

_G.ananistancommandcenterBodycamDeserializeCFrame = function(data)
    if type(data) ~= "table" or #data < 12 then return nil end
    local ok, cf = pcall(function()
        return CFrame.new(table.unpack(data, 1, 12))
    end)
    return ok and cf or nil
end

_G.ananistancommandcenterBodycamHasFileIO = function()
    return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

_G.ananistancommandcenterBodycamSaveToFile = function()
    local st = _G.ananistancommandcenterBodycamState
    if not _G.ananistancommandcenterBodycamHasFileIO() then
        st.fileStatus = "File API yok - sadece oturum belleği"
        return false
    end

    local payload = {version = 1, games = {}}
    local okDecode = pcall(function()
        if isfile(_G.ananistancommandcenterBodycamFileName) then
            local raw = readfile(_G.ananistancommandcenterBodycamFileName)
            if raw and raw ~= "" then
                local decoded = HttpService:JSONDecode(raw)
                if type(decoded) == "table" then payload = decoded end
            end
        end
    end)
    if not okDecode or type(payload.games) ~= "table" then payload = {version = 1, games = {}} end

    local placeKey = tostring(game.PlaceId)
    payload.games[placeKey] = payload.games[placeKey] or {}
    local encodedRecords = {}
    for userId, records in pairs(st.recordings or {}) do
        local encoded = {}
        for _, rec in ipairs(records or {}) do
            local frames = {}
            for _, frame in ipairs(rec.frames or {}) do
                local cfData = _G.ananistancommandcenterBodycamSerializeCFrame(frame.cf)
                if cfData then
                    frames[#frames + 1] = {t = frame.t, cf = cfData, fov = frame.fov}
                end
            end
            encoded[#encoded + 1] = {
                duration = rec.duration or (frames[#frames] and frames[#frames].t) or 0,
                created = rec.created or os.time(),
                frames = frames
            }
        end
        payload.games[placeKey][tostring(userId)] = encoded
    end

    local encodedText
    local okEncode = pcall(function()
        encodedText = HttpService:JSONEncode(payload)
    end)
    if not okEncode or not encodedText then
        st.fileStatus = "Bodycam JSON oluşturulamadı"
        return false
    end

    local okWrite = pcall(function() writefile(_G.ananistancommandcenterBodycamFileName, encodedText) end)
    if okWrite then
        st.fileStatus = "Kayıtlar dosyaya kaydedildi"
        return true
    end
    st.fileStatus = "Dosyaya yazılamadı"
    return false
end

_G.ananistancommandcenterBodycamLoadFromFile = function()
    local st = _G.ananistancommandcenterBodycamState
    if not _G.ananistancommandcenterBodycamHasFileIO() then
        st.fileStatus = "File API yok - sadece oturum belleği"
        return false
    end
    if not isfile(_G.ananistancommandcenterBodycamFileName) then
        st.fileStatus = "Bodycam dosyası henüz yok"
        return false
    end

    local raw
    local okRead = pcall(function() raw = readfile(_G.ananistancommandcenterBodycamFileName) end)
    if not okRead or not raw or raw == "" then
        st.fileStatus = "Bodycam dosyası okunamadı"
        return false
    end

    local payload
    local okDecode = pcall(function() payload = HttpService:JSONDecode(raw) end)
    if not okDecode or type(payload) ~= "table" or type(payload.games) ~= "table" then
        st.fileStatus = "Bodycam dosyası bozuk"
        return false
    end

    local gameData = payload.games[tostring(game.PlaceId)] or {}
    st.recordings = {}
    for userId, records in pairs(gameData) do
        local userRecords = {}
        for _, rec in ipairs(records or {}) do
            local frames = {}
            for _, frame in ipairs(rec.frames or {}) do
                local cf = _G.ananistancommandcenterBodycamDeserializeCFrame(frame.cf)
                if cf then
                    frames[#frames + 1] = {t = tonumber(frame.t) or 0, cf = cf, fov = tonumber(frame.fov) or 70}
                end
            end
            if #frames >= 2 then
                userRecords[#userRecords + 1] = {
                    duration = tonumber(rec.duration) or frames[#frames].t,
                    created = tonumber(rec.created) or 0,
                    frames = frames
                }
            end
        end
        while #userRecords > 25 do table.remove(userRecords, 1) end
        st.recordings[tonumber(userId) or userId] = userRecords
    end
    st.fileStatus = "Bodycam kayıtları dosyadan yüklendi"
    return true
end

_G.ananistancommandcenterBodycamStopPlayback = function()
    local st = _G.ananistancommandcenterBodycamState
    if st.playbackConn then
        pcall(function() st.playbackConn:Disconnect() end)
        st.playbackConn = nil
    end
    st.playback = false
    _G.ananistancommandcenterBodycamSetHUD(false)
    local cam = workspace.CurrentCamera
    if cam then
        pcall(function()
            cam.CameraType = Enum.CameraType.Custom
            local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            if hum then cam.CameraSubject = hum end
        end)
    end
end

pcall(function() _G.ananistancommandcenterBodycamLoadFromFile() end)

_G.ananistancommandcenterBodycamRefreshList = function()
    local st = _G.ananistancommandcenterBodycamState
    local frame = st.bodycamListFrame
    if not frame then return end
    for _, child in ipairs(frame:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end

    local userId = st.selectedUserId or player.UserId
    local records = st.recordings[userId] or {}
    for index, rec in ipairs(records) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 44)
        row.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        row.BorderSizePixel = 0
        row.Parent = frame
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -150, 1, 0)
        title.Position = UDim2.new(0, 10, 0, 0)
        title.BackgroundTransparency = 1
        title.Text = string.format("Bodycam %02d  |  %.1fs", index, rec.duration or 0)
        title.TextColor3 = Color3.fromRGB(220, 220, 240)
        title.Font = Enum.Font.GothamMedium
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = row

        local play = Instance.new("TextButton")
        play.Size = UDim2.new(0, 62, 0, 28)
        play.Position = UDim2.new(1, -135, 0.5, -14)
        play.BackgroundColor3 = Color3.fromRGB(50, 110, 65)
        play.Text = "Oynat"
        play.TextColor3 = Color3.fromRGB(255,255,255)
        play.Font = Enum.Font.GothamBold
        play.TextSize = 11
        play.Parent = row
        Instance.new("UICorner", play).CornerRadius = UDim.new(0, 6)
        play.MouseButton1Click:Connect(function()
            if not rec.frames or #rec.frames < 2 then return end
            _G.ananistancommandcenterBodycamStopPlayback()
            local cam = workspace.CurrentCamera
            if not cam then return end
            st.playback = true
            _G.ananistancommandcenterBodycamSetHUD(true, "PLAYBACK", 0)
            local oldType = cam.CameraType
            local oldSubject = cam.CameraSubject
            local oldFov = cam.FieldOfView
            cam.CameraType = Enum.CameraType.Scriptable
            local started = os.clock()
            local frames = rec.frames
            -- Playback cursor: avoid scanning every recorded frame on every render frame.
            local frameIndex = 1
            local lastHudUpdate = 0
            st.playbackConn = RunService.RenderStepped:Connect(function()
                if not st.playback then return end
                local elapsed = os.clock() - started
                if elapsed - lastHudUpdate >= 0.15 then
                    lastHudUpdate = elapsed
                    _G.ananistancommandcenterBodycamSetHUD(true, "PLAYBACK", elapsed)
                end
                if elapsed >= (rec.duration or 0) then
                    st.playback = false
                    _G.ananistancommandcenterBodycamSetHUD(false)
                    if st.playbackConn then st.playbackConn:Disconnect(); st.playbackConn = nil end
                    pcall(function()
                        cam.CameraType = oldType
                        cam.CameraSubject = oldSubject
                        cam.FieldOfView = oldFov
                    end)
                    return
                end
                while frameIndex < #frames - 1 and elapsed > frames[frameIndex + 1].t do
                    frameIndex += 1
                end
                local a = frames[frameIndex]
                local b = frames[math.min(frameIndex + 1, #frames)]
                if not a or not b then return end
                local span = math.max(0.0001, (b.t - a.t))
                local alpha = math.clamp((elapsed - a.t) / span, 0, 1)
                cam.CFrame = a.cf:Lerp(b.cf, alpha)
                cam.FieldOfView = a.fov + (b.fov - a.fov) * alpha
            end)
        end)

        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 62, 0, 28)
        del.Position = UDim2.new(1, -68, 0.5, -14)
        del.BackgroundColor3 = Color3.fromRGB(120, 45, 45)
        del.Text = "Sil"
        del.TextColor3 = Color3.fromRGB(255,255,255)
        del.Font = Enum.Font.GothamBold
        del.TextSize = 11
        del.Parent = row
        Instance.new("UICorner", del).CornerRadius = UDim.new(0, 6)
        del.MouseButton1Click:Connect(function()
            table.remove(records, index)
            pcall(function() _G.ananistancommandcenterBodycamSaveToFile() end)
            _G.ananistancommandcenterBodycamRefreshList()
        end)
    end

    if #records == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, -10, 0, 40)
        empty.BackgroundTransparency = 1
        empty.Text = "Bu oyuncuya ait kayıt bulunamadı"
        empty.TextColor3 = Color3.fromRGB(150, 150, 170)
        empty.Font = Enum.Font.GothamMedium
        empty.TextSize = 12
        empty.Parent = frame
    end
    pcall(function()
        local layout = frame:FindFirstChildOfClass("UIListLayout")
        if layout then frame.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10) end
    end)
end

_G.ananistancommandcenterBodycamSelectUser = function(userId, displayName)
    local st = _G.ananistancommandcenterBodycamState
    st.selectedUserId = userId or player.UserId
    if st.selectedPlayerLabel then
        st.selectedPlayerLabel.Text = "Seçili Bodycam: " .. (displayName or player.DisplayName or player.Name)
    end
    _G.ananistancommandcenterBodycamRefreshList()
    if _G.ananistancommandcenterTabBodycamsData then
        for _, item in pairs(tabs) do
            item.Frame.Visible = false
            item.Indicator.Visible = false
        end
        _G.ananistancommandcenterTabBodycamsData.Frame.Visible = true
        _G.ananistancommandcenterTabBodycamsData.Indicator.Visible = true
        applyTheme(currentTheme)
    end
end

_G.ananistancommandcenterBodycamStart = function()
    local st = _G.ananistancommandcenterBodycamState
    if st.recording then return end
    _G.ananistancommandcenterBodycamStopPlayback()
    st.recording = true
    st.recordingFrames = {}
    st.recordingStarted = os.clock()
    _G.ananistancommandcenterBodycamSetHUD(true, "REC", 0)
    local userId = player.UserId
    st.statusLabel = st.statusLabel or nil
    if st.recordingConn then pcall(function() st.recordingConn:Disconnect() end) end
    local nextSample = 0
    st.recordingConn = RunService.RenderStepped:Connect(function()
        if not st.recording then return end
        local now = os.clock() - st.recordingStarted
        if now < nextSample then return end
        nextSample = now + (1/12)
        _G.ananistancommandcenterBodycamSetHUD(true, "REC", now)
        if now >= 3600 then
            _G.ananistancommandcenterBodycamStop()
            return
        end
        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not cam or not (head or root) then return end
        local origin = (head or root).Position + Vector3.new(0, 0.02, 0)
        local look = cam.CFrame.LookVector
        local up = cam.CFrame.UpVector
        local pos = origin
        local cf = CFrame.lookAt(pos, pos + look, up)
        table.insert(st.recordingFrames, {t = now, cf = cf, fov = cam.FieldOfView})
    end)
    if st.statusLabel then st.statusLabel.Text = "REC  ●  Kayıt sürüyor (maks 1 saat)" end
end

_G.ananistancommandcenterBodycamStop = function()
    local st = _G.ananistancommandcenterBodycamState
    if not st.recording then return end
    st.recording = false
    _G.ananistancommandcenterBodycamSetHUD(false)
    if st.recordingConn then
        pcall(function() st.recordingConn:Disconnect() end)
        st.recordingConn = nil
    end
    local frames = st.recordingFrames or {}
    st.recordingFrames = nil
    if #frames < 2 then
        if st.statusLabel then st.statusLabel.Text = "Kayıt çok kısa" end
        return
    end
    local records = st.recordings[player.UserId] or {}
    st.recordings[player.UserId] = records
    table.insert(records, {duration = frames[#frames].t, frames = frames, created = os.time()})
    while #records > 25 do table.remove(records, 1) end
    pcall(function() _G.ananistancommandcenterBodycamSaveToFile() end)
    st.selectedUserId = player.UserId
    if st.selectedPlayerLabel then st.selectedPlayerLabel.Text = "Seçili Bodycam: " .. player.DisplayName end
    if st.statusLabel then st.statusLabel.Text = string.format("Kayıt kaydedildi  |  %d/25", #records) end
    _G.ananistancommandcenterBodycamRefreshList()
end

_G.ananistancommandcenterBodycamClearAll = function()
    local st = _G.ananistancommandcenterBodycamState
    st.recordings[player.UserId] = {}
    pcall(function() _G.ananistancommandcenterBodycamSaveToFile() end)
    st.selectedUserId = player.UserId
    if st.statusLabel then st.statusLabel.Text = "Tüm Bodycam kayıtları silindi" end
    _G.ananistancommandcenterBodycamRefreshList()
end

-- Oyuncular tabı
-- [[ ANANISTAN COMMAND CENTER - ADVANCED PLAYERS TAB ]] --

Players = game:GetService("Players")
RunService = game:GetService("RunService")

_G.ananistancommandcenterOrbitDistance = _G.ananistancommandcenterOrbitDistance or 12
_G.ananistancommandcenterOrbitSpeed = _G.ananistancommandcenterOrbitSpeed or 1
_G.ananistancommandcenterOrbitTarget = nil
_G.ananistancommandcenterOrbitConnection = nil
_G.ananistancommandcenterOrbitAngle = 0

if _G.ananistancommandcenterOrbitConnection then
    _G.ananistancommandcenterOrbitConnection:Disconnect()
    _G.ananistancommandcenterOrbitConnection = nil
end

_G.ananistancommandcenterTabPlayersTitle =
    AddLabel(_G.ananistancommandcenterTabPlayers, "Oyuncular")

_G.ananistancommandcenterTabPlayersHint =
    AddLabel(
        _G.ananistancommandcenterTabPlayers,
        "Oyuncuları görüntüle ve karakter kontrollerini yönet",
        true
    )

-- [[ KULLANICILAR SEKME UI - CLOUDFLARE PRESENCE ]] --
-- Bu sürüm yalnızca dizini görüntüler; bu istemciden otomatik kullanıcı kaydı gönderilmez.
local ACC_PRESENCE_URL = "https://awd-presence.utkuatayilmaz.workers.dev"
-- Çevrimiçi/çevrimdışı durumu doğru kalması için kısa heartbeat kullanılır.
-- Normal kapatmada anında /leave, zorla kapanmada en fazla yaklaşık 75 saniyede offline görünür.
-- Yeni oyunda script yeniden çalıştığı için ilk heartbeat zaten anında güncel place/job bilgisini yollar.
local ACC_PRESENCE_HEARTBEAT_SECONDS = 30
local ACC_PRESENCE_LIST_REFRESH_SECONDS = 3
-- HTTP polling ile ağ gecikmesi sıfır olamaz; scriptin ek beklemesi 0.25 sn ile sınırlı.
local ACC_COMMAND_POLL_SECONDS = 2
local ACC_PresenceSessionId = HttpService:GenerateGUID(false)
local ACC_PresenceOptIn = (_G.ACC_PresenceConsentAccepted == true)
local ACC_PrivacyShareUsername = true
local ACC_PrivacyShareGame = true
local ACC_PrivacyShareServer = true
local ACC_PrivacyAllowCommands = false
local ACC_PresenceHeartbeatRunning = false
local ACC_PresenceQuotaBackoffUntil = 0
local ACC_UserDirectoryCards = {}
-- Temizleme düğmesi yalnızca çevrimdışı kartları görünümden kaldırır; aktif oturumlara dokunmaz.
local ACC_OnlineOnlyFilter = false
local ACC_ResolvedUsernames = {}
local ACC_ResolvedGameNames = {}
local ACC_GameNameLookupInProgress = {}
local ACC_LastDirectoryUsers = {}
-- Oyun geçmişi yalnızca bu istemcinin dizinde gözlemlediği oturumları tutar.
-- Worker geçmiş verisi sunmadığından, script çalışmadan önceki oyunlar bilinemez.
local ACC_UserGameLogs = {}
local ACC_UserDirectorySearchText = ""

local function ACC_FormatTimeAgo(timestamp)
    local age = math.max(0, os.time() - (tonumber(timestamp) or os.time()))
    if age < 60 then return "az önce" end
    if age < 3600 then return math.floor(age / 60) .. " dakika önce" end
    if age < 86400 then return math.floor(age / 3600) .. " saat önce" end
    return math.floor(age / 86400) .. " gün önce"
end

local ACC_GAME_LOG_FILE = "ACC_USER_GAME_LOGS_V1.json"
local ACC_GameLogSaveQueued = false
local function ACC_SaveGameLogs()
    if ACC_GameLogSaveQueued then return end
    ACC_GameLogSaveQueued = true
    task.delay(0.5, function()
        ACC_GameLogSaveQueued = false
        if type(writefile) ~= "function" then return end
        pcall(function()
            writefile(ACC_GAME_LOG_FILE, HttpService:JSONEncode(ACC_UserGameLogs))
        end)
    end)
end
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(ACC_GAME_LOG_FILE) then
        local saved = HttpService:JSONDecode(readfile(ACC_GAME_LOG_FILE))
        if type(saved) == "table" then ACC_UserGameLogs = saved end
    end
end)

local function ACC_RecordObservedGame(entry)
    if type(entry) ~= "table" then return end
    local userId = tostring(entry.userId or entry.UserId or "")
    local placeId = tonumber(entry.placeId)
    if userId == "" or not placeId or placeId <= 0 or entry.online ~= true then return end

    local now = os.time()
    local jobId = tostring(entry.jobId or "")
    local sessionId = tostring(entry.sessionId or "")
    local history = ACC_UserGameLogs[userId]
    if type(history) ~= "table" then history = {}; ACC_UserGameLogs[userId] = history end

    -- Her ayrı sunucu oturumu ayrı kayıt olur; aynı oyuna tekrar giriş geçmişi ezmez.
    local key = sessionId ~= "" and sessionId or (tostring(placeId) .. ":" .. jobId)
    local record = history[key]
    -- Oyun adı daha sonra PlaceId üzerinden Roblox kataloğundan doğrulanır.
    local supplied = tostring(ACC_ResolvedGameNames[placeId] or "")
    if not record then
        record = {
            placeId = placeId, jobId = jobId, sessionId = sessionId,
            firstSeen = tonumber(entry.firstSeen or entry.updatedAt or now) or now,
            lastSeen = now, name = supplied
        }
        history[key] = record
    else
        record.lastSeen = now
        record.placeId = placeId
        if jobId ~= "" then record.jobId = jobId end
        if sessionId ~= "" then record.sessionId = sessionId end
        if supplied ~= "" then record.name = supplied end
    end

    -- Eski sürümlerin placeId anahtarlı kayıtları da korunur; geçmiş sınırlı tutulur.
    local all = {}
    for k, item in pairs(history) do
        if type(item) == "table" then table.insert(all, {key=k, lastSeen=tonumber(item.lastSeen) or 0}) end
    end
    table.sort(all, function(a,b) return a.lastSeen > b.lastSeen end)
    for i = 101, #all do history[all[i].key] = nil end
    ACC_SaveGameLogs()
end

-- Bu istemcinin gerçek mevcut deneyimini, dizin cevabını beklemeden kaydet.
pcall(function()
    ACC_RecordObservedGame({
        userId = tostring(player.UserId), online = true,
        placeId = tonumber(game.PlaceId), placeName = tostring(game.Name),
        jobId = tostring(game.JobId), sessionId = ACC_PresenceSessionId
    })
end)

local function ACC_OpenGameLogs(userId, displayName)
    local history = ACC_UserGameLogs[tostring(userId)] or {}
    local rows = {}
    for _, record in pairs(history) do table.insert(rows, record) end
    table.sort(rows, function(a, b) return (a.lastSeen or 0) > (b.lastSeen or 0) end)
    local gui = Instance.new("ScreenGui")
    gui.Name = "ACC_UserGameLogs"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000004
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end
    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(430, 360)
    panel.Position = UDim2.new(0.5, -215, 0.5, -180)
    panel.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
    panel.BorderSizePixel = 0
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -54, 0, 34)
    title.Position = UDim2.fromOffset(15, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "OYUN LOGLARI  /  " .. tostring(displayName or userId)
    title.TextColor3 = Color3.fromRGB(240, 243, 250)
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    title.Parent = panel
    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(30, 28)
    close.Position = UDim2.new(1, -40, 0, 9)
    close.BackgroundColor3 = Color3.fromRGB(55, 60, 70)
    close.BorderSizePixel = 0
    close.Font = Enum.Font.GothamBold
    close.Text = "X"
    close.TextColor3 = Color3.new(1,1,1)
    close.TextSize = 12
    close.Parent = panel
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Position = UDim2.fromOffset(12, 48)
    scroll.Size = UDim2.new(1, -24, 1, -60)
    scroll.BackgroundColor3 = Color3.fromRGB(25, 28, 35)
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 5
    scroll.CanvasSize = UDim2.new(0,0,0,0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = panel
    Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 8)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 8)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = scroll
    if #rows == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, -8, 0, 54)
        empty.BackgroundTransparency = 1
        empty.Font = Enum.Font.Gotham
        empty.Text = "Henüz oyun gözlemi yok. Bu kayıt, dizin yenilendikçe oluşur."
        empty.TextColor3 = Color3.fromRGB(170, 178, 193)
        empty.TextSize = 11
        empty.TextWrapped = true
        empty.Parent = scroll
    else
        for index, record in ipairs(rows) do
            local row = Instance.new("TextLabel")
            row.LayoutOrder = index
            row.Size = UDim2.new(1, -4, 0, 52)
            row.BackgroundColor3 = Color3.fromRGB(39, 43, 52)
            row.BorderSizePixel = 0
            row.Font = Enum.Font.Gotham
            local gameName = tostring(record.name or "")
            if gameName == "" or gameName == "Ugc" or gameName == "UGC" then gameName = "PlaceId " .. tostring(record.placeId) end
            row.Text = gameName .. "\nSon görüldü: " .. ACC_FormatTimeAgo(record.lastSeen) .. "  |  İlk görüldü: " .. ACC_FormatTimeAgo(record.firstSeen)
            row.TextColor3 = Color3.fromRGB(220, 226, 238)
            row.TextSize = 10
            row.TextWrapped = true
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.Parent = scroll
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
        end
    end
end
local ACC_UserDirectoryTitle = AddLabel(tabUsers, "ACC KULLANICILARI")
local ACC_UserDirectoryHint = AddLabel(
    tabUsers,
    "Onay veren ACC HUB kullanıcıları burada listelenir. Kullanıcının mevcut/son bildirilen Roblox deneyimi adı profil adının altında gösterilir. Arama, filtreleme ve profil bağlantısı kopyalama özellikleri bulunur.",
    true
)
local ACC_UserDirectorySearch = Instance.new("TextBox")
ACC_UserDirectorySearch.Name = "UserDirectorySearch"
ACC_UserDirectorySearch.Size = UDim2.new(1, -12, 0, 38)
ACC_UserDirectorySearch.BackgroundColor3 = Color3.fromRGB(27, 30, 37)
ACC_UserDirectorySearch.BorderSizePixel = 0
ACC_UserDirectorySearch.ClearTextOnFocus = false
ACC_UserDirectorySearch.PlaceholderText = "Kullanıcı adı, oyun adı veya UserId ara..."
ACC_UserDirectorySearch.Text = ""
ACC_UserDirectorySearch.TextColor3 = Color3.fromRGB(235, 238, 245)
ACC_UserDirectorySearch.PlaceholderColor3 = Color3.fromRGB(135, 145, 160)
ACC_UserDirectorySearch.Font = Enum.Font.Gotham
ACC_UserDirectorySearch.TextSize = 12
ACC_UserDirectorySearch.TextXAlignment = Enum.TextXAlignment.Left
ACC_UserDirectorySearch.LayoutOrder = 9996
ACC_UserDirectorySearch.Parent = tabUsers
Instance.new("UICorner", ACC_UserDirectorySearch).CornerRadius = UDim.new(0, 8)
local ACC_UserDirectorySearchPadding = Instance.new("UIPadding")
ACC_UserDirectorySearchPadding.PaddingLeft = UDim.new(0, 11)
ACC_UserDirectorySearchPadding.PaddingRight = UDim.new(0, 8)
ACC_UserDirectorySearchPadding.Parent = ACC_UserDirectorySearch
local ACC_UserDirectoryStatus = Instance.new("TextLabel")
ACC_UserDirectoryStatus.Name = "UserDirectoryStatus"
ACC_UserDirectoryStatus.Size = UDim2.new(1, -12, 0, 38)
ACC_UserDirectoryStatus.BackgroundTransparency = 1
ACC_UserDirectoryStatus.Font = Enum.Font.Gotham
ACC_UserDirectoryStatus.Text = "Onay durumuna göre kullanıcı dizini etkinleştiriliyor..."
ACC_UserDirectoryStatus.TextColor3 = Color3.fromRGB(175, 185, 205)
ACC_UserDirectoryStatus.TextSize = 12
ACC_UserDirectoryStatus.TextWrapped = true
ACC_UserDirectoryStatus.LayoutOrder = 9998
ACC_UserDirectoryStatus.Parent = tabUsers

local function ACC_PresenceRequest(method, path, payload)
    if os.time() < ACC_PresenceQuotaBackoffUntil then
        return nil, "Worker isteği geçici olarak beklemeye alındı; otomatik tekrar denenecek."
    end
    local req = getRequestFunction and getRequestFunction() or nil
    if not req then return nil, "Executor HTTP isteği desteklemiyor." end
    local requestData = {
        Url = ACC_PRESENCE_URL .. path,
        Method = method,
        Headers = { ["Content-Type"] = "application/json" }
    }
    if payload then requestData.Body = HttpService:JSONEncode(payload) end
    local ok, response = pcall(function() return req(requestData) end)
    if not ok or not response then return nil, tostring(response or "HTTP isteği başarısız") end
    local statusCode = tonumber(response.StatusCode or response.Status or 0) or 0
    local responseBody = response.Body or response.body or "{}"
    local decodedOk, decoded = pcall(function() return HttpService:JSONDecode(responseBody) end)
    if statusCode < 200 or statusCode >= 300 then
        local message = decodedOk and tostring(decoded.error or ("HTTP " .. statusCode)) or ("HTTP " .. statusCode)
        -- Kota dolduğunda her 20-25 saniyede yeni hata üretme.
        if string.lower(message):find("limit exceeded", 1, true) then
            ACC_PresenceQuotaBackoffUntil = os.time() + 21600
            return nil, "KV günlük limiti doldu; 6 saatlik bekleme etkinleştirildi."
        end
        return nil, message
    end
    if not decodedOk then return nil, "Sunucudan geçersiz JSON geldi." end
    return decoded
end

-- Menü kapatılır, panic kullanılır veya script yeniden yüklenirse kullanıcıyı dizinden hemen kaldır.
_G.ACC_LeavePresence = function()
    if not ACC_PresenceOptIn then return end
    ACC_PresenceOptIn = false
    _G.ACC_PresenceConsentAccepted = false
    ACC_PresenceHeartbeatRunning = false
    pcall(function()
        ACC_PresenceRequest("POST", "/leave", {
            userId = tostring(player.UserId),
            sessionId = ACC_PresenceSessionId
        })
    end)
end

local function ACC_MaskUsername(username)
    username = tostring(username or "User")
    if #username <= 1 then return username .. "*****" end
    return string.sub(username, 1, 1) .. string.rep("*", math.max(5, #username - 1))
end

local function ACC_ClearUserDirectoryCards()
    for _, card in ipairs(ACC_UserDirectoryCards) do
        pcall(function() card:Destroy() end)
    end
    table.clear(ACC_UserDirectoryCards)
end

local function ACC_JoinDirectoryUser(placeId, jobId)
    placeId = tonumber(placeId)
    jobId = tostring(jobId or "")
    if not placeId or placeId <= 0 or jobId == "" then
        notify("Kullanıcılar", "Bu kullanıcının sunucu bilgisi geçersiz.")
        return
    end
    task.spawn(function()
        local joined, joinError = pcall(function()
            TeleportService:TeleportToPlaceInstance(placeId, jobId, player)
        end)
        if not joined then
            notify("Kullanıcılar", "Katılma başarısız: " .. tostring(joinError))
        end
    end)
end

-- TELL serbesttir; parola yalnızca KICK butonunu açar.
-- Worker'ın teknik doğrulama anahtarı kullanıcıdan istenmez, dahili gönderilir.
local ACC_CommandPasswords = {
    ["Ananistan-Command-Acces-21"] = true,
}
local ACC_CommandsUnlocked = false
local ACC_ActiveCommandKey = "Ananistan-Command-Acces-21"
local ACC_CommandIdsSeen = {}
local ACC_CommandPollInFlight = false

local function ACC_ShowBalikPassword()
    local gui = Instance.new("ScreenGui")
    gui.Name = "BALIK_UI"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000002
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(270, 180)
    panel.Position = UDim2.new(0.5, -135, 0.4, 0)
    panel.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
    local stroke = Instance.new("UIStroke", panel)
    stroke.Thickness = 1.2
    stroke.Color = Color3.fromRGB(255, 255, 255)

    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 40)
    titleBar.BackgroundTransparency = 1
    titleBar.Parent = panel
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -54, 1, 0)
    title.Position = UDim2.fromOffset(15, 0)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Parola gir"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 16
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = titleBar
    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(24, 24)
    close.Position = UDim2.new(1, -34, 0.5, -12)
    close.BackgroundTransparency = 1
    close.Font = Enum.Font.GothamBold
    close.Text = "X"
    close.TextColor3 = Color3.fromRGB(150, 150, 150)
    close.Parent = titleBar

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -30, 0, 38)
    input.Position = UDim2.fromOffset(15, 55)
    input.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
    input.BorderSizePixel = 0
    input.ClearTextOnFocus = false
    input.PlaceholderText = "Parolanızı girin"
    input.Text = ""
    input.TextColor3 = Color3.new(1, 1, 1)
    input.PlaceholderColor3 = Color3.fromRGB(145, 145, 145)
    input.Font = Enum.Font.Gotham
    input.TextSize = 13
    input.Parent = panel
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)
    local submit = Instance.new("TextButton")
    submit.Size = UDim2.new(1, -30, 0, 38)
    submit.Position = UDim2.fromOffset(15, 108)
    submit.BackgroundColor3 = Color3.fromRGB(45, 105, 75)
    submit.BorderSizePixel = 0
    submit.Font = Enum.Font.GothamBold
    submit.Text = "AÇ"
    submit.TextColor3 = Color3.new(1, 1, 1)
    submit.TextSize = 12
    submit.Parent = panel
    Instance.new("UICorner", submit).CornerRadius = UDim.new(0, 8)

    local function tryPassword()
        local entered = string.gsub(input.Text, "^%s*(.-)%s*$", "%1")
        if ACC_CommandPasswords[entered] then
            ACC_CommandsUnlocked = true
            ACC_ActiveCommandKey = entered
            gui:Destroy()
            notify("Kullanıcılar", "Komutlar açıldı.")
            if _G.ACC_RefreshUserDirectory then _G.ACC_RefreshUserDirectory() end
        else
            input.Text = ""
            input.PlaceholderText = "Hatalı parola"
        end
    end
    submit.MouseButton1Click:Connect(tryPassword)
    input.FocusLost:Connect(function(enterPressed) if enterPressed then tryPassword() end end)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local dragging, dragStart, startPosition = false, nil, nil
    titleBar.InputBegan:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, dragStart, startPosition = true, inputObject.Position, panel.Position
        end
    end)
    UIS.InputChanged:Connect(function(inputObject)
        if dragging and inputObject.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = inputObject.Position - dragStart
            panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end


local function ACC_SendCommand(entry, command, message, duration, notificationTitle, soundMode, customSoundId)
    if command == "kick" and not ACC_CommandsUnlocked then
        notify("Kullanıcılar", "KICK için önce Parolanızı Girin tuşunu kullan.")
        return
    end
    local targetUserId = tonumber(entry.userId or entry.UserId)
    local targetSessionId = tostring(entry.sessionId or "")
    if not targetUserId then
        notify("Kullanıcılar", "Bu kullanıcı için kullanıcı ID'si bulunamadı.")
        return
    end

    local tellDuration = math.floor(tonumber(duration) or 4)
    tellDuration = math.max(1, math.min(60, tellDuration))
    local tellText = string.sub(tostring(message or ""), 1, 260)
    local titleText = string.sub(tostring(notificationTitle or "ACC Pager"), 1, 70)
    if titleText:gsub("%s+", "") == "" then titleText = "ACC Pager" end

    -- Yeni biçim başlık/açıklama/süreyi birlikte taşır; eski [D#] biçimi de alıcıda desteklenir.
    soundMode = soundMode == "custom" and "custom" or "main"
    customSoundId = tostring(customSoundId or ""):gsub("%D", "")
    if #customSoundId > 20 then customSoundId = customSoundId:sub(1, 20) end
    if soundMode == "custom" and customSoundId == "" then
        notify("Kullanıcılar", "Özel ses seçildi; geçerli bir ses ID'si gir.")
        return
    end

    local encodedTellMessage = "[ACC_TELL_V2]" .. HttpService:JSONEncode({
        title = titleText,
        text = tellText,
        duration = tellDuration,
        soundMode = soundMode,
        soundId = soundMode == "custom" and customSoundId or ""
    })
    local kickMessage = string.sub(tostring(message or "ACC HUB: oturum sonlandırıldı."), 1, 180)
    if targetUserId == player.UserId then
        if command == "tell" then
            notify(titleText, tellText ~= "" and tellText or "Yeni mesaj", tellDuration)
            if ACC_TellSoundEnabled then
                pcall(function()
                    local sound = Instance.new("Sound")
                    sound.Name = "ACC_IncomingTellSound"
                    sound.SoundId = "rbxassetid://" .. (soundMode == "custom" and customSoundId or "18595195017")
                    sound.Volume = 1
                    sound.Looped = false
                    sound.Parent = game:GetService("SoundService")
                    sound:Play()
                    sound.Ended:Connect(function() pcall(function() sound:Destroy() end) end)
                    task.delay(12, function()
                        if sound and sound.Parent then pcall(function() sound:Destroy() end) end
                    end)
                end)
            end
        elseif command == "kick" then
            player:Kick(kickMessage)
        end
        return
    end

    if targetSessionId == "" then
        notify("Kullanıcılar", "Hedef oturum bilgisi eksik. Listeyi yenileyip tekrar dene.")
        return
    end

    task.spawn(function()
        local result, err = ACC_PresenceRequest("POST", "/commands", {
            id = HttpService:GenerateGUID(false),
            commandKey = ACC_ActiveCommandKey,
            targetUserId = tostring(targetUserId),
            targetSessionId = targetSessionId,
            senderUserId = tostring(player.UserId),
            senderName = tostring(player.Name),
            type = command,
            message = command == "kick" and kickMessage or encodedTellMessage
        })
        if result then
            notify("Kullanıcılar", command == "tell" and "Pager gönderildi." or "ACC istemcisine ayrılma komutu gönderildi.")
        else
            notify("Kullanıcılar", "Komut gönderilemedi: " .. tostring(err))
        end
    end)
end

-- Worker sözleşmesi:
-- POST /commands komutu targetUserId ile hedefe kuyruklar; targetSessionId yalnızca varsa ek doğrulamadır.
-- GET /commands?userId=<id>&sessionId=<guid> hedefe ait komutları döndürür ve teslim edilmiş sayar.
-- Yanıt: { commands = { { id, type = "tell"|"kick", message, senderName } } }
-- Bu, bir LocalScript olduğu için KICK hedefin kendi rızalı ACC istemcisinin player:Kick çağrısıdır;
-- normal Roblox oyuncularını uzaktan sunucu tarafından kicklemek için oyun sahibinin ServerScript'i gerekir.
local function ACC_CheckIncomingCommands()
    if not ACC_PresenceOptIn or ACC_CommandPollInFlight then return end
    ACC_CommandPollInFlight = true
    task.spawn(function()
        local ok, err = pcall(function()
            local path = "/commands?userId=" .. tostring(player.UserId) .. "&sessionId=" .. ACC_PresenceSessionId
            local data = ACC_PresenceRequest("GET", path)
            if not data or type(data.commands) ~= "table" then return end
            for _, command in ipairs(data.commands) do
                local commandId = tostring(command.id or "")
                if commandId ~= "" and not ACC_CommandIdsSeen[commandId] then
                    ACC_CommandIdsSeen[commandId] = true
                    local sender = tostring(command.senderName or "ACC Kullanıcısı")
                    local message = string.sub(tostring(command.message or ""), 1, 1200)
                    if command.type == "tell" then
                        local duration = 4
                        local notificationTitle = "ACC Pager • " .. sender
                        local notificationText = message
                        local incomingSoundId = ACC_IncomingSoundMode == "custom"
                            and ACC_IncomingCustomSoundId or "18595195017"
                        if message:sub(1, 13) == "[ACC_TELL_V2]" then
                            local decodedOk, payload = pcall(function()
                                return HttpService:JSONDecode(message:sub(14))
                            end)
                            if decodedOk and type(payload) == "table" then
                                notificationTitle = tostring(payload.title or notificationTitle)
                                notificationText = tostring(payload.text or "")
                                duration = math.floor(tonumber(payload.duration) or 4)
                                duration = math.max(1, math.min(60, duration))
                                if tostring(payload.soundMode or "main") == "custom" then
                                    local requestedSoundId = tostring(payload.soundId or ""):gsub("%D", "")
                                    if requestedSoundId ~= "" and #requestedSoundId <= 20 then
                                        incomingSoundId = requestedSoundId
                                    end
                                end
                            end
                        else
                            local durationText, cleanMessage = message:match("^%[D(%d+)%](.*)$")
                            if durationText then
                                duration = math.floor(tonumber(durationText) or 4)
                                duration = math.max(1, math.min(60, duration))
                                notificationText = cleanMessage
                            end
                        end
                        if incomingSoundId == "" then incomingSoundId = "18595195017" end
                        notify(notificationTitle, notificationText ~= "" and notificationText or "Yeni mesaj", duration)

                        if ACC_TellSoundEnabled then
                            pcall(function()
                                local sound = Instance.new("Sound")
                                sound.Name = "ACC_IncomingTellSound"
                                sound.SoundId = "rbxassetid://" .. incomingSoundId
                                sound.Volume = 1
                                sound.Looped = false
                                sound.Parent = game:GetService("SoundService")
                                sound:Play()
                                sound.Ended:Connect(function()
                                    pcall(function() sound:Destroy() end)
                                end)
                                task.delay(12, function()
                                    if sound and sound.Parent then pcall(function() sound:Destroy() end) end
                                end)
                            end)
                        end
                    elseif command.type == "kick" then
                        -- Yalnızca bu dizine katılmayı kabul etmiş ACC istemcisi kendi oturumunu kapatır.
                        player:Kick(message ~= "" and message or "ACC HUB: oturum sonlandırıldı.")
                        return
                    end
                end
            end
        end)
        ACC_CommandPollInFlight = false
        if not ok then warn("ACC command poll failed: " .. tostring(err)) end
    end)
end

local function ACC_OpenTellDialog(entry)
    local gui = Instance.new("ScreenGui")
    gui.Name = "ACCTellDialog"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000003
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(390, 410)
    panel.Position = UDim2.new(0.5, -195, 0.5, -205)
    panel.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    panel.BorderSizePixel = 0
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, -28, 0, 30)
    heading.Position = UDim2.fromOffset(14, 9)
    heading.BackgroundTransparency = 1
    heading.Font = Enum.Font.GothamBold
    heading.Text = "PAGER BİLDİRİMİ OLUŞTUR"
    heading.TextColor3 = Color3.new(1, 1, 1)
    heading.TextSize = 14
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = panel

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -28, 0, 18)
    titleLabel.Position = UDim2.fromOffset(14, 43)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = "BİLDİRİM BAŞLIĞI"
    titleLabel.TextColor3 = Color3.fromRGB(190, 190, 190)
    titleLabel.TextSize = 10
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = panel

    local titleBox = Instance.new("TextBox")
    titleBox.Size = UDim2.new(1, -28, 0, 34)
    titleBox.Position = UDim2.fromOffset(14, 62)
    titleBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    titleBox.BorderSizePixel = 0
    titleBox.ClearTextOnFocus = false
    titleBox.Text = "ACC Pager"
    titleBox.PlaceholderText = "Bildirim başlığı..."
    titleBox.TextColor3 = Color3.new(1, 1, 1)
    titleBox.Font = Enum.Font.Gotham
    titleBox.TextSize = 12
    titleBox.Parent = panel
    Instance.new("UICorner", titleBox).CornerRadius = UDim.new(0, 7)

    local descLabel = Instance.new("TextLabel")
    descLabel.Size = UDim2.new(1, -28, 0, 18)
    descLabel.Position = UDim2.fromOffset(14, 103)
    descLabel.BackgroundTransparency = 1
    descLabel.Font = Enum.Font.GothamBold
    descLabel.Text = "BİLDİRİM AÇIKLAMASI"
    descLabel.TextColor3 = Color3.fromRGB(190, 190, 190)
    descLabel.TextSize = 10
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.Parent = panel

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -28, 0, 76)
    box.Position = UDim2.fromOffset(14, 122)
    box.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.MultiLine = true
    box.TextWrapped = true
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = Enum.TextYAlignment.Top
    box.PlaceholderText = "Bildirim açıklamasını yaz..."
    box.Text = ""
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.Parent = panel
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

    local durationLabel = Instance.new("TextLabel")
    durationLabel.Size = UDim2.fromOffset(150, 24)
    durationLabel.Position = UDim2.fromOffset(14, 207)
    durationLabel.BackgroundTransparency = 1
    durationLabel.Font = Enum.Font.GothamBold
    durationLabel.Text = "GÖRÜNME SÜRESİ (SN)"
    durationLabel.TextColor3 = Color3.fromRGB(190, 190, 190)
    durationLabel.TextSize = 10
    durationLabel.TextXAlignment = Enum.TextXAlignment.Left
    durationLabel.Parent = panel

    local durationBox = Instance.new("TextBox")
    durationBox.Size = UDim2.fromOffset(65, 28)
    durationBox.Position = UDim2.fromOffset(170, 204)
    durationBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    durationBox.BorderSizePixel = 0
    durationBox.ClearTextOnFocus = false
    durationBox.Text = "4"
    durationBox.PlaceholderText = "4"
    durationBox.TextColor3 = Color3.new(1, 1, 1)
    durationBox.Font = Enum.Font.GothamBold
    durationBox.TextSize = 12
    durationBox.Parent = panel
    Instance.new("UICorner", durationBox).CornerRadius = UDim.new(0, 6)

    local durationHint = Instance.new("TextLabel")
    durationHint.Size = UDim2.fromOffset(95, 24)
    durationHint.Position = UDim2.fromOffset(242, 206)
    durationHint.BackgroundTransparency = 1
    durationHint.Font = Enum.Font.Gotham
    durationHint.Text = "1 - 60 saniye"
    durationHint.TextColor3 = Color3.fromRGB(135, 145, 160)
    durationHint.TextSize = 9
    durationHint.TextXAlignment = Enum.TextXAlignment.Left
    durationHint.Parent = panel

    local soundMode = "main"

    local soundModeLabel = Instance.new("TextLabel")
    soundModeLabel.Size = UDim2.new(1, -28, 0, 18)
    soundModeLabel.Position = UDim2.fromOffset(14, 244)
    soundModeLabel.BackgroundTransparency = 1
    soundModeLabel.Font = Enum.Font.GothamBold
    soundModeLabel.Text = "BİLDİRİM SESİ"
    soundModeLabel.TextColor3 = Color3.fromRGB(190, 190, 190)
    soundModeLabel.TextSize = 10
    soundModeLabel.TextXAlignment = Enum.TextXAlignment.Left
    soundModeLabel.Parent = panel

    local soundModeButton = Instance.new("TextButton")
    soundModeButton.Size = UDim2.fromOffset(170, 30)
    soundModeButton.Position = UDim2.fromOffset(14, 264)
    soundModeButton.BackgroundColor3 = Color3.fromRGB(35, 75, 115)
    soundModeButton.BorderSizePixel = 0
    soundModeButton.Font = Enum.Font.GothamBold
    soundModeButton.Text = "MAIN NOTIFICATION SOUND"
    soundModeButton.TextColor3 = Color3.new(1, 1, 1)
    soundModeButton.TextSize = 9
    soundModeButton.Parent = panel
    Instance.new("UICorner", soundModeButton).CornerRadius = UDim.new(0, 7)

    local customSoundBox = Instance.new("TextBox")
    customSoundBox.Size = UDim2.fromOffset(174, 30)
    customSoundBox.Position = UDim2.fromOffset(194, 264)
    customSoundBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    customSoundBox.BorderSizePixel = 0
    customSoundBox.ClearTextOnFocus = false
    customSoundBox.Text = ""
    customSoundBox.PlaceholderText = "Custom sound ID"
    customSoundBox.TextColor3 = Color3.new(1, 1, 1)
    customSoundBox.Font = Enum.Font.Gotham
    customSoundBox.TextSize = 11
    customSoundBox.Parent = panel
    Instance.new("UICorner", customSoundBox).CornerRadius = UDim.new(0, 7)

    local soundModeHint = Instance.new("TextLabel")
    soundModeHint.Size = UDim2.new(1, -28, 0, 20)
    soundModeHint.Position = UDim2.fromOffset(14, 299)
    soundModeHint.BackgroundTransparency = 1
    soundModeHint.Font = Enum.Font.Gotham
    soundModeHint.Text = "Main: 18595195017  •  Custom: hedef kullanıcıda çalar"
    soundModeHint.TextColor3 = Color3.fromRGB(135, 145, 160)
    soundModeHint.TextSize = 9
    soundModeHint.TextXAlignment = Enum.TextXAlignment.Left
    soundModeHint.Parent = panel

    soundModeButton.MouseButton1Click:Connect(function()
        soundMode = soundMode == "main" and "custom" or "main"
        soundModeButton.Text = soundMode == "main" and "MAIN NOTIFICATION SOUND" or "CUSTOM NOTIFICATION SOUND"
        soundModeButton.BackgroundColor3 = soundMode == "main" and Color3.fromRGB(35, 75, 115) or Color3.fromRGB(105, 75, 35)
        customSoundBox.Visible = soundMode == "custom"
        if soundMode == "custom" then
            customSoundBox:CaptureFocus()
        end
    end)
    customSoundBox.Visible = false

    local send = Instance.new("TextButton")
    send.Size = UDim2.fromOffset(150, 34)
    send.Position = UDim2.new(1, -164, 1, -45)
    send.BackgroundColor3 = Color3.fromRGB(45, 105, 75)
    send.BorderSizePixel = 0
    send.Font = Enum.Font.GothamBold
    send.Text = "GÖNDER"
    send.TextColor3 = Color3.new(1, 1, 1)
    send.TextSize = 11
    send.Parent = panel
    Instance.new("UICorner", send).CornerRadius = UDim.new(0, 8)

    local cancel = Instance.new("TextButton")
    cancel.Size = UDim2.fromOffset(100, 34)
    cancel.Position = UDim2.fromOffset(14, 367)
    cancel.BackgroundTransparency = 1
    cancel.Font = Enum.Font.GothamBold
    cancel.Text = "İPTAL"
    cancel.TextColor3 = Color3.fromRGB(180, 180, 180)
    cancel.TextSize = 11
    cancel.Parent = panel

    send.MouseButton1Click:Connect(function()
        local message = string.sub(box.Text, 1, 260)
        if message:gsub("%s+", "") == "" then
            box.PlaceholderText = "Önce açıklama yaz."
            return
        end
        local duration = tonumber(durationBox.Text) or 4
        duration = math.floor(math.max(1, math.min(60, duration)))
        local notificationTitle = string.sub(titleBox.Text, 1, 70)
        ACC_SendCommand(entry, "tell", message, duration, notificationTitle, soundMode, customSoundBox.Text)
        gui:Destroy()
    end)
    cancel.MouseButton1Click:Connect(function() gui:Destroy() end)
    box:CaptureFocus()
end

local function ACC_OpenKickDialog(entry)
    local gui = Instance.new("ScreenGui")
    gui.Name = "ACCKickDialog"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 1000004
    pcall(function() gui.Parent = CoreGui end)
    if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(390, 292)
    panel.Position = UDim2.new(0.5, -195, 0.5, -146)
    panel.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
    panel.BorderSizePixel = 0
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

    local heading = Instance.new("TextLabel")
    heading.Size = UDim2.new(1, -28, 0, 30)
    heading.Position = UDim2.fromOffset(14, 9)
    heading.BackgroundTransparency = 1
    heading.Font = Enum.Font.GothamBold
    heading.Text = "ACC KICK MESAJI"
    heading.TextColor3 = Color3.new(1, 1, 1)
    heading.TextSize = 14
    heading.TextXAlignment = Enum.TextXAlignment.Left
    heading.Parent = panel

    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, -28, 0, 28)
    hint.Position = UDim2.fromOffset(14, 39)
    hint.BackgroundTransparency = 1
    hint.Font = Enum.Font.Gotham
    hint.Text = "Yalnızca ACC dizinine katılmış istemciye iletilir."
    hint.TextColor3 = Color3.fromRGB(155, 165, 185)
    hint.TextSize = 10
    hint.TextXAlignment = Enum.TextXAlignment.Left
    hint.Parent = panel

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -28, 0, 66)
    box.Position = UDim2.fromOffset(14, 72)
    box.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.MultiLine = true
    box.TextWrapped = true
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.TextYAlignment = Enum.TextYAlignment.Top
    box.PlaceholderText = "Kick mesajını yaz..."
    box.Text = ""
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.Parent = panel
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

    local presetTitle = Instance.new("TextLabel")
    presetTitle.Size = UDim2.new(1, -28, 0, 18)
    presetTitle.Position = UDim2.fromOffset(14, 145)
    presetTitle.BackgroundTransparency = 1
    presetTitle.Font = Enum.Font.GothamBold
    presetTitle.Text = "MESAJ PRESETLERİ"
    presetTitle.TextColor3 = Color3.fromRGB(190, 195, 210)
    presetTitle.TextSize = 10
    presetTitle.TextXAlignment = Enum.TextXAlignment.Left
    presetTitle.Parent = panel

    local presets = {
        {"ERROR 267", "ERROR 267 | Removed from experience."},
        {"ERROR 268", "ERROR 268 | Unexpected client behavior."},
        {"ERROR 277", "ERROR 277 | Connection lost."},
        {"ERROR 279", "ERROR 279 | Failed to connect."},
        {"ERROR 280", "ERROR 280 | Client version check failed."},
        {"ACC DEFAULT", "ACC HUB: oturum sonlandırıldı."}
    }

    for index, preset in ipairs(presets) do
        local column = (index - 1) % 3
        local row = math.floor((index - 1) / 3)
        local button = Instance.new("TextButton")
        button.Size = UDim2.fromOffset(112, 29)
        button.Position = UDim2.fromOffset(14 + column * 120, 166 + row * 35)
        button.BackgroundColor3 = Color3.fromRGB(38, 43, 58)
        button.BorderSizePixel = 0
        button.Font = Enum.Font.GothamBold
        button.Text = preset[1]
        button.TextColor3 = Color3.fromRGB(225, 230, 245)
        button.TextSize = 9
        button.Parent = panel
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
        button.MouseButton1Click:Connect(function()
            box.Text = preset[2]
        end)
    end

    local cancel = Instance.new("TextButton")
    cancel.Size = UDim2.fromOffset(105, 32)
    cancel.Position = UDim2.new(0, 14, 1, -43)
    cancel.BackgroundColor3 = Color3.fromRGB(38, 38, 42)
    cancel.BorderSizePixel = 0
    cancel.Font = Enum.Font.GothamBold
    cancel.Text = "İPTAL"
    cancel.TextColor3 = Color3.fromRGB(210, 210, 215)
    cancel.TextSize = 10
    cancel.Parent = panel
    Instance.new("UICorner", cancel).CornerRadius = UDim.new(0, 7)

    local send = Instance.new("TextButton")
    send.Size = UDim2.fromOffset(150, 32)
    send.Position = UDim2.new(1, -164, 1, -43)
    send.BackgroundColor3 = Color3.fromRGB(135, 53, 53)
    send.BorderSizePixel = 0
    send.Font = Enum.Font.GothamBold
    send.Text = "KICK KOMUTUNU GÖNDER"
    send.TextColor3 = Color3.new(1, 1, 1)
    send.TextSize = 9
    send.Parent = panel
    Instance.new("UICorner", send).CornerRadius = UDim.new(0, 7)

    cancel.MouseButton1Click:Connect(function() gui:Destroy() end)
    send.MouseButton1Click:Connect(function()
        local message = string.sub(box.Text:gsub("^%s+", ""):gsub("%s+$", ""), 1, 180)
        if message == "" then
            box.PlaceholderText = "Önce mesaj yaz veya preset seç."
            return
        end
        ACC_SendCommand(entry, "kick", message)
        gui:Destroy()
    end)
    box:CaptureFocus()
end

local function ACC_RenderUserDirectory(users)
    ACC_ClearUserDirectoryCards()
    ACC_LastDirectoryUsers = users or ACC_LastDirectoryUsers or {}
    local searchTerm = string.lower(tostring(ACC_UserDirectorySearchText or ""))
    -- Aktif oturumlar önce gösterilir; ardından kullanıcı adına göre sıralanır.
    local sortedUsers = {}
    for _, entry in ipairs(ACC_LastDirectoryUsers) do
        table.insert(sortedUsers, entry)
    end
    table.sort(sortedUsers, function(a, b)
        local aOnline, bOnline = a.online == true, b.online == true
        if aOnline ~= bOnline then return aOnline end
        local aName = string.lower(tostring(a.username or a.displayName or a.maskedName or a.name or ""))
        local bName = string.lower(tostring(b.username or b.displayName or b.maskedName or b.name or ""))
        return aName < bName
    end)

    local maxVisibleUsers = 50
    local visibleIndex = 0
    local totalMatches = 0
    for _, entry in ipairs(sortedUsers) do
        local userId = tonumber(entry.userId or entry.UserId)
        local isOnline = entry.online == true or (userId == player.UserId and ACC_PresenceOptIn)
        local maskedName = tostring(entry.maskedName or entry.username or entry.displayName or entry.name or "ACC User")
        local resolvedName = userId and ACC_ResolvedUsernames[userId] or nil
        local suppliedUsername = tostring(entry.username or entry.name or "")
        local displayName = resolvedName
            or (suppliedUsername ~= "" and not string.find(suppliedUsername, "*", 1, true) and suppliedUsername)
            or "Kullanıcı adı alınıyor..."
        -- Worker'dan gelen placeName eski/yanlış olabilir. Görünen adı yalnızca
        -- Roblox MarketplaceService'in PlaceId sorgusuyla doğrulanmış önbellekten al.
        local placeId = tonumber(entry.placeId)
        local cachedGameName = placeId and ACC_ResolvedGameNames[placeId] or nil
        local gameName = cachedGameName
        if not gameName or gameName == "" then
            gameName = placeId and ("PlaceId " .. tostring(placeId) .. " (ad doğrulanıyor)") or "Oyun bilgisi yok"
        end
        local searchable = string.lower(table.concat({
            displayName,
            maskedName,
            gameName,
            tostring(userId or ""),
            tostring(placeId or "")
        }, " "))
        local matchesSearch = searchTerm == "" or string.find(searchable, searchTerm, 1, true) ~= nil
        local validEntry = userId and placeId and (not isOnline or tostring(entry.jobId or "") ~= "")
        if validEntry and (not ACC_OnlineOnlyFilter or isOnline) and matchesSearch then
            totalMatches += 1
            if visibleIndex < maxVisibleUsers then
                visibleIndex += 1
                local showActions = isOnline
                local showKick = ACC_CommandsUnlocked and isOnline
                local card = Instance.new("Frame")
                card.Name = "ACCUser_" .. tostring(userId)
                -- Kart yüksekliği butonların alt kısmını kesmeyecek şekilde sabitlenir.
                card.Size = UDim2.new(1, -12, 0, showKick and 174 or (showActions and 158 or 152))
                card.BackgroundColor3 = Color3.fromRGB(35, 38, 46)
                card.BorderSizePixel = 0
                card.LayoutOrder = 10000 + visibleIndex
                card.Parent = tabUsers
                Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
                local cardStroke = Instance.new("UIStroke", card)
                cardStroke.Color = isOnline and Color3.fromRGB(77, 145, 111) or Color3.fromRGB(105, 105, 115)
                cardStroke.Transparency = 0.55
                cardStroke.Thickness = 1

                local avatar = Instance.new("ImageLabel")
                avatar.Name = "Avatar"
                avatar.Size = UDim2.fromOffset(52, 52)
                avatar.Position = UDim2.new(0, 9, 0, 10)
                avatar.BackgroundColor3 = Color3.fromRGB(52, 52, 58)
                avatar.BorderSizePixel = 0
                avatar.Parent = card
                Instance.new("UICorner", avatar).CornerRadius = UDim.new(0, 8)
                task.spawn(function()
                    local okThumb, imageUrl = pcall(function()
                        return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                    end)
                    if okThumb and avatar.Parent then avatar.Image = imageUrl end
                end)

                local nameLabel = Instance.new("TextLabel")
                nameLabel.Size = UDim2.new(1, -166, 0, 22)
                nameLabel.Position = UDim2.new(0, 70, 0, 7)
                nameLabel.BackgroundTransparency = 1
                nameLabel.Font = Enum.Font.GothamBold
                nameLabel.Text = displayName
                nameLabel.TextColor3 = Color3.fromRGB(235, 239, 248)
                nameLabel.TextSize = 13
                nameLabel.TextXAlignment = Enum.TextXAlignment.Left
                nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
                nameLabel.Parent = card

                local gameLabel = Instance.new("TextLabel")
                gameLabel.Name = "CurrentExperience"
                gameLabel.Size = UDim2.new(1, -166, 0, 19)
                gameLabel.Position = UDim2.new(0, 70, 0, 30)
                gameLabel.BackgroundTransparency = 1
                gameLabel.Font = Enum.Font.GothamMedium
                gameLabel.Text = "OYUN: " .. gameName
                gameLabel.TextColor3 = Color3.fromRGB(145, 190, 225)
                gameLabel.TextSize = 10
                gameLabel.TextXAlignment = Enum.TextXAlignment.Left
                gameLabel.TextTruncate = Enum.TextTruncate.AtEnd
                gameLabel.Parent = card

                -- PlaceId üzerinden deneyimin gerçek adını Roblox katalog bilgisinden çöz.
                -- Worker'dan gelen "Ugc" gibi genel/yanlış adlar bu sorguyla değiştirilir.
                if placeId and not ACC_ResolvedGameNames[placeId] and not ACC_GameNameLookupInProgress[placeId] then
                    ACC_GameNameLookupInProgress[placeId] = true
                    task.spawn(function()
                        local okInfo, productInfo = pcall(function()
                            return game:GetService("MarketplaceService"):GetProductInfo(placeId)
                        end)
                        local resolvedGameName = okInfo and type(productInfo) == "table" and tostring(productInfo.Name or "") or ""
                        if resolvedGameName ~= "" and resolvedGameName ~= "Ugc" and resolvedGameName ~= "UGC" then
                            ACC_ResolvedGameNames[placeId] = resolvedGameName
                            for _, history in pairs(ACC_UserGameLogs) do
                                for _, observed in pairs(history) do
                                    if tonumber(observed.placeId) == tonumber(placeId) then observed.name = resolvedGameName end
                                end
                            end
                            ACC_SaveGameLogs()
                            if gameLabel.Parent then
                                gameLabel.Text = "OYUN: " .. resolvedGameName
                            end
                        elseif gameLabel.Parent and (gameLabel.Text == "OYUN: Oyun adı alınıyor..." or gameLabel.Text == "OYUN: Ugc") then
                            gameLabel.Text = "OYUN: Ad alınamadı (PlaceId: " .. tostring(placeId) .. ")"
                        end
                        ACC_GameNameLookupInProgress[placeId] = nil
                    end)
                elseif cachedGameName and gameLabel.Parent then
                    gameLabel.Text = "OYUN: " .. cachedGameName
                end

                local metaLabel = Instance.new("TextLabel")
                metaLabel.Size = UDim2.new(1, -166, 0, 17)
                metaLabel.Position = UDim2.new(0, 70, 0, 51)
                metaLabel.BackgroundTransparency = 1
                metaLabel.Font = Enum.Font.Gotham
                metaLabel.Text = "ID: " .. tostring(userId) .. "  |  PLACE: " .. tostring(placeId)
                metaLabel.TextColor3 = Color3.fromRGB(155, 160, 173)
                metaLabel.TextSize = 9
                metaLabel.TextXAlignment = Enum.TextXAlignment.Left
                metaLabel.TextTruncate = Enum.TextTruncate.AtEnd
                metaLabel.Parent = card

                local statusLabel = Instance.new("TextLabel")
                statusLabel.Size = UDim2.new(1, -166, 0, 16)
                statusLabel.Position = UDim2.new(0, 70, 0, 70)
                statusLabel.BackgroundTransparency = 1
                statusLabel.Font = Enum.Font.GothamBold
                statusLabel.Text = isOnline and "● ÇEVRİMİÇİ" or "● ÇEVRİMDIŞI"
                statusLabel.TextColor3 = isOnline and Color3.fromRGB(105, 210, 145) or Color3.fromRGB(220, 125, 125)
                statusLabel.TextSize = 9
                statusLabel.TextXAlignment = Enum.TextXAlignment.Left
                statusLabel.Parent = card

                local function makeSmallButton(buttonText, position, width, color, callback)
                    local button = Instance.new("TextButton")
                    button.Size = UDim2.fromOffset(width, 25)
                    button.Position = position
                    button.BackgroundColor3 = color or Color3.fromRGB(65, 72, 86)
                    button.BorderSizePixel = 0
                    button.Font = Enum.Font.GothamBold
                    button.Text = buttonText
                    button.TextColor3 = Color3.new(1, 1, 1)
                    button.TextSize = 9
                    button.Parent = card
                    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
                    button.MouseButton1Click:Connect(callback)
                    return button
                end

                makeSmallButton("ID KOPYALA", UDim2.new(0, 70, 0, 87), 82, Color3.fromRGB(65, 72, 86), function()
                    local copied = false
                    pcall(function() if setclipboard then setclipboard(tostring(userId)); copied = true end end)
                    if not copied then pcall(function() if toclipboard then toclipboard(tostring(userId)); copied = true end end) end
                    notify("Kullanıcılar", copied and "UserId panoya kopyalandı." or "Pano kopyalama bu executor'da desteklenmiyor.")
                end)
                makeSmallButton("PROFİL LİNKİ", UDim2.new(0, 158, 0, 87), 92, Color3.fromRGB(65, 72, 86), function()
                    local profileUrl = "https://www.roblox.com/users/" .. tostring(userId) .. "/profile"
                    local copied = false
                    pcall(function() if setclipboard then setclipboard(profileUrl); copied = true end end)
                    if not copied then pcall(function() if toclipboard then toclipboard(profileUrl); copied = true end end) end
                    notify("Kullanıcılar", copied and "Roblox profil bağlantısı kopyalandı." or profileUrl)
                end)
                makeSmallButton("OYUN LOGLARI", UDim2.new(0, 70, 0, 116), 180, Color3.fromRGB(73, 82, 103), function()
                    ACC_OpenGameLogs(userId, displayName)
                end)

                local joinButton = makeSmallButton("JOIN", UDim2.new(1, -82, 0, 10), 72, Color3.fromRGB(61, 105, 83), function()
                    ACC_JoinDirectoryUser(entry.placeId, entry.jobId)
                end)
                joinButton.Visible = isOnline

                if showActions then
                    makeSmallButton("TELL", UDim2.new(1, -82, 0, 42), 72, Color3.fromRGB(68, 82, 112), function()
                        ACC_OpenTellDialog(entry)
                    end)
                    if showKick then
                        makeSmallButton("KICK", UDim2.new(1, -82, 0, 74), 72, Color3.fromRGB(135, 53, 53), function()
                            ACC_OpenKickDialog(entry)
                        end)
                    end
                end

                if not ACC_ResolvedUsernames[userId] then
                    task.spawn(function()
                        local okName, resolvedName = pcall(function()
                            return Players:GetNameFromUserIdAsync(userId)
                        end)
                        if okName and type(resolvedName) == "string" and resolvedName ~= "" then
                            ACC_ResolvedUsernames[userId] = resolvedName
                            if nameLabel.Parent then nameLabel.Text = resolvedName end
                        elseif nameLabel.Parent then
                            nameLabel.Text = "Roblox kullanıcı adı alınamadı"
                        end
                    end)
                end
                table.insert(ACC_UserDirectoryCards, card)
            end
        end
    end

    if ACC_UserDirectoryStatus and ACC_UserDirectoryStatus.Parent then
        local filterText = ACC_OnlineOnlyFilter and " | yalnızca aktif" or ""
        ACC_UserDirectoryStatus.Text = tostring(totalMatches) .. " eşleşme" .. filterText .. " | " .. tostring(math.min(totalMatches, maxVisibleUsers)) .. " kart gösteriliyor."
    end
end

ACC_UserDirectorySearch:GetPropertyChangedSignal("Text"):Connect(function()
    ACC_UserDirectorySearchText = ACC_UserDirectorySearch.Text
    if not ACC_DirectoryRefreshing then
        task.defer(function()
            if ACC_UserDirectorySearch and ACC_UserDirectorySearch.Parent then
                ACC_RenderUserDirectory(ACC_LastDirectoryUsers)
            end
        end)
    end
end)

local ACC_DirectoryRefreshing = false
-- İlk liste yalnızca başlangıç görüntüsü olarak alınır; eski çevrimiçi kullanıcılar için bildirim yağdırılmaz.
local ACC_OnlineSnapshotInitialized = false
local ACC_OnlineUsersSeen = {}
local ACC_OnlineNoticeSoundId = "rbxassetid://18595195017"

local function ACC_ShowOnlineNotice(userId, entry)
    task.spawn(function()
        local username = tostring(entry.username or entry.name or "")
        if username == "" then
            local ok, resolved = pcall(function()
                return Players:GetNameFromUserIdAsync(tonumber(userId))
            end)
            if ok and resolved then username = tostring(resolved) end
        end
        if username == "" then username = "Roblox Kullanıcısı" end

        -- Roblox'un kendi bildirim servisi.
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "ACC",
                Text = username .. " Şuanda aktif!",
                Duration = 5
            })
        end)

        -- İstenen bildirim sesi; her olay için ayrı Sound oluşturup bitince temizle.
        pcall(function()
            local soundService = game:GetService("SoundService")
            local sound = Instance.new("Sound")
            sound.Name = "AWD_OnlineNotification"
            sound.SoundId = ACC_OnlineNoticeSoundId
            sound.Volume = 1
            sound.Looped = false
            sound.Parent = soundService
            sound:Play()
            sound.Ended:Connect(function()
                pcall(function() sound:Destroy() end)
            end)
            task.delay(12, function()
                if sound and sound.Parent then pcall(function() sound:Destroy() end) end
            end)
        end)
    end)
end

_G.ACC_RefreshUserDirectory = function()
    if ACC_DirectoryRefreshing then return end
    ACC_DirectoryRefreshing = true
    if ACC_UserDirectoryStatus and ACC_UserDirectoryStatus.Parent then
        ACC_UserDirectoryStatus.Text = "Kullanıcı dizini yenileniyor..."
    end
    -- Ağ isteğini ana yükleme akışından ayır; yavaş Worker yanıtı arayüzün açılmasını kilitlemesin.
    task.spawn(function()
        local ok, data, err = pcall(function()
            local result, requestError = ACC_PresenceRequest("GET", "/list")
            return result, requestError
        end)
        if ACC_UserDirectoryStatus and ACC_UserDirectoryStatus.Parent then
            if not ok or not data or type(data.users) ~= "table" then
                ACC_UserDirectoryStatus.Text = "Dizin bağlantısı başarısız: " .. tostring(err or data or "yanıt hatalı") .. " | HTTP/Worker erişimini kontrol et."
            else
                local onlineCount = 0
                local currentOnlineUsers = {}
                for _, entry in ipairs(data.users) do
                    if entry.online == true or entry.online == 1 or entry.online == "true" then
                        entry.online = true
                        ACC_RecordObservedGame(entry)
                        onlineCount += 1
                        local onlineUserId = tostring(entry.userId or entry.UserId or "")
                        if onlineUserId ~= "" then
                            currentOnlineUsers[onlineUserId] = true
                            if ACC_OnlineSnapshotInitialized
                                and not ACC_OnlineUsersSeen[onlineUserId]
                                and onlineUserId ~= tostring(player.UserId) then
                                ACC_ShowOnlineNotice(onlineUserId, entry)
                            end
                        end
                    end
                end
                ACC_OnlineUsersSeen = currentOnlineUsers
                ACC_OnlineSnapshotInitialized = true
                ACC_UserDirectoryStatus.Text = #data.users > 0
                    and (tostring(onlineCount) .. " çevrimiçi | " .. tostring(#data.users - onlineCount) .. " çevrimdışı.")
                    or "Şu anda katılımcı yok."
                ACC_LastDirectoryUsers = data.users
                pcall(ACC_RenderUserDirectory, data.users)
            end
        end
        ACC_DirectoryRefreshing = false
    end)
end

local function ACC_StartPrivacyHeartbeat()
    if ACC_PresenceHeartbeatRunning or not ACC_PresenceOptIn then return end
    ACC_PresenceHeartbeatRunning = true
    task.spawn(function()
        while ACC_PresenceOptIn do
            local placeId = tonumber(game.PlaceId)
            local jobId = tostring(game.JobId or "")
            local placeName = tostring(game.Name or "")
            if not placeId or placeId <= 0 or jobId == "" then
                ACC_UserDirectoryStatus.Text = "Mevcut oyun/sunucu bilgisi henüz hazır değil; tekrar denenecek."
            else
                -- Önce yerel geçmişe kaydet; ardından güncel oturumu Worker'a bildir.
                ACC_RecordObservedGame({
                    userId = tostring(player.UserId), online = true,
                    placeId = placeId, placeName = placeName,
                    jobId = jobId, sessionId = ACC_PresenceSessionId
                })
                local payload = {
                    userId = tostring(player.UserId),
                    sessionId = ACC_PresenceSessionId,
                    commandConsent = ACC_PrivacyAllowCommands == true,
                    placeId = ACC_PrivacyShareGame and placeId or nil,
                    placeName = ACC_PrivacyShareGame and placeName or nil,
                    jobId = ACC_PrivacyShareServer and jobId or nil
                }
                if ACC_PrivacyShareUsername then payload.username = tostring(player.Name) end
                local ok, err = ACC_PresenceRequest("POST", "/heartbeat", payload)
                if ok then
                    ACC_UserDirectoryStatus.Text = "Paylaşım açık | Güncel PlaceId: " .. tostring(placeId)
                else
                    ACC_UserDirectoryStatus.Text = "Paylaşım bağlantısı başarısız: " .. tostring(err or "bağlantı hatası")
                end
            end
            task.wait(ACC_PRESENCE_HEARTBEAT_SECONDS)
        end
        ACC_PresenceHeartbeatRunning = false
    end)
end

AddLabel(tabPrivacy, "VERİ PAYLAŞIM KONTROLÜ")
AddLabel(tabPrivacy, "Aşağıdaki anahtarlar dizine gönderilen bilgileri kontrol eder. Değişiklikler bir sonraki gönderimde uygulanır.", true)
AddToggle(tabPrivacy, "Kullanıcı dizini paylaşımını etkinleştir", ACC_PresenceOptIn, function(enabled)
    if enabled then
        ACC_PresenceOptIn = true
        _G.ACC_PresenceConsentAccepted = true
        ACC_StartPrivacyHeartbeat()
        notify("Gizlilik", "Kullanıcı dizini paylaşımı açıldı.")
    else
        if _G.ACC_LeavePresence then _G.ACC_LeavePresence() end
        notify("Gizlilik", "Kullanıcı dizini paylaşımı kapatıldı.")
    end
end)
AddToggle(tabPrivacy, "Roblox kullanıcı adımı paylaş", ACC_PrivacyShareUsername, function(v) ACC_PrivacyShareUsername=v end)
AddToggle(tabPrivacy, "Oynadığım oyunu ve PlaceId bilgisini paylaş", ACC_PrivacyShareGame, function(v) ACC_PrivacyShareGame=v end)
AddToggle(tabPrivacy, "Sunucu JobId bilgisini paylaş (katılma özelliği)", ACC_PrivacyShareServer, function(v) ACC_PrivacyShareServer=v end)
AddToggle(tabPrivacy, "Gelen kullanıcı komutlarına izin ver", ACC_PrivacyAllowCommands, function(v) ACC_PrivacyAllowCommands=v end)
AddLabel(tabPrivacy, "GİZLİLİK NOTU")
AddLabel(tabPrivacy, "UserId dizin kaydını ilişkilendirmek için zorunludur. Paylaşımı kapatmak mevcut oturum kaydını /leave isteğiyle kaldırır.", true)

AddButton(tabUsers, "Admin Parolası Gir", ACC_ShowBalikPassword)
AddButton(tabUsers, "Listeyi Yenile", function()
    ACC_UserDirectoryStatus.Text = "Kullanıcı dizini yenileniyor..."
    

_G.ACC_RefreshUserDirectory()
end)

-- ANANISTAN BASICS: Sözlüklü, tutarlı Ananca cümle çevirmeni.
do
    AddLabel(tabAnanistanBasics, "ANANCA / CANLI ÇEVİRİ")
    AddLabel(tabAnanistanBasics,
        "Ananca rastgele heceler üretmez. Sabit kelime hazinesi ve basit cümle kuralları kullanır. Bilinmeyen kelimeler anlam uydurulmadan işaretlenir.", true)

    -- Temel Ananca sözlüğü. Aynı kelime her cihazda aynı karşılığı verir.
    local ACC_AnancaToTurkish = {
        mapay="merhaba", napay="git", pepega="aptal", pepe="bebek",
        sena="ben", tana="sen", nema="biz", yema="siz",
        luma="iyi", duma="kötü", pika="küçük", bora="büyük",
        mira="güzel", kora="ev", sopa="su", noka="yemek",
        vaya="gel", dara="dur", yapa="yap", nara="hayır",
        eya="evet", meya="teşekkürler", sala="lütfen",
        pomu="arkadaş", kiki="oyun", ruma="bugün", sumi="yarın",
        tika="şimdi", lori="sonra", papa="baba", mama="anne",
        nini="uyku", zuzu="komik", gaga="konuş", bibi="çocuk",
        bla="laf", blablabla="laf kalabalığı",
        ama="ve", alo="ile", ne="mi", no="değil",
        mi="benim", ti="senin", ni="onun",
        doma="evde", kima="okul", pava="iş",
        sira="mutlu", mora="üzgün", zena="korku",
        fena="çok", lera="az", kala="bir",
        dora="iki", tera="üç", niva="her",
        yori="var", yoru="yok", kela="istemek",
        mava="sevmek", sova="bilmek", rika="görmek",
        pira="duymak", tava="almak", vora="vermek",
        senaa="bizim", tanii="sizin", rava="onlar",
        davi="ben", tavi="sen", ravi="o",
        hena="nasıl", hani="neden", hara="nerede",
        yava="ne", yane="kim", zori="zaman",
        peki="tamam", shala="özür", nera="yardım",
        fira="arkadaşlık", loni="gün", miri="gece",
        kavi="su", peni="ekmek", daki="kahve",
        suni="kitap", veki="telefon", gori="bilgisayar",
        roni="şehir", banu="dünya", zala="güç",
        kenu="hızlı", lenu="yavaş", saku="yeni",
        toku="eski", renu="doğru", venu="yanlış"
    }

    local ACC_TurkishToAnanca = {}
    for ananca, turkish in pairs(ACC_AnancaToTurkish) do
        local key = string.lower(turkish)
        if not ACC_TurkishToAnanca[key] then
            ACC_TurkishToAnanca[key] = ananca
        end
    end
    -- Kullanıcının özellikle belirlediği karşılıklar değiştirilemez.
    ACC_TurkishToAnanca["selam"] = "mapay"
    ACC_TurkishToAnanca["merhaba"] = "mapay"
    ACC_TurkishToAnanca["git"] = "napay"
    ACC_TurkishToAnanca["bebek"] = "pepe"
    ACC_TurkishToAnanca["aptal"] = "pepega"
    ACC_TurkishToAnanca["teşekkürler"] = "meya"
    ACC_TurkishToAnanca["evet"] = "eya"
    ACC_TurkishToAnanca["hayır"] = "nara"
    ACC_TurkishToAnanca["laf kalabalığı"] = "blablabla"

    -- Ananca cümle bağlaçları/ekleri: "na" olumsuzluk, "ke" soru,
    -- "ra" gelecek zaman, "ta" geçmiş zaman, "li" çoğul.
    local ACC_AnancaParticles = {
        ["na"]="değil / -me", ["ke"]="mi / mı",
        ["ra"]="gelecek zaman", ["ta"]="geçmiş zaman",
        ["li"]="çoğul eki"
    }

    local ACC_AnancaPhraseToTurkish = {
        ["napay sena"] = "Merhaba, ben.",
        ["napay tana"] = "Merhaba, sen.",
        ["sena pomu"] = "Ben arkadaşım.",
        ["tana pomu"] = "Sen arkadaşımsın.",
        ["sena luma"] = "Ben iyiyim.",
        ["tana luma"] = "Sen iyisin.",
        ["sena duma"] = "Ben kötüyüm.",
        ["sena kora"] = "Ben evdeyim.",
        ["tana kora"] = "Sen evdesin.",
        ["sena noka"] = "Ben yemek yiyorum.",
        ["vaya doma"] = "Eve gel.",
        ["napay"] = "Git.",
        ["eya"] = "Evet.",
        ["nara"] = "Hayır.",
        ["meya tana"] = "Sana teşekkürler.",
        ["sala"] = "Lütfen.",
        ["tana hena"] = "Sen nasılsın?",
        ["hena tana"] = "Nasılsın?",
        ["yava tana"] = "Sen nesin?",
        ["sena mava tana"] = "Seni seviyorum.",
        ["sena sova"] = "Biliyorum.",
        ["sena no sova"] = "Bilmiyorum.",
        ["tana vaya"] = "Sen gel.",
        ["sena vaya"] = "Ben geliyorum.",
        ["sena napay"] = "Ben gidiyorum.",
        ["nema pomu"] = "Biz arkadaşız."
    }

    local ACC_TurkishPhraseToAnanca = {
        ["nasılsın"] = "hena tana",
        ["ben iyiyim"] = "sena luma",
        ["sen iyisin"] = "tana luma",
        ["seni seviyorum"] = "sena mava tana",
        ["bilmiyorum"] = "sena no sova",
        ["ben gidiyorum"] = "sena napay",
        ["ben geliyorum"] = "sena vaya",
        ["biz arkadaşız"] = "nema pomu",
        ["merhaba ben"] = "napay sena",
        ["eve gel"] = "vaya doma"
    }


    -- Kullanıcının sağladığı 11.000 maddelik sözlük; her satır Türkçe<TAB>Ananca biçimindedir.
    -- Sözlük, mevcut eşleştirmeleri bilinçli olarak geçersiz kılar (napay=selam, mapay=bay bay).
    local ACC_ExpandedDictionaryData = [[
Ananistan	Ananistan
Ananca	Ananca
Ana	Ana
Anan	Anan
Ben	vam
Biz	vamba
Sen	şam
Siz	şamba
Mısır (yiyecek)	kour
Mısırlı / mısır içeren	kourniği
Selam	napay
Bay bay	mapay
Evet	voppa
Hayır	humba
Tamam	panan
Güzel	pay
Çok güzel	sapay
Kolay	zestat
Kolay (argo/kısa)	ze
Saçma	tostik
Gel	gek
Git	kapay
Yemek (isim)	kuvuk
Yemek yemek	kuvuk rarak
Yiyeceğim	kuvuk rarakhu
İnternet şakası / meme	zımbırlakıççı
Bebe (argo)	pepe
Pepega	pepega
Komik	zımbırlak
Mısır topu	kourpoy
Sağ	hit
Sol	sta
Çapraz	iks
Alt	karray
Üst	kaşşat
Rütbe	rakanuk
Asker	karoy
Müdafaa	sakn
Taarruz	sarn
Askerî	karoytz
Bir	rib
İki	iki
Üç	çü
Dört	tröd
Beş	şeb
Altı	ıtla
Yedi	idey
Sekiz	zikes
Dokuz	zukod
On	no
Yirmi	imriy
Otuz	zotu
Kırk	krık
Elli	ille
Altmış	şımtla
Yetmiş	şimtey
Seksen	neskes
Doksan	naskod
Yüz	züy
Üçgen	çüçü
Üçgen prizma / piramit	çüçüçü
Kare	karkar
Küp	karkarkar
Dikdörtgen	karbar
Dikdörtgen prizma	karkarbar
Eşkenar dörtgen	korbarkos
Beşgen	bepbep
Beşgen prizma	bepbepbep
Altıgen	latlat
Altıgen prizma	latlatlat
Sekizgen	kepkep
Daire	poypoy
Küre	poypoypoy
Silindir	poypoykar
Koni	poypoyçü
Elips	poypobax
Mutlak diktatör / Führer	sayarraque
Mutlak diktatörlük makamı	sayarraquelıç
En yüksek yetkili / sağ kol	yarraque
Sağ kol makamı	yarraquelıç
Babapro / aşırı yüceltme	babapro
Tamam değil / sorun var	banan
Onaylanmadı	vobba
Kötü	bay
Çok kötü	sabay
Mısırlı salata / mısır içeren salata	kourniği salata
Mizah içeren	zımbırlakniği
Ananistan özünü taşıyan	Kananistanniği
Tamamlık / onaylanmışlık	pananlıç
Bebelik / çocukluk dönemi	pepeliç
insan	lüçtış
kişi	şömjaçliş
adam	libgumreçnoş
kadın	şekkob
çocuk	lüyçıkgöb
bebek	şörvaynikkub
genç	lillur
yaşlı	şenpolrür
aile	lüthınfölcar
anne	şözat
baba	lişfunet
kardeş	şeçmoşlüjıt
abla	lümcıç
ağabey	şöbbamfiç
arkadaş	liknubgemfoç
dost	şeysok
düşman	lürşıylök
komşu	şöldarriyyuk
öğretmen	linrul
öğrenci	şetyongül
doktor	lütıtnönhal
hemşire	şöşja
komutan	liçguşre
yönetici	şemkoçfüşdı
başkan	lübçım
kral	şökvabnim
kraliçe	liylukleblom
lider	şerpoy
vatandaş	lülhırföy
yabancı	şönzalgirsuy
misafir	litfun
yolcu	şemotlün
işçi	lüşcırötçan
çiftçi	şöçbaş
tüccar	limnuçgeş
sanatçı	şebsomnüçbış
yazar	lükşıb
şair	şöydakrib
oyuncu	lirruyfekgob
sporcu	şelyor
mühendis	lüntılnör
bilim	şötjanlilmur
insanı	ligut
aşçı	şeşkofüt
avcı	lüççışgötat
balıkçı	şömvaç
şoför	liblumleç
pilot	şekpobrümzıç
kaptan	lüyhık
ev	şörzaygik
oda	lilfurneyrok
kapı	şenmol
pencere	lütcınröl
duvar	şöbatfinpul
çatı	lişnu
taban	şeçsoşnü
merdiven	lümşıçlöşşa
balkon	şöbdam
bahçe	likrubfem
sokak	şeyyokgübvım
cadde	lürtıy
yol	şöljarliy
köprü	lingulrernoy
meydan	şetkon
şehir	lüçıtgön
köy	şöşvanitkun
ülke	liçluş
devlet	şempoçrüş
sınır	lübhımföçcaş
başkent	şökzab
mahalle	liyfukneb
bina	şermoylükjıb
okul	lülcır
hastane	şönbalfir
dükkân	litnungelfor
pazar	şesot
fabrika	lüşşılöt
atölye	şöçdaşriyut
depo	limruç
istasyon	şebyomgüç
liman	lüktıbnömhaç
havaalanı	şöyjak
kale	lirguyrek
kule	şelkorfüydık
saray	lünçıl
tapınak	şötvannil
cami	lilutlenlol
müze	şeşpo
kütüphane	lüçhışfö
tiyatro	şömzaçgişsu
sinema	libfum
stadyum	şekmoblüm
park	lüycıkröbçam
orman	şörbay
tarla	lilnurgey
çiftlik	şensolnürbıy
dağ	lütşın
tepe	şödatrin
vadi	lişrufetgon
ova	şeçyoş
plato	lümtıçnöş
nehir	şöbjamliçmuş
dere	likgub
göl	şeykokfüb
deniz	lürçıygöktab
okyanus	şölvar
ada	linluller
kıyı	şetponrülzır
sahil	lühıt
çöl	şöşzagit
mağara	liçfuşnerot
şelale	şemmoç
kaynak	lübcımröç
gölet	şökbabfimpuç
bataklık	liynuk
gökyüzü	şersoynük
bulut	lülşırlöyşak
güneş	şöndal
ay	litrunfel
yıldız	şeyotgünvıl
gezegen	lüştı
uzay	şöçjaşli
galaksi	limguçreşno
evren	şebkom
dünya	lükçıbgöm
toprak	şöyvaknibkum
taş	lirluy
kaya	şelporrüy
kum	lünhılförcay
çamur	şötzan
su	lifutnen
ateş	şeşmolütjın
hava	lüçcış
rüzgâr	şömbaçfiş
yağmur	libnumgeçfoş
kar	şeksob
dolu	lüyşıklöb
buz	şördayrikyub
sis	lilrur
fırtına	şenyolgür
gök	lüttınnölhar
gürültüsü	şöjat
şimşek	lişguret
bitki	şeçkoşfüdıt
ağaç	lümçıç
çiçek	şöbvamniç
yaprak	liklublemloç
kök	şeypok
dal	lürhıyfök
tohum	şölzargiysuk
meyve	linful
sebze	şetmonlül
ot	lücıtrönçal
çimen	şöşba
mantar	liçnuşge
yosun	şemsoçnüşbı
hayvan	lübşım
kuş	şökdabrim
balık	liyrukfebgom
böcek	şeryoy
kelebek	lültırnöy
arı	şönjallirmuy
karınca	litgun
örümcek	şekotfün
kurt	lüşçıgöttan
aslan	şöçvaş
kaplan	limluçleş
ayı	şebpomrüçzış
tilki	lükhıb
tavşan	şöyzakgib
geyik	lirfuynekrob
at	şelmor
eşek	lüncılrör
inek	şötbanfilpur
koyun	linut
keçi	şeşsonüt
domuz	lüçşışlöşat
köpek	şömdaç
kedi	librumfeç
fare	şekyobgümvıç
fil	lüytık
zürafa	şörjaylik
maymun	lilgurreynok
yılan	şenkol
kaplumbağa	lütçıngöl
kartal	şövatninkul
güvercin	lişlu
serçe	şeçpoşrü
baykuş	lümhıçföşca
tavuk	şöbzam
horoz	likfubnem
ördek	şeymoklübjım
kaz	lürcıy
penguen	şölbarfiy
yunus	linnulgerfoy
balina	şetson
köpekbalığı	lüşıtlön
ekmek	şöşdarityun
yemek	liçruş
çorba	şemyoçgüş
et	lübtımnöçhaş
süt	şökjab
peynir	liygukreb
yoğurt	şerkoyfükdıb
yumurta	lülçır
yağ	şönvalnir
tuz	litlunlellor
şeker	şepot
bal	lüşhıföt
un	şöçzaşgisut
pirinç	limfuç
buğday	şebmomlüç
arpa	lükcıbrömçaç
patates	şöybak
domates	lirnuygek
biber	şelsornüybık
salatalık	lünşıl
soğan	şötdanril
sarımsak	lirutfengol
havuç	şeşyo
elma	lüçtışnö
armut	şömjaçlişmu
üzüm	libgum
kiraz	şekkobfüm
şeftali	lüyçıkgöbtam
kayısı	şörvay
erik	lillurley
portakal	şenpolrürzıy
limon	lüthın
muz	şözatgin
çilek	lişfunetron
karpuz	şeçmoş
kavun	lümcıçröş
ceviz	şöbbamfiçpuş
fındık	liknub
badem	şeysoknüb
fıstık	lürşıylökşab
kahve	şöldar
çay	linrulfer
tabak	şetyongülvır
bardak	lütıt
fincan	şöşjalit
şişe	liçguşrenot
kaşık	şemkoç
çatal	lübçımgöç
bıçak	şökvabnimkuç
tencere	liyluk
tava	şerpoyrük
kazan	lülhırföycak
ocak	şönzal
fırın	litfunnel
buzdolabı	şemotlünjıl
masa	lüşcı
sandalye	şöçbaşfi
koltuk	limnuçgeşfo
yatak	şebsom
yastık	lükşıblöm
battaniye	şöydakribyum
dolap	lirruy
raf	şelyorgüy
çekmece	lüntılnörhay
halı	şötjan
perde	ligutren
lamba	şeşkofütdın
ışık	lüççış
telefon	şömvaçniş
bilgisayar	liblumleçloş
ekran	şekpob
klavye	lüyhıkföb
yazıcı	şörzaygiksub
kamera	lilfur
mikrofon	şenmollür
hoparlör	lütcınrölçar
kulaklık	şöbat
kablo	lişnuget
internet	şeçsoşnübıt
ağ	lümşıç
sunucu	şöbdamriç
dosya	likrubfemgoç
klasör	şeyyok
program	lürtıynök
uygulama	şöljarliymuk
oyun	lingul
kod	şetkonfül
veri	lüçıtgöntal
bilgi	şöşva
mesaj	liçluşle
mektup	şempoçrüşzı
kitap	lübhım
defter	şökzabgim
kalem	liyfuknebrom
silgi	şermoy
cetvel	lülcırröy
çanta	şönbalfirpuy
kâğıt	litnun
harita	şesotnün
resim	lüşşılötşan
fotoğraf	şöçdaş
müzik	limruçfeş
şarkı	şebyomgüçvış
ses	lüktıb
film	şöyjaklib
hikâye	lirguyreknob
masal	şelkor
şiir	lünçılgör
haber	şötvannilkur
gazete	lilut
dergi	şeşporüt
belge	lüçhışföcat
sözlük	şömzaç
dil	libfumneç
kelime	şekmoblümjıç
cümle	lüycık
harf	şörbayfik
hece	lilnurgeyfok
sayı	şensol
rakam	lütşınlöl
ölçü	şödatrinyul
uzunluk	lişru
genişlik	şeçyoşgü
yükseklik	lümtıçnöşha
ağırlık	şöbjam
hız	likgubrem
sıcaklık	şeykokfübdım
zaman	lürçıy
tarih	şölvarniy
gün	linlullerloy
hafta	şetpon
yıl	lühıtfön
saat	şöşzagitsun
dakika	liçfuş
saniye	şemmoçlüş
sabah	lübcımröççaş
öğle	şökbab
akşam	liynukgeb
gece	şersoynükbıb
bugün	lülşır
yarın	şöndalrir
dün	litrunfelgor
şimdi	şeyot
sonra	lüştınöt
önce	şöçjaşlimut
an	limguç
geçmiş	şebkomfüç
gelecek	lükçıbgömtaç
başlangıç	şöyvak
son	lirluylek
sonuç	şelporrüyzık
sebep	lünhıl
amaç	şötzangil
neden	lifutnenrol
cevap	şeşmo
soru	lüçcışrö
örnek	şömbaçfişpu
fikir	libnum
düşünce	şeksobnüm
akıl	lüyşıklöbşam
zihin	şörday
hafıza	lilrurfey
rüya	şenyolgürvıy
hayal	lüttın
umut	şöjatlin
korku	lişguretnon
sevinç	şeçkoş
üzüntü	lümçıçgöş
öfke	şöbvamniçkuş
şaşkınlık	liklub
sevgi	şeypokrüb
nefret	lürhıyfökcab
barış	şölzar
savaş	linfulner
kavga	şetmonlüljır
anlaşma	lücıt
yasa	şöşbafit
kural	liçnuşgefot
hak	şemsoç
özgürlük	lübşımlöç
görev	şökdabrimyuç
sorumluluk	liyruk
adalet	şeryoygük
düzen	lültırnöyhak
güven	şönjal
tehlike	litgunrel
yardım	şekotfündıl
destek	lüşçı
başarı	şöçvaşni
zafer	limluçleşlo
yenilgi	şebpom
hata	lükhıbföm
sorun	şöyzakgibsum
çözüm	lirfuy
fırsat	şelmorlüy
seçim	lüncılrörçay
karar	şötban
para	linutgen
altın	şeşsonütbın
gümüş	lüçşış
bakır	şömdaçriş
demir	librumfeçgoş
çelik	şekyob
tahta	lüytıknöb
plastik	şörjaylikmub
cam	lilgur
kumaş	şenkolfür
deri	lütçıngöltar
iplik	şövat
iğne	lişlulet
düğme	şeçpoşrüzıt
giysi	lümhıç
gömlek	şöbzamgiç
pantolon	likfubnemroç
elbise	şeymok
etek	lürcıyrök
ceket	şölbarfiypuk
mont	linnul
ayakkabı	şetsonnül
bot	lüşıtlönşal
çorap	şöşda
şapka	liçruşfe
eldiven	şemyoçgüşvı
kemer	lübtım
baş	şökjablim
saç	liygukrebnom
göz	şerkoy
kulak	lülçırgöy
burun	şönvalnirkuy
ağız	litlun
diş	şepotrün
boyun	lüşhıfötcan
omuz	şöçzaş
kol	limfuçneş
dirsek	şebmomlüçjış
el	lükcıb
parmak	şöybakfib
göğüs	lirnuygekfob
sırt	şelsor
karın	lünşıllör
bel	şötdanrilyur
bacak	lirut
diz	şeşyogüt
ayak	lüçtışnöhat
topuk	şömjaç
kalp	libgumreç
kan	şekkobfümdıç
kemik	lüyçık
kas	şörvaynik
nefes	lillurleylok
koku	şenpol
tat	lüthınföl
renk	şözatginsul
şekil	lişfu
çizgi	şeçmoşlü
nokta	lümcıçröşça
yüzey	şöbbam
alan	liknubgem
hacim	şeysoknübbım
kenar	lürşıy
köşe	şöldarriy
merkez	linrulfergoy
açı	şetyon
yön	lütıtnön
taraf	şöşjalitmun
mesafe	liçguş
konum	şemkoçfüş
hareket	lübçımgöçtaş
güç	şökvab
enerji	liylukleb
elektrik	şerpoyrükzıb
makine	lülhır
motor	şönzalgir
araç	litfunnelror
araba	şemot
kamyon	lüşcıröt
otobüs	şöçbaşfiput
tren	limnuç
tramvay	şebsomnüç
bisiklet	lükşıblömşaç
motosiklet	şöydak
uçak	lirruyfek
helikopter	şelyorgüyvık
gemi	lüntıl
tekne	şötjanlil
roket	ligutrennol
uydu	şeşko
yakıt	lüççışgö
lastik	şömvaçnişku
tekerlek	liblum
direksiyon	şekpobrüm
fren	lüyhıkföbcam
vites	şörzay
silah	lilfurney
zırh	şenmollürjıy
kalkan	lütcın
kılıç	şöbatfin
mızrak	lişnugetfon
ok	şeçsoş
yay	lümşıçlöş
kask	şöbdamriçyuş
üniforma	likrub
bayrak	şeyyokgüb
amblem	lürtıynökhab
arma	şöljar
madalya	lingulrer
birlik	şetkonfüldır
bölük	lüçıt
tabur	şöşvanit
alay	liçluşlelot
tümen	şempoç
filo	lübhımföç
üs	şökzabgimsuç
karargâh	liyfuk
devriye	şermoylük
nöbet	lülcırröyçak
emir	şönbal
rapor	litnungel
strateji	şesotnünbıl
taktik	lüşşı
savunma	şöçdaşri
saldırı	limruçfeşgo
geri	şebyom
çekilme	lüktıbnöm
keşif	şöyjaklibmum
eğitim	lirguy
tatbikat	şelkorfüy
disiplin	lünçılgörtay
spor	şötvan
futbol	lilutlen
basketbol	şeşporützın
voleybol	lüçhış
tenis	şömzaçgiş
yüzme	libfumneçroş
koşu	şekmob
atlama	lüycıkröb
güreş	şörbayfikpub
boks	lilnur
oyuncak	şensolnür
top	lütşınlölşar
kart	şödat
zar	lişrufet
takım	şeçyoşgüvıt
yarış	lümtıç
müsabaka	şöbjamliç
hakem	likgubremnoç
antrenman	şeykok
kondisyon	lürçıygök
puan	şölvarniykuk
skor	linlul
kupa	şetponrül
ödül	lühıtföncal
sağlık	şöşza
hastalık	liçfuşne
ağrı	şemmoçlüşjı
yara	lübcım
ilaç	şökbabfim
tedavi	liynukgebfom
ameliyat	şersoy
iyileşme	lülşırlöy
beden	şöndalriryuy
ruh	litrun
yaşam	şeyotgün
ölüm	lüştınöthan
doğum	şöçjaş
temizlik	limguçreş
kir	şebkomfüçdış
sabun	lükçıb
havlu	şöyvaknib
fırçası	lirluyleklob
tarak	şelpor
ayna	lünhılför
duş	şötzangilsur
banyo	lifut
tuvalet	şeşmolüt
mutfak	lüçcışröçat
salon	şömbaç
iş	libnumgeç
meslek	şeksobnümbıç
çalışma	lüyşık
dinlenme	şördayrik
tatil	lilrurfeygok
yolculuk	şenyol
gezi	lüttınnöl
ziyaret	şöjatlinmul
toplantı	lişgu
tören	şeçkoşfü
festival	lümçıçgöşta
bayram	şöbvam
gelenek	liklublem
kültür	şeypokrübzım
uygarlık	lürhıy
toplum	şölzargiy
halk	linfulnerroy
millet	şetmon
lehçe	lücıtrön
alfabe	şöşbafitpun
matematik	liçnuş
geometri	şemsoçnüş
fizik	lübşımlöçşaş
kimya	şökdab
biyoloji	liyrukfeb
astronomi	şeryoygükvıb
coğrafya	lültır
felsefe	şönjallir
sanat	litgunrelnor
edebiyat	şekot
ekonomi	lüşçıgöt
ticaret	şöçvaşnikut
siyaset	limluç
yönetim	şebpomrüç
hukuk	lükhıbfömcaç
teknoloji	şöyzak
mühendislik	lirfuynek
bilimi	şelmorlüyjık
iyi	lüncıl
büyük	şötbanfil
küçük	linutgenfol
uzun	şeşso
kısa	lüçşışlö
geniş	şömdaçrişyu
dar	librum
yüksek	şekyobgüm
alçak	lüytıknöbham
derin	şörjay
sığ	lilgurrey
ağır	şenkolfürdıy
hafif	lütçın
hızlı	şövatnin
yavaş	lişluletlon
güçlü	şeçpoş
güçsüz	lümhıçföş
sağlam	şöbzamgiçsuş
kırık	likfub
yeni	şeymoklüb
eski	lürcıyrökçab
temiz	şölbar
kirli	linnulger
sıcak	şetsonnülbır
soğuk	lüşıt
ılık	şöşdarit
serin	liçruşfegot
kuru	şemyoç
ıslak	lübtımnöç
açık	şökjablimmuç
kapalı	liyguk
boş	şerkoyfük
yakın	lülçırgöytak
uzak	şönval
erken	litlunlel
geç	şepotrünzıl
doğru	lüşhı
yanlış	şöçzaşgi
gerçek	limfuçneşro
sahte	şebmom
çirkin	lükcıbröm
parlak	şöybakfibpum
karanlık	lirnuy
aydınlık	şelsornüy
renkli	lünşıllörşay
renksiz	şötdan
sessiz	lirutfen
gürültülü	şeşyogütvın
sakin	şeypokrübzımn
öfkeli	lürhıyn
mutlu	şölzargiyn
mutsuz	linfulnerroyn
neşeli	şetmonn
üzgün	lücıtrönn
korkak	şöşbafitpunn
cesur	liçnuşn
akıllı	şemsoçnüşn
aptal	lübşımlöçşaşn
zeki	şökdabn
bilge	liyrukfebn
cahil	şeryoygükvıbn
zor	lültırn
basit	şönjallirn
karmaşık	litgunrelnorn
önemli	şekotn
önemsiz	lüşçıgötn
değerli	şöçvaşnikutn
değersiz	limluçn
pahalı	şebpomrüçn
ucuz	lükhıbfömcaçn
zengin	şöyzakn
fakir	lirfuynekn
özgür	şelmorlüyjıkn
tutsak	lüncıln
güvenli	şötbanfiln
tehlikeli	linutgenfoln
canlı	şeşson
cansız	lüçşışlön
doğal	şömdaçrişyun
yapay	librumn
yumuşak	şekyobgümn
sert	lüytıknöbhamn
keskin	şörjayn
körelmiş	lilgurreyn
düz	şenkolfürdıyn
eğri	lütçınn
yuvarlak	şövatninn
köşeli	lişluletlonn
simetrik	şeçpoşn
asimetrik	lümhıçföşn
benzer	şöbzamgiçsuşn
farklı	likfubn
eşit	şeymoklübn
eşitsiz	lürcıyrökçabn
tam	şölbarn
eksik	linnulgern
mükemmel	şetsonnülbırn
bozuk	lüşıtn
sağlıklı	şöşdaritn
hasta	liçruşfegotn
zayıf	şemyoçn
esnek	lübtımnöçn
katı	şökjablimmuçn
sıvı	liygukn
gaz	şerkoyfükn
metal	lülçırgöytakn
ahşap	şönvaln
taşlı	litlunleln
kumlu	şepotrünzıln
çamurlu	lüşhın
karlı	şöçzaşgin
yağmurlu	limfuçneşron
güneşli	şebmomn
bulutlu	lükcıbrömn
rüzgârlı	şöybakfibpumn
sisli	lirnuyn
fırtınalı	şelsornüyn
tatlı	lünşıllörşayn
acı	şötdann
ekşi	lirutfenn
tuzlu	şeşyogütvınn
baharatlı	lüçtışn
lezzetli	şömjaçlişn
tatsız	libgumreçnoşn
kokulu	şekkobn
kokusuz	lüyçıkgöbn
taze	şörvaynikkubn
bayat	lillurn
pişmiş	şenpolrürn
çiğ	lüthınfölcarn
olgun	şözatn
ham	lişfunetn
kıvrımlı	şeçmoşlüjıtn
ince	lümcıçn
kalın	şöbbamfiçn
seyrek	liknubgemfoçn
sık	şeysokn
yoğun	lürşıylökn
hafifçe	şöldarriyyukn
aşırı	linruln
orta	şetyongüln
büyükçe	lütıtnönhaln
küçücük	şöşjan
evrensel	liçguşren
yerel	şemkoçfüşdın
resmi	lübçımn
gayriresmi	şökvabnimn
sivil	liylukleblomn
siyasi	şerpoyn
ekonomik	lülhırföyn
tarihî	şönzalgirsuyn
bilimsel	litfunn
teknik	şemotlünn
sanatsal	lüşcırötçann
sosyal	şöçbaşn
kişisel	limnuçgeşn
ortak	şebsomnüçbışn
özel	lükşıbn
gizli	şöydakribn
seçik	lirruyfekgobn
belirsiz	şelyorn
kesin	lüntılnörn
muhtemel	şötjanlilmurn
imkânsız	ligutn
mümkün	şeşkofütn
gerekli	lüççışgötatn
gereksiz	şömvaçn
zorunlu	liblumleçn
isteğe	şekpobrümzıçn
bağlı	lüyhıkn
sürekli	şörzaygikn
geçici	lilfurneyrokn
kalıcı	şenmoln
anlık	lütcınröln
günlük	şöbatfinpuln
haftalık	lişnun
aylık	şeçsoşnün
yıllık	lümşıçlöşşan
düzenli	şöbdamn
düzensiz	likrubfemn
sıradan	şeyyokgübvımn
olağanüstü	lürtıyn
garip	şöljarliyn
tuhaf	lingulrernoyn
ciddi	şetkonn
saygılı	lüçıtgönn
kaba	şöşvanitkunn
nazik	liçluşn
kibar	şempoçrüşn
acımasız	lübhımföçcaşn
merhametli	şökzabn
dürüst	liyfuknebn
yalancı	şermoylükjıbn
sadık	lülcırn
güvenilir	şönbalfirn
şüpheli	litnungelforn
dikkatli	şesotn
dikkatsiz	lüşşılötn
hazır	şöçdaşriyutn
meşgul	limruçn
yorgun	şebyomgüçn
dinç	lüktıbnömhaçn
uykulu	şöyjakn
uyanık	lirguyrekn
aç	şelkorfüydıkn
tok	lünçıln
susamış	şötvanniln
doymuş	lilutlenloln
olmak	şeşpon
yapmak	lüçhışfön
etmek	şömzaçgişsun
gitmek	libfumn
gelmek	şekmoblümn
görmek	lüycıkröbçamn
bakmak	şörbayn
duymak	lilnurgeyn
dinlemek	şensolnürbıyn
konuşmak	lütşınn
söylemek	şödatrinn
sormak	lişrufetgonn
cevaplamak	şeçyoşn
düşünmek	lümtıçnöşn
bilmek	şöbjamliçmuşn
öğrenmek	likgubn
öğretmek	şeykokfübn
okumak	lürçıygöktabn
yazmak	şölvarn
çizmek	linlullern
silmek	şetponrülzırn
hesaplamak	lühıtn
saymak	şöşzagitn
ölçmek	liçfuşnerotn
tartmak	şemmoçn
almak	lübcımröçn
vermek	şökbabfimpuçn
bulmak	liynukn
kaybetmek	şersoynükn
aramak	lülşırlöyşakn
saklamak	şöndaln
açmak	litrunfeln
kapatmak	şeyotgünvıln
başlamak	lüştın
bitirmek	şöçjaşlin
durmak	limguçreşnon
oturmak	şebkomn
kalkmak	lükçıbgömn
yatmak	şöyvaknibkumn
uyumak	lirluyn
uyanmak	şelporrüyn
içmek	lünhılförcayn
pişirmek	şötzann
hazırlamak	lifutnenn
taşımak	şeşmolütjınn
tutmak	lüçcışn
bırakmak	şömbaçfişn
atmak	libnumgeçfoşn
çekmek	şeksobn
itmek	lüyşıklöbn
kaldırmak	şördayrikyubn
indirmek	lilrurn
yürümek	şenyolgürn
koşmak	lüttınnölharn
zıplamak	şöjatn
uçmak	lişguretn
yüzmek	şeçkoşfüdıtn
sürmek	lümçıçn
binmek	şöbvamniçn
inmek	liklublemloçn
dönmek	şeypokn
çevirmek	lürhıyfökn
değişmek	şölzargiysukn
değiştirmek	linfuln
büyümek	şetmonlüln
küçülmek	lücıtrönçaln
gelişmek	şöşban
azalmak	liçnuşgen
artmak	şemsoçnüşbın
yükselmek	lübşımn
düşmek	şökdabrimn
kırmak	liyrukfebgomn
onarmak	şeryoyn
kurmak	lültırnöyn
yıkmak	şönjallirmuyn
üretmek	litgunn
yaratmak	şekotfünn
tasarlamak	lüşçıgöttann
denemek	şöçvaşn
seçmek	limluçleşn
istemek	şebpomrüçzışn
sevmek	lükhıbn
korkmak	şöyzakgibn
ummak	lirfuynekrobn
inanmak	şelmorn
güvenmek	lüncılrörn
şüphelenmek	şötbanfilpurn
korumak	linutn
savunmak	şeşsonütn
saldırmak	lüçşışlöşatn
kaçmak	şömdaçn
sakınmak	librumfeçn
kazanmak	şekyobgümvıçn
yenmek	lüytıkn
yenilmek	şörjaylikn
savaşmak	lilgurreynokn
barışmak	şenkoln
anlaşmak	lütçıngöln
tartışmak	şövatninkuln
bağışlamak	lişlun
özür	şeçpoşrün
dilemek	lümhıçföşcan
gülmek	şöbzamn
ağlamak	likfubnemn
bağırmak	şeymoklübjımn
fısıldamak	lürcıyn
dans	şölbarfiyn
oynamak	linnulgerfoyn
yarışmak	şetsonn
çalışmak	lüşıtlönn
dinlenmek	şöşdarityunn
beklemek	liçruşn
acele	şemyoçgüşn
gecikmek	lübtımnöçhaşn
buluşmak	şökjabn
ayrılmak	liygukrebn
evlenmek	şerkoyfükdıbn
doğurmak	lülçırn
büyütmek	şönvalnirn
yaşamak	litlunlellorn
ölmek	şepotn
doğmak	lüşhıfötn
iyileşmek	şöçzaşgisutn
hastalanmak	limfuçn
dokunmak	şebmomlüçn
hissetmek	lükcıbrömçaçn
koklamak	şöybakn
tatmak	lirnuygekn
göstermek	şelsornüybıkn
anlatmak	lünşıln
açıklamak	şötdanriln
tanımlamak	lirutfengoln
tercüme	şeşyon
paylaşmak	lüçtışnön
bölmek	şömjaçlişmun
birleştirmek	libgumn
eklemek	şekkobfümn
çıkarmak	lüyçıkgöbtamn
toplamak	şörvayn
dağıtmak	lillurleyn
bağlamak	şenpolrürzıyn
çözmek	lüthınn
kilitlemek	şözatginn
açığa	lişfunetronn
kaydetmek	şeçmoşn
yüklemek	lümcıçröşn
göndermek	şöbbamfiçpuşn
ulaşmak	liknubn
yetişmek	şeysoknübn
geçmek	lürşıylökşabn
aşmak	şöldarn
takip	linrulfern
yönetmek	şetyongülvırn
yönetilmek	lütıtn
emretmek	şöşjalitn
itaat	liçguşrenotn
izin	şemkoçn
yasaklamak	lübçımgöçn
kontrol	şökvabnimkuçn
denetlemek	liylukn
planlamak	şerpoyrükn
organize	lülhırföycakn
düzenlemek	şönzaln
karıştırmak	litfunneln
temizlemek	şemotlünjıln
kirletmek	lüşcın
yıkamak	şöçbaşfin
kurutmak	limnuçgeşfon
süpürmek	şebsomn
silkmek	lükşıblömn
giyinmek	şöydakribyumn
soyunmak	lirruyn
takmak	şelyorgüyn
dikmek	lüntılnörhayn
kesmek	şötjann
biçmek	ligutrenn
kazmak	şeşkofütdınn
sulamak	lüççışn
avlamak	şömvaçnişn
beslemek	liblumleçloşn
eğitmek	şekpobn
alıştırmak	lüyhıkföbn
tamir	şörzaygiksubn
incelemek	lilfurn
araştırmak	şenmollürn
keşfetmek	lütcınrölçarn
icat	şöbatn
kanıtlamak	lişnugetn
karşılaştırmak	şeçsoşnübıtn
değerlendirmek	lümşıçn
tahmin	şöbdamriçn
hatırlamak	likrubfemgoçn
unutmak	şeyyokn
fark	lürtıynökn
anlamak	şöljarliymukn
kavramak	linguln
çözümlemek	şetkonfüln
yorumlamak	lüçıtgöntaln
eleştirmek	şöşvan
onaylamak	liçluşlen
reddetmek	şempoçrüşzın
kabul	lübhımn
teklif	şökzabgimn
önermek	liyfuknebromn
rica	şermoyn
teşekkür	lülcırröyn
selamlamak	şönbalfirpuyn
vedalaşmak	litnunn
kutlamak	şesotnünn
yas	lüşşılötşann
dua	şöçdaşn
ibadet	limruçfeşn
şükretmek	şebyomgüçvışn
eski kapı	lüktıbn
eski duvar	şöyjaklibn
eski köprü	lirguyreknobn
eski yol	şelkorn
eski araç	lünçılgörn
eski gemisi	şötvannilkurn
eski uçak	lilutn
eski istasyon	şeşporütn
eski merkez	lüçhışföcatn
eski bölge	şömzaçn
eski alan	libfumneçn
eski bölüm	şekmoblümjıçn
eski sistem	lüycıkn
eski birim	şörbayfikn
eski takım	lilnurgeyfokn
eski grup	şensoln
eski oda	lütşınlöln
eski salon	şödatrinyuln
eski kule	lişrun
eski kale	şeçyoşgün
eski harita	lümtıçnöşhan
eski işaret	şöbjamn
eski kural	likgubremn
eski plan	şeykokfübdımn
eski görev	lürçıyn
eski emir	şölvarniyn
eski rapor	linlullerloyn
eski defter	şetponn
eski kitap	lühıtfönn
eski okul	şöşzagitsunn
eski bahçe	liçfuşn
eski park	şemmoçlüşn
eski meydan	lübcımröççaşn
eski pazar	şökbabn
eski depo	liynukgebn
eski atölye	şersoynükbıbn
eski makine	lülşırn
eski motor	şöndalrirn
eski cihaz	litrunfelgorn
eski alet	şeyotn
eski kutusu	lüştınötn
eski çanta	şöçjaşlimutn
eski masa	limguçn
eski sandalye	şebkomfüçn
eski lamba	lükçıbgömtaçn
eski ekran	şöyvakn
eski program	lirluylekn
eski oyun	şelporrüyzıkn
eski dosya	lünhıln
eski ağ	şötzangiln
eski sunucu	lifutnenroln
eski veri	şeşmon
eski mesaj	lüçcışrön
eski ses	şömbaçfişpun
eski görüntü	libnumn
eski kayıt	şeksobnümn
eski belge	lüyşıklöbşamn
eski sözlük	şördayn
eski kelime	lilrurfeyn
eski cümle	şenyolgürvıyn
eski harf	lüttınn
eski sayı	şöjatlinn
eski ölçü	lişguretnonn
eski çizgi	şeçkoşn
eski nokta	lümçıçgöşn
eski şekil	şöbvamniçkuşn
eski hacim	liklubn
eski yüzey	şeypokrübn
eski kenar	lürhıyfökcabn
eski köşe	şölzarn
eski yön	linfulnern
eski konum	şetmonlüljırn
eski hareket	lücıtn
eski enerji	şöşbafitn
eski güç	liçnuşgefotn
eski kaynak	şemsoçn
eski madde	lübşımlöçn
eski ürün	şökdabrimyuçn
eski yiyecek	liyrukn
eski içecek	şeryoygükn
eski bitki	lültırnöyhakn
eski hayvan	şönjaln
eski kuş	litgunreln
eski balık	şekotfündıln
eski çiçek	lüşçın
eski ağaç	şöçvaşnin
eski taş	limluçleşlon
eski metal	şebpomn
eski renk	lükhıbfömn
eski ışık	şöyzakgibsumn
eski gölge	lirfuyn
eski hava	şelmorlüyn
eski su	lüncılrörçayn
eski ateş	şötbann
eski rüzgâr	linutgenn
eski yağmur	şeşsonütbınn
eski kar	lüçşışn
eski buz	şömdaçrişn
eski gün	librumfeçgoşn
eski gece	şekyobn
eski hafta	lüytıknöbn
eski ay	şörjaylikmubn
eski yıl	lilgurn
eski saat	şenkolfürn
eski dakika	lütçıngöltarn
eski an	şövatn
eski zaman	lişluletn
eski tarih	şeçpoşrüzıtn
eski kişi	lümhıçn
eski insan	şöbzamgiçn
eski çocuk	likfubnemroçn
eski öğrenci	şeymokn
eski öğretmen	lürcıyrökn
eski doktor	şölbarfiypukn
eski asker	linnuln
eski komutan	şetsonnüln
eski başkan	lüşıtlönşaln
eski lider	şöşdan
eski hak	liçruşfen
eski sorumluluk	şemyoçgüşvın
eski özgürlük	lübtımn
eski adalet	şökjablimn
eski güven	liygukrebnomn
eski tehlike	şerkoyn
eski yardım	lülçırgöyn
eski başarı	şönvalnirkuyn
eski çözüm	litlunn
yeni kapı	şepotrünn
yeni duvar	lüşhıfötcann
yeni köprü	şöçzaşn
yeni yol	limfuçneşn
yeni araç	şebmomlüçjışn
yeni gemisi	lükcıbn
yeni uçak	şöybakfibn
yeni istasyon	lirnuygekfobn
yeni merkez	şelsorn
yeni bölge	lünşıllörn
yeni alan	şötdanrilyurn
yeni bölüm	lirutn
yeni sistem	şeşyogütn
yeni birim	lüçtışnöhatn
yeni takım	şömjaçn
yeni grup	libgumreçn
yeni oda	şekkobfümdıçn
yeni salon	lüyçıkn
yeni kule	şörvaynikn
yeni kale	lillurleylokn
yeni harita	şenpoln
yeni işaret	lüthınföln
yeni kural	şözatginsuln
yeni plan	lişfun
yeni görev	şeçmoşlün
yeni emir	lümcıçröşçan
yeni rapor	şöbbamn
yeni defter	liknubgemn
yeni kitap	şeysoknübbımn
yeni okul	lürşıyn
yeni bahçe	şöldarriyn
yeni park	linrulfergoyn
yeni meydan	şetyonn
yeni pazar	lütıtnönn
yeni depo	şöşjalitmunn
yeni atölye	liçguşn
yeni makine	şemkoçfüşn
yeni motor	lübçımgöçtaşn
yeni cihaz	şökvabn
yeni alet	liyluklebn
yeni kutusu	şerpoyrükzıbn
yeni çanta	lülhırn
yeni masa	şönzalgirn
yeni sandalye	litfunnelrorn
yeni lamba	şemotn
yeni ekran	lüşcırötn
yeni program	şöçbaşfiputn
yeni oyun	limnuçn
yeni dosya	şebsomnüçn
yeni ağ	lükşıblömşaçn
yeni sunucu	şöydakn
yeni veri	lirruyfekn
yeni mesaj	şelyorgüyvıkn
yeni ses	lüntıln
yeni görüntü	şötjanliln
yeni kayıt	ligutrennoln
yeni belge	şeşkon
yeni sözlük	lüççışgön
yeni kelime	şömvaçnişkun
yeni cümle	liblumn
yeni harf	şekpobrümn
yeni sayı	lüyhıkföbcamn
yeni ölçü	şörzayn
yeni çizgi	lilfurneyn
yeni nokta	şenmollürjıyn
yeni şekil	lütcınn
yeni hacim	şöbatfinn
yeni yüzey	lişnugetfonn
yeni kenar	şeçsoşn
yeni köşe	lümşıçlöşn
yeni yön	şöbdamriçyuşn
yeni konum	likrubn
yeni hareket	şeyyokgübn
yeni enerji	lürtıynökhabn
yeni güç	şöljarn
yeni kaynak	lingulrern
yeni madde	şetkonfüldırn
yeni ürün	lüçıtn
yeni yiyecek	şöşvanitn
yeni içecek	liçluşlelotn
yeni bitki	şempoçn
yeni hayvan	lübhımföçn
yeni kuş	şökzabgimsuçn
yeni balık	liyfukn
yeni çiçek	şermoylükn
yeni ağaç	lülcırröyçakn
yeni taş	şönbaln
yeni metal	litnungeln
yeni renk	şesotnünbıln
yeni ışık	lüşşın
yeni gölge	şöçdaşrin
yeni hava	limruçfeşgon
yeni su	şebyomn
yeni ateş	lüktıbnömn
yeni rüzgâr	şöyjaklibmumn
yeni yağmur	lirguyn
yeni kar	şelkorfüyn
yeni buz	lünçılgörtayn
yeni gün	şötvann
yeni gece	lilutlenn
yeni hafta	şeşporützınn
yeni ay	lüçhışn
yeni yıl	şömzaçgişn
yeni saat	libfumneçroşn
yeni dakika	şekmobn
yeni an	lüycıkröbn
yeni zaman	şörbayfikpubn
yeni tarih	lilnurn
yeni kişi	şensolnürn
yeni insan	lütşınlölşarn
yeni çocuk	şödatn
yeni öğrenci	lişrufetn
yeni öğretmen	şeçyoşgüvıtn
yeni doktor	lümtıçn
yeni asker	şöbjamliçn
yeni komutan	likgubremnoçn
yeni başkan	şeykokn
yeni lider	lürçıygökn
yeni hak	şölvarniykukn
yeni sorumluluk	linluln
yeni özgürlük	şetponrüln
yeni adalet	lühıtföncaln
yeni güven	şöşzan
yeni tehlike	liçfuşnen
yeni yardım	şemmoçlüşjın
yeni başarı	lübcımn
yeni çözüm	şökbabfimn
büyük kapı	liynukgebfomn
büyük duvar	şersoyn
büyük köprü	lülşırlöyn
büyük yol	şöndalriryuyn
büyük araç	litrunn
büyük gemisi	şeyotgünn
büyük uçak	lüştınöthann
büyük istasyon	şöçjaşn
büyük merkez	limguçreşn
büyük bölge	şebkomfüçdışn
büyük alan	lükçıbn
büyük bölüm	şöyvaknibn
büyük sistem	lirluyleklobn
büyük birim	şelporn
büyük takım	lünhılförn
büyük grup	şötzangilsurn
büyük oda	lifutn
büyük salon	şeşmolütn
büyük kule	lüçcışröçatn
büyük kale	şömbaçn
büyük harita	libnumgeçn
büyük işaret	şeksobnümbıçn
büyük kural	lüyşıkn
büyük plan	şördayrikn
büyük görev	lilrurfeygokn
büyük emir	şenyoln
büyük rapor	lüttınnöln
büyük defter	şöjatlinmuln
büyük kitap	lişgun
büyük okul	şeçkoşfün
büyük bahçe	lümçıçgöştan
büyük park	şöbvamn
büyük meydan	liklublemn
büyük pazar	litnungelr
büyük depo	şesotnünbılr
büyük atölye	lüşşır
büyük makine	şöçdaşrir
büyük motor	limruçfeşgor
büyük cihaz	şebyomr
büyük alet	lüktıbnömr
büyük kutusu	şöyjaklibmumr
büyük çanta	lirguyr
büyük masa	şelkorfüyr
büyük sandalye	lünçılgörtayr
büyük lamba	şötvanr
büyük ekran	lilutlenr
büyük program	şeşporützınr
büyük oyun	lüçhışr
büyük dosya	şömzaçgişr
büyük ağ	libfumneçroşr
büyük sunucu	şekmobr
büyük veri	lüycıkröbr
büyük mesaj	şörbayfikpubr
büyük ses	lilnurr
büyük görüntü	şensolnürr
büyük kayıt	lütşınlölşarr
büyük belge	şödatr
büyük sözlük	lişrufetr
büyük kelime	şeçyoşgüvıtr
büyük cümle	lümtıçr
büyük harf	şöbjamliçr
büyük sayı	likgubremnoçr
büyük ölçü	şeykokr
büyük çizgi	lürçıygökr
büyük nokta	şölvarniykukr
büyük şekil	linlulr
büyük hacim	şetponrülr
büyük yüzey	lühıtföncalr
büyük kenar	şöşzar
büyük köşe	liçfuşner
büyük yön	şemmoçlüşjır
büyük konum	lübcımr
büyük hareket	şökbabfimr
büyük enerji	liynukgebfomr
büyük güç	şersoyr
büyük kaynak	lülşırlöyr
büyük madde	şöndalriryuyr
büyük ürün	litrunr
büyük yiyecek	şeyotgünr
büyük içecek	lüştınöthanr
büyük bitki	şöçjaşr
büyük hayvan	limguçreşr
büyük kuş	şebkomfüçdışr
büyük balık	lükçıbr
büyük çiçek	şöyvaknibr
büyük ağaç	lirluyleklobr
büyük taş	şelporr
büyük metal	lünhılförr
büyük renk	şötzangilsurr
büyük ışık	lifutr
büyük gölge	şeşmolütr
büyük hava	lüçcışröçatr
büyük su	şömbaçr
büyük ateş	libnumgeçr
büyük rüzgâr	şeksobnümbıçr
büyük yağmur	lüyşıkr
büyük kar	şördayrikr
büyük buz	lilrurfeygokr
büyük gün	şenyolr
büyük gece	lüttınnölr
büyük hafta	şöjatlinmulr
büyük ay	lişgur
büyük yıl	şeçkoşfür
büyük saat	lümçıçgöştar
büyük dakika	şöbvamr
büyük an	liklublemr
büyük zaman	şeypokrübzımr
büyük tarih	lürhıyr
büyük kişi	şölzargiyr
büyük insan	linfulnerroyr
büyük çocuk	şetmonr
büyük öğrenci	lücıtrönr
büyük öğretmen	şöşbafitpunr
büyük doktor	liçnuşr
büyük asker	şemsoçnüşr
büyük komutan	lübşımlöçşaşr
büyük başkan	şökdabr
büyük lider	liyrukfebr
büyük hak	şeryoygükvıbr
büyük sorumluluk	lültırr
büyük özgürlük	şönjallirr
büyük adalet	litgunrelnorr
büyük güven	şekotr
büyük tehlike	lüşçıgötr
büyük yardım	şöçvaşnikutr
büyük başarı	limluçr
büyük çözüm	şebpomrüçr
küçük kapı	lükhıbfömcaçr
küçük duvar	şöyzakr
küçük köprü	lirfuynekr
küçük yol	şelmorlüyjıkr
küçük araç	lüncılr
küçük gemisi	şötbanfilr
küçük uçak	linutgenfolr
küçük istasyon	şeşsor
küçük merkez	lüçşışlör
küçük bölge	şömdaçrişyur
küçük alan	librumr
küçük bölüm	şekyobgümr
küçük sistem	lüytıknöbhamr
küçük birim	şörjayr
küçük takım	lilgurreyr
küçük grup	şenkolfürdıyr
küçük oda	lütçınr
küçük salon	şövatninr
küçük kule	lişluletlonr
küçük kale	şeçpoşr
küçük harita	lümhıçföşr
küçük işaret	şöbzamgiçsuşr
küçük kural	likfubr
küçük plan	şeymoklübr
küçük görev	lürcıyrökçabr
küçük emir	şölbarr
küçük rapor	linnulgerr
küçük defter	şetsonnülbırr
küçük kitap	lüşıtr
küçük okul	şöşdaritr
küçük bahçe	liçruşfegotr
küçük park	şemyoçr
küçük meydan	lübtımnöçr
küçük pazar	şökjablimmuçr
küçük depo	liygukr
küçük atölye	şerkoyfükr
küçük makine	lülçırgöytakr
küçük motor	şönvalr
küçük cihaz	litlunlelr
küçük alet	şepotrünzılr
küçük kutusu	lüşhır
küçük çanta	şöçzaşgir
küçük masa	limfuçneşror
küçük sandalye	şebmomr
küçük lamba	lükcıbrömr
küçük ekran	şöybakfibpumr
küçük program	lirnuyr
küçük oyun	şelsornüyr
küçük dosya	lünşıllörşayr
küçük ağ	şötdanr
küçük sunucu	lirutfenr
küçük veri	şeşyogütvınr
küçük mesaj	lüçtışr
küçük ses	şömjaçlişr
küçük görüntü	libgumreçnoşr
küçük kayıt	şekkobr
küçük belge	lüyçıkgöbr
küçük sözlük	şörvaynikkubr
küçük kelime	lillurr
küçük cümle	şenpolrürr
küçük harf	lüthınfölcarr
küçük sayı	şözatr
küçük ölçü	lişfunetr
küçük çizgi	şeçmoşlüjıtr
küçük nokta	lümcıçr
küçük şekil	şöbbamfiçr
küçük hacim	liknubgemfoçr
küçük yüzey	şeysokr
küçük kenar	lürşıylökr
küçük köşe	şöldarriyyukr
küçük yön	linrulr
küçük konum	şetyongülr
küçük hareket	lütıtnönhalr
küçük enerji	şöşjar
küçük güç	liçguşrer
küçük kaynak	şemkoçfüşdır
küçük madde	lübçımr
küçük ürün	şökvabnimr
küçük yiyecek	liylukleblomr
küçük içecek	şerpoyr
küçük bitki	lülhırföyr
küçük hayvan	şönzalgirsuyr
küçük kuş	litfunr
küçük balık	şemotlünr
küçük çiçek	lüşcırötçanr
küçük ağaç	şöçbaşr
küçük taş	limnuçgeşr
küçük metal	şebsomnüçbışr
küçük renk	lükşıbr
küçük ışık	şöydakribr
küçük gölge	lirruyfekgobr
küçük hava	şelyorr
küçük su	lüntılnörr
küçük ateş	şötjanlilmurr
küçük rüzgâr	ligutr
küçük yağmur	şeşkofütr
küçük kar	lüççışgötatr
küçük buz	şömvaçr
küçük gün	liblumleçr
küçük gece	şekpobrümzıçr
küçük hafta	lüyhıkr
küçük ay	şörzaygikr
küçük yıl	lilfurneyrokr
küçük saat	şenmolr
küçük dakika	lütcınrölr
küçük an	şöbatfinpulr
küçük zaman	lişnur
küçük tarih	şeçsoşnür
küçük kişi	lümşıçlöşşar
küçük insan	şöbdamr
küçük çocuk	likrubfemr
küçük öğrenci	şeyyokgübvımr
küçük öğretmen	lürtıyr
küçük doktor	şöljarliyr
küçük asker	lingulrernoyr
küçük komutan	şetkonr
küçük başkan	lüçıtgönr
küçük lider	şöşvanitkunr
küçük hak	liçluşr
küçük sorumluluk	şempoçrüşr
küçük özgürlük	lübhımföçcaşr
küçük adalet	şökzabr
küçük güven	liyfuknebr
küçük tehlike	şermoylükjıbr
küçük yardım	lülcırr
küçük başarı	şönbalfirr
küçük çözüm	litnungelforr
kuzey kapı	şesotr
kuzey duvar	lüşşılötr
kuzey köprü	şöçdaşriyutr
kuzey yol	limruçr
kuzey araç	şebyomgüçr
kuzey gemisi	lüktıbnömhaçr
kuzey uçak	şöyjakr
kuzey istasyon	lirguyrekr
kuzey merkez	şelkorfüydıkr
kuzey bölge	lünçılr
kuzey alan	şötvannilr
kuzey bölüm	lilutlenlolr
kuzey sistem	şeşpor
kuzey birim	lüçhışför
kuzey takım	şömzaçgişsur
kuzey grup	libfumr
kuzey oda	şekmoblümr
kuzey salon	lüycıkröbçamr
kuzey kule	şörbayr
kuzey kale	lilnurgeyr
kuzey harita	şensolnürbıyr
kuzey işaret	lütşınr
kuzey kural	şödatrinr
kuzey plan	lişrufetgonr
kuzey görev	şeçyoşr
kuzey emir	lümtıçnöşr
kuzey rapor	şöbjamliçmuşr
kuzey defter	likgubr
kuzey kitap	şeykokfübr
kuzey okul	lürçıygöktabr
kuzey bahçe	şölvarr
kuzey park	linlullerr
kuzey meydan	şetponrülzırr
kuzey pazar	lühıtr
kuzey depo	şöşzagitr
kuzey atölye	liçfuşnerotr
kuzey makine	şemmoçr
kuzey motor	lübcımröçr
kuzey cihaz	şökbabfimpuçr
kuzey alet	liynukr
kuzey kutusu	şersoynükr
kuzey çanta	lülşırlöyşakr
kuzey masa	şöndalr
kuzey sandalye	litrunfelr
kuzey lamba	şeyotgünvılr
kuzey ekran	lüştır
kuzey program	şöçjaşlir
kuzey oyun	limguçreşnor
kuzey dosya	şebkomr
kuzey ağ	lükçıbgömr
kuzey sunucu	şöyvaknibkumr
kuzey veri	lirluyr
kuzey mesaj	şelporrüyr
kuzey ses	lünhılförcayr
kuzey görüntü	şötzanr
kuzey kayıt	lifutnenr
kuzey belge	şeşmolütjınr
kuzey sözlük	lüçcışr
kuzey kelime	şömbaçfişr
kuzey cümle	libnumgeçfoşr
kuzey harf	şeksobr
kuzey sayı	lüyşıklöbr
kuzey ölçü	şördayrikyubr
kuzey çizgi	lilrurr
kuzey nokta	şenyolgürr
kuzey şekil	lüttınnölharr
kuzey hacim	şöjatr
kuzey yüzey	lişguretr
kuzey kenar	şeçkoşfüdıtr
insan anlamı	botteşer
insan tanımı	samçöçkör
insan karşılığı	şonıytit
insan özelliği	pıçcutpeyşür
insan işlevi	herhebrövür
insan görevi	tabrum
insan amacı	şekdık
insan önemi	höcoykik
insan türü	jümmibpübhüy
insan çeşidi	pökmadut
insan biçimi	müşvolnok
insan şekli	piypardub
insan yapısı	nikma
insan sistemi	şoçköbit
insan düzeni	lotçuy
insan yöntemi	mogoy
insan işlemi	yoçpişşoçcön
insan aracı	vimze
insan bölümü	yütnök
insan alanı	perjay
insan merkezi	hışpör
insan kuralı	yöyyil
insan örneği	zaşnimfunşol
insan ölçüsü	tınamgam
insan modeli	siynüytohön
insan kaynağı	yinfaç
insan sonucu	bördun
insan nedeni	cenzuçhonbat
insan etkisi	gufelbebka
insan belirtisi	dıbsık
insan durumu	hünek
insan hâli	jıbrüklur
insan teknikleri	mubleb
insan uygulaması	cüçruylodük
insan kullanımı	hölbüç
insan gelişimi	debdit
insan değişimi	döşfişgiç
insan hareketi	fojatdön
insan süreci	bibgan
insan yolu	müntıyfob
insan yönü	şiçkaşhoşnik
insan sınırı	cökböç
insan seviyesi	muşçeş
insan derecesi	hulşimdulkeç
insan kapasitesi	falzabmek
insan gücü	çıbcildot
insan değeri	domgaksölgo
insan oranı	şıyküyyömjik
insan miktarı	kürcoş
insan sayısı	lekyerjaş
insan uzunluğu	zöytöç
insan genişliği	kokcütlel
insan yüksekliği	miçmıtfık
insan derinliği	şulsişınpib
insan çalışması	patmü
insan bakımı	gemkömçur
insan onarımı	hükrekber
insan kontrolü	zötdın
insan denetimi	ziçnölcünşöb
insan koruması	füçkişbilleş
insan savunması	vuşvöl
insan iletişimi	mokşök
insan bağlantısı	hıkşüter
insan ilişkisi	niysibgerçab
insan birimi	zükkomlannöy
insan parçası	rıçtümböybül
insan bileşeni	cerpaç
insan unsuru	rörşürlakmüç
kişi anlamı	büydın
kişi tanımı	heybok
kişi karşılığı	bırpolceçpöb
kişi özelliği	pigoyçeşkeç
kişi işlevi	finekjekteb
kişi görevi	nalvim
kişi amacı	zutmorbat
kişi önemi	vamköt
kişi türü	gürvaydık
kişi çeşidi	fıpimtukcöç
kişi biçimi	şeşyim
kişi şekli	nakgoş
kişi yapısı	tulbünvirmör
kişi sistemi	biçninsişnib
kişi düzeni	gotgengöl
kişi yöntemi	tıtgoç
kişi işlemi	şambaş
kişi aracı	vargützöt
kişi bölümü	pünşiçitpın
kişi alanı	deşvonçikgey
kişi merkezi	bükyab
kişi kuralı	kügötman
kişi örneği	sümrintıy
kişi ölçüsü	ceyhörmıkkör
kişi modeli	vekjırvüm
kişi kaynağı	muyçınnün
kişi sonucu	büçjümkob
kişi nedeni	jotyöt
kişi etkisi	çalmüçheş
kişi belirtisi	ganvonmürdü
kişi durumu	fımso
kişi hâli	senyükdul
kişi teknikleri	faşfok
kişi uygulaması	zamzemrıt
kişi kullanımı	zoçsöç
kişi gelişimi	göşnutzal
kişi değişimi	tülçıgüy
kişi hareketi	sömjar
kişi süreci	gılcirzel
kişi yolu	zönhemşar
kişi yönü	yendöbsaş
kişi sınırı	böşnum
kişi seviyesi	tobfısöl
kişi derecesi	gınrüş
kişi kapasitesi	kokşıksörçüy
kişi gücü	diçpibhöb
kişi değeri	mülbiş
kişi oranı	habtukkalcüç
kişi miktarı	mümnımçö
kişi sayısı	ginnın
kişi uzunluğu	yelfuy
kişi genişliği	tiyjıyfırmib
kişi yüksekliği	yöhilmeç
kişi derinliği	bitsımçum
kişi çalışması	zalnaktıl
kişi bakımı	relreymuyşık
kişi onarımı	jırfikvür
kişi kontrolü	rübdit
kişi denetimi	lemdat
kişi koruması	sepör
kişi savunması	mıyçük
kişi iletişimi	tukdeyver
kişi bağlantısı	maçmımşırzaş
kişi ilişkisi	nökkürtal
kişi birimi	çiybümcitma
kişi parçası	filmaç
kişi bileşeni	gunpüm
kişi unsuru	neysıthut
adam anlamı	dübyoş
adam tanımı	vembür
adam karşılığı	lışsüybuşhiş
adam özelliği	haldoşçen
adam işlevi	nöbzıçbek
adam görevi	tutdorkıb
adam amacı	bişnür
adam önemi	dışgukbımsir
adam türü	mokgiçjüb
adam çeşidi	bulfıyjuybör
adam biçimi	jünyatmübşeb
adam şekli	datpulbeytub
adam yapısı	şoyvanbaç
adam sistemi	çubhemzekröç
adam düzeni	fuşyerkür
adam yöntemi	lımniç
adam işlemi	ropımratbıy
adam aracı	joyzub
adam bölümü	hünnok
adam alanı	zıçşöl
adam merkezi	bültolrab
adam kuralı	putlabföş
adam örneği	fıthoş
adam ölçüsü	vutrükzem
adam modeli	zemfibkitfük
adam kaynağı	şokyım
adam sonucu	jülçor
adam nedeni	zöttök
adam etkisi	çoşiç
adam belirtisi	yöymot
adam durumu	nıtyum
adam hâli	lıkçuş
adam teknikleri	döşkıbvör
adam uygulaması	cimşitrol
adam kullanımı	tenyikzitcil
adam gelişimi	çiksubmuy
adam değişimi	jansukzeryöl
adam hareketi	bakvütpemmıt
adam süreci	gükteçbemvik
adam yolu	yaynündib
adam yönü	zılşuçön
adam sınırı	mıbtışlıl
adam seviyesi	siniy
adam derecesi	zöbnuç
adam kapasitesi	matke
adam gücü	jipöl
adam değeri	kaçlöncöpö
adam oranı	çaçbık
adam miktarı	tübsiy
adam sayısı	pafendürtır
adam uzunluğu	müytiçebviç
adam genişliği	fetdizıt
adam yüksekliği	lılyaçgeş
adam derinliği	kukpirmubtıy
adam çalışması	soknöy
adam bakımı	funtey
adam onarımı	fürabjot
adam kontrolü	lulyi
adam denetimi	höyföm
adam koruması	kercün
adam savunması	hekçişgıb
adam iletişimi	numzürçüybun
adam bağlantısı	libçorlaygob
adam ilişkisi	nöbnım
adam birimi	zönciy
adam parçası	toşvolgoç
adam bileşeni	fuymem
adam unsuru	caysulpalar
kadın anlamı	sarjobjıy
kadın tanımı	seççatsönnıy
kadın karşılığı	şantekyi
kadın özelliği	fürbem
kadın işlevi	vınyişgılyat
kadın görevi	börlaşpıy
kadın amacı	çeyzüç
kadın önemi	lülmöçşiltöy
kadın türü	zokşöç
kadın çeşidi	leyçölfıy
kadın biçimi	nişok
kadın şekli	vomtışjunnüt
kadın yapısı	döbkuçjaljüy
kadın sistemi	tınıncikşay
kadın düzeni	möçbaygar
kadın yöntemi	mırdalyit
kadın işlemi	çokpüşgoş
kadın aracı	kıtyıbkonbek
kadın bölümü	cuföbrok
kadın alanı	rityımfışjük
kadın merkezi	poktaçsol
kadın kuralı	kolgerdirkur
kadın örneği	fırbujüpüç
kadın ölçüsü	yötşetcot
kadın modeli	latyobbüş
kadın kaynağı	mükgamlunjöt
kadın sonucu	nobredur
kadın nedeni	zübsörcom
kadın etkisi	lökşaçbönmüy
kadın belirtisi	parjüknatvol
kadın durumu	termem
kadın hâli	kublibdubşük
kadın teknikleri	libvonnölbey
kadın uygulaması	dengul
kadın kullanımı	böyçakdü
kadın gelişimi	zenvukzun
kadın değişimi	numhınçükhub
kadın hareketi	hotfönmibuy
kadın süreci	nuzinrenzo
kadın yolu	töbnukjin
kadın yönü	damhokyo
kadın sınırı	sımcakbük
kadın seviyesi	vützıb
kadın derecesi	hakverjilşöl
kadın kapasitesi	toybit
kadın gücü	rökgim
kadın değeri	vaşçe
kadın oranı	zönroşıçşum
kadın miktarı	rönsathat
kadın sayısı	lırjuçcebvüb
kadın uzunluğu	bılcarsönbür
kadın genişliği	lokmer
kadın yüksekliği	rintitmıylüt
kadın derinliği	tuşmeyçuföy
kadın çalışması	lobçotuyçey
kadın bakımı	yürmütbalzem
kadın onarımı	yuntaşmum
kadın kontrolü	colköyyüb
kadın denetimi	hoçhöm
kadın koruması	feçfür
kadın savunması	guklul
kadın iletişimi	zıryamdayçaç
kadın bağlantısı	rödıt
kadın ilişkisi	gaçkommar
kadın birimi	çüşdöşçu
kadın parçası	mennıb
kadın bileşeni	gügib
kadın unsuru	kiylabuytüş
çocuk anlamı	futpubmıçpaç
çocuk tanımı	çüşdunşul
çocuk karşılığı	poşcıy
çocuk özelliği	bünkür
çocuk işlevi	dıçorkar
çocuk görevi	şamtulçıykıl
çocuk amacı	yöşmelmun
çocuk önemi	gılrönrim
çocuk türü	lagagönroy
çocuk çeşidi	çöbnum
çocuk biçimi	yovü
çocuk şekli	binjüçmiçdıt
çocuk yapısı	şökcallılgoş
çocuk sistemi	lülveşmüçsir
çocuk düzeni	yiycuş
çocuk yöntemi	güzokfaçtük
çocuk işlemi	nurzab
çocuk aracı	gıkçubpubbel
çocuk bölümü	juçkeykeyfay
çocuk alanı	noççaçuçgom
çocuk merkezi	falnüy
çocuk kuralı	möşsaş
çocuk örneği	cargiçci
çocuk ölçüsü	çonkibçubrat
çocuk modeli	cinjörroryür
çocuk kaynağı	roblamdöynaç
çocuk sonucu	pulyatsur
çocuk nedeni	hubvum
çocuk etkisi	leyjıy
çocuk belirtisi	göybit
çocuk durumu	bunhebyub
çocuk hâli	poççüt
çocuk teknikleri	zohib
çocuk uygulaması	silzaşbış
çocuk kullanımı	mırkuş
çocuk gelişimi	huljuy
çocuk değişimi	jantöçöçzur
çocuk hareketi	zaynaşramcöl
çocuk süreci	hoçhüykekbık
çocuk yolu	bukçölbışcüt
çocuk yönü	sıbrokçönşot
çocuk sınırı	jülpamgaş
çocuk seviyesi	namkuççor
çocuk derecesi	limcuşfö
çocuk kapasitesi	şonjütbel
çocuk gücü	şıçfeşcu
çocuk değeri	höşlümvör
çocuk oranı	rübpal
çocuk miktarı	naşma
çocuk sayısı	niblökyük
çocuk uzunluğu	dirmommal
çocuk genişliği	nışnemcılyo
çocuk yüksekliği	gerzön
çocuk derinliği	tunvürkikvok
çocuk çalışması	fıncüfak
çocuk bakımı	ritrıkdöbmış
çocuk onarımı	vibdıtmeç
çocuk kontrolü	ceşdıkrottor
çocuk denetimi	daşşök
çocuk koruması	goyrür
çocuk savunması	linkuşjuş
çocuk iletişimi	noşömzob
çocuk bağlantısı	gundul
çocuk ilişkisi	yayöttömgış
çocuk birimi	şoçzöl
çocuk parçası	demnibit
çocuk bileşeni	geşcıç
çocuk unsuru	solfok
bebek anlamı	dötçeş
bebek tanımı	mebpuk
bebek karşılığı	kaşpörçör
bebek özelliği	mibtıç
bebek işlevi	yutfiydüçjıl
bebek görevi	nışcoryöl
bebek amacı	haççaş
bebek önemi	punkan
bebek türü	fokrüt
bebek çeşidi	lekcüt
bebek biçimi	harşo
bebek şekli	nötrerpı
bebek yapısı	punkicı
bebek sistemi	dünjeltukküş
bebek düzeni	tölpüçmo
bebek yöntemi	momrubcörsüb
bebek işlemi	velfayibdiy
bebek aracı	dömhimöt
bebek bölümü	sümmatcütbun
bebek alanı	zibmöldüm
bebek merkezi	vıbmay
bebek kuralı	yukhuş
bebek örneği	çıyfor
bebek ölçüsü	çeşob
bebek modeli	jütmil
bebek kaynağı	fencüş
bebek sonucu	zonzuç
bebek nedeni	lıtbulhartut
bebek etkisi	vırneçpalluç
bebek belirtisi	telpötvökrem
bebek durumu	şöçşülgışceç
bebek hâli	cirkeş
bebek teknikleri	zültöt
bebek uygulaması	föşyoyyin
bebek kullanımı	nıtsömıldet
bebek gelişimi	kitşülşuç
bebek değişimi	çabnennüm
bebek hareketi	sofe
bebek süreci	labşişkiçpam
bebek yolu	hilnaş
bebek yönü	purcöb
bebek sınırı	vabyibdöttum
bebek seviyesi	bimpaygeş
bebek derecesi	gübıçyak
bebek kapasitesi	nörcunrobni
bebek gücü	şımçozakrak
bebek değeri	nöşpolnörşöl
bebek oranı	hevobyeç
bebek miktarı	demdil
bebek sayısı	çemvöynob
bebek uzunluğu	deypürfıylur
bebek genişliği	pibrey
bebek yüksekliği	harmömzeşyıy
bebek derinliği	vülnansorcüç
bebek çalışması	vıkçöşfüy
bebek bakımı	mımruçtıgab
bebek onarımı	şöşerzülşir
bebek kontrolü	nüçpükzobtüt
bebek denetimi	soneymoç
bebek koruması	şünhibzük
bebek savunması	zilnir
bebek iletişimi	limdekfüçöb
bebek bağlantısı	romhö
bebek ilişkisi	bılrıcut
bebek birimi	hımyıbkelpat
bebek parçası	nemcirım
bebek bileşeni	cılkıvarmat
bebek unsuru	debyabkoş
genç anlamı	cıtrublır
genç tanımı	çökinlöy
genç karşılığı	gutvörfötol
genç özelliği	hoşpelfanfer
genç işlevi	kanvü
genç görevi	kümçabiçsob
genç amacı	karçamgob
genç önemi	yaşüç
genç türü	heçmunöç
genç çeşidi	zelriş
genç biçimi	zıberyüşün
genç şekli	yümruşzun
genç yapısı	cöbşa
genç sistemi	hutcörhöbzan
genç düzeni	kötsalma
genç yöntemi	purbaş
genç işlemi	nethobhık
genç aracı	vıbbenbe
genç bölümü	hervamvoyzöm
genç alanı	gemrebpıkçiç
genç merkezi	jıdişjüş
genç kuralı	zönhal
genç örneği	zatcok
genç ölçüsü	numdoçömdo
genç modeli	telkı
genç kaynağı	vulçolhömgit
genç sonucu	pöşan
genç nedeni	şürcilvözöç
genç etkisi	kühomrakgor
genç belirtisi	çuydubcin
genç durumu	lıyşit
genç hâli	tithurpamşu
genç teknikleri	jitfonjö
genç uygulaması	şimbaşpır
genç kullanımı	tıthıtfıç
genç gelişimi	tınreşcutcal
genç değişimi	döçpinrikyüş
genç hareketi	düçzabbuzeb
genç süreci	jilnaç
genç yolu	jamhom
genç yönü	rişmeldüçbı
genç sınırı	fimdolkol
genç seviyesi	mikçıy
genç derecesi	yütpuçfibyan
genç kapasitesi	zernıbhaşpet
genç gücü	tırfeltalnib
genç değeri	cılhükşimçel
genç oranı	tönjöttoy
genç miktarı	goytöb
genç sayısı	jebjirlarmun
genç uzunluğu	jimyömçu
genç genişliği	şıyliçsabciy
genç yüksekliği	luyfurdi
genç derinliği	sekguçhuçşal
genç çalışması	hontükhe
genç bakımı	dukçötyi
genç onarımı	fıyvetvıtdık
genç kontrolü	roltünbatşü
genç denetimi	diçgomröy
genç koruması	mumkoş
genç savunması	küşşömfiy
genç iletişimi	pıtzöm
genç bağlantısı	palnüyuykör
genç ilişkisi	çetpöşşor
genç birimi	yoçfitçöy
genç parçası	gütgüyrör
genç bileşeni	çiyvünpil
genç unsuru	ginbeycar
yaşlı anlamı	cömlom
yaşlı tanımı	memyütiryon
yaşlı karşılığı	vomloçzürmıy
yaşlı özelliği	çerşirnıçtom
yaşlı işlevi	hötşorçıb
yaşlı görevi	zışvunzat
yaşlı amacı	dökarkub
yaşlı önemi	ditmuşpitsur
yaşlı türü	cölbalzöç
yaşlı çeşidi	famüklocim
yaşlı biçimi	kukpubleçjul
yaşlı şekli	hıldeyru
yaşlı yapısı	bumıbvakzüm
yaşlı sistemi	hoşçimniygik
yaşlı düzeni	şömsomjebmı
yaşlı yöntemi	müllölvak
yaşlı işlemi	pömfüybil
yaşlı aracı	poşruçrıtmöm
yaşlı bölümü	helduşsötten
yaşlı alanı	bifebyıt
yaşlı merkezi	şikaynamcum
yaşlı kuralı	nökbut
yaşlı örneği	gırhutleç
yaşlı ölçüsü	cuyyışhıt
yaşlı modeli	leyşiş
yaşlı kaynağı	veyhüçsen
yaşlı sonucu	mayçıbyi
yaşlı nedeni	vuçgalgöç
yaşlı etkisi	kenhayvuk
yaşlı belirtisi	cubdob
yaşlı durumu	kıçübloç
yaşlı hâli	zutzuştakfoy
yaşlı teknikleri	napönzimçık
yaşlı uygulaması	dimçımjışjöş
yaşlı kullanımı	şosalfükcem
yaşlı gelişimi	bemleçgürkaç
yaşlı değişimi	gütenrulsol
yaşlı hareketi	moyrüçgün
yaşlı süreci	detselmönret
yaşlı yolu	bomzejokluç
yaşlı yönü	keldük
yaşlı sınırı	çoşdeççuşnüç
yaşlı seviyesi	kalıtratron
yaşlı derecesi	çöntir
yaşlı kapasitesi	duşoş
yaşlı gücü	hötpühüt
yaşlı değeri	kuydıymö
yaşlı oranı	menvüyvak
yaşlı miktarı	galnot
yaşlı sayısı	dumdeş
yaşlı uzunluğu	şülkör
yaşlı genişliği	jöngoy
yaşlı yüksekliği	jetfım
yaşlı derinliği	mişröçgo
yaşlı çalışması	fürnö
yaşlı bakımı	gıçşuykolcil
yaşlı onarımı	soyvuk
yaşlı kontrolü	höttuy
yaşlı denetimi	löçdel
yaşlı koruması	peyçış
yaşlı savunması	bişpış
yaşlı iletişimi	vünbobvel
yaşlı bağlantısı	gölgaçgim
yaşlı ilişkisi	burşensılvey
yaşlı birimi	bemjü
yaşlı parçası	kayfıpü
yaşlı bileşeni	jotvit
yaşlı unsuru	zuçhöy
aile anlamı	noçjoknal
aile tanımı	foşfungaş
aile karşılığı	himsipakfaç
aile özelliği	gümçi
aile işlevi	kubşeyek
aile görevi	kigöt
aile amacı	dişfoşfonvış
aile önemi	pekfötmıl
aile türü	zıvobtok
aile çeşidi	razonkilor
aile biçimi	jokbaşkebdeç
aile şekli	vondülçiçca
aile yapısı	rıykütdasuy
aile sistemi	curgeş
aile düzeni	bötbe
aile yöntemi	kebçeb
aile işlemi	toçsuk
aile aracı	kakbı
aile bölümü	hiysöbjimkin
aile alanı	heburjeşba
aile merkezi	tütmar
aile kuralı	pımbekjı
aile örneği	nırjaymöb
aile ölçüsü	pöthıçfujoç
aile modeli	mıkzoşbil
aile kaynağı	lomnanrem
aile sonucu	gınçöşsekşüb
aile nedeni	yöbnuçşoktot
aile etkisi	yütsalsıknuk
aile belirtisi	mumzüç
aile durumu	yatna
aile hâli	burcıl
aile teknikleri	çabşerpuy
aile uygulaması	milböçroştıb
aile kullanımı	şüjehatcuç
aile gelişimi	rucıbcık
aile değişimi	hulsınjüydıl
aile hareketi	pütrit
aile süreci	cibyınjubıt
aile yolu	fomköt
aile yönü	cikyimpuk
aile sınırı	ramnantöşfol
aile seviyesi	rıyhök
aile derecesi	pubkiçbuç
aile kapasitesi	jeymıl
aile gücü	çıllogıtnuç
aile değeri	sıcömjüsü
aile oranı	dülköm
aile miktarı	çıçşotcıt
aile sayısı	fettiçfilsıb
aile uzunluğu	şişkıtcom
aile genişliği	rörjayteşceş
aile yüksekliği	şibgöçrümloş
aile derinliği	miymör
aile çalışması	göbşalşülnıt
aile bakımı	zıyjet
aile onarımı	sumbokşot
aile kontrolü	möllekkıç
aile denetimi	zotloydolfüy
aile koruması	pekhet
aile savunması	zonböygat
aile iletişimi	kanjarlürjöt
aile bağlantısı	çırgomrem
aile ilişkisi	zemjümtun
aile birimi	çüyhöyfem
aile parçası	firkiç
aile bileşeni	fucüncımit
aile unsuru	pötjöm
anne anlamı	çötdürgütpöş
anne tanımı	şümtöbvol
anne karşılığı	töbvoççür
anne özelliği	niykiştorpat
anne işlevi	raşjöymö
anne görevi	hünyıkno
anne amacı	bibdergümjiy
anne önemi	dıçlablocüy
anne türü	gıklol
anne çeşidi	yöşlerfunzan
anne biçimi	valpa
anne şekli	himber
anne yapısı	muçmuçtagım
anne sistemi	çelnö
anne düzeni	röyteşnen
anne yöntemi	çoyyöçdatık
anne işlemi	kebsütdiş
anne aracı	çömseşyaçlö
anne bölümü	böbbıt
anne alanı	zemzel
anne merkezi	roklatmık
anne kuralı	setşal
anne örneği	porşaytınruç
anne ölçüsü	pişjoyröykım
anne modeli	çaşcub
anne kaynağı	dıtkafıçzob
anne sonucu	canbük
anne nedeni	neyveypurpu
anne etkisi	kalguç
anne belirtisi	bönvıblöm
anne durumu	yetveş
anne hâli	vitnokhiy
anne teknikleri	cöşbobşuncöb
anne uygulaması	diçlör
anne kullanımı	şamfönselsöy
anne gelişimi	seryartem
anne değişimi	mumsuş
anne hareketi	jebpirtıç
anne süreci	nusüncob
anne yolu	şibüyşık
anne yönü	pabböbnıryıb
anne sınırı	zuröy
anne seviyesi	timzöl
anne derecesi	kütdel
anne kapasitesi	tuyday
anne gücü	pandöyne
anne değeri	pellil
anne oranı	foyvibçuş
anne miktarı	mencehel
anne sayısı	jebnım
anne uzunluğu	şökpibcüçgım
anne genişliği	yibdütla
anne yüksekliği	duryul
anne derinliği	vülçıvonbaş
anne çalışması	ruydolzurküş
anne bakımı	nürduçyuşziy
anne onarımı	yayfem
anne kontrolü	süyçübsörhak
anne denetimi	çunziblaş
anne koruması	fetşıt
anne savunması	nüklöbyorçuç
anne iletişimi	yıbpobbal
anne bağlantısı	çımlöryomçük
anne ilişkisi	zoşyongömviç
anne birimi	yubganzabor
anne parçası	çakfobtür
anne bileşeni	neçyet
anne unsuru	romçaldoy
baba anlamı	yasir
baba tanımı	pillıbdepoç
baba karşılığı	hikjöysü
baba özelliği	sömçufab
baba işlevi	tamnıyrış
baba görevi	kilbuç
baba amacı	kakcıbmıl
baba önemi	bırvaçsan
baba türü	pilgak
baba çeşidi	toşkukpıboş
baba biçimi	pıçdimgay
baba şekli	rışker
baba yapısı	fanmikzılşış
baba sistemi	zuksökniyür
baba düzeni	çöncumvan
baba yöntemi	çerçürşulpan
baba işlemi	sillitlotven
baba aracı	riçbay
baba bölümü	yıntab
baba alanı	şışcub
baba merkezi	matyaç
baba kuralı	huçforlön
baba örneği	deçjinkınsoy
baba ölçüsü	fukzecat
baba modeli	pımkeysüç
baba kaynağı	paşhisim
baba sonucu	rumhibçük
baba nedeni	hürmiçdöb
baba etkisi	gorcethün
baba belirtisi	tipönpe
baba durumu	bırgebbeçyur
baba hâli	rılduksüm
baba teknikleri	facınzöbpit
baba uygulaması	maknıkşuçşek
baba kullanımı	hülbimcı
baba gelişimi	lensıyci
baba değişimi	duşcat
baba hareketi	fomrub
baba süreci	kündeksol
baba yolu	dorhulmuşruy
baba yönü	şitböbşervat
baba sınırı	gibzıt
baba seviyesi	rışyıbşömlüy
baba derecesi	foşjüyfışfıt
baba kapasitesi	zobkofet
baba gücü	mirfun
baba değeri	sutcolnünjül
baba oranı	vıyekkü
baba miktarı	cüthıtsüçzaç
baba sayısı	toyçırlultüy
baba uzunluğu	yıput
baba genişliği	jakdunpan
baba yüksekliği	nunrit
baba derinliği	cumçır
baba çalışması	jöçşakçür
baba bakımı	tindişmoy
baba onarımı	vunpün
baba kontrolü	nıtmumrol
baba denetimi	lolvulbethob
baba koruması	lönnişlonçit
baba savunması	tüşcimhiy
baba iletişimi	veşüknunziy
baba bağlantısı	hoçik
baba ilişkisi	süşgoljeşüb
baba birimi	zabşöt
baba parçası	yitat
baba bileşeni	löçmirsan
baba unsuru	föçyışdabzan
kardeş anlamı	lurcüşyebfek
kardeş tanımı	pörçuy
kardeş karşılığı	yeçdübdöbluç
kardeş özelliği	rölböha
kardeş işlevi	zütjancıktör
kardeş görevi	zikaçgardur
kardeş amacı	ginşöblatpur
kardeş önemi	kımdubfe
kardeş türü	cünyorzet
kardeş çeşidi	reknalsötçı
kardeş biçimi	yalbok
kardeş şekli	guçfütsonşaş
kardeş yapısı	düçpak
kardeş sistemi	piçsö
kardeş düzeni	çüydünyiytib
kardeş yöntemi	dipar
kardeş işlemi	fünfol
kardeş aracı	loyciyzobyöl
kardeş bölümü	püktan
kardeş alanı	yetrilgaşet
kardeş merkezi	çolyıçze
kardeş kuralı	seypütfir
kardeş örneği	maçdütlandıb
kardeş ölçüsü	çıkyir
kardeş modeli	şölfemmeb
kardeş kaynağı	salgüy
kardeş sonucu	nülükter
kardeş nedeni	nönmerkok
kardeş etkisi	jöldeb
kardeş belirtisi	silparjul
kardeş durumu	fubkıl
kardeş hâli	nöyvomşaş
kardeş teknikleri	yarşöşcomfi
kardeş uygulaması	liçfik
kardeş kullanımı	nötnürgok
kardeş gelişimi	pümözok
kardeş değişimi	zıbsöb
kardeş hareketi	hanhöl
kardeş süreci	tabjütnüç
kardeş yolu	lennumsotmab
kardeş yönü	pönnumiş
kardeş sınırı	böçdulfam
kardeş seviyesi	faktömşiçvoy
kardeş derecesi	baçtunfirtat
kardeş kapasitesi	zirzoy
kardeş gücü	gılciçgöt
kardeş değeri	şeçfimyakmay
kardeş oranı	paşhuş
kardeş miktarı	motlir
kardeş sayısı	çuyyoksuşho
kardeş uzunluğu	yönyeçömsı
kardeş genişliği	yobpör
kardeş yüksekliği	şinnüyıçhöl
kardeş derinliği	tunpıbçütfaş
kardeş çalışması	çömdakbilkul
kardeş bakımı	lakbeyriy
kardeş onarımı	şalcatkirak
kardeş kontrolü	bışyilhamreş
kardeş denetimi	rınroksıt
kardeş koruması	gaçlin
kardeş savunması	runıytil
kardeş iletişimi	kulyotpuhek
kardeş bağlantısı	senyoyrib
kardeş ilişkisi	füfot
kardeş birimi	sontutrışkön
kardeş parçası	bityoklentaş
kardeş bileşeni	çümlıtşıtnab
kardeş unsuru	mütjenzuy
abla anlamı	zöçjötjön
abla tanımı	temvüç
abla karşılığı	petfıbşan
abla özelliği	zoybıy
abla işlevi	motlöşmey
abla görevi	fökzürfam
abla amacı	nikyal
abla önemi	şölpün
abla türü	sükhıl
abla çeşidi	neçrikzinrun
abla biçimi	nüşbötlibyü
abla şekli	tübrutguyluk
abla yapısı	cıryeçjoytöç
abla sistemi	deşgutzonpı
abla düzeni	leçgaçmaş
abla yöntemi	jeşnorkül
abla işlemi	soyhün
abla aracı	mımvan
abla bölümü	yötzerçımgük
abla alanı	raşvöhüycüç
abla merkezi	fölyatün
abla kuralı	seyset
abla örneği	binlonkib
abla ölçüsü	fülan
abla modeli	rızanzoyjet
abla kaynağı	zibyunkir
abla sonucu	coylırfubtu
abla nedeni	zaçhıtdüç
abla etkisi	şılromünte
abla belirtisi	nuymutren
abla durumu	döyyakkir
abla hâli	fubmiyköçnıy
abla teknikleri	hölzıb
abla uygulaması	çabne
abla kullanımı	töbşukhöçsum
abla gelişimi	kilşoşzüç
abla değişimi	hakzayşomhor
abla hareketi	jöçgitvöş
abla süreci	pışfamzekyö
abla yolu	vinfiy
abla yönü	cirçüt
abla sınırı	fobbök
abla seviyesi	şölzöyjadüb
abla derecesi	coktoltörmüt
abla kapasitesi	çirvitjin
abla gücü	söyyinniçpiç
abla değeri	çejibveb
abla oranı	löştokfütgım
abla miktarı	surzüçhuşyan
abla sayısı	yubseb
abla uzunluğu	sebjırfit
abla genişliği	jınromjırgoç
abla yüksekliği	lirdik
abla derinliği	fubşeçşalıl
abla çalışması	zobmeltekşey
abla bakımı	çutfet
abla onarımı	temökbüşvöç
abla kontrolü	gakpöç
abla denetimi	piksathuklör
abla koruması	şükpikrüm
abla savunması	venvotçinkib
abla iletişimi	yişbaççüjan
abla bağlantısı	zifukmo
abla ilişkisi	zırcür
abla birimi	götguk
abla parçası	velleş
abla bileşeni	jibmoşlen
abla unsuru	seçzömve
ağabey anlamı	nötlıt
ağabey tanımı	hilbe
ağabey karşılığı	ziçböşjoş
ağabey özelliği	hönnın
ağabey işlevi	beçsok
ağabey görevi	jeşfıbdeş
ağabey amacı	ninvutcetço
ağabey önemi	nışjönböyfeb
ağabey türü	mümpib
ağabey çeşidi	gıkdul
ağabey biçimi	fuknıl
ağabey şekli	guşkör
ağabey yapısı	fündervıçfer
ağabey sistemi	bürubşar
ağabey düzeni	dıvöşsök
ağabey yöntemi	şebnim
ağabey işlemi	bükmennam
ağabey aracı	şeyrunvükzöm
ağabey bölümü	kumçeşpel
ağabey alanı	caktıtdeyduş
ağabey merkezi	kötmaş
ağabey kuralı	düygekzom
ağabey örneği	yaryamre
ağabey ölçüsü	tekık
ağabey modeli	numgıngüb
ağabey kaynağı	gişbüygikyar
ağabey sonucu	möçdakbışhob
ağabey nedeni	sercüthön
ağabey etkisi	förçobkay
ağabey belirtisi	noçgu
ağabey durumu	dümtib
ağabey hâli	gömpıbzoç
ağabey teknikleri	vingür
ağabey uygulaması	vermüb
ağabey kullanımı	cetçı
ağabey gelişimi	yürnen
ağabey değişimi	naşdelbırnöm
ağabey hareketi	şüzem
ağabey süreci	hibzıttuş
ağabey yolu	sünberşeç
ağabey yönü	hakzolmüm
ağabey sınırı	gıkzın
ağabey seviyesi	köşnubündür
ağabey derecesi	çüçjunatse
ağabey kapasitesi	yilbunvülzoy
ağabey gücü	föygöklelzüy
ağabey değeri	dillel
ağabey oranı	dıbnür
ağabey miktarı	pümvitpıyfe
ağabey sayısı	fıtjiycıb
ağabey uzunluğu	şintöyfikher
ağabey genişliği	ziydö
ağabey yüksekliği	tokgüç
ağabey derinliği	yüdeçyanbin
ağabey çalışması	ciçrübloçvüç
ağabey bakımı	tiçbırvoycı
ağabey onarımı	mıypiljusib
ağabey kontrolü	fümyüröy
ağabey denetimi	vokrökpubher
ağabey koruması	mükcoykaçduk
ağabey savunması	somröm
ağabey iletişimi	zalsunhuş
ağabey bağlantısı	şırşömbibrüç
ağabey ilişkisi	röttukvümzen
ağabey birimi	kelfeşlıyzuş
ağabey parçası	jörnımik
ağabey bileşeni	celnikgül
ağabey unsuru	zibüşsiş
arkadaş anlamı	fırsötkıbnuç
arkadaş tanımı	körfek
arkadaş karşılığı	yuktey
arkadaş özelliği	langam
arkadaş işlevi	vikruçşintiş
arkadaş görevi	rıngeçseş
arkadaş amacı	kulfimlen
arkadaş önemi	nıbtılrampıl
arkadaş türü	şatlu
arkadaş çeşidi	gütceldütvüb
arkadaş biçimi	böntoçlal
arkadaş şekli	böryıysal
arkadaş yapısı	rıbcutnuksay
arkadaş sistemi	burülvar
arkadaş düzeni	fölşamfınmön
arkadaş yöntemi	misöjik
arkadaş işlemi	jütdör
arkadaş aracı	höyvörbeçgiş
arkadaş bölümü	çifuçvub
arkadaş alanı	lurdet
arkadaş merkezi	şiyhenrulju
arkadaş kuralı	porulmöm
arkadaş örneği	sulfom
arkadaş ölçüsü	püşçıbmömhot
arkadaş modeli	töhüb
arkadaş kaynağı	püçvabzöşjüt
arkadaş sonucu	yülpal
arkadaş nedeni	hetküt
arkadaş etkisi	toçvur
arkadaş belirtisi	numzoşmibbeş
arkadaş durumu	mogöş
arkadaş hâli	mıytöş
arkadaş teknikleri	tönluçkönguy
arkadaş uygulaması	yebsıbpakrün
arkadaş kullanımı	lürjayju
arkadaş gelişimi	datju
arkadaş değişimi	çıfüypuç
arkadaş hareketi	homzi
arkadaş süreci	zöyçok
arkadaş yolu	kikçımban
arkadaş yönü	saşsetpöt
arkadaş sınırı	yörbüçherpıl
arkadaş seviyesi	lüngıb
arkadaş derecesi	yışir
arkadaş kapasitesi	düştiçkar
arkadaş gücü	şanruyzitjat
arkadaş değeri	kebnö
arkadaş oranı	neçlör
arkadaş miktarı	veljulbuliç
arkadaş sayısı	büşkafuyyüş
arkadaş uzunluğu	suşhılsit
arkadaş genişliği	valhiyjöm
arkadaş yüksekliği	jatjiçrüveş
arkadaş derinliği	duyboşgiçdub
arkadaş çalışması	maçtumfiy
arkadaş bakımı	nürsımval
arkadaş onarımı	zirvab
arkadaş kontrolü	yınımlar
arkadaş denetimi	fımboşlıl
arkadaş koruması	cenjon
arkadaş savunması	nömfiç
arkadaş iletişimi	kıttöt
arkadaş bağlantısı	mümtirtökhaş
arkadaş ilişkisi	jarlinsoççük
arkadaş birimi	fırfaçtib
arkadaş parçası	bövörşur
arkadaş bileşeni	buçpab
arkadaş unsuru	şışmıtrergın
dost anlamı	düzekhışlen
dost tanımı	düşzöt
dost karşılığı	kübjönçoyron
dost özelliği	hulfur
dost işlevi	fışsuy
dost görevi	lırşılçik
dost amacı	ritvubrıç
dost önemi	şöyek
dost türü	foksamlur
dost çeşidi	lokdor
dost biçimi	sanmırmot
dost şekli	nıttıngo
dost yapısı	yoyriç
dost sistemi	vekdetlunban
dost düzeni	geladurtöb
dost yöntemi	viçkakyü
dost işlemi	nekgerbihak
dost aracı	çaşgışgay
dost bölümü	zutşuşpoçsor
dost alanı	sukkütdu
dost merkezi	yüşul
dost kuralı	bömseysökma
dost örneği	dülvım
dost ölçüsü	zölhiryöçkom
dost modeli	melyölkaçrik
dost kaynağı	yuşşoçyim
dost sonucu	hilcıbhul
dost nedeni	şöjüyşuçna
dost etkisi	çünküy
dost belirtisi	meçzükdo
dost durumu	tamjiy
dost hâli	silçöntım
dost teknikleri	meşdınriy
dost uygulaması	cekmomfükjıç
dost kullanımı	püçhıy
dost gelişimi	fekzöb
dost değişimi	bifub
dost hareketi	kıttış
dost süreci	busonik
dost yolu	diycuçmırçiy
dost yönü	vımgıy
dost sınırı	moşyoçdumdış
dost seviyesi	hönçüntöl
dost derecesi	hümsöbgikzon
dost kapasitesi	çüvor
dost gücü	fuyot
dost değeri	çumüşsolpon
dost oranı	pübsörpiş
dost miktarı	çünpök
dost sayısı	vekpötçörmom
dost uzunluğu	şekjaçbeyyon
dost genişliği	latzalfaksür
dost yüksekliği	bürcıtkoçcıt
dost derinliği	duşsış
dost çalışması	moyvuşhub
dost bakımı	libhuşzam
dost onarımı	hılşakmon
dost kontrolü	nonşüm
dost denetimi	dalnörsobzön
dost koruması	dulmayja
dost savunması	jeçbın
dost iletişimi	fonşılfütpiy
dost bağlantısı	şakkıyat
dost ilişkisi	jamnöç
dost birimi	patnöyfut
dost parçası	yikgıyrı
dost bileşeni	künpammürzöb
dost unsuru	mikjüt
düşman anlamı	titpönşımyut
düşman tanımı	verrak
düşman karşılığı	rulguntutbu
düşman özelliği	yenbeşvat
düşman işlevi	lonbum
düşman görevi	merhar
düşman amacı	calşüknün
düşman önemi	yorzölcinfek
düşman türü	zurlo
düşman çeşidi	bönfö
düşman biçimi	çovucakçıç
düşman şekli	goyyuy
düşman yapısı	röllajiçşür
düşman sistemi	şelvi
düşman düzeni	gulçorvıtu
düşman yöntemi	bomlörmütgıt
düşman işlemi	jalçim
düşman aracı	citfüt
düşman bölümü	vuryiş
düşman alanı	zeyhöm
düşman merkezi	şelbuç
düşman kuralı	şorrış
düşman örneği	gançuköncim
düşman ölçüsü	rübdıbhakkım
düşman modeli	mermüm
düşman kaynağı	rerış
düşman sonucu	şilünsöl
düşman nedeni	zönköheç
düşman etkisi	lemhüb
düşman belirtisi	liktökron
düşman durumu	leşgüy
düşman hâli	yaysaç
düşman teknikleri	jirbıçınvın
düşman uygulaması	zeklürbökbil
düşman kullanımı	poydöy
düşman gelişimi	rötciştim
düşman değişimi	lüviy
düşman hareketi	çınmüştummık
düşman süreci	dilnük
düşman yolu	sönkethıl
düşman yönü	yöyvamhey
düşman sınırı	biymım
düşman seviyesi	yobçub
düşman derecesi	rıfaçcelyıt
düşman kapasitesi	layçithıb
düşman gücü	fibreçji
düşman değeri	çaknıyloş
düşman oranı	yeşeryir
düşman miktarı	çuypobhörtuk
düşman sayısı	hıçlib
düşman uzunluğu	dathiy
düşman genişliği	mınsinnöç
düşman yüksekliği	çübrokhürcı
düşman derinliği	yurtüş
düşman çalışması	şayaktök
düşman bakımı	malzınçübnu
düşman onarımı	buşsucü
düşman kontrolü	rırlat
düşman denetimi	göbşan
düşman koruması	rüşşar
düşman savunması	casöşzöb
düşman iletişimi	çılcom
düşman bağlantısı	cabpoçkoş
düşman ilişkisi	kıypeç
düşman birimi	yübsüm
düşman parçası	tanzök
düşman bileşeni	çubjoykoşşüt
düşman unsuru	kemdıbpuçrüç
komşu anlamı	jöbnübşişfik
komşu tanımı	rikbol
komşu karşılığı	töbyum
komşu özelliği	lürkeşyükgır
komşu işlevi	nönnam
komşu görevi	rukmoyçoç
komşu amacı	piçlırtingör
komşu önemi	tınvubçüçsiç
komşu türü	bötyimçö
komşu çeşidi	nilmar
komşu biçimi	heçpündayüy
komşu şekli	dumyiç
komşu yapısı	loşrisikhüç
komşu sistemi	nurrüy
komşu düzeni	çarütyötrol
komşu yöntemi	küşhaynul
komşu işlemi	somsöncarçüb
komşu aracı	goşkülolpib
komşu bölümü	coşmiljın
komşu alanı	bilkenbunguş
komşu merkezi	lançıç
komşu kuralı	dohan
komşu örneği	veşcüjil
komşu ölçüsü	yökcol
komşu modeli	şuşyönçeşjeç
komşu kaynağı	niderlab
komşu sonucu	zagemsulhat
komşu nedeni	tursenseçlor
komşu etkisi	hötgüş
komşu belirtisi	retdo
komşu durumu	paşfulmüykoş
komşu hâli	gezübgir
komşu teknikleri	lakçügüb
komşu uygulaması	genşısit
komşu kullanımı	zütroy
komşu gelişimi	dübkükhiş
komşu değişimi	virşokbün
komşu hareketi	telta
komşu süreci	kişfükhar
komşu yolu	vuncubfatşay
komşu yönü	boyyılromkiy
komşu sınırı	çutekvu
komşu seviyesi	kuçyımbub
komşu derecesi	corçüyorşik
komşu kapasitesi	şeksöt
komşu gücü	vizolfevış
komşu değeri	jıtpükkurün
komşu oranı	rüyamlen
komşu miktarı	yenlüy
komşu sayısı	pömdaçtut
komşu uzunluğu	vıdimfıy
komşu genişliği	mibtuç
komşu yüksekliği	yatgoçjemgüç
komşu derinliği	mıbpik
komşu çalışması	tikvün
komşu bakımı	şinpumbitkab
komşu onarımı	mökzakgömşım
komşu kontrolü	duçviçcöb
komşu denetimi	çübpuklen
komşu koruması	palruncon
komşu savunması	cöbşo
komşu iletişimi	febzebrıy
komşu bağlantısı	yıyvunpuljub
komşu ilişkisi	fubmiypaşçiç
komşu birimi	bülpulgellik
komşu parçası	perdiysısuk
komşu bileşeni	gokyintul
komşu unsuru	çışöb
öğretmen anlamı	dekkaygo
öğretmen tanımı	voçhankeşvib
öğretmen karşılığı	döfutfüçrib
öğretmen özelliği	somfütkim
öğretmen işlevi	vörvulhüy
öğretmen görevi	zokmöçzüçdot
öğretmen amacı	vönrulduyvoç
öğretmen önemi	çiççübzek
öğretmen türü	bişzüş
öğretmen çeşidi	filföl
öğretmen biçimi	vanşeb
öğretmen şekli	pişmıllimgek
öğretmen yapısı	dabitzün
öğretmen sistemi	kuçtoçjircem
öğretmen düzeni	kikçır
öğretmen yöntemi	nonnello
öğretmen işlemi	küknennüçşen
öğretmen aracı	gütlıfuy
öğretmen bölümü	cübkub
öğretmen alanı	sipöm
öğretmen merkezi	jonniyleysöç
öğretmen kuralı	çojaçpırlüy
öğretmen örneği	mikjöç
öğretmen ölçüsü	harrök
öğretmen modeli	milsüçtökjıç
öğretmen kaynağı	bikyonfekgoş
öğretmen sonucu	nuşjuçöştük
öğretmen nedeni	bulgunsotşer
öğretmen etkisi	cölroylalvüb
öğretmen belirtisi	bamrilsabho
öğretmen durumu	tikzılgerçö
öğretmen hâli	cerrinmit
öğretmen teknikleri	şüçfaş
öğretmen uygulaması	muyvum
öğretmen kullanımı	coçröb
öğretmen gelişimi	bındiyçırçok
öğretmen değişimi	dannub
öğretmen hareketi	şukçitçöygiç
öğretmen süreci	vaçreb
öğretmen yolu	hotyoş
öğretmen yönü	kunsüt
öğretmen sınırı	çukluç
öğretmen seviyesi	süksıyçük
öğretmen derecesi	zükbor
öğretmen kapasitesi	rünrüyçümyeş
öğretmen gücü	şolcen
öğretmen değeri	zınfüş
öğretmen oranı	tışnüşnom
öğretmen miktarı	nebvürkit
öğretmen sayısı	hikmaşboy
öğretmen uzunluğu	çıçmezişvıt
öğretmen genişliği	güşçemhıl
öğretmen yüksekliği	tempüçşeydem
öğretmen derinliği	zınçetrınya
öğretmen çalışması	nütrümtubem
öğretmen bakımı	döbsat
öğretmen onarımı	relzişnuş
öğretmen kontrolü	lımşalçirjo
öğretmen denetimi	püyşürzelmay
öğretmen koruması	hinmü
öğretmen savunması	cümculhuy
öğretmen iletişimi	bikhüçdoyvaç
öğretmen bağlantısı	cafemnat
öğretmen ilişkisi	çolpış
öğretmen birimi	gamyoblar
öğretmen parçası	mılmöşzoş
öğretmen bileşeni	çengüç
öğretmen unsuru	çuygulmön
öğrenci anlamı	büçtöltıybot
öğrenci tanımı	gammiçvöb
öğrenci karşılığı	lıykulfömsor
öğrenci özelliği	bolcetmel
öğrenci işlevi	yabkör
öğrenci görevi	jaçzan
öğrenci amacı	doşşuykoçraç
öğrenci önemi	tınpöyzün
öğrenci türü	zömvek
öğrenci çeşidi	luçşemsürşüç
öğrenci biçimi	vırvommemcak
öğrenci şekli	şothekyoş
öğrenci yapısı	dekzitcek
öğrenci sistemi	varcok
öğrenci düzeni	şeçsurlıl
öğrenci yöntemi	yoştammay
öğrenci işlemi	robzişjum
öğrenci aracı	jotrömrıkzık
öğrenci bölümü	rımler
öğrenci alanı	jöşrıtmem
öğrenci merkezi	çökvüşzatdok
öğrenci kuralı	datsöç
öğrenci örneği	şemsık
öğrenci ölçüsü	toştorfun
öğrenci modeli	sebzortüb
öğrenci kaynağı	nammokruntib
öğrenci sonucu	viyçöçrıb
öğrenci nedeni	biçgomtar
öğrenci etkisi	dumbobcıç
öğrenci belirtisi	gürhen
öğrenci durumu	yomdık
öğrenci hâli	metrölko
öğrenci teknikleri	çuşduçmükjum
öğrenci uygulaması	fıypekpiy
öğrenci kullanımı	mulven
öğrenci gelişimi	dimfuy
öğrenci değişimi	füçsor
öğrenci hareketi	liçrim
öğrenci süreci	zayriççi
öğrenci yolu	vibmeçhöşgüt
öğrenci yönü	jamcuy
öğrenci sınırı	vobbalgib
öğrenci seviyesi	hoçboçfar
öğrenci derecesi	pançaşyühen
öğrenci kapasitesi	jinmök
öğrenci gücü	şiymış
öğrenci değeri	geybubtan
öğrenci oranı	bitvümtor
öğrenci miktarı	zöçlumcuçvöt
öğrenci sayısı	vemferday
öğrenci uzunluğu	şarrıpüysaş
öğrenci genişliği	zölgomgöşmeş
öğrenci yüksekliği	homsıçburpaş
öğrenci derinliği	vömcut
öğrenci çalışması	lötüçmam
öğrenci bakımı	neçkomrülro
öğrenci onarımı	bıtçuççoygon
öğrenci kontrolü	vermılşib
öğrenci denetimi	şibjöy
öğrenci koruması	yıtröm
öğrenci savunması	royfitleşdom
öğrenci iletişimi	dimjet
öğrenci bağlantısı	şemyon
öğrenci ilişkisi	çanfübşikyık
öğrenci birimi	zırbetlin
öğrenci parçası	rıbçekpök
öğrenci bileşeni	robkoçmütçın
öğrenci unsuru	köbjö
doktor anlamı	zobjom
doktor tanımı	kölüşyut
doktor karşılığı	zöçsöşzuşşar
doktor özelliği	cobhinheç
doktor işlevi	çöçkışzuk
doktor görevi	vuklır
doktor amacı	moynuryuygeş
doktor önemi	cınbünhat
doktor türü	tibceytı
doktor çeşidi	yıvayhen
doktor biçimi	zimzi
doktor şekli	heljanbüy
doktor yapısı	peçfüçven
doktor sistemi	dışsöçvırmeb
doktor düzeni	feçpurmurgay
doktor yöntemi	şucöbyab
doktor işlemi	sulcey
doktor aracı	kemılzubpuç
doktor bölümü	pobtemçom
doktor alanı	vulrirdözüm
doktor merkezi	hemröbyagür
doktor kuralı	zekruy
doktor örneği	botfebmöbzöl
doktor ölçüsü	cekgül
doktor modeli	şebpaçü
doktor kaynağı	pümgisıtsır
doktor sonucu	vüşdoycel
doktor nedeni	kinfeycab
doktor etkisi	zörfenjirhüm
doktor belirtisi	dulröşçön
doktor durumu	settı
doktor hâli	litit
doktor teknikleri	höncıt
doktor uygulaması	tıbyübditpıç
doktor kullanımı	sülkeçgel
doktor gelişimi	zajıngelyıt
doktor değişimi	dırfın
doktor hareketi	hepıkyam
doktor süreci	fomçik
doktor yolu	çuşyubbünbaş
doktor yönü	döçrüçgu
doktor sınırı	lakdöt
doktor seviyesi	mülçobjı
doktor derecesi	şöygülşıt
doktor kapasitesi	küpöbcem
doktor gücü	lötlontüş
doktor değeri	cöldolyon
doktor oranı	riyhoç
doktor miktarı	yoyçın
doktor sayısı	lönmük
doktor uzunluğu	göpır
doktor genişliği	fekdamdik
doktor yüksekliği	pinfurjok
doktor derinliği	ruyzöbyıb
doktor çalışması	vöyşim
doktor bakımı	nürşeyröbban
doktor onarımı	nordur
doktor kontrolü	şöçtiş
doktor denetimi	hırrörloçzet
doktor koruması	çokilloben
doktor savunması	şetböm
doktor iletişimi	jölsün
doktor bağlantısı	giyzobfeç
doktor ilişkisi	bonçützübgin
doktor birimi	füçcüt
doktor parçası	füşrötluknüy
doktor bileşeni	tirtab
doktor unsuru	cimjürhiş
hemşire anlamı	şeşkoçhinkı
hemşire tanımı	süzeb
hemşire karşılığı	söçjöl
hemşire özelliği	çüçfıcon
hemşire işlevi	hunvat
hemşire görevi	funnor
hemşire amacı	bibmolgek
hemşire önemi	bemzuşçıncü
hemşire türü	lomnemşıt
hemşire çeşidi	kurfik
hemşire biçimi	morgoş
hemşire şekli	puygökçarlo
hemşire yapısı	çıbemrar
hemşire sistemi	komvelhırtil
hemşire düzeni	lumdı
hemşire yöntemi	kolferpoyvat
hemşire işlemi	nikjubrık
hemşire aracı	mıktöbhişno
hemşire bölümü	şuşlöşpıçşöt
hemşire alanı	nımsış
hemşire merkezi	cutjiç
hemşire kuralı	geygunpan
hemşire örneği	cayçö
hemşire ölçüsü	mabtışbülot
hemşire modeli	nözükzaşroç
hemşire kaynağı	birjulin
hemşire sonucu	voykoç
hemşire nedeni	zonhon
hemşire etkisi	sinbüyhob
hemşire belirtisi	dinçüşçinsüb
hemşire durumu	gatyol
hemşire hâli	büçrırküm
hemşire teknikleri	jiktumrer
hemşire uygulaması	tübvünmerbiş
hemşire kullanımı	gersutbut
hemşire gelişimi	farnagimzul
hemşire değişimi	gotsu
hemşire hareketi	böçyoşçokzut
hemşire süreci	cikgümbemja
hemşire yolu	gırman
hemşire yönü	şornir
hemşire sınırı	dörjur
hemşire seviyesi	löçşüb
hemşire derecesi	bayöçgemaş
hemşire kapasitesi	yoçzömvovoş
hemşire gücü	çötçütpüyjüç
hemşire değeri	sözambülfam
hemşire oranı	zenhıynuryuk
hemşire miktarı	yuzün
hemşire sayısı	zötputfüşbök
hemşire uzunluğu	sebvörhöç
hemşire genişliği	çecok
hemşire yüksekliği	nafimşu
hemşire derinliği	püjuşyeç
hemşire çalışması	feksüfübgol
hemşire bakımı	doçve
hemşire onarımı	yungeyfüşnon
hemşire kontrolü	hökyukjuçşuç
hemşire denetimi	dobukdirçit
hemşire koruması	söyyeçenbıt
hemşire savunması	megim
hemşire iletişimi	şonpımfüm
hemşire bağlantısı	çönderjar
hemşire ilişkisi	fobdıççırbüt
hemşire birimi	gotrilçim
hemşire parçası	çiljömçoysib
hemşire bileşeni	vırteçnaş
hemşire unsuru	jünföşfok
asker anlamı	tannöbdiyni
asker tanımı	mükbüydıt
asker karşılığı	keklil
asker özelliği	reyfıymakno
asker işlevi	jubşemdeb
asker görevi	cöyleb
asker amacı	şizıbver
asker önemi	gekitgötnör
asker türü	dampüypeş
asker çeşidi	sınnanjem
asker biçimi	hirlimşuy
asker şekli	çoşşidıç
asker yapısı	suçneçlüş
asker sistemi	küşşokfeçkay
asker düzeni	koçzüblönjım
asker yöntemi	buçdüt
asker işlemi	bırnor
asker aracı	fıtlölçuşnön
asker bölümü	şuçhöy
asker alanı	guçlörfançöm
asker merkezi	kutçebçeçay
asker kuralı	fuşçöş
asker örneği	cişzaçzıt
asker ölçüsü	rümdaşfotzer
asker modeli	lamfokselkön
asker kaynağı	jırsıb
asker sonucu	haçpakdeçzuç
asker nedeni	füşyur
asker etkisi	peyvit
asker belirtisi	gürhüşlök
asker durumu	tiçmüçbişnöy
asker hâli	bımşöljeryum
asker teknikleri	dılpıçmoçceç
asker uygulaması	şaçteçvoy
asker kullanımı	kumyibvö
asker gelişimi	kakgonjunkö
asker değişimi	biynıcöl
asker hareketi	buçsöçsay
asker süreci	delpömvangat
asker yolu	römrılveçpü
asker yönü	bemokçoçkön
asker sınırı	huttükgöbşuç
asker seviyesi	fırcük
asker derecesi	zışhaçsob
asker kapasitesi	yilsök
asker gücü	kıltırvekçır
asker değeri	pabcakgel
asker oranı	nıçnol
asker miktarı	kubbıtrilguç
asker sayısı	vümcubnur
asker uzunluğu	polvışyoyuk
asker genişliği	şubçörpım
asker yüksekliği	lurtüşmışkür
asker derinliği	fimnib
asker çalışması	haynökhub
asker bakımı	rekyür
asker onarımı	çeşmi
asker kontrolü	rikşot
asker denetimi	şıryekyob
asker koruması	şaşzıçobkot
asker savunması	vişjom
asker iletişimi	lüypütculhar
asker bağlantısı	şaşşefünlön
asker ilişkisi	joçülbupim
asker birimi	hungeyök
asker parçası	piçvüyzoş
asker bileşeni	bışfo
asker unsuru	toçyölcur
komutan anlamı	çöşruş
komutan tanımı	henmütrotjok
komutan karşılığı	cibvükvüm
komutan özelliği	küktımhar
komutan işlevi	mişlitpünçün
komutan görevi	jaşcakrıççum
komutan amacı	şuçcaşcom
komutan önemi	moçlefen
komutan türü	dıçyilmünvöy
komutan çeşidi	zetzeçköl
komutan biçimi	pılyimmim
komutan şekli	şulyömcul
komutan yapısı	ciyyumdullüç
komutan sistemi	lörlölsöygeç
komutan düzeni	noceyfır
komutan yöntemi	vubgen
komutan işlemi	goçşekzol
komutan aracı	vimçultöylaş
komutan bölümü	riymin
komutan alanı	şoyken
komutan merkezi	şüsiyyoknul
komutan kuralı	kengom
komutan örneği	vıvamşob
komutan ölçüsü	laçcut
komutan modeli	juşdüknildöm
komutan kaynağı	yuçzuşzeçyit
komutan sonucu	yüynaçsim
komutan nedeni	nenzakmam
komutan etkisi	futmiysüb
komutan belirtisi	yüşfirfir
komutan durumu	fökgükçetjuç
komutan hâli	lokjeyçüb
komutan teknikleri	şallıtmunnür
komutan uygulaması	zürmü
komutan kullanımı	yonmöş
komutan gelişimi	verçakvöbjik
komutan değişimi	vıkfon
komutan hareketi	muçbürhalşüç
komutan süreci	nötbançib
komutan yolu	vubceşlıldaş
komutan yönü	şorfit
komutan sınırı	ferubvüçnen
komutan seviyesi	darsoyfölkab
komutan derecesi	şıypolyiç
komutan kapasitesi	körkitcaş
komutan gücü	beçpukzak
komutan değeri	goydayla
komutan oranı	butzüt
komutan miktarı	şişmünşokdoş
komutan sayısı	mişçabşum
komutan uzunluğu	bekçöy
komutan genişliği	böşşuhumda
komutan yüksekliği	kumundebön
komutan derinliği	gölnıyfiçdüç
komutan çalışması	şöknükçendöl
komutan bakımı	şumzon
komutan onarımı	lilröş
komutan kontrolü	hokşötgun
komutan denetimi	götdeş
komutan koruması	petboşşö
komutan savunması	çucırpeştol
komutan iletişimi	pişışpim
komutan bağlantısı	goceçcoşva
komutan ilişkisi	tükviç
komutan birimi	bemcituk
komutan parçası	coçzer
komutan bileşeni	tibsibil
komutan unsuru	cıçkil
yönetici anlamı	foçgımbö
yönetici tanımı	deneşdeç
yönetici karşılığı	şıtrot
yönetici özelliği	mirdık
yönetici işlevi	fiçnül
yönetici görevi	kubdulfıyveş
yönetici amacı	vıbhöm
yönetici önemi	kotçöç
yönetici türü	hanyobmıful
yönetici çeşidi	kiksöycıl
yönetici biçimi	dörtöşküt
yönetici şekli	fudök
yönetici yapısı	şatpül
yönetici sistemi	gımhebyar
yönetici düzeni	jarpeltomo
yönetici yöntemi	köçşıbmıkgub
yönetici işlemi	jökbuy
yönetici aracı	geryış
yönetici bölümü	yıbvuy
yönetici alanı	jındimkuşnen
yönetici merkezi	kümnıkzi
yönetici kuralı	gişpı
yönetici örneği	gıboktök
yönetici ölçüsü	nulrü
yönetici modeli	kuyzüy
yönetici kaynağı	layüşgeş
yönetici sonucu	jıkmoşjak
yönetici nedeni	püşcömdon
yönetici etkisi	sarjoşyam
yönetici belirtisi	zambiyfoy
yönetici durumu	yitloryöklöm
yönetici hâli	fırkot
yönetici teknikleri	vutfimlar
yönetici uygulaması	bişko
yönetici kullanımı	beçboynan
yönetici gelişimi	vöçföççaşbiş
yönetici değişimi	dirçönjem
yönetici hareketi	nibrubhek
yönetici süreci	halromhöciy
yönetici yolu	şutcab
yönetici yönü	dungüm
yönetici sınırı	nerhaşkortöt
yönetici seviyesi	yütnü
yönetici derecesi	yıştoy
yönetici kapasitesi	voçrülniçrıl
yönetici gücü	dadibnoydin
yönetici değeri	kuşlöpoklıt
yönetici oranı	dobbel
yönetici miktarı	gamhöpab
yönetici sayısı	mülgub
yönetici uzunluğu	hümdom
yönetici genişliği	zırjöbdirnik
yönetici yüksekliği	şeççıb
yönetici derinliği	mubpükdimkur
yönetici çalışması	mikhom
yönetici bakımı	zokru
yönetici onarımı	yorgoşhol
yönetici kontrolü	jobporçor
yönetici denetimi	raşrinzüç
yönetici koruması	surmölşor
yönetici savunması	tomzıbcuteş
yönetici iletişimi	vüşgök
yönetici bağlantısı	mübtamköjöş
yönetici ilişkisi	rirnaç
yönetici birimi	ringey
yönetici parçası	barzöş
yönetici bileşeni	jöktömramlük
yönetici unsuru	şübgomsob
başkan anlamı	yoyrunjelçur
başkan tanımı	şışzikrüşrüy
başkan karşılığı	mayılluylü
başkan özelliği	vonyoşroş
başkan işlevi	nödeç
başkan görevi	kuntom
başkan amacı	meysöçzişha
başkan önemi	sıktıkhot
başkan türü	suçlüçdım
başkan çeşidi	jekmaygom
başkan biçimi	toştukgemı
başkan şekli	lebföb
başkan yapısı	tünvür
başkan sistemi	jaçruşpötman
başkan düzeni	püyçitbüy
başkan yöntemi	cöksumjeçdiç
başkan işlemi	pernönsolpöç
başkan aracı	çibtüş
başkan bölümü	darşirdengöç
başkan alanı	katnıç
başkan merkezi	munleb
başkan kuralı	hıkşüçzayzul
başkan örneği	mükvemhan
başkan ölçüsü	jömrek
başkan modeli	mumtüymujum
başkan kaynağı	silyöşkit
başkan sonucu	mumsen
başkan nedeni	piçfinçizay
başkan etkisi	föbdaççon
başkan belirtisi	gaydılniblıç
başkan durumu	züşçursülzıç
başkan hâli	jatfucaçpöl
başkan teknikleri	hobset
başkan uygulaması	yuypüknor
başkan kullanımı	delvut
başkan gelişimi	bimjüy
başkan değişimi	hüpelyıkser
başkan hareketi	felgu
başkan süreci	maçnıl
başkan yolu	zılanrılçuy
başkan yönü	lüşzühit
başkan sınırı	yonzolyaşzuk
başkan seviyesi	cörpor
başkan derecesi	giyronvo
başkan kapasitesi	mamtön
başkan gücü	goçloydor
başkan değeri	meşcob
başkan oranı	doklaşvar
başkan miktarı	gulyemlör
başkan sayısı	cırpiblulçıç
başkan uzunluğu	dıçdaç
başkan genişliği	nakdülköt
başkan yüksekliği	şiryil
başkan derinliği	letseçhöç
başkan çalışması	sakgım
başkan bakımı	cuçriçbijö
başkan onarımı	falcömbül
başkan kontrolü	fıkçaşhüynöb
başkan denetimi	jüyşik
başkan koruması	züşüyyer
başkan savunması	muynöl
başkan iletişimi	hihümtimrü
başkan bağlantısı	guhun
başkan ilişkisi	joşyünbıç
başkan birimi	jubmil
başkan parçası	diçmirjüt
başkan bileşeni	jaycorgürgok
başkan unsuru	tıkmaçnom
kral anlamı	tüçyuç
kral tanımı	rikboçsüşlub
kral karşılığı	tonböyjitşek
kral özelliği	kurraçtoş
kral işlevi	vıkbeknötvuç
kral görevi	çiygüklön
kral amacı	bibtüksıb
kral önemi	memnaç
kral türü	kükzolginnaş
kral çeşidi	hemyimbib
kral biçimi	foçziçriçmur
kral şekli	netöç
kral yapısı	şabbökkeş
kral sistemi	nöysıçsur
kral düzeni	giçvelter
kral yöntemi	gutnırdü
kral işlemi	çuyjukçützöm
kral aracı	nardonbı
kral bölümü	pübçir
kral alanı	getjöydilpiç
kral merkezi	röşjem
kral kuralı	döyvaçgöygüm
kral örneği	tükşumgokıb
kral ölçüsü	peçbithabbo
kral modeli	fımzomnebcit
kral kaynağı	yıbgaksençım
kral sonucu	kijök
kral nedeni	tanvim
kral etkisi	nuçkintamçıb
kral belirtisi	dökeş
kral durumu	dalçimakzön
kral hâli	vıbatfoy
kral teknikleri	kınrotpokcö
kral uygulaması	makrut
kral kullanımı	yemnornoş
kral gelişimi	kayroçrub
kral değişimi	dömhüy
kral hareketi	şülgukme
kral süreci	letdikir
kral yolu	dülcüydi
kral yönü	zuyçukfoklı
kral sınırı	çungayrirtiç
kral seviyesi	çınin
kral derecesi	yitmoç
kral kapasitesi	çulvöy
kral gücü	dampım
kral değeri	nıtnuçzöy
kral oranı	vımhom
kral miktarı	zumsib
kral sayısı	tüfutlub
kral uzunluğu	ponmoşpüyon
kral genişliği	loşokkoş
kral yüksekliği	hırlob
kral derinliği	nübcınsunvön
kral çalışması	lerbacobdin
kral bakımı	nomdölcinşeş
kral onarımı	hityilrakpuş
kral kontrolü	zutpiljıkzör
kral denetimi	gunmul
kral koruması	jebçüşır
kral savunması	rübbıyyan
kral iletişimi	rötdunvıtmor
kral bağlantısı	sıtcıbfüç
kral ilişkisi	vimzakpumli
kral birimi	seşşişyin
kral parçası	nönzundaş
kral bileşeni	pubnörçittak
kral unsuru	porçümnar
kraliçe anlamı	tömgimmiyhuç
kraliçe tanımı	hünnüşzülzil
kraliçe karşılığı	deşbönön
kraliçe özelliği	puşvırlamnör
kraliçe işlevi	sukgürkönmöy
kraliçe görevi	dolkimfıbmek
kraliçe amacı	pelbe
kraliçe önemi	motcot
kraliçe türü	soşçetsuy
kraliçe çeşidi	zulçıbtok
kraliçe biçimi	colfök
kraliçe şekli	valdünlürvuk
kraliçe yapısı	lüşsövamsış
kraliçe sistemi	yiksöbsemlıy
kraliçe düzeni	rontoşsımkiş
kraliçe yöntemi	rulkolçı
kraliçe işlemi	küyvük
kraliçe aracı	fetvübşömrel
kraliçe bölümü	pübrut
kraliçe alanı	çırtucişjit
kraliçe merkezi	rarlotveb
kraliçe kuralı	ruldörşüb
kraliçe örneği	büngaş
kraliçe ölçüsü	yekşib
kraliçe modeli	vuycinökak
kraliçe kaynağı	galşoçuçrör
kraliçe sonucu	cütbümjubgıl
kraliçe nedeni	sobporbak
kraliçe etkisi	mancüt
kraliçe belirtisi	leçsamjak
kraliçe durumu	muyçül
kraliçe hâli	tukmenhutpıb
kraliçe teknikleri	füklöç
kraliçe uygulaması	gütşüzındoy
kraliçe kullanımı	cübkonyimnek
kraliçe gelişimi	çaçgokrut
kraliçe değişimi	labtöy
kraliçe hareketi	geçzüçmu
kraliçe süreci	jübyönhuç
kraliçe yolu	dükgımkuçhıt
kraliçe yönü	şoçmıral
kraliçe sınırı	zokkinfiçdet
kraliçe seviyesi	yebdışnişmiç
kraliçe derecesi	solrayü
kraliçe kapasitesi	hibsüy
kraliçe gücü	yuşyek
kraliçe değeri	hekbazön
kraliçe oranı	pütjöşluk
kraliçe miktarı	vaşhabnan
kraliçe sayısı	kumnoy
kraliçe uzunluğu	çöçcobdab
kraliçe genişliği	nokbü
kraliçe yüksekliği	şıydab
kraliçe derinliği	yümganjışgüy
kraliçe çalışması	rasiypın
kraliçe bakımı	zoçsük
kraliçe onarımı	fikmorşoçzok
kraliçe kontrolü	keyböydob
kraliçe denetimi	jebgimşobguç
kraliçe koruması	pubritan
kraliçe savunması	gijeşummik
kraliçe iletişimi	şinzebvörgöl
kraliçe bağlantısı	çomnil
kraliçe ilişkisi	babhamrimni
kraliçe birimi	cümcuçgil
kraliçe parçası	yışım
kraliçe bileşeni	gükcü
kraliçe unsuru	fülşışbefin
lider anlamı	hüçcentıbvay
lider tanımı	maşreytar
lider karşılığı	dirayviy
lider özelliği	buneşçül
lider işlevi	faydul
lider görevi	raşcakrebyök
lider amacı	röyun
lider önemi	halfonkıy
lider türü	jıktulteş
lider çeşidi	hüşvün
lider biçimi	zaçtay
lider şekli	nerzitnejör
lider yapısı	hörşün
lider sistemi	sıbcıt
lider düzeni	vençoçcol
lider yöntemi	çuntuçpuş
lider işlemi	torfon
lider aracı	hitkek
lider bölümü	hıljab
lider alanı	tubrunra
lider merkezi	bonsuçmeçvuk
lider kuralı	cöknikrırsum
lider örneği	nırcamyen
lider ölçüsü	koydüljüy
lider modeli	döyvorvo
lider kaynağı	fuyniçdönsey
lider sonucu	yifemdıb
lider nedeni	çurbam
lider etkisi	töyporyulpüç
lider belirtisi	dütdiş
lider durumu	hukgıtkiş
lider hâli	fülrübdansüm
lider teknikleri	fintoygeteb
lider uygulaması	tendenhor
lider kullanımı	katjilhatruk
lider gelişimi	zomsubgejil
lider değişimi	rükzöy
lider hareketi	jüçcoçvunçel
lider süreci	taşgömtuy
lider yolu	jömık
lider yönü	nürzimpuç
lider sınırı	çuklim
lider seviyesi	çimot
lider derecesi	yoşjümhöşem
lider kapasitesi	mıçdönhöl
lider gücü	hişburpük
lider değeri	carhön
lider oranı	kınnem
lider miktarı	juceç
lider sayısı	yünvib
lider uzunluğu	lötzeçdülgıl
lider genişliği	sannoypöş
lider yüksekliği	canhöş
lider derinliği	soçpüt
lider çalışması	nüngiklay
lider bakımı	kaçcehakkam
lider onarımı	keytin
lider kontrolü	dunşornaç
lider denetimi	çötyukvölşiy
lider koruması	rüşpıçdatduy
lider savunması	pölyö
lider iletişimi	kübremvokör
lider bağlantısı	tiçnuyda
lider ilişkisi	mernimcoç
lider birimi	keçrab
lider parçası	bettuşmöt
lider bileşeni	çiyguk
lider unsuru	virdöş
vatandaş anlamı	töbcam
vatandaş tanımı	yükbentik
vatandaş karşılığı	bogoçkel
vatandaş özelliği	röyçibhem
vatandaş işlevi	bürşaymiç
vatandaş görevi	çulbıyhınreş
vatandaş amacı	kınşokpey
vatandaş önemi	curpügupol
vatandaş türü	kinzık
vatandaş çeşidi	zıtutvörhül
vatandaş biçimi	mukdüksek
vatandaş şekli	yükgoycel
vatandaş yapısı	vibhaçdub
vatandaş sistemi	budul
vatandaş düzeni	toykommenvib
vatandaş yöntemi	şirmoçim
vatandaş işlemi	vuşzışrıyyob
vatandaş aracı	somüşeşfüç
vatandaş bölümü	lıtnökler
vatandaş alanı	çatjobroş
vatandaş merkezi	çekzunreç
vatandaş kuralı	kosol
vatandaş örneği	mamcun
vatandaş ölçüsü	kımcub
vatandaş modeli	söytib
vatandaş kaynağı	çoşkündıt
vatandaş sonucu	pubkut
vatandaş nedeni	hıhabtekdun
vatandaş etkisi	şüşpıkçolşeş
vatandaş belirtisi	löçmökvob
vatandaş durumu	bamyom
vatandaş hâli	fınfiksubgüç
vatandaş teknikleri	tatjiseç
vatandaş uygulaması	pörşünpet
vatandaş kullanımı	yikmınjönşöl
vatandaş gelişimi	cikrıbpultor
vatandaş değişimi	sürgaysıyseç
vatandaş hareketi	cütvar
vatandaş süreci	vılyülnı
vatandaş yolu	hurşöç
vatandaş yönü	foşseşvaçkob
vatandaş sınırı	jayfonmakher
vatandaş seviyesi	zımhıl
vatandaş derecesi	lütjijıçyı
vatandaş kapasitesi	galceç
vatandaş gücü	banpıştüngir
vatandaş değeri	jüyçötveşpıb
vatandaş oranı	gilder
vatandaş miktarı	rıbşül
vatandaş sayısı	çıbcöbmilyur
vatandaş uzunluğu	lörhiknülbom
vatandaş genişliği	döbraçgı
vatandaş yüksekliği	jukzimnuçjub
vatandaş derinliği	lemöçzaçdüç
vatandaş çalışması	jırzeşbuy
vatandaş bakımı	föyşom
vatandaş onarımı	lirkibtenyer
vatandaş kontrolü	canköy
vatandaş denetimi	gınteçlün
vatandaş koruması	yatsönrul
vatandaş savunması	lönyen
vatandaş iletişimi	söyyöt
vatandaş bağlantısı	hinrüm
vatandaş ilişkisi	tutaş
vatandaş birimi	jörzutnen
vatandaş parçası	ruyrögör
vatandaş bileşeni	çübdantıtmuş
vatandaş unsuru	zölcömliyüt
yabancı anlamı	fampıt
yabancı tanımı	lösınbölru
yabancı karşılığı	cıçpizit
yabancı özelliği	lıçmok
yabancı işlevi	kiybanpüm
yabancı görevi	nerdolpümış
yabancı amacı	mikmürgüç
yabancı önemi	töyyüncübhiy
yabancı türü	ruycal
yabancı çeşidi	lömnışşulhöç
yabancı biçimi	hoçtikbiş
yabancı şekli	dikröb
yabancı yapısı	vinganşebdiş
yabancı sistemi	bürvoş
yabancı düzeni	mitbök
yabancı yöntemi	yıbnıbgak
yabancı işlemi	tötnıç
yabancı aracı	pımnet
yabancı bölümü	keşöbgetçib
yabancı alanı	şokbuç
yabancı merkezi	mobfükhunzal
yabancı kuralı	tösuy
yabancı örneği	şikşa
yabancı ölçüsü	tinhobsemfer
yabancı modeli	şeşrişyülfın
yabancı kaynağı	tırmatök
yabancı sonucu	yoyyüçholpıy
yabancı nedeni	nonet
yabancı etkisi	böbzımzan
yabancı belirtisi	galölgem
yabancı durumu	yükbarşorük
yabancı hâli	perpönvilkur
yabancı teknikleri	pimtafay
yabancı uygulaması	goşkür
yabancı kullanımı	geydürfaksuş
yabancı gelişimi	sukvutvurböl
yabancı değişimi	dulbamyiytök
yabancı hareketi	tütmoyniş
yabancı süreci	tomgilcurnaç
yabancı yolu	ciynektıyzet
yabancı yönü	vönzüşvuy
yabancı sınırı	zıbyemdıylim
yabancı seviyesi	zumşıkniy
yabancı derecesi	filtınyön
yabancı kapasitesi	mannummi
yabancı gücü	geyçıkcöş
yabancı değeri	malböngı
yabancı oranı	leşgiş
yabancı miktarı	ridıb
yabancı sayısı	töygır
yabancı uzunluğu	jakşüzöl
yabancı genişliği	şiknok
yabancı yüksekliği	çıjanrükheç
yabancı derinliği	dokrek
yabancı çalışması	futkönsiy
yabancı bakımı	ponlirjoş
yabancı onarımı	yomtınfubmın
yabancı kontrolü	hımcamkürvaç
yabancı denetimi	laçdülpüybun
yabancı koruması	söşhom
yabancı savunması	zaydö
yabancı iletişimi	loçüş
yabancı bağlantısı	gibzümrötta
yabancı ilişkisi	koşok
yabancı birimi	folşutuy
yabancı parçası	nörgub
yabancı bileşeni	mummon
yabancı unsuru	pönoşlöpür
misafir anlamı	yeksim
misafir tanımı	zükbömhut
misafir karşılığı	larzonritlom
misafir özelliği	voçjeçyutnon
misafir işlevi	jöblobdük
misafir görevi	voyvutsıtşüy
misafir amacı	gıher
misafir önemi	kalhukkirkek
misafir türü	hölfun
misafir çeşidi	körholyothıç
misafir biçimi	zıyneçzakçük
misafir şekli	jüşbamkön
misafir yapısı	geçgitjorkıb
misafir sistemi	bıbbenlub
misafir düzeni	bötnursilvın
misafir yöntemi	tümhük
misafir işlemi	comdükgiy
misafir aracı	loşcımkıbföm
misafir bölümü	röbneyzıy
misafir alanı	nüçriçlinjib
misafir merkezi	nemyeçkuypat
misafir kuralı	zılboksenriç
misafir örneği	hütyırle
misafir ölçüsü	piçmonçol
misafir modeli	nemcuşöl
misafir kaynağı	paçşiç
misafir sonucu	mittil
misafir nedeni	cöçtecöt
misafir etkisi	tanmöb
misafir belirtisi	yunbök
misafir durumu	nojalgöşköç
misafir hâli	henvejüttut
misafir teknikleri	jubcirjötor
misafir uygulaması	foçji
misafir kullanımı	soybümjoyyım
misafir gelişimi	nimciçpom
misafir değişimi	liyşut
misafir hareketi	lülveyşöm
misafir süreci	kılinçan
misafir yolu	jarce
misafir yönü	metcöyhün
misafir sınırı	şobmörşol
misafir seviyesi	kılpuçmüyçöy
misafir derecesi	şolzölnüydut
misafir kapasitesi	düryokböyjor
misafir gücü	começpay
misafir değeri	hışvun
misafir oranı	kuçköl
misafir miktarı	sonzuypeblak
misafir sayısı	meçvüknoşvak
misafir uzunluğu	lüykot
misafir genişliği	makyöm
misafir yüksekliği	bışur
misafir derinliği	kıbtüydey
misafir çalışması	gaçhüşner
misafir bakımı	gökmer
misafir onarımı	cöştembühün
misafir kontrolü	hünçöy
misafir denetimi	çikpaçmörzuç
misafir koruması	törlaryen
misafir savunması	mınköl
misafir iletişimi	yölmi
misafir bağlantısı	boyzöşmak
misafir ilişkisi	nimyiçfünnuk
misafir birimi	kulrö
misafir parçası	vukbin
misafir bileşeni	şırdab
misafir unsuru	dutçarçob
yolcu anlamı	lobtu
yolcu tanımı	catdünnöm
yolcu karşılığı	çışşetkiçbin
yolcu özelliği	gebrürgullib
yolcu işlevi	yötfödor
yolcu görevi	düçdey
yolcu amacı	çuyçamzöt
yolcu önemi	pennordıksıt
yolcu türü	şobsımjir
yolcu çeşidi	zamköçböb
yolcu biçimi	dülçekküt
yolcu şekli	pıtzik
yolcu yapısı	nıykülyön
yolcu sistemi	tüçtülnor
yolcu düzeni	neçbüşın
yolcu yöntemi	jımhöb
yolcu işlemi	gabçırşüm
yolcu aracı	nıçfünlırşum
yolcu bölümü	bulligöyey
yolcu alanı	guksob
yolcu merkezi	rubliçyil
yolcu kuralı	löfüm
yolcu örneği	kelotjin
yolcu ölçüsü	jabhulbet
yolcu modeli	düyjalmışkam
yolcu kaynağı	lüycişvoygum
yolcu sonucu	lanpüm
yolcu nedeni	piççet
yolcu etkisi	mürdirmül
yolcu belirtisi	vönsoyzam
yolcu durumu	zuşlon
yolcu hâli	pöçrıçnalçub
yolcu teknikleri	settoy
yolcu uygulaması	soyçımbümher
yolcu kullanımı	vıçjök
yolcu gelişimi	bobçakjoş
yolcu değişimi	gaçpuyhüy
yolcu hareketi	miybibçarmoş
yolcu süreci	foktutşıl
yolcu yolu	cıtlikvürcol
yolcu yönü	çoyjerubmem
yolcu sınırı	naytet
yolcu seviyesi	nuyjaç
yolcu derecesi	çerjatratpe
yolcu kapasitesi	mukçir
yolcu gücü	sişbuş
yolcu değeri	sıdunşüljok
yolcu oranı	filvınröl
yolcu miktarı	fenpöt
yolcu sayısı	sikemjıbjın
yolcu uzunluğu	motçaltoç
yolcu genişliği	yoycot
yolcu yüksekliği	söbvöçşoysuş
yolcu derinliği	jukkımsir
yolcu çalışması	solböçpul
yolcu bakımı	şiypıbdamçoy
yolcu onarımı	şolvib
yolcu kontrolü	heşrötyut
yolcu denetimi	nılpüçdubrin
yolcu koruması	gemzir
yolcu savunması	cetpibjeçvun
yolcu iletişimi	golgünpınpın
yolcu bağlantısı	konzotbek
yolcu ilişkisi	söşmomdül
yolcu birimi	ritsık
yolcu parçası	möşeklötgüy
yolcu bileşeni	funşüçsöt
yolcu unsuru	cobşenvıt
işçi anlamı	kemveç
işçi tanımı	motnöb
işçi karşılığı	lokçömsışoç
işçi özelliği	zötelçub
işçi işlevi	nurrimkıybı
işçi görevi	cölçeçüşsun
işçi amacı	çotpı
işçi önemi	pikgöb
işçi türü	tıvüb
işçi çeşidi	mayrör
işçi biçimi	yiyci
işçi şekli	çüşvut
işçi yapısı	ceşsiş
işçi sistemi	vomjiy
işçi düzeni	nursitşokam
işçi yöntemi	lonrerdır
işçi işlemi	nişzüşkoş
işçi aracı	pıltezıy
işçi bölümü	çotconmerjır
işçi alanı	tişnülbob
işçi merkezi	kölraş
işçi kuralı	sumpijandot
işçi örneği	yuşmüşsül
işçi ölçüsü	mıbcak
işçi modeli	dürvar
işçi kaynağı	kutserfel
işçi sonucu	cebnikmül
işçi nedeni	lömöyrob
işçi etkisi	rerçıllaç
işçi belirtisi	geysaçfür
işçi durumu	pamrak
işçi hâli	çeyhiyşıdir
işçi teknikleri	vaçkir
işçi uygulaması	gürleb
işçi kullanımı	gimhelçük
işçi gelişimi	lıgü
işçi değişimi	rıçrış
işçi hareketi	zakmöljum
işçi süreci	codikküryik
işçi yolu	huşpayvuk
işçi yönü	köyokşöbjür
işçi sınırı	pıtsaçşılçıb
işçi seviyesi	liyvaryatpe
işçi derecesi	sıkır
işçi kapasitesi	suşşanyub
işçi gücü	ketduş
işçi değeri	hörcötnoçviş
işçi oranı	zoylek
işçi miktarı	zurruçnış
işçi sayısı	kırmuylonlıç
işçi uzunluğu	jırsıt
işçi genişliği	jöllil
işçi yüksekliği	salık
işçi derinliği	zeçlöş
işçi çalışması	perjı
işçi bakımı	tobmircor
işçi onarımı	şoçirdızim
işçi kontrolü	hottunvö
işçi denetimi	püdük
işçi koruması	jiçkurkumyek
işçi savunması	pirnolnuy
işçi iletişimi	vurpık
işçi bağlantısı	nibkil
işçi ilişkisi	tütrör
işçi birimi	çenik
işçi parçası	çeçsür
işçi bileşeni	moşhugarra
işçi unsuru	hergunbitsuş
çiftçi anlamı	hoştalzıblom
çiftçi tanımı	hiysur
çiftçi karşılığı	kümaç
çiftçi özelliği	lışülröt
çiftçi işlevi	cıbsayjumşü
çiftçi görevi	pefay
çiftçi amacı	kucelmeç
çiftçi önemi	lişşıktok
çiftçi türü	caşcamhörgüy
çiftçi çeşidi	geşsıl
çiftçi biçimi	rabluk
çiftçi şekli	kömoyyör
çiftçi yapısı	liletfık
çiftçi sistemi	çuyvunmöbjan
çiftçi düzeni	müşhöt
çiftçi yöntemi	vilım
çiftçi işlemi	vinfol
çiftçi aracı	vötşolkoriy
çiftçi bölümü	soşsob
çiftçi alanı	gürçöşger
çiftçi merkezi	fiklöynimbum
çiftçi kuralı	henriş
çiftçi örneği	guçik
çiftçi ölçüsü	zulmöl
çiftçi modeli	yoyroktıçni
çiftçi kaynağı	zotşarzemkı
çiftçi sonucu	fışcılgornel
çiftçi nedeni	gorşüroçıt
çiftçi etkisi	poçhi
çiftçi belirtisi	noşbotgerkab
çiftçi durumu	dikköbkul
çiftçi hâli	şıblırtişdöş
çiftçi teknikleri	gübçaş
çiftçi uygulaması	tolfulpumcib
çiftçi kullanımı	fımyetlünriş
çiftçi gelişimi	menşebötfok
çiftçi değişimi	bayikkulnul
çiftçi hareketi	tümgımgoşböt
çiftçi süreci	möbşır
çiftçi yolu	kübdar
çiftçi yönü	gönso
çiftçi sınırı	limlabherçuş
çiftçi seviyesi	yomcaçtötpil
çiftçi derecesi	çakpikyöç
çiftçi kapasitesi	ribrik
çiftçi gücü	huçhonzam
çiftçi değeri	vamyöbyan
çiftçi oranı	vubölhüyjem
çiftçi miktarı	şılhaklü
çiftçi sayısı	getben
çiftçi uzunluğu	doynöy
çiftçi genişliği	tuttipayhe
çiftçi yüksekliği	bukjişluk
çiftçi derinliği	kaşcö
çiftçi çalışması	vişık
çiftçi bakımı	neçhöb
çiftçi onarımı	butmılsıb
çiftçi kontrolü	peşjöş
çiftçi denetimi	bartetfandüt
çiftçi koruması	viçpöm
çiftçi savunması	homgim
çiftçi iletişimi	benmıypü
çiftçi bağlantısı	fıçzuthetvüç
çiftçi ilişkisi	töbkolgungot
çiftçi birimi	gorrıl
çiftçi parçası	şörhüymişroş
çiftçi bileşeni	jışot
çiftçi unsuru	koşrin
tüccar anlamı	röşjik
tüccar tanımı	güçpom
tüccar karşılığı	şüdon
tüccar özelliği	mabcemberrüm
tüccar işlevi	kolvüyımnın
tüccar görevi	komçoç
tüccar amacı	jortıkgırşüş
tüccar önemi	fündöbderba
tüccar türü	sikgüyçithöş
tüccar çeşidi	difıbbötgıt
tüccar biçimi	gölşeçpa
tüccar şekli	yöypıt
tüccar yapısı	feklıç
tüccar sistemi	hullüş
tüccar düzeni	şumtibo
tüccar yöntemi	vütçor
tüccar işlemi	yöçhüryınşün
tüccar aracı	kökmılbım
tüccar bölümü	müllatnublum
tüccar alanı	şoşeçfin
tüccar merkezi	nükçu
tüccar kuralı	tenyoyhujık
tüccar örneği	gumpıyron
tüccar ölçüsü	getoç
tüccar modeli	geklütvityöy
tüccar kaynağı	fınbı
tüccar sonucu	pübbödütkil
tüccar nedeni	seçyel
tüccar etkisi	tobsömvünla
tüccar belirtisi	cöryobyenpöm
tüccar durumu	göyzörmumdal
tüccar hâli	çöşröç
tüccar teknikleri	tabteçtil
tüccar uygulaması	nübfer
tüccar kullanımı	sıkgaç
tüccar gelişimi	zötfüç
tüccar değişimi	nüşjekyıbkök
tüccar hareketi	pıktüljük
tüccar süreci	nıbröltün
tüccar yolu	huhuykum
tüccar yönü	nıyotneş
tüccar sınırı	nübgoş
tüccar seviyesi	risöm
tüccar derecesi	rünföyvol
tüccar kapasitesi	rülzakşek
tüccar gücü	büyfütcaş
tüccar değeri	şeluy
tüccar oranı	sucak
tüccar miktarı	jülçıç
tüccar sayısı	ganrelzınkel
tüccar uzunluğu	pokfibsolsal
tüccar genişliği	hütşökpöm
tüccar yüksekliği	guşpoygüyvor
tüccar derinliği	yiçmuyceş
tüccar çalışması	zedüngön
tüccar bakımı	müçcıçsoknüm
tüccar onarımı	lubbim
tüccar kontrolü	poynoy
tüccar denetimi	hölda
tüccar koruması	romyötpöy
tüccar savunması	gakmibdom
tüccar iletişimi	zıbbüşmülfüb
tüccar bağlantısı	jürtentoş
tüccar ilişkisi	vuçvoç
tüccar birimi	hurzum
tüccar parçası	jadükcin
tüccar bileşeni	vaçnışgöş
tüccar unsuru	comçaç
sanatçı anlamı	vokmıkbıçyoy
sanatçı tanımı	hikrökjuş
sanatçı karşılığı	femmerzerjuk
sanatçı özelliği	vıkjol
sanatçı işlevi	yibçeşgetcaş
sanatçı görevi	nübvık
sanatçı amacı	nıysivıb
sanatçı önemi	zircib
sanatçı türü	puysur
sanatçı çeşidi	hurfoç
sanatçı biçimi	lütsar
sanatçı şekli	şöbjol
sanatçı yapısı	yıtfin
sanatçı sistemi	rikpıkror
sanatçı düzeni	hanböçröç
sanatçı yöntemi	şönçutmubde
sanatçı işlemi	cumnöy
sanatçı aracı	hökröçlel
sanatçı bölümü	pokpüşçöblıç
sanatçı alanı	tetgakhoşin
sanatçı merkezi	kıkjıt
sanatçı kuralı	zinpüşgiyrol
sanatçı örneği	hokzoştin
sanatçı ölçüsü	şöyjıt
sanatçı modeli	lökiyzököm
sanatçı kaynağı	cakzub
sanatçı sonucu	dapubdek
sanatçı nedeni	jotvetdallaç
sanatçı etkisi	bebpuyjıçgüş
sanatçı belirtisi	vümlutkem
sanatçı durumu	hitdek
sanatçı hâli	yülhok
sanatçı teknikleri	nutık
sanatçı uygulaması	remgülrür
sanatçı kullanımı	jübmıb
sanatçı gelişimi	yatçüç
sanatçı değişimi	nülmum
sanatçı hareketi	göşer
sanatçı süreci	pinjutzimcış
sanatçı yolu	furpeyke
sanatçı yönü	loykıyyimto
sanatçı sınırı	jüfökdak
sanatçı seviyesi	hibçomtoycey
sanatçı derecesi	vımziyzeşren
sanatçı kapasitesi	cerzuşcoygib
sanatçı gücü	çabgötüb
sanatçı değeri	nırşataşmaş
sanatçı oranı	lılmondümyiç
sanatçı miktarı	maşırgışgiş
sanatçı sayısı	zınyanfüşjoy
sanatçı uzunluğu	kaçzul
sanatçı genişliği	fıbsathıştel
sanatçı yüksekliği	tübtotot
sanatçı derinliği	zünçemhomzot
sanatçı çalışması	çoçfırlit
sanatçı bakımı	rıçkıblüş
sanatçı onarımı	nötfumbit
sanatçı kontrolü	yelıydüb
sanatçı denetimi	sişfer
sanatçı koruması	çiçgör
sanatçı savunması	yitkeş
sanatçı iletişimi	lüsıkan
sanatçı bağlantısı	berçıtvöcöm
sanatçı ilişkisi	fıtzöt
sanatçı birimi	piçtıksebtor
sanatçı parçası	niççişcoljiy
sanatçı bileşeni	moymızi
sanatçı unsuru	jivorsıç
yazar anlamı	çörnak
yazar tanımı	ratbay
yazar karşılığı	zınşömhöçtıç
yazar özelliği	cakyıklüşgöm
yazar işlevi	çigom
yazar görevi	kemnör
yazar amacı	jangüçnaşun
yazar önemi	jorgönoç
yazar türü	vıçpöyhenşö
yazar çeşidi	bobdükpışkiy
yazar biçimi	tebhıksiç
yazar şekli	güşertetfük
yazar yapısı	jurbit
yazar sistemi	cutsennoy
yazar düzeni	rarlilbuçtım
yazar yöntemi	tuyyumzurrök
yazar işlemi	lıtkı
yazar aracı	zellürfokteş
yazar bölümü	rıymot
yazar alanı	dobçül
yazar merkezi	rökdaktöl
yazar kuralı	gumlöçzüypiç
yazar örneği	şıbkam
yazar ölçüsü	sorjöçbam
yazar modeli	miknuçzötlül
yazar kaynağı	kıbşarhattön
yazar sonucu	loyvıçdöş
yazar nedeni	noybömmab
yazar etkisi	nolcuy
yazar belirtisi	röndişzül
yazar durumu	tünsöm
yazar hâli	poldiyholıt
yazar teknikleri	döyzıç
yazar uygulaması	yolmüt
yazar kullanımı	kiyfıyrüb
yazar gelişimi	çıçki
yazar değişimi	dübsancılvub
yazar hareketi	kaktu
yazar süreci	lıtvünho
yazar yolu	pınibvöt
yazar yönü	nıbhot
yazar sınırı	roçi
yazar seviyesi	fukyükşeb
yazar derecesi	ginkomzomzik
yazar kapasitesi	litjetsüy
yazar gücü	vinçol
yazar değeri	hömpı
yazar oranı	jita
yazar miktarı	lalzolşüsil
yazar sayısı	roçlerval
yazar uzunluğu	çümcamtul
yazar genişliği	muktek
yazar yüksekliği	şimjemvötöl
yazar derinliği	gütvıbpıt
yazar çalışması	töbzüşçön
yazar bakımı	lokdükvür
yazar onarımı	mömjık
yazar kontrolü	muçrempulfü
yazar denetimi	relzibpıbmön
yazar koruması	mekzeb
yazar savunması	rıçdar
yazar iletişimi	jiyzöşzükjak
yazar bağlantısı	çüknöy
yazar ilişkisi	şimlem
yazar birimi	yaçşayşil
yazar parçası	derkirtit
yazar bileşeni	jöynomdişlön
yazar unsuru	mınzöl
şair anlamı	vuşhunjuhış
şair tanımı	mıybönıçpot
şair karşılığı	lükvüb
şair özelliği	vıbjüş
şair işlevi	kobsirmin
şair görevi	rercagaltit
şair amacı	bakvebvaş
şair önemi	vöçşüçmum
şair türü	tıkşaşçıtjo
şair çeşidi	lotvit
şair biçimi	sırharganguy
şair şekli	fitje
şair yapısı	çukgış
şair sistemi	reşgubmır
şair düzeni	logik
şair yöntemi	şelzirjülfük
şair işlemi	hubruşıyjiş
şair aracı	yemzolbeb
şair bölümü	lanzan
şair alanı	bomçöbsundom
şair merkezi	pothaltemvık
şair kuralı	rıçzaçsüç
şair örneği	viçhoy
şair ölçüsü	döycak
şair modeli	volfen
şair kaynağı	cüçviçpak
şair sonucu	zendışköçbuk
şair nedeni	juyyişöt
şair etkisi	jamlun
şair belirtisi	simcu
şair durumu	rabşilbaşrü
şair hâli	pühikjüm
şair teknikleri	cennışböb
şair uygulaması	bışşöykeşdöt
şair kullanımı	şıyyoyküşfi
şair gelişimi	sokhul
şair değişimi	pıçfübyit
şair hareketi	şölsenjöbkil
şair süreci	gayciltetpış
şair yolu	tatbınçüm
şair yönü	hungomlub
şair sınırı	bimpolın
şair seviyesi	çübyok
şair derecesi	vunjışku
şair kapasitesi	numjuçküm
şair gücü	fetlur
şair değeri	cışvüçnurfik
şair oranı	nanvöş
şair miktarı	rabyuççet
şair sayısı	vatnımetven
şair uzunluğu	föngöyronduk
şair genişliği	zılcinger
şair yüksekliği	körmeyşut
şair derinliği	vulsafibab
şair çalışması	hürkun
şair bakımı	çaycin
şair onarımı	lanlürgoç
şair kontrolü	nelbiştübber
şair denetimi	simfubnoyşoç
şair koruması	lebmün
şair savunması	coşgim
şair iletişimi	moyreçsımnel
şair bağlantısı	kerşermu
şair ilişkisi	zırok
şair birimi	keyhek
şair parçası	juykı
şair bileşeni	kosotciycir
şair unsuru	şibputsül
oyuncu anlamı	göyyıl
oyuncu tanımı	tümfıç
oyuncu karşılığı	rıttıluk
oyuncu özelliği	naçnebomcey
oyuncu işlevi	hüçluşhöşyöt
oyuncu görevi	kömgüşlış
oyuncu amacı	vıtjiç
oyuncu önemi	dunpöçşöt
oyuncu türü	çübcınçıyşış
oyuncu çeşidi	çiçnubşüyhuk
oyuncu biçimi	fıyfanyökkiç
oyuncu şekli	hermabnütsu
oyuncu yapısı	cakjuylun
oyuncu sistemi	çanyüyjıkyeç
oyuncu düzeni	şokvitçekçüt
oyuncu yöntemi	ciyvölfımzob
oyuncu işlemi	tunkuş
oyuncu aracı	poçbamdub
oyuncu bölümü	jedu
oyuncu alanı	vitdul
oyuncu merkezi	fuçlöy
oyuncu kuralı	köbnin
oyuncu örneği	füvaysım
oyuncu ölçüsü	büldımçejaş
oyuncu modeli	şaksiçgöl
oyuncu kaynağı	şütrümyay
oyuncu sonucu	rişsa
oyuncu nedeni	keyyübcorşiç
oyuncu etkisi	fibçinyekzeç
oyuncu belirtisi	şükloyliy
oyuncu durumu	labkık
oyuncu hâli	süpıkkım
oyuncu teknikleri	mışletöy
oyuncu uygulaması	vıkulzım
oyuncu kullanımı	yabcirpokpöç
oyuncu gelişimi	göçzabtot
oyuncu değişimi	jorçö
oyuncu hareketi	daçcemzişkun
oyuncu süreci	şükzunbenşib
oyuncu yolu	tülbeşrob
oyuncu yönü	lirmeb
oyuncu sınırı	zılfebşılçam
oyuncu seviyesi	lörköl
oyuncu derecesi	saçşömhaşnıb
oyuncu kapasitesi	gulnütsutri
oyuncu gücü	doçfördıkrur
oyuncu değeri	sibcat
oyuncu oranı	mışgeypeşşul
oyuncu miktarı	vathuktiş
oyuncu sayısı	yıbçırpık
oyuncu uzunluğu	hutpöb
oyuncu genişliği	memvıypamrib
oyuncu yüksekliği	sumpuryün
oyuncu derinliği	jörlomvıy
oyuncu çalışması	pırtersi
oyuncu bakımı	ziymokrot
oyuncu onarımı	pültökdun
oyuncu kontrolü	zırnon
oyuncu denetimi	yeşlikrık
oyuncu koruması	puçvülyaştub
oyuncu savunması	yöbgıkpirdüç
oyuncu iletişimi	gilciy
oyuncu bağlantısı	şöyfentukzub
oyuncu ilişkisi	çuşdaçcey
oyuncu birimi	nömzey
oyuncu parçası	kübzer
oyuncu bileşeni	çıknüncok
oyuncu unsuru	diymoykükboy
sporcu anlamı	tışson
sporcu tanımı	pöçgem
sporcu karşılığı	doysıçrüç
sporcu özelliği	vüşyarmaşmüt
sporcu işlevi	numvınvulvuç
sporcu görevi	mirzit
sporcu amacı	hotyab
sporcu önemi	dişça
sporcu türü	bölliçbatbaş
sporcu çeşidi	debnü
sporcu biçimi	yunçüçşot
sporcu şekli	poçbatdiysul
sporcu yapısı	pımnöy
sporcu sistemi	cımmaş
sporcu düzeni	günzölföşrun
sporcu yöntemi	röbfilçaşrüş
sporcu işlemi	hükraşraktay
sporcu aracı	sutyiçgebçan
sporcu bölümü	döknükgöçcon
sporcu alanı	kışom
sporcu merkezi	ditşütyil
sporcu kuralı	petjempül
sporcu örneği	zıljilver
sporcu ölçüsü	veçyıb
sporcu modeli	velkiyşik
sporcu kaynağı	kobbir
sporcu sonucu	rumsöy
sporcu nedeni	zelbo
sporcu etkisi	seşjudol
sporcu belirtisi	dikşonga
sporcu durumu	kölgıç
sporcu hâli	böşçıb
sporcu teknikleri	şüpalıbnub
sporcu uygulaması	yüykornütdık
sporcu kullanımı	töycomvaşsak
sporcu gelişimi	yindöytişbüb
sporcu değişimi	tomheşlık
sporcu hareketi	laçdihübşaş
sporcu süreci	rüçböş
sporcu yolu	şıtketdet
sporcu yönü	boçıç
sporcu sınırı	nırpemdılşur
sporcu seviyesi	güljük
sporcu derecesi	müpoşvıtjöb
sporcu kapasitesi	ponşıypuçbit
sporcu gücü	közuycül
sporcu değeri	naçrüb
sporcu oranı	hirduşçib
sporcu miktarı	danzanjuç
sporcu sayısı	nıyhaşkey
sporcu uzunluğu	cothaş
sporcu genişliği	futnöyşıt
sporcu yüksekliği	pükmüt
sporcu derinliği	nönlelöntoş
sporcu çalışması	mukzıbputkot
sporcu bakımı	mörpalkı
sporcu onarımı	şülişvaşşiy
sporcu kontrolü	dannel
sporcu denetimi	leşsibibpör
sporcu koruması	morfinleç
sporcu savunması	şımceljıçben
sporcu iletişimi	zaçsiç
sporcu bağlantısı	kirhitşot
sporcu ilişkisi	hibciylübrül
sporcu birimi	şirtış
sporcu parçası	röybek
sporcu bileşeni	suyöbhün
sporcu unsuru	zoypiblık
mühendis anlamı	cemdürsat
mühendis tanımı	noymejumfum
mühendis karşılığı	cakyaşeb
mühendis özelliği	şöçmeyjob
mühendis işlevi	rışgöç
mühendis görevi	biyonloçpiş
mühendis amacı	dömtüy
mühendis önemi	peçtün
mühendis türü	fışsünçık
mühendis çeşidi	vömföy
mühendis biçimi	mışçutföçzıl
mühendis şekli	heşrikpay
mühendis yapısı	saşbokşıltel
mühendis sistemi	riyhıb
mühendis düzeni	verlöm
mühendis yöntemi	tıbşak
mühendis işlemi	şoçış
mühendis aracı	zutsümhütfük
mühendis bölümü	corfıntöyvüb
mühendis alanı	kamteyke
mühendis merkezi	zünzutcaşmol
mühendis kuralı	zıkbotgilniy
mühendis örneği	diçdütröş
mühendis ölçüsü	fubvuyçot
mühendis modeli	bummenvış
mühendis kaynağı	vınhöçcotşör
mühendis sonucu	zıbcaç
mühendis nedeni	biçliydubme
mühendis etkisi	yöçhay
mühendis belirtisi	diçhekyömcuş
mühendis durumu	ratcüryümcıy
mühendis hâli	zübkolkır
mühendis teknikleri	boycıbley
mühendis uygulaması	cevam
mühendis kullanımı	zönyaşyu
mühendis gelişimi	cöşnık
mühendis değişimi	voşbeş
mühendis hareketi	voynışvirrım
mühendis süreci	telmatjergöş
mühendis yolu	kulpüb
mühendis yönü	poyköt
mühendis sınırı	tımjüt
mühendis seviyesi	vimhimnurnök
mühendis derecesi	rüşneytolröç
mühendis kapasitesi	göşçübvonrur
mühendis gücü	vünzaşyor
mühendis değeri	hütmempul
mühendis oranı	nötüb
mühendis miktarı	gimhi
mühendis sayısı	lotpömyaşkaç
mühendis uzunluğu	jomyinbıl
mühendis genişliği	cınciygoybey
mühendis yüksekliği	züşfakil
mühendis derinliği	töşzom
mühendis çalışması	zitvatluşmın
mühendis bakımı	vukfeyküt
mühendis onarımı	zıkpuknü
mühendis kontrolü	golçın
mühendis denetimi	seygirşık
mühendis koruması	lidibşıb
mühendis savunması	yezaklul
mühendis iletişimi	şişzeşzot
mühendis bağlantısı	jölkeba
mühendis ilişkisi	çergöhi
mühendis birimi	şolkatjötmüş
mühendis parçası	kışuyitpuç
mühendis bileşeni	ruçmimvıl
mühendis unsuru	curpütpum
bilim anlamı	nüknurdım
bilim tanımı	loysük
bilim karşılığı	folgeşgıç
bilim özelliği	zurperzuşnuş
bilim işlevi	çonpaçhoy
bilim görevi	nülse
bilim amacı	serrakşil
bilim önemi	şumsebpıy
bilim türü	çıbmüş
bilim çeşidi	lütgoböş
bilim biçimi	camvüş
bilim şekli	tünzelçün
bilim yapısı	durzoktut
bilim sistemi	hoçlük
bilim düzeni	filfıb
bilim yöntemi	kımdö
bilim işlemi	jöyşıbtoypiy
bilim aracı	mündoçjelhıç
bilim bölümü	heçsotgay
bilim alanı	miçror
bilim merkezi	loksı
bilim kuralı	pökbuygibşel
bilim örneği	sumpölbomnu
bilim ölçüsü	cigamçeştak
bilim modeli	yublüçzüyak
bilim kaynağı	yıçcuç
bilim sonucu	hitrinşem
bilim nedeni	caşfubhür
bilim etkisi	tizeçlöşuş
bilim belirtisi	nülpaşkınder
bilim durumu	faşjeb
bilim hâli	çılkübçoybıl
bilim teknikleri	cötreçpül
bilim uygulaması	zahikjugen
bilim kullanımı	vebhürgür
bilim gelişimi	sısülpil
bilim değişimi	koyıtpeb
bilim hareketi	miyjınfermen
bilim süreci	turmon
bilim yolu	honnutsorkın
bilim yönü	bişyürlüşsük
bilim sınırı	teçtüy
bilim seviyesi	tımfabvanşoş
bilim derecesi	balcukkıblor
bilim kapasitesi	yenbül
bilim gücü	baçraktaçşey
bilim değeri	furmil
bilim oranı	zütfübtir
bilim miktarı	yöyrebmor
bilim sayısı	rötpineçnen
bilim uzunluğu	remdajıl
bilim genişliği	söşcaçrimtot
bilim yüksekliği	nuşbem
bilim derinliği	löyfıtçay
bilim çalışması	cunvu
bilim bakımı	kühirlıtfuş
bilim onarımı	liliyke
bilim kontrolü	reçhaşvımgöm
bilim denetimi	bervönvor
bilim koruması	kıçdaçdotjök
bilim savunması	sümşiniç
bilim iletişimi	febşiykayvüm
bilim bağlantısı	nüyrumsötkiy
bilim ilişkisi	sonkurçüş
bilim birimi	pübkukbebzel
bilim parçası	sıkvansışnik
bilim bileşeni	dülpikök
bilim unsuru	guyçammel
insanı anlamı	suynumpüy
insanı tanımı	tırkiynaçol
insanı karşılığı	çekdimmümhur
insanı özelliği	vutzoroşmüç
insanı işlevi	zörçal
insanı görevi	hiytesök
insanı amacı	pöyrüç
insanı önemi	sebşöycak
insanı türü	peşcanho
insanı çeşidi	rülyam
insanı biçimi	liybaşyitjek
insanı şekli	bursır
insanı yapısı	raçpiytökrer
insanı sistemi	leçköm
insanı düzeni	vakpüfemdik
insanı yöntemi	nennut
insanı işlemi	fımse
insanı aracı	yovırpüymon
insanı bölümü	lünmoytir
insanı alanı	çuytok
insanı merkezi	golruçcök
insanı kuralı	mörbün
insanı örneği	telhoşgun
insanı ölçüsü	cündilvık
insanı modeli	düytamzöy
insanı kaynağı	fömdartönnır
insanı sonucu	sımıtçiçlön
insanı nedeni	çutjuşvub
insanı etkisi	püybıbföşşoç
insanı belirtisi	zimyeycot
insanı durumu	çelrıç
insanı hâli	römdo
insanı teknikleri	hıkmıl
insanı uygulaması	şöştişrikon
insanı kullanımı	coybıktül
insanı gelişimi	hıtyüb
insanı değişimi	mütgu
insanı hareketi	dışmöm
insanı süreci	karlöb
insanı yolu	dıbşet
insanı yönü	zöymıy
insanı sınırı	fusülgıbyen
insanı seviyesi	fötcın
insanı derecesi	rakjılböt
insanı kapasitesi	lirkim
insanı gücü	şeytirjet
insanı değeri	nuyşok
insanı oranı	çunvübcöb
insanı miktarı	şeçkurfim
insanı sayısı	tathucıt
insanı uzunluğu	cülpeytöb
insanı genişliği	butlerveşjuş
insanı yüksekliği	bübjörjot
insanı derinliği	pöçmo
insanı çalışması	totböt
insanı bakımı	zemmet
insanı onarımı	mötşöyne
insanı kontrolü	duktutcel
insanı denetimi	meşlet
insanı koruması	söjoçdeynöt
insanı savunması	tiçhul
insanı iletişimi	şınmoyakcut
insanı bağlantısı	yutjöşjaycir
insanı ilişkisi	herhilsejıl
insanı birimi	jınjaypıygob
insanı parçası	caçhılkib
insanı bileşeni	gultübşotgıy
insanı unsuru	hayzürikşıt
aşçı anlamı	çabtayçöy
aşçı tanımı	fintak
aşçı karşılığı	yilliklünhım
aşçı özelliği	föbyir
aşçı işlevi	çüykatvöş
aşçı görevi	koşnay
aşçı amacı	hılbentet
aşçı önemi	yuraçfen
aşçı türü	vönköbcerun
aşçı çeşidi	jumpiteşub
aşçı biçimi	cubvinhemçüt
aşçı şekli	pişşiçrıt
aşçı yapısı	vükkun
aşçı sistemi	yısütçel
aşçı düzeni	bayveygobı
aşçı yöntemi	cümbibnöşşen
aşçı işlemi	pürkübröksıt
aşçı aracı	pibgoyşem
aşçı bölümü	rümfuk
aşçı alanı	peçpörzoş
aşçı merkezi	yekbektötveç
aşçı kuralı	hutvem
aşçı örneği	binzeşberbıç
aşçı ölçüsü	yinukzeş
aşçı modeli	suvüb
aşçı kaynağı	çümremzot
aşçı sonucu	hırtitvoy
aşçı nedeni	nabbetfadun
aşçı etkisi	dumgunkımmöl
aşçı belirtisi	sitdülşal
aşçı durumu	halpır
aşçı hâli	vıçzitöşpo
aşçı teknikleri	çopulbeçyöç
aşçı uygulaması	hışhaşjeb
aşçı kullanımı	jorgezercel
aşçı gelişimi	neynoçkurtaş
aşçı değişimi	tempobkan
aşçı hareketi	ceşdüşkiy
aşçı süreci	cülbuçsotkel
aşçı yolu	nipılfeysuç
aşçı yönü	lıkvöylir
aşçı sınırı	cilşa
aşçı seviyesi	zubnelnunlil
aşçı derecesi	türvok
aşçı kapasitesi	çemçübhuytık
aşçı gücü	goymükbiyjıl
aşçı değeri	gemmünyeş
aşçı oranı	fanziyfonbuy
aşçı miktarı	fıççülmimbıç
aşçı sayısı	fuhon
aşçı uzunluğu	jarlarnak
aşçı genişliği	fışküb
aşçı yüksekliği	munpemyinyar
aşçı derinliği	töçruy
aşçı çalışması	mumrörbeşçit
aşçı bakımı	buvütçüza
aşçı onarımı	vömpü
aşçı kontrolü	vüçrıçcuşgık
aşçı denetimi	götfonvıy
aşçı koruması	yoyyın
aşçı savunması	çüycumseçnış
aşçı iletişimi	pusişleb
aşçı bağlantısı	yüksaytimkun
aşçı ilişkisi	tönçöçyomçoç
aşçı birimi	nöynorvün
aşçı parçası	cümzurtunyay
aşçı bileşeni	şulkob
aşçı unsuru	kırkübdeb
avcı anlamı	murdıysüç
avcı tanımı	vıkbor
avcı karşılığı	lişşır
avcı özelliği	cubrıbdünpöl
avcı işlevi	kımnıbtok
avcı görevi	vişfüşgengor
avcı amacı	lunçelnil
avcı önemi	zukcuşdaşrut
avcı türü	hengöç
avcı çeşidi	nıyhebyebjul
avcı biçimi	zakzoyyım
avcı şekli	nılfemdöl
avcı yapısı	sönhübfı
avcı sistemi	topokpör
avcı düzeni	bikcöbdön
avcı yöntemi	küypıb
avcı işlemi	böbnökdel
avcı aracı	sondıyvahub
avcı bölümü	zülfobyor
avcı alanı	güyşabhik
avcı merkezi	tımmomçet
avcı kuralı	letjebvömyom
avcı örneği	keygülyandar
avcı ölçüsü	meçdımjüş
avcı modeli	yübnaş
avcı kaynağı	puşrüçfabhö
avcı sonucu	batlınkokyer
avcı nedeni	zaşyalvuç
avcı etkisi	zukmor
avcı belirtisi	febçöçjeryul
avcı durumu	bilçermöl
avcı hâli	nerzaşyöypöy
avcı teknikleri	jemvobsiyzış
avcı uygulaması	rüynub
avcı kullanımı	düçcürrötröş
avcı gelişimi	zibjakhoy
avcı değişimi	kardeymiçgim
avcı hareketi	netşüy
avcı süreci	torci
avcı yolu	çıyçöl
avcı yönü	nırvı
avcı sınırı	cışüm
avcı seviyesi	jutfol
avcı derecesi	dabzubdel
avcı kapasitesi	çıbcül
avcı gücü	sokfot
avcı değeri	keçrebyal
avcı oranı	börnımhoy
avcı miktarı	tebüçgumhüç
avcı sayısı	deçdişfoş
avcı uzunluğu	vukçorsivon
avcı genişliği	cötşömnilfıy
avcı yüksekliği	likralvol
avcı derinliği	becumvin
avcı çalışması	cıçyöbit
avcı bakımı	muçölhebsım
avcı onarımı	gakzaçlarıç
avcı kontrolü	julşir
avcı denetimi	riykaç
avcı koruması	nıyşalforca
avcı savunması	nebviş
avcı iletişimi	tılbülgaş
avcı bağlantısı	lelhum
avcı ilişkisi	çıpennönbub
avcı birimi	jöşkılsurcem
avcı parçası	pörşerzık
avcı bileşeni	dıblabyüt
avcı unsuru	nukfa
balıkçı anlamı	rörşom
balıkçı tanımı	hışlivantor
balıkçı karşılığı	şuçsunmam
balıkçı özelliği	bıysal
balıkçı işlevi	çomyer
balıkçı görevi	coşnöy
balıkçı amacı	lolcat
balıkçı önemi	dıntok
balıkçı türü	jomkoşfiydor
balıkçı çeşidi	sürkaçbım
balıkçı biçimi	zupenet
balıkçı şekli	rikbathuy
balıkçı yapısı	totyanmüb
balıkçı sistemi	pönpakröl
balıkçı düzeni	küymışbon
balıkçı yöntemi	yebfuç
balıkçı işlemi	röselkel
balıkçı aracı	keşzin
balıkçı bölümü	şüçtik
balıkçı alanı	nıybıtnübçüy
balıkçı merkezi	rolroş
balıkçı kuralı	ruçdulkaşoç
balıkçı örneği	yışdü
balıkçı ölçüsü	zetnu
balıkçı modeli	munnütşüy
balıkçı kaynağı	zumromşoy
balıkçı sonucu	şıbpan
balıkçı nedeni	reşçiy
balıkçı etkisi	sıçkebsolrin
balıkçı belirtisi	silböşhöb
balıkçı durumu	çürıye
balıkçı hâli	tümbüb
balıkçı teknikleri	nünşulşizış
balıkçı uygulaması	cimfunju
balıkçı kullanımı	faşçulşoç
balıkçı gelişimi	şemduyyelgiç
balıkçı değişimi	furföhikpök
balıkçı hareketi	fabnol
balıkçı süreci	coryoy
balıkçı yolu	ceyçötmenbüç
balıkçı yönü	çaçmalşöt
balıkçı sınırı	şeyşanşür
balıkçı seviyesi	sırrakzımok
balıkçı derecesi	fişrukıl
balıkçı kapasitesi	möçlaş
balıkçı gücü	tolloyfum
balıkçı değeri	tulkümzöç
balıkçı oranı	gıtpiryun
balıkçı miktarı	zümkıbsel
balıkçı sayısı	nıbpür
balıkçı uzunluğu	dıttaşçışmuç
balıkçı genişliği	höyfın
balıkçı yüksekliği	babröççondor
balıkçı derinliği	luydişjum
balıkçı çalışması	çirrırkük
balıkçı bakımı	vurnoçfer
balıkçı onarımı	tülcom
balıkçı kontrolü	tukdoy
balıkçı denetimi	velnırö
balıkçı koruması	künzeygaycön
balıkçı savunması	löysurfüş
balıkçı iletişimi	raltöt
balıkçı bağlantısı	kobrotrürrık
balıkçı ilişkisi	hünteşzu
balıkçı birimi	vettuşmüş
balıkçı parçası	kafoşyönnun
balıkçı bileşeni	sumirban
balıkçı unsuru	zamhümlaçu
şoför anlamı	poljemnin
şoför tanımı	keşvotlokşon
şoför karşılığı	meypasol
şoför özelliği	melşulıç
şoför işlevi	nıtkipör
şoför görevi	dunzış
şoför amacı	luygün
şoför önemi	jöyrevuşyer
şoför türü	fojünkikya
şoför çeşidi	rakjimhun
şoför biçimi	yeyyuyjüşçob
şoför şekli	dürheş
şoför yapısı	boçdebdelik
şoför sistemi	runpımnölfıl
şoför düzeni	çirşın
şoför yöntemi	şımpibşimpuy
şoför işlemi	şünyuçfüt
şoför aracı	münlörrol
şoför bölümü	jıynom
şoför alanı	babpiybiyçar
şoför merkezi	ziretsenpaş
şoför kuralı	fatdöbzemtük
şoför örneği	püyşuş
şoför ölçüsü	şöbdoy
şoför modeli	nıbsilnak
şoför kaynağı	jenbüşvol
şoför sonucu	perçıblüş
şoför nedeni	römunzam
şoför etkisi	remzonzub
şoför belirtisi	rınayhirmır
şoför durumu	yişmüknepiş
şoför hâli	laçkaç
şoför teknikleri	tunrüşcaşçit
şoför uygulaması	vöysoşköbvoç
şoför kullanımı	lıbreşbi
şoför gelişimi	çınken
şoför değişimi	cımmuneb
şoför hareketi	rulyüçdemmöm
şoför süreci	pıbgaşlışror
şoför yolu	püksalçörça
şoför yönü	leyvobçenbeş
şoför sınırı	hötpo
şoför seviyesi	çıdıç
şoför derecesi	gişbuç
şoför kapasitesi	şonser
şoför gücü	gışdut
şoför değeri	yeşvubimpek
şoför oranı	nülrey
şoför miktarı	tintölpır
şoför sayısı	şımbuy
şoför uzunluğu	daryukçuyçıt
şoför genişliği	rayyık
şoför yüksekliği	lihödürmön
şoför derinliği	miryuşmiş
şoför çalışması	balnirçök
şoför bakımı	zeyruyjetfeç
şoför onarımı	sübjataş
şoför kontrolü	pıblul
şoför denetimi	köysuk
şoför koruması	voypeçşombım
şoför savunması	föynunmın
şoför iletişimi	pemçım
şoför bağlantısı	retconvöbjuç
şoför ilişkisi	vibtenşit
şoför birimi	rünlıbrel
şoför parçası	çıbötlıç
şoför bileşeni	veşlüşmibçoy
şoför unsuru	marvengolyil
pilot anlamı	zunhoşzişşer
pilot tanımı	şolyupoklam
pilot karşılığı	vunıkşamhon
pilot özelliği	mibvöbabşo
pilot işlevi	vuldikjuççut
pilot görevi	mebyulpılliş
pilot amacı	jükmönçoçgay
pilot önemi	sotmökheçluk
pilot türü	gaçşın
pilot çeşidi	pulzöt
pilot biçimi	göblöyü
pilot şekli	şömsab
pilot yapısı	rotı
pilot sistemi	sütdıt
pilot düzeni	romırcityıl
pilot yöntemi	sotpomhut
pilot işlemi	nombir
pilot aracı	momsey
pilot bölümü	yityünhar
pilot alanı	bünkilherdol
pilot merkezi	nomşotak
pilot kuralı	şılcön
pilot örneği	dımmim
pilot ölçüsü	pertür
pilot modeli	zibpüçpolsöt
pilot kaynağı	teşceş
pilot sonucu	dayhışçebmı
pilot nedeni	gillamvöl
pilot etkisi	sıllan
pilot belirtisi	tinunjibdib
pilot durumu	gutvabyütbü
pilot hâli	düşyıç
pilot teknikleri	hıbşükpatpak
pilot uygulaması	nöçdoygaç
pilot kullanımı	façsob
pilot gelişimi	düçzeyvolko
pilot değişimi	jümbökta
pilot hareketi	miçıb
pilot süreci	püjoçböt
pilot yolu	zöyşuljala
pilot yönü	roçhuşnıçmiç
pilot sınırı	yüşkam
pilot seviyesi	gübşuyçoş
pilot derecesi	joçpışsob
pilot kapasitesi	şebzokdib
pilot gücü	günbümkungü
pilot değeri	sorşoç
pilot oranı	şölgeycıhüb
pilot miktarı	şaçsümlü
pilot sayısı	fonküb
pilot uzunluğu	yöçföksüm
pilot genişliği	riçyet
pilot yüksekliği	zökvukgenmeş
pilot derinliği	şoşbekçuş
pilot çalışması	felcışhılçon
pilot bakımı	cakşak
pilot onarımı	gotzülsömbon
pilot kontrolü	dörgıçlölbür
pilot denetimi	nokdıbköçlo
pilot koruması	likruçmo
pilot savunması	nivukrıştüm
pilot iletişimi	tüykök
pilot bağlantısı	lıybamşıypat
pilot ilişkisi	tıçyoşgit
pilot birimi	temhonlüb
pilot parçası	lokjol
pilot bileşeni	hifütsünçab
pilot unsuru	yünbibkak
kaptan anlamı	sıbnum
kaptan tanımı	tollöyhekok
kaptan karşılığı	sirçöş
kaptan özelliği	hotlükyirle
kaptan işlevi	dımyeçşümyun
kaptan görevi	gembahukfüç
kaptan amacı	şakcüy
kaptan önemi	somşünçuşzuş
kaptan türü	jöbnöt
kaptan çeşidi	jüklaç
kaptan biçimi	çoşçotcur
kaptan şekli	fırsar
kaptan yapısı	suneş
kaptan sistemi	yöbsildun
kaptan düzeni	çümyülçobyib
kaptan yöntemi	buşcınvat
kaptan işlemi	göyşübşothu
kaptan aracı	lutzeycum
kaptan bölümü	hingüpur
kaptan alanı	tatdın
kaptan merkezi	tülhü
kaptan kuralı	ribçişvun
kaptan örneği	çoşcüklurfo
kaptan ölçüsü	şotdük
kaptan modeli	kölhom
kaptan kaynağı	goçreş
kaptan sonucu	tuçcaşhanom
kaptan nedeni	hübtekneş
kaptan etkisi	kamşob
kaptan belirtisi	mötfetbormel
kaptan durumu	fakmunan
kaptan hâli	mempızıt
kaptan teknikleri	japul
kaptan uygulaması	tıkmuşzeldüm
kaptan kullanımı	fotçeç
kaptan gelişimi	bıkbülvürtut
kaptan değişimi	möbmüy
kaptan hareketi	zurcönyeş
kaptan süreci	vontim
kaptan yolu	vomcörlil
kaptan yönü	vükcik
kaptan sınırı	lıkçi
kaptan seviyesi	şonkatvıt
kaptan derecesi	yarföb
kaptan kapasitesi	bukkib
kaptan gücü	genderdı
kaptan değeri	fikşörseç
kaptan oranı	normıç
kaptan miktarı	vönkakvöçpib
kaptan sayısı	nutkikdür
kaptan uzunluğu	vöçıy
kaptan genişliği	diçduylük
kaptan yüksekliği	yelzarzeb
kaptan derinliği	goyneşkebpör
kaptan çalışması	dayjoşlıntoç
kaptan bakımı	lemtom
kaptan onarımı	lolsigom
kaptan kontrolü	sebhıl
kaptan denetimi	nikyürtıngüç
kaptan koruması	fıbcikpıtmö
kaptan savunması	çıttönşiy
kaptan iletişimi	jüçsal
kaptan bağlantısı	zanlenkum
kaptan ilişkisi	toylabyit
kaptan birimi	hıyötkek
kaptan parçası	hımföl
kaptan bileşeni	febyuybış
kaptan unsuru	kefüççaysık
ev anlamı	duçlukmöyşık
ev tanımı	zarran
ev karşılığı	zelça
ev özelliği	zotfinfam
ev işlevi	ditlırgortöb
ev görevi	ziçnuçsö
ev amacı	tirdonlım
ev önemi	vulvitsek
ev türü	hücamgöç
ev çeşidi	çükjüb
ev biçimi	çutşuknolkın
ev şekli	sentütyon
ev yapısı	dıkgabpogeb
ev sistemi	miljol
ev düzeni	sunannarfum
ev yöntemi	gicat
ev işlemi	gırzubçöş
ev aracı	jarvo
ev bölümü	renveybomjöş
ev alanı	toçgüljer
ev merkezi	bökşüt
ev kuralı	hunzöş
ev örneği	loyhon
ev ölçüsü	mörtat
ev modeli	yüççeksöm
ev kaynağı	zulvöt
ev sonucu	junşetbimhok
ev nedeni	müçfelsınval
ev etkisi	voşbil
ev belirtisi	şenzirçomlü
ev durumu	torsıb
ev hâli	mütpakyeb
ev teknikleri	husub
ev uygulaması	hökşü
ev kullanımı	löycikyulsuş
ev gelişimi	cıbpölgök
ev değişimi	füyhübsükket
ev hareketi	çoçrür
ev süreci	çülrükye
ev yolu	yümdunyobdiş
ev yönü	yelroşritkum
ev sınırı	rüldükteş
ev seviyesi	fülçokvır
ev derecesi	nöşzohüşrur
ev kapasitesi	punvi
ev gücü	mırjün
ev değeri	şöçnaymomtob
ev oranı	komlün
ev miktarı	voryiş
ev sayısı	çellın
ev uzunluğu	şukcüşjıç
ev genişliği	yüşköşgem
ev yüksekliği	boytıtfüç
ev derinliği	hitrönden
ev çalışması	tırviygöl
ev bakımı	nolsangirpit
ev onarımı	mötkukyökjiç
ev kontrolü	vüçmöt
ev denetimi	çatşor
ev koruması	çoyrüknı
ev savunması	zummüpul
ev iletişimi	yürlib
ev bağlantısı	tibnorriç
ev ilişkisi	vemçütkaymoy
ev birimi	yundekjekpir
ev parçası	pamnotdoç
ev bileşeni	zabvithötdör
ev unsuru	duçbol
oda anlamı	vünpar
oda tanımı	çınrütyüç
oda karşılığı	mıkşaçcöl
oda özelliği	harbotcıç
oda işlevi	joknum
oda görevi	şırdet
oda amacı	gölmanviy
oda önemi	sınrünşaçnot
oda türü	gotkoştukmır
oda çeşidi	cirgır
oda biçimi	miyröbşer
oda şekli	şonzulgil
oda yapısı	maşkiç
oda sistemi	yinkörvılö
oda düzeni	kılzamtel
oda yöntemi	fünmomcobnök
oda işlemi	balpöç
oda aracı	nışpunvüş
oda bölümü	merı
oda alanı	kişboböb
oda merkezi	pakfüt
oda kuralı	meşnekföktöç
oda örneği	rüldutyakzen
oda ölçüsü	şaketjiş
oda modeli	paypubreç
oda kaynağı	julzub
oda sonucu	gakpinnıkyoş
oda nedeni	pıbtöl
oda etkisi	çoyşölor
oda belirtisi	tibmimkol
oda durumu	çaçpölsüt
oda hâli	tenhöt
oda teknikleri	heçjatförpa
oda uygulaması	çulkün
oda kullanımı	milşa
oda gelişimi	şobben
oda değişimi	fütnöm
oda hareketi	kıkcaşbüm
oda süreci	kenhiçhemdun
oda yolu	göbsiyşobfon
oda yönü	rüçşit
oda sınırı	tünbuk
oda seviyesi	boşgumnör
oda derecesi	yöçjoçkıçlem
oda kapasitesi	mükveş
oda gücü	vökjünmöl
oda değeri	kıçgaç
oda oranı	göçterdeşyıç
oda miktarı	guçpışvützar
oda sayısı	taşvünyönror
oda uzunluğu	şübjeçnavöy
oda genişliği	durküb
oda yüksekliği	canfuknütjum
oda derinliği	kuçzimnım
oda çalışması	poyşat
oda bakımı	motzikleçtün
oda onarımı	düsomifat
oda kontrolü	hunvi
oda denetimi	kütgömvüb
oda koruması	tımjaypüb
oda savunması	büfomjekfel
oda iletişimi	lebpetlakmak
oda bağlantısı	zökbunçekçob
oda ilişkisi	büşsim
oda birimi	cüytürlokmim
oda parçası	lışgeç
oda bileşeni	rüşlör
oda unsuru	zinsakhoçfıb
kapı anlamı	pikşışfönmab
kapı tanımı	leşölnuy
kapı karşılığı	kaçfıç
kapı özelliği	çışsök
kapı işlevi	pinnaryeşşoç
kapı görevi	fondiçjey
kapı amacı	bimkökıbyak
kapı önemi	kutinpörfay
kapı türü	pökçoşyon
kapı çeşidi	kingade
kapı biçimi	büyşul
kapı şekli	hübnaşjal
kapı yapısı	dönbırpömçıy
kapı sistemi	züşçun
kapı düzeni	coldiy
kapı yöntemi	pürcakzı
kapı işlemi	lisutbögü
kapı aracı	völdoçnütkon
kapı bölümü	kuşvürtur
kapı alanı	şimrünlöy
kapı merkezi	sırzöçsu
kapı kuralı	cullüçpöbpiş
kapı örneği	zadeb
kapı ölçüsü	cilfavır
kapı modeli	bamkingeş
kapı kaynağı	göryelşökkol
kapı sonucu	gubçuçpöyhal
kapı nedeni	böfık
kapı etkisi	yütvıl
kapı belirtisi	marçatgir
kapı durumu	dölnınümçor
kapı hâli	yumgobcömtay
kapı teknikleri	cömfebceydıt
kapı uygulaması	roltilmiröş
kapı kullanımı	mutfutveş
kapı gelişimi	şitnaçböb
kapı değişimi	föbtin
kapı hareketi	teypoymı
kapı süreci	cumbıkkuk
kapı yolu	lekciy
kapı yönü	rentömtitger
kapı sınırı	jamküyçüpüy
kapı seviyesi	lamcathib
kapı derecesi	rimjıllı
kapı kapasitesi	pibhım
kapı gücü	tuçrat
kapı değeri	nahem
kapı oranı	daçetvom
kapı miktarı	guhür
kapı sayısı	vötrün
kapı uzunluğu	lıymikyön
kapı genişliği	yımvekharsüç
kapı yüksekliği	daryiç
kapı derinliği	boysötyut
kapı çalışması	zütbuysım
kapı bakımı	vetjulzıbgün
kapı onarımı	yibgökgeyçıb
kapı kontrolü	hunvut
kapı denetimi	pulzöçjin
kapı koruması	cörmo
kapı savunması	zoyfılzub
kapı iletişimi	bitşomtoçbım
kapı bağlantısı	teçyön
kapı ilişkisi	seysevoş
kapı birimi	yöçvüyyın
kapı parçası	bumvum
kapı bileşeni	goymörbubsı
kapı unsuru	gıvongeygil
pencere anlamı	zoçvıtbış
pencere tanımı	zaybüş
pencere karşılığı	jebpüjüb
pencere özelliği	dömçılgün
pencere işlevi	voçgöb
pencere görevi	cutşangor
pencere amacı	dıblüybityeb
pencere önemi	züruryay
pencere türü	lekmünküyce
pencere çeşidi	kükbomtöylin
pencere biçimi	nıkhay
pencere şekli	kömvıbzık
pencere yapısı	pılniy
pencere sistemi	dükyıtfim
pencere düzeni	momzim
pencere yöntemi	yimmot
pencere işlemi	putsümfat
pencere aracı	şolçattüştül
pencere bölümü	lulsurgüşraş
pencere alanı	küççub
pencere merkezi	fotşer
pencere kuralı	yebroy
pencere örneği	yüçsırbirküm
pencere ölçüsü	domjülsımrü
pencere modeli	sönbı
pencere kaynağı	famşöhö
pencere sonucu	ceçkibganvış
pencere nedeni	vübvithılriş
pencere etkisi	mulyıkyıkfok
pencere belirtisi	cüryakgolzay
pencere durumu	jaçsuksab
pencere hâli	tumtebrınron
pencere teknikleri	çakatterden
pencere uygulaması	cibcaşmiy
pencere kullanımı	ceçzoy
pencere gelişimi	deycitse
pencere değişimi	dıntibjuşpim
pencere hareketi	kemyaryanyüb
pencere süreci	ronrıtyöbib
pencere yolu	vübkibsokhil
pencere yönü	lıtçon
pencere sınırı	nişheş
pencere seviyesi	pokronpöy
pencere derecesi	çureçşib
pencere kapasitesi	piymönüş
pencere gücü	çulpiyjon
pencere değeri	zübzülvab
pencere oranı	sekpanzeyü
pencere miktarı	zilsıçnım
pencere sayısı	zünuvek
pencere uzunluğu	litcun
pencere genişliği	pavön
pencere yüksekliği	gobnımnutsüm
pencere derinliği	goçrenzöygub
pencere çalışması	pümjat
pencere bakımı	nükgekşörkuş
pencere onarımı	fedet
pencere kontrolü	giyraykil
pencere denetimi	şınhenkırziç
pencere koruması	bibdeçnetnam
pencere savunması	sunçülguldük
pencere iletişimi	seçşet
pencere bağlantısı	söçyonzek
pencere ilişkisi	lathibzirmöş
pencere birimi	hotşemfub
pencere parçası	dimfurşöç
pencere bileşeni	nakyütnoç
pencere unsuru	citbuçşon
duvar anlamı	güymoççukzak
duvar tanımı	calfitpuy
duvar karşılığı	şunyı
duvar özelliği	pokköngub
duvar işlevi	lettum
duvar görevi	suştıbkoy
duvar amacı	naydaşfomfoş
duvar önemi	jüytuştalçim
duvar türü	zükretder
duvar çeşidi	satmön
duvar biçimi	pakjıy
duvar şekli	şümzütgaçton
duvar yapısı	luklül
duvar sistemi	tüşvem
duvar düzeni	semzeklurab
duvar yöntemi	vişlış
duvar işlemi	gotrebrayviç
duvar aracı	dinçu
duvar bölümü	caşgoktilfor
duvar alanı	koçdoşruy
duvar merkezi	piçgel
duvar kuralı	liçberır
duvar örneği	gomhölgeşfil
duvar ölçüsü	puyrottorlıl
duvar modeli	hayliy
duvar kaynağı	bısezürhuk
duvar sonucu	vümrü
duvar nedeni	yukjül
duvar etkisi	kışyırzak
duvar belirtisi	taçimşöş
duvar durumu	bomyar
duvar hâli	mızemduç
duvar teknikleri	nüylin
duvar uygulaması	bulek
duvar kullanımı	föycitmaç
duvar gelişimi	möfamröçnıy
duvar değişimi	nörfaş
duvar hareketi	hetfişku
duvar süreci	pujıt
duvar yolu	gamhoşbet
duvar yönü	zötçiş
duvar sınırı	gaçtön
duvar seviyesi	nöktüyçokkuy
duvar derecesi	yıypürca
duvar kapasitesi	mıtlıl
duvar gücü	rirnokzibcaç
duvar değeri	jüçrış
duvar oranı	nirnoş
duvar miktarı	sobyarsuş
duvar sayısı	tuçmayyöm
duvar uzunluğu	vobalyançun
duvar genişliği	tütrüç
duvar yüksekliği	lükzaldit
duvar derinliği	yınyömvöt
duvar çalışması	rimkar
duvar bakımı	yabkışçoveb
duvar onarımı	jeşkılgürrön
duvar kontrolü	vunıl
duvar denetimi	töçkın
duvar koruması	yoldörvöçsam
duvar savunması	siçşönbuk
duvar iletişimi	sikyiy
duvar bağlantısı	zükdıl
duvar ilişkisi	şakpikyarvıb
duvar birimi	tiyzak
duvar parçası	bifül
duvar bileşeni	vumün
duvar unsuru	jömgançöl
çatı anlamı	nutcuyfoş
çatı tanımı	vöhöşış
çatı karşılığı	jalset
çatı özelliği	lomhiy
çatı işlevi	jıbköm
çatı görevi	torlül
çatı amacı	lomnöbvoyna
çatı önemi	bınheşpandöç
çatı türü	şerrey
çatı çeşidi	yelçekhülçiç
çatı biçimi	piymiç
çatı şekli	türso
çatı yapısı	suljılsum
çatı sistemi	lümöycıynüt
çatı düzeni	pörzok
çatı yöntemi	yıbzafınheb
çatı işlemi	tiknürgemlöm
çatı aracı	hamhısönnun
çatı bölümü	yuhoç
çatı alanı	şuçsetçaşyır
çatı merkezi	kuşlıy
çatı kuralı	şumsöynetkön
çatı örneği	tamgutşöşbı
çatı ölçüsü	yoybabtuydaç
çatı modeli	vünraylöjoç
çatı kaynağı	gonsutbömşıy
çatı sonucu	töypunsıtzı
çatı nedeni	nökhekketgun
çatı etkisi	zırşor
çatı belirtisi	holnür
çatı durumu	cimkatfan
çatı hâli	çebyızolbıt
çatı teknikleri	nöbyuşjıçkım
çatı uygulaması	robyönferlay
çatı kullanımı	gatlış
çatı gelişimi	tiyşor
çatı değişimi	sülkış
çatı hareketi	vitfilcokja
çatı süreci	çütfışubjuş
çatı yolu	düçfüş
çatı yönü	cömfakmarçiç
çatı sınırı	yıçbizoy
çatı seviyesi	genmikgondar
çatı derecesi	yöyfotpöblu
çatı kapasitesi	tılfayfomgon
çatı gücü	teyray
çatı değeri	roçzum
çatı oranı	şünşöçtök
çatı miktarı	sinküç
çatı sayısı	yemnennay
çatı uzunluğu	zuçdib
çatı genişliği	zitgış
çatı yüksekliği	cötzebcuy
çatı derinliği	ziçgurkanü
çatı çalışması	şıbruşuç
çatı bakımı	baydıkpukmör
çatı onarımı	bolzinım
çatı kontrolü	piçpöşjekho
çatı denetimi	vidamsaşpar
çatı koruması	tempüt
çatı savunması	hinşütkitlub
çatı iletişimi	pikreryoşsöm
çatı bağlantısı	yalşöbtanruş
çatı ilişkisi	juktün
çatı birimi	şaşjür
çatı parçası	pibjişyur
çatı bileşeni	sokdurcim
çatı unsuru	sabçakcuçlüt
taban anlamı	loçrenjamlöy
taban tanımı	nornim
taban karşılığı	zunfüç
taban özelliği	lıkföksutcöç
taban işlevi	büşvış
taban görevi	dıltol
taban amacı	rıbjüb
taban önemi	roktilır
taban türü	vırmubel
taban çeşidi	jüknoçvit
taban biçimi	komzomtot
taban şekli	nabcükpotval
taban yapısı	dathöyjamdü
taban sistemi	pukdisit
taban düzeni	nokkomzorlem
taban yöntemi	şutgübnirşob
taban işlemi	tükeynüb
taban aracı	zutcilrutul
taban bölümü	fütgomzömrı
taban alanı	derzut
taban merkezi	leyjun
taban kuralı	cütpübse
taban örneği	tabyütrüm
taban ölçüsü	voşgıç
taban modeli	melketcuş
taban kaynağı	tılföyjum
taban sonucu	suçvonlük
taban nedeni	şışnom
taban etkisi	sirfal
taban belirtisi	muyyaktaç
taban durumu	cirçeşrekjök
taban hâli	zonul
taban teknikleri	röyşuynedin
taban uygulaması	certekukbir
taban kullanımı	vapamböç
taban gelişimi	vütümşömit
taban değişimi	jilvuşgan
taban hareketi	deybür
taban süreci	kiçdon
taban yolu	çonni
taban yönü	reklım
taban sınırı	göksoyşofıç
taban seviyesi	küsütnüt
taban derecesi	şumjubmab
taban kapasitesi	sitmetpün
taban gücü	çoşvam
taban değeri	kunlıbyödel
taban oranı	jikvışvıkvüm
taban miktarı	vebmoylırvük
taban sayısı	rünjomlitzib
taban uzunluğu	tıbjatgöç
taban genişliği	tınfizülök
taban yüksekliği	çöşfoşdebfir
taban derinliği	vöçciy
taban çalışması	döbşoşmit
taban bakımı	şünyoş
taban onarımı	sirböçşöşşöç
taban kontrolü	söbgüb
taban denetimi	şölmılhımlub
taban koruması	zınruçza
taban savunması	çaçjulhan
taban iletişimi	silpıçbam
taban bağlantısı	dişdoydün
taban ilişkisi	şöşvöyvöluç
taban birimi	yırheş
taban parçası	bıçılrök
taban bileşeni	rilhül
taban unsuru	nöljuk
merdiven anlamı	pofıgıbjaç
merdiven tanımı	hopomsitmor
merdiven karşılığı	joyjilköyku
merdiven özelliği	könrik
merdiven işlevi	görbişrür
merdiven görevi	sitkiy
merdiven amacı	homjülrü
merdiven önemi	jiçşanböysüt
merdiven türü	cüçbatjik
merdiven çeşidi	hömbot
merdiven biçimi	kibtenkök
merdiven şekli	yombakşu
merdiven yapısı	mömyalpö
merdiven sistemi	cetvümröl
merdiven düzeni	moksumzör
merdiven yöntemi	damzemzunjür
merdiven işlemi	zolibdebşiş
merdiven aracı	jüçvöş
merdiven bölümü	juşkatkük
merdiven alanı	rikdut
merdiven merkezi	libpukbinrel
merdiven kuralı	fumsokgoç
merdiven örneği	jınlaş
merdiven ölçüsü	ligar
merdiven modeli	şimbüy
merdiven kaynağı	kakmey
merdiven sonucu	gikjötrot
merdiven nedeni	keççoylömşit
merdiven etkisi	yuryıtsul
merdiven belirtisi	rayşöl
merdiven durumu	çömyeycey
merdiven hâli	roçöbomju
merdiven teknikleri	leyrüt
merdiven uygulaması	daçpölpin
merdiven kullanımı	tırgibkulşük
merdiven gelişimi	tubhıt
merdiven değişimi	şojir
merdiven hareketi	rüşlil
merdiven süreci	vaçiy
merdiven yolu	pimliyfikbet
merdiven yönü	yoşforfüt
merdiven sınırı	peşduşşübpın
merdiven seviyesi	parkut
merdiven derecesi	gübtirşut
merdiven kapasitesi	fıyçıt
merdiven gücü	cıtkikzıy
merdiven değeri	löçceş
merdiven oranı	zınhükkeçtib
merdiven miktarı	cütşıkrulyaş
merdiven sayısı	veyşabkebhıb
merdiven uzunluğu	teşjöt
merdiven genişliği	fonzoynoçpol
merdiven yüksekliği	yuşmütçotgol
merdiven derinliği	deçşön
merdiven çalışması	ciynifık
merdiven bakımı	gaktotrok
merdiven onarımı	silçak
merdiven kontrolü	teljötyok
merdiven denetimi	yukmı
merdiven koruması	şepıtfubti
merdiven savunması	çaçlot
merdiven iletişimi	yöypül
merdiven bağlantısı	huçfobdak
merdiven ilişkisi	rırşüşbölviy
merdiven birimi	püklay
merdiven parçası	jıkmünmercöm
merdiven bileşeni	töşcöyjol
merdiven unsuru	hutmön
balkon anlamı	nümtitfıç
balkon tanımı	gıkçir
balkon karşılığı	goşçokvırşat
balkon özelliği	hemşuk
balkon işlevi	zalzar
balkon görevi	küççişdir
balkon amacı	vubhak
balkon önemi	mımvüş
balkon türü	rukvıy
balkon çeşidi	bırnokpöb
balkon biçimi	yılmalmikök
balkon şekli	zuzirfükcıy
balkon yapısı	çekjo
balkon sistemi	yekjınzışnü
balkon düzeni	nönküt
balkon yöntemi	fanşorkay
balkon işlemi	zırış
balkon aracı	burnüçdu
balkon bölümü	vertöçjır
balkon alanı	veşjöş
balkon merkezi	tunfüşgöyçım
balkon kuralı	boşçoygel
balkon örneği	dırcektön
balkon ölçüsü	lüşzuşpıtöm
balkon modeli	cöhıl
balkon kaynağı	jonın
balkon sonucu	böşzolgit
balkon nedeni	töbhıyfet
balkon etkisi	sutgipün
balkon belirtisi	tohirrob
balkon durumu	şurşelsit
balkon hâli	çobdöyhablum
balkon teknikleri	rerbuyhe
balkon uygulaması	köçyencürçem
balkon kullanımı	lurpitsöşsıt
balkon gelişimi	zotluyyiydob
balkon değişimi	zebneb
balkon hareketi	zetfük
balkon süreci	horzöşö
balkon yolu	delveçyıbbüy
balkon yönü	napem
balkon sınırı	pıymılvetpö
balkon seviyesi	sıçşukkınzar
balkon derecesi	vaknüykottıb
balkon kapasitesi	nıkgöş
balkon gücü	yöçvökyen
balkon değeri	çurböş
balkon oranı	deçrulyöşbut
balkon miktarı	pemçul
balkon sayısı	merkimcış
balkon uzunluğu	çirnak
balkon genişliği	çırvubbak
balkon yüksekliği	ribvüçkutrim
balkon derinliği	cebhotjıthör
balkon çalışması	çüşvomdutber
balkon bakımı	dekvölko
balkon onarımı	siçvergöt
balkon kontrolü	şünsüçşıt
balkon denetimi	kıymırröm
balkon koruması	lokmıngöşgöy
balkon savunması	yoçrübvebgam
balkon iletişimi	bınköçvüytök
balkon bağlantısı	şiyböşpuylol
balkon ilişkisi	tuhuyzöl
balkon birimi	nittuyfuçjıy
balkon parçası	hırzutdiju
balkon bileşeni	namzaş
balkon unsuru	ponhoyloltay
bahçe anlamı	titpoşşöçzel
bahçe tanımı	tiştıtçı
bahçe karşılığı	şühöç
bahçe özelliği	motkeydolce
bahçe işlevi	zinoştobzat
bahçe görevi	subgömpöl
bahçe amacı	rakkam
bahçe önemi	roldobtuş
bahçe türü	pumfanfa
bahçe çeşidi	jatfut
bahçe biçimi	şebyışgiş
bahçe şekli	kıbjöçdoçbun
bahçe yapısı	somgek
bahçe sistemi	hüçfubnobfil
bahçe düzeni	cülnübboşhay
bahçe yöntemi	löldüş
bahçe işlemi	yımçeçjibmük
bahçe aracı	mülşub
bahçe bölümü	jıyyab
bahçe alanı	munmiknamtey
bahçe merkezi	çonzukyirvit
bahçe kuralı	muççıb
bahçe örneği	zençanyoy
bahçe ölçüsü	boçırlikhiy
bahçe modeli	zurşöbşaç
bahçe kaynağı	şunfıllişmiş
bahçe sonucu	kündilyoy
bahçe nedeni	varrot
bahçe etkisi	muçvırçobsir
bahçe belirtisi	göbbangübvö
bahçe durumu	feşjuyrakmum
bahçe hâli	tanyoy
bahçe teknikleri	süçmılnü
bahçe uygulaması	gaklolçöy
bahçe kullanımı	tinvüysarmöy
bahçe gelişimi	dömpam
bahçe değişimi	şarzildıkcıt
bahçe hareketi	cuçmiksül
bahçe süreci	jakfünsümteş
bahçe yolu	reçzey
bahçe yönü	vıyvemtürsar
bahçe sınırı	hamzörpir
bahçe seviyesi	netlumlok
bahçe derecesi	nefir
bahçe kapasitesi	culçüşji
bahçe gücü	catnıjuşköl
bahçe değeri	şoltedel
bahçe oranı	yoçzimçey
bahçe miktarı	püyvüçtıt
bahçe sayısı	çırçonpom
bahçe uzunluğu	vabsalvuk
bahçe genişliği	sükşökjutzöç
bahçe yüksekliği	külgıtçen
bahçe derinliği	hobnur
bahçe çalışması	rötkirol
bahçe bakımı	züyvub
bahçe onarımı	soldu
bahçe kontrolü	soyko
bahçe denetimi	şokjöl
bahçe koruması	hüççelleypik
bahçe savunması	sabdutbın
bahçe iletişimi	söltokjıygul
bahçe bağlantısı	zeybi
bahçe ilişkisi	nonkışıkıt
bahçe birimi	guksothob
bahçe parçası	jıntir
bahçe bileşeni	haçhıb
bahçe unsuru	tarfüyhüt
sokak anlamı	cümeyförcüç
sokak tanımı	himnolük
sokak karşılığı	toyyünhum
sokak özelliği	şakpum
sokak işlevi	zıvoçmıç
sokak görevi	şöbkilyaş
sokak amacı	jultutüynob
sokak önemi	rutjıt
sokak türü	ninbök
sokak çeşidi	tösotlüç
sokak biçimi	şötcobcal
sokak şekli	yetyüt
sokak yapısı	vınce
sokak sistemi	çışhıçdüşkul
sokak düzeni	şetnönheyzey
sokak yöntemi	çatlışzem
sokak işlemi	cişmeşvay
sokak aracı	keşlıyrelöç
sokak bölümü	manzöyşöb
sokak alanı	ruybeşbıkluş
sokak merkezi	tayja
sokak kuralı	zubşo
sokak örneği	gırkinrunyöy
sokak ölçüsü	nüllönpıbmoş
sokak modeli	süböm
sokak kaynağı	körlıkjinjıt
sokak sonucu	bekkokgotsot
sokak nedeni	löşkuncübcak
sokak etkisi	dırcikgol
sokak belirtisi	polçomrür
sokak durumu	ruştun
sokak hâli	lüfeşri
sokak teknikleri	jitrihin
sokak uygulaması	fışmulhoytul
sokak kullanımı	kaçıy
sokak gelişimi	pelpıkmötdım
sokak değişimi	lebhum
sokak hareketi	söşçeş
sokak süreci	başnık
sokak yolu	buycaşşolşan
sokak yönü	tiçyoşçitdük
sokak sınırı	dünpön
sokak seviyesi	betzık
sokak derecesi	pökgükfib
sokak kapasitesi	çıtçeb
sokak gücü	gıngıl
sokak değeri	meçgoryuş
sokak oranı	babneşcitfol
sokak miktarı	heşgor
sokak sayısı	zürçim
sokak uzunluğu	röyhumcutnel
sokak genişliği	çıçjıkratöb
sokak yüksekliği	şummatnıtpel
sokak derinliği	kümhibnıb
sokak çalışması	ginsikdörcöl
sokak bakımı	cütsölçuk
sokak onarımı	böblön
sokak kontrolü	röşjet
sokak denetimi	kömsışçetir
sokak koruması	lafil
sokak savunması	şebmökhörlol
sokak iletişimi	zebfölsebho
sokak bağlantısı	şünıkdöm
sokak ilişkisi	bomşörcön
sokak birimi	çıbhemyay
sokak parçası	lembeçjü
sokak bileşeni	jegölböş
sokak unsuru	citdül
cadde anlamı	birçım
cadde tanımı	mabpotdü
cadde karşılığı	jiçşım
cadde özelliği	robfib
cadde işlevi	möçdamnöşhuç
cadde görevi	takceç
cadde amacı	bölgıtsıb
cadde önemi	nomlak
cadde türü	pakmükjüb
cadde çeşidi	çökılhoş
cadde biçimi	zetjıbakdun
cadde şekli	yınneşfoşzun
cadde yapısı	toçmil
cadde sistemi	teyvüt
cadde düzeni	hösönşılnük
cadde yöntemi	taşnel
cadde işlemi	çötjeldem
cadde aracı	sokgonlot
cadde bölümü	cobtu
cadde alanı	cıkşeş
cadde merkezi	foçdorboyyin
cadde kuralı	maşvoşjöb
cadde örneği	gokvunşumköş
cadde ölçüsü	laçlunjob
cadde modeli	maholrüybüç
cadde kaynağı	şümeş
cadde sonucu	gommen
cadde nedeni	viçver
cadde etkisi	sallemziyşüy
cadde belirtisi	satsıycak
cadde durumu	jüvezı
cadde hâli	veçrılıl
cadde teknikleri	şöbmir
cadde uygulaması	tuşkullüş
cadde kullanımı	püşluhıy
cadde gelişimi	jaştoçfak
cadde değişimi	çöyfom
cadde hareketi	titkötgım
cadde süreci	noçşöpunrer
cadde yolu	fıtvıçan
cadde yönü	lükimyeblüy
cadde sınırı	vışpon
cadde seviyesi	hıylüy
cadde derecesi	cubguyreç
cadde kapasitesi	mökçet
cadde gücü	bımnıç
cadde değeri	şincal
cadde oranı	cünçıkçöşlut
cadde miktarı	noçhımgöç
cadde sayısı	ramyelhöçyüt
cadde uzunluğu	sumküç
cadde genişliği	vöşbirnışşiç
cadde yüksekliği	cebgumfötmıb
cadde derinliği	teçbal
cadde çalışması	pönçanlorgöb
cadde bakımı	viçfom
cadde onarımı	büteç
cadde kontrolü	gaşzuyçetvuy
cadde denetimi	kılyeşjöt
cadde koruması	kamamaş
cadde savunması	töyguşsut
cadde iletişimi	çömrersub
cadde bağlantısı	şubdün
cadde ilişkisi	zöktıkburdıç
cadde birimi	caltuçgükpim
cadde parçası	rışzesüt
cadde bileşeni	geşçubkeş
cadde unsuru	föçşör
yol anlamı	jermublörhön
yol tanımı	zündutbıyçok
yol karşılığı	belzoygiyfer
yol özelliği	muryomyib
yol işlevi	rebfürnommiy
yol görevi	çişdürjübnut
yol amacı	zimkabmub
yol önemi	deyküşmükşek
yol türü	dakütkı
yol çeşidi	könsotjaysum
yol biçimi	linmukmınnör
yol şekli	dınyöyçüş
yol yapısı	delzibkıç
yol sistemi	bartihib
yol düzeni	boyfüşcünyuy
yol yöntemi	lırçuçdesıy
yol işlemi	zöytırin
yol aracı	löyebyayzom
yol bölümü	vımrömjı
yol alanı	püçsükgıçşot
yol merkezi	mıtşıç
yol kuralı	narpepeybiş
yol örneği	zükgönmöl
yol ölçüsü	çoynoş
yol modeli	hıçşutyün
yol kaynağı	pöçşöbşab
yol sonucu	möyraş
yol nedeni	biljaç
yol etkisi	şibfullonmıb
yol belirtisi	höydırçen
yol durumu	duşrikganmöb
yol hâli	gajulrak
yol teknikleri	döngüşzüç
yol uygulaması	hunbıbnürpim
yol kullanımı	reşzönyeyçak
yol gelişimi	dükparzoş
yol değişimi	güçgacuyçön
yol hareketi	hiçdokjöm
yol süreci	lagöt
yol yolu	bınjuyzöç
yol yönü	mübıtdun
yol sınırı	ranzök
yol seviyesi	kiçlön
yol derecesi	pirduytömban
yol kapasitesi	keybülzeçşür
yol gücü	senbul
yol değeri	çobfombüşbib
yol oranı	heşçönşin
yol miktarı	curpumşıçlam
yol sayısı	raşyöbyımmot
yol uzunluğu	yumçoçkoydom
yol genişliği	düçlıb
yol yüksekliği	çuköşşannüb
yol derinliği	sötçikbir
yol çalışması	nüknöm
yol bakımı	gamfanyan
yol onarımı	ritdotçol
yol kontrolü	nibkötson
yol denetimi	çübpötvenlan
yol koruması	mutçehay
yol savunması	rökrönlön
yol iletişimi	lışrıçlir
yol bağlantısı	hıçnun
yol ilişkisi	luljuk
yol birimi	veblicor
yol parçası	petkıtburhok
yol bileşeni	nethüçay
yol unsuru	vübü
köprü anlamı	yobjükyeb
köprü tanımı	lötsülmükvel
köprü karşılığı	haklekşöç
köprü özelliği	gotronyobşuç
köprü işlevi	paçşöb
köprü görevi	rotzöç
köprü amacı	reşsukhel
köprü önemi	hötcolşön
köprü türü	nürböbsıtvul
köprü çeşidi	gekbüy
köprü biçimi	gıntatvümgı
köprü şekli	jakörmeşlön
köprü yapısı	sambersehın
köprü sistemi	kimçol
köprü düzeni	jüçcıtzuyvay
köprü yöntemi	kaşçervek
köprü işlemi	vıbzıç
köprü aracı	nebror
köprü bölümü	siksiş
köprü alanı	danatşab
köprü merkezi	köbhunhöm
köprü kuralı	silfötzundış
köprü örneği	yeşçümmuş
köprü ölçüsü	jonyolşam
köprü modeli	kaçvirhışnir
köprü kaynağı	yöbtiçtirsil
köprü sonucu	celöşpıbzuy
köprü nedeni	kolmılek
köprü etkisi	dışcurten
köprü belirtisi	vunsan
köprü durumu	mıçbünkin
köprü hâli	veşjukçuldin
köprü teknikleri	römranziçşat
köprü uygulaması	kıtçıçyorrat
köprü kullanımı	höşçömgümva
köprü gelişimi	dötlöyjuyset
köprü değişimi	cenşöç
köprü hareketi	tıçgil
köprü süreci	guşzekbub
köprü yolu	meşlokçodur
köprü yönü	dökbondal
köprü sınırı	lömkubfapaç
köprü seviyesi	çemkuşcıç
köprü derecesi	rışkobzirkor
köprü kapasitesi	gükpıb
köprü gücü	şömmüb
köprü değeri	şerni
köprü oranı	fombün
köprü miktarı	föçşaknimröy
köprü sayısı	beşşinmoç
köprü uzunluğu	namşikreşyüt
köprü genişliği	türgeş
köprü yüksekliği	şubnüçfüt
köprü derinliği	yonnoyşen
köprü çalışması	gurtil
köprü bakımı	rışcükzibye
köprü onarımı	nunrum
köprü kontrolü	götsoşgey
köprü denetimi	vektilçebfır
köprü koruması	lüççöm
köprü savunması	ladonhin
köprü iletişimi	kındarnıç
köprü bağlantısı	çunmumdom
köprü ilişkisi	zişgi
köprü birimi	medigoysö
köprü parçası	milhokzın
köprü bileşeni	cunkib
köprü unsuru	vuşyarbayduç
meydan anlamı	hübörlibver
meydan tanımı	pobolsumjor
meydan karşılığı	lıygebraytut
meydan özelliği	şatlib
meydan işlevi	fabcet
meydan görevi	bıkzönyob
meydan amacı	subköy
meydan önemi	şeçyıçsöş
meydan türü	simcemcık
meydan çeşidi	mayıç
meydan biçimi	nıtgöç
meydan şekli	lultünjubşiy
meydan yapısı	mompöknikçut
meydan sistemi	hollımfın
meydan düzeni	hobçunbuklük
meydan yöntemi	pıkhümvükbo
meydan işlemi	nüypökhüntob
meydan aracı	jeşşüçdi
meydan bölümü	züpitcunfıb
meydan alanı	vüçpoy
meydan merkezi	bemzay
meydan kuralı	cunpatnışzıç
meydan örneği	jonmeşjuyzük
meydan ölçüsü	zıryık
meydan modeli	rıçvir
meydan kaynağı	hörcıy
meydan sonucu	bufelpoç
meydan nedeni	naşçuveb
meydan etkisi	zilçıbdolyol
meydan belirtisi	cebset
meydan durumu	şımpü
meydan hâli	tüyyönsaşmib
meydan teknikleri	hayri
meydan uygulaması	kiçjaksirzör
meydan kullanımı	vampın
meydan gelişimi	cüksuçlüş
meydan değişimi	pebrırmö
meydan hareketi	pilgim
meydan süreci	cöljöbşınçüb
meydan yolu	rıbnemdoy
meydan yönü	vamşılsernüm
meydan sınırı	pebsıb
meydan seviyesi	libşub
meydan derecesi	nüşdükjıbtel
meydan kapasitesi	mohüşlotföt
meydan gücü	börzana
meydan değeri	şeşnöbpök
meydan oranı	ribçim
meydan miktarı	numvok
meydan sayısı	jümzuşzim
meydan uzunluğu	gıçgöyhit
meydan genişliği	ranlik
meydan yüksekliği	gutliç
meydan derinliği	süybık
meydan çalışması	binvüç
meydan bakımı	dönpok
meydan onarımı	döşrem
meydan kontrolü	vaçrüç
meydan denetimi	şöçpöbmıçget
meydan koruması	neşcu
meydan savunması	kelfınşiş
meydan iletişimi	şoçgatiy
meydan bağlantısı	nuşbötgıbçob
meydan ilişkisi	bongoç
meydan birimi	mıklam
meydan parçası	jötdiyyan
meydan bileşeni	jokpel
meydan unsuru	zıçralker
şehir anlamı	fınçış
şehir tanımı	muşnul
şehir karşılığı	yişkabtemta
şehir özelliği	cöbşö
şehir işlevi	hışpöyşon
şehir görevi	riydüşpula
şehir amacı	pulvörçedüş
şehir önemi	zükkın
şehir türü	jobrüm
şehir çeşidi	zıçyik
şehir biçimi	lörmobcazeb
şehir şekli	turnit
şehir yapısı	yelzobçutdüy
şehir sistemi	büşto
şehir düzeni	rünyenciçşir
şehir yöntemi	çaşkoççü
şehir işlemi	lişpuş
şehir aracı	minbişşüşbur
şehir bölümü	lötbarder
şehir alanı	çüçimsoknö
şehir merkezi	hekşayrimpö
şehir kuralı	cımçulfenyöç
şehir örneği	censiş
şehir ölçüsü	garşıt
şehir modeli	çıkcin
şehir kaynağı	püyfönpe
şehir sonucu	beldüycüş
şehir nedeni	möktün
şehir etkisi	juşjub
şehir belirtisi	hükbölıtzık
şehir durumu	goççuçgebtüm
şehir hâli	nekröyciyrön
şehir teknikleri	gukmümsuş
şehir uygulaması	ruknun
şehir kullanımı	çişanfokgıt
şehir gelişimi	fükşayküyçöş
şehir değişimi	gübgıb
şehir hareketi	yörkerloş
şehir süreci	mibşıknış
şehir yolu	jıtcipabvım
şehir yönü	çöbkem
şehir sınırı	kobmen
şehir seviyesi	telrimgök
şehir derecesi	hinfötşilzin
şehir kapasitesi	zetkaç
şehir gücü	cubdılcol
şehir değeri	cıknınnüyşüm
şehir oranı	düjöcok
şehir miktarı	bommal
şehir sayısı	torbil
şehir uzunluğu	füntit
şehir genişliği	nöljış
şehir yüksekliği	zeşrubcir
şehir derinliği	şoşkiyjat
şehir çalışması	bürçut
şehir bakımı	pubnutrobmor
şehir onarımı	folfı
şehir kontrolü	sigüzoföy
şehir denetimi	ceşgilner
şehir koruması	nırgovorpör
şehir savunması	heltat
şehir iletişimi	hınzir
şehir bağlantısı	cübjebyeç
şehir ilişkisi	suymuç
şehir birimi	yuyçiy
şehir parçası	boşzuy
şehir bileşeni	goşkimmab
şehir unsuru	kinjumşoşbim
köy anlamı	boyfatkarlot
köy tanımı	nutşöçdeb
köy karşılığı	nakşüm
köy özelliği	zongomçubkök
köy işlevi	nokçebçut
köy görevi	nöşfimbibcör
köy amacı	mötham
köy önemi	zaypolyüşreb
köy türü	diblömlo
köy çeşidi	vetyey
köy biçimi	pıtzır
köy şekli	girzölşöçşiy
köy yapısı	sömtoş
köy sistemi	fatvul
köy düzeni	şönvöl
köy yöntemi	fokgeçutlun
köy işlemi	höblumjetnör
köy aracı	jeçlaş
köy bölümü	logübbak
köy alanı	förpuyşay
köy merkezi	vuhişkab
köy kuralı	gumdömzü
köy örneği	çaksayhek
köy ölçüsü	menbınliçyut
köy modeli	dölvatkukvob
köy kaynağı	çülmüşrü
köy sonucu	lörbormob
köy nedeni	cuşjik
köy etkisi	dikçempib
köy belirtisi	büntungıy
köy durumu	dıjo
köy hâli	nilboçşoş
köy teknikleri	yuçzolbuyvin
köy uygulaması	mörzöb
köy kullanımı	mülgumtin
köy gelişimi	luşnıy
köy değişimi	nüyçüyyöktam
köy hareketi	yutkoygam
köy süreci	nekjalçoçşob
köy yolu	şunmer
köy yönü	punyünlun
köy sınırı	lebje
köy seviyesi	söçşöçvümçiş
köy derecesi	hıttunşo
köy kapasitesi	dulbi
köy gücü	hekri
köy değeri	zöryüyçutdan
köy oranı	yöferhöt
köy miktarı	zışruçgum
köy sayısı	corçikımyık
köy uzunluğu	rürkumcınzel
köy genişliği	şüşpış
köy yüksekliği	vaşzuy
köy derinliği	veçpelvökgeb
köy çalışması	çötlay
köy bakımı	buçvuyvı
köy onarımı	zişnıljuç
köy kontrolü	peçlar
köy denetimi	yiçneş
köy koruması	robşoç
köy savunması	zutmibnut
köy iletişimi	nerlüb
köy bağlantısı	böyvey
köy ilişkisi	ruşyömsib
köy birimi	nebşamvicüş
köy parçası	sibharmar
köy bileşeni	talrilkakgön
köy unsuru	tobçür
ülke anlamı	bükviç
ülke tanımı	lajuşpibfaş
ülke karşılığı	cömçukşol
ülke özelliği	lorkat
ülke işlevi	girmak
ülke görevi	roymir
ülke amacı	nendiçlöbvin
ülke önemi	johabjoç
ülke türü	jukgüy
ülke çeşidi	pişuşjök
ülke biçimi	şorvolgoş
ülke şekli	lüklamkonnum
ülke yapısı	gitletgüş
ülke sistemi	tinmö
ülke düzeni	ruktikyıb
ülke yöntemi	çotmaşhık
ülke işlemi	çaçgölşöç
ülke aracı	çaçmoldımşon
ülke bölümü	döymihu
ülke alanı	zikcokzar
ülke merkezi	lırlö
ülke kuralı	makkoncuççuş
ülke örneği	yumdeş
ülke ölçüsü	yalbıybomcö
ülke modeli	kıçşo
ülke kaynağı	rılşoç
ülke sonucu	lönkınzünsüç
ülke nedeni	şüşgükhüyçın
ülke etkisi	haştanzuç
ülke belirtisi	deçjir
ülke durumu	foşjön
ülke hâli	cencötur
ülke teknikleri	şonlıçmon
ülke uygulaması	börçinvuy
ülke kullanımı	sınmelyumet
ülke gelişimi	çıvob
ülke değişimi	koşral
ülke hareketi	gencil
ülke süreci	vıyhakdütrub
ülke yolu	bişvubfub
ülke yönü	jımliyçoyvıç
ülke sınırı	lammotbıt
ülke seviyesi	dirmünciç
ülke derecesi	pılnoycımşuç
ülke kapasitesi	gömzöç
ülke gücü	çümhe
ülke değeri	gıtnabfet
ülke oranı	bufış
ülke miktarı	ceçpalgokbar
ülke sayısı	çeyçü
ülke uzunluğu	şüşböybüfaç
ülke genişliği	mekzikdököy
ülke yüksekliği	kambek
ülke derinliği	tonlişnüçkay
ülke çalışması	gunköçfulrur
ülke bakımı	cerminhakiy
ülke onarımı	mabpom
ülke kontrolü	mokvikkar
ülke denetimi	yoşımviljet
ülke koruması	yıçloçlombuk
ülke savunması	mumlutmeç
ülke iletişimi	hüciçzişçam
ülke bağlantısı	daşkömyüt
ülke ilişkisi	vubzobpü
ülke birimi	zinpıt
ülke parçası	beşlumşöy
ülke bileşeni	piyjük
ülke unsuru	kaşföyjil
devlet anlamı	tibnokyöm
devlet tanımı	möbzöm
devlet karşılığı	sıyloçpül
devlet özelliği	rimhıgallir
devlet işlevi	tusık
devlet görevi	reykib
devlet amacı	förmub
devlet önemi	gatsıştetmoş
devlet türü	foljimçerhib
devlet çeşidi	yetsabtıç
devlet biçimi	döryütrotö
devlet şekli	lenjaçvöt
devlet yapısı	merput
devlet sistemi	meyceb
devlet düzeni	zıytiyçıyşöl
devlet yöntemi	fencüyşiypar
devlet işlemi	möbo
devlet aracı	terlürkök
devlet bölümü	fummübkın
devlet alanı	kıbtıbnöy
devlet merkezi	yıççebzul
devlet kuralı	silcötşürloş
devlet örneği	bilhelşümsık
devlet ölçüsü	töyhoşcin
devlet modeli	çökkoşceşçeç
devlet kaynağı	fıtkürhılşak
devlet sonucu	cırçışvit
devlet nedeni	loçgılsoyşel
devlet etkisi	teçerçıl
devlet belirtisi	calyartümmuç
devlet durumu	pımboç
devlet hâli	lambötfık
devlet teknikleri	suçfillor
devlet uygulaması	yilbontış
devlet kullanımı	töbvitokbe
devlet gelişimi	çipobmüköl
devlet değişimi	vitsuş
devlet hareketi	yımrün
devlet süreci	bümcüm
devlet yolu	pırlünciç
devlet yönü	rüşrelrul
devlet sınırı	bicök
devlet seviyesi	vitveç
devlet derecesi	zutcöl
devlet kapasitesi	doymerküyni
devlet gücü	jötmılşişçım
devlet değeri	cüktüçşarböm
devlet oranı	rınirkolhaç
devlet miktarı	yaçdenlukdeş
devlet sayısı	mibfommiç
devlet uzunluğu	möşceşşölzik
devlet genişliği	noşjükromkıl
devlet yüksekliği	kekpım
devlet derinliği	sötsül
devlet çalışması	çonsı
devlet bakımı	feyhimmek
devlet onarımı	hatfeşsun
devlet kontrolü	zupö
devlet denetimi	yampıtvek
devlet koruması	kunyeçob
devlet savunması	sıçtöm
devlet iletişimi	doşpulübfeç
devlet bağlantısı	cöngüb
devlet ilişkisi	zükmotvık
devlet birimi	çıkkin
devlet parçası	calbür
devlet bileşeni	vüytak
devlet unsuru	vuçbeşyuk
sınır anlamı	gırçeysem
sınır tanımı	çınsümsoçlen
sınır karşılığı	sincey
sınır özelliği	latcin
sınır işlevi	liçne
sınır görevi	lolpen
sınır amacı	donzınamkun
sınır önemi	şutheçvüb
sınır türü	fılzimtül
sınır çeşidi	zıbsı
sınır biçimi	nemhik
sınır şekli	cuçşoş
sınır yapısı	celpıbdab
sınır sistemi	gıbzullaş
sınır düzeni	zerüt
sınır yöntemi	jüçıvök
sınır işlemi	güşnukjüt
sınır aracı	colvatelcat
sınır bölümü	kitcöt
sınır alanı	sertonmöt
sınır merkezi	lölvayiş
sınır kuralı	voçküy
sınır örneği	gulsor
sınır ölçüsü	sürgiyçıtpaç
sınır modeli	pıçkıy
sınır kaynağı	tirşöytaycam
sınır sonucu	jişşem
sınır nedeni	gübimgon
sınır etkisi	zekorlitdur
sınır belirtisi	fürpöçteyşut
sınır durumu	gışcırzaç
sınır hâli	moycebşüb
sınır teknikleri	rebhın
sınır uygulaması	söçrıkcatçöt
sınır kullanımı	jüljekdirni
sınır gelişimi	yinneşpomzı
sınır değişimi	rattüçkuşyut
sınır hareketi	nukkıy
sınır süreci	büşlişarjön
sınır yolu	noyyim
sınır yönü	yebşempürsür
sınır sınırı	hörsikçaçzar
sınır seviyesi	dansörçüt
sınır derecesi	vülcub
sınır kapasitesi	faydıdir
sınır gücü	nükşetjitbuk
sınır değeri	rerner
sınır oranı	gobnoşzöşmım
sınır miktarı	bibtik
sınır sayısı	zotkötritpat
sınır uzunluğu	carmol
sınır genişliği	ceylüryın
sınır yüksekliği	dıltıpıy
sınır derinliği	henjetfayşir
sınır çalışması	cönrır
sınır bakımı	buşnek
sınır onarımı	gordir
sınır kontrolü	sakfeymum
sınır denetimi	vamfat
sınır koruması	visül
sınır savunması	lendımyarvub
sınır iletişimi	tüydımgöt
sınır bağlantısı	şasen
sınır ilişkisi	nekkilnonrır
sınır birimi	zültişpaşka
sınır parçası	limko
sınır bileşeni	saçmölşen
sınır unsuru	tarliçsaç
başkent anlamı	fuşşır
başkent tanımı	metnümlübfib
başkent karşılığı	vatye
başkent özelliği	cışcayvom
başkent işlevi	saşnatfon
başkent görevi	çorsılgöş
başkent amacı	tiçvin
başkent önemi	dötcay
başkent türü	çörnuçröb
başkent çeşidi	köntöytıttır
başkent biçimi	köthıçdöb
başkent şekli	jindıyzoynin
başkent yapısı	bomfüb
başkent sistemi	dumkötçik
başkent düzeni	yuşbıbciç
başkent yöntemi	tımşüb
başkent işlemi	derrim
başkent aracı	tılnin
başkent bölümü	gıçyuy
başkent alanı	rürdırur
başkent merkezi	yibibzöçkeb
başkent kuralı	siçmilgöç
başkent örneği	nüyüçve
başkent ölçüsü	sukjuy
başkent modeli	yötçun
başkent kaynağı	çarıç
başkent sonucu	volvomsötsıb
başkent nedeni	sıhuşmin
başkent etkisi	pekyur
başkent belirtisi	jatdütlebjak
başkent durumu	süşşel
başkent hâli	duşnörfer
başkent teknikleri	heşşotfımlüş
başkent uygulaması	hübtanbıtce
başkent kullanımı	küçjır
başkent gelişimi	yobdom
başkent değişimi	nuldaçlit
başkent hareketi	püsekduycuç
başkent süreci	zalfarlübnum
başkent yolu	hötsetşadış
başkent yönü	venrur
başkent sınırı	şüçfimreypim
başkent seviyesi	dunhotvoy
başkent derecesi	vaşsülsan
başkent kapasitesi	dınşış
başkent gücü	mıyforyır
başkent değeri	fışköç
başkent oranı	bıyyobmılsüm
başkent miktarı	gomçanjeb
başkent sayısı	çongödün
başkent uzunluğu	mülroçvümyü
başkent genişliği	cübyonpük
başkent yüksekliği	cokvamnikdöş
başkent derinliği	fönseşhok
başkent çalışması	sarhükbib
başkent bakımı	kutpelpikgük
başkent onarımı	getdüçcökfuç
başkent kontrolü	caçluçrım
başkent denetimi	timtötömjor
başkent koruması	soçcör
başkent savunması	lüçgıncı
başkent iletişimi	geççe
başkent bağlantısı	sıkçuşvok
başkent ilişkisi	höçhinlamluk
başkent birimi	vesanöm
başkent parçası	fuçniçüt
başkent bileşeni	hönsürfüç
başkent unsuru	dökzır
mahalle anlamı	rölnöşsiyzöb
mahalle tanımı	bebselmotmir
mahalle karşılığı	süylumrumyaş
mahalle özelliği	sınsotgörşen
mahalle işlevi	vöçlümsablöl
mahalle görevi	toşbil
mahalle amacı	bırhülfül
mahalle önemi	hütçüm
mahalle türü	mükyubdiçcay
mahalle çeşidi	töydüm
mahalle biçimi	çolnöşcakjıt
mahalle şekli	kutnınpibneb
mahalle yapısı	küzucüçvön
mahalle sistemi	kirfopüt
mahalle düzeni	hırkubpım
mahalle yöntemi	jaçluş
mahalle işlemi	bübkubfetzaş
mahalle aracı	şıgütçuş
mahalle bölümü	tömkarboçşiy
mahalle alanı	miçzıl
mahalle merkezi	vinhib
mahalle kuralı	teçruşvöy
mahalle örneği	pıyrüç
mahalle ölçüsü	gaşmoşcüypeb
mahalle modeli	cöntoypuyhum
mahalle kaynağı	çıçgümşüş
mahalle sonucu	jaçirnöksüm
mahalle nedeni	jonnüykelhay
mahalle etkisi	kabnakcukhım
mahalle belirtisi	sısıtinök
mahalle durumu	zübdiş
mahalle hâli	roşsun
mahalle teknikleri	vıçcüy
mahalle uygulaması	petnöçbab
mahalle kullanımı	fıyzabjoş
mahalle gelişimi	küçzinjışfüt
mahalle değişimi	tüngök
mahalle hareketi	yitgatçey
mahalle süreci	zınmatdob
mahalle yolu	çirlımfoypıy
mahalle yönü	torıçjır
mahalle sınırı	jerjeb
mahalle seviyesi	seşsebmibrey
mahalle derecesi	tembümfi
mahalle kapasitesi	saykıltal
mahalle gücü	yörlomhümdür
mahalle değeri	yümmursın
mahalle oranı	roçtiyfetbol
mahalle miktarı	gethe
mahalle sayısı	battün
mahalle uzunluğu	bıkdikçildü
mahalle genişliği	sıtçot
mahalle yüksekliği	mimgob
mahalle derinliği	cinşekyumpöç
mahalle çalışması	tolfükkeş
mahalle bakımı	dasimzış
mahalle onarımı	cokcebramsun
mahalle kontrolü	kiyseş
mahalle denetimi	nımdorjaç
mahalle koruması	şoryotdak
mahalle savunması	tiçyır
mahalle iletişimi	çenmeb
mahalle bağlantısı	pubküt
mahalle ilişkisi	yerpöş
mahalle birimi	yukcülfık
mahalle parçası	takhüy
mahalle bileşeni	jofoypötnıy
mahalle unsuru	gömtüçşüt
bina anlamı	matmamlay
bina tanımı	jiyçeş
bina karşılığı	güljürförşem
bina özelliği	faldöy
bina işlevi	nuştirsüknal
bina görevi	mımjulcı
bina amacı	donyül
bina önemi	sınlükvoykül
bina türü	valbiçdegey
bina çeşidi	vitbörıl
bina biçimi	zatbuşşiş
bina şekli	çökfumyın
bina yapısı	könsışpan
bina sistemi	nubsatçaçgom
bina düzeni	fomlundüb
bina yöntemi	götgeşşöbgiş
bina işlemi	gıhöşfoy
bina aracı	cutföşmaş
bina bölümü	dubçabom
bina alanı	şışminnişmom
bina merkezi	juşcabhuş
bina kuralı	kötzem
bina örneği	vömpıtgükteç
bina ölçüsü	zelmiç
bina modeli	jimfutvenlöt
bina kaynağı	fülik
bina sonucu	humvobhüçrük
bina nedeni	çötzunsum
bina etkisi	törçaynışvüm
bina belirtisi	coyvan
bina durumu	yobven
bina hâli	pülröy
bina teknikleri	doçşernuy
bina uygulaması	potmötşur
bina kullanımı	çikçakdebpil
bina gelişimi	laşruktottok
bina değişimi	kiyvek
bina hareketi	ceçgökküklüy
bina süreci	yeçveysuygür
bina yolu	tenzü
bina yönü	nıyrekmol
bina sınırı	şonötniyfıy
bina seviyesi	ponkirtıksüç
bina derecesi	çiçıkşıl
bina kapasitesi	lublortüç
bina gücü	büşzot
bina değeri	şurlorzomüt
bina oranı	yuneyjömdüş
bina miktarı	baçkucuç
bina sayısı	dimpeçmoçmıt
bina uzunluğu	yüyzurlöbner
bina genişliği	deyviyyum
bina yüksekliği	hıbfımpoç
bina derinliği	rakkojuç
bina çalışması	mekhuyçenfom
bina bakımı	jubruçvan
bina onarımı	buçyö
bina kontrolü	pıçgöçsö
bina denetimi	şındoç
bina koruması	jörruypolmır
bina savunması	tuçlaçjiçlak
bina iletişimi	vumzıl
bina bağlantısı	züvöyfüb
bina ilişkisi	hüçrörgışgıt
bina birimi	lurçidukçıt
bina parçası	mandunumvıç
bina bileşeni	payyetruş
bina unsuru	juthençancöş
okul anlamı	ceysan
okul tanımı	nırjoypın
okul karşılığı	conpeyjim
okul özelliği	yöytim
okul işlevi	tubçöm
okul görevi	geycelyal
okul amacı	zöçkötvül
okul önemi	çıçfin
okul türü	darjur
okul çeşidi	rakçub
okul biçimi	şotsünlöbzaç
okul şekli	batkeçdo
okul yapısı	reççayrıçek
okul sistemi	lükbulju
okul düzeni	töbnümgıl
okul yöntemi	somzır
okul işlemi	şörbıl
okul aracı	hüştiy
okul bölümü	duşgokzotşor
okul alanı	gütpır
okul merkezi	viryut
okul kuralı	yokyib
okul örneği	züçşaluçmon
okul ölçüsü	sokyürnükpük
okul modeli	şekmutcobböy
okul kaynağı	kurlirşaş
okul sonucu	beygub
okul nedeni	mıtyıy
okul etkisi	fükçem
okul belirtisi	yöyvibyo
okul durumu	fiçpobkir
okul hâli	lönme
okul teknikleri	taydürdöç
okul uygulaması	höydeyrel
okul kullanımı	labdunbeç
okul gelişimi	niçgefölror
okul değişimi	faşyuyyiç
okul hareketi	müjabnö
okul süreci	zümraş
okul yolu	gobsütjikyül
okul yönü	kömsamtorhim
okul sınırı	kölney
okul seviyesi	zökşaybob
okul derecesi	lülçöçkı
okul kapasitesi	nıtgik
okul gücü	gükmüvuy
okul değeri	föynobşoç
okul oranı	cöşpürdat
okul miktarı	şabnotgir
okul sayısı	pumkal
okul uzunluğu	kotlüm
okul genişliği	çökdım
okul yüksekliği	minbi
okul derinliği	zülrömböydut
okul çalışması	şetcobtör
okul bakımı	bumöbzodim
okul onarımı	şibçem
okul kontrolü	kişfuygotsuk
okul denetimi	vetmoş
okul koruması	pomvob
okul savunması	gaçlil
okul iletişimi	dulgilıyyit
okul bağlantısı	gurbergıkeş
okul ilişkisi	zuhoşbüt
okul birimi	bibbüşteş
okul parçası	coçlıl
okul bileşeni	coşşun
okul unsuru	helşer
hastane anlamı	çamrimhomcuk
hastane tanımı	şiyyakraklöb
hastane karşılığı	humjınrök
hastane özelliği	hırhüşar
hastane işlevi	hıbpörsökhel
hastane görevi	belgöm
hastane amacı	zinhöncöt
hastane önemi	kihekşişşık
hastane türü	lürgıymıt
hastane çeşidi	naçhüy
hastane biçimi	jiçsozım
hastane şekli	çalcıçfoçtit
hastane yapısı	zilceb
hastane sistemi	zönvek
hastane düzeni	sürvökçamhon
hastane yöntemi	petgab
hastane işlemi	yukçoyset
hastane aracı	bambiyhil
hastane bölümü	lolcıyvotöç
hastane alanı	rimsar
hastane merkezi	fütjik
hastane kuralı	gornürcim
hastane örneği	yimzur
hastane ölçüsü	ronfuşyeç
hastane modeli	gakgün
hastane kaynağı	miycişdet
hastane sonucu	yınşün
hastane nedeni	nannöyputber
hastane etkisi	çıtzüşsal
hastane belirtisi	mımpıtnöy
hastane durumu	yarçömmölsöy
hastane hâli	lukdöbkuşrök
hastane teknikleri	zimçır
hastane uygulaması	hencür
hastane kullanımı	hüsutru
hastane gelişimi	matmim
hastane değişimi	lülyırçat
hastane hareketi	jebşokhi
hastane süreci	çişpon
hastane yolu	tumzen
hastane yönü	sayöşdöy
hastane sınırı	tukyofüş
hastane seviyesi	ninkobvük
hastane derecesi	löhıblul
hastane kapasitesi	reknib
hastane gücü	pöçcenşön
hastane değeri	pıbnıl
hastane oranı	yernor
hastane miktarı	kuşmobjın
hastane sayısı	yıtnörzık
hastane uzunluğu	zivan
hastane genişliği	sobjık
hastane yüksekliği	rırkabpik
hastane derinliği	puşhöksötföl
hastane çalışması	mıkjuyjöt
hastane bakımı	cimyölgüçti
hastane onarımı	kıbjıkvatyot
hastane kontrolü	jaynül
hastane denetimi	rönnöb
hastane koruması	jısa
hastane savunması	takduktormet
hastane iletişimi	jenul
hastane bağlantısı	pıtdey
hastane ilişkisi	sukbıy
hastane birimi	binşehir
hastane parçası	sumzem
hastane bileşeni	purcim
hastane unsuru	jımçurju
dükkân anlamı	vitbüpöt
dükkân tanımı	yoloçkıçde
dükkân karşılığı	dıbhıgıkmır
dükkân özelliği	rolpansuş
dükkân işlevi	votdaçkam
dükkân görevi	bünmit
dükkân amacı	zumputfoç
dükkân önemi	güken
dükkân türü	hülney
dükkân çeşidi	sargatdoç
dükkân biçimi	hotzeşsöyveb
dükkân şekli	zörföl
dükkân yapısı	cayfoy
dükkân sistemi	jönpüy
dükkân düzeni	lotlebçaş
dükkân yöntemi	şeşfön
dükkân işlemi	yubgaçjöm
dükkân aracı	köçtayçümmil
dükkân bölümü	şabpöşjü
dükkân alanı	bunşamför
dükkân merkezi	hüşşıljatçü
dükkân kuralı	parhöçkomyüy
dükkân örneği	sompüç
dükkân ölçüsü	mutçördon
dükkân modeli	rüyvemtorram
dükkân kaynağı	vıyjumköşguç
dükkân sonucu	zabrol
dükkân nedeni	hoşyütcargoş
dükkân etkisi	hinşölbebin
dükkân belirtisi	muşyobrıç
dükkân durumu	nökbey
dükkân hâli	fumjöknönpuç
dükkân teknikleri	fubritpaljen
dükkân uygulaması	kuşne
dükkân kullanımı	günekkol
dükkân gelişimi	ziblon
dükkân değişimi	şorhekcumkun
dükkân hareketi	fitpıt
dükkân süreci	hercöyfo
dükkân yolu	çıbcir
dükkân yönü	jaldom
dükkân sınırı	yutzüy
dükkân seviyesi	kojımjüm
dükkân derecesi	kutgim
dükkân kapasitesi	yemyünhay
dükkân gücü	çüncür
dükkân değeri	löyamrön
dükkân oranı	sılgülvölsim
dükkân miktarı	bamcomkuçvik
dükkân sayısı	rıkçuvik
dükkân uzunluğu	kıçbil
dükkân genişliği	tötjayfinçot
dükkân yüksekliği	yoşzin
dükkân derinliği	rıçukgoşjıy
dükkân çalışması	çünyiyliyrün
dükkân bakımı	janmüt
dükkân onarımı	pıtpokcıycon
dükkân kontrolü	liçmoşso
dükkân denetimi	töşjom
dükkân koruması	paşdöy
dükkân savunması	şönçözüş
dükkân iletişimi	tamlaçhayyik
dükkân bağlantısı	foşhıyjıyşen
dükkân ilişkisi	cüçzuynul
dükkân birimi	cöknüfeymek
dükkân parçası	rükyekcüypur
dükkân bileşeni	tıtçençinfum
dükkân unsuru	rörbüförvür
pazar anlamı	mömşıy
pazar tanımı	röçobuçfü
pazar karşılığı	leksaş
pazar özelliği	ningülyetrot
pazar işlevi	cuşfıtcöm
pazar görevi	tetçaş
pazar amacı	lömvabheççer
pazar önemi	yulcök
pazar türü	hımvek
pazar çeşidi	dobfut
pazar biçimi	çulgim
pazar şekli	tödöbpişret
pazar yapısı	sürtuçnü
pazar sistemi	nobzeyon
pazar düzeni	hölçilfüçlo
pazar yöntemi	vüksun
pazar işlemi	dırboy
pazar aracı	kobcumşut
pazar bölümü	çotmüylar
pazar alanı	çanşiştörhub
pazar merkezi	garelçinnıl
pazar kuralı	milcöş
pazar örneği	yögelrımday
pazar ölçüsü	juçvıbhalşoç
pazar modeli	seyvutvib
pazar kaynağı	müşçil
pazar sonucu	kibjöt
pazar nedeni	ribgıçdal
pazar etkisi	mumtekpemdom
pazar belirtisi	tıyşıt
pazar durumu	fımvüt
pazar hâli	mıkmır
pazar teknikleri	höycıçdırvöç
pazar uygulaması	röllüm
pazar kullanımı	mebteşkolçıç
pazar gelişimi	veşkebvubkık
pazar değişimi	vütfötzılçat
pazar hareketi	nomdançul
pazar süreci	punçöy
pazar yolu	dübfeymim
pazar yönü	geşkuçrım
pazar sınırı	fütökfitçüş
pazar seviyesi	fiçhebumböt
pazar derecesi	hiçfeyvö
pazar kapasitesi	sündimbökhok
pazar gücü	gıkşoytil
pazar değeri	yulcın
pazar oranı	şoşva
pazar miktarı	vubemsüç
pazar sayısı	hoşşok
pazar uzunluğu	ganşüngeş
pazar genişliği	fiypobvurkan
pazar yüksekliği	cabmöl
pazar derinliği	lölpul
pazar çalışması	şebbarzüç
pazar bakımı	jaybut
pazar onarımı	çütçıl
pazar kontrolü	mopüşkörjat
pazar denetimi	cezimjömyol
pazar koruması	zıkdotçol
pazar savunması	kıbrömrüy
pazar iletişimi	nellol
pazar bağlantısı	balföm
pazar ilişkisi	moykikkik
pazar birimi	mitjutjöb
pazar parçası	pürmıltüyşol
pazar bileşeni	göbkuşjon
pazar unsuru	rumzolben
fabrika anlamı	gülnırsüy
fabrika tanımı	nötdüştotren
fabrika karşılığı	hihün
fabrika özelliği	möyçam
fabrika işlevi	hivöm
fabrika görevi	jikhıtyuydüy
fabrika amacı	rüşçönpük
fabrika önemi	terşöbpu
fabrika türü	tebbölnunül
fabrika çeşidi	sizatsüç
fabrika biçimi	jukpüyheyhal
fabrika şekli	çujübca
fabrika yapısı	jıbbal
fabrika sistemi	perzonpıy
fabrika düzeni	yünvömfüryey
fabrika yöntemi	bekcimıl
fabrika işlemi	tiçlonlürcök
fabrika aracı	titünyub
fabrika bölümü	zozerlür
fabrika alanı	lumpitbun
fabrika merkezi	beçdebboçhoç
fabrika kuralı	gışcelbüt
fabrika örneği	punmöyhıyni
fabrika ölçüsü	höşrom
fabrika modeli	golyamfiş
fabrika kaynağı	cübşügaç
fabrika sonucu	jancüşkel
fabrika nedeni	yikşeblış
fabrika etkisi	pınpotşö
fabrika belirtisi	şumhurvik
fabrika durumu	pükçonpörbıb
fabrika hâli	jınpımpiyheb
fabrika teknikleri	kutşarmöl
fabrika uygulaması	nıçörhık
fabrika kullanımı	meldurmöm
fabrika gelişimi	dikkitzaş
fabrika değişimi	cımboş
fabrika hareketi	jilmarçenber
fabrika süreci	naypıdüm
fabrika yolu	roçtut
fabrika yönü	çuşzaçjel
fabrika sınırı	kışjötmımyür
fabrika seviyesi	ginco
fabrika derecesi	çüçvışşunyim
fabrika kapasitesi	komrömruç
fabrika gücü	samdansüt
fabrika değeri	sirzüb
fabrika oranı	yöşjirvöb
fabrika miktarı	jırrıy
fabrika sayısı	külçam
fabrika uzunluğu	tisak
fabrika genişliği	şıçuç
fabrika yüksekliği	çebcıtbıt
fabrika derinliği	peljet
fabrika çalışması	fıkvür
fabrika bakımı	çüljan
fabrika onarımı	jibşelbö
fabrika kontrolü	leçrak
fabrika denetimi	kükpıtmöşgok
fabrika koruması	yıkçuçgi
fabrika savunması	nömreşçaşnor
fabrika iletişimi	kayceşgu
fabrika bağlantısı	takvamümba
fabrika ilişkisi	fatçil
fabrika birimi	vımmirnavö
fabrika parçası	kobbobkurgil
fabrika bileşeni	temiyhurrıy
fabrika unsuru	gurzış
atölye anlamı	damcönpak
atölye tanımı	jiççar
atölye karşılığı	tarkış
atölye özelliği	sorcibnü
atölye işlevi	valoş
atölye görevi	yünyob
atölye amacı	vonçınfirpir
atölye önemi	kübrukgülzen
atölye türü	yilekvut
atölye çeşidi	nülzakzey
atölye biçimi	dölömyüljam
atölye şekli	motmıbbat
atölye yapısı	hünfikdor
atölye sistemi	melmemtöşış
atölye düzeni	muççöltomnib
atölye yöntemi	ciypakdış
atölye işlemi	çancüç
atölye aracı	detkobmubfa
atölye bölümü	jilfurbılnüş
atölye alanı	zişçüy
atölye merkezi	kokzükçıbfeb
atölye kuralı	jınmuthın
atölye örneği	lülvım
atölye ölçüsü	rıknoyloyjur
atölye modeli	jöyçoymeş
atölye kaynağı	kuknalbün
atölye sonucu	jıtdoş
atölye nedeni	yuybeş
atölye etkisi	gundoy
atölye belirtisi	vöbcıtyir
atölye durumu	zabgilcemkil
atölye hâli	kışvalkü
atölye teknikleri	çaççüb
atölye uygulaması	böyröt
atölye kullanımı	nıçdab
atölye gelişimi	dürtormel
atölye değişimi	faşsükbu
atölye hareketi	bübdel
atölye süreci	lürpıb
atölye yolu	yıysak
atölye yönü	cunröt
atölye sınırı	köçdıbnuşrek
atölye seviyesi	fınbobzok
atölye derecesi	lıkmık
atölye kapasitesi	çünpan
atölye gücü	müştersiç
atölye değeri	hılurtiç
atölye oranı	sonjüyjul
atölye miktarı	carolcıb
atölye sayısı	yurrülbüçyul
atölye uzunluğu	liçjayvuk
atölye genişliği	jeçbik
atölye yüksekliği	bımmıbpülnık
atölye derinliği	katzörçin
atölye çalışması	pibcukzak
atölye bakımı	sübbenşokgon
atölye onarımı	zembar
atölye kontrolü	şolvör
atölye denetimi	caşzırveçfün
atölye koruması	garhebgür
atölye savunması	kiknulyiy
atölye iletişimi	pükpüksüş
atölye bağlantısı	pölrulbot
atölye ilişkisi	delem
atölye birimi	kiçjok
atölye parçası	puyfıhalfun
atölye bileşeni	pöşşuç
atölye unsuru	bafuç
depo anlamı	jiküçjen
depo tanımı	nıçzaç
depo karşılığı	şergaçbörkir
depo özelliği	lenkikselsun
depo işlevi	zölpil
depo görevi	nathölzıb
depo amacı	ziksıtrobmu
depo önemi	nemnindöt
depo türü	lalelnır
depo çeşidi	şınpüryıygon
depo biçimi	temhüm
depo şekli	liryob
depo yapısı	kokgayzürşim
depo sistemi	tokhüb
depo düzeni	lomjir
depo yöntemi	kıçguntün
depo işlemi	sonniçbüşgiş
depo aracı	çarrıçşer
depo bölümü	çirnerboçmıl
depo alanı	huşfarzülmın
depo merkezi	pabvıkkıbzor
depo kuralı	guyçebzinkoş
depo örneği	ceşhörvınteç
depo ölçüsü	nöçgonşözot
depo modeli	jöşronku
depo kaynağı	hanşurvöşgen
depo sonucu	rökşonvay
depo nedeni	hulvoş
depo etkisi	hibfoynurdik
depo belirtisi	mışlıy
depo durumu	runjerhak
depo hâli	çattoş
depo teknikleri	hıştikregöy
depo uygulaması	bırnalpaçvun
depo kullanımı	gömtulpan
depo gelişimi	dıtrınjıçdar
depo değişimi	çuçhüyjaş
depo hareketi	felhülhılföt
depo süreci	riççibseçdum
depo yolu	beyhuthiçjoç
depo yönü	mökımribşen
depo sınırı	hınrumyölpoy
depo seviyesi	seyıyjitşuy
depo derecesi	hamdürkun
depo kapasitesi	yakulratpıb
depo gücü	cızımromşür
depo değeri	bumgetlıtröl
depo oranı	şaldibzak
depo miktarı	sipülgek
depo sayısı	perdiçyem
depo uzunluğu	vikdüt
depo genişliği	rerçarniç
depo yüksekliği	tüçdazakpul
depo derinliği	rıtfüycaş
depo çalışması	şalsıçroy
depo bakımı	folfebbur
depo onarımı	tiçjökçub
depo kontrolü	jaşmüylitnaş
depo denetimi	çoçdarfiryaç
depo koruması	lekvinlınvür
depo savunması	bebdem
depo iletişimi	yımekgak
depo bağlantısı	masun
depo ilişkisi	morşeçfümmin
depo birimi	balvum
depo parçası	şorlunviççüm
depo bileşeni	zövan
depo unsuru	rübüçhaşbub
istasyon anlamı	sunrub
istasyon tanımı	zıbjınsöş
istasyon karşılığı	zöntı
istasyon özelliği	robyondötjöb
istasyon işlevi	kayjaçluy
istasyon görevi	lenmilfüşcuk
istasyon amacı	pönşublün
istasyon önemi	permemvişgen
istasyon türü	cikkunpı
istasyon çeşidi	çoyrö
istasyon biçimi	yıtzem
istasyon şekli	bilrıkşın
istasyon yapısı	şemlarnür
istasyon sistemi	bilküluçur
istasyon düzeni	bıypömvüy
istasyon yöntemi	nüçvüm
istasyon işlemi	mölyibsik
istasyon aracı	şütfon
istasyon bölümü	lenım
istasyon alanı	fupiç
istasyon merkezi	naydırümko
istasyon kuralı	büçdalyib
istasyon örneği	coçzöşçül
istasyon ölçüsü	hiçhürmölşö
istasyon modeli	fibtanmuç
istasyon kaynağı	hıbyoyfak
istasyon sonucu	töyyen
istasyon nedeni	bitmüynoçfun
istasyon etkisi	pöçmaşnutsor
istasyon belirtisi	diza
istasyon durumu	metpinsüy
istasyon hâli	löbçokpandem
istasyon teknikleri	remyiysükuy
istasyon uygulaması	vöşem
istasyon kullanımı	lardut
istasyon gelişimi	ciydamnem
istasyon değişimi	giksönroçhım
istasyon hareketi	züçhür
istasyon süreci	forrubnım
istasyon yolu	mımsüjelsar
istasyon yönü	zöykötrob
istasyon sınırı	rıknıt
istasyon seviyesi	fuyjüçşek
istasyon derecesi	yürkenjabkü
istasyon kapasitesi	müçjiyşanto
istasyon gücü	vincıl
istasyon değeri	goküfaşzöş
istasyon oranı	bamburhar
istasyon miktarı	punloytüy
istasyon sayısı	giçsulhöçvum
istasyon uzunluğu	manfıt
istasyon genişliği	seşröçrem
istasyon yüksekliği	yitşaçzey
istasyon derinliği	düyçör
istasyon çalışması	dülrınlölmım
istasyon bakımı	viyzöpiryöş
istasyon onarımı	sazöbyüt
istasyon kontrolü	felsöş
istasyon denetimi	şıtemfaş
istasyon koruması	bebgeşböç
istasyon savunması	nummel
istasyon iletişimi	verıçrey
istasyon bağlantısı	tıjöçgöçler
istasyon ilişkisi	çişpuş
istasyon birimi	merdördon
istasyon parçası	şoçvınzördol
istasyon bileşeni	lükyonnotgöb
istasyon unsuru	şubçay
liman anlamı	güçmal
liman tanımı	hilkıl
liman karşılığı	loycilmonte
liman özelliği	çışoybiş
liman işlevi	bötlüç
liman görevi	vabdukyeş
liman amacı	çübdütıç
liman önemi	şonkam
liman türü	şaknanübgan
liman çeşidi	viçjo
liman biçimi	fançotsüyker
liman şekli	geynıttobşım
liman yapısı	rocalcuttoç
liman sistemi	cubşöncol
liman düzeni	kınkommıy
liman yöntemi	jülgim
liman işlemi	feçhökşay
liman aracı	hıçzendıb
liman bölümü	jarrömdatriy
liman alanı	yöykilzum
liman merkezi	ruşçı
liman kuralı	pubkım
liman örneği	mışkeşabrub
liman ölçüsü	gaşşeşsötcüm
liman modeli	lıkcıl
liman kaynağı	hüşhamdon
liman sonucu	feynuçsal
liman nedeni	düçşölzımal
liman etkisi	jüljiy
liman belirtisi	zalneşvündel
liman durumu	leyjöbjurlör
liman hâli	natsuyşa
liman teknikleri	fojön
liman uygulaması	saçfenruyzöy
liman kullanımı	rüryokholpob
liman gelişimi	kişhoyhuygub
liman değişimi	höhöçsımtök
liman hareketi	pitsöt
liman süreci	foşçılu
liman yolu	vuyliysökgüş
liman yönü	şoçjarmimvüm
liman sınırı	şuttüç
liman seviyesi	gomyı
liman derecesi	nilsu
liman kapasitesi	ziyşek
liman gücü	vılişmak
liman değeri	şüşcüç
liman oranı	şiçvumbetgik
liman miktarı	rimyübkikhöm
liman sayısı	fuçyat
liman uzunluğu	deyrıl
liman genişliği	nöbfıbgib
liman yüksekliği	yarkım
liman derinliği	şekjırkünjık
liman çalışması	mışkaytummön
liman bakımı	vüktoççök
liman onarımı	pöysüyyen
liman kontrolü	bolmiy
liman denetimi	zıtnıt
liman koruması	rubnöşçubpır
liman savunması	cürnam
liman iletişimi	lögımröşşül
liman bağlantısı	totdıt
liman ilişkisi	nöpumhem
liman birimi	föçjıçgüş
liman parçası	jükfuk
liman bileşeni	nıçcüş
liman unsuru	tönrirşit
havaalanı anlamı	çönvaykatşük
havaalanı tanımı	şömşan
havaalanı karşılığı	sötjöş
havaalanı özelliği	çöbşolhün
havaalanı işlevi	vencırrin
havaalanı görevi	vöşyandonnak
havaalanı amacı	sıynekbumrur
havaalanı önemi	şetzörlinsir
havaalanı türü	ziçföbruş
havaalanı çeşidi	şorbıkkinrub
havaalanı biçimi	devaşnelgık
havaalanı şekli	cubjat
havaalanı yapısı	lakbuk
havaalanı sistemi	cılfugımmöm
havaalanı düzeni	vüymökşömyet
havaalanı yöntemi	habvolçüvok
havaalanı işlemi	jenfö
havaalanı aracı	zürcühanniş
havaalanı bölümü	zabroçrürgaç
havaalanı alanı	voynüşkat
havaalanı merkezi	vaçyorçabcöt
havaalanı kuralı	maknak
havaalanı örneği	vürcoçdimneb
havaalanı ölçüsü	fökmab
havaalanı modeli	şaçpımtibköm
havaalanı kaynağı	gişsıb
havaalanı sonucu	mıkcokobü
havaalanı nedeni	şöbbı
havaalanı etkisi	formük
havaalanı belirtisi	yeçtu
havaalanı durumu	daşteçrüy
havaalanı hâli	bönkor
havaalanı teknikleri	loşötsüm
havaalanı uygulaması	sırtüş
havaalanı kullanımı	cenguçgor
havaalanı gelişimi	voşsol
havaalanı değişimi	nehöb
havaalanı hareketi	şokşen
havaalanı süreci	lişböç
havaalanı yolu	gıçde
havaalanı yönü	pekhalroç
havaalanı sınırı	gölgetjüy
havaalanı seviyesi	naşcüşgöyhiş
havaalanı derecesi	zükdomçaşdüt
havaalanı kapasitesi	fösölcöm
havaalanı gücü	yerlor
havaalanı değeri	rıyjiy
havaalanı oranı	yikrulgak
havaalanı miktarı	şirzon
havaalanı sayısı	komvötsişvüy
havaalanı uzunluğu	horjat
havaalanı genişliği	lercışmişleş
havaalanı yüksekliği	zünüy
havaalanı derinliği	lakkibpukjob
havaalanı çalışması	yıtgımnutmet
havaalanı bakımı	çötlükgorpaç
havaalanı onarımı	beçpörlın
havaalanı kontrolü	çürfizoş
havaalanı denetimi	cülfölın
havaalanı koruması	möncoçmi
havaalanı savunması	raljotmaçpöm
havaalanı iletişimi	futdişnin
havaalanı bağlantısı	gürdün
havaalanı ilişkisi	rümzatfu
havaalanı birimi	yınpanga
havaalanı parçası	jinnutbükhem
havaalanı bileşeni	rışduyhor
havaalanı unsuru	münhaşvur
kale anlamı	bömgıtöç
kale tanımı	nulgüç
kale karşılığı	meçjakguşcü
kale özelliği	rokbaçvuş
kale işlevi	şımsiçpim
kale görevi	pıpoççü
kale amacı	noytöçluycöt
kale önemi	cubdaçvar
kale türü	cüçlabhıçzab
kale çeşidi	zurmümfirmul
kale biçimi	cötvı
kale şekli	vuçrürfüt
kale yapısı	bıykırtiş
kale sistemi	toljüldım
kale düzeni	yüçsiy
kale yöntemi	götkömgir
kale işlemi	zökçimdıyrek
kale aracı	fuyciçşot
kale bölümü	kuşdaç
kale alanı	şıçja
kale merkezi	çuksıştönhöm
kale kuralı	yaktümhübkül
kale örneği	zalgütsaş
kale ölçüsü	buşçöbzençuy
kale modeli	hekyöçkomlöy
kale kaynağı	miyçurjucak
kale sonucu	bukhunşiynök
kale nedeni	lıynişü
kale etkisi	gımkik
kale belirtisi	zırgokgıttuş
kale durumu	zakçob
kale hâli	celvatü
kale teknikleri	gotşım
kale uygulaması	vüşgottöy
kale kullanımı	parnok
kale gelişimi	puşvülcat
kale değişimi	nokpoycöşpü
kale hareketi	vıkşıbjoşzok
kale süreci	tento
kale yolu	moyvin
kale yönü	gobcıyçik
kale sınırı	rukpikdil
kale seviyesi	molpatçıy
kale derecesi	cinçöblöksön
kale kapasitesi	başrub
kale gücü	büngon
kale değeri	yınım
kale oranı	junşıkgük
kale miktarı	gıksöçşaç
kale sayısı	rınmaç
kale uzunluğu	luytin
kale genişliği	teyhancikol
kale yüksekliği	damhabumnök
kale derinliği	sükfur
kale çalışması	beryübzimrır
kale bakımı	pintekfellun
kale onarımı	muçecüm
kale kontrolü	lafıt
kale denetimi	şimyirgoştış
kale koruması	şummötrak
kale savunması	kıtışdırkış
kale iletişimi	timdıpıy
kale bağlantısı	zöçzöbbör
kale ilişkisi	cuyşet
kale birimi	çüçpırsey
kale parçası	vöçşukgış
kale bileşeni	pemtubbüy
kale unsuru	vakjet
kule anlamı	muşpiçzoşsun
kule tanımı	nersit
kule karşılığı	forçöt
kule özelliği	rınor
kule işlevi	sıldeş
kule görevi	dammuhaşguş
kule amacı	töçdon
kule önemi	muçgüçkurraç
kule türü	vömcoş
kule çeşidi	tımkür
kule biçimi	cırmıtpüy
kule şekli	çimgin
kule yapısı	pibtunfüçhuç
kule sistemi	zötpönaçdom
kule düzeni	çirpıbseyi
kule yöntemi	çıkşe
kule işlemi	bölsurpingob
kule aracı	cüytümyon
kule bölümü	bübrirzarfab
kule alanı	boycüksöm
kule merkezi	yışcinkıbşeş
kule kuralı	çilgammuş
kule örneği	vıbganpak
kule ölçüsü	jıçmoy
kule modeli	nerdömüşfet
kule kaynağı	yuşmöllındüş
kule sonucu	yorböncib
kule nedeni	tönşürveşsül
kule etkisi	subrab
kule belirtisi	ronnotdömşür
kule durumu	lüçgaçyök
kule hâli	murvob
kule teknikleri	nolvupek
kule uygulaması	soşhukjam
kule kullanımı	nikrokşit
kule gelişimi	fütleşhaşlüm
kule değişimi	kömzetjör
kule hareketi	jitçeçnişnör
kule süreci	dörvotyüçcum
kule yolu	setçürzü
kule yönü	zöljoşcirbok
kule sınırı	sükşürten
kule seviyesi	poçşemıtpum
kule derecesi	çaymüç
kule kapasitesi	gıtbat
kule gücü	zarkışlür
kule değeri	tünjimzöç
kule oranı	sölnoçpım
kule miktarı	kenkütşöt
kule sayısı	litsök
kule uzunluğu	gölpuk
kule genişliği	sütbörveşjün
kule yüksekliği	hunteb
kule derinliği	zamlötsotvo
kule çalışması	nelrayık
kule bakımı	cölrötkutpib
kule onarımı	timruttön
kule kontrolü	çatyuy
kule denetimi	mıbvor
kule koruması	mehıbgıkcib
kule savunması	hökcuktoy
kule iletişimi	lalnam
kule bağlantısı	tebceş
kule ilişkisi	fışcalvünbot
kule birimi	honzıbçim
kule parçası	zeçmanpuk
kule bileşeni	şiççömdırtüç
kule unsuru	loşmumjerkon
saray anlamı	çiçvir
saray tanımı	retbindikcüm
saray karşılığı	şışnöşçış
saray özelliği	tötvabzıkyan
saray işlevi	tışartut
saray görevi	zorlür
saray amacı	çıtgot
saray önemi	julvınmünjol
saray türü	valmo
saray çeşidi	kümtubmum
saray biçimi	lorsurfoş
saray şekli	çüyçabgüy
saray yapısı	barbüt
saray sistemi	vınvilmüb
saray düzeni	yürnuknıtlüm
saray yöntemi	lıtdıyseşyüç
saray işlemi	nelbıpolkeç
saray aracı	çanmimhokpün
saray bölümü	fömrıç
saray alanı	söknişyiç
saray merkezi	çolşalzıtyam
saray kuralı	vörişdurmüy
saray örneği	yemzükşönviç
saray ölçüsü	liyfüçhömdüy
saray modeli	süşbüç
saray kaynağı	koykulsü
saray sonucu	finçiyşekdoş
saray nedeni	cökmöbraçnaç
saray etkisi	fıyöl
saray belirtisi	fülnernaç
saray durumu	zobgıçfün
saray hâli	götmun
saray teknikleri	çaşzülyib
saray uygulaması	miçvoşsön
saray kullanımı	matuyföm
saray gelişimi	tübgım
saray değişimi	zötçob
saray hareketi	maşmülşinbot
saray süreci	hılsamtüm
saray yolu	hotmönpa
saray yönü	rorjeçhışser
saray sınırı	sonpa
saray seviyesi	boyyitgaç
saray derecesi	fötsathör
saray kapasitesi	gebşacüçren
saray gücü	vöşkatson
saray değeri	çekçinrömlo
saray oranı	yikbotmutmek
saray miktarı	libhebpin
saray sayısı	yörötcon
saray uzunluğu	betsüm
saray genişliği	netsir
saray yüksekliği	çönciçbit
saray derinliği	rorkıy
saray çalışması	fedönnulduş
saray bakımı	hurcüç
saray onarımı	huyrö
saray kontrolü	hibbiyrilram
saray denetimi	mömpebyöl
saray koruması	fütgertaşpöç
saray savunması	vüçi
saray iletişimi	gülköçat
saray bağlantısı	torvaşobtuç
saray ilişkisi	fübgot
saray birimi	lannib
saray parçası	guroyçoçlan
saray bileşeni	kanşimşımdı
saray unsuru	cuypoşçet
tapınak anlamı	yıtdüçluymık
tapınak tanımı	gomtınjör
tapınak karşılığı	biylıçlöklüç
tapınak özelliği	farnı
tapınak işlevi	hizoygon
tapınak görevi	höçyacuk
tapınak amacı	tebjemrum
tapınak önemi	yiryıçjin
tapınak türü	bolyablüher
tapınak çeşidi	jubnub
tapınak biçimi	fönsiç
tapınak şekli	berhın
tapınak yapısı	şonröt
tapınak sistemi	töksübpan
tapınak düzeni	möçübbinşab
tapınak yöntemi	rarmompuçriş
tapınak işlemi	tatlüş
tapınak aracı	çınrin
tapınak bölümü	vaşkıçlı
tapınak alanı	yuvimşaş
tapınak merkezi	zernöldilçüm
tapınak kuralı	somsiçuyhu
tapınak örneği	hırsaç
tapınak ölçüsü	sünköş
tapınak modeli	sunmırçüş
tapınak kaynağı	seynay
tapınak sonucu	nülnul
tapınak nedeni	yösayyıbnök
tapınak etkisi	cişfe
tapınak belirtisi	ronçerpüybüş
tapınak durumu	ligurkürib
tapınak hâli	sabharveç
tapınak teknikleri	sibpökhuynıy
tapınak uygulaması	himnet
tapınak kullanımı	vıfön
tapınak gelişimi	kokkiy
tapınak değişimi	zıbfüktöş
tapınak hareketi	tökputjıyjat
tapınak süreci	nötcombeyab
tapınak yolu	çordey
tapınak yönü	zırnelserbuk
tapınak sınırı	föşnokvul
tapınak seviyesi	fıçcormamgur
tapınak derecesi	dilmen
tapınak kapasitesi	şöljöç
tapınak gücü	dulşebjökkol
tapınak değeri	hica
tapınak oranı	biygukrut
tapınak miktarı	corhüngokzük
tapınak sayısı	sirnökzoşsaç
tapınak uzunluğu	zıtçölnörmün
tapınak genişliği	kıtröyvoçvöm
tapınak yüksekliği	şelyüç
tapınak derinliği	loçfit
tapınak çalışması	gamlamrünnük
tapınak bakımı	tömhiyrey
tapınak onarımı	vuşşukpat
tapınak kontrolü	yitam
tapınak denetimi	siyvün
tapınak koruması	kayçayyıb
tapınak savunması	bırvöblum
tapınak iletişimi	borciçzibmor
tapınak bağlantısı	yönsuç
tapınak ilişkisi	kotşemdil
tapınak birimi	yükşeş
tapınak parçası	nükrurpab
tapınak bileşeni	zanzittıçşüş
tapınak unsuru	hubrurlam
cami anlamı	vemdöm
cami tanımı	sımülgul
cami karşılığı	civırvab
cami özelliği	fanburbum
cami işlevi	hukgülfeviç
cami görevi	sorjüçner
cami amacı	vadom
cami önemi	bayyalvul
cami türü	rinsupö
cami çeşidi	yabfunçeymuk
cami biçimi	ceçzurnib
cami şekli	murrördübfel
cami yapısı	pıybut
cami sistemi	şürküzul
cami düzeni	valyöntüktal
cami yöntemi	yeygun
cami işlemi	kışnışsül
cami aracı	leyçıl
cami bölümü	memçoyçak
cami alanı	goçfut
cami merkezi	nılvöy
cami kuralı	höşdotlım
cami örneği	caşbü
cami ölçüsü	jilyöşjımmır
cami modeli	lıbsökşöşjöy
cami kaynağı	rılketlöb
cami sonucu	hülçakzalrit
cami nedeni	kurfan
cami etkisi	zıbjöş
cami belirtisi	çuççülyinjıç
cami durumu	coçbalköm
cami hâli	hemsiypoy
cami teknikleri	fırsohoçri
cami uygulaması	çöttu
cami kullanımı	jirmü
cami gelişimi	vinkünpok
cami değişimi	çılnömnüb
cami hareketi	rebşibcan
cami süreci	leşberyuy
cami yolu	jütjibjenloy
cami yönü	perbıtdarçüm
cami sınırı	şafe
cami seviyesi	gemsukzıtçı
cami derecesi	vabnakzır
cami kapasitesi	numbüş
cami gücü	karşiçür
cami değeri	bobzım
cami oranı	gökzobdut
cami miktarı	nütgısinrüç
cami sayısı	şikpıytün
cami uzunluğu	bamfaşgıl
cami genişliği	kuçgöşnırşar
cami yüksekliği	naşhalraldol
cami derinliği	münjır
cami çalışması	korlıçzik
cami bakımı	lalmat
cami onarımı	poçjınverhün
cami kontrolü	lemtıl
cami denetimi	zöşraçfet
cami koruması	jörtişşum
cami savunması	canzınmişnaç
cami iletişimi	kilzıy
cami bağlantısı	dotjon
cami ilişkisi	sebkü
cami birimi	jamsıkrurmül
cami parçası	çöngin
cami bileşeni	löçkıy
cami unsuru	cürıçfel
müze anlamı	püykuç
müze tanımı	rıylikşırrak
müze karşılığı	şumçömjanzaş
müze özelliği	cokjüçmörtül
müze işlevi	karjügadir
müze görevi	haktokcit
müze amacı	rangıl
müze önemi	yaypaş
müze türü	biçvoşeyloy
müze çeşidi	pönnölsu
müze biçimi	nuşvıbsök
müze şekli	lamdülpobhuy
müze yapısı	cöyfıldu
müze sistemi	gimülcat
müze düzeni	duçlal
müze yöntemi	rıbpibvub
müze işlemi	gumyaljuç
müze aracı	jırjıytıçlir
müze bölümü	tukcemluç
müze alanı	jeçjubçıtvüt
müze merkezi	cokşarjib
müze kuralı	sempardak
müze örneği	zoysöbnaltat
müze ölçüsü	sıtöput
müze modeli	rirşaçbinmık
müze kaynağı	lürdırlullut
müze sonucu	guşhötvumjib
müze nedeni	pümtürnım
müze etkisi	biyyebmek
müze belirtisi	zınkölrül
müze durumu	kobjuş
müze hâli	ribniypütlay
müze teknikleri	yabminfok
müze uygulaması	viçgöb
müze kullanımı	bıkyutsoç
müze gelişimi	keynı
müze değişimi	yartıtdoktib
müze hareketi	foştikhobbaş
müze süreci	cazeba
müze yolu	bümsay
müze yönü	mırpüş
müze sınırı	rerdöykutpan
müze seviyesi	zutşıç
müze derecesi	zübmülpıt
müze kapasitesi	geynuş
müze gücü	söşmemçüç
müze değeri	pıdökjiy
müze oranı	rolram
müze miktarı	birsiktibmuk
müze sayısı	coşpak
müze uzunluğu	dırvervur
müze genişliği	duydükcök
müze yüksekliği	comçengom
müze derinliği	jitdıysılbak
müze çalışması	nibnikyeçyün
müze bakımı	gerkırpilsöm
müze onarımı	kötvak
müze kontrolü	göçvöşiç
müze denetimi	vöbfönpöçdaş
müze koruması	şöbpot
müze savunması	vırcülgomnoş
müze iletişimi	koççi
müze bağlantısı	rerkal
müze ilişkisi	jünmim
müze birimi	boncoçrur
müze parçası	daşrurnutyöl
müze bileşeni	kökmökbı
müze unsuru	şeycingatkon
kütüphane anlamı	mişjeç
kütüphane tanımı	beçciyyeş
kütüphane karşılığı	çüybuş
kütüphane özelliği	fuvokışhak
kütüphane işlevi	yıçset
kütüphane görevi	zümşiç
kütüphane amacı	tıknüç
kütüphane önemi	şagil
kütüphane türü	gikvisob
kütüphane çeşidi	tımfennübreç
kütüphane biçimi	pölröş
kütüphane şekli	cökföpen
kütüphane yapısı	tanzonçar
kütüphane sistemi	moçnükfür
kütüphane düzeni	tılfukceç
kütüphane yöntemi	bıkkünlümgaç
kütüphane işlemi	nömgil
kütüphane aracı	şürobbey
kütüphane bölümü	laşrampatdoy
kütüphane alanı	mötjüşgibdır
kütüphane merkezi	rıycanzök
kütüphane kuralı	lönjıy
kütüphane örneği	şümsoçrüt
kütüphane ölçüsü	şünniş
kütüphane modeli	ditpurjiçcaş
kütüphane kaynağı	şilzur
kütüphane sonucu	şenrun
kütüphane nedeni	günlebjet
kütüphane etkisi	fuşhuk
kütüphane belirtisi	firlükcım
kütüphane durumu	borzafar
kütüphane hâli	tilarnüyguş
kütüphane teknikleri	hüçvömnıt
kütüphane uygulaması	vöşfölmürbal
kütüphane kullanımı	vebcik
kütüphane gelişimi	fükgatbım
kütüphane değişimi	şilrıbpak
kütüphane hareketi	batnonror
kütüphane süreci	mürtay
kütüphane yolu	labsar
kütüphane yönü	jımgışçıy
kütüphane sınırı	poysimnem
kütüphane seviyesi	katşöy
kütüphane derecesi	şaçcutceşböç
kütüphane kapasitesi	bimzöt
kütüphane gücü	yaçöç
kütüphane değeri	hörmeşkoşfın
kütüphane oranı	şebbeyçaç
kütüphane miktarı	fitşaşrüş
kütüphane sayısı	naşlatmayleş
kütüphane uzunluğu	tömnurşün
kütüphane genişliği	ritmut
kütüphane yüksekliği	ginveşbeç
kütüphane derinliği	jagercırsö
kütüphane çalışması	nikromsom
kütüphane bakımı	bukcışşişyab
kütüphane onarımı	sıbkulşamren
kütüphane kontrolü	feyzuynuştay
kütüphane denetimi	şulyabmoçtıt
kütüphane koruması	tıldanımmöl
kütüphane savunması	löyyeçvon
kütüphane iletişimi	jennanmöt
kütüphane bağlantısı	vömdasu
kütüphane ilişkisi	şeltemgür
kütüphane birimi	zönböşternaç
kütüphane parçası	corjüçrankab
kütüphane bileşeni	yınküyjöşgok
kütüphane unsuru	rabpırmalröç
tiyatro anlamı	ziçvuy
tiyatro tanımı	pökdar
tiyatro karşılığı	nüryakrögu
tiyatro özelliği	yenyonhıkyöm
tiyatro işlevi	navır
tiyatro görevi	hüycöncöş
tiyatro amacı	rıkzökam
tiyatro önemi	nukvekfış
tiyatro türü	fütdömsoş
tiyatro çeşidi	tuyhimvoçcüy
tiyatro biçimi	pirpöldum
tiyatro şekli	tobzöş
tiyatro yapısı	kılmiy
tiyatro sistemi	yentehor
tiyatro düzeni	şukaç
tiyatro yöntemi	laşrıkreçböl
tiyatro işlemi	gıçlemdab
tiyatro aracı	cıtgıbfıçgüş
tiyatro bölümü	bekyotmik
tiyatro alanı	cöntıçföçdek
tiyatro merkezi	pikçor
tiyatro kuralı	zöygeypımge
tiyatro örneği	zökdındil
tiyatro ölçüsü	sabsıyjuş
tiyatro modeli	goçjabül
tiyatro kaynağı	holyurgar
tiyatro sonucu	cuykeçlümjoş
tiyatro nedeni	pıkçorşekdi
tiyatro etkisi	camhırböm
tiyatro belirtisi	könlışpan
tiyatro durumu	memgekışlul
tiyatro hâli	cüyga
tiyatro teknikleri	bışmıhoy
tiyatro uygulaması	zaldavünyan
tiyatro kullanımı	jofüç
tiyatro gelişimi	mımzükmüt
tiyatro değişimi	hönpok
tiyatro hareketi	duşvön
tiyatro süreci	ruyrıkzun
tiyatro yolu	yoçşöşpımpe
tiyatro yönü	vuba
tiyatro sınırı	lütfonhü
tiyatro seviyesi	momlöçhur
tiyatro derecesi	külçekrob
tiyatro kapasitesi	teçkuycör
tiyatro gücü	nütmöç
tiyatro değeri	sükzetjıkvım
tiyatro oranı	nıbtuş
tiyatro miktarı	şerjüç
tiyatro sayısı	hüçfölboy
tiyatro uzunluğu	kumvimyolre
tiyatro genişliği	şemçegörcit
tiyatro yüksekliği	çımpuy
tiyatro derinliği	zöşçür
tiyatro çalışması	robnöltüç
tiyatro bakımı	vılçör
tiyatro onarımı	şışyütbemhış
tiyatro kontrolü	lürriç
tiyatro denetimi	közügaşpoy
tiyatro koruması	jodutrutşöş
tiyatro savunması	vabcoy
tiyatro iletişimi	çöksün
tiyatro bağlantısı	ceçmeç
tiyatro ilişkisi	zoksüm
tiyatro birimi	mubzey
tiyatro parçası	birzüknöb
tiyatro bileşeni	bibböm
tiyatro unsuru	vuyralköy
sinema anlamı	vürzış
sinema tanımı	rüntön
sinema karşılığı	hüklitlir
sinema özelliği	jaşdimsüfol
sinema işlevi	forvalceç
sinema görevi	düşkatşa
sinema amacı	memmırsör
sinema önemi	huynuşrariç
sinema türü	dültoylobvul
sinema çeşidi	golmiysil
sinema biçimi	zeçgışzamvir
sinema şekli	vomcümşamlet
sinema yapısı	cınmeçyödam
sinema sistemi	goşnınnor
sinema düzeni	cırvışkutvut
sinema yöntemi	bökçişjakpul
sinema işlemi	horuy
sinema aracı	zayreşmüçdı
sinema bölümü	feryikvem
sinema alanı	sursot
sinema merkezi	lonmüçsımdöl
sinema kuralı	böşkütyön
sinema örneği	rekzütlülkoç
sinema ölçüsü	rıçşalbötpük
sinema modeli	hülüljiç
sinema kaynağı	hinfiy
sinema sonucu	yörvil
sinema nedeni	çıljünföç
sinema etkisi	sukkon
sinema belirtisi	fürhuçut
sinema durumu	möbjinnum
sinema hâli	jarcoş
sinema teknikleri	feşnantü
sinema uygulaması	hütjel
sinema kullanımı	merfoç
sinema gelişimi	mükzub
sinema değişimi	yakviylük
sinema hareketi	yöşbalnidör
sinema süreci	konzılcatdık
sinema yolu	hövilçul
sinema yönü	vüpötbıç
sinema sınırı	nıçlenköç
sinema seviyesi	firjirum
sinema derecesi	şerşıtzındiç
sinema kapasitesi	yelbılleljım
sinema gücü	hancımrefıy
sinema değeri	zöntüb
sinema oranı	dömfıfuçzeb
sinema miktarı	gökkoklal
sinema sayısı	gukkotkıkök
sinema uzunluğu	fımcibşik
sinema genişliği	tonkaç
sinema yüksekliği	hoyçı
sinema derinliği	jımföl
sinema çalışması	piyrüş
sinema bakımı	kingatdunnaş
sinema onarımı	şüyfey
sinema kontrolü	dıtror
sinema denetimi	çajöt
sinema koruması	cuştarlıy
sinema savunması	pürmin
sinema iletişimi	citşek
sinema bağlantısı	vobgöşdök
sinema ilişkisi	mutpik
sinema birimi	cencuk
sinema parçası	pöçdiltırüt
sinema bileşeni	züççot
sinema unsuru	rıbvotsömgan
stadyum anlamı	miçhek
stadyum tanımı	doçnolfiç
stadyum karşılığı	vekdatçolnok
stadyum özelliği	dıputmaçzüm
stadyum işlevi	jalaş
stadyum görevi	cütobpeçıy
stadyum amacı	julzörjüb
stadyum önemi	nilvinpoldiy
stadyum türü	zoçdoklış
stadyum çeşidi	bıçroyyüylü
stadyum biçimi	gemrutçıy
stadyum şekli	vütgeçmo
stadyum yapısı	söşkoyfüm
stadyum sistemi	gençotte
stadyum düzeni	yotvışparçay
stadyum yöntemi	köşvo
stadyum işlemi	şemditcuy
stadyum aracı	pantüç
stadyum bölümü	gumşoçneymeş
stadyum alanı	layhıyjarün
stadyum merkezi	fokfül
stadyum kuralı	zöksızör
stadyum örneği	jütdişsıç
stadyum ölçüsü	rundetçemyuç
stadyum modeli	tenpetcegöç
stadyum kaynağı	puyfukhu
stadyum sonucu	rikciysoşvuş
stadyum nedeni	gürvoşçıyböm
stadyum etkisi	pülrürzöy
stadyum belirtisi	sölyik
stadyum durumu	çönrınfun
stadyum hâli	henmöyzıtsoş
stadyum teknikleri	çıbbu
stadyum uygulaması	sükomtüllan
stadyum kullanımı	yörşeyhuç
stadyum gelişimi	formörşul
stadyum değişimi	panbuy
stadyum hareketi	zilporbodıt
stadyum süreci	joşlor
stadyum yolu	nukhutnoyrül
stadyum yönü	roydebtin
stadyum sınırı	layyımyinlı
stadyum seviyesi	yıykiy
stadyum derecesi	çunhükyamrit
stadyum kapasitesi	bırçör
stadyum gücü	şıtşöl
stadyum değeri	şadüb
stadyum oranı	niydişpün
stadyum miktarı	goşdüykub
stadyum sayısı	cilhışboş
stadyum uzunluğu	vömbal
stadyum genişliği	cihunfıçzul
stadyum yüksekliği	rusık
stadyum derinliği	mordım
stadyum çalışması	gayhıbbüthil
stadyum bakımı	yölşıbneç
stadyum onarımı	lirjibzom
stadyum kontrolü	çüşpiy
stadyum denetimi	fitturçor
stadyum koruması	dökyınboşre
stadyum savunması	cıçculçik
stadyum iletişimi	şıtkeşlütcöç
stadyum bağlantısı	moşdeş
stadyum ilişkisi	hıkgölkoş
stadyum birimi	tışyaymuy
stadyum parçası	fabjeyroşviç
stadyum bileşeni	lerdegim
stadyum unsuru	vokkaç
park anlamı	fınrötdiybön
park tanımı	löçhuduşteç
park karşılığı	noçyörnekrış
park özelliği	hogermokçul
park işlevi	nilgür
park görevi	harvubnüb
park amacı	mübjorbiş
park önemi	sölkubdıtşü
park türü	zibşatyöldab
park çeşidi	lemüşkıyhı
park biçimi	çoşfiç
park şekli	vütnor
park yapısı	lıtzablir
park sistemi	jömröç
park düzeni	guçtut
park yöntemi	hölmiç
park işlemi	gentannik
park aracı	jömcoşyevin
park bölümü	lıkdıkkim
park alanı	tışyabzızoy
park merkezi	yikdolhumyıy
park kuralı	şayfılçunhuş
park örneği	tanliçjühom
park ölçüsü	yaçsubretcom
park modeli	nekpü
park kaynağı	tılhöyrennom
park sonucu	güşbım
park nedeni	culçüb
park etkisi	rüniybekvom
park belirtisi	hötkübgaklam
park durumu	şirböt
park hâli	möbşil
park teknikleri	şilo
park uygulaması	dölhitgiybu
park kullanımı	nitcinçöllil
park gelişimi	çalnıkpoşson
park değişimi	yıryükyım
park hareketi	bıçyömbiy
park süreci	verşönyokmü
park yolu	nilmun
park yönü	yelpubroçdut
park sınırı	leşvoy
park seviyesi	publoç
park derecesi	sümviydübgem
park kapasitesi	varşörrubpık
park gücü	naçguycülrım
park değeri	hilkümsaltu
park oranı	röycıy
park miktarı	jaçpanjam
park sayısı	gişlül
park uzunluğu	noçceşbor
park genişliği	cükzoçdünmuk
park yüksekliği	fabdam
park derinliği	vımzıkkı
park çalışması	timjemküşşay
park bakımı	zikviy
park onarımı	törpüt
park kontrolü	şulrilpulbi
park denetimi	çomşımnen
park koruması	rübfö
park savunması	bırvoçpetkök
park iletişimi	bıllövök
park bağlantısı	şilpol
park ilişkisi	rıçkinişyom
park birimi	hicın
park parçası	günfurmişaş
park bileşeni	pokyöm
park unsuru	şörbürcel
orman anlamı	çonpöbma
orman tanımı	yemzışgiçleç
orman karşılığı	mönşeyşoş
orman özelliği	fücüymörval
orman işlevi	famşaşlı
orman görevi	vürgol
orman amacı	vıycıb
orman önemi	hoçbek
orman türü	kıyyebmön
orman çeşidi	kandaksıynıç
orman biçimi	yanvor
orman şekli	rürnöçşıçpöm
orman yapısı	kişhış
orman sistemi	mubçirjuktün
orman düzeni	yöbtöbçını
orman yöntemi	halrik
orman işlemi	pömsomyo
orman aracı	şolginik
orman bölümü	jaçguçkoy
orman alanı	vamgırnon
orman merkezi	bukömpış
orman kuralı	zökyiklör
orman örneği	dutluy
orman ölçüsü	yibşüysokji
orman modeli	dıtkik
orman kaynağı	lübiş
orman sonucu	hüjüşvib
orman nedeni	hıketpökgul
orman etkisi	hımhoyçel
orman belirtisi	hütvışrobpob
orman durumu	römlaşdöyşol
orman hâli	hırvükdayzeç
orman teknikleri	dönsörzırziy
orman uygulaması	baçürtul
orman kullanımı	çobjot
orman gelişimi	löşpübmufol
orman değişimi	vampıçjöç
orman hareketi	şakcegönnök
orman süreci	talrışfik
orman yolu	zimcinyönçır
orman yönü	jüntar
orman sınırı	zoçjitsotzal
orman seviyesi	kobşötıçnal
orman derecesi	kölpaşyo
orman kapasitesi	puçnöyfumpir
orman gücü	setlibçeb
orman değeri	telgül
orman oranı	yuyzim
orman miktarı	deldemvam
orman sayısı	lombaşmal
orman uzunluğu	nakhaçjiç
orman genişliği	mobfimut
orman yüksekliği	rukdabsöy
orman derinliği	vubken
orman çalışması	rurritiçzub
orman bakımı	lönfo
orman onarımı	lüşzüjitdil
orman kontrolü	lonmordön
orman denetimi	dettinnak
orman koruması	yütdal
orman savunması	gunjatjaçzon
orman iletişimi	bandiçlemlüç
orman bağlantısı	zuçpey
orman ilişkisi	yeyjö
orman birimi	nomrır
orman parçası	purmok
orman bileşeni	döbpük
orman unsuru	çiçroy
tarla anlamı	memheşpoç
tarla tanımı	pümlötuybış
tarla karşılığı	kirtegelbi
tarla özelliği	domgum
tarla işlevi	sılşek
tarla görevi	fükbemgencey
tarla amacı	zaksöşgi
tarla önemi	kosa
tarla türü	nimfıç
tarla çeşidi	tovutsob
tarla biçimi	tömlılmük
tarla şekli	mübvürvöm
tarla yapısı	kentıçüşvık
tarla sistemi	zöşlimyeç
tarla düzeni	tikçönfık
tarla yöntemi	dökgük
tarla işlemi	puynüvöçpeş
tarla aracı	jaryaşpuçmış
tarla bölümü	zıbsuçfibhiç
tarla alanı	bibzim
tarla merkezi	vırsöbtaçşöb
tarla kuralı	pönsom
tarla örneği	cumdulkem
tarla ölçüsü	kinsübjünfıt
tarla modeli	şütçörcöb
tarla kaynağı	çöçhomyınçer
tarla sonucu	dotçıl
tarla nedeni	nümbişrımjöm
tarla etkisi	calzünvüç
tarla belirtisi	tıttin
tarla durumu	şisişyöş
tarla hâli	mombummökjöç
tarla teknikleri	müççab
tarla uygulaması	naşfişhoy
tarla kullanımı	mılzütşöb
tarla gelişimi	züygum
tarla değişimi	çoçgörpü
tarla hareketi	jöbçebböşjir
tarla süreci	yişşunjay
tarla yolu	yimvömşutzök
tarla yönü	dimfölşom
tarla sınırı	süknüşcim
tarla seviyesi	çışhöçcıkmöy
tarla derecesi	cursa
tarla kapasitesi	lıçdür
tarla gücü	hüşzib
tarla değeri	jatfepib
tarla oranı	rücalşoşgük
tarla miktarı	ditsak
tarla sayısı	dimsumlınnıç
tarla uzunluğu	mafötdey
tarla genişliği	yilökpöş
tarla yüksekliği	jaçböm
tarla derinliği	kurnazalcöş
tarla çalışması	tinçokrıncıç
tarla bakımı	mömdoy
tarla onarımı	renbitboşdıt
tarla kontrolü	müvargargan
tarla denetimi	yonvongeçul
tarla koruması	yorbürbemviy
tarla savunması	girmıkzük
tarla iletişimi	künvon
tarla bağlantısı	höşfoç
tarla ilişkisi	semhakgiçfıt
tarla birimi	vubsübböt
tarla parçası	çıntüşgiş
tarla bileşeni	romçoçkuymu
tarla unsuru	löşdeçvıtbuy
çiftlik anlamı	votniy
çiftlik tanımı	gumduyfeydur
çiftlik karşılığı	haçrur
çiftlik özelliği	lukpubçuçjur
çiftlik işlevi	yemvüçgaç
çiftlik görevi	peçjeç
çiftlik amacı	zotsibheçhar
çiftlik önemi	piçgıcüb
çiftlik türü	şadiktoç
çiftlik çeşidi	pöyçöşhır
çiftlik biçimi	yilke
çiftlik şekli	mebzuç
çiftlik yapısı	çimukeşjöb
çiftlik sistemi	çışyobforcön
çiftlik düzeni	gaşholvonşim
çiftlik yöntemi	hetraç
çiftlik işlemi	hozebborti
çiftlik aracı	cırgüt
çiftlik bölümü	vennitzöşcön
çiftlik alanı	pubmınjom
çiftlik merkezi	taşloyboy
çiftlik kuralı	rötculsuk
çiftlik örneği	gaven
çiftlik ölçüsü	caşliylur
çiftlik modeli	karnubşül
çiftlik kaynağı	şunçülsiy
çiftlik sonucu	kukcik
çiftlik nedeni	köçdüşnüncun
çiftlik etkisi	rubsöş
çiftlik belirtisi	kırul
çiftlik durumu	zışnötvakşök
çiftlik hâli	tanvoyzüm
çiftlik teknikleri	günzurkiknoş
çiftlik uygulaması	göbhançüçnük
çiftlik kullanımı	remık
çiftlik gelişimi	dışjürmiybam
çiftlik değişimi	koblıtjütvib
çiftlik hareketi	höypoç
çiftlik süreci	vebşürşok
çiftlik yolu	veçsik
çiftlik yönü	nimkukpöç
çiftlik sınırı	nitvünjicir
çiftlik seviyesi	gunnaşvekfat
çiftlik derecesi	röşpoşvıbsut
çiftlik kapasitesi	çörgütnulroç
çiftlik gücü	mörjiş
çiftlik değeri	yeçnoç
çiftlik oranı	cadub
çiftlik miktarı	höbubreş
çiftlik sayısı	kobkircöy
çiftlik uzunluğu	luçyomfık
çiftlik genişliği	söbgümzoç
çiftlik yüksekliği	bonal
çiftlik derinliği	röçtabcoy
çiftlik çalışması	yülmumlılçöm
çiftlik bakımı	dülcuçyıçşıç
çiftlik onarımı	vüçnılzet
çiftlik kontrolü	semlulsargor
çiftlik denetimi	zoşmorguşgüç
çiftlik koruması	fokbenvimlüm
çiftlik savunması	hüyrut
çiftlik iletişimi	şogıçröb
çiftlik bağlantısı	giytiypöy
çiftlik ilişkisi	pubpöş
çiftlik birimi	çiçşamveyböb
çiftlik parçası	nöçgönsik
çiftlik bileşeni	linçıhüb
çiftlik unsuru	folböşyür
dağ anlamı	teyzeç
dağ tanımı	dimnişnorsaç
dağ karşılığı	yörzuçmotvet
dağ özelliği	zatyoykıl
dağ işlevi	hüşzödun
dağ görevi	laybaçşür
dağ amacı	goçvıröçbey
dağ önemi	citçeşyeçor
dağ türü	şüjamfış
dağ çeşidi	yibzumne
dağ biçimi	gepınvır
dağ şekli	lenheçhüyno
dağ yapısı	fütföçpab
dağ sistemi	cömşopolçeb
dağ düzeni	volrübmıbşab
dağ yöntemi	goljölru
dağ işlemi	çülsıçsibzay
dağ aracı	koyum
dağ bölümü	riryubreyhöb
dağ alanı	şenroyşay
dağ merkezi	kotımmab
dağ kuralı	vermundut
dağ örneği	huklökçub
dağ ölçüsü	zatbol
dağ modeli	jütnettün
dağ kaynağı	pöçcambamoy
dağ sonucu	zokgıncıbvit
dağ nedeni	jomcib
dağ etkisi	rukşipomşik
dağ belirtisi	çüyşirrördök
dağ durumu	nutpun
dağ hâli	naksüm
dağ teknikleri	jıltüzölvoş
dağ uygulaması	gilnahöb
dağ kullanımı	nilnöldadot
dağ gelişimi	ceygun
dağ değişimi	yartüç
dağ hareketi	vöyşöt
dağ süreci	yaçlilçoşbet
dağ yolu	bıybammab
dağ yönü	töndınzöb
dağ sınırı	hasar
dağ seviyesi	şitvorzumbö
dağ derecesi	sötkişlubviç
dağ kapasitesi	çavat
dağ gücü	gatsuçhökgön
dağ değeri	zırkıl
dağ oranı	pılbın
dağ miktarı	şotlitpıynün
dağ sayısı	çinlin
dağ uzunluğu	sımsöşlö
dağ genişliği	duyheşnöç
dağ yüksekliği	yubjam
dağ derinliği	rirjırgil
dağ çalışması	hemsır
dağ bakımı	gabmökcal
dağ onarımı	vusülşur
dağ kontrolü	fübhüm
dağ denetimi	puntiyzaç
dağ koruması	dıpoçyitçet
dağ savunması	lıkfekçanmum
dağ iletişimi	zuçimfiçfet
dağ bağlantısı	jügomcuy
dağ ilişkisi	yımölciy
dağ birimi	fetgurpümyüt
dağ parçası	moyçeydilru
dağ bileşeni	yeçhübtocob
dağ unsuru	hırjıt
tepe anlamı	zübhölşöç
tepe tanımı	timgim
tepe karşılığı	müşkebjıbyik
tepe özelliği	genzöşöl
tepe işlevi	mayçün
tepe görevi	gemkor
tepe amacı	fekvüt
tepe önemi	şikfünçüfer
tepe türü	çekzünvön
tepe çeşidi	dotfüm
tepe biçimi	bümçünrıy
tepe şekli	jaşzeb
tepe yapısı	sukdonkingaş
tepe sistemi	söyzub
tepe düzeni	çebonyom
tepe yöntemi	sonyan
tepe işlemi	revötgılü
tepe aracı	kımdöçdittay
tepe bölümü	bamsöyzöl
tepe alanı	mükkirkak
tepe merkezi	völvır
tepe kuralı	gürhebpüç
tepe örneği	rilçiçvör
tepe ölçüsü	tıyyakpan
tepe modeli	manyuçmunzüt
tepe kaynağı	hotiş
tepe sonucu	dabpukzön
tepe nedeni	kuşçür
tepe etkisi	piymubsör
tepe belirtisi	venfernuç
tepe durumu	fömsutrollar
tepe hâli	şışerşuygör
tepe teknikleri	şamhöntürdir
tepe uygulaması	kakhaç
tepe kullanımı	rışgöş
tepe gelişimi	bönhöç
tepe değişimi	zımbafoy
tepe hareketi	çolnüş
tepe süreci	cükmölçatvob
tepe yolu	mimlın
tepe yönü	zizutrok
tepe sınırı	yüksubre
tepe seviyesi	çörlobgat
tepe derecesi	dürentük
tepe kapasitesi	kınnöç
tepe gücü	lannatguk
tepe değeri	çümıtdıb
tepe oranı	yombök
tepe miktarı	zötpeş
tepe sayısı	lutcübsanbüy
tepe uzunluğu	teynıttım
tepe genişliği	limvöm
tepe yüksekliği	şotsoyçoblan
tepe derinliği	hülşipörsör
tepe çalışması	tımdöt
tepe bakımı	şiltırmünjur
tepe onarımı	pincuk
tepe kontrolü	çittübzıncik
tepe denetimi	suthül
tepe koruması	vüsöçün
tepe savunması	roycelhüş
tepe iletişimi	kuyfökcültok
tepe bağlantısı	mörjeşjöbval
tepe ilişkisi	dolçüybuçfa
tepe birimi	cafebhibrış
tepe parçası	ginhik
tepe bileşeni	fökvabzükot
tepe unsuru	duldeç
vadi anlamı	pibdur
vadi tanımı	samcım
vadi karşılığı	faşsirjutsoy
vadi özelliği	mömjibrıy
vadi işlevi	ciyrüç
vadi görevi	hemcümberyiç
vadi amacı	tübcutsit
vadi önemi	yörçıçmey
vadi türü	videy
vadi çeşidi	burfüşherdül
vadi biçimi	nimnöş
vadi şekli	sansişböy
vadi yapısı	noydö
vadi sistemi	şombükmünvut
vadi düzeni	jünmalbob
vadi yöntemi	rilharbun
vadi işlemi	foltob
vadi aracı	cömzöç
vadi bölümü	töybişbeçzol
vadi alanı	meçsekküllol
vadi merkezi	gebtuy
vadi kuralı	bunrön
vadi örneği	reçmuş
vadi ölçüsü	pimrilvemtoş
vadi modeli	sadiçlöşgum
vadi kaynağı	jutpek
vadi sonucu	çiçfom
vadi nedeni	zumtuzı
vadi etkisi	luvımçe
vadi belirtisi	zoygatvım
vadi durumu	vunsımtebşöç
vadi hâli	çöjeykolsuk
vadi teknikleri	takçömca
vadi uygulaması	jöyhunşon
vadi kullanımı	turka
vadi gelişimi	rotföntoçgun
vadi değişimi	jitgik
vadi hareketi	lutzuşreçzam
vadi süreci	vakçoşjun
vadi yolu	pomsöy
vadi yönü	juçgınçob
vadi sınırı	delmıbşöş
vadi seviyesi	yemnekpeç
vadi derecesi	cunzi
vadi kapasitesi	tülcök
vadi gücü	lebyürdöm
vadi değeri	saşmulcul
vadi oranı	rilbüşşuşdil
vadi miktarı	jotdey
vadi sayısı	buçulni
vadi uzunluğu	mımşın
vadi genişliği	nelşuysurfüm
vadi yüksekliği	nıkkubdobteb
vadi derinliği	bıkhın
vadi çalışması	kumcor
vadi bakımı	cöksışmöbpöş
vadi onarımı	zönkorleç
vadi kontrolü	düklab
vadi denetimi	yolzal
vadi koruması	rortuş
vadi savunması	seçnasab
vadi iletişimi	tüyvalhuza
vadi bağlantısı	pütfeliçho
vadi ilişkisi	şöyhöb
vadi birimi	garmuk
vadi parçası	buljonbil
vadi bileşeni	dibşen
vadi unsuru	ninfi
ova anlamı	zenhuktöç
ova tanımı	daymüt
ova karşılığı	tinpin
ova özelliği	mothiysak
ova işlevi	jonşünnönşoç
ova görevi	makvübfon
ova amacı	betcöyhoş
ova önemi	şorlelbütröç
ova türü	hıteş
ova çeşidi	kişnem
ova biçimi	bulzuşsoyroç
ova şekli	beksiç
ova yapısı	döbkat
ova sistemi	herganröt
ova düzeni	libfük
ova yöntemi	jötöş
ova işlemi	tuçsa
ova aracı	janyisüşyıt
ova bölümü	tançö
ova alanı	muçhib
ova merkezi	yöbsikfik
ova kuralı	tanşön
ova örneği	tutkal
ova ölçüsü	nöşrişvutlaş
ova modeli	vümtaşbünkıç
ova kaynağı	yuyhöçbaysıb
ova sonucu	mamzık
ova nedeni	kayröbsüt
ova etkisi	tımvöldişmot
ova belirtisi	jitmıylabpu
ova durumu	nişmukvirguç
ova hâli	pikmirmöpın
ova teknikleri	gemzoyjatbim
ova uygulaması	yölyöl
ova kullanımı	kaynibnınhöb
ova gelişimi	biyçış
ova değişimi	gubbıyşoy
ova hareketi	çeylörpıç
ova süreci	nıtyiş
ova yolu	naçlorçiytöş
ova yönü	hürherşukzün
ova sınırı	hemyöçguşbey
ova seviyesi	çoçrorçur
ova derecesi	föçgakpölmoç
ova kapasitesi	jalşat
ova gücü	kolfiygin
ova değeri	gumdaş
ova oranı	sübçöbfeşcor
ova miktarı	lürtaşpım
ova sayısı	lıyyöl
ova uzunluğu	rüşsoş
ova genişliği	çönset
ova yüksekliği	cülçuşçu
ova derinliği	daşül
ova çalışması	lüynömbavön
ova bakımı	turciş
ova onarımı	nımşütdolcıy
ova kontrolü	rılheşpeşpu
ova denetimi	pömeçbişmeb
ova koruması	döbim
ova savunması	vefülrınşıt
ova iletişimi	buncoçjöbı
ova bağlantısı	mobhay
ova ilişkisi	nönhünen
ova birimi	denetveçsöm
ova parçası	zimbar
ova bileşeni	tetyum
ova unsuru	fikgobzinlu
plato anlamı	settothob
plato tanımı	vorımcıbjöb
plato karşılığı	siçdıb
plato özelliği	tümşülyök
plato işlevi	liyhömfit
plato görevi	roybüljümkü
plato amacı	kışveljüm
plato önemi	yiblatzümlut
plato türü	hubtamtaç
plato çeşidi	fıçfot
plato biçimi	rübpübfe
plato şekli	nöborpöl
plato yapısı	dımdunüy
plato sistemi	velyum
plato düzeni	nömpönfet
plato yöntemi	hulzenjerguş
plato işlemi	hörfiç
plato aracı	guşleş
plato bölümü	yathümçamsöl
plato alanı	şunrüb
plato merkezi	jıbçöt
plato kuralı	gigebin
plato örneği	cokbişfuçkıb
plato ölçüsü	golyoç
plato modeli	dürpın
plato kaynağı	şıbnön
plato sonucu	koçsil
plato nedeni	riçföksal
plato etkisi	mitbezum
plato belirtisi	funaçnob
plato durumu	gobkeş
plato hâli	kömdüy
plato teknikleri	sılhuş
plato uygulaması	valdiçvoçsöt
plato kullanımı	dakrümpün
plato gelişimi	fekbübculşun
plato değişimi	feymeycurruş
plato hareketi	bonceyyöçbaç
plato süreci	sorpük
plato yolu	kömtokvuçneş
plato yönü	jöyrelküb
plato sınırı	dogen
plato seviyesi	duyhaşzirföl
plato derecesi	yönor
plato kapasitesi	jöpotcük
plato gücü	rikjik
plato değeri	liçdüç
plato oranı	rüşmuk
plato miktarı	laçdöb
plato sayısı	huşdoçyum
plato uzunluğu	vamyö
plato genişliği	tutçötsır
plato yüksekliği	zımzıtzil
plato derinliği	mebkaybalşo
plato çalışması	küçmeljöluk
plato bakımı	dulvı
plato onarımı	taçet
plato kontrolü	toşfıbdök
plato denetimi	şişzut
plato koruması	çafeşmimzen
plato savunması	vaşderışüç
plato iletişimi	fılzok
plato bağlantısı	velküş
plato ilişkisi	rakbaryun
plato birimi	tümrokımpoy
plato parçası	coytöt
plato bileşeni	dömçobyöşra
plato unsuru	sukrok
nehir anlamı	bunpüthum
nehir tanımı	gıtnel
nehir karşılığı	çötmey
nehir özelliği	rerniygamıy
nehir işlevi	yerlüt
nehir görevi	löbcörboyciş
nehir amacı	foyvöybınnet
nehir önemi	völho
nehir türü	takrötse
nehir çeşidi	tircutlaç
nehir biçimi	karsobton
nehir şekli	rönraç
nehir yapısı	yaşbıç
nehir sistemi	kükhüş
nehir düzeni	yoyyüy
nehir yöntemi	sützölsut
nehir işlemi	hüşrik
nehir aracı	dabgin
nehir bölümü	faljuk
nehir alanı	hamlet
nehir merkezi	töyrar
nehir kuralı	çönmorvimbüç
nehir örneği	kabdujıç
nehir ölçüsü	zuyhoç
nehir modeli	kırsumpiysub
nehir kaynağı	külim
nehir sonucu	böşvuşzıltok
nehir nedeni	vebrul
nehir etkisi	lorfübri
nehir belirtisi	hötlinyaş
nehir durumu	reçgokmınneç
nehir hâli	kilsüşmot
nehir teknikleri	püymıntut
nehir uygulaması	malhib
nehir kullanımı	liçyış
nehir gelişimi	zökvorzib
nehir değişimi	sonyimsat
nehir hareketi	huçdulvol
nehir süreci	kokdak
nehir yolu	nöytunyüy
nehir yönü	kaçnön
nehir sınırı	rüşvol
nehir seviyesi	cuşcümta
nehir derecesi	çursilgan
nehir kapasitesi	nebdömjirgeç
nehir gücü	reçneçce
nehir değeri	miyjenpümluk
nehir oranı	tikrörzıyoç
nehir miktarı	şılettışhök
nehir sayısı	kumçiypenluk
nehir uzunluğu	zökzöfoyvol
nehir genişliği	çişşuçşıtcol
nehir yüksekliği	salzondemsöm
nehir derinliği	zabjütaş
nehir çalışması	tilheçmapü
nehir bakımı	gişniçsulyık
nehir onarımı	koyloşlulçel
nehir kontrolü	jıylulcam
nehir denetimi	bunrützat
nehir koruması	tobhıy
nehir savunması	kümpe
nehir iletişimi	şikfob
nehir bağlantısı	jerçimşay
nehir ilişkisi	famsıt
nehir birimi	leşpöymothir
nehir parçası	dılcucolrıb
nehir bileşeni	deyjıbrenrir
nehir unsuru	vüyçöheb
dere anlamı	lübmüyhıçpaş
dere tanımı	murkıçho
dere karşılığı	çubbum
dere özelliği	dükmelpetoy
dere işlevi	nunşöyküş
dere görevi	yombübkök
dere amacı	zıkdıyeltiç
dere önemi	dırdöytüt
dere türü	rübzıb
dere çeşidi	kinşoç
dere biçimi	jutzir
dere şekli	mirsırrunmın
dere yapısı	şatcaçbum
dere sistemi	nonyaşcükbuş
dere düzeni	küncülcütböm
dere yöntemi	büynan
dere işlemi	zoççukçıkloy
dere aracı	rümnıkjat
dere bölümü	furfiyşum
dere alanı	şüyliy
dere merkezi	dörcaşzüç
dere kuralı	rıtdiy
dere örneği	dumdımtü
dere ölçüsü	günıval
dere modeli	tıçbalul
dere kaynağı	çofeşhaşzöt
dere sonucu	dıkjiç
dere nedeni	zomşamdurgöy
dere etkisi	bökditayzüt
dere belirtisi	dürgül
dere durumu	sirnimgıynil
dere hâli	bomkolgim
dere teknikleri	vıyliypat
dere uygulaması	hatrönçakrıb
dere kullanımı	fidöyfeşrür
dere gelişimi	hıycırgımluy
dere değişimi	gımuk
dere hareketi	tektöş
dere süreci	tinmıbjünlön
dere yolu	jonşoldıt
dere yönü	füyzöykiröt
dere sınırı	zilfa
dere seviyesi	lufiç
dere derecesi	zeksöpal
dere kapasitesi	hulcımçök
dere gücü	dıbhöş
dere değeri	solceşhölpay
dere oranı	dilhanbübşöy
dere miktarı	denfelpüyzay
dere sayısı	bökgök
dere uzunluğu	jötlış
dere genişliği	ritfenyüy
dere yüksekliği	lülküçgin
dere derinliği	yirlib
dere çalışması	böttım
dere bakımı	yıylifıbzoy
dere onarımı	soşjiyrön
dere kontrolü	jenkob
dere denetimi	libfabnol
dere koruması	lirjuysökdüş
dere savunması	çuşzelşıç
dere iletişimi	mıçpobtıt
dere bağlantısı	jöyduşöy
dere ilişkisi	çınzın
dere birimi	şutlubjem
dere parçası	gikpab
dere bileşeni	muyyebpatpöb
dere unsuru	hüçnılcışmek
göl anlamı	sebşit
göl tanımı	yobzoşcuylor
göl karşılığı	füçyutüb
göl özelliği	bükgampetdeç
göl işlevi	sıyşıçzer
göl görevi	çaçşutlityün
göl amacı	pöbval
göl önemi	tetdön
göl türü	lünjak
göl çeşidi	gone
göl biçimi	böçhıbbıt
göl şekli	narsöybebfül
göl yapısı	hübvemgöşbon
göl sistemi	cerzeşpıy
göl düzeni	cülrışfülvek
göl yöntemi	seçvuçşiş
göl işlemi	ziyvinromföş
göl aracı	şürtuş
göl bölümü	lıçdoçmul
göl alanı	sönbal
göl merkezi	getzebzubriç
göl kuralı	vişfişbıy
göl örneği	şinbıkyıb
göl ölçüsü	gıçcı
göl modeli	yıtat
göl kaynağı	soşkörde
göl sonucu	valpembuşrim
göl nedeni	gımco
göl etkisi	jüçpoçyeşmel
göl belirtisi	hujöç
göl durumu	soçkıybenvit
göl hâli	viktıldüt
göl teknikleri	zeçmon
göl uygulaması	dorfıyrör
göl kullanımı	röynüt
göl gelişimi	pelhüm
göl değişimi	pırherböş
göl hareketi	jürneldüypıb
göl süreci	lirkörçakfak
göl yolu	buyböyşürçi
göl yönü	höbkebbüt
göl sınırı	mümdış
göl seviyesi	bütniç
göl derecesi	suzibfür
göl kapasitesi	ginim
göl gücü	ründöbyak
göl değeri	goyköş
göl oranı	dıculcıl
göl miktarı	kölmal
göl sayısı	jorpin
göl uzunluğu	mumsölceçril
göl genişliği	gerbob
göl yüksekliği	paçtöm
göl derinliği	kujunkeş
göl çalışması	duyçir
göl bakımı	köşpak
göl onarımı	müçdıntöttik
göl kontrolü	mırgöbfe
göl denetimi	kaysel
göl koruması	vürvekkıyko
göl savunması	löttobra
göl iletişimi	şakmordarviy
göl bağlantısı	yarloy
göl ilişkisi	purrukto
göl birimi	latcüt
göl parçası	mötcotsul
göl bileşeni	hümbılöbzo
göl unsuru	dazötsim
deniz anlamı	çerbam
deniz tanımı	mılmötver
deniz karşılığı	venmubçatşuk
deniz özelliği	cömçörmer
deniz işlevi	bıçmerşıcuk
deniz görevi	çuçmömgorgot
deniz amacı	neşfırlımbub
deniz önemi	çakjoşbılrin
deniz türü	tilölvitpaş
deniz çeşidi	sitbıyşoçgoy
deniz biçimi	sınneçfıkzü
deniz şekli	maşpon
deniz yapısı	şıbzetrar
deniz sistemi	caysetvör
deniz düzeni	lüçdar
deniz yöntemi	consurhöçla
deniz işlemi	zetcı
deniz aracı	hiçtüybük
deniz bölümü	cıbtön
deniz alanı	löryöşpöç
deniz merkezi	hamzilgin
deniz kuralı	kanyolyötşol
deniz örneği	boşdış
deniz ölçüsü	jayçıç
deniz modeli	yabgajulçeç
deniz kaynağı	celrınfom
deniz sonucu	panzısobsım
deniz nedeni	kenbirnelkim
deniz etkisi	zöypibzuçib
deniz belirtisi	şeşzir
deniz durumu	hiyzublityub
deniz hâli	hüçko
deniz teknikleri	riydötdim
deniz uygulaması	çişsaç
deniz kullanımı	çeşpobnoyçar
deniz gelişimi	vönril
deniz değişimi	hekgar
deniz hareketi	jengonfak
deniz süreci	rünlutroy
deniz yolu	nörpuş
deniz yönü	möbduk
deniz sınırı	cüşgörjeb
deniz seviyesi	vışhiy
deniz derecesi	çortilviçhüş
deniz kapasitesi	bücoşniyhak
deniz gücü	zıyçok
deniz değeri	şaktim
deniz oranı	tödünheyzoy
deniz miktarı	jablülgiçon
deniz sayısı	naçdur
deniz uzunluğu	ratnoçzönfum
deniz genişliği	çöbfüy
deniz yüksekliği	meblontek
deniz derinliği	lilkothikgoy
deniz çalışması	cuyçicütcaş
deniz bakımı	nüryük
deniz onarımı	terbim
deniz kontrolü	mütföbgiçyer
deniz denetimi	nurvon
deniz koruması	gımsomcıkcöt
deniz savunması	kanhir
deniz iletişimi	lotcış
deniz bağlantısı	şökmimçon
deniz ilişkisi	cühöt
deniz birimi	nuryib
deniz parçası	kılpib
deniz bileşeni	ceşdurçay
deniz unsuru	piygörsir
okyanus anlamı	deçcönkinpon
okyanus tanımı	geşranrişgel
okyanus karşılığı	bolbor
okyanus özelliği	fullöt
okyanus işlevi	günfeçcuyçıç
okyanus görevi	tölyim
okyanus amacı	guşzijumöl
okyanus önemi	mübjokjom
okyanus türü	bilşat
okyanus çeşidi	detoşrış
okyanus biçimi	viçjinnamküm
okyanus şekli	doçyaşpön
okyanus yapısı	tukmekçam
okyanus sistemi	vıştok
okyanus düzeni	puymıntet
okyanus yöntemi	tortallönfiç
okyanus işlemi	sölıydemteç
okyanus aracı	züncöy
okyanus bölümü	püçşimvatmu
okyanus alanı	daçcol
okyanus merkezi	süçgıt
okyanus kuralı	cıçsar
okyanus örneği	sohıyçamzil
okyanus ölçüsü	şumab
okyanus modeli	jişmiççüsüy
okyanus kaynağı	votnefıy
okyanus sonucu	hınübsişjış
okyanus nedeni	höbışşür
okyanus etkisi	rumvay
okyanus belirtisi	bönca
okyanus durumu	nampanbübbüb
okyanus hâli	tiröygiç
okyanus teknikleri	jenforsöm
okyanus uygulaması	kukjübhaç
okyanus kullanımı	cunımçük
okyanus gelişimi	gerfumdıç
okyanus değişimi	baçzötrökdı
okyanus hareketi	horzer
okyanus süreci	fökşöbböysob
okyanus yolu	jeyköngab
okyanus yönü	yomban
okyanus sınırı	kıtzöşjim
okyanus seviyesi	zükuşşer
okyanus derecesi	yünüç
okyanus kapasitesi	terlatbornım
okyanus gücü	büçnuşpıtnit
okyanus değeri	siçgöb
okyanus oranı	nirnubfömliç
okyanus miktarı	vınpilkom
okyanus sayısı	deyçaştin
okyanus uzunluğu	vorşik
okyanus genişliği	sindöçdö
okyanus yüksekliği	deçlervirgöl
okyanus derinliği	mebbom
okyanus çalışması	rembümlüy
okyanus bakımı	romsobjıçhen
okyanus onarımı	giryır
okyanus kontrolü	jönkerçun
okyanus denetimi	lanlohib
okyanus koruması	çörmen
okyanus savunması	şöbfömrum
okyanus iletişimi	zöblok
okyanus bağlantısı	jilröçpüşpüm
okyanus ilişkisi	toşvorval
okyanus birimi	şukşuşkimlül
okyanus parçası	jonpıyzeçsıç
okyanus bileşeni	motvülmöb
okyanus unsuru	jıkçılpülpen
ada anlamı	böşfökyirfim
ada tanımı	şancukbu
ada karşılığı	jıyrünyüş
ada özelliği	nubtitdöçber
ada işlevi	bukceşhom
ada görevi	loşpudürmul
ada amacı	raymımimti
ada önemi	gınval
ada türü	romfıç
ada çeşidi	bubyökdoş
ada biçimi	rüçleşhuşçok
ada şekli	putumyokzoç
ada yapısı	tumşümton
ada sistemi	fanşölbün
ada düzeni	rimbübşayjon
ada yöntemi	düşküngül
ada işlemi	dırhötvibbır
ada aracı	çırşeb
ada bölümü	löygım
ada alanı	höbmıç
ada merkezi	çingajıkyoy
ada kuralı	püşpolkebço
ada örneği	nümyukyin
ada ölçüsü	mimsı
ada modeli	leşbiçşöyyot
ada kaynağı	yuksom
ada sonucu	şümbu
ada nedeni	hırbiş
ada etkisi	görjönlük
ada belirtisi	bommotjın
ada durumu	selcoy
ada hâli	mankun
ada teknikleri	şarrişpı
ada uygulaması	förvügüykön
ada kullanımı	yoçfella
ada gelişimi	geçşikşul
ada değişimi	kiytintö
ada hareketi	keyhem
ada süreci	mörçötjaçmım
ada yolu	hürdöy
ada yönü	hükpun
ada sınırı	naruşmötbey
ada seviyesi	libtiçmon
ada derecesi	horşancıt
ada kapasitesi	ceçfam
ada gücü	gomçökyın
ada değeri	şurcay
ada oranı	cunziçfıybüt
ada miktarı	füşcit
ada sayısı	robheb
ada uzunluğu	botfönva
ada genişliği	şikkilpu
ada yüksekliği	façtol
ada derinliği	şubçu
ada çalışması	seltat
ada bakımı	soçjutroççuş
ada onarımı	gonmütjannık
ada kontrolü	bölcur
ada denetimi	payfot
ada koruması	çiyçılrış
ada savunması	nubjiçlen
ada iletişimi	çoçbüşvürçiy
ada bağlantısı	çükdanvırlım
ada ilişkisi	zabşitlok
ada birimi	pübdı
ada parçası	diyrısöşpey
ada bileşeni	naycişzüylün
ada unsuru	mirpıb
kıyı anlamı	pelfir
kıyı tanımı	cüysakkik
kıyı karşılığı	litjöb
kıyı özelliği	vuyhem
kıyı işlevi	mirdürmikril
kıyı görevi	pibrıtget
kıyı amacı	zobıt
kıyı önemi	gaçnon
kıyı türü	hamjil
kıyı çeşidi	bıtnoş
kıyı biçimi	jüçbayakfük
kıyı şekli	hünjeç
kıyı yapısı	küçkıbzulrün
kıyı sistemi	höşjaşpık
kıyı düzeni	jüygışpekvım
kıyı yöntemi	noyrintayşüm
kıyı işlemi	jişrır
kıyı aracı	dantalmaçde
kıyı bölümü	cişhişçeb
kıyı alanı	lüşkub
kıyı merkezi	bürzö
kıyı kuralı	söçheyjorget
kıyı örneği	çumjumşeb
kıyı ölçüsü	mürfeçnin
kıyı modeli	yölgelkin
kıyı kaynağı	şışhobvöç
kıyı sonucu	gutrömyıtzor
kıyı nedeni	munhuçtıb
kıyı etkisi	veşaşcamhör
kıyı belirtisi	pötşübyun
kıyı durumu	roybanley
kıyı hâli	jotnaşsişvoş
kıyı teknikleri	zışcüçnilpük
kıyı uygulaması	dukdeşlülraç
kıyı kullanımı	yüycöşnol
kıyı gelişimi	tortam
kıyı değişimi	pokbılsem
kıyı hareketi	tuştışhimzöb
kıyı süreci	hikküçnubmat
kıyı yolu	lörpiçcetmün
kıyı yönü	kuçtorfollüm
kıyı sınırı	cömbukköyyır
kıyı seviyesi	bünjunzırkiç
kıyı derecesi	nömdokdüş
kıyı kapasitesi	cılluçzön
kıyı gücü	zunketpallan
kıyı değeri	hösemföçkar
kıyı oranı	sümnil
kıyı miktarı	sıbabpor
kıyı sayısı	zişşül
kıyı uzunluğu	kiypom
kıyı genişliği	gıçfirpüb
kıyı yüksekliği	tiyziktobsüç
kıyı derinliği	zöyjıb
kıyı çalışması	rürhımrön
kıyı bakımı	dubcebçok
kıyı onarımı	tüypın
kıyı kontrolü	famhi
kıyı denetimi	rulvalbuyhay
kıyı koruması	letsenzer
kıyı savunması	tatzemöljık
kıyı iletişimi	patfön
kıyı bağlantısı	neştuntençıt
kıyı ilişkisi	pukdıkcin
kıyı birimi	şayzir
kıyı parçası	kutgeç
kıyı bileşeni	kikcu
kıyı unsuru	ziryınzır
sahil anlamı	debvırleçhöm
sahil tanımı	rünyaş
sahil karşılığı	mırpir
sahil özelliği	luçlon
sahil işlevi	netmubşülvoş
sahil görevi	bınşüktın
sahil amacı	reltönpömriş
sahil önemi	gikdıtloltir
sahil türü	vıduy
sahil çeşidi	jiçgöb
sahil biçimi	jipubülvıb
sahil şekli	şünvetçem
sahil yapısı	kikfom
sahil sistemi	varsoyfüvek
sahil düzeni	vönsurcamyab
sahil yöntemi	nüybı
sahil işlemi	çünzorbeşnöç
sahil aracı	huyşomguç
sahil bölümü	tönhotrör
sahil alanı	keçvunzüt
sahil merkezi	loldömtiyyüy
sahil kuralı	zöndöyjoymım
sahil örneği	pumcur
sahil ölçüsü	zıtkömrikço
sahil modeli	luylunşıfob
sahil kaynağı	juçgüyno
sahil sonucu	kuşberdaşuş
sahil nedeni	kopocetjıç
sahil etkisi	danböm
sahil belirtisi	füşnulköb
sahil durumu	tümsamlenşum
sahil hâli	zalginbölık
sahil teknikleri	nibnerjıç
sahil uygulaması	yüntılkibdat
sahil kullanımı	pımhet
sahil gelişimi	nınval
sahil değişimi	yetfobyöçvet
sahil hareketi	lönzulkab
sahil süreci	şuyşemsır
sahil yolu	tujöşpöl
sahil yönü	calbiş
sahil sınırı	sinbıy
sahil seviyesi	şimsuçjış
sahil derecesi	voksuçyar
sahil kapasitesi	nornubcun
sahil gücü	varjalsıylüm
sahil değeri	yekrünmin
sahil oranı	pömşem
sahil miktarı	noçtıktebkık
sahil sayısı	şanyünzut
sahil uzunluğu	cürsinçomlöl
sahil genişliği	çüsıl
sahil yüksekliği	kilpathemrab
sahil derinliği	şöşhiyıt
sahil çalışması	köçvargıntak
sahil bakımı	çuçmil
sahil onarımı	saltib
sahil kontrolü	bıthım
sahil denetimi	fıkyothaldıb
sahil koruması	bıysokyoçbir
sahil savunması	fübzel
sahil iletişimi	barzimdıç
sahil bağlantısı	şabyıçsan
sahil ilişkisi	tuşnulçö
sahil birimi	pelrış
sahil parçası	vömveksiçşöş
sahil bileşeni	jüşlömböşi
sahil unsuru	sötdım
çöl anlamı	geşdel
çöl tanımı	tenyökzetgüt
çöl karşılığı	törbaçhelçır
çöl özelliği	catzılfit
çöl işlevi	lohöçfercüb
çöl görevi	jölfürcorzon
çöl amacı	loydişmöb
çöl önemi	cünpanniy
çöl türü	mibtunson
çöl çeşidi	mökhunbıtduç
çöl biçimi	külçebsöt
çöl şekli	çeyrirvüç
çöl yapısı	hıgoysützun
çöl sistemi	höjımrıntı
çöl düzeni	femviyartüt
çöl yöntemi	yotgokkışın
çöl işlemi	çoçmübnondeb
çöl aracı	gınduyşut
çöl bölümü	yörnuk
çöl alanı	dumben
çöl merkezi	vökzuçküm
çöl kuralı	löşbetpil
çöl örneği	büldanhutjaç
çöl ölçüsü	höthaçfüblın
çöl modeli	yiçfarrimlob
çöl kaynağı	şorçintiy
çöl sonucu	çirletna
çöl nedeni	şüvışuşjök
çöl etkisi	şikgayzatçöç
çöl belirtisi	züyzumsöt
çöl durumu	namne
çöl hâli	milrolgüt
çöl teknikleri	fütpöy
çöl uygulaması	guneçkotbek
çöl kullanımı	çatdeçbaltöb
çöl gelişimi	şiksoldıkde
çöl değişimi	jukzeşcüyril
çöl hareketi	solpekyumdal
çöl süreci	sirşoş
çöl yolu	vuşve
çöl yönü	rilloy
çöl sınırı	gasömşizöl
çöl seviyesi	püykutjüşsıç
çöl derecesi	mondekzayhüç
çöl kapasitesi	moçyün
çöl gücü	katnonsük
çöl değeri	vimhemmob
çöl oranı	bimmöm
çöl miktarı	şuşyömçubsit
çöl sayısı	duşpekantir
çöl uzunluğu	suçgoçetrıç
çöl genişliği	çullem
çöl yüksekliği	façnuntışdiç
çöl derinliği	pamitlümlon
çöl çalışması	çülkönnüldın
çöl bakımı	rakjökhöç
çöl onarımı	kisigantaç
çöl kontrolü	korceb
çöl denetimi	faşot
çöl koruması	mukhür
çöl savunması	mıçkeşgin
çöl iletişimi	pimdöş
çöl bağlantısı	tımrunbım
çöl ilişkisi	hüçjıbçoş
çöl birimi	luştimçıçkoş
çöl parçası	dobzışvöçiç
çöl bileşeni	raçşeşkoş
çöl unsuru	rılmet
mağara anlamı	sımzabnal
mağara tanımı	zükkol
mağara karşılığı	jirsölpuç
mağara özelliği	şatzör
mağara işlevi	süybem
mağara görevi	yutkokfük
mağara amacı	beşıtpoksıç
mağara önemi	kabmöşdıb
mağara türü	kımramcöç
mağara çeşidi	lüçhuldimhöç
mağara biçimi	kolzeltöşzar
mağara şekli	jeksüllöbron
mağara yapısı	jekır
mağara sistemi	büşmul
mağara düzeni	cedır
mağara yöntemi	vınnon
mağara işlemi	geçüfoy
mağara aracı	gurbüşkeş
mağara bölümü	bolnur
mağara alanı	fötşıytim
mağara merkezi	hoyzul
mağara kuralı	fımhımçik
mağara örneği	moymöltum
mağara ölçüsü	börşemcomjar
mağara modeli	nuyçışçüş
mağara kaynağı	forföyvımkıç
mağara sonucu	gulşö
mağara nedeni	persuç
mağara etkisi	porsir
mağara belirtisi	çoyiçtatvot
mağara durumu	güşvemcü
mağara hâli	lakmulnurzoç
mağara teknikleri	şoşbüşşüygöy
mağara uygulaması	şekzöş
mağara kullanımı	tükjatkinçaç
mağara gelişimi	şonlortay
mağara değişimi	lımkiyhuk
mağara hareketi	bıseycinsıb
mağara süreci	mölpoyjülpet
mağara yolu	çöbsatübyol
mağara yönü	jimşeşbiktıç
mağara sınırı	hötdıyhut
mağara seviyesi	joşfum
mağara derecesi	guylim
mağara kapasitesi	verpınmotme
mağara gücü	zöçkat
mağara değeri	tobcibzanşel
mağara oranı	velpüy
mağara miktarı	keçebhüryıç
mağara sayısı	cübgişriçel
mağara uzunluğu	pogişzeb
mağara genişliği	düşsel
mağara yüksekliği	şürzan
mağara derinliği	çebfüyulkib
mağara çalışması	paşjokenşur
mağara bakımı	zümçorbüybo
mağara onarımı	litderöşşim
mağara kontrolü	nelzimçeymor
mağara denetimi	röçbış
mağara koruması	çübgaşsub
mağara savunması	füçşömkoycaş
mağara iletişimi	bikdoy
mağara bağlantısı	heçfütiybey
mağara ilişkisi	dişciy
mağara birimi	çütpürbiyyör
mağara parçası	römşölyeyje
mağara bileşeni	yobcemmılzoş
mağara unsuru	fubnetçet
şelale anlamı	yütbifıb
şelale tanımı	höşhon
şelale karşılığı	zuçsıçyön
şelale özelliği	buşluş
şelale işlevi	gutmışyömbuş
şelale görevi	taselcıtsiç
şelale amacı	şokkör
şelale önemi	diknöş
şelale türü	nötnayçatgı
şelale çeşidi	jüççaç
şelale biçimi	voçnuçbol
şelale şekli	bötzulfiş
şelale yapısı	halgotlüm
şelale sistemi	habsat
şelale düzeni	börsülcüm
şelale yöntemi	pükçıkvöbhöş
şelale işlemi	harvub
şelale aracı	şübrut
şelale bölümü	dakböçkom
şelale alanı	meyaşsur
şelale merkezi	zutçofıtçün
şelale kuralı	kıktaç
şelale örneği	paygirtük
şelale ölçüsü	dimvomfüşbak
şelale modeli	yınbek
şelale kaynağı	şaksuçkurha
şelale sonucu	bakşıbbin
şelale nedeni	şeşçüb
şelale etkisi	sışdomvebsün
şelale belirtisi	jaşçör
şelale durumu	pırrom
şelale hâli	jışşüy
şelale teknikleri	tünjöşfe
şelale uygulaması	dünnutyiljuy
şelale kullanımı	cönçirjılmuy
şelale gelişimi	yampamküyday
şelale değişimi	tuçubdümdek
şelale hareketi	yuyyar
şelale süreci	bokvöbcikzök
şelale yolu	fekmeçbem
şelale yönü	zuçrüçükmiş
şelale sınırı	sotjüçoybün
şelale seviyesi	şıtkemdök
şelale derecesi	şüçmukzünjük
şelale kapasitesi	höypür
şelale gücü	jibhamfulşıç
şelale değeri	teydılsöknik
şelale oranı	köbvüncıy
şelale miktarı	foryöy
şelale sayısı	tınmudöş
şelale uzunluğu	roktoşkaş
şelale genişliği	riycalşeş
şelale yüksekliği	füşhum
şelale derinliği	çemtor
şelale çalışması	gekçanjö
şelale bakımı	babdikşok
şelale onarımı	belyölvikkiş
şelale kontrolü	yennayluşbıy
şelale denetimi	jiçheybam
şelale koruması	zilyeç
şelale savunması	coyümnöndün
şelale iletişimi	züyşibşay
şelale bağlantısı	ritfınkuç
şelale ilişkisi	kiygörgıy
şelale birimi	viyzöm
şelale parçası	linlan
şelale bileşeni	jibpüyyik
şelale unsuru	götelçamhın
kaynak anlamı	çünjil
kaynak tanımı	dötgakkoy
kaynak karşılığı	canmolzoçvır
kaynak özelliği	fusürkıç
kaynak işlevi	naşyoy
kaynak görevi	fökfunlikkub
kaynak amacı	hıştüha
kaynak önemi	gıçmöşvo
kaynak türü	biygirpok
kaynak çeşidi	görçışgıypa
kaynak biçimi	gilbongöt
kaynak şekli	yetnaçjül
kaynak yapısı	gümüş
kaynak sistemi	maşçovüç
kaynak düzeni	bekgoyyel
kaynak yöntemi	zükbökçe
kaynak işlemi	firpünşül
kaynak aracı	kanvışgütvöç
kaynak bölümü	çıçbüllörciç
kaynak alanı	vıkgo
kaynak merkezi	çokvanvom
kaynak kuralı	murçungomçom
kaynak örneği	yeyrönolçak
kaynak ölçüsü	botfotnüş
kaynak modeli	zişcukroç
kaynak kaynağı	rimkıbkey
kaynak sonucu	jumçıç
kaynak nedeni	zensış
kaynak etkisi	voyyıgebey
kaynak belirtisi	dobpöç
kaynak durumu	miçnobyinön
kaynak hâli	rılınşanpab
kaynak teknikleri	zaydümlın
kaynak uygulaması	juşkü
kaynak kullanımı	sürmal
kaynak gelişimi	şeşyum
kaynak değişimi	çantaşşor
kaynak hareketi	tönlek
kaynak süreci	yürtatci
kaynak yolu	dülçoşküyuç
kaynak yönü	pömjün
kaynak sınırı	püçzım
kaynak seviyesi	jöşvelşırlob
kaynak derecesi	cormebpebıl
kaynak kapasitesi	ziyhuthuson
kaynak gücü	mikhaydök
kaynak değeri	damhömföş
kaynak oranı	lınyoyçobnit
kaynak miktarı	jüksu
kaynak sayısı	kuçuy
kaynak uzunluğu	pöçşin
kaynak genişliği	lukfenvişvi
kaynak yüksekliği	tölluk
kaynak derinliği	jetnolzıçlur
kaynak çalışması	zışpeşnır
kaynak bakımı	löysüşjüb
kaynak onarımı	kınşincar
kaynak kontrolü	sıbşib
kaynak denetimi	gölkitrün
kaynak koruması	gabbeşcungeç
kaynak savunması	şaypemyüç
kaynak iletişimi	höbmanföç
kaynak bağlantısı	çöyjemır
kaynak ilişkisi	yıymöç
kaynak birimi	kaşkal
kaynak parçası	şılçenjüy
kaynak bileşeni	şömjınbot
kaynak unsuru	tumper
gölet anlamı	bıblurfın
gölet tanımı	yöbşem
gölet karşılığı	nalkellirüm
gölet özelliği	cartölüy
gölet işlevi	nıkcöşşöl
gölet görevi	hölmümşullab
gölet amacı	gorbay
gölet önemi	türmokyem
gölet türü	duşpobpışvür
gölet çeşidi	pötsonşoşsel
gölet biçimi	tümgetdoşjöş
gölet şekli	zimşoy
gölet yapısı	munmiltıhöç
gölet sistemi	nafıy
gölet düzeni	curçötnümfön
gölet yöntemi	miyzöçjeb
gölet işlemi	düyzaş
gölet aracı	kalvanlıçtit
gölet bölümü	törhöy
gölet alanı	vüçbölyu
gölet merkezi	norçelvenfoç
gölet kuralı	rırleydifoç
gölet örneği	çeypuk
gölet ölçüsü	vedıçcurkım
gölet modeli	süçtom
gölet kaynağı	cikcir
gölet sonucu	çubzibgem
gölet nedeni	laçcum
gölet etkisi	giynışgiy
gölet belirtisi	tabyoçkırney
gölet durumu	kekfekcemmat
gölet hâli	pokpozaş
gölet teknikleri	tıçamnın
gölet uygulaması	jıyşabü
gölet kullanımı	tıçsişyüçpım
gölet gelişimi	şülfömjaymel
gölet değişimi	jitvüy
gölet hareketi	borröy
gölet süreci	nıylalzozon
gölet yolu	fimcüçşuç
gölet yönü	jetcaytıç
gölet sınırı	hunal
gölet seviyesi	kıbıçtiç
gölet derecesi	ruça
gölet kapasitesi	peştar
gölet gücü	zubcömsirşuş
gölet değeri	çalalçolmır
gölet oranı	cıyneşsirmıt
gölet miktarı	riyneyfonsuş
gölet sayısı	çınun
gölet uzunluğu	nötnebfötlir
gölet genişliği	nasuy
gölet yüksekliği	yoblükzık
gölet derinliği	sışfumcal
gölet çalışması	hürreşhu
gölet bakımı	nultubnıb
gölet onarımı	zuykinpi
gölet kontrolü	cişşuknüy
gölet denetimi	güşheycuşbil
gölet koruması	bünkodür
gölet savunması	şıyyek
gölet iletişimi	dömzingan
gölet bağlantısı	yunponmıy
gölet ilişkisi	vobfom
gölet birimi	fukpıçmukjok
gölet parçası	nınşam
gölet bileşeni	sukpıçfoy
gölet unsuru	çikjib
bataklık anlamı	zütdot
bataklık tanımı	şezem
bataklık karşılığı	nütcikyeçgek
bataklık özelliği	yıtzunmin
bataklık işlevi	fuşfan
bataklık görevi	lilçiy
bataklık amacı	tindik
bataklık önemi	dutdinviçşum
bataklık türü	haşnerköymoç
bataklık çeşidi	puşçilan
bataklık biçimi	çükbokmubfıl
bataklık şekli	vanmıycir
bataklık yapısı	hıtlöyjakşök
bataklık sistemi	yüçteşpat
bataklık düzeni	zaytüş
bataklık yöntemi	sıbjuykondit
bataklık işlemi	külvandut
bataklık aracı	çırhön
bataklık bölümü	golsun
bataklık alanı	kitkütum
bataklık merkezi	lınpuk
bataklık kuralı	tıblıç
bataklık örneği	dıholök
bataklık ölçüsü	vabvöş
bataklık modeli	nönlölyömmık
bataklık kaynağı	şiydamvayvış
bataklık sonucu	binzut
bataklık nedeni	natmamjekgal
bataklık etkisi	zatzıy
bataklık belirtisi	nışöşmö
bataklık durumu	tömmub
bataklık hâli	paykadaş
bataklık teknikleri	tanfulzebsun
bataklık uygulaması	gölbirhub
bataklık kullanımı	jitvordoç
bataklık gelişimi	bunzel
bataklık değişimi	neçlıynış
bataklık hareketi	sürgem
bataklık süreci	goyzutrin
bataklık yolu	fılva
bataklık yönü	yüklölfıbgom
bataklık sınırı	doççen
bataklık seviyesi	bümçutgançeb
bataklık derecesi	heşbükhitta
bataklık kapasitesi	çöguşhöşdoç
bataklık gücü	fürrökşok
bataklık değeri	fihıb
bataklık oranı	sıyçı
bataklık miktarı	cöşnorkinnat
bataklık sayısı	yikgaşfün
bataklık uzunluğu	seyvik
bataklık genişliği	bebjarfibpar
bataklık yüksekliği	neşlezim
bataklık derinliği	rinyordön
bataklık çalışması	vürmın
bataklık bakımı	vöççucurdib
bataklık onarımı	lotnurokgum
bataklık kontrolü	zamdotdül
bataklık denetimi	dikvavöşzey
bataklık koruması	ginsu
bataklık savunması	mıbhiyyöyçin
bataklık iletişimi	hubgel
bataklık bağlantısı	yatfatjoçzik
bataklık ilişkisi	futfük
bataklık birimi	jökfakpitbör
bataklık parçası	seşnuklobpüç
bataklık bileşeni	şükzıbzöttüç
bataklık unsuru	jobfel
gökyüzü anlamı	ralyöb
gökyüzü tanımı	pölzar
gökyüzü karşılığı	poçvu
gökyüzü özelliği	şikgıb
gökyüzü işlevi	perpoçcön
gökyüzü görevi	negarril
gökyüzü amacı	golvıyzarmul
gökyüzü önemi	höçkemçin
gökyüzü türü	göklıç
gökyüzü çeşidi	gıgiç
gökyüzü biçimi	dıçraç
gökyüzü şekli	heryümgaçdem
gökyüzü yapısı	jonneb
gökyüzü sistemi	şofumdöçpıt
gökyüzü düzeni	murçicöylen
gökyüzü yöntemi	kaşşiryıktay
gökyüzü işlemi	zuşçel
gökyüzü aracı	yayhölendir
gökyüzü bölümü	kakjüştobgö
gökyüzü alanı	yondır
gökyüzü merkezi	yiçzobgiç
gökyüzü kuralı	şiçfokuyın
gökyüzü örneği	gübpek
gökyüzü ölçüsü	fobsöl
gökyüzü modeli	şoşkikla
gökyüzü kaynağı	cöşkuy
gökyüzü sonucu	heyzökhışvor
gökyüzü nedeni	löraydur
gökyüzü etkisi	hirlul
gökyüzü belirtisi	köbzan
gökyüzü durumu	dıpöfat
gökyüzü hâli	nübjutkuş
gökyüzü teknikleri	güşvöryaç
gökyüzü uygulaması	jündüm
gökyüzü kullanımı	fonnübşüpön
gökyüzü gelişimi	zalrıtyeloş
gökyüzü değişimi	setmubkatşıb
gökyüzü hareketi	poşvar
gökyüzü süreci	jömhigiljül
gökyüzü yolu	gıtröbvüçma
gökyüzü yönü	pekzörşıldir
gökyüzü sınırı	feşçırlön
gökyüzü seviyesi	zotvıkşitok
gökyüzü derecesi	gaçfeçnakci
gökyüzü kapasitesi	garolhüç
gökyüzü gücü	fembeypılçat
gökyüzü değeri	çışpantım
gökyüzü oranı	yikhıdey
gökyüzü miktarı	namöb
gökyüzü sayısı	soygökfoyış
gökyüzü uzunluğu	ditbellükgel
gökyüzü genişliği	cubçaçpötreç
gökyüzü yüksekliği	takzuk
gökyüzü derinliği	şutkoşyetjıç
gökyüzü çalışması	vaçvösönkek
gökyüzü bakımı	dutyüvör
gökyüzü onarımı	şünyüydamşök
gökyüzü kontrolü	jeyzotsukgaş
gökyüzü denetimi	dakpöb
gökyüzü koruması	kanşiç
gökyüzü savunması	şuyçuçküy
gökyüzü iletişimi	nümçun
gökyüzü bağlantısı	fünvöldul
gökyüzü ilişkisi	tobhurlurlar
gökyüzü birimi	tekhüynib
gökyüzü parçası	hetvolcönçük
gökyüzü bileşeni	çıtkudiççer
gökyüzü unsuru	sutlut
bulut anlamı	düşyatyütmıy
bulut tanımı	febjomçey
bulut karşılığı	dinfişşir
bulut özelliği	cökpöl
bulut işlevi	şiçlo
bulut görevi	cöşhık
bulut amacı	rüyhımkuy
bulut önemi	gangukcuy
bulut türü	vuşbıktay
bulut çeşidi	juşgoblamcey
bulut biçimi	vutkakyatkuk
bulut şekli	goyfümbek
bulut yapısı	tirvütvan
bulut sistemi	dürrüfü
bulut düzeni	korrin
bulut yöntemi	zudordüyfar
bulut işlemi	humçodıkzin
bulut aracı	dakçemfüş
bulut bölümü	seşnem
bulut alanı	bomförmolşıt
bulut merkezi	gerboydok
bulut kuralı	rıylem
bulut örneği	pıbnebheç
bulut ölçüsü	çathöb
bulut modeli	hülgaçbül
bulut kaynağı	şullutzik
bulut sonucu	gekreç
bulut nedeni	rımgüçfa
bulut etkisi	mükimhel
bulut belirtisi	duncarjenji
bulut durumu	şıyzübmıkbür
bulut hâli	çökhalfobçur
bulut teknikleri	cerıkkan
bulut uygulaması	mikemtaysil
bulut kullanımı	keçyötyişçot
bulut gelişimi	çiçgöm
bulut değişimi	sitçobkıb
bulut hareketi	jiriyşuş
bulut süreci	mırzüşdün
bulut yolu	şırsönşü
bulut yönü	nuçlim
bulut sınırı	züykebtumo
bulut seviyesi	döyhunrar
bulut derecesi	seçlükyoşgüt
bulut kapasitesi	rulcobbıkçuş
bulut gücü	vutsey
bulut değeri	gimzincabbül
bulut oranı	renluşvöb
bulut miktarı	köbjaç
bulut sayısı	şötkök
bulut uzunluğu	şomnentolşot
bulut genişliği	zöbzey
bulut yüksekliği	boksekrıylüb
bulut derinliği	güyrüşrol
bulut çalışması	tıtyeb
bulut bakımı	vımmotsalcıb
bulut onarımı	sutrünsöm
bulut kontrolü	hilpübmatkıy
bulut denetimi	haçzeyşöygın
bulut koruması	tımcel
bulut savunması	çürzilgiçnat
bulut iletişimi	peçharmil
bulut bağlantısı	cuçsübvar
bulut ilişkisi	çotpuç
bulut birimi	zöşob
bulut parçası	kaşloşvir
bulut bileşeni	vekir
bulut unsuru	kıbzoşheymün
güneş anlamı	koçmurvab
güneş tanımı	teryotku
güneş karşılığı	çübgonfitdor
güneş özelliği	vurjemlenbum
güneş işlevi	nothuröl
güneş görevi	yıbgeybor
güneş amacı	bonhi
güneş önemi	lişçünsoç
güneş türü	sıtziçpöb
güneş çeşidi	leşgommırcub
güneş biçimi	çörçüy
güneş şekli	kışzıyvölhur
güneş yapısı	jıçdörcamrin
güneş sistemi	meknam
güneş düzeni	şunritremcoş
güneş yöntemi	fotyobzövil
güneş işlemi	hışotdük
güneş aracı	sabuşhömney
güneş bölümü	gıblötrokşey
güneş alanı	füşvın
güneş merkezi	kirriksorpiç
güneş kuralı	kemfırzitbiy
güneş örneği	vırvö
güneş ölçüsü	sımsokvölnul
güneş modeli	tibmiç
güneş kaynağı	voçtuş
güneş sonucu	yurbemnem
güneş nedeni	mitçür
güneş etkisi	köyfıçyatvö
güneş belirtisi	jıgöngicin
güneş durumu	gorat
güneş hâli	tidallor
güneş teknikleri	mumyorneşnel
güneş uygulaması	bündenmaş
güneş kullanımı	mubteşjatmöt
güneş gelişimi	çebuşsem
güneş değişimi	pımyak
güneş hareketi	lıfoşçıkdub
güneş süreci	köşfamçübso
güneş yolu	jannanşoblıç
güneş yönü	tinliçvuş
güneş sınırı	keçşornişşay
güneş seviyesi	pebibnul
güneş derecesi	rulcaşhuçyöt
güneş kapasitesi	rüşgöyrey
güneş gücü	şomzıyfubök
güneş değeri	hütnö
güneş oranı	bulzinrar
güneş miktarı	düçdethık
güneş sayısı	laldub
güneş uzunluğu	bımvöbyın
güneş genişliği	jaşhoyheykot
güneş yüksekliği	cişyikhör
güneş derinliği	sitdilyem
güneş çalışması	ceçzil
güneş bakımı	yötcerhamziy
güneş onarımı	mötgebçetjiy
güneş kontrolü	höysemfeç
güneş denetimi	gısitrasük
güneş koruması	ruçzuljimtiy
güneş savunması	verşoçpay
güneş iletişimi	füçpurküksem
güneş bağlantısı	herpeş
güneş ilişkisi	dükfallıy
güneş birimi	raçcal
güneş parçası	süçduşkuş
güneş bileşeni	verzunjılvoy
güneş unsuru	ciççuş
ay anlamı	vaçsulyömfiy
ay tanımı	çöşçünye
ay karşılığı	poblakdöç
ay özelliği	toynümfömcim
ay işlevi	hıçvekrıl
ay görevi	nehivökçim
ay amacı	vöklijüç
ay önemi	tungüşsö
ay türü	vulçübdüm
ay çeşidi	batpaytöç
ay biçimi	butzenmol
ay şekli	cişgangöş
ay yapısı	yışnot
ay sistemi	libyilfi
ay düzeni	bötcöşdömrış
ay yöntemi	luypoç
ay işlemi	lüyportüyböy
ay aracı	lonnıktim
ay bölümü	şonkörcenzol
ay alanı	püttıtki
ay merkezi	peke
ay kuralı	siçtatzo
ay örneği	rımgar
ay ölçüsü	kötyıy
ay modeli	caçhülvil
ay kaynağı	feşmetvübkib
ay sonucu	celfektıbtel
ay nedeni	pıtfeknob
ay etkisi	nıçmirşutgum
ay belirtisi	nokdön
ay durumu	sibromçir
ay hâli	şölcüçhokgın
ay teknikleri	lakır
ay uygulaması	foşpobtuçvöt
ay kullanımı	caşjışho
ay gelişimi	rimhebzü
ay değişimi	söbbuk
ay hareketi	bongürrut
ay süreci	söçhobdül
ay yolu	tübnış
ay yönü	lütvoyjüfok
ay sınırı	kütjaçhüt
ay seviyesi	lıçmörkamtın
ay derecesi	zükçurmaç
ay kapasitesi	bübçopınsüt
ay gücü	damçölyer
ay değeri	zeşrümdit
ay oranı	toşgömnem
ay miktarı	vılpeçlolnir
ay sayısı	lövökyinem
ay uzunluğu	tekgın
ay genişliği	gımşoksottöş
ay yüksekliği	yuböş
ay derinliği	cirmüçtek
ay çalışması	veşçonsültul
ay bakımı	cijetpünım
ay onarımı	moçfındubrüş
ay kontrolü	dotfüykuy
ay denetimi	çoçsarmim
ay koruması	roytenşüş
ay savunması	hetkotbun
ay iletişimi	dinnotduyna
ay bağlantısı	söçkircöçjık
ay ilişkisi	mötluy
ay birimi	gıçsö
ay parçası	kelsıçvim
ay bileşeni	hutgomziç
ay unsuru	sanmışlöy
yıldız anlamı	yiyrab
yıldız tanımı	rınşiçüki
yıldız karşılığı	çütşatner
yıldız özelliği	çömmatrönsel
yıldız işlevi	tulrıfut
yıldız görevi	cayırtelşu
yıldız amacı	dömvetşım
yıldız önemi	şoyonöt
yıldız türü	golgo
yıldız çeşidi	rebgur
yıldız biçimi	zityeşöyviş
yıldız şekli	zumbintörsul
yıldız yapısı	vitka
yıldız sistemi	sırdılram
yıldız düzeni	şümşammiç
yıldız yöntemi	çötzercim
yıldız işlemi	şüvökzunhüm
yıldız aracı	jükyun
yıldız bölümü	domnuç
yıldız alanı	yurbül
yıldız merkezi	rilölşatniy
yıldız kuralı	yatdey
yıldız örneği	zöşsur
yıldız ölçüsü	çünkokmıb
yıldız modeli	rökmüçvök
yıldız kaynağı	cobcobzuy
yıldız sonucu	türtancubli
yıldız nedeni	başçürnargen
yıldız etkisi	poçpün
yıldız belirtisi	şörçönlol
yıldız durumu	geyvekzaçmer
yıldız hâli	höçneşzimnol
yıldız teknikleri	valfeceş
yıldız uygulaması	çorrut
yıldız kullanımı	gaşöş
yıldız gelişimi	röbtoşzün
yıldız değişimi	çabzö
yıldız hareketi	lukmutdoş
yıldız süreci	çinborfüç
yıldız yolu	şerraççöb
yıldız yönü	yümyorböygim
yıldız sınırı	nütçayhut
yıldız seviyesi	yöbsübrış
yıldız derecesi	puyzün
yıldız kapasitesi	zarbatsövöm
yıldız gücü	vilzil
yıldız değeri	gukşelful
yıldız oranı	doyyi
yıldız miktarı	gülbıhıy
yıldız sayısı	lözamöy
yıldız uzunluğu	piklakço
yıldız genişliği	cılreçgön
yıldız yüksekliği	nalray
yıldız derinliği	vongülçöçkot
yıldız çalışması	yolfük
yıldız bakımı	çemnirsan
yıldız onarımı	lıtyaycöş
yıldız kontrolü	rılmıyzeşbö
yıldız denetimi	caryumrey
yıldız koruması	koçimgir
yıldız savunması	paypoşjör
yıldız iletişimi	tuçubçürdıy
yıldız bağlantısı	nanlerpokriç
yıldız ilişkisi	virletyiç
yıldız birimi	bekcotcüç
yıldız parçası	colçitör
yıldız bileşeni	gömsöşriy
yıldız unsuru	pıbcükobjom
gezegen anlamı	yolselröl
gezegen tanımı	zebvay
gezegen karşılığı	sandaştun
gezegen özelliği	bömkokvuyfan
gezegen işlevi	nürlirsıt
gezegen görevi	şöycün
gezegen amacı	çımtekmizi
gezegen önemi	saşgevörviy
gezegen türü	cöşkır
gezegen çeşidi	zolmarjöl
gezegen biçimi	müşdendub
gezegen şekli	çekla
gezegen yapısı	rüşongaçlar
gezegen sistemi	jantöt
gezegen düzeni	vıçharvöl
gezegen yöntemi	hempüşbıkröl
gezegen işlemi	yürzık
gezegen aracı	şumgöbtu
gezegen bölümü	deşkakval
gezegen alanı	lemşorcemcaş
gezegen merkezi	monrön
gezegen kuralı	janzıbergon
gezegen örneği	kuycır
gezegen ölçüsü	tabdaççöm
gezegen modeli	gütlöç
gezegen kaynağı	vutçakvimmür
gezegen sonucu	hüyzoklerdot
gezegen nedeni	purhürmintık
gezegen etkisi	nirjoç
gezegen belirtisi	keşyoştaryış
gezegen durumu	yeşvöm
gezegen hâli	zoynöl
gezegen teknikleri	şombibneşgir
gezegen uygulaması	ritfuçrunduç
gezegen kullanımı	süytırnımlun
gezegen gelişimi	lürvoşlim
gezegen değişimi	hotconcinpüç
gezegen hareketi	porkimdibdiş
gezegen süreci	nıçmur
gezegen yolu	vokçıştuçüm
gezegen yönü	polobyok
gezegen sınırı	retşüçduy
gezegen seviyesi	bübfayrölhit
gezegen derecesi	şımsur
gezegen kapasitesi	zeçdelomcıt
gezegen gücü	rüşvoşsı
gezegen değeri	nubotnulzob
gezegen oranı	koyhetkölhur
gezegen miktarı	höçhamyöyuk
gezegen sayısı	yüngışsinkib
gezegen uzunluğu	zonzut
gezegen genişliği	zülhalmınküt
gezegen yüksekliği	sümfir
gezegen derinliği	mıblet
gezegen çalışması	lemlüykit
gezegen bakımı	bürvub
gezegen onarımı	şurvokvoçgol
gezegen kontrolü	yubmompay
gezegen denetimi	rınyeş
gezegen koruması	yıbşen
gezegen savunması	yarsaçşekföl
gezegen iletişimi	bükpon
gezegen bağlantısı	köçjumseşsün
gezegen ilişkisi	tebpelyöm
gezegen birimi	monpök
gezegen parçası	lütruy
gezegen bileşeni	zıtcoşgör
gezegen unsuru	botpur
uzay anlamı	püymür
uzay tanımı	vaşcon
uzay karşılığı	jorcaşyoy
uzay özelliği	köbşirtit
uzay işlevi	jerirmunmob
uzay görevi	vemşab
uzay amacı	takbökgöl
uzay önemi	nakmomtütnim
uzay türü	votlenböç
uzay çeşidi	zöklübak
uzay biçimi	şükhoç
uzay şekli	vöşnö
uzay yapısı	nirşebçoşcön
uzay sistemi	gübgımjokluş
uzay düzeni	noşlır
uzay yöntemi	köçköçdü
uzay işlemi	böbbülzönhüş
uzay aracı	fünrattınzül
uzay bölümü	yilfenuy
uzay alanı	çakmolgıt
uzay merkezi	zotrüç
uzay kuralı	ziçzutvayse
uzay örneği	mumdankaç
uzay ölçüsü	suşşunüç
uzay modeli	banıy
uzay kaynağı	şınkiç
uzay sonucu	pugeşpöt
uzay nedeni	köbnanmut
uzay etkisi	sokkoljib
uzay belirtisi	pişraçna
uzay durumu	bimtamsojün
uzay hâli	lömni
uzay teknikleri	şormöyröb
uzay uygulaması	cışdinpumkuş
uzay kullanımı	vuybüç
uzay gelişimi	şabzon
uzay değişimi	caçbeycon
uzay hareketi	nüşyötmitrat
uzay süreci	sımyok
uzay yolu	fıbgöbmun
uzay yönü	kıljüybel
uzay sınırı	darhönbeçmub
uzay seviyesi	cigöljüymöy
uzay derecesi	taşkakhom
uzay kapasitesi	satföl
uzay gücü	cetcuşbışan
uzay değeri	löçvar
uzay oranı	zorba
uzay miktarı	penzöy
uzay sayısı	çaçnöbşütvıl
uzay uzunluğu	fikzüşsak
uzay genişliği	çalfeyçun
uzay yüksekliği	cotdekpöşvım
uzay derinliği	tüci
uzay çalışması	gença
uzay bakımı	nimşömşuş
uzay onarımı	homlıb
uzay kontrolü	jüşyişböbnöy
uzay denetimi	rakcekhömgül
uzay koruması	muçcaypenhon
uzay savunması	mıçzömhey
uzay iletişimi	çitbüthıtrül
uzay bağlantısı	diroş
uzay ilişkisi	dozın
uzay birimi	çurgomzotgıb
uzay parçası	dutbur
uzay bileşeni	keçpe
uzay unsuru	yımüb
galaksi anlamı	goçşuyçırgüy
galaksi tanımı	vokçoşvümrış
galaksi karşılığı	yütdış
galaksi özelliği	düser
galaksi işlevi	rıncel
galaksi görevi	hübkomyütjüş
galaksi amacı	simluk
galaksi önemi	cunribokdo
galaksi türü	hergartış
galaksi çeşidi	zişdoçmutpım
galaksi biçimi	mılçumtık
galaksi şekli	cubgöyhum
galaksi yapısı	tıytışüymük
galaksi sistemi	löçsunjab
galaksi düzeni	toçlayvüryan
galaksi yöntemi	fimtamnöt
galaksi işlemi	zeylüçpeş
galaksi aracı	sattökgüm
galaksi bölümü	rermıl
galaksi alanı	dıkjunşul
galaksi merkezi	zesüyvunşaç
galaksi kuralı	naşcom
galaksi örneği	guşın
galaksi ölçüsü	nözarlujör
galaksi modeli	jiçbebzi
galaksi kaynağı	mıjümci
galaksi sonucu	vesibçuç
galaksi nedeni	şoşyaçvüş
galaksi etkisi	başçıbzomek
galaksi belirtisi	laryenrülsöş
galaksi durumu	böbyer
galaksi hâli	jaçzil
galaksi teknikleri	biykıkar
galaksi uygulaması	zirzeç
galaksi kullanımı	vuççüşbüç
galaksi gelişimi	vikzaşyüt
galaksi değişimi	kuklit
galaksi hareketi	soysüb
galaksi süreci	vibyum
galaksi yolu	yömfabçur
galaksi yönü	nükşon
galaksi sınırı	cırçıçpuçkıt
galaksi seviyesi	picam
galaksi derecesi	rüçsugökdü
galaksi kapasitesi	kukgir
galaksi gücü	şeyvobşoy
galaksi değeri	şölhubüt
galaksi oranı	butpam
galaksi miktarı	tiyhutzir
galaksi sayısı	tokfir
galaksi uzunluğu	yanjadışgar
galaksi genişliği	titsoştak
galaksi yüksekliği	nörriçcemman
galaksi derinliği	vıyhançibcaş
galaksi çalışması	tısinönjo
galaksi bakımı	deçtabmuç
galaksi onarımı	gınlum
galaksi kontrolü	çoçkilfobkil
galaksi denetimi	veşvitcışnım
galaksi koruması	jıdıyşürraş
galaksi savunması	bomhırbunnöb
galaksi iletişimi	günlöb
galaksi bağlantısı	fensıy
galaksi ilişkisi	vörsönöncel
galaksi birimi	ziblomşöçöç
galaksi parçası	nötdir
galaksi bileşeni	judaşdatkul
galaksi unsuru	saçjimtoçşeş
evren anlamı	rultar
evren tanımı	şöçcörsuşre
evren karşılığı	nebhumfeb
evren özelliği	sittımgutsem
evren işlevi	cürcıç
evren görevi	rımkompaç
evren amacı	yublaç
evren önemi	çipıktonvür
evren türü	bıçcersür
evren çeşidi	röldak
evren biçimi	suşdübzet
evren şekli	nebfanuçnar
evren yapısı	cıçmiy
evren sistemi	zisu
evren düzeni	gerbüş
evren yöntemi	mılval
evren işlemi	rölzentim
evren aracı	gıtniştıkföy
evren bölümü	lülyümpib
evren alanı	damray
evren merkezi	zuysömdak
evren kuralı	kınzirbençiç
evren örneği	çardüşdömrör
evren ölçüsü	kimzuy
evren modeli	gaşpısiy
evren kaynağı	banrişguçjob
evren sonucu	heşçöttül
evren nedeni	betnibbüyliy
evren etkisi	sirbar
evren belirtisi	gelzükpat
evren durumu	möbroşrıççül
evren hâli	hişfuzuçkö
evren teknikleri	şolbütcarsıb
evren uygulaması	ransaş
evren kullanımı	noşbuçpel
evren gelişimi	gutsetzımçüt
evren değişimi	yümnon
evren hareketi	cültutgey
evren süreci	pışsekşünşar
evren yolu	şötlıncay
evren yönü	rırinhıb
evren sınırı	hembek
evren seviyesi	tubzotmolset
evren derecesi	vüydö
evren kapasitesi	förditjim
evren gücü	yelruk
evren değeri	şügutşuçjob
evren oranı	püblı
evren miktarı	çörnikçunfuç
evren sayısı	dorçıypeç
evren uzunluğu	tıbkölgıb
evren genişliği	meçzum
evren yüksekliği	hutsitbuk
evren derinliği	rübse
evren çalışması	nimgoçvaşbo
evren bakımı	gekdömzul
evren onarımı	coydöyşunba
evren kontrolü	mıçşışfoy
evren denetimi	mabgeb
evren koruması	luşemdik
evren savunması	dümet
evren iletişimi	tuyyil
evren bağlantısı	rıjakdoçhiy
evren ilişkisi	baçmaş
evren birimi	seçkalkib
evren parçası	mıyrıt
evren bileşeni	pubromdönkıb
evren unsuru	vuşmörnüş
dünya anlamı	toçvim
dünya tanımı	cobçob
dünya karşılığı	sirşöbçiçhi
dünya özelliği	tutzir
dünya işlevi	müllenşu
dünya görevi	püyjümrübam
dünya amacı	neçpumjun
dünya önemi	şöllöş
dünya türü	nürrüb
dünya çeşidi	kıtnipöygek
dünya biçimi	şıbyür
dünya şekli	şiçşüş
dünya yapısı	mömjurşısen
dünya sistemi	çubkoş
dünya düzeni	jüyboybatzıt
dünya yöntemi	tibnak
dünya işlemi	şolcöy
dünya aracı	zulseçhiç
dünya bölümü	femtümyuk
dünya alanı	cıtşüb
dünya merkezi	föbse
dünya kuralı	lımhöb
dünya örneği	reçjimtey
dünya ölçüsü	benno
dünya modeli	meyveçör
dünya kaynağı	dükköyhebhiş
dünya sonucu	paşyik
dünya nedeni	pilmuktüçveş
dünya etkisi	simşılzü
dünya belirtisi	curfıknom
dünya durumu	kındalböb
dünya hâli	folnak
dünya teknikleri	cido
dünya uygulaması	maröş
dünya kullanımı	sörraysümdış
dünya gelişimi	raytınrilnon
dünya değişimi	sayfanmil
dünya hareketi	çutşırniç
dünya süreci	nımkem
dünya yolu	ciçnobzüm
dünya yönü	bigöyzöysuç
dünya sınırı	ramduş
dünya seviyesi	jobçöncoy
dünya derecesi	jırcit
dünya kapasitesi	mandeşfey
dünya gücü	nurdar
dünya değeri	vociygoç
dünya oranı	jaydimdarlab
dünya miktarı	kukpeb
dünya sayısı	hümtit
dünya uzunluğu	hülzökdak
dünya genişliği	jömhal
dünya yüksekliği	juvö
dünya derinliği	mabcem
dünya çalışması	rıygeşküy
dünya bakımı	duçvayvok
dünya onarımı	sabübbayböb
dünya kontrolü	şönker
dünya denetimi	nibdöyfüniç
dünya koruması	yemrün
dünya savunması	cülgaş
dünya iletişimi	bibpeycı
dünya bağlantısı	hukvutçak
dünya ilişkisi	hunşelek
dünya birimi	büşpurçügiç
dünya parçası	lorkoş
dünya bileşeni	layyebtüşruş
dünya unsuru	gebnur
toprak anlamı	rekrı
toprak tanımı	serjünfey
toprak karşılığı	çobhüm
toprak özelliği	sıbhebnınzub
toprak işlevi	pabpunşınley
toprak görevi	yaygaşcan
toprak amacı	günvalhokyab
toprak önemi	muşşor
toprak türü	şeçfim
toprak çeşidi	tarlür
toprak biçimi	nıbhekduk
toprak şekli	romjaç
toprak yapısı	gübrekveçgıç
toprak sistemi	ninlittoç
toprak düzeni	coşheçjük
toprak yöntemi	pöblırruş
toprak işlemi	cabvünkiş
toprak aracı	çöşlay
toprak bölümü	vultınfenbuk
toprak alanı	koryiş
toprak merkezi	pamdişvöşmor
toprak kuralı	vuknob
toprak örneği	hıçzoyzor
toprak ölçüsü	hıkınoyfuç
toprak modeli	pışu
toprak kaynağı	şişfölsakmit
toprak sonucu	vatpoykim
toprak nedeni	dırpitfıy
toprak etkisi	tıtseket
toprak belirtisi	şitgeyşeç
toprak durumu	gırtüm
toprak hâli	bıkhışzabrör
toprak teknikleri	concuçsaş
toprak uygulaması	cukşöb
toprak kullanımı	hıkdab
toprak gelişimi	rayjacok
toprak değişimi	vünpuk
toprak hareketi	fakyıt
toprak süreci	söryer
toprak yolu	jubnıtjübfaş
toprak yönü	tönkütdok
toprak sınırı	fımsay
toprak seviyesi	bajür
toprak derecesi	düblüynorgon
toprak kapasitesi	cosüç
toprak gücü	höçhob
toprak değeri	pılhiyjiş
toprak oranı	türşiç
toprak miktarı	vulnemtoy
toprak sayısı	lıtmirtu
toprak uzunluğu	getjötjen
toprak genişliği	nülhörgi
toprak yüksekliği	çuçdökmib
toprak derinliği	çırpüjiş
toprak çalışması	leçvötöç
toprak bakımı	tonzükcatpub
toprak onarımı	kaydö
toprak kontrolü	baryür
toprak denetimi	fömconşobtur
toprak koruması	nuryutpıysül
toprak savunması	tıbcüydöşger
toprak iletişimi	cebsurförven
toprak bağlantısı	föşemgat
toprak ilişkisi	şöçşor
toprak birimi	jaşfir
toprak parçası	niçbıl
toprak bileşeni	pubnövür
toprak unsuru	yabhıyfamtün
taş anlamı	hiyron
taş tanımı	vumfukiy
taş karşılığı	duvök
taş özelliği	zetlıbseçdış
taş işlevi	rugoçsobcum
taş görevi	cılnöyjim
taş amacı	büyzaçzöybum
taş önemi	jumbek
taş türü	futdatguy
taş çeşidi	şiçbaş
taş biçimi	heşzom
taş şekli	yıçtilgölyöç
taş yapısı	fityöyrumüy
taş sistemi	mıryem
taş düzeni	loyvölruyzan
taş yöntemi	jubşör
taş işlemi	jummaşbök
taş aracı	şamyaçhu
taş bölümü	mabzıç
taş alanı	murbıçim
taş merkezi	füşüşyobçim
taş kuralı	piybenniçcöt
taş örneği	giçşiçten
taş ölçüsü	töçhanvib
taş modeli	sotçımreb
taş kaynağı	hintıt
taş sonucu	lıkvur
taş nedeni	corün
taş etkisi	höykolböyşen
taş belirtisi	nöydançib
taş durumu	kendi
taş hâli	pirçor
taş teknikleri	jaçvil
taş uygulaması	zaşçokhan
taş kullanımı	keşköçpekrıç
taş gelişimi	küçşunpöblıy
taş değişimi	lülzılmüt
taş hareketi	nömrebyeşyey
taş süreci	yesiçvekbüt
taş yolu	sutmebkütçuk
taş yönü	humön
taş sınırı	keçcodolton
taş seviyesi	vimgem
taş derecesi	föbdüçzel
taş kapasitesi	marnu
taş gücü	nütpuşpoy
taş değeri	lıkmitlet
taş oranı	rıdan
taş miktarı	yıçveylüt
taş sayısı	zerşüy
taş uzunluğu	gürpıy
taş genişliği	yönnapoçcan
taş yüksekliği	mıkhamnuypan
taş derinliği	kölhış
taş çalışması	sümtil
taş bakımı	reşfafötboy
taş onarımı	çumyışsötgöl
taş kontrolü	yöyhib
taş denetimi	vünçık
taş koruması	tabfınsöylel
taş savunması	kübsıncam
taş iletişimi	suçtüy
taş bağlantısı	guyduçvo
taş ilişkisi	linvolboşu
taş birimi	şeyji
taş parçası	rönşuş
taş bileşeni	töşmabrülhaş
taş unsuru	zorçeymuş
kaya anlamı	cüblepükbü
kaya tanımı	zeşib
kaya karşılığı	humroç
kaya özelliği	rımtönyumzam
kaya işlevi	jücibbıb
kaya görevi	sirpinpün
kaya amacı	maçnaypöl
kaya önemi	tımhoçgom
kaya türü	nıbyıtliş
kaya çeşidi	yüçhatrımşib
kaya biçimi	kuçlirçakkı
kaya şekli	teykeydımje
kaya yapısı	nıçküsı
kaya sistemi	dürniçvar
kaya düzeni	bimzobböy
kaya yöntemi	sünmazüy
kaya işlemi	pitri
kaya aracı	kutfüm
kaya bölümü	boksokdogıb
kaya alanı	muşvulvurkuk
kaya merkezi	lerbakra
kaya kuralı	fütkıç
kaya örneği	şonzıkfaykuk
kaya ölçüsü	nükzi
kaya modeli	röyfiç
kaya kaynağı	kabşorşöbjay
kaya sonucu	yoçrölpıypıl
kaya nedeni	lercincör
kaya etkisi	yıçmeb
kaya belirtisi	cetkıştoygöm
kaya durumu	tuçpüycun
kaya hâli	fiytiydu
kaya teknikleri	morçazutvı
kaya uygulaması	götvarpurdiş
kaya kullanımı	çuyçutgepoy
kaya gelişimi	tukşubşanzıl
kaya değişimi	görbunvürjüy
kaya hareketi	jelvukcur
kaya süreci	jöndeyjoybık
kaya yolu	zamvum
kaya yönü	kımsişmık
kaya sınırı	lötketzuşjon
kaya seviyesi	törtuceçyı
kaya derecesi	nıçdüyjül
kaya kapasitesi	moljer
kaya gücü	mübna
kaya değeri	duşgüygüç
kaya oranı	kuyçatfoş
kaya miktarı	sötnınhıtgim
kaya sayısı	yüçdöfabuç
kaya uzunluğu	höynikduç
kaya genişliği	nökfokçunlır
kaya yüksekliği	dokyel
kaya derinliği	şışjüb
kaya çalışması	luçjımhöbbal
kaya bakımı	bütfakpıbcil
kaya onarımı	siblüt
kaya kontrolü	fimpuk
kaya denetimi	celgekmarli
kaya koruması	tetkü
kaya savunması	remlerdön
kaya iletişimi	yöblenhör
kaya bağlantısı	çoşdüç
kaya ilişkisi	nuymol
kaya birimi	zibnat
kaya parçası	şelcarrön
kaya bileşeni	cancancit
kaya unsuru	güçüybük
kum anlamı	yökfüş
kum tanımı	yindüngölnor
kum karşılığı	çulker
kum özelliği	yöççaç
kum işlevi	neşmom
kum görevi	zaştümgukçib
kum amacı	yişguyböygo
kum önemi	şonset
kum türü	nemtiyatsü
kum çeşidi	rüşfo
kum biçimi	yitmıysım
kum şekli	berdölhokçiş
kum yapısı	zakkıçşaçbur
kum sistemi	bimhonzokdol
kum düzeni	kulçitto
kum yöntemi	tonjışruy
kum işlemi	çürlöçyeyşur
kum aracı	fimyuştık
kum bölümü	hışlölşükhüç
kum alanı	yömsunet
kum merkezi	mombi
kum kuralı	cünçemdagit
kum örneği	yiksaçyöb
kum ölçüsü	münboşyiyçey
kum modeli	githitzeyyut
kum kaynağı	fiçmar
kum sonucu	şiyparbun
kum nedeni	güşriçtib
kum etkisi	biçiföklaş
kum belirtisi	tıçyetneçşiç
kum durumu	purdot
kum hâli	vimşakşonkol
kum teknikleri	jançunfatbiç
kum uygulaması	rorşolsüş
kum kullanımı	vınteçzifoş
kum gelişimi	ciytakhünyal
kum değişimi	tarpultu
kum hareketi	curhünmob
kum süreci	caşhoşnem
kum yolu	tükce
kum yönü	yikfem
kum sınırı	birzönnöl
kum seviyesi	çetyanjıyseb
kum derecesi	çükpam
kum kapasitesi	mökyutsıyjab
kum gücü	pümzehıbfin
kum değeri	mulzeş
kum oranı	sişçab
kum miktarı	zoldunşel
kum sayısı	sotgıtcöbuy
kum uzunluğu	mıypil
kum genişliği	cökhuş
kum yüksekliği	romherbimgon
kum derinliği	vuçvokjam
kum çalışması	föbçebmul
kum bakımı	jetyıçke
kum onarımı	gühabpüymoş
kum kontrolü	şimzükcu
kum denetimi	şuşöç
kum koruması	şemlul
kum savunması	çabzüç
kum iletişimi	hubma
kum bağlantısı	nıbsot
kum ilişkisi	nılcınlıy
kum birimi	teşpeyşotlör
kum parçası	sömrorsuçrar
kum bileşeni	hoynitritküb
kum unsuru	gükpeçraboy
çamur anlamı	yukranlöbfeç
çamur tanımı	çulcöçnöm
çamur karşılığı	bipetpet
çamur özelliği	vaççönpöçvoç
çamur işlevi	nimfur
çamur görevi	damdoş
çamur amacı	feçzöt
çamur önemi	füşşeş
çamur türü	noymülnib
çamur çeşidi	yişseşcümcen
çamur biçimi	zürvutkökla
çamur şekli	yitlökmık
çamur yapısı	huyşöl
çamur sistemi	naçşan
çamur düzeni	möşşöçpöytö
çamur yöntemi	hoksol
çamur işlemi	toldetsıl
çamur aracı	bönmoçpoşhuç
çamur bölümü	şebdol
çamur alanı	zerfangon
çamur merkezi	yinlarsöb
çamur kuralı	nötgarmımfin
çamur örneği	şükvorcıçnon
çamur ölçüsü	bıydeb
çamur modeli	zördeş
çamur kaynağı	dinlönyişzob
çamur sonucu	çuşoymırfaş
çamur nedeni	jobfubhır
çamur etkisi	zoyvomvo
çamur belirtisi	tıytö
çamur durumu	tetnuşcoçve
çamur hâli	collürcun
çamur teknikleri	sukhonhöç
çamur uygulaması	nüçlın
çamur kullanımı	vamşiycöyso
çamur gelişimi	rernemhörkay
çamur değişimi	teteryişcü
çamur hareketi	foçrat
çamur süreci	lebruk
çamur yolu	lünçökzuy
çamur yönü	tıkyüçrıtcey
çamur sınırı	zıçrögaknel
çamur seviyesi	kötcelsın
çamur derecesi	giçdab
çamur kapasitesi	hıdo
çamur gücü	vüksinbüvöy
çamur değeri	rıyşırvib
çamur oranı	mabyiyvayfiy
çamur miktarı	tonşübsun
çamur sayısı	möbkin
çamur uzunluğu	deşpol
çamur genişliği	dutboren
çamur yüksekliği	ronlın
çamur derinliği	şaçtuk
çamur çalışması	lüthurfün
çamur bakımı	rınsöm
çamur onarımı	püyböb
çamur kontrolü	nıbçib
çamur denetimi	rıksibfik
çamur koruması	sektib
çamur savunması	nunlalzek
çamur iletişimi	söyşoyröl
çamur bağlantısı	zabuşmüygib
çamur ilişkisi	yöçbir
çamur birimi	şöyzilvuşlör
çamur parçası	sökrömyiksır
çamur bileşeni	yişmupisi
çamur unsuru	naçsuy
su anlamı	hartikfat
su tanımı	söyruçpukmik
su karşılığı	setnuy
su özelliği	nurmuk
su işlevi	pormetlık
su görevi	heyrıbzengam
su amacı	çelül
su önemi	nüçlür
su türü	zuntıldoydit
su çeşidi	vanoçşoy
su biçimi	tilgönıtcay
su şekli	çiçvonzeş
su yapısı	zurcöşirnan
su sistemi	nakrıkdöb
su düzeni	libzervuş
su yöntemi	ciseşdimbur
su işlemi	tüşfek
su aracı	meçgötjöç
su bölümü	nulbeşköşvim
su alanı	yünlimleçıy
su merkezi	rencuş
su kuralı	kotçeygorzey
su örneği	bümcat
su ölçüsü	nültıyinpoy
su modeli	yomvinşüb
su kaynağı	çemfoçşöydiç
su sonucu	tarnet
su nedeni	mikcüy
su etkisi	hardeşyöç
su belirtisi	puyzam
su durumu	çekkuş
su hâli	rurdöşjabpüy
su teknikleri	çünböblıl
su uygulaması	çamböbzi
su kullanımı	hulircok
su gelişimi	mamböy
su değişimi	şınyüm
su hareketi	çelnurdib
su süreci	vöşdibhö
su yolu	daröş
su yönü	zuklet
su sınırı	raypön
su seviyesi	çınjır
su derecesi	mıtyal
su kapasitesi	hüçgöçcaklöç
su gücü	mobcölhak
su değeri	jaşsöçmıksin
su oranı	pufimömbey
su miktarı	tılböçnükhüm
su sayısı	jetviklok
su uzunluğu	hikzıziç
su genişliği	zubvin
su yüksekliği	boysük
su derinliği	vörbök
su çalışması	pübnekçaşröt
su bakımı	hıçyebçüç
su onarımı	nöşhat
su kontrolü	dıknuşöy
su denetimi	rınler
su koruması	gorşordab
su savunması	jotzitpuyzan
su iletişimi	çöksuşrıl
su bağlantısı	dütul
su ilişkisi	fepil
su birimi	ribgokbü
su parçası	zuryurtoldıt
su bileşeni	zıçfarşöbvoş
su unsuru	lönfaçyervüm
ateş anlamı	hışrun
ateş tanımı	celkınkel
ateş karşılığı	tozün
ateş özelliği	jımrotyö
ateş işlevi	hünşeşmüb
ateş görevi	dukgıtgil
ateş amacı	şeltıbyikzuy
ateş önemi	condubbazok
ateş türü	parlöy
ateş çeşidi	nümfiç
ateş biçimi	jüktoygalsüş
ateş şekli	cuypuy
ateş yapısı	liydaşnüşyır
ateş sistemi	bonmurçoşpun
ateş düzeni	jişpaçdeden
ateş yöntemi	zoşpöyhıçsel
ateş işlemi	fotdıl
ateş aracı	buyyüy
ateş bölümü	gathökzondet
ateş alanı	hüşpoçheçbiç
ateş merkezi	banpöy
ateş kuralı	şövakjatmor
ateş örneği	tebpiçubcur
ateş ölçüsü	şöngotnanpab
ateş modeli	dıbvörguşço
ateş kaynağı	göbheljınlım
ateş sonucu	çömuşçı
ateş nedeni	sımsümhelru
ateş etkisi	pıllın
ateş belirtisi	dömdıbsü
ateş durumu	litşümçu
ateş hâli	füşlor
ateş teknikleri	voçjuydüş
ateş uygulaması	detşab
ateş kullanımı	foçcük
ateş gelişimi	fübmultib
ateş değişimi	mötremnaş
ateş hareketi	liçloşcöm
ateş süreci	mamuşpar
ateş yolu	nıvelkıbjin
ateş yönü	zımhobcüş
ateş sınırı	çıbdoçvu
ateş seviyesi	ronril
ateş derecesi	juçrek
ateş kapasitesi	geçtin
ateş gücü	çıllek
ateş değeri	mezıtyın
ateş oranı	tulzübleş
ateş miktarı	sümjir
ateş sayısı	mölcurdotyiş
ateş uzunluğu	nımjunminzuk
ateş genişliği	jübaybibnut
ateş yüksekliği	niktübzoç
ateş derinliği	siştekzomkul
ateş çalışması	pittat
ateş bakımı	tayteşşok
ateş onarımı	fekvöl
ateş kontrolü	torven
ateş denetimi	gımgat
ateş koruması	fotcodıkjar
ateş savunması	vuşbönvitkob
ateş iletişimi	sılzanheypoş
ateş bağlantısı	jokçüy
ateş ilişkisi	luşver
ateş birimi	gıbçuybut
ateş parçası	natşol
ateş bileşeni	sonmümrursun
ateş unsuru	toşhokiç
hava anlamı	zathuçlunsül
hava tanımı	nancolvumçür
hava karşılığı	füçmon
hava özelliği	lişzişgambiç
hava işlevi	şönbış
hava görevi	diçbıyli
hava amacı	çenşon
hava önemi	vaşgal
hava türü	şorşüç
hava çeşidi	gançök
hava biçimi	naydışdötdam
hava şekli	fombolseç
hava yapısı	balbulnuksam
hava sistemi	söşyık
hava düzeni	fenmikgeklü
hava yöntemi	bürviy
hava işlemi	tiçbol
hava aracı	butun
hava bölümü	yılnalyun
hava alanı	duşra
hava merkezi	dabsay
hava kuralı	huşpaşyit
hava örneği	lulmüb
hava ölçüsü	vutgirhaynin
hava modeli	somşöyjütkın
hava kaynağı	gıçpıkdıç
hava sonucu	veçgöktış
hava nedeni	leyyekfiş
hava etkisi	bişsön
hava belirtisi	buknuyilgür
hava durumu	höyjörçillon
hava hâli	mönleryor
hava teknikleri	şehur
hava uygulaması	jatva
hava kullanımı	cemvöşvorçar
hava gelişimi	nicuşgoy
hava değişimi	hiçhinfuç
hava hareketi	dorjüş
hava süreci	torfillay
hava yolu	nervat
hava yönü	bolsen
hava sınırı	naşpebnür
hava seviyesi	rımçulbun
hava derecesi	salsaykeç
hava kapasitesi	gaçcüşveç
hava gücü	tincelkıllör
hava değeri	bıksortüç
hava oranı	zitpümtitbiy
hava miktarı	çüncoçbiçpıy
hava sayısı	tüta
hava uzunluğu	jıkgöşrö
hava genişliği	yübzögıb
hava yüksekliği	böçdür
hava derinliği	ziyçöleçtön
hava çalışması	hömgüş
hava bakımı	bütpıyguk
hava onarımı	helnetat
hava kontrolü	vüynültokmuç
hava denetimi	pomfımböş
hava koruması	fitdoçfat
hava savunması	böşeyçondat
hava iletişimi	zübbal
hava bağlantısı	cimyıbeş
hava ilişkisi	minlik
hava birimi	dölgerninnan
hava parçası	çöşletma
hava bileşeni	çürgatnım
hava unsuru	doyfaşyen
rüzgâr anlamı	vitçitre
rüzgâr tanımı	miylalcör
rüzgâr karşılığı	çeylıytöçneş
rüzgâr özelliği	çulbık
rüzgâr işlevi	bebçelşütgüç
rüzgâr görevi	zeşetbel
rüzgâr amacı	çuksüb
rüzgâr önemi	pökvüyvılyöb
rüzgâr türü	pikföyköbşoy
rüzgâr çeşidi	zamleçpab
rüzgâr biçimi	guygömmıtfür
rüzgâr şekli	gokmütmömdeb
rüzgâr yapısı	ruktemyımmob
rüzgâr sistemi	ganzeçvunrük
rüzgâr düzeni	yolgüb
rüzgâr yöntemi	lümbibciy
rüzgâr işlemi	kekçül
rüzgâr aracı	tülbörya
rüzgâr bölümü	lökloç
rüzgâr alanı	hanlöy
rüzgâr merkezi	bürrım
rüzgâr kuralı	nibçekçin
rüzgâr örneği	yaçpık
rüzgâr ölçüsü	hekçumbaçkıç
rüzgâr modeli	şünhüzoşmöş
rüzgâr kaynağı	çebmiydık
rüzgâr sonucu	yabhir
rüzgâr nedeni	haypöb
rüzgâr etkisi	baçpubvakyel
rüzgâr belirtisi	poşpilgümküm
rüzgâr durumu	neçnabginçıb
rüzgâr hâli	hebral
rüzgâr teknikleri	potgofık
rüzgâr uygulaması	yadesatrub
rüzgâr kullanımı	vıçmamsuşkay
rüzgâr gelişimi	zünçü
rüzgâr değişimi	zürkarfey
rüzgâr hareketi	dunnança
rüzgâr süreci	zumcon
rüzgâr yolu	telzabta
rüzgâr yönü	pötrütötgön
rüzgâr sınırı	nekfir
rüzgâr seviyesi	tallabdün
rüzgâr derecesi	tetröl
rüzgâr kapasitesi	tutşonpük
rüzgâr gücü	sarcar
rüzgâr değeri	cüybor
rüzgâr oranı	nukgojay
rüzgâr miktarı	sunjüşgüb
rüzgâr sayısı	vübvoycupıl
rüzgâr uzunluğu	cörçur
rüzgâr genişliği	çerzitşerjoç
rüzgâr yüksekliği	cükfiş
rüzgâr derinliği	yazarvur
rüzgâr çalışması	böcetküçnöş
rüzgâr bakımı	şunyöbnıvül
rüzgâr onarımı	moşgelfıtme
rüzgâr kontrolü	yuyçöycar
rüzgâr denetimi	rözüldipit
rüzgâr koruması	turcemhay
rüzgâr savunması	joçükçan
rüzgâr iletişimi	şırjem
rüzgâr bağlantısı	gubzun
rüzgâr ilişkisi	roynım
rüzgâr birimi	zoygırpirdok
rüzgâr parçası	fiyyeş
rüzgâr bileşeni	jintıyleb
rüzgâr unsuru	kamuk
yağmur anlamı	yebşün
yağmur tanımı	siççıryey
yağmur karşılığı	diçekyenzüb
yağmur özelliği	nöysü
yağmur işlevi	tolcayrürjab
yağmur görevi	kiltö
yağmur amacı	tutretruç
yağmur önemi	müycel
yağmur türü	mönye
yağmur çeşidi	sonyottıç
yağmur biçimi	sübrölgü
yağmur şekli	joryır
yağmur yapısı	mıbcöpıklub
yağmur sistemi	yutdoydeljüt
yağmur düzeni	zemyim
yağmur yöntemi	çöyyuçfak
yağmur işlemi	hiktün
yağmur aracı	nüttöt
yağmur bölümü	köttımlekçaş
yağmur alanı	cukübnujeş
yağmur merkezi	söyzilvolsık
yağmur kuralı	cikrotbakpök
yağmur örneği	jüçlübcoycek
yağmur ölçüsü	vüşşışhum
yağmur modeli	pürnüç
yağmur kaynağı	şampık
yağmur sonucu	düşçob
yağmur nedeni	dampikveyyöş
yağmur etkisi	pokdom
yağmur belirtisi	jekşilyet
yağmur durumu	kıcomşişreş
yağmur hâli	viyvungilcök
yağmur teknikleri	hetrit
yağmur uygulaması	runkıl
yağmur kullanımı	jükıl
yağmur gelişimi	coçpoş
yağmur değişimi	cübçer
yağmur hareketi	vürhöt
yağmur süreci	jünjöşfunpot
yağmur yolu	nunbıttıb
yağmur yönü	lebmü
yağmur sınırı	rilöçmil
yağmur seviyesi	vimfıçrelden
yağmur derecesi	nıbkiç
yağmur kapasitesi	kımpalrok
yağmur gücü	toçbok
yağmur değeri	lökvümröt
yağmur oranı	sütfümlılgen
yağmur miktarı	kamçem
yağmur sayısı	pokböb
yağmur uzunluğu	baksüm
yağmur genişliği	golkor
yağmur yüksekliği	çötloçfellöm
yağmur derinliği	çakpeçgat
yağmur çalışması	başrömtır
yağmur bakımı	bürşüngüştır
yağmur onarımı	kımibpeb
yağmur kontrolü	bılçıydatjub
yağmur denetimi	gobrüntiy
yağmur koruması	puççervakyıt
yağmur savunması	çokyuy
yağmur iletişimi	zibib
yağmur bağlantısı	şönmüt
yağmur ilişkisi	hükyul
yağmur birimi	tuyzoş
yağmur parçası	pöyçum
yağmur bileşeni	nöbpıntok
yağmur unsuru	simföç
kar anlamı	kötçok
kar tanımı	zitdanbubmüç
kar karşılığı	mönçürcolnüç
kar özelliği	yuşkutvı
kar işlevi	çönlayrön
kar görevi	kıtpömat
kar amacı	neykıl
kar önemi	jitdil
kar türü	cöşrüşjün
kar çeşidi	çimgüş
kar biçimi	bıllünhükzut
kar şekli	vutfitdok
kar yapısı	bibmucıb
kar sistemi	vörganpan
kar düzeni	jeşsöyvukvür
kar yöntemi	büşdivül
kar işlemi	nunlö
kar aracı	ciytütfut
kar bölümü	zikşımzüt
kar alanı	pışyom
kar merkezi	harzölvak
kar kuralı	yıkçıhöşkür
kar örneği	sıksırsorkiy
kar ölçüsü	suyküçmür
kar modeli	dıröydıçrel
kar kaynağı	körrıçseyyış
kar sonucu	honyik
kar nedeni	jiyzun
kar etkisi	bavıninin
kar belirtisi	bekfoçfotçöm
kar durumu	goklimpör
kar hâli	cökle
kar teknikleri	nişyetlir
kar uygulaması	pitzür
kar kullanımı	biçköyyöl
kar gelişimi	nümmuçnomgol
kar değişimi	kabçöşguçsib
kar hareketi	fürpakhin
kar süreci	fikyeb
kar yolu	çaldik
kar yönü	petkuk
kar sınırı	lörçimsüçzot
kar seviyesi	voşbürjöçdan
kar derecesi	sitşolhermut
kar kapasitesi	pülyelyab
kar gücü	cükvurlöb
kar değeri	pömdıl
kar oranı	jıçrın
kar miktarı	lüşsut
kar sayısı	kükcir
kar uzunluğu	sanbölkumpal
kar genişliği	cibset
]]

    local function ACC_ApplyExpandedDictionary()
        local loaded = 0
        for line in string.gmatch(ACC_ExpandedDictionaryData, "[^\n]+") do
            local turkish, ananca = line:match("^(.-)\t(.-)$")
            if turkish and ananca and turkish ~= "" and ananca ~= "" then
                local turkishKey = string.lower(turkish)
                local anancaKey = string.lower(ananca)
                ACC_TurkishToAnanca[turkishKey] = ananca
                ACC_AnancaToTurkish[anancaKey] = turkish
                if string.find(turkish, " ", 1, true) or string.find(ananca, " ", 1, true) then
                    ACC_TurkishPhraseToAnanca[turkishKey] = ananca
                    ACC_AnancaPhraseToTurkish[anancaKey] = turkish
                end
                loaded += 1
            end
        end
        return loaded
    end
    local ACC_ExpandedDictionaryCount = ACC_ApplyExpandedDictionary()

    local function ACC_AnancaNormalizeWord(word)
        return string.lower(tostring(word or ""))
    end

    -- Bilinmeyen tam cümleler için cihazda kalıcı, rastgele Ananca karşılıklar.
    -- Bu client tarafı script başka oyuncuların cihazlarına yazamaz; ortak kayıt için
    -- oyunun kendi sunucusunda RemoteEvent + DataStore kullanılması gerekir.
    local ACC_LEARNED_ANANCA_FILE = "ACC_ANANCA_LEARNED_PHRASES_V1.json"
    local ACC_LearnedAnanca = _G.ACC_LearnedAnanca or {turkishToAnanca = {}, anancaToTurkish = {}}
    _G.ACC_LearnedAnanca = ACC_LearnedAnanca
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(ACC_LEARNED_ANANCA_FILE) then
            local saved = HttpService:JSONDecode(readfile(ACC_LEARNED_ANANCA_FILE))
            if type(saved) == "table" and type(saved.turkishToAnanca) == "table" and type(saved.anancaToTurkish) == "table" then
                ACC_LearnedAnanca = saved
                _G.ACC_LearnedAnanca = saved
            end
        end
    end)
    local function ACC_SaveLearnedAnanca()
        pcall(function()
            if type(writefile) == "function" then
                writefile(ACC_LEARNED_ANANCA_FILE, HttpService:JSONEncode(ACC_LearnedAnanca))
            end
        end)
    end
    local ACC_GeneratedSyllables = {"va", "ma", "şa", "ka", "ru", "pay", "nou", "lek", "zim", "kor", "poy", "har", "vek", "ran", "sul", "tek", "bim", "çü"}
    local function ACC_CreateLearnedAnancaSentence(turkishSentence)
        local key = ACC_AnancaNormalizeWord(turkishSentence)
        if ACC_LearnedAnanca.turkishToAnanca[key] then return ACC_LearnedAnanca.turkishToAnanca[key] end
        local wordCount = 0
        for _ in string.gmatch(key, "%S+") do wordCount += 1 end
        wordCount = math.clamp(wordCount, 2, 8)
        local randomWords = {}
        local rng = Random.new(math.floor(os.clock() * 1000000) + #key * 97)
        local generated
        repeat
            table.clear(randomWords)
            for _ = 1, wordCount do
                local pieces = rng:NextInteger(2, 3)
                local word = ""
                for _ = 1, pieces do word ..= ACC_GeneratedSyllables[rng:NextInteger(1, #ACC_GeneratedSyllables)] end
                table.insert(randomWords, word)
            end
            generated = table.concat(randomWords, " ")
        until not ACC_LearnedAnanca.anancaToTurkish[ACC_AnancaNormalizeWord(generated)]
        local finalPunctuation = turkishSentence:match("([%?%!%.]+)%s*$") or ""
        generated ..= finalPunctuation
        ACC_LearnedAnanca.turkishToAnanca[key] = generated
        ACC_LearnedAnanca.anancaToTurkish[ACC_AnancaNormalizeWord(generated)] = turkishSentence
        ACC_SaveLearnedAnanca()
        return generated
    end

    local function ACC_AnancaTranslate(input, direction)
        input = tostring(input or "")
        local normalized = string.lower(input)
        normalized = normalized:gsub("^%s+", ""):gsub("%s+$", "")
        if normalized == "" then return "" end

        if direction == "turkish" then
            local phrase = ACC_TurkishPhraseToAnanca[normalized]
            if phrase then return phrase end
        else
            local phrase = ACC_AnancaPhraseToTurkish[normalized]
            if phrase then return phrase end
        end

        -- Daha önce üretilen atanmamış cümleler, yeniden girildiğinde aynı karşılığı verir.
        if direction == "turkish" and ACC_LearnedAnanca.turkishToAnanca[normalized] then
            return ACC_LearnedAnanca.turkishToAnanca[normalized]
        elseif direction == "ananca" and ACC_LearnedAnanca.anancaToTurkish[normalized] then
            return ACC_LearnedAnanca.anancaToTurkish[normalized]
        end

        -- Tek kelimelerin normal sözlük çözümünü koru; yalnızca bilinmeyen TAM cümleleri üret.
        if direction == "turkish" and string.find(normalized, "%s") then
            return ACC_CreateLearnedAnancaSentence(input)
        end

        local output = {}
        for token in string.gmatch(input, "%S+") do
            local leading = token:match("^[%p]+") or ""
            local trailing = token:match("[%p]+$") or ""
            local core = token:gsub("^[%p]+", ""):gsub("[%p]+$", "")
            local lookup = ACC_AnancaNormalizeWord(core)
            local translated

            if core == "" then
                translated = token
            elseif direction == "turkish" then
                translated = ACC_TurkishToAnanca[lookup]
            else
                translated = ACC_AnancaToTurkish[lookup]
            end

            -- Türkçe yaygın çekimleri kök sözlükten çöz.
            if not translated and direction == "turkish" then
                local suffixes = {"siniz","sınız","sunuz","sünüz","lar","ler","ım","im","um","üm","yim","yım","yor","acak","ecek","de","da","den","dan","i","ı","u","ü"}
                for _, suffix in ipairs(suffixes) do
                    if #lookup > #suffix + 2 and string.sub(lookup, -#suffix) == suffix then
                        local root = string.sub(lookup, 1, #lookup - #suffix)
                        translated = ACC_TurkishToAnanca[root]
                        if translated then break end
                    end
                end
            end

            if not translated and direction == "ananca" then
                translated = ACC_AnancaParticles[lookup]
            end
            if not translated then translated = "⟦" .. core .. "⟧" end

            if core ~= "" and core:match("^[A-ZÇĞİÖŞÜ]") then
                translated = string.upper(string.sub(translated, 1, 1)) .. string.sub(translated, 2)
            end
            table.insert(output, leading .. translated .. trailing)
        end
        return table.concat(output, " ")
    end

    local mode = "turkish"
    local modeButton = Instance.new("TextButton")
    modeButton.Name = "AnancaDirection"
    modeButton.Size = UDim2.new(1, -12, 0, 38)
    modeButton.BackgroundColor3 = Color3.fromRGB(35, 43, 60)
    modeButton.BorderSizePixel = 0
    modeButton.Text = "Türkçe  →  Ananca"
    modeButton.TextColor3 = Color3.fromRGB(230, 235, 250)
    modeButton.Font = Enum.Font.GothamBold
    modeButton.TextSize = 13
    modeButton.LayoutOrder = #tabAnanistanBasics:GetChildren()
    modeButton.Parent = tabAnanistanBasics
    Instance.new("UICorner", modeButton).CornerRadius = UDim.new(0, 8)

    local function ACC_AnancaTextBox(name, placeholder, order, height)
        local box = Instance.new("TextBox")
        box.Name = name
        box.Size = UDim2.new(1, -12, 0, height or 92)
        box.BackgroundColor3 = Color3.fromRGB(25, 29, 38)
        box.BorderSizePixel = 0
        box.ClearTextOnFocus = false
        box.MultiLine = true
        box.TextWrapped = true
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextYAlignment = Enum.TextYAlignment.Top
        box.Font = Enum.Font.Gotham
        box.TextSize = 14
        box.TextColor3 = Color3.fromRGB(235, 239, 248)
        box.PlaceholderColor3 = Color3.fromRGB(135, 145, 160)
        box.PlaceholderText = placeholder
        box.Text = ""
        box.LayoutOrder = order
        box.Parent = tabAnanistanBasics
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.PaddingTop = UDim.new(0, 8)
        pad.Parent = box
        return box
    end

    local sourceBox = ACC_AnancaTextBox("AnancaSource", "Çevrilecek cümleyi buraya yaz...", #tabAnanistanBasics:GetChildren() + 1, 100)
    local resultBox = ACC_AnancaTextBox("AnancaResult", "Çeviri burada görünecek...", #tabAnanistanBasics:GetChildren() + 1, 100)
    resultBox.TextEditable = false

    local function ACC_UpdateAnancaTranslation()
        resultBox.Text = ACC_AnancaTranslate(sourceBox.Text, mode)
    end
    sourceBox:GetPropertyChangedSignal("Text"):Connect(ACC_UpdateAnancaTranslation)
    modeButton.MouseButton1Click:Connect(function()
        mode = mode == "turkish" and "ananca" or "turkish"
        modeButton.Text = mode == "turkish" and "Türkçe  →  Ananca" or "Ananca  →  Türkçe"
        sourceBox.PlaceholderText = mode == "turkish" and "Türkçe cümleyi yaz..." or "Ananca cümleyi yaz..."
        ACC_UpdateAnancaTranslation()
    end)

    -- BASICS KATEGORİLERİ: Belgeler tek bir gezilebilir panelde tutulur;
    -- böylece eski çevirmen, tema ve dil davranışları aynen kalır.
    AddLabel(tabAnanistanBasics, "ANANISTAN BASICS / KATEGORİLER")
    AddLabel(tabAnanistanBasics, "Bir kategori seç. Sözlükte Ananca veya Türkçe kelimeyle ara; içerik kaydırılabilir alanda açılır.", true)

    local ACC_BasicsPages = {
        ["İdeoloji"] = [[
ANANİSTAN DEVLETİ RESMİ DOKTRİNİ: ANANİZM

Bu bölüm, topluluğun paylaştığı kurgusal Ananistan lore belgesini arşivler. Gerçek hayat için yönetim, baskı veya ceza talimatı değildir.

Ananizm; kaynak metinde mutlak ve değiştirilemez olarak anlatılan yönetim ideolojisidir. Toplumsal düzen; sadakat, disiplin ve merkezi güç kontrolü temaları üzerine kuruludur.

I. HİYERARŞİK ROL VE YETKİ YAPISI
Kaynak metin, esnetilemez bir yetki hiyerarşisi tasvir eder: üst makamlar alt kademeleri yönetir, alt makamlar üst unvanları düzenleyemez.

Sayarraque (Gus): Kaynak lore içindeki birincil liderlik makamı; protokol zirvesi ve en üst unvan olarak tanımlanır.

Yarraque (Doom Guy): Kaynak lore içindeki ikincil liderlik makamı; alt kademeler, ordu, yasalar ve devlet mekanizmalarıyla ilişkilendirilen operasyonel makam olarak tanımlanır. Teknik hiyerarşi kuralında Sayarraque'nin en üst unvan tanımına dokunmaz.

II. DOKTRİNİN TEMEL SÜTUNLARI
• Totaliter baskı ve mutlak otorite: Kaynak metindeki kurgu düzeninde belirleyici kadronun kararları ve emir-komuta zinciri öne çıkar.
• Sarsılmaz devlet düzeni: Kaynak metin, hiyerarşi ve kitle kontrolü temalarını kurgusal devlet düzeninin parçası olarak sunar.
]],
        ["Anayasa"] = [[
YÜCE ANANİSTAN ANAYASASI - KURGUSAL TOPLULUK ARŞİVİ

Uyarı: Aşağıdaki maddeler kaynak topluluk metninin oyun/lore bağlamındaki özetidir. Şiddet içeren veya dışlayıcı ifadeler gerçek hayatta uygulanacak talimat değildir; bu merkezde güvenlik, rıza, gizlilik ve saygı esastır.

1 Delta kullanmak yasak. 2 Devlete ve yetkililere karşı çıkmak yasak. 3 Üyeler koruma sistemi altında. 4 Taciz yasak. 5 Üst rütbeler dinlenir. 6 MSC ve Ananistan üyeleri arasında dayanışma. 7 Yeni üyeler 2 gün eğitim alır. 8 Üyelere hoşgörülü olun. 9 Kutsal ve milli değerlere hakaret yasak. 10 Sistem sınırlıdır.

11 Birinin ayrılmasına sebep olmaktan sorumluluk. 12 İzinsiz işlem yasak. 13 Kişisel bilgiler paylaşılmaz. 14 Kimse zorla eyleme zorlanamaz. 15 Herkes sistem için çalışır. 16 Kaynak metin ağır şiddet dili içerir; bu arşivde gerçek yaptırım veya talimat olarak gösterilmez. 17 ID unutulmamalı. 18 Devletin istemediği yapılmaz. 19 İsim başında Merryweather_ veya Ananistan_ öneki. 20 Özel hayata müdahale yasak. 21 Devlet emirleri uygulanır. 22 Konuşmaları ekran görüntüsü alıp yaymak yasak. 23 İçerik sızdırmak yasak. 24 İzinsiz ayrılma yasak. 25 Yedi gün pasif kalanlar sistemden düşürülür. 26 Rahatsız edici oyun hareketleri yasak. 27 Bilgi saklamak yasak. 28 Kurt oyunu ve benzerleri yasak. 29 Cümle sonu dışındaki nokta yerine (...) kullanılır. 30 Ananistan dili öğrenilir. 31 Şüpheli/tehlikeli durumlar yetkililere bildirilir.

32 Düzeni veya topluluk uyumunu bozan davranışlar denetlenebilir, rütbe düşürülebilir ya da sistemden uzaklaştırılabilir. 33 Abartı küfür yasak. 34 Yetişkin içerik, gore ve benzeri içerikler bu merkezde yer almaz. 35 E.K.S açılımını ifşa yasak. 36 Kanallar amacına uygun kullanılır. 37 Kavga yasak. 38 Spam/flood yasak. 39 Raid yasak. 40 Virüs yaymak yasak. 42 E.K.S olanlar yalnız sohbet yetkisine sahiptir. 43 Dil Ananca olarak belirtilir. 44 43 ve 44. maddeler değiştirilemez olarak yazılmıştır. 45 Yan hesaplar yasak; kaynak metindeki şiddet ifadesi burada uygulanabilir içerik değildir.

İhlal sistemi: 1 ihlal = uyarı; 2 ihlal = topluluk cezası; 3 ihlal = kalıcı yaptırım / en ağır topluluk yaptırımı. Toplulukta kimseye yönelik nefret, tehdit veya fiziksel şiddet yoktur.
]],
        ["Sözlük: Genel"] = [[
ANANİSTAN / ANANCA SÖZLÜĞÜ - GENEL KELİMELER

v2.5 kaynak sözlüğü: Ananistan = Kananistan | Ananca = Kananca | Ana = kana | Anan = kanan | Ben = vam | Biz = vamba | Sen = şam | Siz = şamba | Mısır = kour | Mısırlı / mısır içeren = kourniği.

Günlük: Selam = napay | Bay bay = mapay | Evet = voppa | Hayır = humba | Tamam = panan | Güzel = pay | Çok güzel = sapay | Kolay = zestat / ze | Saçma = tostik | Gel = gek | Git = kapay | Yemek (isim) = kuvuk | Yemek yemek = kuvuk rarak | Bebe = pepe | Komik = zımbırlak | Mısır topu = kourpoy.

Yön / rol: Sağ = hit | Sol = sta | Çapraz = iks | Alt = karray | Üst = kaşşat | Rütbe = rakanuk | Asker = karoy | Müdafaa = sakn | Taarruz = sarn | Askeri = karoytz.

Eski sözlükteki türetilebilir kökler: vam (biz), sapay (çok güzel), pum (güzel), pim (güzelim), voppa (evet), humba/hum (hayır), şam/sam (sen), pepe (bebe), panan/pan (tamam), kuvuk (yemek), sum (biz), nim ve sim (ek). Arama alanı bu köklerin PDF-1'deki pek, ger, gelek, hum, lar, vek, gek ve pim birleşimlerini de bulur.
]],
        ["Sözlük: Dilbilgisi"] = [[
ANANCA DİLBİLGİSİ VE KELİME YAPISI

Çoğul eki: kelime sonuna bitişik har veya hor gelir. Bağlaç: Türkçedeki “ve” için vek, duruma göre kek kullanılır. Babapro: birini aşırı övmek/yüceltmek/sevmek anlamındaki özel kelime.

Görsel dönüşüm: Kaynakta zıtlık veya olumsuzluk için yeni ek yerine harf dönüşümü anlatılır. N→M (napay→mapay); P→B (panan→banan, voppa→vobba, pay→bay, sapay→sabay); U→N; V→N; Ş→S; J→İ. Bu, sözlüğün kendi kurgu dilbilgisi kuralıdır.

-niği: bir şeyin özünü taşımak/içermek. kour→kourniği; zımbırlak→zımbırlakniği; Kananistan→Kananistanniği.

Eylem/mastar: isim veya durum kelimesine rarak getirilir. kuvuk rarak = yemek yemek; gek rarak = gelmek; kapay rarak = gitmek.

Meslek/durum: ince ünlüyle bitenlerde -liç, kalın ünlüyle bitenlerde -lıç. panan→pananlıç (tamamlık); pepe→pepeliç (bebelik).
]],
        ["Sözlük: Sayılar"] = [[
ANANCA SAYI SİSTEMİ

1 rib | 2 iki | 3 çü | 4 tröd | 5 şeb | 6 ıtla | 7 idey | 8 zikes | 9 zukod | 10 no | 20 imriy | 30 zotu | 40 krık | 50 ille | 60 şımtla | 70 şimtey | 80 neskes | 90 naskod | 100 züy.

Kural: sayı kökleri Türkçe okunuşların harf harf ters yazılmasıyla açıklanır. Birden çok basamakta büyük basamaktan küçük basamağa sıralama korunur.

Örnek: 83 = neskes çü | 27 = imriy idey | 46 = krık ıtla.
]],
        ["Sözlük: Geometri"] = [[
GEOMETRİ VE BOYUT KATLAMA

Kural: 2 boyutlu alanlarda kök iki kez, 3 boyutlu hacimlerde kök üç kez tekrarlanır.

Üçgen = çüçü | Üçgen prizma/piramit = çüçüçü | Kare = karkar | Küp = karkarkar | Dikdörtgen = karbar | Dikdörtgen prizma = karkarbar | Eşkenar dörtgen = korbarkos | Beşgen = bepbep | Beşgen prizma = bepbepbep | Altıgen = latlat | Altıgen prizma = latlatlat | Sekizgen = kepkep | Daire = poypoy | Küre = poypoypoy | Silindir = poypoykar | Koni = poypoyçü | Elips = poypobax.
]],
        ["Örnek cümleler"] = [[
MEVCUT ÇEVİRMEN ÖRNEKLERİ

Hena tana? = Nasılsın?
Sena luma = Ben iyiyim.
Sena mava tana = Seni seviyorum.
Sena no sova = Bilmiyorum.
Nema pomu = Biz arkadaşız.

Kaynak sözlük örnekleri: kuvuk rarak = yemek yemek | kapay rarak = gitmek | gek rarak = gelmek | 27 = imriy idey | 83 = neskes çü.
]]
    }

    local ACC_BasicsOrder = {"İdeoloji", "Anayasa", "Sözlük: Genel", "Sözlük: Dilbilgisi", "Sözlük: Sayılar", "Sözlük: Geometri", "Örnek cümleler"}
    local ACC_BasicsPage = Instance.new("ScrollingFrame")
    ACC_BasicsPage.Name = "AnanistanBasicsCategoryPage"
    ACC_BasicsPage.Size = UDim2.new(1, -12, 0, 330)
    ACC_BasicsPage.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
    ACC_BasicsPage.BorderSizePixel = 0
    ACC_BasicsPage.ScrollBarThickness = 4
    ACC_BasicsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    ACC_BasicsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    -- Sayfa, kategori düğmeleri ve arama alanından sonra gelsin.
    ACC_BasicsPage.LayoutOrder = 1000
    ACC_BasicsPage.Parent = tabAnanistanBasics
    Instance.new("UICorner", ACC_BasicsPage).CornerRadius = UDim.new(0, 10)
    local ACC_BasicsPageLabel = Instance.new("TextLabel")
    ACC_BasicsPageLabel.Size = UDim2.new(1, -20, 0, 0)
    ACC_BasicsPageLabel.AutomaticSize = Enum.AutomaticSize.Y
    ACC_BasicsPageLabel.Position = UDim2.new(0, 10, 0, 8)
    ACC_BasicsPageLabel.BackgroundTransparency = 1
    ACC_BasicsPageLabel.TextColor3 = Color3.fromRGB(222, 229, 242)
    ACC_BasicsPageLabel.TextSize = 14
    ACC_BasicsPageLabel.Font = Enum.Font.Gotham
    ACC_BasicsPageLabel.TextXAlignment = Enum.TextXAlignment.Left
    ACC_BasicsPageLabel.TextYAlignment = Enum.TextYAlignment.Top
    ACC_BasicsPageLabel.TextWrapped = true
    ACC_BasicsPageLabel.Parent = ACC_BasicsPage

    local function ACC_ShowBasicsCategory(name)
        ACC_BasicsPageLabel.Text = ACC_BasicsPages[name] or "Kategori bulunamadı."
        ACC_BasicsPage.CanvasPosition = Vector2.new(0, 0)
    end
    for _, categoryName in ipairs(ACC_BasicsOrder) do
        local capturedName = categoryName
        AddButton(tabAnanistanBasics, "AÇ: " .. categoryName, function()
            ACC_ShowBasicsCategory(capturedName)
        end)
    end

    local ACC_DictionarySearch = Instance.new("TextBox")
    ACC_DictionarySearch.Name = "AnancaDictionarySearch"
    ACC_DictionarySearch.Size = UDim2.new(1, -12, 0, 40)
    ACC_DictionarySearch.BackgroundColor3 = Color3.fromRGB(25, 29, 38)
    ACC_DictionarySearch.BorderSizePixel = 0
    ACC_DictionarySearch.ClearTextOnFocus = false
    ACC_DictionarySearch.PlaceholderText = "Sözlükte ara: ör. kuvuk, üçgen, 27, -niği..."
    ACC_DictionarySearch.PlaceholderColor3 = Color3.fromRGB(135, 145, 160)
    ACC_DictionarySearch.TextColor3 = Color3.fromRGB(235, 239, 248)
    ACC_DictionarySearch.TextSize = 14
    ACC_DictionarySearch.Font = Enum.Font.Gotham
    ACC_DictionarySearch.TextXAlignment = Enum.TextXAlignment.Left
    ACC_DictionarySearch.LayoutOrder = #tabAnanistanBasics:GetChildren()
    ACC_DictionarySearch.Parent = tabAnanistanBasics
    Instance.new("UICorner", ACC_DictionarySearch).CornerRadius = UDim.new(0, 8)
    local ACC_SearchPadding = Instance.new("UIPadding")
    ACC_SearchPadding.PaddingLeft = UDim.new(0, 10)
    ACC_SearchPadding.PaddingRight = UDim.new(0, 10)
    ACC_SearchPadding.Parent = ACC_DictionarySearch
    -- PDF-1, kök + ek kombinasyonlarıyla oluşturulmuş tekrar eden geniş bir liste.
    -- Her kombinasyonu metne yüzlerce kez yazmak yerine aynı sözlüğü burada eksiksiz üretiriz.
    local ACC_LegacyRoots = {
        vam="biz", sapay="çok güzel", pum="güzel", pim="güzelim", voppa="evet",
        humba="hayır", sam="sen", pepega="ağır küfür", pepe="bebe", pan="tamam",
        kuvuk="yemek", sum="biz", nim="ek", sim="ek", hum="hayır"
    }
    local ACC_LegacyEndings = {
        pek="olumlu onay/çoğul", ger="gitmek/hareket", gelek="gelmek/dönüş",
        humpek="olumsuz + olumlu", humger="olumsuz + gitmek", humgelek="olumsuz + gelmek",
        humlar="olumsuz + çoğul", humvek="olumsuz + sen", humgekar="olumsuz + gitmek + çoğul",
        lar="çoğul", larlar="çoğulun çoğulu", vek="sen", gek="o kişi", pim="ben",
        pimpim="ben + çok", humveklar="olumsuz + sen + çoğul"
    }
    ACC_DictionarySearch:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(ACC_DictionarySearch.Text)
        if query == "" then return end
        local results = {}
        for _, categoryName in ipairs(ACC_BasicsOrder) do
            for line in string.gmatch(ACC_BasicsPages[categoryName], "[^\n]+") do
                if string.find(string.lower(line), query, 1, true) then
                    table.insert(results, "[" .. categoryName .. "] " .. line)
                end
            end
        end
        -- Tam 11.000 maddelik çeviri sözlüğü de aynı aramaya dahildir.
        -- Sonuç sayısı, panelin akıcı kalması için 100 ile sınırlandırılır.
        local expandedFound = 0
        for line in string.gmatch(ACC_ExpandedDictionaryData, "[^\n]+") do
            if string.find(string.lower(line), query, 1, true) then
                local turkish, ananca = line:match("^(.-)\t(.-)$")
                if turkish and ananca then
                    table.insert(results, "[11K sözlük] " .. turkish .. " = " .. ananca)
                    expandedFound += 1
                    if expandedFound >= 100 then break end
                end
            end
        end
        -- Eski PDF'deki kök/ek tabloları (normal ve sonuna eklenen "a" varyantı).
        for root, rootMeaning in pairs(ACC_LegacyRoots) do
            for ending, endingMeaning in pairs(ACC_LegacyEndings) do
                local legacyWord = root .. ending
                if string.find(string.lower(legacyWord .. " " .. rootMeaning .. " " .. endingMeaning), query, 1, true) then
                    table.insert(results, "[PDF-1 türetim] " .. legacyWord .. " = " .. rootMeaning .. " + " .. endingMeaning)
                end
                local aVariant = legacyWord .. "a"
                if string.find(string.lower(aVariant .. " " .. rootMeaning .. " " .. endingMeaning), query, 1, true) then
                    table.insert(results, "[PDF-1 türetim] " .. aVariant .. " = " .. rootMeaning .. " + " .. endingMeaning .. " + ekstra a")
                end
            end
        end
        ACC_BasicsPageLabel.Text = #results > 0 and ("ARAMA SONUÇLARI: " .. query .. "\n\n" .. table.concat(results, "\n\n")) or "Sonuç bulunamadı: " .. query
        ACC_BasicsPage.CanvasPosition = Vector2.new(0, 0)
    end)
    ACC_ShowBasicsCategory("Sözlük: Genel")
end

AddButton(tabUsers, "Temizleme", function()
    ACC_OnlineOnlyFilter = true
    if _G.ACC_RefreshUserDirectory then
        _G.ACC_RefreshUserDirectory()
    end
    notify("Kullanıcılar", "Çevrimdışı kullanıcılar listeden gizlendi. Aktif kullanıcılar korundu.")
end)
AddButton(tabUsers, "Tüm Kullanıcıları Göster", function()
    ACC_OnlineOnlyFilter = false
    ACC_RenderUserDirectory(ACC_LastDirectoryUsers)
    notify("Kullanıcılar", "Çevrimiçi ve çevrimdışı kullanıcılar tekrar gösteriliyor.")
end)
_G.ACC_RefreshUserDirectory()

-- Onay verildiyse tek bir heartbeat döngüsü başlat. Önceki sürümde ikinci bir
-- ayrı döngü de aynı endpoint'e yazıyor ve durum etiketini birbiriyle eziyordu.
if ACC_PresenceOptIn then
    ACC_UserDirectoryStatus.Text = "Paylaşım açık: güncel oturum kaydediliyor..."
    if _G.ACC_SharingStatusLabel then
        _G.ACC_SharingStatusLabel.Text = "KULLANICILAR PAYLAŞILIYOR: EVET"
        _G.ACC_SharingStatusLabel.TextColor3 = Color3.fromRGB(100, 210, 135)
    end
    ACC_StartPrivacyHeartbeat()
    task.spawn(function()
        while ACC_PresenceOptIn do
            if ACC_PrivacyAllowCommands then ACC_CheckIncomingCommands() end
            task.wait(ACC_COMMAND_POLL_SECONDS)
        end
    end)
else
    if _G.ACC_SharingStatusLabel then
        _G.ACC_SharingStatusLabel.Text = "KULLANICILAR PAYLAŞILIYOR: HAYIR"
    end
end

-- Kullanıcılar sekmesi, paylaşım izninden bağımsız olarak dizini her 3 saniyede kontrol eder.
-- Önceki istek hâlâ sürüyorsa ACC_RefreshUserDirectory kendi kilidiyle üst üste istek açılmasını engeller.
task.spawn(function()
    while true do
        task.wait(ACC_PRESENCE_LIST_REFRESH_SECONDS)
        if _G.ACC_RefreshUserDirectory then
            _G.ACC_RefreshUserDirectory()
        end
    end
end)

_G.ananistancommandcenterTabPlayersRefresh = AddButton(
    _G.ananistancommandcenterTabPlayers,
    "Listeyi Yenile",
    function()
        if _G.ananistancommandcenterRefreshPlayersTab then
            _G.ananistancommandcenterRefreshPlayersTab()
        end
    end
)

orbitPanel = Instance.new("Frame")
orbitPanel.Name = "OrbitSettings"
orbitPanel.Size = UDim2.new(1, -10, 0, 105)
orbitPanel.BackgroundColor3 = Color3.fromRGB(27, 29, 40)
orbitPanel.BorderSizePixel = 0
orbitPanel.Visible = false
orbitPanel.Parent = _G.ananistancommandcenterTabPlayers
orbitPanel.LayoutOrder = #_G.ananistancommandcenterTabPlayers:GetChildren()
Instance.new("UICorner", orbitPanel).CornerRadius = UDim.new(0, 8)

orbitTitle = Instance.new("TextLabel")
orbitTitle.Size = UDim2.new(1, -16, 0, 22)
orbitTitle.Position = UDim2.new(0, 8, 0, 4)
orbitTitle.BackgroundTransparency = 1
orbitTitle.Text = "ORBIT SETTINGS"
orbitTitle.TextColor3 = Color3.fromRGB(210, 215, 240)
orbitTitle.Font = Enum.Font.GothamBold
orbitTitle.TextSize = 12
orbitTitle.TextXAlignment = Enum.TextXAlignment.Left
orbitTitle.Parent = orbitPanel

function createSlider(name, y, minValue, maxValue, defaultValue, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -16, 0, 32)
    holder.Position = UDim2.new(0, 8, 0, y)
    holder.BackgroundTransparency = 1
    holder.Parent = orbitPanel

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.42, 0, 0, 17)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(220, 220, 235)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = holder

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.22, 0, 0, 17)
    valueLabel.Position = UDim2.new(0.78, 0, 0, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextColor3 = Color3.fromRGB(120, 190, 255)
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 11
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = holder

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 5)
    track.Position = UDim2.new(0, 0, 0, 23)
    track.BackgroundColor3 = Color3.fromRGB(55, 58, 75)
    track.BorderSizePixel = 0
    track.Parent = holder
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(
        (defaultValue - minValue) / (maxValue - minValue), 0, 1, 0
    )
    fill.BackgroundColor3 = Color3.fromRGB(80, 145, 235)
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 13, 0, 13)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(240, 245, 255)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local hitbox = Instance.new("TextButton")
    hitbox.Size = UDim2.new(1, 0, 1, 0)
    hitbox.BackgroundTransparency = 1
    hitbox.Text = ""
    hitbox.Parent = track

    local dragging = false
    local currentValue = defaultValue

    local function update(inputX)
        local width = track.AbsoluteSize.X
        if width <= 0 then return end

        local alpha = math.clamp(
            (inputX - track.AbsolutePosition.X) / width, 0, 1
        )

        currentValue = minValue + alpha * (maxValue - minValue)
        currentValue = math.floor(currentValue * 10 + 0.5) / 10

        local normalized = (currentValue - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(normalized, 0, 1, 0)
        knob.Position = UDim2.new(normalized, 0, 0.5, 0)
        valueLabel.Text = tostring(currentValue)
        callback(currentValue)
    end

    valueLabel.Text = tostring(defaultValue)

    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)

    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input.Position.X)
        end
    end)

    game:GetService("UserInputService").InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

createSlider("Mesafe", 29, 4, 40, _G.ananistancommandcenterOrbitDistance, function(value)
    _G.ananistancommandcenterOrbitDistance = value
end)

createSlider("Hız", 65, 0.2, 5, _G.ananistancommandcenterOrbitSpeed, function(value)
    _G.ananistancommandcenterOrbitSpeed = value
end)

_G.ananistancommandcenterBodycamPlayersScroll =
    Instance.new("ScrollingFrame")

scroll = _G.ananistancommandcenterBodycamPlayersScroll
scroll.Name = "PlayersList"
scroll.Size = UDim2.new(1, -10, 0, 260)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = _G.ananistancommandcenterTabPlayers
scroll.LayoutOrder = #_G.ananistancommandcenterTabPlayers:GetChildren()

listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
end)

function stopOrbit()
    if _G.ananistancommandcenterOrbitConnection then
        _G.ananistancommandcenterOrbitConnection:Disconnect()
        _G.ananistancommandcenterOrbitConnection = nil
    end

    _G.ananistancommandcenterOrbitTarget = nil
    orbitPanel.Visible = false
end

function startOrbit(target)
    stopOrbit()

    if target == Players.LocalPlayer then
        return
    end

    _G.ananistancommandcenterOrbitTarget = target
    _G.ananistancommandcenterOrbitAngle = 0
    orbitPanel.Visible = true

    _G.ananistancommandcenterOrbitConnection = RunService.RenderStepped:Connect(function(dt)
        if not target.Parent then
            stopOrbit()
            return
        end

        local character = Players.LocalPlayer.Character
        local targetCharacter = target.Character

        local root = character and character:FindFirstChild("HumanoidRootPart")
        local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")

        if not root or not targetRoot or not humanoid or humanoid.Health <= 0 then
            return
        end

        _G.ananistancommandcenterOrbitAngle +=
            dt * _G.ananistancommandcenterOrbitSpeed

        local distance = _G.ananistancommandcenterOrbitDistance
        local angle = _G.ananistancommandcenterOrbitAngle

        local offset = Vector3.new(
            math.cos(angle) * distance,
            3,
            math.sin(angle) * distance
        )

        root.CFrame = CFrame.lookAt(
            targetRoot.Position + offset,
            targetRoot.Position
        )
    end)
end

_G.ananistancommandcenterRefreshPlayersTab = function()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("Frame") and child.Name == "PlayerRow" then
            child:Destroy()
        end
    end

    for _, target in ipairs(Players:GetPlayers()) do
        local row = Instance.new("Frame")
        row.Name = "PlayerRow"
        row.Size = UDim2.new(1, -8, 0, 72)
        row.BackgroundColor3 = Color3.fromRGB(38, 38, 40)
        row.BorderSizePixel = 0
        row.LayoutOrder = target.UserId
        row.Parent = scroll

        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(72, 72, 76)
        stroke.Thickness = 1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Parent = row

        local avatar = Instance.new("ImageLabel")
        avatar.Size = UDim2.new(0, 48, 0, 48)
        avatar.Position = UDim2.new(0, 9, 0.5, -24)
        avatar.BackgroundColor3 = Color3.fromRGB(52, 52, 55)
        avatar.BorderSizePixel = 0
        avatar.Parent = row
        Instance.new("UICorner", avatar).CornerRadius = UDim.new(0, 8)

        task.spawn(function()
            local ok, image = pcall(function()
                return Players:GetUserThumbnailAsync(
                    target.UserId,
                    Enum.ThumbnailType.HeadShot,
                    Enum.ThumbnailSize.Size100x100
                )
            end)

            if ok and avatar.Parent then
                avatar.Image = image
            end
        end)

        local name = Instance.new("TextLabel")
        name.Size = UDim2.new(1, -220, 0, 24)
        name.Position = UDim2.new(0, 65, 0, 9)
        name.BackgroundTransparency = 1
        name.Text = target.DisplayName
        name.TextColor3 = Color3.fromRGB(235, 238, 250)
        name.Font = Enum.Font.GothamBold
        name.TextSize = 12
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.TextTruncate = Enum.TextTruncate.AtEnd
        name.TextStrokeTransparency = 1
        name.Parent = row

        local username = Instance.new("TextLabel")
        username.Size = UDim2.new(1, -220, 0, 20)
        username.Position = UDim2.new(0, 65, 0, 33)
        username.BackgroundTransparency = 1
        username.Text = "@" .. target.Name
        username.TextColor3 = Color3.fromRGB(145, 153, 175)
        username.Font = Enum.Font.Gotham
        username.TextSize = 10
        username.TextXAlignment = Enum.TextXAlignment.Left
        username.TextTruncate = Enum.TextTruncate.AtEnd
        username.TextStrokeTransparency = 1
        username.Parent = row

        local function makeButton(text, width, xOffset, color, callback)
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(0, width, 0, 27)
            button.Position = UDim2.new(1, xOffset, 0.5, -13)
            button.BackgroundColor3 = color
            button.BorderSizePixel = 0
            button.Text = text
            button.TextColor3 = Color3.new(1, 1, 1)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 10
            button.TextStrokeTransparency = 1
            button.Parent = row

            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

            button.MouseButton1Click:Connect(callback)
            return button
        end

        makeButton("Teleport", 57, -188, Color3.fromRGB(70, 70, 74), function()
            if target == Players.LocalPlayer then return end

            local root = Players.LocalPlayer.Character
                and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local targetRoot = target.Character
                and target.Character:FindFirstChild("HumanoidRootPart")

            if root and targetRoot then
                root.CFrame = targetRoot.CFrame * CFrame.new(0, 3, 0)
            end
        end)

        makeButton("View", 48, -126, Color3.fromRGB(70, 70, 74), function()
            local camera = workspace.CurrentCamera
            local humanoid = target.Character
                and target.Character:FindFirstChildOfClass("Humanoid")

            if camera and humanoid then
                camera.CameraSubject = humanoid
            end
        end)

        if target ~= Players.LocalPlayer then
            local orbitButton
            orbitButton = makeButton("Orbit", 58, -73, Color3.fromRGB(70, 70, 74), function()
                if _G.ananistancommandcenterOrbitTarget == target then
                    stopOrbit()
                    orbitButton.Text = "Orbit"
                    orbitButton.BackgroundColor3 = Color3.fromRGB(70, 70, 74)
                else
                    for _, otherRow in ipairs(scroll:GetChildren()) do
                        if otherRow:IsA("Frame") then
                            for _, button in ipairs(otherRow:GetChildren()) do
                                if button:IsA("TextButton") and button.Text == "Orbit ON" then
                                    button.Text = "Orbit"
                                    button.BackgroundColor3 = Color3.fromRGB(70, 70, 74)
                                end
                            end
                        end
                    end
                    startOrbit(target)
                    orbitButton.Text = "Orbit ON"
                    orbitButton.BackgroundColor3 = Color3.fromRGB(70, 70, 74)
                end
            end)
        end
    end
end

Players.PlayerAdded:Connect(function()
    task.defer(_G.ananistancommandcenterRefreshPlayersTab)
end)

Players.PlayerRemoving:Connect(function(leavingPlayer)
    if _G.ananistancommandcenterOrbitTarget == leavingPlayer then
        stopOrbit()
    end

    task.defer(_G.ananistancommandcenterRefreshPlayersTab)
end)

_G.ananistancommandcenterRefreshPlayersTab()

-- Bodycam tabı kaldırıldı
if false then
_G.ananistancommandcenterTabBodycamsTitle = AddLabel(_G.ananistancommandcenterTabBodycams, "ANANISTAN Bodycam")
_G.ananistancommandcenterBodycamState.selectedPlayerLabel = AddLabel(_G.ananistancommandcenterTabBodycams, "Seçili Bodycam: " .. player.DisplayName)
_G.ananistancommandcenterBodycamState.statusLabel = AddLabel(_G.ananistancommandcenterTabBodycams, "Hazır | Maksimum 25 kayıt | " .. tostring(_G.ananistancommandcenterBodycamState.fileStatus or "Dosya belleği hazır"))
AddButton(_G.ananistancommandcenterTabBodycams, "● Kayda Başla", function()
    _G.ananistancommandcenterBodycamStart()
end)
AddButton(_G.ananistancommandcenterTabBodycams, "■ Kaydı Durdur & Kaydet", function()
    _G.ananistancommandcenterBodycamStop()
end)
AddButton(_G.ananistancommandcenterTabBodycams, "Tüm Kayıtları Sil", function()
    _G.ananistancommandcenterBodycamClearAll()
end)
AddButton(_G.ananistancommandcenterTabBodycams, "Kayıtları Dosyaya Kaydet", function()
    local ok = _G.ananistancommandcenterBodycamSaveToFile()
    if _G.ananistancommandcenterBodycamState.statusLabel then
        _G.ananistancommandcenterBodycamState.statusLabel.Text = ok and "Bodycam kayıtları dosyaya kaydedildi" or ("Kaydetme başarısız: " .. tostring(_G.ananistancommandcenterBodycamState.fileStatus or "bilinmeyen hata"))
    end
end)
AddButton(_G.ananistancommandcenterTabBodycams, "Dosyadan Kayıtları Yenile", function()
    local ok = _G.ananistancommandcenterBodycamLoadFromFile()
    if _G.ananistancommandcenterBodycamState.statusLabel then
        _G.ananistancommandcenterBodycamState.statusLabel.Text = ok and "Bodycam kayıtları dosyadan yüklendi" or ("Yükleme başarısız: " .. tostring(_G.ananistancommandcenterBodycamState.fileStatus or "dosya yok"))
    end
    _G.ananistancommandcenterBodycamRefreshList()
end)
_G.ananistancommandcenterTabBodycamsHint = AddLabel(_G.ananistancommandcenterTabBodycams, "Kayıtlar ilk şahıs olarak oynatılır. Üçüncü şahısta kayıt başlatsan bile playback kafanın konumundan ve kaydedilmiş bakış yönünden gider.", true)

_G.ananistancommandcenterBodycamListScroll = Instance.new("ScrollingFrame", _G.ananistancommandcenterTabBodycams)
_G.ananistancommandcenterBodycamListScroll.Size = UDim2.new(1, -10, 0, 250)
_G.ananistancommandcenterBodycamListScroll.BackgroundTransparency = 1
_G.ananistancommandcenterBodycamListScroll.ScrollBarThickness = 5
_G.ananistancommandcenterBodycamListScroll.CanvasSize = UDim2.new(0,0,0,0)
_G.ananistancommandcenterBodycamListScroll.Parent = _G.ananistancommandcenterTabBodycams
_G.ananistancommandcenterBodycamState.bodycamListFrame = _G.ananistancommandcenterBodycamListScroll
_G.ananistancommandcenterBodycamListLayout = Instance.new("UIListLayout", _G.ananistancommandcenterBodycamListScroll)
_G.ananistancommandcenterBodycamListLayout.Padding = UDim.new(0, 6)
_G.ananistancommandcenterBodycamListLayout.SortOrder = Enum.SortOrder.LayoutOrder
_G.ananistancommandcenterBodycamListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    _G.ananistancommandcenterBodycamListScroll.CanvasSize = UDim2.new(0,0,0,_G.ananistancommandcenterBodycamListLayout.AbsoluteContentSize.Y + 10)
end)
_G.ananistancommandcenterBodycamRefreshList()
end
_G.ananistancommandcenterRefreshPlayersTab()

AddLabel(tabMain, "ACC // Banlanırsanız hiç bir sorumluluk bize ait değildir // Eğer alttaki kişilerden biri değilseniz kim olduğunuzu biliyoruz", true)
AddLabel(tabMain, "Yapımcılar")

function AddCreatorCard(parent, displayName, profileUsername)
    local card = Instance.new("TextButton", parent)
    card.Size = UDim2.new(1, -10, 0, 62)
    card.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    card.Text = ""
    card.AutoButtonColor = true
    card.ZIndex = 7
    card.LayoutOrder = #parent:GetChildren()
    registerObj(card, "ButtonBG")

    local corner = Instance.new("UICorner", card)
    corner.CornerRadius = UDim.new(0, 8)

    local avatar = Instance.new("ImageLabel", card)
    avatar.Size = UDim2.new(0, 48, 0, 48)
    avatar.Position = UDim2.new(0, 7, 0.5, -24)
    avatar.BackgroundTransparency = 1
    avatar.ZIndex = 8

    local nameLabel = Instance.new("TextLabel", card)
    nameLabel.Size = UDim2.new(1, -70, 1, 0)
    nameLabel.Position = UDim2.new(0, 65, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = displayName
    nameLabel.TextColor3 = Color3.fromRGB(220, 220, 240)
    nameLabel.TextSize = 14
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextStrokeTransparency = 1
    nameLabel.ZIndex = 8
    registerObj(nameLabel, "Text")

    task.spawn(function()
        local ok, userId = pcall(function()
            return Players:GetUserIdFromNameAsync(profileUsername)
        end)

        if ok and userId then
            avatar.Image = string.format(
                "rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150",
                userId
            )

            card.MouseButton1Click:Connect(function()
                local profile = "https://www.roblox.com/users/" .. tostring(userId) .. "/profile"
                local copied = false

                pcall(function()
                    if setclipboard then
                        setclipboard(profile)
                        copied = true
                    end
                end)

                pcall(function()
                    if toclipboard and not copied then
                        toclipboard(profile)
                        copied = true
                    end
                end)

                notify(
                    displayName,
                    copied and "Profil bağlantısı panoya kopyalandı" or profile
                )
            end)
        end
    end)

    return card
end

AddCreatorCard(tabMain, "dutchvander4000 (Owner, Idea, Scripting)", "35YARGIC")
AddCreatorCard(tabMain, "arthurmorgan4000M (Founder, Owner, Idea, Scripting)", "Ananistan_Doom")
AddCreatorCard(tabMain, "imstillstand (Idea)", "UTKUATA35609")
AddLabel(tabMain, "BU SCRIPT ARTHURMORGAN4000 VE DUTCHVANDER4000 TARAFINDAN YAPILMIŞTIR TELİF HAKKI BİZE AİTTİR", true)

AddLabel(tabMain, "Whitelist")
AddCreatorCard(tabMain, "MERRYWEATHER_pipili (Yan Hesap)", "ananistan_military")
AddCreatorCard(tabMain, "Narvallar (Yan Hesap)", "Narvallar")

AddLabel(tabMain, "Ana Scriptler")
AddButton(tabMain, "ACC AI", runananistancommandcenterAI)
AddButton(tabMain, "ACC Fling", runananistancommandcenterPew)
AddButton(tabMain, "Infinite Yield", runInfiniteYield)
AddButton(tabMain, "Aimbot", function() pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/WhJDjCag"))() end) end)
AddButton(tabMain, "Remote spy", function() pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/InfernusScripts/Ketamine/refs/heads/main/Ketamine.lua"))() end) end)
AddButton(tabMain, "Serverhop", function() serverHop(nil) end)
AddButton(tabMain, "PlaceId kopyala", function()
    local placeIdText = tostring(game.PlaceId)
    local copied = false
    pcall(function()
        if setclipboard then
            setclipboard(placeIdText)
            copied = true
        end
    end)
    if not copied then
        pcall(function()
            if toclipboard then
                toclipboard(placeIdText)
                copied = true
            end
        end)
    end
    notify("ACC Hub", copied and "PlaceId kopyalandı: " .. placeIdText or "Clipboard desteklenmiyor: " .. placeIdText)
end)

AddLabel(tabMain, "Server Bulucu")
serverPlayerCountBox = AddTextBox(tabMain, "İstenilen server popülasyonu sayısını gir", function() end)
AddButton(tabMain, "Server Bul", function()
    findServerByPlayerCount(serverPlayerCountBox.Text)
end)

AddLabel(tabMain, "Kullanıcı Sniper")
snipePlaceIdBox = AddTextBox(tabMain, "Oyun ve PlaceId", function() end)
snipePlaceIdBox.Text = tostring(game.PlaceId)
snipeUsernameBox = AddTextBox(tabMain, "Kullanıcı adı", function() end)
AddButton(tabMain, "Join", function()
    userSnipe(snipePlaceIdBox.Text, snipeUsernameBox.Text)
end)
AddLabel(tabMain, "BlackList")
AddCreatorCard(tabMain, "wh*t", "turkyoutube1")
AddCreatorCard(tabMain, "l*ccey", "babaanne_para198")
AddCreatorCard(tabMain, "em*r", "Emodka123321")
AddCreatorCard(tabMain, "*fra", "Afraistee12")
AddCreatorCard(tabMain, "d*mir", "XxDemir_3555")
function AddCreatorCard(parent, imageId, textContent)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 50)
    card.BackgroundTransparency = 1
    card.Parent = parent
    card.LayoutOrder = #parent:GetChildren()

    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(0, 40, 0, 40)
    img.Position = UDim2.new(0, 5, 0, 5)
    img.BackgroundTransparency = 1
    img.Image = "rbxassetid://" .. imageId
    img.Parent = card

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, -55, 1, 0)
    txt.Position = UDim2.new(0, 55, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Text = textContent
    txt.TextColor3 = Color3.new(1, 1, 1)
    txt.TextSize = 16
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.TextStrokeTransparency = 1
    txt.Parent = card
end

AddLabel(tabMain, "Server infosu")
serverInfoLabel = AddLabel(tabMain, getServerInfoText(), true)
task.spawn(function()
    while serverInfoLabel and serverInfoLabel.Parent do
        serverInfoLabel.Text = getServerInfoText()
        task.wait(1)
    end
end)
AddButton(tabMain, "Rejoin", rejoinServer)
AddButton(tabMain, "Rıza Formu", function()
    task.spawn(function()
        local accepted = ACC_ShowPresenceConsent()
        if accepted then
            ACC_ConsentAcceptedThisRun = true
            _G.ACC_PresenceConsentAccepted = true
            notify("Rıza Formu", "Tercihin kaydedildi.")
        end
    end)
end)
AddButton(tabMain, "Hub Öldür", function() 
    pcall(function()
        if type(_G.ACC_LeavePresence) == "function" then _G.ACC_LeavePresence() end
    end)
    stopAimbot()
    stopKosatka()

    espEnabled = false
    parachuteEnabled = false
    fullbrightEnabled = false
    if parachuteConnection then parachuteConnection:Disconnect(); parachuteConnection = nil end
    if parachuteTrack then parachuteTrack:Stop(); parachuteTrack = nil end
    if _G.AnanistanInsert then _G.AnanistanInsert:Disconnect(); _G.AnanistanInsert = nil end
    if espLoopThread then task.cancel(espLoopThread); espLoopThread = nil end
    for _, conn in pairs(espConnections) do if conn then conn:Disconnect() end end
    espConnections = {}
    clearESP()
    pcall(unloadWorkspaceExplorer)
    if infiniteJumpConn then infiniteJumpConn:Disconnect(); infiniteJumpConn = nil end
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    workspace.Gravity = movementGravity
    local Lighting = game:GetService("Lighting")
    if oldLighting.Brightness then
        Lighting.Brightness = oldLighting.Brightness
        Lighting.ClockTime = oldLighting.ClockTime
        Lighting.FogEnd = oldLighting.FogEnd
        Lighting.GlobalShadows = oldLighting.GlobalShadows
        Lighting.OutdoorAmbient = oldLighting.OutdoorAmbient
    end
    if screenGui then screenGui:Destroy(); screenGui = nil end
    if _G.ananistancommandcenterCleanup then _G.ananistancommandcenterCleanup = nil end
end)

AddLabel(tabPlayer, "KARAKTERİNE BASAN MODLAR (yimmenü)")
kosatkaToggleFrame = AddToggle(tabPlayer, "Kosatka", kosatkaEnabled, function(state)
    toggleKosatka(state)
    if kosatkaHeightFrame then
        kosatkaHeightFrame.Visible = state
    end
end)
setKosatkaHeightSlider, kosatkaHeightFrame = AddSlider(tabPlayer, "Kosatka Yüksekliği", 0, 8, kosatkaHeight, function(val)
    setKosatkaHeight(val)
end)
kosatkaHeightFrame.Visible = kosatkaEnabled
AddToggle(tabPlayer, "Paraşüt", parachuteEnabled, function(state)
    local fakeBtn = {Text = ""}
    parachuteEnabled = not state
    runParachute(fakeBtn) 
end)
AddButton(tabPlayer, "Zarnovun scripti", function()
    loadstring(game:HttpGet('https://pastebin.com/raw/3Rnd9rHf'))()
end)
AddButton(tabPlayer, "Yaw Fly", runFly)
AddButton(tabPlayer, "Antigravity", function()
    pcall(function()
        loadstring(game:HttpGet("https://pastebin.com/raw/TPQRxApG"))()
    end)
end)
AddLabel(tabPlayer, "Hareket ayartaşağı")
setWalkUI = AddSlider(tabPlayer, "WalkSpeed", 0, 200, movementWalkSpeed, function(val)
    setWalkSpeed(val)
end)
setJumpUI = AddSlider(tabPlayer, "JumpPower", 0, 300, movementJumpPower, function(val)
    setJumpPower(val)
end)
setGravUI = AddSlider(tabPlayer, "Gravity", 0, 500, movementGravity, function(val)
    setGravity(val)
end)
AddButton(tabPlayer, "Hareket Ayarlarını Normale Çevir", function()
    if kosatkaEnabled then stopKosatka() end
    movementWalkSpeed = 16
    movementJumpPower = 50
    movementGravity = 196.2
    workspace.Gravity = 196.2
    if setWalkUI then setWalkUI(16) end
    if setJumpUI then setJumpUI(50) end
    if setGravUI then setGravUI(196.2) end
    pcall(function() setWalkSpeed(16) end)
    pcall(function() setJumpPower(50) end)
    pcall(function() setGravity(196.2) end)

    infiniteJumpEnabled = false
    if infiniteJumpConn then
        infiniteJumpConn:Disconnect()
        infiniteJumpConn = nil
    end

    noclipEnabled = false
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
        hum.UseJumpPower = true
        hum.JumpPower = 50
        hum.AutoRotate = true
    end

    if freezeCharacterEnabled then
        toggleFreezeCharacter(false)
    end
    freezeCharacterEnabled = false

    if char then
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.CanCollide = true
                obj.Anchored = false
            end
        end
    end
end)
AddToggle(tabPlayer, "Infinite Jump", infiniteJumpEnabled, function(state)
    toggleInfiniteJump(state)
end)
AddToggle(tabPlayer, "Noclip", noclipEnabled, function(state)
    toggleNoclip(state)
end)
AddToggle(tabPlayer, "Freeze Character", freezeCharacterEnabled, function(state)
    toggleFreezeCharacter(state)
end)
AddButton(tabPlayer, "Reset Character", resetCharacter)
AddLabel(tabPlayer, "Kısayollar")
AddToggle(tabPlayer, "Click-Teleport (Ctrl+Tık)", clickTPEnabled, function(s) clickTPEnabled = s end)
AddLabel(tabPlayer, "Güvenlik")
AddToggle(tabPlayer, "Anti-AFK (IDLE Engelleme)", antiAFKEnabled, function(s) toggleAntiAFK(s) end)
AddToggle(tabPlayer, "Anti-Void", false, function(s)
    antiVoidEnabled = s
    if s then startAntiVoid() else stopAntiVoid() end
end)

AddLabel(tabAimbot, "ANANISTAN Aimbot — Aktif (Mouse)")
AddToggle(tabAimbot, "Aim Lock", AA.aimLock, function(s)
    AA.aimLock = s
    if not s then
        AA.hold.aimLock = false
        if not AA.active("triggerBot") then AA.stopLoop() end
    end
end)
do
    local display = tostring(AA.aimLockKey):gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
    local lockKeyBtn = AddButton(tabAimbot, "Aim Lock Tuşu: [" .. display .. "]", function() end)
    local lockKeyLbl = lockKeyBtn:FindFirstChildOfClass("TextLabel")
    lockKeyBtn.MouseButton1Click:Connect(function()
        if AA.settingKey then return end
        AA.settingKey = true
        if lockKeyLbl then lockKeyLbl.Text = " Aim Lock Tuşu: Tuşa bas..." end
        local conn
        conn = UIS.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                AA.aimLockKey = inp.KeyCode
            elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
                AA.aimLockKey = Enum.UserInputType.MouseButton1
            elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
                AA.aimLockKey = Enum.UserInputType.MouseButton2
            else return end
            local kn = tostring(AA.aimLockKey):gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
            if lockKeyLbl then lockKeyLbl.Text = " Aim Lock Tuşu: [" .. kn .. "]" end
            AA.settingKey = false
            conn:Disconnect()
        end)
    end)
end
do
    local modeBtn = AddButton(tabAimbot, "Aim Lock Modu: " .. AA.aimLockMode, function() end)
    local modeLbl = modeBtn:FindFirstChildOfClass("TextLabel")
    modeBtn.MouseButton1Click:Connect(function()
        AA.aimLockMode = (AA.aimLockMode == "toggle") and "hold" or "toggle"
        if modeLbl then modeLbl.Text = " Aim Lock Modu: " .. AA.aimLockMode end
    end)
end
AddToggle(tabAimbot, "Trigger Bot", AA.triggerBot, function(s)
    AA.triggerBot = s
    if not s then
        AA.hold.triggerBot = false
        if not AA.active("aimLock") then AA.stopLoop() end
    end
end)
do
    local display = tostring(AA.triggerKey):gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
    local trigKeyBtn = AddButton(tabAimbot, "Trigger Bot Tuşu: [" .. display .. "]", function() end)
    local trigKeyLbl = trigKeyBtn:FindFirstChildOfClass("TextLabel")
    trigKeyBtn.MouseButton1Click:Connect(function()
        if AA.settingKey then return end
        AA.settingKey = true
        if trigKeyLbl then trigKeyLbl.Text = " Trigger Bot Tuşu: Tuşa bas..." end
        local conn
        conn = UIS.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Keyboard then
                AA.triggerKey = inp.KeyCode
            elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
                AA.triggerKey = Enum.UserInputType.MouseButton1
            elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then
                AA.triggerKey = Enum.UserInputType.MouseButton2
            else return end
            local kn = tostring(AA.triggerKey):gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
            if trigKeyLbl then trigKeyLbl.Text = " Trigger Bot Tuşu: [" .. kn .. "]" end
            AA.settingKey = false
            conn:Disconnect()
        end)
    end)
end
do
    local modeBtn = AddButton(tabAimbot, "Trigger Bot Modu: " .. AA.triggerMode, function() end)
    local modeLbl = modeBtn:FindFirstChildOfClass("TextLabel")
    modeBtn.MouseButton1Click:Connect(function()
        AA.triggerMode = (AA.triggerMode == "toggle") and "hold" or "toggle"
        if modeLbl then modeLbl.Text = " Trigger Bot Modu: " .. AA.triggerMode end
    end)
end
AddLabel(tabAimbot, "ANANISTAN Filtreler")
AddToggle(tabAimbot, "Ölüleri Filtrele", AA.ignoreDead, function(s) AA.ignoreDead = s end)
AddToggle(tabAimbot, "Arkadaşları Filtrele", AA.ignoreFriends, function(s) AA.ignoreFriends = s end)
AddToggle(tabAimbot, "Takım Filtresi (aynı takımı yoksay)", AA.ignoreTeam, function(s) AA.ignoreTeam = s end)
AddTextBox(tabAimbot, "Filtrele (isimler, virgülle)", function(txt) AA.ignoreNames = txt end)
AddLabel(tabAimbot, "ANANISTAN FOV (Mouse/Camera merkezi, px)")
AddSlider(tabAimbot, "Aim FOV", 20, 500, AA.fov, function(val) AA.fov = val end)
AddTextBox(tabAimbot, "FOV sayı gir", function(txt)
    local n = tonumber(txt)
    if n then AA.fov = math.clamp(n, 1, 2000) end
end)
AddLabel(tabAimbot, "FOV HUD")
AddToggle(tabAimbot, "FOV Çemberini Göster", AA.fovVisible, function(state)
    AA.fovVisible = state and true or false
    AA.updateFovCircle()
end)
AddColorPicker(tabAimbot, "FOV Çember Rengi", AA.fovColor, function(color)
    AA.fovColor = color
    AA.updateFovCircle()
end)
AddSlider(tabAimbot, "FOV Çember Kalınlığı", 1, 4, AA.fovThickness, function(value)
    AA.fovThickness = value
    AA.updateFovCircle()
end)
AddSlider(tabAimbot, "FOV Çember Saydamlığı", 0, 90, math.floor((AA.fovTransparency or 0.18) * 100), function(value)
    AA.fovTransparency = value / 100
    AA.updateFovCircle()
end)
AddLabel(tabAimbot, "ANANISTAN Hedef")
do
    local targetBtn = AddButton(tabAimbot, "Hedef: " .. AA.targetPart, function() end)
    targetBtn.MouseButton1Click:Connect(function()
        AA.targetPart = (AA.targetPart == "Head") and "HumanoidRootPart" or "Head"
        local lbl = targetBtn:FindFirstChildOfClass("TextLabel")
        if lbl then lbl.Text = " Hedef: " .. AA.targetPart end
    end)
end
do
    local lockMethodBtn = AddButton(tabAimbot, "Kilitleme: " .. (AA.lockMethod or "Mouse"), function() end)
    local lockMethodLbl = lockMethodBtn:FindFirstChildOfClass("TextLabel")
    lockMethodBtn.MouseButton1Click:Connect(function()
        AA.lockMethod = (AA.lockMethod == "Camera") and "Mouse" or "Camera"
        if lockMethodLbl then lockMethodLbl.Text = " Kilitleme: " .. AA.lockMethod end
    end)
end

AddLabel(tabAimbot, "Akıllı Hesaplama")
local smartToggleUpdater
local predToggleUpdater
smartToggleUpdater = AddToggle(tabAimbot, "Akıllı Hesaplama", AA.smartCalc, function(s)
    AA.smartCalc = s and true or false
    if AA.smartCalc then
        AA.prediction = false
        if predToggleUpdater then pcall(predToggleUpdater, false) end
    end
end)
AddLabel(tabAimbot, "AI Prediction")
predToggleUpdater = AddToggle(tabAimbot, "AI Prediction", AA.prediction, function(s)
    AA.prediction = s and true or false
    if AA.prediction then
        AA.smartCalc = false
        if smartToggleUpdater then pcall(smartToggleUpdater, false) end
    end
end)
AddSlider(tabAimbot, "Prediction Miktarı", 0, 50, math.floor((AA.predictionAmount or 0.12) * 100), function(val)
    AA.predictionAmount = (tonumber(val) or 12) / 100
end)
AddLabel(tabAimbot, "Aim Part Seçme")
AddToggle(tabAimbot, "Aim Part Randomizer", AA.aimPartRandomizer, function(s)
    AA.aimPartRandomizer = s and true or false
    if AA.aimPartRandomizer then AA.autoAimPart = false end
end)
AddToggle(tabAimbot, "Oto Aim Part Seçici", AA.autoAimPart, function(s)
    AA.autoAimPart = s and true or false
    if AA.autoAimPart then AA.aimPartRandomizer = false end
end)
AddToggle(tabAimbot, "Duvar Kontrolü (Aimbot)", AA.wallCheck, function(s)
    AA.wallCheck = s and true or false
end)

AddLabel(tabUlasim, "Grapple")
AddButton(tabUlasim, "Grapple 1 (Çekme)", runSpiderWeb1)
AddButton(tabUlasim, "Grapple 2 (Tutunma)", runSpiderWeb2)

AddLabel(tabStudio, "Studio Araçları")
AddLabel(tabStudio, "Dex, Scene Creator ve Workspace Explorer bu bölümde toplanır.", true)
AddButton(tabStudio, "Dex Explorer", function()
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))()
    end)
end)
AddButton(tabStudio, "Scene Creator", function()
    pcall(function()
        loadstring(game:HttpGet("https://pastebin.com/raw/5JQcNHYZ"))()
    end)
end)

AddLabel(tabGames, "Oyunlar")
AddLabel(tabGames, "Bir oyun seç; her satır kendi oyun scriptlerini açar.", true)
AddButton(tabGames, "BRM5", function()
    pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/zfgWDHXC"))() end)
end)
AddButton(tabGames, "Evade", function()
    pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/Emerson2-creator/Scripts-Roblox/refs/heads/main/EvadeScript.lua"))() end)
end)
AddButton(tabGames, "Katil Porbo", function()
    pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/vS3pSfXF", true))() end)
end)
AddButton(tabGames, "Animal Hospital", function()
    pcall(function() loadstring(game:HttpGet("https://gist.githubusercontent.com/NoxScriptsZeN/92555dca436989a077ed25b172d4bc78/raw"))() end)
end)
AddButton(tabGames, "Evil Morty Sex", function()
    pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/6GH3j1Vj"))() end)
end)

do
tDGames.Btn.Visible = false
gameLibrary, gameLibraryData = CreateTab("Oyunlar")
gameLibraryData.Btn.LayoutOrder = 5
gameOldLayout = gameLibrary:FindFirstChildOfClass("UIListLayout")
if gameOldLayout then gameOldLayout:Destroy() end
gameLibrary.CanvasSize = UDim2.new(0, 0, 0, 410)
function gameNew(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
gameNew("TextLabel", {Size = UDim2.new(1, -18, 0, 35), Position = UDim2.new(0, 9, 0, 5), BackgroundTransparency = 1, Text = "Oyunlar", TextColor3 = Color3.fromRGB(245, 245, 250), Font = Enum.Font.GothamBold, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8, TextStrokeTransparency = 1}, gameLibrary)
gameNew("TextLabel", {Size = UDim2.new(1, -18, 0, 20), Position = UDim2.new(0, 10, 0, 40), BackgroundTransparency = 1, Text = "oyununu seç, sağdaki karttan scripti aç", TextColor3 = Color3.fromRGB(150, 150, 165), Font = Enum.Font.GothamMedium, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8, TextStrokeTransparency = 1}, gameLibrary)
gameNew("Frame", {Size = UDim2.new(1, -18, 0, 1), Position = UDim2.new(0, 9, 0, 71), BackgroundColor3 = Color3.fromRGB(82, 82, 98), BorderSizePixel = 0, ZIndex = 8}, gameLibrary)
gameSidebar = gameNew("ScrollingFrame", {Size = UDim2.new(0, 135, 0, 292), Position = UDim2.new(0, 9, 0, 86), BackgroundColor3 = Color3.fromRGB(8, 8, 10), BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 8}, gameLibrary)
gameNew("UICorner", {CornerRadius = UDim.new(0, 10)}, gameSidebar)
sideList = gameNew("UIListLayout", {Padding = UDim.new(0, 5)}, gameSidebar)
gameNew("UIPadding", {PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, gameSidebar)
gameGrid = gameNew("ScrollingFrame", {Size = UDim2.new(1, -162, 0, 292), Position = UDim2.new(0, 153, 0, 86), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 8}, gameLibrary)
gameGridLayout = gameNew("UIGridLayout", {CellSize = UDim2.new(0, 145, 0, 100), CellPadding = UDim2.new(0, 10, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, gameGrid)
-- Kartlar içerik alanına göre dört sütunla yeniden hesaplanır; dar ekranda taşmaz.
local function updateGameGridCells()
    local width = gameGrid.AbsoluteSize.X
    if width <= 0 then return end
    local columns = width >= 610 and 4 or (width >= 450 and 3 or 2)
    local cardWidth = math.floor((width - ((columns - 1) * 10)) / columns)
    gameGridLayout.CellSize = UDim2.fromOffset(math.max(118, cardWidth), 100)
end
gameGrid:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGameGridCells)
task.defer(updateGameGridCells)
gameTitle = gameNew("TextLabel", {Size = UDim2.new(1, -162, 0, 22), Position = UDim2.new(0, 153, 0, 64), BackgroundTransparency = 1, Text = "TÜM OYUNLAR", TextColor3 = Color3.fromRGB(175, 185, 220), Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8, TextStrokeTransparency = 1}, gameLibrary)
games = {

    {"Ftap", "Sandbox", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/JBT1fMAu"))()
        end)
    end},
        {"Ftap I Araç", "Sandbox", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/6TvSmXBy"))()
        end)
    end},

    {"Ftap I Füze", "Sandbox", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/MkxjDhL3"))()
        end)
    end},

    {"Ftap I Eşya", "Sandbox", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/nnwZSezd"))()
        end)
    end},

    {"Ftap I Roket", "Sandbox", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/JfuiC4za"))()
        end)
    end},

    {"Blackhawk Rescue Mission 5", "FPS", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/zfgWDHXC"))()
        end)
    end},

    {"Evade", "Survival", function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/Emerson2-creator/Scripts-Roblox/refs/heads/main/EvadeScript.lua"))()
        end)
    end},

    {"Katil Porbo", "Survival", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/vS3pSfXF", true))()
        end)
    end},

    {"Animal Hospital", "Horror", function()
        pcall(function()
            loadstring(game:HttpGet("https://gist.githubusercontent.com/NoxScriptsZeN/92555dca436989a077ed25b172d4bc78/raw"))()
        end)
    end},

    {"Evil Morty", "OTHER", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/6GH3j1Vj"))()
        end)
    end},

}
selectedGame = "TÜM OYUNLAR"
function buildGameCards(filter)
    for _, c in ipairs(gameGrid:GetChildren()) do if not c:IsA("UIGridLayout") then c:Destroy() end end
    for _, gameInfo in ipairs(games) do
        if filter == "TÜM OYUNLAR" or filter == gameInfo[2] then
            local card = gameNew("TextButton", {BackgroundColor3 = Color3.fromRGB(18, 18, 22), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 9}, gameGrid)
            gameNew("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
            gameNew("UIStroke", {Color = Color3.fromRGB(100, 100, 122), Transparency = .32, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, card)
            gameNew("TextLabel", {Size = UDim2.new(1, -18, 0, 32), Position = UDim2.new(0, 9, 0, 10), BackgroundTransparency = 1, Text = gameInfo[1], TextColor3 = Color3.fromRGB(245, 245, 250), Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10, TextStrokeTransparency = 1}, card)
            gameNew("TextLabel", {Size = UDim2.new(1, -18, 0, 17), Position = UDim2.new(0, 9, 0, 39), BackgroundTransparency = 1, Text = gameInfo[2] .. "  /  SCRIPT", TextColor3 = Color3.fromRGB(150, 170, 235), Font = Enum.Font.Code, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10, TextStrokeTransparency = 1}, card)
            local open = gameNew("TextLabel", {Size = UDim2.new(1, -18, 0, 16), Position = UDim2.new(0, 9, 1, -22), BackgroundTransparency = 1, Text = "AÇMAK İÇİN TIKLA", TextColor3 = Color3.fromRGB(160, 160, 170), Font = Enum.Font.GothamMedium, TextSize = 8, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10, TextStrokeTransparency = 1}, card)
            card.MouseButton1Click:Connect(gameInfo[3])
            card.MouseEnter:Connect(function() TweenService:Create(card, TweenInfo.new(.15), {BackgroundColor3 = Color3.fromRGB(31, 34, 44)}):Play() end)
            card.MouseLeave:Connect(function() TweenService:Create(card, TweenInfo.new(.15), {BackgroundColor3 = Color3.fromRGB(18, 18, 22)}):Play() end)
        end
    end
end
for _, category in ipairs({"TÜM OYUNLAR", "Sandbox", "FPS", "Survival", "Horror", "OTHER"}) do
    local b = gameNew("TextButton", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0, Text = "  " .. category, TextColor3 = Color3.fromRGB(205, 205, 215), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium, TextSize = 10, ZIndex = 9, TextStrokeTransparency = 1}, gameSidebar)
    gameNew("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    b.MouseButton1Click:Connect(function() selectedGame = category; gameTitle.Text = category; buildGameCards(category) end)
end
buildGameCards(selectedGame)
end

do
    AddLabel(tabScripts, "Hazır Scriptler")
    AddButton(tabScripts, "FTAP", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/JBT1fMAu"))()
        end)
    end)
    AddButton(tabScripts, "Bodycam", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/HSQ9dyXt"))()
        end)
    end)
    AddButton(tabScripts, "Telekinesis", function()
        pcall(function()
            loadstring(game:HttpGet("https://pastebin.com/raw/QAsFzqSh"))()
        end)
    end)
        AddButton(tabScripts, "Emote", function()
        pcall(function()
            loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-7yd7-I-Emote-Script-48024"))()
        end)
    end)
    AddLabel(tabScripts, "Kendi Scriptini Kaydet / Çalıştır")
    local customScriptNameBox = AddTextBox(tabScripts, "Script adı...", function() end)
    local customScriptCodeBox = AddTextBox(tabScripts, "Script kodunu yapıştır (loadstring içeriği)...", function() end)
    customScriptCodeBox.MultiLine = true
    customScriptCodeBox.TextWrapped = false
    customScriptCodeBox.TextYAlignment = Enum.TextYAlignment.Top
    customScriptCodeBox.Size = UDim2.new(1, -10, 0, 120)

    local scriptsSlotsData = {}
    local function saveScriptsSlotsToFile()
        if writefile then
            pcall(function()
                writefile("ananite_hub_scripts.json", HttpService:JSONEncode(scriptsSlotsData))
            end)
        end
    end
    local function loadScriptsSlotsFromFile()
        if isfile and isfile("ananite_hub_scripts.json") then
            local ok, res = pcall(function()
                return HttpService:JSONDecode(readfile("ananite_hub_scripts.json"))
            end)
            if ok and type(res) == "table" then
                return res
            end
        end
        return {}
    end
    scriptsSlotsData = loadScriptsSlotsFromFile()
    local editingSlotName = nil

    local function rebuildScriptsSlotsUI()
        for _, child in pairs(tabScripts:GetChildren()) do
            if child:IsA("Frame") and child.Name == "ScriptSlotEntry" then
                child:Destroy()
            end
        end
        for slotName, data in pairs(scriptsSlotsData) do
            local entry = Instance.new("Frame", tabScripts)
            entry.Name = "ScriptSlotEntry"
            entry.Size = UDim2.new(1, -10, 0, 52)
            entry.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
            entry.ZIndex = 7
            entry.LayoutOrder = #tabScripts:GetChildren()
            registerObj(entry, "ButtonBG")
            local entryCorner = Instance.new("UICorner", entry)
            entryCorner.CornerRadius = UDim.new(0, 8)
            local label = Instance.new("TextLabel", entry)
            label.Size = UDim2.new(0.34, 0, 1, 0)
            label.Position = UDim2.new(0, 10, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = slotName
            label.TextColor3 = Color3.fromRGB(220, 220, 240)
            label.TextSize = 13
            label.Font = Enum.Font.GothamMedium
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextStrokeTransparency = 1
            label.ZIndex = 8
            registerObj(label, "Text")
            local loadBtn = Instance.new("TextButton", entry)
            loadBtn.Size = UDim2.new(0.15, -4, 0, 30)
            loadBtn.Position = UDim2.new(0.36, 0, 0.5, -15)
            loadBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
            loadBtn.Text = "Çalıştır"
            loadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 11
            loadBtn.TextStrokeTransparency = 1
            loadBtn.ZIndex = 8
            local loadBtnCorner = Instance.new("UICorner", loadBtn)
            loadBtnCorner.CornerRadius = UDim.new(0, 6)
            loadBtn.MouseButton1Click:Connect(function()
                pcall(function()
                    if data.Source then
                        loadstring(data.Source)()
                    end
                end)
            end)
            local editBtn = Instance.new("TextButton", entry)
            editBtn.Size = UDim2.new(0.15, -4, 0, 30)
            editBtn.Position = UDim2.new(0.52, 0, 0.5, -15)
            editBtn.BackgroundColor3 = Color3.fromRGB(70, 100, 165)
            editBtn.Text = "Düzenle"
            editBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            editBtn.Font = Enum.Font.GothamBold
            editBtn.TextSize = 10
            editBtn.TextStrokeTransparency = 1
            editBtn.ZIndex = 8
            Instance.new("UICorner", editBtn).CornerRadius = UDim.new(0, 6)
            editBtn.MouseButton1Click:Connect(function()
                editingSlotName = slotName
                customScriptNameBox.Text = slotName
                customScriptCodeBox.Text = data.Source or ""
            end)
            local copyBtn = Instance.new("TextButton", entry)
            copyBtn.Size = UDim2.new(0.15, -4, 0, 30)
            copyBtn.Position = UDim2.new(0.68, 0, 0.5, -15)
            copyBtn.BackgroundColor3 = Color3.fromRGB(90, 90, 100)
            copyBtn.Text = "Kopyala"
            copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            copyBtn.Font = Enum.Font.GothamBold
            copyBtn.TextSize = 10
            copyBtn.TextStrokeTransparency = 1
            copyBtn.ZIndex = 8
            Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 6)
            copyBtn.MouseButton1Click:Connect(function()
                pcall(function() if setclipboard then setclipboard(data.Source or "") end end)
                local duplicateName = slotName .. " Kopya"
                local suffix = 2
                while scriptsSlotsData[duplicateName] do
                    duplicateName = slotName .. " Kopya " .. suffix
                    suffix += 1
                end
                scriptsSlotsData[duplicateName] = {Source = data.Source or ""}
                saveScriptsSlotsToFile()
                rebuildScriptsSlotsUI()
            end)
            local deleteBtn = Instance.new("TextButton", entry)
            deleteBtn.Size = UDim2.new(0.15, -4, 0, 30)
            deleteBtn.Position = UDim2.new(0.84, 0, 0.5, -15)
            deleteBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
            deleteBtn.Text = "Sil"
            deleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            deleteBtn.Font = Enum.Font.GothamBold
            deleteBtn.TextSize = 11
            deleteBtn.TextStrokeTransparency = 1
            deleteBtn.ZIndex = 8
            local deleteBtnCorner = Instance.new("UICorner", deleteBtn)
            deleteBtnCorner.CornerRadius = UDim.new(0, 6)
            deleteBtn.MouseButton1Click:Connect(function()
                scriptsSlotsData[slotName] = nil
                saveScriptsSlotsToFile()
                rebuildScriptsSlotsUI()
            end)
        end
    end

    AddButton(tabScripts, "Kodu Kaydet", function()
        local name = customScriptNameBox.Text
        local code = customScriptCodeBox.Text
        if name == "" or code == "" then return end
        if editingSlotName and editingSlotName ~= name then
            scriptsSlotsData[editingSlotName] = nil
        end
        scriptsSlotsData[name] = {Source = code}
        editingSlotName = nil
        saveScriptsSlotsToFile()
        rebuildScriptsSlotsUI()
        customScriptNameBox.Text = ""
        customScriptCodeBox.Text = ""
    end)
    AddButton(tabScripts, "Kodu Direkt Çalıştır", function()
        local code = customScriptCodeBox.Text
        if code == "" then return end
        pcall(function()
            loadstring(code)()
        end)
    end)
    AddLabel(tabScripts, "Kayıtlı Script Slotları")
    rebuildScriptsSlotsUI()
end

do
_ACCLibrary = {}
tDScripts.Btn.Visible = false
_ACCLibrary.scriptLibrary, _ACCLibrary.scriptLibraryData = CreateTab("Scriptler")
_ACCLibrary.scriptLibraryData.Btn.LayoutOrder = 12
_ACCLibrary.oldScriptLayout = _ACCLibrary.scriptLibrary:FindFirstChildOfClass("UIListLayout")
if _ACCLibrary.oldScriptLayout then _ACCLibrary.oldScriptLayout:Destroy() end
_ACCLibrary.scriptLibrary.CanvasSize = UDim2.new(0, 0, 0, 610)
function libNew(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
_ACCLibrary.libTitle = libNew("TextLabel", {Size = UDim2.new(.55, 0, 0, 42), Position = UDim2.new(0, 8, 0, 4), BackgroundTransparency = 1, Text = "Script library", TextColor3 = Color3.fromRGB(245, 245, 250), Font = Enum.Font.GothamBold, TextSize = 25, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8, TextStrokeTransparency = 1}, _ACCLibrary.scriptLibrary)
_ACCLibrary.libSub = libNew("TextLabel", {Size = UDim2.new(.56, 0, 0, 20), Position = UDim2.new(0, 10, 0, 43), BackgroundTransparency = 1, Text = "ACC HUB  /  kendi scriptlerini sakla ve yönet", TextColor3 = Color3.fromRGB(145, 145, 160), Font = Enum.Font.GothamMedium, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8, TextStrokeTransparency = 1}, _ACCLibrary.scriptLibrary)
_ACCLibrary.libraryStatus = libNew("TextLabel", {Size = UDim2.new(.42, -10, 0, 22), Position = UDim2.new(.58, 0, 0, 12), BackgroundTransparency = 1, Text = "KAYITLI SCRIPT YOK", TextColor3 = Color3.fromRGB(155, 180, 255), Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8, TextStrokeTransparency = 1}, _ACCLibrary.scriptLibrary)
_ACCLibrary.libLine = libNew("Frame", {Size = UDim2.new(1, -16, 0, 1), Position = UDim2.new(0, 8, 0, 78), BackgroundColor3 = Color3.fromRGB(75, 75, 90), BorderSizePixel = 0, ZIndex = 8}, _ACCLibrary.scriptLibrary)
_ACCLibrary.scriptGrid = libNew("ScrollingFrame", {Size = UDim2.new(1, -16, 0, 250), Position = UDim2.new(0, 8, 0, 92), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(130, 140, 175), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 8}, _ACCLibrary.scriptLibrary)
_ACCLibrary.scriptGridLayout = libNew("UIGridLayout", {CellSize = UDim2.new(0, 125, 0, 92), CellPadding = UDim2.new(0, 10, 0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, _ACCLibrary.scriptGrid)
_ACCLibrary.editor = libNew("Frame", {Size = UDim2.new(1, -16, 0, 225), Position = UDim2.new(0, 8, 0, 362), BackgroundColor3 = Color3.fromRGB(10, 10, 13), BorderSizePixel = 0, ZIndex = 8}, _ACCLibrary.scriptLibrary)
libNew("UICorner", {CornerRadius = UDim.new(0, 12)}, _ACCLibrary.editor)
libNew("UIStroke", {Color = Color3.fromRGB(75, 80, 100), Transparency = .25, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, _ACCLibrary.editor)
_ACCLibrary.editorTitle = libNew("TextLabel", {Size = UDim2.new(.5, 0, 0, 30), Position = UDim2.new(0, 12, 0, 8), BackgroundTransparency = 1, Text = "SCRIPT EDITOR", TextColor3 = Color3.fromRGB(220, 225, 245), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9, TextStrokeTransparency = 1}, _ACCLibrary.editor)
_ACCLibrary.nameInput = libNew("TextBox", {Size = UDim2.new(1, -24, 0, 31), Position = UDim2.new(0, 12, 0, 40), BackgroundColor3 = Color3.fromRGB(20, 20, 25), BorderSizePixel = 0, PlaceholderText = "script adı", PlaceholderColor3 = Color3.fromRGB(115, 115, 130), Text = "", TextColor3 = Color3.fromRGB(240, 240, 245), Font = Enum.Font.GothamMedium, TextSize = 12, ClearTextOnFocus = false, ZIndex = 9, TextStrokeTransparency = 1}, _ACCLibrary.editor)
libNew("UICorner", {CornerRadius = UDim.new(0, 7)}, _ACCLibrary.nameInput)
_ACCLibrary.codeInput = libNew("TextBox", {Size = UDim2.new(1, -24, 0, 92), Position = UDim2.new(0, 12, 0, 79), BackgroundColor3 = Color3.fromRGB(15, 15, 19), BorderSizePixel = 0, PlaceholderText = "Lua kodunu buraya yapıştır...", PlaceholderColor3 = Color3.fromRGB(105, 105, 118), Text = "", TextColor3 = Color3.fromRGB(220, 225, 235), Font = Enum.Font.Code, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, MultiLine = true, ClearTextOnFocus = false, ZIndex = 9, TextStrokeTransparency = 1}, _ACCLibrary.editor)
libNew("UICorner", {CornerRadius = UDim.new(0, 7)}, _ACCLibrary.codeInput)
function libAction(text, x, color)
    local b = libNew("TextButton", {Size = UDim2.new(0, 92, 0, 30), Position = UDim2.new(0, x, 1, -40), BackgroundColor3 = color, BorderSizePixel = 0, Text = text, TextColor3 = Color3.fromRGB(255, 255, 255), Font = Enum.Font.GothamBold, TextSize = 10, ZIndex = 9, TextStrokeTransparency = 1}, _ACCLibrary.editor)
    libNew("UICorner", {CornerRadius = UDim.new(0, 7)}, b); return b
end
_ACCLibrary.saveLibBtn = libAction("KAYDET", 12, Color3.fromRGB(50, 125, 75))
_ACCLibrary.runLibBtn = libAction("ÇALIŞTIR", 112, Color3.fromRGB(55, 85, 145))
_ACCLibrary.copyLibBtn = libAction("KOPYALA", 212, Color3.fromRGB(65, 65, 76))
_ACCLibrary.deleteLibBtn = libAction("SİL", 312, Color3.fromRGB(145, 50, 55))
_ACCLibrary.libraryData, _ACCLibrary.editingLibraryName = {}, nil
function loadLibraryData()
    if isfile and isfile("ananite_hub_scripts.json") then
        local ok, decoded = pcall(function() return HttpService:JSONDecode(readfile("ananite_hub_scripts.json")) end)
        if ok and type(decoded) == "table" then return decoded end
    end
    return {}
end
function saveLibraryData()
    if writefile then pcall(function() writefile("ananite_hub_scripts.json", HttpService:JSONEncode(_ACCLibrary.libraryData)) end) end
end
function clearGrid()
    for _, child in ipairs(_ACCLibrary.scriptGrid:GetChildren()) do if not child:IsA("UIGridLayout") then child:Destroy() end end
end
function makeScriptCard(name, source, builtin)
    local card = libNew("TextButton", {BackgroundColor3 = Color3.fromRGB(19, 19, 23), BorderSizePixel = 0, Text = "", AutoButtonColor = false, ZIndex = 9}, _ACCLibrary.scriptGrid)
    libNew("UICorner", {CornerRadius = UDim.new(0, 10)}, card)
    libNew("UIStroke", {Color = Color3.fromRGB(94, 94, 112), Transparency = .3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, card)
    local icon = libNew("TextLabel", {Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Color3.fromRGB(240, 242, 250), Text = "ACC", TextColor3 = Color3.fromRGB(20, 24, 38), Font = Enum.Font.GothamBlack, TextSize = 10, ZIndex = 10, TextStrokeTransparency = 1}, card)
    libNew("UICorner", {CornerRadius = UDim.new(0, 8)}, icon)
    libNew("TextLabel", {Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 0, 57), BackgroundTransparency = 1, Text = name, TextColor3 = Color3.fromRGB(235, 235, 245), Font = Enum.Font.GothamBold, TextSize = 10, TextWrapped = true, ZIndex = 10, TextStrokeTransparency = 1}, card)
    card.MouseButton1Click:Connect(function()
        _ACCLibrary.editingLibraryName = builtin and nil or name
        _ACCLibrary.nameInput.Text, _ACCLibrary.codeInput.Text = name, source
        _ACCLibrary.libraryStatus.Text = builtin and ("HAZIR SCRIPT: " .. name) or ("DÜZENLENİYOR: " .. name)
    end)
end
function rebuildLibrary()
    clearGrid()
    makeScriptCard("Bodycam", "loadstring(game:HttpGet(\"https://pastebin.com/raw/HSQ9dyXt\"))()", true)
    makeScriptCard("Telekinesis", "loadstring(game:HttpGet(\"https://pastebin.com/raw/QAsFzqSh\"))()", true)
        makeScriptCard("Emote", " loadstring(game:HttpGet(\"https://scriptblox.com/raw/Universal-Script-7yd7-I-Emote-Script-48024\"))()", true)
    for name, data in pairs(_ACCLibrary.libraryData) do makeScriptCard(name, data.Source or "", false) end
    local count = 0; for _ in pairs(_ACCLibrary.libraryData) do count += 1 end
    _ACCLibrary.libraryStatus.Text = count > 0 and (count .. " KAYITLI SCRIPT") or "KAYITLI SCRIPT YOK"
end
_ACCLibrary.libraryData = loadLibraryData()
_ACCLibrary.saveLibBtn.MouseButton1Click:Connect(function()
    local name, code = _ACCLibrary.nameInput.Text, _ACCLibrary.codeInput.Text
    if name == "" or code == "" then return end
    if _ACCLibrary.editingLibraryName and _ACCLibrary.editingLibraryName ~= name then _ACCLibrary.libraryData[_ACCLibrary.editingLibraryName] = nil end
    _ACCLibrary.libraryData[name] = {Source = code}; _ACCLibrary.editingLibraryName = name; saveLibraryData(); rebuildLibrary()
end)
_ACCLibrary.runLibBtn.MouseButton1Click:Connect(function() if _ACCLibrary.codeInput.Text ~= "" then pcall(function() loadstring(_ACCLibrary.codeInput.Text)() end) end end)
_ACCLibrary.copyLibBtn.MouseButton1Click:Connect(function() pcall(function() if setclipboard then setclipboard(_ACCLibrary.codeInput.Text) end end) end)
_ACCLibrary.deleteLibBtn.MouseButton1Click:Connect(function() if _ACCLibrary.editingLibraryName then _ACCLibrary.libraryData[_ACCLibrary.editingLibraryName] = nil; _ACCLibrary.editingLibraryName = nil; _ACCLibrary.nameInput.Text = ""; _ACCLibrary.codeInput.Text = ""; saveLibraryData(); rebuildLibrary() end end)
rebuildLibrary()
end


thirdPersonEnabled = false
thirdPersonRenderName = "Hub_ThirdPersonVisibility"

function setThirdPerson(state)
    thirdPersonEnabled = state

    RunService:UnbindFromRenderStep(thirdPersonRenderName)

    if state then
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 30

        RunService:BindToRenderStep(
            thirdPersonRenderName,
            Enum.RenderPriority.Camera.Value + 1,
            function()
                local character = player.Character
                local camera = workspace.CurrentCamera

                if not character or not camera then return end

                local head = character:FindFirstChild("Head")
                if not head then return end

                local distance = (camera.CFrame.Position - head.Position).Magnitude
                local firstPerson = distance < 1.5

                for _, obj in ipairs(character:GetDescendants()) do
                    if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
                        obj.LocalTransparencyModifier = firstPerson and 1 or 0
                    end
                end
            end
        )
    else
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 128

        if player.Character then
            for _, obj in ipairs(player.Character:GetDescendants()) do
                if obj:IsA("BasePart") then
                    obj.LocalTransparencyModifier = 0
                end
            end
        end
    end
end

player.CharacterAdded:Connect(function()
    task.wait(0.5)

    if thirdPersonEnabled then
        setThirdPerson(true)
    end
end)

AddLabel(tabVisuals, "Kamera")

thirdPersonToggle = AddToggle(
    tabVisuals,
    "Force Third Person + Character Visibility",
    false,
    function(state)
        setThirdPerson(state)
    end
)

AddLabel(tabVisuals, "ESP")

espKeyBtn = AddButton(tabVisuals, "ESP Aç/Kapat: [T]", function() end)
espKeyLabel = espKeyBtn:FindFirstChildOfClass("TextLabel")

updateESPUIs = {}

updateESPUIs.master = AddToggle(tabVisuals, "ESP Aktif", espEnabled, function(state)
    espEnabled = state

    if espEnabled then
        for _, conn in pairs(espConnections) do
            if conn then conn:Disconnect() end
        end

        espConnections = {}

        local function setupForPlayer(p)
            if p == player then return end

            table.insert(espConnections, p.CharacterAdded:Connect(function(char)
                local root = char:WaitForChild("HumanoidRootPart", 10)
                if root and espEnabled then buildESP(p) end
            end))

            if p.Character then
                pcall(function() buildESP(p) end)
            end
        end

        for _, p in pairs(Players:GetPlayers()) do
            setupForPlayer(p)
        end

        table.insert(espConnections, Players.PlayerAdded:Connect(setupForPlayer))

        table.insert(espConnections, Players.PlayerRemoving:Connect(function(p)
            if espObjects[p] then
                if espObjects[p].box then pcall(game.Destroy, espObjects[p].box) end
                if espObjects[p].billboard then pcall(game.Destroy, espObjects[p].billboard) end
                if espObjects[p].highlight then pcall(game.Destroy, espObjects[p].highlight) end
                espObjects[p] = nil
            end
        end))

        if not espLoopThread then
            espLoopThread = task.spawn(function()
                local refreshTimer = 0

                while espEnabled do
                    pcall(updateAllESP)

                    refreshTimer = refreshTimer + 0.2

                    if refreshTimer >= 30 then
                        refreshTimer = 0
                        clearESP()
                    end

                    task.wait(0.2)
                end
            end)
        end
    else
        clearESP()

        if espLoopThread then
            task.cancel(espLoopThread)
            espLoopThread = nil
        end

        for _, conn in pairs(espConnections) do
            if conn then conn:Disconnect() end
        end

        espConnections = {}
    end
end)

updateESPUIs.isim = AddToggle(tabVisuals, "İsim Çiz", espShowNames, function(s)
    espShowNames = s
end)

updateESPUIs.filterDead = AddToggle(tabVisuals, "Ölüleri Filtrele", espFilterDead, function(s)
    espFilterDead = s and true or false
end)
updateESPUIs.wallCheck = AddToggle(tabVisuals, "Duvar Kontrolü (ESP)", espWallCheck, function(s)
    espWallCheck = s and true or false
end)
updateESPUIs.health = AddToggle(tabVisuals, "Sağlık Çubuğu", espShowHealth, function(s)
    espShowHealth = s
end)

updateESPUIs.chams = AddToggle(tabVisuals, "Chams", espShowChams, function(s)
    espShowChams = s
end)

updateESPUIs.kutu = AddToggle(tabVisuals, "Kutu (Box)", espShowBoxes, function(s)
    espShowBoxes = s
end)

updateESPUIs.env = AddToggle(tabVisuals, "Envanter Gör", espShowInventory, function(s)
    espShowInventory = s
end)

AddLabel(tabVisuals, "ESP Mesafe Ayarı")

setDistSlider = AddSlider(tabVisuals, "Mesafe (Slider)", 0, 25000, espMaxDistance, function(val)
    espMaxDistance = val
    if distBox then distBox.Text = tostring(val) end
end)

distBox = AddTextBox(tabVisuals, "Mesafe Gir (Sayı)", function(txt)
    local val = tonumber(txt:match("%d+"))

    if val then
        val = math.clamp(val, 0, 25000)
        espMaxDistance = val
        distBox.Text = tostring(val)
        setDistSlider(val)
    end
end)

distBox.Text = tostring(espMaxDistance)

AddLabel(tabVisuals, "Workspace İsim ESP")

_G.ananistancommandcenterWorkspaceNameESPBoxVisuals = AddTextBox(
    tabVisuals,
    "Workspace obje adı gir...",
    function(text)
        pcall(function()
            _G.ananistancommandcenterNameSearchWorkspaceESP(text)
        end)
    end
)

AddButton(tabVisuals, "İsim ESP Temizle", function()
    pcall(function()
        _G.ananistancommandcenterClearWorkspaceESP()
    end)

    if _G.ananistancommandcenterWorkspaceNameESPBoxVisuals then
        _G.ananistancommandcenterWorkspaceNameESPBoxVisuals.Text = ""
    end
end)

AddLabel(tabVisuals, "ESP Renk Yönetimi")

updateESPUIs.friend = AddToggle(tabVisuals, "Arkadaş Rengi Kullan", espUseFriendColor, function(s)
    espUseFriendColor = s
end)

setFriendColorUI = AddColorPicker(tabVisuals, "Arkadaş Rengi", espFriendColor, function(c)
    espFriendColor = c
end)

updateESPUIs.customColor = AddToggle(tabVisuals, "ESP Rengi Kullan", espUseCustomColor, function(s)
    espUseCustomColor = s

    if s then
        espUseTeamColor = false
        updateESPUIs.teamColor(false)
    end
end)

setEspColorUI = AddColorPicker(tabVisuals, "ESP Rengi", espCustomColor, function(c)
    espCustomColor = c
    espUseCustomColor = true
    espUseTeamColor = false

    updateESPUIs.customColor(true)
    updateESPUIs.teamColor(false)
end)

updateESPUIs.teamColor = AddToggle(tabVisuals, "Takım Rengi Kullan", espUseTeamColor, function(s)
    espUseTeamColor = s

    if s then
        espUseCustomColor = false
        updateESPUIs.customColor(false)
    end
end)

AddLabel(tabVisuals, "Çevre")

updateESPUIs.bright = AddToggle(tabVisuals, "FullBright", false, function(state)
    local fakeBtn = {Text = ""}
    fullbrightEnabled = not state
    runFullbright(fakeBtn)
end)

espKeyBtn.MouseButton1Click:Connect(function()
    if settingESPKey or settingMenuKey then return end

    settingESPKey = true

    if espKeyLabel then
        espKeyLabel.Text = " ESP Tuşu: Tuşa bas..."
    end

    local conn

    conn = UIS.InputBegan:Connect(function(inp, gp)
        if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if gp then return end

        espToggleKey = inp.KeyCode

        local keyName = tostring(inp.KeyCode):gsub("Enum.KeyCode.", "")

        if espKeyLabel then
            espKeyLabel.Text = " ESP Aç/Kapat: [" .. keyName .. "]"
        end

        settingESPKey = false
        conn:Disconnect()
    end)
end)

AddLabel(tabDesigner, "Temalar")
AddLabel(tabDesigner, "Temalar — Strangers & Freaks")
AddButton(tabDesigner, "ϟϟ Theme (Varsayılan)", function() applyTheme("ϟϟ Theme") end)
AddButton(tabDesigner, "Kırmızı Theme", function() applyTheme("Kırmızı theme") end)
AddButton(tabDesigner, "Yeşil Theme", function() applyTheme("Yeşil theme") end)

AddLabel(tabDesigner, "Fobiler")
AddButton(tabDesigner, "Cyberpunk", function() applyTheme("Cyberpunk") end)
AddButton(tabDesigner, "Matrix ", function() applyTheme("Matrix") end)
AddButton(tabDesigner, "Toprak", function() applyTheme("Minecraft") end)
AddButton(tabDesigner, "Half-Life (Lambda)", function() applyTheme("Half-Life") end)
AddButton(tabDesigner, "Aero Glass (Glassmorphism)", function() applyTheme("Aero Glass") end)

AddLabel(tabDesigner, "Doğa")
AddButton(tabDesigner, "Space Void (Deep Purple)", function() applyTheme("Space Void") end)
AddButton(tabDesigner, "Sakura (Soft Pink)", function() applyTheme("Sakura") end)
AddButton(tabDesigner, "Desert Gold", function() applyTheme("Desert Gold") end)
AddButton(tabDesigner, "Ocean Deep (Turquoise)", function() applyTheme("Ocean Deep") end)
AddButton(tabDesigner, "Toxic Waste (Acid Green)", function() applyTheme("Toxic Waste") end)

AddLabel(tabDesigner, "StreSS")
AddButton(tabDesigner, "Bloodlust (True Black & Red)", function() applyTheme("Bloodlust") end)
AddButton(tabDesigner, "Midnight Gold (Premium Black)", function() applyTheme("Midnight Gold") end)
AddButton(tabDesigner, "Plague (Dark Mud)", function() applyTheme("Plague") end)

AddLabel(tabDesigner, "Retroslop")
AddButton(tabDesigner, "Dracula", function() applyTheme("Dracula") end)
AddButton(tabDesigner, "One Dark (Atom)", function() applyTheme("One Dark") end)
AddButton(tabDesigner, "Synthwave (Outrun)", function() applyTheme("Synthwave") end)

AddLabel(tabSettings, "Dil Ayarları")
local accLanguageStatus = AddLabel(tabSettings, ACC_Language == "English" and "Interface language: English" or "Arayüz dili: Türkçe", false)
local accLanguageButton
accLanguageButton = AddButton(tabSettings, ACC_Language == "English" and "Language: English  •  Switch" or "Dil: Türkçe  •  Değiştir", function()
    ACC_ApplyLanguage(ACC_Language == "English" and "Türkçe" or "English")
    accLanguageStatus.Text = ACC_Language == "English" and " Interface language: English" or " Arayüz dili: Türkçe"
    local accLanguageButtonLabel = accLanguageButton:FindFirstChildWhichIsA("TextLabel")
    if accLanguageButtonLabel then
        accLanguageButtonLabel.Text = ACC_Language == "English" and "Language: English  •  Switch" or "Dil: Türkçe  •  Değiştir"
    end
end)
local function ACC_RefreshTabLanguage()
    local tabNames = {
        {tD1, "Ana Sayfa"}, {tD2, "Oyuncu"}, {tD6, "Ulaşım"}, {tDStudio, "Studio"},
        {tDGames, "Oyunlar"}, {tD3, "Görseller"}, {tDAimbot, "Aimbot"},
        {tD4, "Ayarlar"}, {tD8, "Dizayn"}, {_G.ananistancommandcenterTabPlayersData, "Oyuncular"},
        {tDScripts, "Scriptler"}, {tDUsers, "Kullanıcılar"}, {styleTabData, "Stil"},
        {tDChangelogs, "Changelogs"}, {tDPrivacy, "Gizlilik"}
    }
    for _, item in ipairs(tabNames) do
        local tab = item[1]
        if tab and tab.Btn then
            tab.Btn.Text = ""
            if tab.Label then tab.Label.Text = ACC_Localize(item[2]) end
        end
    end
end
_G.ACC_ApplyTabLanguage = ACC_RefreshTabLanguage
ACC_RefreshTabLanguage()

AddLabel(tabSettings, "Menü Bilgileri")
AddLabel(tabSettings, "Seçtiğin Tuşlar:\nMenü Gizle/Aç: Ayarlar / Dizayn\nESP Aktif Etme: Görseller sekmesine bak\nAimbot: Aimbot sekmesinden ayarlanır\nW/S: Duvara Tırman (Aktifken)\nGrapple 2: E (Çek) / Q (Sal)", true)



_G.ACC_OpenedScripts = _G.ACC_OpenedScripts or {}
_G.ACC_ScriptGuiPositions = _G.ACC_ScriptGuiPositions or {}

-- ANANISTAN CONFIG + AUTOEXEC + EKSTRA (fixed)
do
    local CFG = {
        folder = "ACC_Hub_Configs",
        settings = "ACC_Hub_Settings.json",
        autoexec = "autoexec/ACC_Hub.lua",
        current = "default",
        autoLoad = nil,
    }

    local function notify(title, text, dur)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = title or "ACC Hub",
                Text = tostring(text or ""),
                Duration = dur or 3
            })
        end)
    end

    local function sanitizeName(name)
        name = tostring(name or "default"):gsub("^%s+", ""):gsub("%s+$", "")
        if name == "" then name = "default" end
        name = name:gsub("[^%w%_%-%s]", "")
        name = name:gsub("%s+", "_")
        if name == "" then name = "default" end
        return name
    end

    local function path(name)
        return CFG.folder .. "/" .. sanitizeName(name) .. ".json"
    end

    local function ensure()
        pcall(function()
            if type(makefolder) == "function" and type(isfolder) == "function" then
                if not isfolder(CFG.folder) then makefolder(CFG.folder) end
            end
        end)
    end

    local function readSettings()
        pcall(function()
            if type(isfile) == "function" and type(readfile) == "function" and isfile(CFG.settings) then
                local meta = HttpService:JSONDecode(readfile(CFG.settings))
                if type(meta) == "table" and type(meta.autoLoad) == "string" and meta.autoLoad ~= "" then
                    CFG.autoLoad = sanitizeName(meta.autoLoad)
                end
                if type(meta) == "table" and type(meta.lastConfig) == "string" then
                    CFG.current = sanitizeName(meta.lastConfig)
                end
            end
        end)
    end

    local function writeSettings()
        if type(writefile) ~= "function" then return false end
        local ok = pcall(function()
            writefile(CFG.settings, HttpService:JSONEncode({
                lastConfig = CFG.current,
                autoLoad = CFG.autoLoad,
                version = 3
            }))
        end)
        return ok
    end

    readSettings()

    local function list()
        local t = {}
        pcall(function()
            if type(listfiles) == "function" and type(isfolder) == "function" and isfolder(CFG.folder) then
                for _, f in pairs(listfiles(CFG.folder)) do
                    local n = tostring(f):match("([^/\\]+)%.json$")
                    if n then t[#t + 1] = n end
                end
            end
        end)
        table.sort(t)
        return t
    end

    local function colorToTable(c)
        if typeof(c) ~= "Color3" then return {255, 255, 255} end
        return {
            math.floor(c.R * 255 + 0.5),
            math.floor(c.G * 255 + 0.5),
            math.floor(c.B * 255 + 0.5)
        }
    end

    local function tableToColor(t)
        if type(t) ~= "table" then return Color3.fromRGB(255, 255, 255) end
        return Color3.fromRGB(
            math.clamp(tonumber(t[1]) or 255, 0, 255),
            math.clamp(tonumber(t[2]) or 255, 0, 255),
            math.clamp(tonumber(t[3]) or 255, 0, 255)
        )
    end

    local function keyToString(k)
        local s = tostring(k or "")
        s = s:gsub("Enum%.KeyCode%.", ""):gsub("Enum%.UserInputType%.", "")
        return s
    end

    local function stringToKey(s)
        if type(s) ~= "string" or s == "" then return nil end
        local ok, k = pcall(function() return Enum.KeyCode[s] end)
        if ok and k then return k end
        local ok2, u = pcall(function() return Enum.UserInputType[s] end)
        if ok2 and u then return u end
        return nil
    end

    local function collect()
        local data = {
            version = 2,
            currentTheme = currentTheme,
            silentAim = AA and AA.silentAim or false,
            wallhack = AA and AA.wallhack or false,
            aimLock = AA and AA.aimLock or false,
            triggerBot = AA and AA.triggerBot or false,
            aimLockKey = AA and keyToString(AA.aimLockKey) or "E",
            triggerBotKey = AA and keyToString(AA.triggerKey) or "Q",
            aimLockMode = AA and AA.aimLockMode or "toggle",
            triggerBotMode = AA and AA.triggerMode or "toggle",
            ignoreDead = AA and (AA.ignoreDead ~= false) or true,
            ignoreFriends = AA and AA.ignoreFriends or false,
            ignoreTeam = AA and AA.ignoreTeam or false,
            ignoreNames = AA and AA.ignoreNames or "",
            fov = AA and AA.fov or 120,
            fovVisible = AA and AA.fovVisible or false,
            fovColor = colorToTable(AA and AA.fovColor or Color3.fromRGB(65, 190, 255)),
            fovThickness = AA and AA.fovThickness or 1.5,
            fovTransparency = AA and AA.fovTransparency or 0.18,
            targetPart = AA and AA.targetPart or "Head",
            lockMethod = AA and AA.lockMethod or "Camera",
            prediction = AA and AA.prediction or false,
            smartCalc = AA and AA.smartCalc or false,
            aimPartRandomizer = AA and AA.aimPartRandomizer or false,
            autoAimPart = AA and AA.autoAimPart or false,
            wallCheck = AA and AA.wallCheck or false,
            espFilterDead = espFilterDead and true or false,
            espWallCheck = espWallCheck and true or false,
            predictionAmount = AA and AA.predictionAmount or 0.12,
            espEnabled = espEnabled and true or false,
            espShowNames = espShowNames and true or false,
            espShowChams = espShowChams and true or false,
            espShowBoxes = espShowBoxes and true or false,
            espShowInventory = espShowInventory and true or false,
            espShowHealth = espShowHealth and true or false,
            espMaxDistance = espMaxDistance or 5000,
            espUseCustomColor = espUseCustomColor and true or false,
            espUseTeamColor = espUseTeamColor and true or false,
            espUseFriendColor = espUseFriendColor and true or false,
            espCustomColor = colorToTable(espCustomColor),
            espFriendColor = colorToTable(espFriendColor),
            walkSpeed = movementWalkSpeed or 16,
            jumpPower = movementJumpPower or 50,
            gravity = movementGravity or workspace.Gravity,
            infiniteJump = infiniteJumpEnabled and true or false,
            noclip = noclipEnabled and true or false,
            clickTP = clickTPEnabled and true or false,
            antiAFK = antiAFKEnabled and true or false,
            antiVoid = antiVoidEnabled and true or false,
            menuToggleKey = keyToString(menuToggleKey),
            espToggleKey = keyToString(espToggleKey),
            fullbright = fullbrightEnabled and true or false,
            menuUserScale = menuUserScale or 1,
            animationSpeed = 1 / math.max(0.05, accMotionMultiplier or 1),
        }
        return data
    end

    local function applyESPFlags(data)
        if data.espShowNames ~= nil then espShowNames = data.espShowNames and true or false end
        if data.espShowChams ~= nil then espShowChams = data.espShowChams and true or false end
        if data.espShowBoxes ~= nil then espShowBoxes = data.espShowBoxes and true or false end
        if data.espShowInventory ~= nil then espShowInventory = data.espShowInventory and true or false end
        if data.espShowHealth ~= nil then espShowHealth = data.espShowHealth and true or false end
        if data.espMaxDistance then espMaxDistance = tonumber(data.espMaxDistance) or espMaxDistance end
        if data.espUseCustomColor ~= nil then espUseCustomColor = data.espUseCustomColor and true or false end
        if data.espUseTeamColor ~= nil then espUseTeamColor = data.espUseTeamColor and true or false end
        if data.espUseFriendColor ~= nil then espUseFriendColor = data.espUseFriendColor and true or false end
        if data.espCustomColor then espCustomColor = tableToColor(data.espCustomColor) end
        if data.espFriendColor then espFriendColor = tableToColor(data.espFriendColor) end

        if updateESPUIs then
            pcall(function()
                if updateESPUIs.isim then updateESPUIs.isim(espShowNames) end
                if updateESPUIs.chams then updateESPUIs.chams(espShowChams) end
                if updateESPUIs.kutu then updateESPUIs.kutu(espShowBoxes) end
                if updateESPUIs.env then updateESPUIs.env(espShowInventory) end
                if updateESPUIs.health then updateESPUIs.health(espShowHealth) end
                if updateESPUIs.customColor then updateESPUIs.customColor(espUseCustomColor) end
                if updateESPUIs.teamColor then updateESPUIs.teamColor(espUseTeamColor) end
                if updateESPUIs.friend then updateESPUIs.friend(espUseFriendColor) end
                if updateESPUIs.master then updateESPUIs.master(espEnabled) end
            end)
        end
    end

    local function apply(data)
        if type(data) ~= "table" then return false end

        if AA then
            AA.silentAim = data.silentAim and true or false
            AA.wallhack = data.wallhack and true or false
            AA.aimLock = data.aimLock and true or false
            AA.triggerBot = data.triggerBot and true or false
            AA.aimLockMode = data.aimLockMode or AA.aimLockMode or "toggle"
            AA.triggerMode = data.triggerBotMode or AA.triggerMode or "toggle"
            AA.ignoreDead = data.ignoreDead ~= false
            AA.ignoreFriends = data.ignoreFriends and true or false
            AA.ignoreTeam = data.ignoreTeam and true or false
            AA.ignoreNames = data.ignoreNames or ""
            if data.fov then AA.fov = tonumber(data.fov) or AA.fov end
            if data.fovVisible ~= nil then AA.fovVisible = data.fovVisible and true or false end
            if data.fovColor then AA.fovColor = tableToColor(data.fovColor) end
            if data.fovThickness then AA.fovThickness = tonumber(data.fovThickness) or AA.fovThickness end
            if data.fovTransparency ~= nil then AA.fovTransparency = tonumber(data.fovTransparency) or AA.fovTransparency end
            AA.targetPart = data.targetPart or AA.targetPart or "Head"
            AA.lockMethod = data.lockMethod or AA.lockMethod or "Camera"
            if data.prediction ~= nil then AA.prediction = data.prediction and true or false end
            if data.predictionAmount then AA.predictionAmount = tonumber(data.predictionAmount) or AA.predictionAmount end
            local alk = stringToKey(data.aimLockKey)
            if alk then AA.aimLockKey = alk end
            local tbk = stringToKey(data.triggerBotKey)
            if tbk then AA.triggerKey = tbk end
            pcall(function()
                if AA.silentAim or AA.wallhack then
                    if AA.setupSilent then AA.setupSilent() end
                end
                if AA.startLoop and (AA.aimLock or AA.triggerBot or AA.silentAim) then
                    AA.startLoop()
                end
            end)
        end

        -- Kaydedilmiş Sakura/özel tema bu sürümde açılışta geri yüklenmez.
        -- Varsayılan görünüm sabit siyah-beyaz kalır.
        pcall(function() applyTheme("ϟϟ Theme") end)

        if data.walkSpeed then pcall(function() setWalkSpeed(tonumber(data.walkSpeed) or 16) end) end
        if data.jumpPower then pcall(function() setJumpPower(tonumber(data.jumpPower) or 50) end) end
        if data.gravity then pcall(function() setGravity(tonumber(data.gravity) or workspace.Gravity) end) end
        if data.infiniteJump ~= nil then pcall(function() toggleInfiniteJump(data.infiniteJump and true or false) end) end
        if data.noclip ~= nil then pcall(function() toggleNoclip(data.noclip and true or false) end) end
        if data.clickTP ~= nil then clickTPEnabled = data.clickTP and true or false end
        if data.antiAFK ~= nil then pcall(function() toggleAntiAFK(data.antiAFK and true or false) end) end
        if data.antiVoid ~= nil then
            antiVoidEnabled = data.antiVoid and true or false
            if antiVoidEnabled then pcall(startAntiVoid) else pcall(stopAntiVoid) end
        end

        local mk = stringToKey(data.menuToggleKey)
        if mk then menuToggleKey = mk end
        local ek = stringToKey(data.espToggleKey)
        if ek then espToggleKey = ek end

        if data.fullbright ~= nil then
            local want = data.fullbright and true or false
            if fullbrightEnabled ~= want then
                local fakeBtn = {Text = ""}
                pcall(function() runFullbright(fakeBtn) end)
            end
        end

        if data.menuUserScale then
            menuUserScale = math.clamp(tonumber(data.menuUserScale) or menuUserScale, 0.82, 1.18)
            if menuScale then menuScale.Scale = menuUserScale end
        end
        if data.animationSpeed then
            accMotionMultiplier = 1 / math.max(0.05, tonumber(data.animationSpeed) or 1)
        end

        applyESPFlags(data)

        if data.espEnabled ~= nil then
            local wantEsp = data.espEnabled and true or false
            if wantEsp and not espEnabled then
                espEnabled = true
                if updateESPUIs and updateESPUIs.master then pcall(updateESPUIs.master, true) end
                pcall(function()
                    for _, conn in pairs(espConnections) do if conn then conn:Disconnect() end end
                    espConnections = {}
                    local function setupForPlayer(p)
                        if p == player then return end
                        table.insert(espConnections, p.CharacterAdded:Connect(function(char)
                            local root = char:WaitForChild("HumanoidRootPart", 10)
                            if root and espEnabled then buildESP(p) end
                        end))
                        if p.Character then pcall(function() buildESP(p) end) end
                    end
                    for _, p in pairs(Players:GetPlayers()) do setupForPlayer(p) end
                    table.insert(espConnections, Players.PlayerAdded:Connect(setupForPlayer))
                    table.insert(espConnections, Players.PlayerRemoving:Connect(function(p)
                        if espObjects[p] then
                            if espObjects[p].box then pcall(game.Destroy, espObjects[p].box) end
                            if espObjects[p].billboard then pcall(game.Destroy, espObjects[p].billboard) end
                            if espObjects[p].highlight then pcall(game.Destroy, espObjects[p].highlight) end
                            espObjects[p] = nil
                        end
                    end))
                    if not espLoopThread then
                        espLoopThread = task.spawn(function()
                            local refreshTimer = 0
                            while espEnabled do
                                pcall(updateAllESP)
                                refreshTimer = refreshTimer + 0.2
                                if refreshTimer >= 30 then refreshTimer = 0; clearESP() end
                                task.wait(0.2)
                            end
                        end)
                    end
                end)
            elseif not wantEsp and espEnabled then
                espEnabled = false
                pcall(clearESP)
                if espLoopThread then pcall(function() task.cancel(espLoopThread) end); espLoopThread = nil end
                for _, conn in pairs(espConnections) do if conn then pcall(function() conn:Disconnect() end) end end
                espConnections = {}
                if updateESPUIs and updateESPUIs.master then pcall(updateESPUIs.master, false) end
            end
        end

        -- Callback çağırmadan yalnızca görünümü senkronla; config yüklemek bir toggle'ı tersine çeviremez.
        pcall(function()
            ACC_SyncControl("Aim Lock", AA.aimLock)
            ACC_SyncControl("Trigger Bot", AA.triggerBot)
            ACC_SyncControl("Ölüleri Filtrele", AA.ignoreDead)
            ACC_SyncControl("Arkadaşları Filtrele", AA.ignoreFriends)
            ACC_SyncControl("Takım Filtresi (aynı takımı yoksay)", AA.ignoreTeam)
            ACC_SyncControl("AI Prediction", AA.prediction)
            ACC_SyncControl("FOV Çemberini Göster", AA.fovVisible)
            ACC_SyncControl("İsim Çiz", espShowNames)
            ACC_SyncControl("Sağlık Çubuğu", espShowHealth)
            ACC_SyncControl("Chams", espShowChams)
            ACC_SyncControl("Kutu (Box)", espShowBoxes)
            ACC_SyncControl("Envanter Gör", espShowInventory)
            ACC_SyncControl("Infinite Jump", infiniteJumpEnabled)
            ACC_SyncControl("Noclip", noclipEnabled)
            ACC_SyncControl("Click-Teleport (Ctrl+Tık)", clickTPEnabled)
            ACC_SyncControl("Anti-AFK (IDLE Engelleme)", antiAFKEnabled)
            ACC_SyncControl("Anti-Void", antiVoidEnabled)
            ACC_SyncSlider("Aim FOV", AA.fov)
            ACC_SyncSlider("Prediction Miktarı", (AA.predictionAmount or 0.12) * 100)
            ACC_SyncSlider("FOV Çember Kalınlığı", AA.fovThickness)
            ACC_SyncSlider("FOV Çember Saydamlığı", (AA.fovTransparency or 0) * 100)
            ACC_SyncSlider("Arayüz ölçeği", menuUserScale)
            ACC_SyncSlider("Animasyon hızı", 1 / math.max(0.05, accMotionMultiplier or 1))
            ACC_SyncSlider("Mesafe (Slider)", espMaxDistance)
            ACC_SyncColor("ESP Rengi", espCustomColor)
            ACC_SyncColor("Arkadaş Rengi", espFriendColor)
            ACC_SyncColor("FOV Çember Rengi", AA.fovColor)
            AA.updateFovCircle()
        end)

        return true
    end

    local function save(name)
        name = sanitizeName(name or CFG.current)
        ensure()
        local payload = collect()
        local ok, err = pcall(function()
            if type(writefile) ~= "function" then error("writefile yok") end
            writefile(path(name), HttpService:JSONEncode(payload))
        end)
        if ok then
            CFG.current = name
            writeSettings()
            return true, name
        end
        return false, tostring(err)
    end

    local function load(name)
        name = sanitizeName(name or CFG.current)
        local ok, data = pcall(function()
            if type(isfile) == "function" and isfile(path(name)) then
                return HttpService:JSONDecode(readfile(path(name)))
            end
            return nil
        end)
        if not ok or type(data) ~= "table" then
            return false, "dosya yok veya bozuk"
        end
        local aok = apply(data)
        if aok then
            CFG.current = name
            writeSettings()
            return true, name
        end
        return false, "apply başarısız"
    end

    local function delete(name)
        name = sanitizeName(name)
        if type(isfile) ~= "function" or type(delfile) ~= "function" then
            return false, "Dosya silme API'si desteklenmiyor."
        end
        if not isfile(path(name)) then
            return false, "Config dosyası bulunamadı."
        end
        local ok, err = pcall(function() delfile(path(name)) end)
        if not ok then return false, tostring(err) end
        if isfile(path(name)) then return false, "Dosya silinemedi." end

        if CFG.current == name then CFG.current = "default" end
        if CFG.autoLoad == name then CFG.autoLoad = nil end
        writeSettings()
        return true
    end

    task.spawn(function()
        task.wait(0.6)
        if CFG.autoLoad and CFG.autoLoad ~= "" then
            local ok, message = load(CFG.autoLoad)
            if not ok then
                notify("ACC Config", "Auto Load başarısız: " .. tostring(message), 4)
            else
                notify("ACC Config", "Auto Load: " .. CFG.autoLoad, 3)
            end
        end
    end)

    AddLabel(tabSettings, "ACC Config Manager")
    local statusLabel = AddLabel(tabSettings, "Durum: hazır | Aktif: " .. CFG.current, true)
    local nameBox = AddTextBox(tabSettings, "Config adı (default)", function() end)
    nameBox.Text = CFG.current
    local listLabel = AddLabel(tabSettings, "Kayıtlı: " .. table.concat(list(), ", "))

    local configListScroll = Instance.new("ScrollingFrame")
    configListScroll.Name = "ACC_ConfigSlotsScroll"
    configListScroll.Size = UDim2.new(1, -10, 0, 220)
    configListScroll.BackgroundColor3 = Color3.fromRGB(17, 17, 23)
    configListScroll.BackgroundTransparency = 0.15
    configListScroll.BorderSizePixel = 0
    configListScroll.ScrollBarThickness = 5
    configListScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    configListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    configListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    configListScroll.LayoutOrder = #tabSettings:GetChildren() + 1
    configListScroll.Parent = tabSettings
    Instance.new("UICorner", configListScroll).CornerRadius = UDim.new(0, 8)
    local configListPadding = Instance.new("UIPadding")
    configListPadding.PaddingTop = UDim.new(0, 5)
    configListPadding.PaddingBottom = UDim.new(0, 5)
    configListPadding.PaddingLeft = UDim.new(0, 5)
    configListPadding.PaddingRight = UDim.new(0, 5)
    configListPadding.Parent = configListScroll
    local configListLayout = Instance.new("UIListLayout")
    configListLayout.Padding = UDim.new(0, 5)
    configListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    configListLayout.Parent = configListScroll

    local function refreshListUI()
        local names = list()
        listLabel.Text = (#names > 0) and ("Kayıtlı: " .. table.concat(names, ", ")) or "Kayıtlı: (yok)"
        statusLabel.Text = "Durum: hazır | Aktif: " .. tostring(CFG.current)
        for _, child in ipairs(configListScroll:GetChildren()) do
            if child.Name == "AnanistanConfigSelectEntry" then child:Destroy() end
        end
        for _, name in ipairs(names) do
            local isActive = (name == CFG.current)
            local entry = Instance.new("Frame")
            entry.Name = "AnanistanConfigSelectEntry"
            entry.Size = UDim2.new(1, -10, 0, 44)
            entry.BackgroundColor3 = isActive and Color3.fromRGB(40, 70, 50) or Color3.fromRGB(32, 32, 45)
            entry.BorderSizePixel = 0
            entry.ZIndex = 7
            entry.LayoutOrder = #configListScroll:GetChildren()
            entry.Parent = configListScroll
            -- registerObj(entry, "ButtonBG") -- tıklamada renk kaymasını engelle
            Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 8)

            local accent = Instance.new("Frame")
            accent.Size = UDim2.new(0, 3, 1, -10)
            accent.Position = UDim2.new(0, 6, 0, 5)
            accent.BackgroundColor3 = isActive and Color3.fromRGB(80, 220, 120) or Color3.fromRGB(90, 90, 120)
            accent.BorderSizePixel = 0
            accent.ZIndex = 8
            accent.Parent = entry
            Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)
            registerObj(accent, "Accent")

            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, -240, 1, 0)
            nameLbl.Position = UDim2.new(0, 16, 0, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 13
            nameLbl.TextXAlignment = Enum.TextXAlignment.Left
            nameLbl.TextColor3 = Color3.fromRGB(230, 230, 245)
            nameLbl.Text = (isActive and "● " or "○ ") .. name
            nameLbl.TextStrokeTransparency = 1
            nameLbl.ZIndex = 8
            nameLbl.Parent = entry
            registerObj(nameLbl, "Text")

            local loadBtn = Instance.new("TextButton")
            loadBtn.Size = UDim2.new(0, 68, 0, 28)
            loadBtn.Position = UDim2.new(1, -222, 0.5, -14)
            loadBtn.BackgroundColor3 = Color3.fromRGB(50, 140, 70)
            loadBtn.Text = "Yükle"
            loadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            loadBtn.Font = Enum.Font.GothamBold
            loadBtn.TextSize = 12
            loadBtn.TextStrokeTransparency = 1
            loadBtn.ZIndex = 9
            loadBtn.AutoButtonColor = false
            loadBtn.Parent = entry
            Instance.new("UICorner", loadBtn).CornerRadius = UDim.new(0, 6)

            local autoBtn = Instance.new("TextButton")
            autoBtn.Size = UDim2.new(0, 68, 0, 28)
            autoBtn.Position = UDim2.new(1, -148, 0.5, -14)
            autoBtn.BackgroundColor3 = (CFG.autoLoad == name) and Color3.fromRGB(45, 105, 75) or Color3.fromRGB(65, 65, 78)
            autoBtn.Text = (CFG.autoLoad == name) and "AUTO: ON" or "AUTO: OFF"
            autoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            autoBtn.Font = Enum.Font.GothamBold
            autoBtn.TextSize = 9
            autoBtn.TextStrokeTransparency = 1
            autoBtn.ZIndex = 9
            autoBtn.AutoButtonColor = false
            autoBtn.Parent = entry
            Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)

            local delBtn = Instance.new("TextButton")
            delBtn.Size = UDim2.new(0, 68, 0, 28)
            delBtn.Position = UDim2.new(1, -74, 0.5, -14)
            delBtn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
            delBtn.Text = "Sil"
            delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            delBtn.Font = Enum.Font.GothamBold
            delBtn.TextSize = 12
            delBtn.TextStrokeTransparency = 1
            delBtn.ZIndex = 9
            delBtn.AutoButtonColor = false
            delBtn.Parent = entry
            Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 6)

            local hit = Instance.new("TextButton")
            hit.Size = UDim2.new(1, -240, 1, 0)
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.ZIndex = 9
            hit.Parent = entry
            hit.MouseButton1Click:Connect(function()
                nameBox.Text = name
                statusLabel.Text = "Durum: seçildi | " .. name
            end)

            loadBtn.MouseButton1Click:Connect(function()
                nameBox.Text = name
                local ok, msg = load(name)
                if ok then
                    statusLabel.Text = "Durum: yüklendi | Aktif: " .. name
                    notify("ACC Config", "Yüklendi: " .. name, 3)
                else
                    statusLabel.Text = "Durum: yükleme hatası | " .. tostring(msg)
                    notify("ACC Config", "Yüklenemedi: " .. tostring(msg), 4)
                end
                refreshListUI()
            end)

            autoBtn.MouseButton1Click:Connect(function()
                if CFG.autoLoad == name then
                    CFG.autoLoad = nil
                else
                    CFG.autoLoad = name
                end
                if not writeSettings() then
                    statusLabel.Text = "Durum: Auto Load tercihi kaydedilemedi."
                    notify("ACC Config", "Auto Load ayarı dosyaya yazılamadı.", 4)
                else
                    statusLabel.Text = CFG.autoLoad and ("Auto Load etkin: " .. CFG.autoLoad) or "Auto Load kapatıldı."
                end
                refreshListUI()
            end)

            delBtn.MouseButton1Click:Connect(function()
                local deleted, deleteError = delete(name)
                if deleted then
                    statusLabel.Text = "Durum: silindi | " .. name
                    notify("ACC Config", "Silindi: " .. name, 3)
                    if CFG.current == name then nameBox.Text = "default" end
                else
                    statusLabel.Text = "Durum: silme hatası | " .. tostring(deleteError)
                    notify("ACC Config", "Silinemedi: " .. tostring(deleteError), 4)
                end
                refreshListUI()
            end)
        end
    end

    AddButton(tabSettings, "Kaydet", function()
        local name = sanitizeName(nameBox.Text)
        nameBox.Text = name
        local ok, msg = save(name)
        if ok then
            statusLabel.Text = "Durum: kaydedildi | Aktif: " .. name
            notify("ACC Config", "Kaydedildi: " .. name, 3)
        else
            statusLabel.Text = "Durum: kayıt hatası | " .. tostring(msg)
            notify("ACC Config", "Kaydedilemedi: " .. tostring(msg), 4)
        end
        refreshListUI()
    end)

    AddButton(tabSettings, "Yükle", function()
        local name = sanitizeName(nameBox.Text)
        nameBox.Text = name
        local ok, msg = load(name)
        if ok then
            statusLabel.Text = "Durum: yüklendi | Aktif: " .. name
            notify("ACC Config", "Yüklendi: " .. name, 3)
        else
            statusLabel.Text = "Durum: yükleme hatası | " .. tostring(msg)
            notify("ACC Config", "Yüklenemedi: " .. tostring(msg), 4)
        end
        refreshListUI()
    end)

    AddButton(tabSettings, "Sil", function()
        local name = sanitizeName(nameBox.Text)
        if name == "" then return end
        local deleted, deleteError = delete(name)
        if deleted then
            statusLabel.Text = "Durum: silindi | " .. name
            notify("ACC Config", "Silindi: " .. name, 3)
            if CFG.current == name then nameBox.Text = "default" end
        else
            statusLabel.Text = "Durum: silme hatası | " .. tostring(deleteError)
            notify("ACC Config", "Silinemedi: " .. tostring(deleteError), 4)
        end
        refreshListUI()
    end)

    AddButton(tabSettings, "Listeyi Yenile", function()
        refreshListUI()
        notify("ACC Config", "Liste yenilendi", 2)
    end)

    AddLabel(tabSettings, "Kayıtlı Configler | Yükle / Sil / Auto Load")
    refreshListUI()

    AddLabel(tabSettings, "Ekstra")
    AddLabel(tabSettings, "Ayar Öner")
AddButton(tabSettings, "Ayar Öner (AI Analiz)", function()
    local lines = {}
    table.insert(lines, "=== ACC AYAR ÖNERİ ===")
    table.insert(lines, "Aim FOV: " .. tostring(AA.fov) .. (AA.fov > 180 and " → Yüksek; 90-140 arası önerilir." or " → Uygun aralıkta."))
    table.insert(lines, "AI Prediction: " .. (AA.prediction and "AÇIK" or "KAPALI") .. " | Akıllı Hesaplama: " .. (AA.smartCalc and "AÇIK" or "KAPALI"))
    if AA.prediction and AA.smartCalc then
        table.insert(lines, "Uyarı: İkisi birlikte olmamalı. Akıllı Hesaplama tercih edilir.")
    elseif not AA.prediction and not AA.smartCalc then
        table.insert(lines, "Öneri: Hareketli hedefler için Akıllı Hesaplama aç.")
    end
    table.insert(lines, "Aim Part: " .. tostring(AA.targetPart) .. " | Randomizer: " .. tostring(AA.aimPartRandomizer) .. " | Oto: " .. tostring(AA.autoAimPart))
    if not AA.autoAimPart then
        table.insert(lines, "Öneri: Duvarlı maplerde Oto Aim Part Seçici aç.")
    end
    table.insert(lines, "Duvar Kontrolü Aimbot: " .. tostring(AA.wallCheck) .. " | ESP: " .. tostring(espWallCheck))
    table.insert(lines, "ESP Ölü Filtre: " .. tostring(espFilterDead) .. " | ESP Aktif: " .. tostring(espEnabled))
    if not espFilterDead then
        table.insert(lines, "Öneri: Kalabalık sunucuda Ölüleri Filtrele aç.")
    end
    table.insert(lines, "Prediction Miktarı: " .. tostring(math.floor((AA.predictionAmount or 0.12)*100)) .. "%")
    table.insert(lines, "")
    table.insert(lines, "Hiçbir ayar otomatik değiştirilmedi. İstersen manuel uygula.")
    local text = table.concat(lines, "\n")
    pcall(function() if setclipboard then setclipboard(text) end end)
    notify("Ayar Öner", "Öneriler panoya kopyalandı. Ayarlar değişmedi.", 4)
    pcall(function()
        game.StarterGui:SetCore("SendNotification", {Title="Ayar Öner", Text="FOV/Prediction/ESP önerileri panoda.", Duration=5})
    end)
end)

AddButton(tabSettings, "Tüm Aimbot + ESP Kapat", function()
        if AA then
            AA.silentAim = false
            AA.wallhack = false
            AA.aimLock = false
            AA.triggerBot = false
            if AA.hold then
                AA.hold.aimLock = false
                AA.hold.triggerBot = false
            end
            if AA.stopLoop then pcall(AA.stopLoop) end
        end
        espEnabled = false
        pcall(clearESP)
        if espLoopThread then pcall(function() task.cancel(espLoopThread) end); espLoopThread = nil end
        notify("ACC Menu", "Aimbot + ESP kapatıldı", 3)
    end)

    AddButton(tabSettings, "FPS Göster", function()
        if _G.AnanistanFPS then
            pcall(function() _G.AnanistanFPS:Destroy() end)
            _G.AnanistanFPS = nil
            return
        end
        local gui = Instance.new("ScreenGui")
        gui.Name = "AnanistanFPS"
        gui.ResetOnSpawn = false
        gui.Parent = CoreGui
        _G.AnanistanFPS = gui
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 180, 0, 40)
        lbl.Position = UDim2.new(1, -190, 0, 10)
        lbl.BackgroundTransparency = 0.4
        lbl.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
        lbl.TextColor3 = Color3.fromRGB(0, 255, 120)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 14
        lbl.Text = "FPS: --"
        lbl.TextStrokeTransparency = 1
        lbl.Parent = gui
        Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
        local last, frames = tick(), 0
        RunService.RenderStepped:Connect(function()
            if not gui.Parent then return end
            frames = frames + 1
            if tick() - last >= 1 then
                lbl.Text = string.format("FPS: %d", frames)
                frames = 0
                last = tick()
            end
        end)
    end)
end


-- [[ ϟϟ YENİ SÜPER ÖZELLEŞTİRİLEBİLİR DİZAYN (CUSTOM DESIGNER) SEKMESİ ϟϟ ]] --
AddLabel(tabDesigner, "Kendi Temanı Yarat (Real-Time)")
menuKeyBtn = AddButton(tabDesigner, "Menü Aç/Kapat: [Insert]", function() end)
menuKeyLabel = menuKeyBtn:FindFirstChildOfClass("TextLabel")
menuKeyBtn.MouseButton1Click:Connect(function()
    if settingMenuKey or settingESPKey then return end
    settingMenuKey = true
    if menuKeyLabel then menuKeyLabel.Text = " Menü Tuşu: Tuşa bas..." end
    local conn
    conn = UIS.InputBegan:Connect(function(inp, gp)
        if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if gp then return end
        menuToggleKey = inp.KeyCode
        local keyName = tostring(inp.KeyCode):gsub("Enum.KeyCode.", "")
        if menuKeyLabel then menuKeyLabel.Text = " Menü Aç/Kapat: [" .. keyName .. "]" end
        settingMenuKey = false
        conn:Disconnect()
    end)
end)

AddLabel(tabDesigner, "Script Başlığı Değiştir")
AddTextBox(tabDesigner, "Örn: Ananistan Hub v3...", function(text)
    if text ~= "" then
        title.Text = text
    end
end)

AddLabel(tabDesigner, "Menü Arkaplan Resmi")

AddTextBox(tabDesigner, "Görsel URL veya AssetID girin...", function(url)
    pcall(function()
        if url == "" then
            bgImageLabel.Image = ""
            bgImageLabel.ImageTransparency = 1
            themeData["Custom Designer"].BGImage = ""
            themeData["Custom Designer"].BGImageTrans = 1
        else
            local cleanId = url:match("%d+")
            local finalImage = ""
            if cleanId then
                finalImage = "rbxthumb://type=Asset&id=" .. cleanId .. "&w=768&h=432"
            else
                finalImage = url
            end
            bgImageLabel.Image = finalImage
            bgImageLabel.ImageTransparency = 0.3
            themeData["Custom Designer"].BGImage = finalImage
            themeData["Custom Designer"].BGImageTrans = 0.3
        end
    end)
end)

AddSlider(tabDesigner, "Resim Belirginliği (Opaklık)", 0, 100, 30, function(val)
    pcall(function()
        local trans = (100 - val) / 100
        bgImageLabel.ImageTransparency = trans
        themeData["Custom Designer"].BGImageTrans = trans
    end)
end)

AddSlider(tabDesigner, "Resim Bulanıklığı (Blur Maske)", 0, 100, 0, function(val)
    pcall(function()
        local trans = (100 - val) / 100
        blurOverlay.BackgroundTransparency = trans
        themeData["Custom Designer"].BlurTrans = trans
    end)
end)

AddColorPicker(tabDesigner, "Ana Arkaplan Rengi", themeData["Custom Designer"].MainBG, function(col)
    themeData["Custom Designer"].MainBG = col
    applyTheme("Custom Designer")
end)

AddColorPicker(tabDesigner, "Üst Bar (Topbar) Rengi", themeData["Custom Designer"].TopbarBG, function(col)
    themeData["Custom Designer"].TopbarBG = col
    applyTheme("Custom Designer")
end)

AddColorPicker(tabDesigner, "Buton ve Panel Rengi", themeData["Custom Designer"].ButtonBG, function(col)
    themeData["Custom Designer"].ButtonBG = col
    themeData["Custom Designer"].UnselectedTabBtn = Color3.fromRGB(math.clamp(col.R*255-15,0,255), math.clamp(col.G*255-15,0,255), math.clamp(col.B*255-15,0,255))
    applyTheme("Custom Designer")
end)

AddColorPicker(tabDesigner, "Vurgu (Accent) Rengi", themeData["Custom Designer"].Accent, function(col)
    themeData["Custom Designer"].Accent = col
    applyTheme("Custom Designer")
end)

AddColorPicker(tabDesigner, "Yazı (Text) Rengi", themeData["Custom Designer"].Text, function(col)
    themeData["Custom Designer"].Text = col
    applyTheme("Custom Designer")
end)

AddSlider(tabDesigner, "Panel Saydamlığı (Opacity)", 0, 100, 10, function(val)
    themeData["Custom Designer"].MainTrans = val / 100
    themeData["Custom Designer"].TopbarTrans = math.clamp((val / 100) + 0.05, 0, 1)
    applyTheme("Custom Designer")
end)

AddSlider(tabDesigner, "Buton Saydamlığı (Opacity)", 0, 100, 0, function(val)
    themeData["Custom Designer"].ButtonTrans = val / 100
    applyTheme("Custom Designer")
end)

AddSlider(tabDesigner, "Köşe Yuvarlaklığı (Corner)", 0, 50, 22, function(val)
    corner.CornerRadius = UDim.new(0, val)
    topCorner.CornerRadius = UDim.new(0, val)
    imgCorner.CornerRadius = UDim.new(0, val)
    overlayCorner.CornerRadius = UDim.new(0, val)
end)

AddSlider(tabDesigner, "Menü Genişliği (Width)", 400, 1000, 800, function(val)
    mainFrame.Size = UDim2.new(0, val, 0, mainFrame.Size.Y.Offset)
    updateBlur()
end)

AddSlider(tabDesigner, "Menü Yüksekliği (Height)", 350, 800, 480, function(val)
    mainFrame.Size = UDim2.new(0, mainFrame.Size.X.Offset, 0, val)
    contentArea.Size = UDim2.new(1, -20, 1, -110)
    updateBlur()
end)

AddButton(tabDesigner, "Tasarladığım Temayı Uygula", function()
    applyTheme("Custom Designer")
end)

-- [[ ϟϟ TEMA SLOTLARI YÖNETİMİ (PERSISTENT / HARD SAVE) ϟϟ ]] --

slotsData = {}

function saveSlotsToFile()
    if writefile then
        pcall(function()
            writefile("ananite_hub_slots.json", HttpService:JSONEncode(slotsData))
        end)
    end
end

function loadSlotsFromFile()
    if isfile and isfile("ananite_hub_slots.json") then
        local ok, res = pcall(function()
            return HttpService:JSONDecode(readfile("ananite_hub_slots.json"))
        end)
        if ok and type(res) == "table" then
            return res
        end
    end
    return {}
end

slotsData = loadSlotsFromFile()

function rebuildSlotsUI()
    for _, child in pairs(tabSlots:GetChildren()) do
        if child:IsA("Frame") and child.Name == "SlotEntry" then
            child:Destroy()
        end
    end

    for slotName, data in pairs(slotsData) do
        local entry = Instance.new("Frame", tabSlots)
        entry.Name = "SlotEntry"
        entry.Size = UDim2.new(1, -10, 0, 45)
        entry.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        entry.ZIndex = 7
        entry.LayoutOrder = #tabSlots:GetChildren()
        registerObj(entry, "ButtonBG")
        
        local entryCorner = Instance.new("UICorner", entry)
        entryCorner.CornerRadius = UDim.new(0, 8)

        local label = Instance.new("TextLabel", entry)
        label.Size = UDim2.new(0.5, 0, 1, 0)
        label.Position = UDim2.new(0, 10, 0, 0)
        label.BackgroundTransparency = 1
        label.Text = slotName
        label.TextColor3 = Color3.fromRGB(220, 220, 240)
        label.TextSize = 13
        label.Font = Enum.Font.GothamMedium
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextStrokeTransparency = 1
        label.ZIndex = 8
        registerObj(label, "Text")

        local loadBtn = Instance.new("TextButton", entry)
        loadBtn.Size = UDim2.new(0.2, -5, 0, 30)
        loadBtn.Position = UDim2.new(0.6, 0, 0.5, -15)
        loadBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
        loadBtn.Text = "Yükle"
        loadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        loadBtn.Font = Enum.Font.GothamBold
        loadBtn.TextSize = 11
        loadBtn.TextStrokeTransparency = 1
        loadBtn.ZIndex = 8
        local loadBtnCorner = Instance.new("UICorner", loadBtn)
        loadBtnCorner.CornerRadius = UDim.new(0, 6)

        loadBtn.MouseButton1Click:Connect(function()
            pcall(function()
                if data.TitleText then title.Text = data.TitleText end
                
                themeData["Custom Designer"] = {
                    MainBG = Color3.fromRGB(data.MainBG[1], data.MainBG[2], data.MainBG[3]),
                    TopbarBG = Color3.fromRGB(data.TopbarBG[1], data.TopbarBG[2], data.TopbarBG[3]),
                    ButtonBG = Color3.fromRGB(data.ButtonBG[1], data.ButtonBG[2], data.ButtonBG[3]),
                    Accent = Color3.fromRGB(data.Accent[1], data.Accent[2], data.Accent[3]),
                    Text = Color3.fromRGB(data.Text[1], data.Text[2], data.Text[3]),
                    UnselectedTabBtn = Color3.fromRGB(
                        math.clamp(data.ButtonBG[1]-15, 0, 255),
                        math.clamp(data.ButtonBG[2]-15, 0, 255),
                        math.clamp(data.ButtonBG[3]-15, 0, 255)
                    ),
                    MainTrans = data.MainTrans or 0.1,
                    ButtonTrans = data.ButtonTrans or 0,
                    BGImage = data.BGImage or "",
                    BGImageTrans = data.BGImageTrans or 1,
                    BlurTrans = data.BlurTrans or 1
                }
                
                bgImageLabel.Image = themeData["Custom Designer"].BGImage
                bgImageLabel.ImageTransparency = themeData["Custom Designer"].BGImageTrans
                blurOverlay.BackgroundTransparency = themeData["Custom Designer"].BlurTrans
                
                if data.CornerRadius then
                    local r = data.CornerRadius
                    corner.CornerRadius = UDim.new(0, r)
                    topCorner.CornerRadius = UDim.new(0, r)
                    imgCorner.CornerRadius = UDim.new(0, r)
                    overlayCorner.CornerRadius = UDim.new(0, r)
                end
                if data.Width and data.Height then
                    mainFrame.Size = UDim2.new(0, data.Width, 0, data.Height)
                    contentArea.Size = UDim2.new(1, -20, 1, -110)
                    updateBlur()
                end
                
                applyTheme("Custom Designer")
            end)
        end)

        local deleteBtn = Instance.new("TextButton", entry)
        deleteBtn.Size = UDim2.new(0.2, -5, 0, 30)
        deleteBtn.Position = UDim2.new(0.8, 5, 0.5, -15)
        deleteBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        deleteBtn.Text = "Sil"
        deleteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        deleteBtn.Font = Enum.Font.GothamBold
        deleteBtn.TextSize = 11
        deleteBtn.TextStrokeTransparency = 1
        deleteBtn.ZIndex = 8
        local deleteBtnCorner = Instance.new("UICorner", deleteBtn)
        deleteBtnCorner.CornerRadius = UDim.new(0, 6)

        deleteBtn.MouseButton1Click:Connect(function()
            slotsData[slotName] = nil
            saveSlotsToFile()
            rebuildSlotsUI()
        end)
    end
end

AddLabel(tabSlots, "Tasarımı Kaydet")
slotNameInput = AddTextBox(tabSlots, "Yeni Slot Adı Yaz...", function() end)

AddButton(tabSlots, "Şu Anki Tasarımı Bu Slota Kaydet", function()
    local name = slotNameInput.Text
    if name == "" then return end
    
    local activeThemeData = themeData[currentTheme] or themeData["Custom Designer"]
    local mainBG_C = activeThemeData.MainBG
    local topbarBG_C = activeThemeData.TopbarBG
    local buttonBG_C = activeThemeData.ButtonBG
    local accent_C = activeThemeData.Accent
    local text_C = activeThemeData.Text
    
    slotsData[name] = {
        TitleText = title.Text,
        MainBG = {math.floor(mainBG_C.R*255), math.floor(mainBG_C.G*255), math.floor(mainBG_C.B*255)},
        TopbarBG = {math.floor(topbarBG_C.R*255), math.floor(topbarBG_C.G*255), math.floor(topbarBG_C.B*255)},
        ButtonBG = {math.floor(buttonBG_C.R*255), math.floor(buttonBG_C.G*255), math.floor(buttonBG_C.B*255)},
        Accent = {math.floor(accent_C.R*255), math.floor(accent_C.G*255), math.floor(accent_C.B*255)},
        Text = {math.floor(text_C.R*255), math.floor(text_C.G*255), math.floor(text_C.B*255)},
        MainTrans = activeThemeData.MainTrans,
        ButtonTrans = activeThemeData.ButtonTrans,
        BGImage = bgImageLabel.Image,
        BGImageTrans = bgImageLabel.ImageTransparency,
        BlurTrans = blurOverlay.BackgroundTransparency,
        CornerRadius = corner.CornerRadius.Offset,
        Width = mainFrame.Size.X.Offset,
        Height = mainFrame.Size.Y.Offset
    }
    
    saveSlotsToFile()
    rebuildSlotsUI()
    slotNameInput.Text = ""
end)

AddLabel(tabSlots, "Kayıtlı Profil Slotların")
rebuildSlotsUI()

AddLabel(tabUlasim, "Konumum")
coordLabel = AddLabel(tabUlasim, "X: 0  Y: 0  Z: 0")
task.spawn(function()
    while coordLabel and coordLabel.Parent do
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root and coordLabel then
            local p = root.Position
            coordLabel.Text = string.format(" X: %.1f  Y: %.1f  Z: %.1f", p.X, p.Y, p.Z)
        end
        task.wait(0.2)
    end
end)

AddLabel(tabUlasim, "Koordinata Işınlan")
coordInputFrame = Instance.new("Frame", tabUlasim)
coordInputFrame.Size = UDim2.new(1, -10, 0, 35)
coordInputFrame.BackgroundTransparency = 1
coordInputFrame.ZIndex = 7
coordInputFrame.LayoutOrder = #tabUlasim:GetChildren()

function CreateCoordBox(label, pos, parent)
    local l = Instance.new("TextLabel", parent)
    l.Size = UDim2.new(0, 20, 1, 0)
    l.Position = pos
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(220, 220, 240)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 14
    l.TextStrokeTransparency = 1
    l.ZIndex = 8
    registerObj(l, "Text")
    
    local b = AddTextBox(parent, "0", function() end)
    b.Size = UDim2.new(0.25, 0, 1, 0)
    b.Position = pos + UDim2.new(0, 20, 0, 0)
    b.Text = "0"
    b.ZIndex = 8
    return b
end

xBox = CreateCoordBox("X:", UDim2.new(0, 0, 0, 0), coordInputFrame)
yBox = CreateCoordBox("Y:", UDim2.new(0.33, 0, 0, 0), coordInputFrame)
zBox = CreateCoordBox("Z:", UDim2.new(0.66, 0, 0, 0), coordInputFrame)

AddButton(tabUlasim, "Işınlan (Koordinat)", function()
    local x = tonumber(xBox.Text)
    local y = tonumber(yBox.Text)
    local z = tonumber(zBox.Text)
    if x and y and z then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(x, y, z)
        end
    end
end)

AddLabel(tabUlasim, "Oyuncuya Işınlan")
AddButton(tabUlasim, "Oyuncu Seç & Işınlan", function()
    local plrs = Players:GetPlayers()
    local choices = {}
    for _, p2 in pairs(plrs) do
        if p2 ~= player then
            table.insert(choices, p2.Name)
        end
    end
    if #choices == 0 then return end
    local target = Players:FindFirstChild(choices[1])
    if target and target.Character then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        if root and tRoot then
            root.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
        end
    end
end)

tpPlayerBox = AddTextBox(tabUlasim, "Oyuncu İsmi Yaz", function() end)
AddButton(tabUlasim, "İsme Göre Işınlan", function()
    local name = tpPlayerBox.Text
    local target = Players:FindFirstChild(name)
    if target and target.Character then
        local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        if root and tRoot then
            root.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
        end
    end
end)

-- [[ WORKSPACE EXPLORER - STUDIO / LAZY / LOW DROP ]] 
AddLabel(tabStudio, "Workspace Explorer")
workspaceSelectedLabel = AddLabel(tabStudio, "Seçili: Yok")
workspaceExplorerSearch = AddTextBox(tabStudio, "Workspace içinde ara...", function() end)

explorerScroll = Instance.new("ScrollingFrame", tabStudio)
explorerScroll.Size = UDim2.new(1, -10, 0, 180)
explorerScroll.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
explorerScroll.BorderSizePixel = 0
explorerScroll.ScrollBarThickness = 5
explorerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
explorerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
explorerScroll.ZIndex = 7
explorerScroll.LayoutOrder = #tabStudio:GetChildren()
registerObj(explorerScroll, "ButtonBG")
explorerCorner = Instance.new("UICorner", explorerScroll)
explorerCorner.CornerRadius = UDim.new(0, 8)
explorerLayout = Instance.new("UIListLayout", explorerScroll)
explorerLayout.Padding = UDim.new(0, 2)

explorerLoaded = false
explorerExpanded = {}
explorerPageByParent = {}
EXPLORER_PAGE_SIZE = 50

function clearExplorer()
    for _, child in ipairs(explorerScroll:GetChildren()) do
        if not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

function unloadWorkspaceExplorer()
    explorerLoaded = false
    explorerExpanded = {}
    explorerPageByParent = {}
    clearExplorer()
    workspaceSelectedLabel.Text = "Seçili: Yok"
    selectedWorkspaceObject = nil
    pcall(function()
        if _G.ananistancommandcenterClearWorkspaceESP then _G.ananistancommandcenterClearWorkspaceESP() end
    end)
end

function getExplorerMatch(instance, query)
    if query == "" then return true end
    local lowerQuery = string.lower(query)
    return string.find(string.lower(instance.Name), lowerQuery, 1, true) ~= nil
        or string.find(string.lower(instance.ClassName), lowerQuery, 1, true) ~= nil
end

function collapseExplorerExcept(target)
    local keep = {}
    local current = target
    while current and current ~= workspace do
        keep[current] = true
        current = current.Parent
    end

    local nextState = {}
    local nextPages = {}
    for obj in pairs(keep) do
        nextState[obj] = explorerExpanded[obj]
        nextPages[obj] = explorerPageByParent[obj] or 1
    end
    explorerExpanded = nextState
    explorerPageByParent = nextPages
end

function buildExplorer()
    clearExplorer()
    explorerLoaded = true

    local query = workspaceExplorerSearch and workspaceExplorerSearch.Text or ""

    local function addNavButton(text, callback)
        local nav = Instance.new("TextButton")
        nav.Parent = explorerScroll
        nav.Size = UDim2.new(1, -6, 0, 28)
        nav.BackgroundTransparency = 0.15
        nav.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
        nav.TextColor3 = Color3.fromRGB(230, 230, 240)
        nav.Font = Enum.Font.GothamBold
        nav.TextSize = 12
        nav.TextStrokeTransparency = 1
        nav.Text = text
        nav.ZIndex = 8
        local navCorner = Instance.new("UICorner", nav)
        navCorner.CornerRadius = UDim.new(0, 5)
        nav.MouseButton1Click:Connect(callback)
    end

    local function addItem(instance, depth)
        if not instance or not instance.Parent then return end
        if not getExplorerMatch(instance, query) then return end

        local children = instance:GetChildren()
        local hasChildren = #children > 0
        local expanded = explorerExpanded[instance] == true

        local row = Instance.new("TextButton")
        row.Parent = explorerScroll
        row.Size = UDim2.new(1, -6, 0, 28)
        row.BackgroundTransparency = 0.15
        row.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        row.TextColor3 = Color3.fromRGB(220, 220, 240)
        row.Font = Enum.Font.GothamMedium
        row.TextSize = 12
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextStrokeTransparency = 1
        row.Text = string.rep("   ", depth) .. (hasChildren and (expanded and "v " or "> ") or "• ") .. instance.Name .. "  [" .. instance.ClassName .. "]"
        row.ZIndex = 8
        local rowCorner = Instance.new("UICorner", row)
        rowCorner.CornerRadius = UDim.new(0, 5)

        row.MouseButton1Click:Connect(function()
            selectedWorkspaceObject = instance
            workspaceSelectedLabel.Text = "Seçili: " .. instance:GetFullName()
            if hasChildren then
                collapseExplorerExcept(instance)
                explorerExpanded[instance] = not expanded
                if explorerExpanded[instance] then
                    explorerPageByParent[instance] = explorerPageByParent[instance] or 1
                end
                buildExplorer()
            end
        end)

        if expanded then
            local filteredChildren = {}
            for _, child in ipairs(children) do
                if getExplorerMatch(child, query) then
                    table.insert(filteredChildren, child)
                end
            end

            local page = explorerPageByParent[instance] or 1
            local totalPages = math.max(1, math.ceil(#filteredChildren / EXPLORER_PAGE_SIZE))
            page = math.clamp(page, 1, totalPages)
            explorerPageByParent[instance] = page

            local firstIndex = (page - 1) * EXPLORER_PAGE_SIZE + 1
            local lastIndex = math.min(firstIndex + EXPLORER_PAGE_SIZE - 1, #filteredChildren)

            for i = firstIndex, lastIndex do
                local childObj = filteredChildren[i]
                addItem(childObj, depth + 1)
            end

            if totalPages > 1 then
                local currentPage = page
                if currentPage > 1 then
                    addNavButton("< Önceki", function()
                        explorerPageByParent[instance] = currentPage - 1
                        buildExplorer()
                    end)
                end
                if currentPage < totalPages then
                    addNavButton("Sonraki >", function()
                        explorerPageByParent[instance] = currentPage + 1
                        buildExplorer()
                    end)
                end
                addNavButton("Sayfa " .. currentPage .. "/" .. totalPages .. "  |  " .. #filteredChildren .. " öğe", function() end)
            end
        end
    end

    local roots = workspace:GetChildren()
    for _, child in ipairs(roots) do
        addItem(child, 0)
    end
end

AddButton(tabStudio, "Workspace Yenile", buildExplorer)
AddButton(tabStudio, "Explorer'ı Unload", unloadWorkspaceExplorer)

_G.ananistancommandcenterWorkspaceESPObjects = _G.ananistancommandcenterWorkspaceESPObjects or {}
_G.ananistancommandcenterWorkspaceNameESPHighlight = _G.ananistancommandcenterWorkspaceNameESPHighlight or nil

_G.ananistancommandcenterClearWorkspaceESP = function()
    if _G.ananistancommandcenterWorkspaceESPObjects then
        for _, highlight in pairs(_G.ananistancommandcenterWorkspaceESPObjects) do
            pcall(function()
                if highlight then highlight:Destroy() end
            end)
        end
    end
    _G.ananistancommandcenterWorkspaceESPObjects = {}

    if _G.ananistancommandcenterWorkspaceNameESPHighlight then
        pcall(function()
            _G.ananistancommandcenterWorkspaceNameESPHighlight:Destroy()
        end)
    end
    _G.ananistancommandcenterWorkspaceNameESPHighlight = nil
end

_G.ananistancommandcenterAddWorkspaceESP = function(target)
    if not target or not target.Parent then return end

    if target:IsA("Model") or target:IsA("BasePart") then
        local highlight = Instance.new("Highlight")
        highlight.Name = "WorkspaceTreeESP"
        highlight.Adornee = target
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = CoreGui
        table.insert(_G.ananistancommandcenterWorkspaceESPObjects, highlight)
        return
    end

    if target:IsA("Folder") then
        local pending = {target}
        local processed = 0

        while #pending > 0 do
            local current = table.remove(pending)
            if current and current.Parent then
                for _, child in ipairs(current:GetChildren()) do
                    if child:IsA("Model") then
                        _G.ananistancommandcenterAddWorkspaceESP(child)
                    elseif child:IsA("BasePart") then
                        _G.ananistancommandcenterAddWorkspaceESP(child)
                    else
                        table.insert(pending, child)
                    end

                    processed = processed + 1
                    if processed % 40 == 0 then
                        task.wait()
                    end
                end
            end
        end
    end
end

_G.ananistancommandcenterNameSearchWorkspaceESP = function(text)
    _G.ananistancommandcenterClearWorkspaceESP()

    text = tostring(text or "")
    if text == "" then return end

    local target = workspace:FindFirstChild(text, true)
    if not target then return end

    if target:IsA("Folder") then
        _G.ananistancommandcenterAddWorkspaceESP(target)
        return
    end

    local adornee = target
    if not target:IsA("Model") and not target:IsA("BasePart") then
        adornee = target:FindFirstAncestorOfClass("Model") or target
    end

    if adornee:IsA("Model") or adornee:IsA("BasePart") then
        local highlight = Instance.new("Highlight")
        highlight.Name = "NameESP"
        highlight.Adornee = adornee
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Parent = CoreGui
        _G.ananistancommandcenterWorkspaceNameESPHighlight = highlight
    end
end

AddButton(tabStudio, "ESP", function()
    if not selectedWorkspaceObject then return end
    pcall(function()
        _G.ananistancommandcenterClearWorkspaceESP()
        _G.ananistancommandcenterAddWorkspaceESP(selectedWorkspaceObject)
    end)
end)

AddButton(tabStudio, "Workspace ESP Temizle", function()
    pcall(function()
        _G.ananistancommandcenterClearWorkspaceESP()
    end)
end)

workspaceExplorerSearch.FocusLost:Connect(function()
    if explorerLoaded then buildExplorer() end
end)

AddButton(tabStudio, "Seçili Objeye Işınlan", function()
    teleportToInstance(selectedWorkspaceObject)
end)
AddButton(tabStudio, "Seçili Objeyi Yanıma Getir", function()
    bringInstanceToPlayer(selectedWorkspaceObject)
end)

saveLocationBox = AddTextBox(tabUlasim, "Konum adı yaz...", function() end)
AddButton(tabUlasim, "Konumu Kaydet", function()
    saveCurrentLocation(saveLocationBox.Text)
end)
AddButton(tabUlasim, "Kayıtlı Konuma Işınlan", function()
    teleportToSavedLocation(saveLocationBox.Text)
end)

AddLabel(tabUlasim, "Yakındaki Oyuncular")
nearbyPlayerBox = AddTextBox(tabUlasim, "Oyuncu seç / adı yaz...", function() end)
nearbyPlayers = {}
function refreshNearbyPlayers()
    nearbyPlayers = {}
    local root = getCharacterRoot()
    if not root then return end
    for _, p2 in ipairs(Players:GetPlayers()) do
        if p2 ~= player and p2.Character then
            local tRoot = p2.Character:FindFirstChild("HumanoidRootPart")
            if tRoot then
                table.insert(nearbyPlayers, {player = p2, distance = (tRoot.Position - root.Position).Magnitude})
            end
        end
    end
    table.sort(nearbyPlayers, function(a, b) return a.distance < b.distance end)
    if nearbyPlayers[1] then
        nearbyPlayerBox.Text = nearbyPlayers[1].player.Name
    else
        nearbyPlayerBox.Text = ""
    end
end
AddButton(tabUlasim, "Oyuncu Listesini Yenile", refreshNearbyPlayers)
AddButton(tabUlasim, "En Yakındaki Oyuncuya Işınlan", function()
    refreshNearbyPlayers()
    local name = nearbyPlayerBox.Text
    local target = Players:FindFirstChild(name)
    local root = getCharacterRoot()
    local tRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if root and tRoot then
        root.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
    end
end)


tD1.Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
tD1.Btn.BackgroundTransparency = 0.2
tD1.Indicator.Visible = true
tD1.Frame.Visible = true

applyTheme("ϟϟ Theme")

-- [[ BLACK & WHITE PASS // UI öğelerindeki mavi tonları griye çevir ]] --
local function accGray(color)
    local luminance = math.floor(
        color.R * 0.299 * 255 +
        color.G * 0.587 * 255 +
        color.B * 0.114 * 255 + 0.5
    )
    return Color3.fromRGB(luminance, luminance, luminance)
end

pcall(function()
    for _, object in ipairs(screenGui:GetDescendants()) do
        -- Renk seçici HSV aracıdır; siyah-beyaz ana temadan etkilenmemelidir.
        local isColorPickerPart = colorPickerFrame and (object == colorPickerFrame or object:IsDescendantOf(colorPickerFrame))
        local isToggleRail = object:GetAttribute("IsToggleBg") == true
        if not isColorPickerPart and not isToggleRail then
            if object:IsA("GuiObject") then
                object.BackgroundColor3 = accGray(object.BackgroundColor3)
                if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                    object.TextColor3 = accGray(object.TextColor3)
                    object.TextStrokeColor3 = accGray(object.TextStrokeColor3)
                end
                if object:IsA("ImageLabel") or object:IsA("ImageButton") then
                    object.ImageColor3 = accGray(object.ImageColor3)
                end
            end
            if object:IsA("UIStroke") then
                object.Color = accGray(object.Color)
            elseif object:IsA("UIGradient") then
                local oldSequence = object.Color
                local keypoints = {}
                for _, point in ipairs(oldSequence.Keypoints) do
                    table.insert(keypoints, ColorSequenceKeypoint.new(point.Time, accGray(point.Value)))
                end
                object.Color = ColorSequence.new(keypoints)
            end
        end
    end
end)

-- [[ ACC INTRO // interface itself animates in; visual effect stays behind UI ]] --
function playACCInterfaceIntro()
    if not mainFrame or not mainFrame.Parent then return end

    -- Hafif siyah-beyaz açılış: tek overlay, az sayıda UI öğesi ve kısa tween'ler.
    local introGui = Instance.new("ScreenGui")
    introGui.Name = "ACC_OptimizedIntro"
    introGui.ResetOnSpawn = false
    introGui.IgnoreGuiInset = true
    introGui.DisplayOrder = 2147483000
    introGui.ZIndexBehavior = Enum.ZIndexBehavior.Global

    local introParent = screenGui and screenGui.Parent
    if not introParent then return end
    introGui.Parent = introParent

    local introSound
    pcall(function()
        introSound = Instance.new("Sound")
        introSound.Name = "ACC_OptimizedIntroSound"
        introSound.SoundId = "rbxassetid://127997181362733"
        introSound.Volume = 0.8
        introSound.Looped = false
        introSound.Parent = game:GetService("SoundService")
        introSound:Play()
    end)

    local overlay = Instance.new("Frame")
    overlay.Name = "Overlay"
    overlay.Size = UDim2.fromScale(1, 1)
    overlay.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
    overlay.BackgroundTransparency = 0
    overlay.BorderSizePixel = 0
    overlay.Parent = introGui

    local panel = Instance.new("Frame")
    panel.Name = "IntroPanel"
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromOffset(390, 132)
    panel.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    panel.BackgroundTransparency = 0.08
    panel.BorderSizePixel = 0
    panel.Parent = overlay
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(105, 105, 105)
    stroke.Transparency = 0.35
    stroke.Thickness = 1
    stroke.Parent = panel

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(22, 19)
    title.Size = UDim2.new(1, -44, 0, 34)
    title.Font = Enum.Font.GothamBold
    title.Text = "ACC HUB"
    title.TextColor3 = Color3.fromRGB(245, 245, 245)
    title.TextSize = 25
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTransparency = 1
    title.Parent = panel

    local subtitle = Instance.new("TextLabel")
    subtitle.BackgroundTransparency = 1
    subtitle.Position = UDim2.fromOffset(23, 55)
    subtitle.Size = UDim2.new(1, -46, 0, 20)
    subtitle.Font = Enum.Font.Gotham
    subtitle.Text = "COMMAND CENTER  /  INITIALIZING"
    subtitle.TextColor3 = Color3.fromRGB(165, 165, 165)
    subtitle.TextSize = 11
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.TextTransparency = 1
    subtitle.Parent = panel

    local track = Instance.new("Frame")
    track.Position = UDim2.fromOffset(23, 94)
    track.Size = UDim2.new(1, -46, 0, 3)
    track.BackgroundColor3 = Color3.fromRGB(48, 48, 48)
    track.BorderSizePixel = 0
    track.Parent = panel

    local progress = Instance.new("Frame")
    progress.Size = UDim2.new(0, 0, 1, 0)
    progress.BackgroundColor3 = Color3.fromRGB(230, 230, 230)
    progress.BorderSizePixel = 0
    progress.Parent = track

    mainFrame.Visible = true
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.Position = UDim2.fromScale(0.5, 0.5)
    menuScale.Scale = menuUserScale * 0.96

    local function tween(object, duration, properties, style)
        local animation = TweenService:Create(
            object,
            TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            properties
        )
        animation:Play()
        return animation
    end
    

    title.TextTransparency = 0
    subtitle.TextTransparency = 0
    panel.Position = UDim2.fromScale(0.5, 0.53)
    tween(panel, 0.28, {Position = UDim2.fromScale(0.5, 0.5)}, Enum.EasingStyle.Quart)
    tween(progress, 0.72, {Size = UDim2.new(1, 0, 1, 0)}, Enum.EasingStyle.Sine)
    tween(menuScale, 0.42, {Scale = menuUserScale}, Enum.EasingStyle.Quart)

    task.delay(0.88, function()
        if not introGui or not introGui.Parent then return end
        tween(overlay, 0.24, {BackgroundTransparency = 1})
        tween(panel, 0.2, {BackgroundTransparency = 1})
        tween(title, 0.16, {TextTransparency = 1})
        tween(subtitle, 0.16, {TextTransparency = 1})
        tween(track, 0.16, {BackgroundTransparency = 1})
        tween(progress, 0.16, {BackgroundTransparency = 1})
        tween(stroke, 0.16, {Transparency = 1})
        task.delay(0.27, function()
            if introSound then
                pcall(function()
                    introSound:Stop()
                    introSound:Destroy()
                end)
                introSound = nil
            end
            if introGui and introGui.Parent then introGui:Destroy() end
            if mainFrame and mainFrame.Parent then
                mainFrame.AnchorPoint = Vector2.new(0, 0)
                mainFrame.Position = UDim2.new(0.5, -510, 0.5, -340)
            end
        end)
    end)
end

-- Intro sequence: fullscreen → interface
task.spawn(function()
    if ACC_ENABLE_FULLSCREEN_INTRO then
        pcall(accShowFullscreenIntro)
    end
    -- Intro efektindeki bir tween/ses hatası ana arayüzü düşürmesin.
    local introOk, introErr = pcall(playACCInterfaceIntro)
    if not introOk then
        pcall(function() accLog("Intro atlandı: " .. tostring(introErr), "warning") end)
        pcall(function() if mainFrame and mainFrame.Parent then mainFrame.Visible = true end end)
    end
end)

-- [[ ACC SMART MOTION SYSTEM // AMBIENT PARALLAX + BREATHING GLASS ]] --
accAmbientMotionAlive = true
function accPlayAmbientCycle()
    task.spawn(function()
        while accAmbientMotionAlive and screenGui and screenGui.Parent do
            if mainFrame.Visible and screenGui.Enabled then
                local duration = 7.5
                local orbATween = TweenService:Create(ambientOrbA, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(0.23, 0, 0.29, 0),
                    Size = UDim2.fromOffset(360, 360),
                    BackgroundTransparency = 0.925
                })
                local orbBTween = TweenService:Create(ambientOrbB, TweenInfo.new(duration + 1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(0.78, 0, 0.68, 0),
                    Size = UDim2.fromOffset(300, 300),
                    BackgroundTransparency = 0.935
                })
                local orbCTween = TweenService:Create(ambientOrbC, TweenInfo.new(duration + 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(0.63, 0, 0.20, 0),
                    Size = UDim2.fromOffset(230, 230),
                    BackgroundTransparency = 0.95
                })
                local rimTween = TweenService:Create(glassRim, TweenInfo.new(3.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Transparency = 0.58
                })
                local sheenTween = TweenService:Create(glassSheenGradient, TweenInfo.new(9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Rotation = 142
                })
                orbATween:Play()
                orbBTween:Play()
                orbCTween:Play()
                rimTween:Play()
                sheenTween:Play()
                task.wait(duration + 1.6)
                if not (screenGui and screenGui.Parent) then break end

                TweenService:Create(ambientOrbA, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(0.12, 0, 0.18, 0),
                    Size = UDim2.fromOffset(310, 310),
                    BackgroundTransparency = 0.90
                }):Play()
                TweenService:Create(ambientOrbB, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(0.88, 0, 0.78, 0),
                    Size = UDim2.fromOffset(250, 250),
                    BackgroundTransparency = 0.92
                }):Play()
                TweenService:Create(ambientOrbC, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(0.72, 0, 0.12, 0),
                    Size = UDim2.fromOffset(190, 190),
                    BackgroundTransparency = 0.94
                }):Play()
                TweenService:Create(glassRim, TweenInfo.new(3.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Transparency = 0.78
                }):Play()
                TweenService:Create(glassSheenGradient, TweenInfo.new(9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Rotation = 112
                }):Play()
                task.wait(duration + 1.6)
            else
                task.wait(0.6)
            end
        end
    end)
end
-- Ağır ambient/parallax animasyonu kapalı: UI açılışındaki GPU yükünü azaltır.
accAmbientMotionAlive = false
if ambientLayer then ambientLayer.Visible = false end

-- Glassmorphism nefes alma döngüsü
task.spawn(function()
    while false and screenGui and screenGui.Parent do
        if mainFrame.Visible and screenGui.Enabled then
            TweenService:Create(glassFrost, TweenInfo.new(4.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                BackgroundTransparency = 0.90
            }):Play()
            TweenService:Create(glassSpecular, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Position = UDim2.new(0.42, 0, 0, 92),
                BackgroundTransparency = 0.35
            }):Play()
            task.wait(4.2)
            if not (screenGui and screenGui.Parent) then break end
            TweenService:Create(glassFrost, TweenInfo.new(4.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                BackgroundTransparency = 0.94
            }):Play()
            TweenService:Create(glassSpecular, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Position = UDim2.new(0.62, 0, 0, 92),
                BackgroundTransparency = 0.65
            }):Play()
            task.wait(4.2)
        else
            task.wait(0.6)
        end
    end
end)

-- Hover watchdog
task.spawn(function()
    while screenGui and screenGui.Parent do
        task.wait(0.35)
        if not screenGui.Enabled or not mainFrame.Visible then continue end
        local mousePos = UIS:GetMouseLocation()
        local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
        for _, obj in ipairs(registry.ButtonBG) do
            if obj and obj.Parent and obj:GetAttribute("ACC_Hovered") then
                local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
                local inside = mousePos.X >= pos.X and mousePos.X <= pos.X + size.X
                    and mousePos.Y >= pos.Y and mousePos.Y <= pos.Y + size.Y
                if not inside then
                    obj:SetAttribute("ACC_Hovered", false)
                    local base = (cfg and cfg.ButtonBG) or Color3.fromRGB(17, 21, 29)
                    smoothTween(obj, {BackgroundColor3 = base, BackgroundTransparency = (cfg and cfg.ButtonTrans) or 0}, 0.12)
                    local stroke = obj:FindFirstChildOfClass("UIStroke")
                    if stroke then
                        smoothTween(stroke, {Transparency = obj:IsA("Frame") and 0.62 or 0.58}, 0.12)
                    end
                end
            end
        end
        for _, item in ipairs(registry.TabBtns) do
            local btn = item.Btn
            if btn and btn.Parent and btn:GetAttribute("ACC_Hovered") and activeTab ~= item then
                local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
                local inside = mousePos.X >= pos.X and mousePos.X <= pos.X + size.X
                    and mousePos.Y >= pos.Y and mousePos.Y <= pos.Y + size.Y
                if not inside then
                    btn:SetAttribute("ACC_Hovered", false)
                    smoothTween(btn, {
                        BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                        TextColor3 = (cfg and cfg.Text) or Color3.fromRGB(178, 178, 199)
                    }, 0.12)
                    local stroke = btn:FindFirstChildOfClass("UIStroke")
                    if stroke then smoothTween(stroke, {Transparency = 1}, 0.12) end
                end
            end
        end
    end
end)

-- Ambient sweep loop
task.spawn(function()
    while false and screenGui and screenGui.Parent do
        if mainFrame.Visible and screenGui.Enabled then
            ambientRail.Position = UDim2.new(-0.25, 0, 0.5, 0)
            TweenService:Create(ambientRail, TweenInfo.new(5.5, Enum.EasingStyle.Linear), {
                Position = UDim2.new(1.25, 0, 0.5, 0)
            }):Play()
            task.wait(5.7)
        else
            task.wait(0.5)
        end
    end
end)

-- Insert ve ESP tuşları dinleyicileri
if _G.AnanistanInsert then _G.AnanistanInsert:Disconnect() end
_G.AnanistanInsert = UIS.InputBegan:Connect(function(input, gameProcessed)
    -- Insert menü kısayolu GUI odağı/processed durumundan bağımsız çalışır.
    
    if input.KeyCode == menuToggleKey and not settingMenuKey then
        -- Insert tek basışta aç/kapatır; gameProcessed kontrolüne takılmaz.
        pcall(function()
            local shouldOpen = not mainFrame.Visible
            if shouldOpen then
                screenGui.Enabled = true
                mainFrame.Visible = true
                mainFrame.BackgroundTransparency = 1
                menuScale.Scale = menuUserScale * 0.86
                topbar.BackgroundTransparency = 1
                glassSheen.BackgroundTransparency = 1
                glassRim.Transparency = 1
                ambientOrbA.BackgroundTransparency = 1
                ambientOrbB.BackgroundTransparency = 1
                ambientOrbC.BackgroundTransparency = 1
                if glassFrost then glassFrost.BackgroundTransparency = 1 end
                if glassSpecular then glassSpecular.BackgroundTransparency = 1 end
                if glassChip then glassChip.BackgroundTransparency = 1 end
                mainFrame.Position = UDim2.new(0.5, -510, 0.5, -340)
                -- Açılışta tüm UI nesnelerine yeniden tema tween'i uygulama.
                -- Bu işlem büyük arayüzlerde takılmaya neden oluyordu.
                -- Insert ile menü açılırken arka plan blur uygulanmaz.
                if blurEffect then
                    pcall(function()
                        blurEffect.Size = 0
                    end)
                end
                smoothTween(mainFrame, {
                    Position = UDim2.new(0.5, -510, 0.5, -340),
                    BackgroundTransparency = 0.015
                }, 0.38)
                smoothTween(menuScale, {Scale = menuUserScale}, 0.44)
                smoothTween(topbar, {BackgroundTransparency = 0.02}, 0.3)
                smoothTween(glassSheen, {BackgroundTransparency = 0.965}, 0.5)
                smoothTween(glassRim, {Transparency = 0.76}, 0.5)
                smoothTween(ambientOrbA, {BackgroundTransparency = 0.90}, 0.55)
                smoothTween(ambientOrbB, {BackgroundTransparency = 0.92}, 0.6)
                smoothTween(ambientOrbC, {BackgroundTransparency = 0.94}, 0.5)
                if glassFrost then smoothTween(glassFrost, {BackgroundTransparency = 0.94}, 0.55) end
                if glassSpecular then smoothTween(glassSpecular, {BackgroundTransparency = 0.55}, 0.5) end
                if glassChip then smoothTween(glassChip, {BackgroundTransparency = 0.85}, 0.55) end
                -- Menü açılışında blur tween'i kaldırıldı.
            else
                -- Blur kapanışla aynı anda sıfırlanır; ekranda kalıcı bulanıklık bırakılmaz.
                pcall(function()
                    if blurEffect then
                        TweenService:Create(blurEffect, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = 0}):Play()
                    end
                end)
                mainFrame.Visible = false
                menuScale.Scale = menuUserScale
                mainFrame.BackgroundTransparency = 0.015
                topbar.BackgroundTransparency = 0.02
                glassRim.Transparency = 0.76
                if glassFrost then glassFrost.BackgroundTransparency = 0.94 end
                if glassSpecular then glassSpecular.BackgroundTransparency = 0.55 end
                if glassChip then glassChip.BackgroundTransparency = 0.85 end
            end
        end)
    end

    if input.KeyCode == espToggleKey and not settingESPKey then
        espEnabled = not espEnabled
        if updateESPUIs and updateESPUIs.master then
            updateESPUIs.master(espEnabled)
        end
        if espEnabled then
            for _, conn in pairs(espConnections) do if conn then conn:Disconnect() end end
            espConnections = {}
            local function setupForPlayer(p)
                if p == player then return end
                table.insert(espConnections, p.CharacterAdded:Connect(function(char)
                    local root = char:WaitForChild("HumanoidRootPart", 10)
                    if root and espEnabled then buildESP(p) end
                end))
                if p.Character then pcall(function() buildESP(p) end) end
            end
            for _, p in pairs(Players:GetPlayers()) do setupForPlayer(p) end
            table.insert(espConnections, Players.PlayerAdded:Connect(setupForPlayer))
            table.insert(espConnections, Players.PlayerRemoving:Connect(function(p)
                if espObjects[p] then
                    if espObjects[p].box then pcall(game.Destroy, espObjects[p].box) end
                    if espObjects[p].billboard then pcall(game.Destroy, espObjects[p].billboard) end
                    if espObjects[p].highlight then pcall(game.Destroy, espObjects[p].highlight) end
                    espObjects[p] = nil
                end
            end))
            if not espLoopThread then
                espLoopThread = task.spawn(function()
                    local refreshTimer = 0
                    while espEnabled do
                        pcall(updateAllESP)
                        refreshTimer = refreshTimer + 0.5
                        if refreshTimer >= 30 then refreshTimer = 0; clearESP() end
                        task.wait(0.5)
                    end
                end)
            end
        else
            clearESP()
            if espLoopThread then task.cancel(espLoopThread); espLoopThread = nil end
            for _, conn in pairs(espConnections) do if conn then conn:Disconnect() end end
            espConnections = {}
        end
    end
end)

-- Click-TP dinleyicisi
mouse = player:GetMouse()
UIS.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and clickTPEnabled and input.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
        end
    end
end)

-- Reload kancası
_G.ananistancommandcenterReload = function()
    if type(_G.ananistancommandcenterReloadSource) ~= "string" then
        pcall(function()
            game.StarterGui:SetCore("SendNotification", {Title="ACC Menu", Text="Reload source bulunamadı", Duration=3})
        end)
        return
    end
    pcall(function()
        if _G.ananistancommandcenterBodycamStopPlayback then pcall(_G.ananistancommandcenterBodycamStopPlayback) end
        if _G.ananistancommandcenterBodycamState and _G.ananistancommandcenterBodycamState.recordingConn then
            pcall(function() _G.ananistancommandcenterBodycamState.recordingConn:Disconnect() end)
            _G.ananistancommandcenterBodycamState.recordingConn = nil
            _G.ananistancommandcenterBodycamState.recording = false
        end
        if _G.ananistancommandcenterCleanup then pcall(_G.ananistancommandcenterCleanup) end
        if screenGui then screenGui:Destroy() end
        if _G.AnanistanInsert then _G.AnanistanInsert:Disconnect(); _G.AnanistanInsert = nil end
        loadstring(_G.ananistancommandcenterReloadSource)()
    end)
end


-- [[ THEME / STYLE CONFIG (ayrı kayıtlar) ]] --
do
    local THEME_CFG_FOLDER = "ACC_Hub_ThemeConfigs"
    local function themePath(name)
        name = tostring(name or "theme"):gsub("[^%w%_%-%s]", ""):gsub("%s+", "_")
        if name == "" then name = "theme" end
        return THEME_CFG_FOLDER .. "/" .. name .. ".json"
    end
    local function ensureThemeFolder()
        pcall(function()
            if type(makefolder) == "function" and type(isfolder) == "function" then
                if not isfolder(THEME_CFG_FOLDER) then makefolder(THEME_CFG_FOLDER) end
            end
        end)
    end
    local function collectTheme()
        local cfg = themeData[currentTheme] or themeData["ϟϟ Theme"]
        return {
            version = 1,
            themeName = currentTheme,
            MainBG = {math.floor((cfg.MainBG or Color3.new()).R*255+0.5), math.floor((cfg.MainBG or Color3.new()).G*255+0.5), math.floor((cfg.MainBG or Color3.new()).B*255+0.5)},
            TopbarBG = {math.floor((cfg.TopbarBG or Color3.new()).R*255+0.5), math.floor((cfg.TopbarBG or Color3.new()).G*255+0.5), math.floor((cfg.TopbarBG or Color3.new()).B*255+0.5)},
            ButtonBG = {math.floor((cfg.ButtonBG or Color3.new()).R*255+0.5), math.floor((cfg.ButtonBG or Color3.new()).G*255+0.5), math.floor((cfg.ButtonBG or Color3.new()).B*255+0.5)},
            Accent = {math.floor((cfg.Accent or Color3.new()).R*255+0.5), math.floor((cfg.Accent or Color3.new()).G*255+0.5), math.floor((cfg.Accent or Color3.new()).B*255+0.5)},
            Text = {math.floor((cfg.Text or Color3.new()).R*255+0.5), math.floor((cfg.Text or Color3.new()).G*255+0.5), math.floor((cfg.Text or Color3.new()).B*255+0.5)},
        }
    end
    local function applyThemePayload(data)
        if type(data) ~= "table" then return false end
        local name = data.themeName or "Custom Designer"
        if themeData[name] then
            local function tc(t, fallback)
                if type(t) ~= "table" then return fallback end
                return Color3.fromRGB(t[1] or 255, t[2] or 255, t[3] or 255)
            end
            local cfg = themeData[name]
            if data.MainBG then cfg.MainBG = tc(data.MainBG, cfg.MainBG) end
            if data.TopbarBG then cfg.TopbarBG = tc(data.TopbarBG, cfg.TopbarBG) end
            if data.ButtonBG then cfg.ButtonBG = tc(data.ButtonBG, cfg.ButtonBG) end
            if data.Accent then cfg.Accent = tc(data.Accent, cfg.Accent) end
            if data.Text then cfg.Text = tc(data.Text, cfg.Text) end
            applyTheme(name)
            return true
        end
        return false
    end
    AddLabel(tabSettings, "Tema / Stil Config (ayrı)")
    local themeNameBox = AddTextBox(tabSettings, "Tema config adı", function() end)
    AddButton(tabSettings, "Tema Config Kaydet", function()
        ensureThemeFolder()
        local n = tostring(themeNameBox.Text or ""):gsub("^%s+",""):gsub("%s+$","")
        if n == "" then n = "theme_" .. tostring(os.time()) end
        local ok = pcall(function()
            writefile(themePath(n), HttpService:JSONEncode(collectTheme()))
        end)
        notify("Tema Config", ok and ("Kaydedildi: " .. n) or "Kayıt başarısız", 3)
    end)
    AddButton(tabSettings, "Tema Config Yükle", function()
        local n = tostring(themeNameBox.Text or "")
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(themePath(n)))
        end)
        if ok and type(data) == "table" and applyThemePayload(data) then
            notify("Tema Config", "Uygulandı: " .. n, 3)
        else
            notify("Tema Config", "Yüklenemedi", 3)
        end
    end)
end

-- [[ ACC SCRIPT TARAMA / RUNTIME INTEGRITY REPORT ]] --
do
    local scanTitle = AddLabel(tabScan, "ACC SCRIPT TARAMA")
    local scanHint = AddLabel(tabScan,
        "Çalışma anında erişilebilen servisleri, sekmeleri ve arayüz callback bağlantılarını denetler. Kaynak kodu Roblox tarafından çalışma anında okunamadığı için bu bir statik kaynak kodu garantisi değildir.", true)
    local scanStatus = Instance.new("TextLabel")
    scanStatus.Name = "ACCScanStatus"
    scanStatus.Size = UDim2.new(1, -12, 0, 34)
    scanStatus.BackgroundTransparency = 1
    scanStatus.Font = Enum.Font.GothamMedium
    scanStatus.Text = "Tarama başlatılmadı."
    scanStatus.TextColor3 = Color3.fromRGB(175, 190, 215)
    scanStatus.TextSize = 12
    scanStatus.TextWrapped = true
    scanStatus.LayoutOrder = 9990
    scanStatus.Parent = tabScan

    local scanOutput = Instance.new("TextBox")
    scanOutput.Name = "ACCScanLog"
    scanOutput.Size = UDim2.new(1, -12, 0, 260)
    scanOutput.BackgroundColor3 = Color3.fromRGB(13, 17, 25)
    scanOutput.BorderSizePixel = 0
    scanOutput.ClearTextOnFocus = false
    scanOutput.MultiLine = true
    scanOutput.TextEditable = false
    scanOutput.TextXAlignment = Enum.TextXAlignment.Left
    scanOutput.TextYAlignment = Enum.TextYAlignment.Top
    scanOutput.TextWrapped = true
    scanOutput.Font = Enum.Font.Code
    scanOutput.TextSize = 11
    scanOutput.TextColor3 = Color3.fromRGB(205, 215, 230)
    scanOutput.Text = "Tarama sonucunuz burada görünecek."
    scanOutput.LayoutOrder = 9991
    scanOutput.Parent = tabScan
    Instance.new("UICorner", scanOutput).CornerRadius = UDim.new(0, 8)
    local scanPadding = Instance.new("UIPadding", scanOutput)
    scanPadding.PaddingTop = UDim.new(0, 8)
    scanPadding.PaddingBottom = UDim.new(0, 8)
    scanPadding.PaddingLeft = UDim.new(0, 8)
    scanPadding.PaddingRight = UDim.new(0, 8)

    local lastScanLog = ""
    local function runACCScan()
        local lines = {}
        local passed, failed, warnings = 0, 0, 0
        local function record(ok, label, detail)
            if ok then
                passed += 1
                table.insert(lines, "[OK] " .. label .. (detail and (" — " .. tostring(detail)) or ""))
            else
                failed += 1
                table.insert(lines, "[HATA] " .. label .. (detail and (" — " .. tostring(detail)) or ""))
            end
        end
        local function warn(label, detail)
            warnings += 1
            table.insert(lines, "[UYARI] " .. label .. (detail and (" — " .. tostring(detail)) or ""))
        end
        table.insert(lines, "ACC HUB RUNTIME TARAMA RAPORU")
        table.insert(lines, "Tarih: " .. os.date("%Y-%m-%d %H:%M:%S"))
        table.insert(lines, "PlaceId: " .. tostring(game.PlaceId) .. " | JobId: " .. tostring(game.JobId))
        table.insert(lines, "")

        local serviceNames = {"Players", "RunService", "TweenService", "HttpService", "TeleportService", "UserInputService"}
        for _, serviceName in ipairs(serviceNames) do
            local ok, service = pcall(function() return game:GetService(serviceName) end)
            record(ok and service ~= nil, "Servis: " .. serviceName)
        end
        record(player ~= nil and player.Parent == Players, "LocalPlayer", player and player.Name or "LocalPlayer yok")
        record(type(CreateTab) == "function" and type(AddButton) == "function" and type(AddToggle) == "function", "UI çekirdek fonksiyonları")
        record(type(rejoinServer) == "function", "Rejoin fonksiyonu")
        record(type(_G.ACC_RefreshUserDirectory) == "function", "Kullanıcı dizini yenileme fonksiyonu")
        if type(getRequestFunction) ~= "function" or not getRequestFunction() then
            warn("HTTP isteği", "Executor request/syn.request/http_request sağlamıyor; çevrimiçi dizin gibi ağ özellikleri çalışmayabilir.")
        else
            record(true, "HTTP request fonksiyonu")
        end
        record(type(tabs) == "table" and #tabs >= 10, "Sekme kayıtları", tostring(type(tabs) == "table" and #tabs or 0) .. " sekme")

        local scanned, missingCallbacks, orphaned = 0, 0, 0
        for _, item in ipairs(ACC_ControlRegistry or {}) do
            scanned += 1
            local parentOk = item.parent ~= nil and item.parent.Parent ~= nil
            local callbackOk = type(item.callback) == "function"
            if not parentOk then orphaned += 1 end
            if not callbackOk then missingCallbacks += 1 end
            if not parentOk or not callbackOk then
                record(false, item.kind .. ": " .. tostring(item.name), not parentOk and "UI öğesi artık bağlı değil" or "callback fonksiyonu yok")
            end
        end
        record(missingCallbacks == 0 and orphaned == 0,
            "Arayüz callback denetimi",
            string.format("%d kontrol incelendi; %d callback eksik; %d UI öğesi kopuk", scanned, missingCallbacks, orphaned))

        -- Tarama butonu ve rapor kutusu da kontrol listesine dahil edildiğinden raporu ürettikten sonra kendisini de sayar.
        table.insert(lines, "")
        table.insert(lines, string.format("ÖZET: %d başarılı | %d hata | %d uyarı | %d kontrol", passed, failed, warnings, scanned))
        table.insert(lines, "Not: Callback'ler güvenlik için otomatik çalıştırılmaz. Dış servislerin, oyun içi koşulların ve teleport'un gerçek başarısı yalnızca bu statik/runtime kontrollerle garanti edilemez.")
        lastScanLog = table.concat(lines, "\n")
        scanOutput.Text = lastScanLog
        scanStatus.Text = string.format("Tarama tamamlandı: %d başarılı / %d hata / %d uyarı", passed, failed, warnings)
        scanStatus.TextColor3 = failed > 0 and Color3.fromRGB(255, 125, 125) or Color3.fromRGB(115, 220, 155)
        local copied = false
        local saved = false
        pcall(function() if writefile then writefile("ACC_SCAN_LOG.txt", lastScanLog); saved = true end end)
        pcall(function() if setclipboard then setclipboard(lastScanLog); copied = true end end)
        if not copied then pcall(function() if toclipboard then toclipboard(lastScanLog); copied = true end end) end
        local delivery = copied and "Rapor panoya kopyalandı" or "Rapor Tarama sekmesinde hazır"
        if saved then delivery = delivery .. " ve ACC_SCAN_LOG.txt dosyasına kaydedildi" end
        notify("ACC Tarama", delivery .. ".")
    end
    AddButton(tabScan, "Tüm Scripti Tara", runACCScan)
    AddButton(tabScan, "Logu Panoya Kopyala", function()
        if lastScanLog == "" then notify("ACC Tarama", "Önce tarama yap."); return end
        local copied = false
        pcall(function() if setclipboard then setclipboard(lastScanLog); copied = true end end)
        if not copied then pcall(function() if toclipboard then toclipboard(lastScanLog); copied = true end end) end
        notify("ACC Tarama", copied and "Log kopyalandı." or "Clipboard desteği yok; log kutusundan kopyala.")
    end)
end




Download Obfuscated Script
Obfuscated Script:

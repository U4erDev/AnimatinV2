-- [1/5] CONFIG + STATE + UTILITY
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    FOTO_URL = "rbxassetid://0", -- GANTI dengan asset ID gambar furry lu (upload dulu ke Roblox)
    MODE_GEDE = true,            -- true = KONTOL GEDE, false = GA ADA KONTOL
    BAR_GEDE = 25,
    BAR_KOSONG = 15,
}

local State = {
    gooning = false,
    count = 0,
    target = CONFIG.MODE_GEDE and CONFIG.BAR_GEDE or CONFIG.BAR_KOSONG,
    done = false,
    running = false,
    gui = nil, btn = nil, fill = nil, counter = nil, final = nil,
    photoFrame = nil, handParts = {}, welded = false,
}

local function make(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function makeLabel(parent, text, size, pos, color)
    return make("TextLabel", {
        Size = UDim2.new(size.X, 0, size.Y, 0),
        Position = UDim2.new(pos.X, 0, pos.Y, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Color3.fromRGB(255, 0, 0),
        TextScaled = true,
        Font = Enum.Font.SourceSansBold,
        Parent = parent,
    })
end

local function safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[KONTOLL] " .. tostring(err)) end
    return ok
end
-- [2/5] UI BUILDER
local function buildUI()
    local gui = make("ScreenGui", {
        Name = "KONTOLL_GUI_V2",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
    }, playerGui)
    State.gui = gui

    local bg = make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.35,
    }, gui)

    -- KONTOL GEDE atau GA ADA
    local headerText = CONFIG.MODE_GEDE and "KONTOL GEDE" or "GA ADA KONTOL"
    local title = makeLabel(bg, headerText, {1, 0.28}, {0, 0.02}, Color3.fromRGB(255, 0, 0))
    title.TextColor3 = CONFIG.MODE_GEDE and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(120, 120, 120)

    -- Tombol GOONING (selalu ada di kedua mode)
    local btn = make("TextButton", {
        Size = UDim2.new(0.5, 0, 0.12, 0),
        Position = UDim2.new(0.25, 0, 0.38, 0),
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Text = "GOONING",
        TextScaled = true,
        Font = Enum.Font.SourceSansBold,
    }, bg)
    State.btn = btn

    -- Bar panjang 1/25 atau 1/15
    local barFrame = make("Frame", {
        Size = UDim2.new(0.7, 0, 0.055, 0),
        Position = UDim2.new(0.15, 0, 0.68, 0),
        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
    }, bg)

    local fill = make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(255, 0, 0),
    }, barFrame)
    State.fill = fill

    local counter = makeLabel(bg, "1/" .. State.target, {1, 0.09}, {0, 0.76})
    State.counter = counter

    local final = makeLabel(bg, "", {1, 0.14}, {0, 0.85}, Color3.fromRGB(255, 255, 0))
    final.Visible = false
    State.final = final

    return gui
end
-- [3/5] HANDS + FINGERS + PHOTO FRAME
local function getChar()
    local c = player.Character
    if not c or not c:FindFirstChild("HumanoidRootPart") then return nil end
    return c
end

local function clearHandParts()
    for _, p in ipairs(State.handParts) do
        if p and p.Parent then p:Destroy() end
    end
    State.handParts = {}
end

local function buildPhotoFrame()
    -- Bingkai foto furry, dipasang di tangan kiri
    local frame = make("Part", {
        Name = "FurryPhotoFrame",
        Size = Vector3.new(0.85, 0.85, 0.08),
        Material = Enum.Material.SmoothPlastic,
        Color = Color3.fromRGB(180, 140, 60),
        Anchored = false,
        CanCollide = false,
        Massless = true,
        Transparency = 1,
    })

    local decal = make("Decal", {
        Name = "FurryImage",
        Face = Enum.NormalId.Front,
        Texture = CONFIG.FOTO_URL,
    }, frame)

    -- bingkai border
    local surface = make("SurfaceGui", {
        Face = Enum.NormalId.Front,
        CanvasSize = Vector2.new(400, 400),
        PixelsPerStud = 100,
    }, frame)
    make("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(180, 140, 60),
        BorderSizePixel = 20,
    }, surface)

    State.photoFrame = frame
    table.insert(State.handParts, frame)
    return frame
end

local function buildHands()
    local char = getChar()
    if not char then return end
    clearHandParts()

    local rArm = char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand")
    local lArm = char:FindFirstChild("Left Arm") or char:FindFirstChild("LeftHand")
    if not rArm or not lArm then return end

    local function makeHand(base, isRight)
        local h = make("Part", {
            Name = isRight and "GoonHandR" or "GoonHandL",
            Size = Vector3.new(0.7, 0.7, 0.7),
            Shape = Enum.PartType.Ball,
            Material = Enum.Material.SmoothPlastic,
            Color = base.Color,
            CanCollide = false,
            Massless = true,
            Transparency = 1,
        })
        h.CFrame = base.CFrame
        local weld = make("WeldConstraint", { Part0 = base, Part1 = h, Parent = base })
        table.insert(State.handParts, h)

        -- JARI hanya muncul kalau KONTOL GEDE
        if CONFIG.MODE_GEDE then
            for i = 1, 5 do
                local finger = make("Part", {
                    Name = "Finger" .. i,
                    Size = Vector3.new(0.12, 0.45, 0.12),
                    Material = Enum.Material.SmoothPlastic,
                    Color = base.Color,
                    CanCollide = false,
                    Massless = true,
                    Transparency = 1,
                })
                local offset = Vector3.new((i - 3) * 0.15, -0.35, 0)
                finger.CFrame = h.CFrame * CFrame.new(offset) * CFrame.Angles(math.rad(90), 0, 0)
                make("WeldConstraint", { Part0 = h, Part1 = finger, Parent = h })
                table.insert(State.handParts, finger)
            end
        end
        return h
    end

    makeHand(rArm, true)
    makeHand(lArm, false)

    -- Pasang bingkai foto di tangan kiri
    local photo = buildPhotoFrame()
    if photo and lArm then
        local lHand = State.handParts[2]
        photo.CFrame = lArm.CFrame * CFrame.new(0, -0.6, -0.4) * CFrame.Angles(math.rad(-90), math.rad(180), 0)
        make("WeldConstraint", { Part0 = lArm, Part1 = photo, Parent = lArm })
        State.welded = true
    end
end
-- [4/5] ANIMATION + FACE LOOK AT PHOTO + KONTOL
local function setTransparency(list, alpha)
    for _, p in ipairs(list) do
        if p and p.Parent and p:IsA("BasePart") then
            p.Transparency = alpha
        end
    end
end

local function facePhoto()
    local char = getChar()
    if not char or not State.photoFrame then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local targetPos = State.photoFrame.Position
    local look = CFrame.lookAt(head.Position, targetPos)
    head.CFrame = CFrame.new(head.Position, targetPos)
end

local function runColiAnimation(char)
    if not char then return end
    local rArm = char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand")
    local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    if not rArm or not torso then return end

    local origC0 = nil
    local joint = rArm:FindFirstChild("Right Shoulder") or rArm:FindFirstChild("RightShoulder")
    if joint and joint:IsA("Motor6D") then origC0 = joint.C0 end

    safeCall(function()
        for i = 1, 12 do
            if not State.gooning then break end
            local t = i / 12
            local swing = math.sin(t * math.pi * 6) * 0.25
            if joint and joint:IsA("Motor6D") and origC0 then
                joint.C0 = origC0 * CFrame.Angles(math.rad(swing * 90), 0, math.rad(-20))
            end
            setTransparency(State.handParts, 0.15)
            facePhoto()
            task.wait(0.06)
        end
    end)
    if joint and joint:IsA("Motor6D") and origC0 then joint.C0 = origC0 end
end

local function showKontol(char)
    if not char then return end
    local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    if not torso then return end

    local k = make("Part", {
        Name = "KontolGedePart",
        Size = CONFIG.MODE_GEDE and Vector3.new(0.9, 2.2, 0.9) or Vector3.new(0.55, 1.6, 0.55),
        Material = Enum.Material.SmoothPlastic,
        Color = Color3.fromRGB(230, 170, 140),
        CanCollide = false,
        Massless = true,
        Transparency = 0,
    })
    k.CFrame = torso.CFrame * CFrame.new(0, -1.2, -0.8) * CFrame.Angles(math.rad(90), 0, 0)
    make("WeldConstraint", { Part0 = torso, Part1 = k, Parent = torso })
    table.insert(State.handParts, k)
    return k
end

local function stopColi()
    local char = getChar()
    if char then
        local rArm = char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand")
        if rArm then
            local joint = rArm:FindFirstChild("Right Shoulder") or rArm:FindFirstChild("RightShoulder")
            if joint and joint:IsA("Motor6D") then
                joint.C0 = CFrame.new(-0.5, 0.5, 0) * CFrame.Angles(math.rad(90), 0, 0)
            end
        end
    end
    setTransparency(State.handParts, 0.65)
end
-- [5/5] EXEC + COUNTER + SPERMA MUNCRAT
local function burstSperma()
    local char = getChar()
    if not char then return end
    local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
    if not torso then return end

    local count = CONFIG.MODE_GEDE and 40 or 1
    for i = 1, count do
        local s = make("Part", {
            Name = "SpermaBurst",
            Size = CONFIG.MODE_GEDE and Vector3.new(0.25, 0.25, 0.9) or Vector3.new(1.2, 1.2, 14), -- lurus & besar 10 detik
            Material = Enum.Material.Neon,
            Color = Color3.fromRGB(255, 255, 255),
            CanCollide = false,
            Massless = true,
            Transparency = 0,
        })
        local dir = CONFIG.MODE_GEDE and Vector3.new(math.random(-1,1), math.random(-0.5,1), math.random(-1,1)).Unit or Vector3.new(0, 0, -1)
        s.CFrame = torso.CFrame * CFrame.new(0, -1.2, -1) * CFrame.lookAt(Vector3.zero, dir)
        s.Parent = workspace

        if CONFIG.MODE_GEDE then
            local target = s.Position + dir * math.random(8, 16)
            TweenService:Create(s, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Position = target, Transparency = 1 }):Play()
            task.delay(1.2, function() if s and s.Parent then s:Destroy() end end)
        else
            -- sperma lurus besar, hilang 10 detik
            local target = s.Position + Vector3.new(0, 0, -18)
            TweenService:Create(s, TweenInfo.new(0.5, Enum.EasingStyle.Linear), { Position = target }):Play()
            task.delay(10, function() if s and s.Parent then s:Destroy() end end)
        end
    end

    local flt = make("TextLabel", {
        Size = UDim2.new(1, 0, 0.12, 0),
        Position = UDim2.new(0, 0, 0.42, 0),
        BackgroundTransparency = 1,
        Text = "MUNCRAT!!!",
        TextColor3 = Color3.fromRGB(255, 255, 0),
        TextScaled = true,
        Font = Enum.Font.SourceSansBold,
        Parent = State.gui,
    })
    task.delay(2.5, function() if flt then flt:Destroy() end end)
end

local function startGooning()
    State.gooning = true
    State.count = 0
    State.done = false
    State.btn.Text = "STOP GOONING"

    local char = getChar()
    if char then
        buildHands()
        showKontol(char)
    end

    task.spawn(function()
        while State.gooning and State.count < State.target do
            State.count = State.count + 1
            State.counter.Text = State.count .. "/" .. State.target
            TweenService:Create(State.fill, TweenInfo.new(0.2), {
                Size = UDim2.new(State.count / State.target, 0, 1, 0),
            }):Play()
            runColiAnimation(getChar())
            task.wait(0.18)
        end

        if State.count >= State.target then
            State.gooning = false
            State.done = true
            State.btn.Text = "GOONING"
            stopColi()
            burstSperma()
            State.final.Text = "MUNCRAT!!!"
            State.final.Visible = true
        end
    end)
end

-- main
local function main()
    buildUI()
    State.btn.MouseButton1Click:Connect(function()
        if State.running then return end
        if State.done then
            State.done = false
            State.count = 0
            State.counter.Text = "1/" .. State.target
            State.fill.Size = UDim2.new(0, 0, 1, 0)
            State.final.Visible = false
        end
        if State.gooning then
            State.gooning = false
            State.btn.Text = "GOONING"
            stopColi()
            return
        end
        State.running = true
        startGooning()
        task.wait(0.1)
        State.running = false
    end)
end

main()

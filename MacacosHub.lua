-- Loader: roda o script certo pelo PlaceId
local MACACOS, BTM = 15318113891, 121604956428343

if game.PlaceId == MACACOS then
-- Macacos Fatais: Auto Collect (toggle) + Sell All
if _G.MacacosScrap then pcall(_G.MacacosScrap, false) end
if _G.MacacosUI then pcall(function() _G.MacacosUI:Destroy() end) end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local plr = Players.LocalPlayer

local function hrp()
    local c = plr.Character or plr.CharacterAdded:Wait()
    return c:WaitForChild("HumanoidRootPart")
end

local function fire(part, pp)
    pp.HoldDuration = 0
    hrp().CFrame = part.CFrame + Vector3.new(0, 3, 0)
    task.wait(0.2)
    fireproximityprompt(pp)
    task.wait(0.15)
end

-- estado
local collecting = false
local busy = false
local origem = nil
local count = 0

local vendaveis = {}
local function minerios()
    -- detecta sozinho: qualquer prompt "Collect X" no mapa
    local out = {}
    for _, pp in ipairs(workspace:GetDescendants()) do
        if pp:IsA("ProximityPrompt") and pp.Enabled and pp.ObjectText:match("^Collect ") then
            local item = pp.Parent
            if item:IsA("BasePart") and item.Transparency < 1 then
                vendaveis[item.Name] = true
                table.insert(out, {item, pp})
            end
        end
    end
    return out
end

local function noBag()
    local n = 0
    for _, t in ipairs(plr.Backpack:GetChildren()) do
        if vendaveis[t.Name] then n += 1 end
    end
    local c = plr.Character
    if c then
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") and vendaveis[t.Name] then n += 1 end
        end
    end
    return n
end

minerios()
-- ===== UI =====
local C = {
    bg = Color3.fromRGB(22, 23, 27),
    top = Color3.fromRGB(28, 29, 34),
    row = Color3.fromRGB(32, 33, 39),
    line = Color3.fromRGB(46, 48, 56),
    txt = Color3.fromRGB(230, 231, 235),
    dim = Color3.fromRGB(140, 143, 152),
    on = Color3.fromRGB(64, 170, 110),
    off = Color3.fromRGB(70, 72, 82),
    sell = Color3.fromRGB(214, 160, 52),
}

local function corner(o, r) local u = Instance.new("UICorner") u.CornerRadius = UDim.new(0, r or 4) u.Parent = o end
local function stroke(o) local s = Instance.new("UIStroke") s.Color = C.line s.Thickness = 1 s.Parent = o end
local function label(parent, text, size, color, xa)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamMedium
    l.Text = text
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = xa or Enum.TextXAlignment.Left
    l.AutoLocalize = false
    l.Parent = parent
    return l
end

local gui = Instance.new("ScreenGui")
gui.Name = "MacacosScrapUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
_G.MacacosUI = gui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(240, 696)
main.Position = UDim2.new(0, 24, 0.5, -348)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
corner(main, 4) stroke(main)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 32)
top.BackgroundColor3 = C.top
top.BorderSizePixel = 0
top.Parent = main
corner(top, 4)
local fix = Instance.new("Frame") fix.Size = UDim2.new(1, 0, 0, 4) fix.Position = UDim2.new(0, 0, 1, -4)
fix.BackgroundColor3 = C.top fix.BorderSizePixel = 0 fix.Parent = top

local title = label(top, "Macacos  ·  Scrap", 13, C.txt)
title.Size = UDim2.new(1, -40, 1, 0) title.Position = UDim2.fromOffset(12, 0)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(24, 24)
minBtn.Position = UDim2.new(1, -28, 0, 4)
minBtn.BackgroundColor3 = C.row
minBtn.Text = "–"
minBtn.TextColor3 = C.dim
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.AutoLocalize = false
minBtn.AutoButtonColor = false
minBtn.Parent = top
corner(minBtn, 3)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -16, 1, -40)
body.Position = UDim2.fromOffset(8, 36)
body.BackgroundTransparency = 1
body.Parent = main
local lay = Instance.new("UIListLayout") lay.Padding = UDim.new(0, 6) lay.Parent = body

-- linha toggle
local row = Instance.new("Frame")
row.Size = UDim2.new(1, 0, 0, 36)
row.BackgroundColor3 = C.row
row.BorderSizePixel = 0
row.Parent = body
corner(row, 3)
local rl = label(row, "Auto Collect", 13, C.txt) rl.Size = UDim2.new(1, -60, 1, 0) rl.Position = UDim2.fromOffset(10, 0)

local sw = Instance.new("TextButton")
sw.Size = UDim2.fromOffset(38, 20)
sw.Position = UDim2.new(1, -48, 0.5, -10)
sw.BackgroundColor3 = C.off
sw.Text = ""
sw.AutoButtonColor = false
sw.Parent = row
corner(sw, 10)
local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(16, 16)
knob.Position = UDim2.fromOffset(2, 2)
knob.BackgroundColor3 = C.txt
knob.BorderSizePixel = 0
knob.Parent = sw
corner(knob, 8)

-- linha chams
local chamsOn = false
local hls = {}
local row2 = row:Clone()
row2.Parent = body
row2:FindFirstChildOfClass("TextLabel").Text = "Chams"
local sw2 = row2:FindFirstChildOfClass("TextButton")
local knob2 = sw2:FindFirstChildOfClass("Frame")
local function limparChams()
    for item, h in pairs(hls) do h:Destroy() hls[item] = nil end
end
sw2.MouseButton1Click:Connect(function()
    chamsOn = not chamsOn
    TweenService:Create(sw2, TweenInfo.new(0.15), {BackgroundColor3 = chamsOn and C.on or C.off}):Play()
    TweenService:Create(knob2, TweenInfo.new(0.15), {Position = chamsOn and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}):Play()
    if not chamsOn then limparChams() end
end)
task.spawn(function()
    while gui.Parent do
        if chamsOn then
            local vivos = {}
            for _, v in ipairs(minerios()) do
                local item = v[1]
                vivos[item] = true
                if not hls[item] then
                    local h = Instance.new("Highlight")
                    h.Adornee = item
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.FillColor = item.Name == "Gold" and Color3.fromRGB(240, 196, 70)
                        or item.Name == "Copper" and Color3.fromRGB(210, 120, 70)
                        or Color3.fromRGB(120, 200, 255)
                    h.FillTransparency = 0.45
                    h.OutlineColor = Color3.new(1, 1, 1)
                    h.Parent = gui
                    hls[item] = h
                end
            end
            for item, h in pairs(hls) do
                if not vivos[item] then h:Destroy() hls[item] = nil end
            end
        end
        task.wait(0.4)
    end
    limparChams()
end)

-- linha velocimetro
local row3 = row:Clone()
row3.Parent = body
row3:FindFirstChildOfClass("TextLabel").Text = "Velocimetro"
local sw3 = row3:FindFirstChildOfClass("TextButton")
local knob3 = sw3:FindFirstChildOfClass("Frame")
_G.HubSpeedOn = false
_G.MacacosCtrlOn = false
sw3.MouseButton1Click:Connect(function()
    _G.HubSpeedOn = not _G.HubSpeedOn
    local v = _G.HubSpeedOn
    TweenService:Create(sw3, TweenInfo.new(0.15), {BackgroundColor3 = v and C.on or C.off}):Play()
    TweenService:Create(knob3, TweenInfo.new(0.15), {Position = v and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}):Play()
end)

-- botao sell
local sellBtn = Instance.new("TextButton")
sellBtn.Size = UDim2.new(1, 0, 0, 36)
sellBtn.BackgroundColor3 = C.sell
sellBtn.Text = "Sell All"
sellBtn.TextColor3 = Color3.fromRGB(25, 22, 15)
sellBtn.Font = Enum.Font.GothamBold
sellBtn.TextSize = 13
sellBtn.AutoLocalize = false
sellBtn.AutoButtonColor = true
sellBtn.Parent = body
corner(sellBtn, 3)

local status = label(body, "Na mochila: 0", 12, C.dim)
status.Size = UDim2.new(1, 0, 0, 18)
status.Position = UDim2.fromOffset(2, 0)

local function setStatus(t) status.Text = t end
local function refresh() if not busy then setStatus("No mapa: " .. #minerios() .. "   ·   Mochila: " .. noBag()) end end

-- drag
do
    local dragging, start, startPos
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, startPos = true, i.Position, main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- minimizar
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    minBtn.Text = minimized and "+" or "–"
    TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
        Size = minimized and UDim2.fromOffset(240, 32) or UDim2.fromOffset(240, 696)
    }):Play()
end)

-- toggle
local function setToggle(v)
    collecting = v
    TweenService:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = v and C.on or C.off}):Play()
    TweenService:Create(knob, TweenInfo.new(0.15), {Position = v and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}):Play()
    if v then
        origem = hrp().CFrame
    else
        task.spawn(function()
            while busy do task.wait() end
            if origem then hrp().CFrame = origem origem = nil end
            refresh()
        end)
    end
end
_G.MacacosScrap = setToggle
sw.MouseButton1Click:Connect(function() setToggle(not collecting) end)

-- sell all
sellBtn.MouseButton1Click:Connect(function()
    if busy and not collecting then return end
    task.spawn(function()
        local estava = collecting
        if estava then collecting = false while busy do task.wait() end end
        busy = true
        local volta = origem or hrp().CFrame
        local rec = workspace:FindFirstChild("ScrapRecycler")
        local root = rec and rec:FindFirstChild("RootPart")
        local pp = root and root:FindFirstChildOfClass("ProximityPrompt")
        if pp then
            setStatus("Vendendo...")
            local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
            for _ = 1, 200 do
                local tool
                for _, t in ipairs(plr.Backpack:GetChildren()) do
                    if t:IsA("Tool") and vendaveis[t.Name] then tool = t break end
                end
                local held = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
                if held and vendaveis[held.Name] then tool = held end
                if not tool or not hum then break end
                if tool.Parent ~= plr.Character then hum:EquipTool(tool) task.wait(0.1) end
                fire(root, pp)
                local t0 = os.clock()
                while tool.Parent == plr.Character and os.clock() - t0 < 1 do task.wait() end
                if tool.Parent == plr.Character then break end
            end
            if hum then hum:UnequipTools() end
        end
        if not estava then hrp().CFrame = volta end
        busy = false
        collecting = estava
        refresh()
    end)
end)

-- loop de coleta
task.spawn(function()
    while gui.Parent do
        if collecting then
            local lista = minerios()
            if #lista > 0 then
                busy = true
                for _, v in ipairs(lista) do
                    if not collecting then break end
                    if v[2].Enabled and v[1].Parent then fire(v[1], v[2]) end
                end
                busy = false
            end
            refresh()
            task.wait(0.1)
        else
            refresh()
            task.wait(0.5)
        end
    end
end)

-- ===== Anti Hit: monstro perto -> pula o item / foge pro lugar seguro =====
local antiOn = false
local ANTI_ITEM, ANTI_ME = 35, 30 -- Dus/Lurker andam a 40
local function monstros()
    local out = {}
    for _, f in ipairs(workspace:GetChildren()) do
        if f:IsA("Folder") and f.Name ~= "Friendly" then
            for _, m in ipairs(f:GetChildren()) do
                local h = m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
                local r = h and m:FindFirstChild("HumanoidRootPart")
                if r and not Players:GetPlayerFromCharacter(m) then table.insert(out, r) end
            end
        end
    end
    return out
end
local function perigo(pos, raio)
    for _, r in ipairs(monstros()) do
        if (r.Position - pos).Magnitude < raio then return true end
    end
    return false
end
local function lugarSeguro()
    local mt = workspace:FindFirstChild("MonsterTeleport")
    local anti = mt and mt:FindFirstChild("AntiMonstro") -- zona que expulsa monstro
    if anti then return CFrame.new(anti.Position.X, anti.Position.Y - anti.Size.Y / 2 + 5, anti.Position.Z) end -- chao do lobby
    local rec = workspace:FindFirstChild("ScrapRecycler")
    local root = rec and rec:FindFirstChild("RootPart")
    return root and (root.CFrame + Vector3.new(0, 4, 0))
end
-- Anti Hit de verdade: o kill e Touched no server na hitbox do monstro (HumanoidRootPart / HitBox do Dus).
-- Toque do teu boneco e detectado pelo TEU client -> apaga o TouchInterest da hitbox aqui e o toque nunca e reportado.
local function ehMonstro(m)
    if not (m and m:IsA("Model")) or not m:FindFirstChildOfClass("Humanoid") then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    local f = workspace:FindFirstChild("Friendly")
    if f and m:IsDescendantOf(f) then return false end
    return true
end
local function donoModel(x)
    local m = x:FindFirstAncestorOfClass("Model")
    while m do
        if m:FindFirstChildOfClass("Humanoid") then return m end
        m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
    end
end
local function limparHitbox(t)
    if (antiOn or _G.MacacosCtrlAtivo) and t:IsA("TouchTransmitter") and ehMonstro(donoModel(t)) then t:Destroy() end
end
-- qualquer monstro (em pasta ou solto no Workspace, tipo o Meat de evento)
local function varrer()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("TouchTransmitter") then limparHitbox(d) end
    end
end
-- monstro que nasce na hora: apaga no mesmo frame
local addConn = workspace.DescendantAdded:Connect(function(d)
    if d:IsA("TouchTransmitter") then task.defer(limparHitbox, d) end
end)
gui.Destroying:Connect(function() addConn:Disconnect() end)
task.spawn(function()
    while gui.Parent do
        if antiOn or _G.MacacosCtrlAtivo then varrer() end
        task.wait(1)
    end
end)

-- Bot perto = fisica dele no TEU client (nearest-player ownership). Segura ele a DIST_BOT de ti.
-- Se a fisica nao for tua, a escrita fica so local e o server corrige: sem efeito colateral.
local DIST_BOT = 25
local RunS = game:GetService("RunService")
local bots = {}
task.spawn(function()
    while gui.Parent do
        local l = {}
        for _, h in ipairs(workspace:GetDescendants()) do
            if h:IsA("Humanoid") and ehMonstro(h.Parent) then
                local r = h.Parent:FindFirstChild("HumanoidRootPart")
                if r then table.insert(l, r) end
            end
        end
        bots = l
        task.wait(1)
    end
end)
local botConn = RunS.Heartbeat:Connect(function()
    if not antiOn then return end
    local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not me then return end
    for _, r in ipairs(bots) do
        do
            if r.Parent and not r.Anchored and r ~= _G.MacacosDragBot then
                local off = r.Position - me.Position
                local plano = Vector3.new(off.X, 0, off.Z)
                if plano.Magnitude < DIST_BOT then
                    local dir = plano.Magnitude > 0.1 and plano.Unit or Vector3.new(1, 0, 0)
                    local alvo = me.Position + dir * DIST_BOT
                    r.CFrame = CFrame.new(Vector3.new(alvo.X, r.Position.Y, alvo.Z)) * (r.CFrame - r.Position)
                    r.AssemblyLinearVelocity = Vector3.zero
                end
            end
        end
    end
end)
gui.Destroying:Connect(function() botConn:Disconnect() end)

-- ===== Sell (funcao reusada pelo Auto Farm) =====
local function venderTudo()
    local rec = workspace:FindFirstChild("ScrapRecycler")
    local root = rec and rec:FindFirstChild("RootPart")
    local pp = root and root:FindFirstChildOfClass("ProximityPrompt")
    local hum = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
    if not (pp and hum) then return end
    for _ = 1, 200 do
        local tool
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and vendaveis[t.Name] then tool = t break end
        end
        local held = plr.Character and plr.Character:FindFirstChildOfClass("Tool")
        if held and vendaveis[held.Name] then tool = held end
        if not tool then break end
        if tool.Parent ~= plr.Character then hum:EquipTool(tool) task.wait(0.1) end
        fire(root, pp)
        local t0 = os.clock()
        while tool.Parent == plr.Character and os.clock() - t0 < 1 do task.wait() end
        if tool.Parent == plr.Character then break end
    end
    hum:UnequipTools()
end

-- ===== Auto Farm: coleta tudo -> mapa 0 -> vende tudo -> espera >= 10 no mapa -> repete =====
local farmOn = false
local MIN_MAPA = 10
task.spawn(function()
    local fase = "coletar"
    while gui.Parent do
        if farmOn then
            if collecting then setToggle(false) end
            busy = true
            if fase == "coletar" then
                local lista = minerios()
                if #lista == 0 then
                    fase = "vender"
                else
                    for _, v in ipairs(lista) do
                        if not farmOn then break end
                        local livre = true
                        if livre and v[2].Enabled and v[1].Parent then fire(v[1], v[2]) end
                    end
                    setStatus("Farm: coletando  ·  mapa " .. #minerios() .. "  ·  mochila " .. noBag())
                end
            elseif fase == "vender" then
                setStatus("Farm: vendendo " .. noBag() .. " itens")
                venderTudo()
                fase = "esperar"
            else
                local n = #minerios()
                setStatus("Farm: esperando " .. n .. "/" .. MIN_MAPA .. " no mapa")
                local s = lugarSeguro()
                local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if s and me and (me.Position - s.Position).Magnitude > 15 then me.CFrame = s end
                if n >= MIN_MAPA then fase = "coletar" end
            end
            busy = false
            task.wait(0.1)
        else
            fase = "coletar"
            task.wait(0.3)
        end
    end
end)

-- linhas novas (mesmo estilo do Chams), antes do Sell All
local function linhaToggle(nome, onChange)
    local r = row:Clone()
    r.Parent = body
    r:FindFirstChildOfClass("TextLabel").Text = nome
    local s = r:FindFirstChildOfClass("TextButton")
    local k = s:FindFirstChildOfClass("Frame")
    s.BackgroundColor3 = C.off k.Position = UDim2.fromOffset(2, 2)
    local v = false
    s.MouseButton1Click:Connect(function()
        v = not v
        TweenService:Create(s, TweenInfo.new(0.15), {BackgroundColor3 = v and C.on or C.off}):Play()
        TweenService:Create(k, TweenInfo.new(0.15), {Position = v and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}):Play()
        onChange(v)
    end)
end
linhaToggle("Auto Farm", function(v)
    farmOn = v
    if not v then task.spawn(function() while busy do task.wait() end refresh() end) end
end)
linhaToggle("Anti Hit", function(v) antiOn = v end)

-- ===== Drag Monsters: bot com fisica no teu client (ReceiveAge 0) -> arrasta com o mouse =====
local dragOn = false
local dragHl = Instance.new("Highlight")
dragHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
dragHl.FillTransparency = 0.6
dragHl.OutlineColor = Color3.new(1, 1, 1)
dragHl.Enabled = false
dragHl.Parent = gui
local mouse = plr:GetMouse()
local cam = workspace.CurrentCamera
local function botDoAlvo(part)
    local m = part and part:FindFirstAncestorOfClass("Model")
    while m and not (m:FindFirstChildOfClass("Humanoid") and ehMonstro(m)) do
        m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
    end
    local r = m and m:FindFirstChild("HumanoidRootPart")
    if r and not r.Anchored then return m, r end
end
-- fisica tua = ele ta se MEXENDO e o server nao manda posicao (ReceiveAge 0).
-- Parado, ReceiveAge tambem fica 0 (server nao manda nada) -> nao da pra saber, conta como nao-teu.
local function ehMeu(r) return r.ReceiveAge < 0.01 and r.AssemblyLinearVelocity.Magnitude > 1 end
-- ===== Terceira Pessoa: EasyFirstPerson so libera Classic pra whitelist de dev (isAllowedUser).
-- Vira o upvalue "nao e dev" pra false e chama o ApplyCameraMode do proprio jogo.
local function setDev(liberado)
    for _, f in ipairs(getgc()) do
        if type(f) == "function" and islclosure(f) and not isexecutorclosure(f)
            and (debug.info(f, "s") or ""):find("EasyFirstPerson") and table.find(debug.getconstants(f), "LockFirstPerson") then
            for i, u in pairs(debug.getupvalues(f)) do
                if type(u) == "boolean" then debug.setupvalue(f, i, not liberado) end
            end
            pcall(f)
        end
    end
    plr.CameraMaxZoomDistance = liberado and 20 or 0.5
    if liberado then -- o zoom tava preso em 0.5: empurra a camera pra fora
        task.spawn(function()
            plr.CameraMinZoomDistance = 10
            task.wait(0.3)
            plr.CameraMinZoomDistance = 0.5
        end)
    end
    if not liberado then plr.CameraMode = Enum.CameraMode.LockFirstPerson end
end
local tpOn = false
linhaToggle("Terceira Pessoa", function(v) tpOn = v setDev(v) end)
-- o jogo volta pra 1a pessoa ao spawnar/apertar Play: reaplica sozinho
task.spawn(function()
    while gui.Parent do
        if tpOn and plr.CameraMode == Enum.CameraMode.LockFirstPerson then setDev(true) end
        task.wait(0.5)
    end
end)
-- caixa invisivel grande soldada no bot (so no teu client) pra facilitar o clique
local caixas = {}
local function tirarCaixas() for r, c in pairs(caixas) do c:Destroy() caixas[r] = nil end end
linhaToggle("Drag Monsters", function(v)
    dragOn = v
    if not v then _G.MacacosDragBot = nil dragHl.Enabled = false if not _G.MacacosCtrlOn then tirarCaixas() end end
end)
task.spawn(function()
    while gui.Parent do
        if dragOn or _G.MacacosCtrlOn then
            for _, r in ipairs(bots) do
                if r.Parent and not r.Anchored and not caixas[r] then
                    local c = Instance.new("Part")
                    c.Name = "DragBox"
                    c.Size = Vector3.new(9, 12, 9)
                    c.Transparency = 1
                    c.CanCollide = false
                    c.CanTouch = false
                    c.CanQuery = true
                    c.Massless = true
                    c.CFrame = r.CFrame
                    local w = Instance.new("WeldConstraint")
                    w.Part0, w.Part1 = r, c
                    w.Parent = c
                    c.Parent = r.Parent
                    caixas[r] = c
                end
            end
            for r, c in pairs(caixas) do if not r.Parent then c:Destroy() caixas[r] = nil end end
        end
        task.wait(1)
    end
    tirarCaixas()
end)
local dragC1 = UIS.InputBegan:Connect(function(i, gp)
    if gp or not dragOn or i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local _, r = botDoAlvo(mouse.Target)
    if r and ehMeu(r) then _G.MacacosDragBot = r end
end)
local dragC2 = UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then _G.MacacosDragBot = nil end
end)
local dragC3 = RunS.Heartbeat:Connect(function()
    if not dragOn then return end
    local r = _G.MacacosDragBot
    if r and r.Parent then
        local ray = cam:ScreenPointToRay(mouse.X, mouse.Y)
        local prm = RaycastParams.new()
        prm.FilterType = Enum.RaycastFilterType.Exclude
        prm.FilterDescendantsInstances = {r.Parent, plr.Character}
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, prm)
        local pos = hit and hit.Position or (ray.Origin + ray.Direction * 60)
        r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) * (r.CFrame - r.Position)
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
        dragHl.Adornee = r.Parent
        dragHl.FillColor = Color3.fromRGB(70, 200, 110)
        dragHl.Enabled = true
    else
        _G.MacacosDragBot = nil
        -- hover: verde = da pra arrastar, vermelho = fisica de outro
        local m, hr = botDoAlvo(mouse.Target)
        if m then
            dragHl.Adornee = m
            dragHl.FillColor = ehMeu(hr) and Color3.fromRGB(70, 200, 110) or Color3.fromRGB(230, 70, 70)
            dragHl.Enabled = true
        else
            dragHl.Enabled = false
        end
    end
end)
gui.Destroying:Connect(function() dragC1:Disconnect() dragC2:Disconnect() dragC3:Disconnect() _G.MacacosDragBot = nil end)

-- ===== Control Monster: clica num bicho com fisica tua e controla ele com WASD clean (velocidade dele + 2). F5 para.
local ctrlOn, ctrlBot, ctrlHum = false, nil, nil
local ctrlNoClip, ctrlInfJump = false, false
local ctrlBoost, CTRL_BOOST = false, 15 -- Monster Speed Boost: +15 em cima da velocidade do bicho
local ctrlAura, CTRL_AURA_DIST = false, 25 -- Kill Aura: encosta nos macacos sem precisar chegar perto
local ctrlOrigSpeed, ctrlOrigAutoRot = 16, true
local ctrlSmoothLook = Vector3.new(0, 0, -1)
local ctrlSmoothVel = Vector3.zero
local ctrlOrigem = nil -- onde tu tava quando pegou o bicho
local CTRL_ALTURA = 13
local CTRL_PULO = 75 -- velocidade pra cima no pulo (normal do Roblox ~50)
local tituloOrig = title.Text
local function pararCtrl()
    if not ctrlBot then return end
    if ctrlHum and ctrlHum.Parent then
        ctrlHum.AutoRotate = ctrlOrigAutoRot
        ctrlHum.WalkSpeed = ctrlOrigSpeed
        ctrlHum:Move(Vector3.zero, false)
    end
    ctrlBot = nil
    ctrlHum = nil
    ctrlSmoothVel = Vector3.zero
    _G.MacacosDragBot = nil
    local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if me then
        me.Anchored = false
        if ctrlOrigem then me.CFrame = ctrlOrigem me.AssemblyLinearVelocity = Vector3.zero end -- volta pra onde tu tava
    end
    ctrlOrigem = nil
    _G.MacacosCtrlAtivo = false
    local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
    if h then cam.CameraSubject = h end
    title.Text = tituloOrig
end
linhaToggle("Control Monster", function(v)
    ctrlOn = v
    _G.MacacosCtrlOn = v
    if not v then pararCtrl() if not dragOn then tirarCaixas() end end
end)
local ctrlC1 = UIS.InputBegan:Connect(function(i, gp)
    if i.KeyCode == Enum.KeyCode.F5 then pararCtrl() return end
    if gp then return end
    if ctrlBot and i.KeyCode == Enum.KeyCode.Space then
        -- pulo alto: empurra o root pra cima direto (Humanoid.Jump do bicho nao responde)
        local r = ctrlBot
        local noChao = ctrlInfJump or not ctrlHum or ctrlHum.FloorMaterial ~= Enum.Material.Air or math.abs(r.AssemblyLinearVelocity.Y) < 1
        if noChao then
            local v = r.AssemblyLinearVelocity
            r.AssemblyLinearVelocity = Vector3.new(v.X, CTRL_PULO, v.Z)
            if ctrlHum then ctrlHum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
        return
    end
    if not ctrlOn or ctrlBot or i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local m, r = botDoAlvo(mouse.Target)
    if not r or not ehMeu(r) then return end
    ctrlBot = r
    ctrlHum = m:FindFirstChildOfClass("Humanoid")
    ctrlOrigSpeed = ctrlHum and ctrlHum.WalkSpeed or 16
    ctrlOrigAutoRot = ctrlHum and ctrlHum.AutoRotate or true
    if ctrlHum then
        ctrlHum.AutoRotate = false
        ctrlHum.WalkSpeed = ctrlOrigSpeed + 2
    end
    local look = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
    ctrlSmoothLook = (look.Magnitude > 0.001) and look.Unit or Vector3.new(0, 0, -1)
    ctrlSmoothVel = Vector3.new(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z)
    _G.MacacosDragBot = r -- anti hit nao empurra ele
    local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    _G.MacacosCtrlAtivo = true
    task.spawn(varrer) -- anti hit (TouchInterest) ligado enquanto controla
    ctrlOrigem = me and me.CFrame -- teu boneco segue 15 studs acima do bicho (fica perto = fisica continua tua)
    cam.CameraSubject = ctrlHum or r
    title.Text = "Controlando " .. m.Name .. " (" .. math.floor(ctrlOrigSpeed + 2) .. ")  ·  F5 para"
end)
local ctrlC2 = RunS.Heartbeat:Connect(function(dt)
    local r = ctrlBot
    if not r then return end
    if not r.Parent then pararCtrl() return end

    local speed = ctrlOrigSpeed + 2 + (ctrlBoost and CTRL_BOOST or 0)
    if ctrlHum and ctrlHum.Parent then
        ctrlHum.WalkSpeed = speed
    end

    local cf = cam.CFrame
    local fFlat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    local dFlat = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
    local f = (fFlat.Magnitude > 0.001) and fFlat.Unit or Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
    if f.Magnitude <= 0.001 then f = Vector3.new(0, 0, -1) else f = f.Unit end
    local d = (dFlat.Magnitude > 0.001) and dFlat.Unit or Vector3.new(-f.Z, 0, f.X)

    local mv = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv += f end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv -= f end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv += d end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv -= d end

    local hasInput = mv.Magnitude > 0.001
    local targetDir = hasInput and mv.Unit or ctrlSmoothLook

    if hasInput then
        if (ctrlSmoothLook + targetDir).Magnitude < 0.01 then
            ctrlSmoothLook = (ctrlSmoothLook + Vector3.new(-targetDir.Z, 0, targetDir.X) * 0.25).Unit
        end
        ctrlSmoothLook = ctrlSmoothLook:Lerp(targetDir, math.clamp(dt * 12, 0, 1)).Unit
    end

    local targetVel = hasInput and (targetDir * speed) or Vector3.zero
    local velAlpha = math.clamp(dt * (hasInput and 16 or 14), 0, 1)
    ctrlSmoothVel = ctrlSmoothVel:Lerp(targetVel, velAlpha)

    if ctrlHum and ctrlHum.Parent then
        ctrlHum:Move(hasInput and targetDir or Vector3.zero, false)
    end

    local curVel = r.AssemblyLinearVelocity
    r.AssemblyLinearVelocity = Vector3.new(ctrlSmoothVel.X, curVel.Y, ctrlSmoothVel.Z)
    r.AssemblyAngularVelocity = Vector3.zero

    if hasInput and ctrlSmoothLook.Magnitude > 0.001 then
        local pos = r.Position
        r.CFrame = CFrame.lookAt(pos, pos + ctrlSmoothLook)
    end

    -- fica sempre MAIS PERTO do bicho que qualquer outro player (fisica vai pro mais perto).
    -- Prioridade: em cima -> lados -> frente/tras -> em cima colado. Embaixo so em ultimo caso.
    -- Tua frente aponta pra FORA do bicho (em cima = pra cima, do lado = pro lado): BloodMan nao te ve olhando.
    local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if me then
        local outro = math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            local pr = p ~= plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if pr then outro = math.min(outro, (pr.Position - r.Position).Magnitude) end
        end
        local lado = r.CFrame.RightVector
        local frente = r.CFrame.LookVector
        local opcoes = {
            Vector3.new(0, CTRL_ALTURA, 0),
            lado * 8 + Vector3.new(0, 3, 0), -lado * 8 + Vector3.new(0, 3, 0),
            -frente * 8 + Vector3.new(0, 3, 0), frente * 8 + Vector3.new(0, 3, 0),
            Vector3.new(0, 7, 0), lado * 5, -lado * 5,
            Vector3.new(0, -8, 0),
        }
        local esc = opcoes[#opcoes]
        for _, o in ipairs(opcoes) do
            if o.Magnitude < outro - 2 then esc = o break end
        end
        local pos = r.Position + esc
        local dir = esc.Unit
        local up = math.abs(dir.Y) > 0.9 and frente or Vector3.new(0, 1, 0)
        me.CFrame = CFrame.lookAt(pos, pos + dir, up)
        me.AssemblyLinearVelocity = Vector3.zero
    end
end)
gui.Destroying:Connect(function() ctrlC1:Disconnect() ctrlC2:Disconnect() pararCtrl() end)
-- Monster No Clip: bicho controlado atravessa parede (CanCollide off; a fisica e tua, entao replica)
local colOrig = {}
local function voltarColisao()
    for pt, v in pairs(colOrig) do if pt.Parent then pt.CanCollide = v end colOrig[pt] = nil end
end
linhaToggle("Monster No Clip", function(v) ctrlNoClip = v if not v then voltarColisao() end end)
linhaToggle("Inf Jump", function(v) ctrlInfJump = v end)
linhaToggle("Monster Speed", function(v) ctrlBoost = v end)
linhaToggle("Kill Aura", function(v) ctrlAura = v end)
local ncConn = RunS.Stepped:Connect(function()
    local r = ctrlBot
    if not (ctrlNoClip and r and r.Parent) then
        if next(colOrig) then voltarColisao() end
        return
    end
    for _, pt in ipairs(r.Parent:GetDescendants()) do
        if pt:IsA("BasePart") and pt.CanCollide then
            if colOrig[pt] == nil then colOrig[pt] = true end
            pt.CanCollide = false
        end
    end
end)
gui.Destroying:Connect(function() ncConn:Disconnect() voltarColisao() end)
-- Kill Aura: fisica do bicho e tua -> TEU client reporta Touched do KillOnTouch pro server.
-- firetouchinterest manda o toque sem encostar, pros macacos a CTRL_AURA_DIST studs.
task.spawn(function()
    while gui.Parent do
        local r = ctrlBot
        local kot = r and r:FindFirstChild("KillOnTouch")
        if ctrlAura and kot then
            for _, p in ipairs(Players:GetPlayers()) do
                local ch = p ~= plr and p.Character
                local h = ch and ch:FindFirstChildOfClass("Humanoid")
                local pr = ch and ch:FindFirstChild("HumanoidRootPart")
                if pr and h and h.Health > 0 and (pr.Position - r.Position).Magnitude <= CTRL_AURA_DIST then
                    firetouchinterest(r, pr, 0)
                    task.wait()
                    firetouchinterest(r, pr, 1)
                end
            end
        end
        task.wait(0.15)
    end
end)
-- ===== TP Monster (painel proprio): Save Point / Loop TP / TP Point
-- So mexe em bicho com fisica no TEU client. Uma vez pego (andando + ReceiveAge 0) ele fica na lista
-- enquanto o server nao voltar a mandar posicao dele (ReceiveAge sobe = perdeu).
do
    local ponto = nil
    local loopOn = false
    local pegos = {}
    local pn = Instance.new("Frame")
    pn.Size = UDim2.fromOffset(200, 32 + 8 + 36 * 3 + 6 * 4 + 18 + 120 + 8)
    pn.Position = UDim2.new(0, 24 + 240 + 10, 0.5, -243)
    pn.BackgroundColor3 = C.bg
    pn.BorderSizePixel = 0
    pn.ClipsDescendants = true
    pn.Parent = gui
    corner(pn, 4) stroke(pn)
    local tp2 = top:Clone()
    for _, x in ipairs(tp2:GetChildren()) do if x:IsA("TextButton") then x:Destroy() end end
    tp2.Parent = pn
    tp2:FindFirstChildOfClass("TextLabel").Text = "TP Monster"
    local bd = Instance.new("Frame")
    bd.Size = UDim2.new(1, -16, 1, -40)
    bd.Position = UDim2.fromOffset(8, 36)
    bd.BackgroundTransparency = 1
    bd.Parent = pn
    local ly = Instance.new("UIListLayout") ly.Padding = UDim.new(0, 6) ly.SortOrder = Enum.SortOrder.LayoutOrder ly.Parent = bd
    local function botao(txt, cor, ordem)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 36)
        b.BackgroundColor3 = cor
        b.Text = txt
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.AutoLocalize = false
        b.LayoutOrder = ordem
        b.Parent = bd
        corner(b, 3)
        return b
    end
    local saveB = botao("Save Point", Color3.fromRGB(70, 130, 220), 1)
    local lr = row:Clone()
    lr.LayoutOrder = 2
    lr.Parent = bd
    lr:FindFirstChildOfClass("TextLabel").Text = "Loop TP"
    local ls = lr:FindFirstChildOfClass("TextButton")
    local lk = ls:FindFirstChildOfClass("Frame")
    ls.BackgroundColor3 = C.off lk.Position = UDim2.fromOffset(2, 2)
    local tpB = botao("TP Point", Color3.fromRGB(64, 170, 110), 3)
    local info = label(bd, "Sem ponto salvo", 12, C.dim)
    info.Size = UDim2.new(1, 0, 0, 18)
    info.LayoutOrder = 4
    -- lista dos bichos com fisica tua agora
    local lista = Instance.new("ScrollingFrame")
    lista.Size = UDim2.new(1, 0, 0, 120)
    lista.BackgroundColor3 = C.row
    lista.BorderSizePixel = 0
    lista.ScrollBarThickness = 3
    lista.ScrollBarImageColor3 = C.line
    lista.CanvasSize = UDim2.new()
    lista.AutomaticCanvasSize = Enum.AutomaticSize.Y
    lista.LayoutOrder = 5
    lista.Parent = bd
    corner(lista, 3)
    local nomes = label(lista, "", 12, Color3.fromRGB(70, 200, 110))
    nomes.Size = UDim2.new(1, -12, 0, 0)
    nomes.Position = UDim2.fromOffset(8, 4)
    nomes.AutomaticSize = Enum.AutomaticSize.Y
    nomes.TextYAlignment = Enum.TextYAlignment.Top
    nomes.TextWrapped = true

    local function atualizarPegos()
        for _, r in ipairs(bots) do
            if r.Parent and not r.Anchored and ehMeu(r) then pegos[r] = true end
        end
        local n = 0
        for r in pairs(pegos) do
            if not r.Parent or r.Anchored or r.ReceiveAge > 0.05 then pegos[r] = nil else n += 1 end
        end
        return n
    end
    local function mandar()
        if not ponto then return 0 end
        local n = 0
        for r in pairs(pegos) do
            if r ~= _G.MacacosDragBot then
                r.CFrame = ponto + Vector3.new(0, 3, 0)
                r.AssemblyLinearVelocity = Vector3.zero
                r.AssemblyAngularVelocity = Vector3.zero
                n += 1
            end
        end
        return n
    end
    saveB.MouseButton1Click:Connect(function()
        local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if not me then return end
        ponto = CFrame.new(me.Position)
        info.Text = string.format("Ponto: %d, %d, %d", me.Position.X, me.Position.Y, me.Position.Z)
    end)
    ls.MouseButton1Click:Connect(function()
        loopOn = not loopOn
        TweenService:Create(ls, TweenInfo.new(0.15), {BackgroundColor3 = loopOn and C.on or C.off}):Play()
        TweenService:Create(lk, TweenInfo.new(0.15), {Position = loopOn and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}):Play()
    end)
    tpB.MouseButton1Click:Connect(function()
        atualizarPegos()
        local n = mandar()
        info.Text = ponto and ("TP: " .. n .. " bicho(s)") or "Salva um ponto antes"
    end)
    local conn = RunS.Heartbeat:Connect(function()
        if not (loopOn and ponto) then return end
        atualizarPegos()
        mandar()
    end)
    task.spawn(function()
        while gui.Parent do
            local n = atualizarPegos()
            if loopOn then
                info.Text = ponto and ("Loop: " .. n .. " bicho(s) teu(s)") or "Salva um ponto antes"
            end
            local t = {}
            for r in pairs(pegos) do t[#t + 1] = r.Parent and r.Parent.Name or "?" end
            table.sort(t)
            nomes.Text = #t > 0 and table.concat(t, "\n") or "Nenhum bicho teu agora"
            nomes.TextColor3 = #t > 0 and Color3.fromRGB(70, 200, 110) or C.dim
            task.wait(0.5)
        end
    end)
    gui.Destroying:Connect(function() conn:Disconnect() end)
    minBtn.MouseButton1Click:Connect(function() pn.Visible = not minimized end)
end
-- ===== Prompts nos botoes (sempre ativo): porta (ButtonDoor) e elevador ganham ProximityPrompt
-- que funciona atras da parede e chama o ClickDetector original.
do
    local NOMES_ELEV = {Button = "Chamar", DButton = "Descer", UButton = "Subir"}
    local function criarPrompt(cd)
        local part = cd.Parent
        if not (part and part:IsA("BasePart") and part.Parent) or part:FindFirstChild("HubPrompt") then return end
        local grupo = part.Parent.Name
        local acao, obj
        if grupo == "ButtonDoor" then acao, obj = "Abrir / Fechar", "Porta"
        elseif grupo == "Elevador" then acao, obj = NOMES_ELEV[part.Name] or part.Name, "Elevador"
        else return end
        local pp = Instance.new("ProximityPrompt")
        pp.Name = "HubPrompt"
        pp.ActionText = acao
        pp.ObjectText = obj
        pp.HoldDuration = 0
        pp.MaxActivationDistance = 20
        pp.RequiresLineOfSight = false
        pp.Parent = part
        pp.Triggered:Connect(function() fireclickdetector(cd) end)
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ClickDetector") then criarPrompt(d) end
    end
    local c = workspace.DescendantAdded:Connect(function(d)
        if d:IsA("ClickDetector") then task.defer(criarPrompt, d) end
    end)
    gui.Destroying:Connect(function() c:Disconnect() end)
end

-- ===== Tela Limpa (so enquanto controla um bicho): tira o ruido/vinheta "RUN" e os efeitos de susto
do
    local EFEITOS = {scary = true, MonsterContrast = true, AmbientBlur = true, Blur = true}
    local desligados = {}
    local function desliga(o, prop)
        if o[prop] then o[prop] = false desligados[o] = prop end
    end
    task.spawn(function()
        while gui.Parent do
            if _G.MacacosCtrlAtivo then
                local pg = plr:FindFirstChild("PlayerGui")
                local r = pg and pg:FindFirstChild("ruido dos monstros aurudos")
                if r and r:IsA("ScreenGui") then desliga(r, "Enabled") end
                for _, e in ipairs(game:GetService("Lighting"):GetChildren()) do
                    if EFEITOS[e.Name] and e:IsA("PostEffect") then desliga(e, "Enabled") end
                end
                for _, e in ipairs(workspace.CurrentCamera:GetChildren()) do
                    if e:IsA("BlurEffect") then desliga(e, "Enabled") end
                end
            elseif next(desligados) then
                for o, prop in pairs(desligados) do if o.Parent then o[prop] = true end end
                desligados = {}
            end
            task.wait(0.2)
        end
    end)
end

-- ===== Monstro no lobby: enquanto controla, apaga o TouchInterest das pecas que teleportam monstro
-- (MonsterTeleport.AntiMonstro = zona do lobby, TeleportParts e Anti teto). Fisica do bicho e tua -> toque nunca chega no server.
task.spawn(function()
    local function pecas()
        local out = {}
        local mt = workspace:FindFirstChild("MonsterTeleport")
        if mt and mt:FindFirstChild("AntiMonstro") then out[#out + 1] = mt.AntiMonstro end
        for _, f in ipairs(workspace:GetChildren()) do
            if f.Name == "TeleportParts" or f.Name:find("^Anti teto") then
                for _, x in ipairs(f:GetChildren()) do if x:IsA("BasePart") then out[#out + 1] = x end end
            end
        end
        return out
    end
    while gui.Parent do
        if _G.MacacosCtrlAtivo then
            for _, pt in ipairs(pecas()) do
                local t = pt:FindFirstChildOfClass("TouchTransmitter")
                if t then t:Destroy() end
            end
        end
        task.wait(0.5)
    end
end)

-- ===== ESP Monsters: chams vermelho + nome + distancia =====
local espMOn = false
local espM = {}
local function tirarEspM(r) local t = espM[r] if t then t.hl:Destroy() t.bb:Destroy() espM[r] = nil end end
linhaToggle("ESP Monsters", function(v)
    espMOn = v
    if not v then for r in pairs(espM) do tirarEspM(r) end end
end)
task.spawn(function()
    while gui.Parent do
        if espMOn then
            local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local vivos = {}
            for _, r in ipairs(bots) do
                local m = r.Parent
                if m and not r.Anchored then -- Shoper/manequim sao ancorados
                    vivos[r] = true
                    local t = espM[r]
                    if not t then
                        local hl = Instance.new("Highlight")
                        hl.Adornee = m
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillColor = Color3.fromRGB(230, 70, 70)
                        hl.FillTransparency = 0.5
                        hl.OutlineColor = Color3.new(1, 1, 1)
                        hl.Parent = gui
                        local bb = Instance.new("BillboardGui")
                        bb.Adornee = r
                        bb.Size = UDim2.fromOffset(200, 30)
                        bb.StudsOffset = Vector3.new(0, 4, 0)
                        bb.AlwaysOnTop = true
                        bb.Parent = gui
                        local tx = Instance.new("TextLabel")
                        tx.Size = UDim2.fromScale(1, 1)
                        tx.BackgroundTransparency = 1
                        tx.Font = Enum.Font.GothamBold
                        tx.TextSize = 13
                        tx.TextColor3 = Color3.fromRGB(255, 120, 120)
                        tx.TextStrokeTransparency = 0.4
                        tx.RichText = true
                        tx.AutoLocalize = false
                        tx.Parent = bb
                        t = {hl = hl, bb = bb, tx = tx}
                        espM[r] = t
                    end
                    local d = me and math.floor((me.Position - r.Position).Magnitude) or 0
                    t.tx.Text = m.Name .. ' <font color="#b4b7c0" size="11">' .. d .. "m</font>"
                end
            end
            for r in pairs(espM) do if not vivos[r] then tirarEspM(r) end end
        end
        task.wait(0.2)
    end
    for r in pairs(espM) do tirarEspM(r) end
end)
-- ===== ESP Players: chams verde + nome + distancia (aguenta streaming: qualquer parte carregada)
local espPOn = false
local espP = {}
local function tirarEspP(p) local t = espP[p] if t then t.hl:Destroy() t.bb:Destroy() espP[p] = nil end end
linhaToggle("ESP Players", function(v)
    espPOn = v
    if not v then for p in pairs(espP) do tirarEspP(p) end end
end)
task.spawn(function()
    local VERDE = Color3.fromRGB(70, 200, 110)
    while gui.Parent do
        if espPOn then
            local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local vivos = {}
            for _, p in ipairs(Players:GetPlayers()) do
                local ch = p ~= plr and p.Character
                local parte = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head") or ch:FindFirstChildWhichIsA("BasePart"))
                if parte then
                    vivos[p] = true
                    local t = espP[p]
                    if t and t.ch ~= ch then tirarEspP(p) t = nil end
                    if not t then
                        local hl = Instance.new("Highlight")
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillColor = VERDE
                        hl.FillTransparency = 0.5
                        hl.OutlineColor = Color3.new(1, 1, 1)
                        hl.Parent = gui
                        local bb = Instance.new("BillboardGui")
                        bb.Size = UDim2.fromOffset(200, 30)
                        bb.StudsOffset = Vector3.new(0, 3, 0)
                        bb.AlwaysOnTop = true
                        bb.Parent = gui
                        local tx = Instance.new("TextLabel")
                        tx.Size = UDim2.fromScale(1, 1)
                        tx.BackgroundTransparency = 1
                        tx.Font = Enum.Font.GothamBold
                        tx.TextSize = 13
                        tx.TextColor3 = VERDE
                        tx.TextStrokeTransparency = 0.4
                        tx.RichText = true
                        tx.AutoLocalize = false
                        tx.Parent = bb
                        t = {hl = hl, bb = bb, tx = tx, ch = ch}
                        espP[p] = t
                    end
                    t.hl.Adornee = ch
                    t.bb.Adornee = ch:FindFirstChild("Head") or parte
                    local d = me and math.floor((me.Position - parte.Position).Magnitude) or 0
                    t.tx.Text = p.DisplayName .. ' <font color="#b4b7c0" size="11">' .. d .. "m</font>"
                end
            end
            for p in pairs(espP) do if not vivos[p] then tirarEspP(p) end end
        end
        task.wait(0.2)
    end
    for p in pairs(espP) do tirarEspP(p) end
end)
sellBtn.Parent = nil sellBtn.Parent = body
status.Parent = nil status.Parent = body

-- ===== Save Config (Macacos) =====
do
    local Http = game:GetService("HttpService")
    local ARQ = "MacacosConfig.json"
    local cfg = {}
    pcall(function() if isfile(ARQ) then cfg = Http:JSONDecode(readfile(ARQ)) end end)
    local estado = {}
    task.defer(function()
        for _, r in ipairs(body:GetChildren()) do
            local lbl = r:IsA("Frame") and r:FindFirstChildOfClass("TextLabel")
            local btn = r:IsA("Frame") and r:FindFirstChildOfClass("TextButton")
            if lbl and btn then
                local nome = lbl.Text
                estado[nome] = false
                btn.MouseButton1Click:Connect(function()
                    estado[nome] = not estado[nome]
                    pcall(function() writefile(ARQ, Http:JSONEncode(estado)) end)
                end)
                if cfg[nome] then firesignal(btn.MouseButton1Click) end
            end
        end
    end)
end

elseif game.PlaceId == BTM then
-- BTM: ESP por role + lista de players com TP + Silent Steps + Remove Musics + save config
if _G.BtmUI then pcall(function() _G.BtmUI:Destroy() end) end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local plr = Players.LocalPlayer

local C = {
    bg = Color3.fromRGB(22, 23, 27),
    top = Color3.fromRGB(28, 29, 34),
    row = Color3.fromRGB(32, 33, 39),
    sel = Color3.fromRGB(44, 46, 54),
    line = Color3.fromRGB(46, 48, 56),
    txt = Color3.fromRGB(230, 231, 235),
    dim = Color3.fromRGB(140, 143, 152),
    on = Color3.fromRGB(64, 170, 110),
    off = Color3.fromRGB(70, 72, 82),
    tp = Color3.fromRGB(70, 130, 220),
}
local ROLE = {
    Monstro = Color3.fromRGB(230, 70, 70),
    Sobrevivente = Color3.fromRGB(70, 200, 110),
    Outro = Color3.fromRGB(80, 150, 240),
}
local W, H = 260, 572

-- ===== role =====
local function roleDe(p)
    local mons = workspace:FindFirstChild("Monsters")
    local ch = p.Character
    if (p.Team and p.Team.Name == "Monsters") or (mons and (mons:FindFirstChild(p.Name) or (ch and ch:IsDescendantOf(mons)))) then
        return "Monstro"
    end
    if p.Team and p.Team.Name == "Apes" then return "Sobrevivente" end
    return "Outro"
end
local function charDe(p)
    local mons = workspace:FindFirstChild("Monsters")
    return (mons and mons:FindFirstChild(p.Name)) or p.Character
end
local function parteDe(ch)
    return ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head") or ch.PrimaryPart or ch:FindFirstChildWhichIsA("BasePart"))
end

-- ===== UI base =====
local function corner(o, r) local u = Instance.new("UICorner") u.CornerRadius = UDim.new(0, r or 4) u.Parent = o end
local function label(parent, text, size, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamMedium
    l.Text = text
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.AutoLocalize = false
    l.Parent = parent
    return l
end

local gui = Instance.new("ScreenGui")
gui.Name = "BtmUI"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
_G.BtmUI = gui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(W, H)
main.Position = UDim2.new(0, 24, 0.5, -H / 2)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
corner(main, 4)
local st = Instance.new("UIStroke") st.Color = C.line st.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 32)
top.BackgroundColor3 = C.top
top.BorderSizePixel = 0
top.Parent = main
corner(top, 4)
local fix = Instance.new("Frame") fix.Size = UDim2.new(1, 0, 0, 4) fix.Position = UDim2.new(0, 0, 1, -4)
fix.BackgroundColor3 = C.top fix.BorderSizePixel = 0 fix.Parent = top
local title = label(top, "BTM", 13, C.txt)
title.Size = UDim2.new(1, -40, 1, 0) title.Position = UDim2.fromOffset(12, 0)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(24, 24)
minBtn.Position = UDim2.new(1, -28, 0, 4)
minBtn.BackgroundColor3 = C.row
minBtn.Text = "–"
minBtn.TextColor3 = C.dim
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.AutoLocalize = false
minBtn.AutoButtonColor = false
minBtn.Parent = top
corner(minBtn, 3)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -16, 1, -40)
body.Position = UDim2.fromOffset(8, 36)
body.BackgroundTransparency = 1
body.Parent = main
local lay = Instance.new("UIListLayout") lay.Padding = UDim.new(0, 6) lay.SortOrder = Enum.SortOrder.LayoutOrder lay.Parent = body

do -- drag
    local dragging, start, startPos
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, start, startPos = true, i.Position, main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - start
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    minBtn.Text = minimized and "+" or "–"
    TweenService:Create(main, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
        Size = minimized and UDim2.fromOffset(W, 32) or UDim2.fromOffset(W, H)
    }):Play()
end)

local ordem = 0
local function novaLinha(nome, onChange)
    ordem += 1
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 36)
    r.BackgroundColor3 = C.row
    r.BorderSizePixel = 0
    r.LayoutOrder = ordem
    r.Parent = body
    corner(r, 3)
    local l = label(r, nome, 13, C.txt) l.Size = UDim2.new(1, -60, 1, 0) l.Position = UDim2.fromOffset(10, 0)
    local s = Instance.new("TextButton")
    s.Size = UDim2.fromOffset(38, 20)
    s.Position = UDim2.new(1, -48, 0.5, -10)
    s.BackgroundColor3 = C.off
    s.Text = ""
    s.AutoButtonColor = false
    s.Parent = r
    corner(s, 10)
    local k = Instance.new("Frame")
    k.Size = UDim2.fromOffset(16, 16)
    k.Position = UDim2.fromOffset(2, 2)
    k.BackgroundColor3 = C.txt
    k.BorderSizePixel = 0
    k.Parent = s
    corner(k, 8)
    local v = false
    s.MouseButton1Click:Connect(function()
        v = not v
        TweenService:Create(s, TweenInfo.new(0.15), {BackgroundColor3 = v and C.on or C.off}):Play()
        TweenService:Create(k, TweenInfo.new(0.15), {Position = v and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}):Play()
        onChange(v)
    end)
end

-- ===== ESP por role =====
local espOn = false
local tags = {} -- player -> {hl, bb, txt, ch}
local function limpar(p) local t = tags[p] if t then t.hl:Destroy() t.bb:Destroy() tags[p] = nil end end
local function limparTudo() for p in pairs(tags) do limpar(p) end end
novaLinha("ESP", function(v) espOn = v if not v then limparTudo() end end)

local function tipoMonstro(ch)
    local j = ch and ch:FindFirstChild("Jumpscare")
    local f = j and j:FindFirstChildWhichIsA("Model")
    return f and (f.Name:gsub("Jumpscare$", "")) or nil
end

task.spawn(function()
    while gui.Parent do
        if espOn then
            local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            local vivos = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= plr then
                    local ch = charDe(p)
                    local parte = parteDe(ch)
                    if ch and parte then
                        vivos[p] = true
                        local t = tags[p]
                        if t and t.ch ~= ch then limpar(p) t = nil end
                        if not t then
                            local hl = Instance.new("Highlight")
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            hl.FillTransparency = 0.5
                            hl.OutlineColor = Color3.new(1, 1, 1)
                            hl.Parent = gui
                            local bb = Instance.new("BillboardGui")
                            bb.Size = UDim2.fromOffset(200, 30)
                            bb.StudsOffset = Vector3.new(0, 3, 0)
                            bb.AlwaysOnTop = true
                            bb.Parent = gui
                            local txt = Instance.new("TextLabel")
                            txt.Size = UDim2.fromScale(1, 1)
                            txt.BackgroundTransparency = 1
                            txt.Font = Enum.Font.GothamBold
                            txt.TextSize = 13
                            txt.TextStrokeTransparency = 0.4
                            txt.RichText = true
                            txt.AutoLocalize = false
                            txt.Parent = bb
                            t = {hl = hl, bb = bb, txt = txt, ch = ch}
                            tags[p] = t
                        end
                        local role = roleDe(p)
                        local cor = ROLE[role]
                        t.hl.Adornee = ch
                        t.hl.FillColor = cor
                        t.bb.Adornee = ch:FindFirstChild("Head") or parte
                        t.txt.TextColor3 = cor
                        local nome = p.DisplayName
                        if role == "Monstro" then
                            local tm = tipoMonstro(ch)
                            if tm then nome = tm .. " · " .. nome end
                        end
                        local dist = me and math.floor((me.Position - parte.Position).Magnitude) or 0
                        t.txt.Text = nome .. ' <font color="#b4b7c0" size="11">' .. dist .. "m</font>"
                    end
                end
            end
            for p in pairs(tags) do if not vivos[p] then limpar(p) end end
        end
        task.wait(0.2)
    end
    limparTudo()
end)

-- ===== Silent Steps (hook UpdateWalkspeed do FootSteps) =====
_G.BtmSilent = false
local SILENT_SPEED = 8
if not _G.BtmHooked then
    _G.BtmHooked = true
    local remote = game:GetService("ReplicatedStorage"):WaitForChild("UpdateWalkspeed")
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if _G.BtmSilent and self == remote and getnamecallmethod() == "FireServer" and not checkcaller() then
            local args = {...}
            if type(args[1]) == "number" then args[1] = math.min(args[1], SILENT_SPEED) end
            return old(self, table.unpack(args))
        end
        return old(self, ...)
    end))
end
novaLinha("Silent Steps", function(v) _G.BtmSilent = v end)

-- ===== Visao Limpa (monstro): NaoChorax/NaoChorax2/NaoChoraxkus/DusAura checam um marcador do server
-- (Embacamento, EmbacamentoDus, Embacamento3, BloodEyes) via FindFirstChild toda frame e poem blur/olho.
-- Hook: pra esses nomes, FindFirstChild vindo de script do jogo devolve nil -> o proprio script tira o efeito.
_G.BtmVisao = false
if not _G.BtmVisaoHook then
    _G.BtmVisaoHook = true
    local MARCAS = {["Embaçamento"] = true, ["EmbaçamentoDus"] = true, ["Embaçamento3"] = true, ["BloodEyes"] = true}
    local oldNc
    oldNc = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        if _G.BtmVisao and not checkcaller() then
            local m = getnamecallmethod()
            if (m == "FindFirstChild" or m == "WaitForChild") and MARCAS[(...)] then return nil end
        end
        return oldNc(self, ...)
    end))
end
novaLinha("Visao Limpa", function(v) _G.BtmVisao = v end)

-- ===== Kill Aura (quando TU e monstro): o KillOnTouch fica no HRP do char do monstro e o toque
-- e reportado pelo client do monstro. firetouchinterest manda esse toque pro server sem encostar.
local auraOn, AURA_DIST = false, 30
novaLinha("Kill Aura", function(v) auraOn = v end)
task.spawn(function()
    while gui.Parent do
        if auraOn then
            local mons = workspace:FindFirstChild("Monsters")
            local eu = mons and mons:FindFirstChild(plr.Name)
            local meuRoot = eu and eu:FindFirstChild("HumanoidRootPart")
            if meuRoot and meuRoot:FindFirstChild("KillOnTouch") then
                for _, p in ipairs(Players:GetPlayers()) do
                    local ch = p.Character
                    local h = ch and ch:FindFirstChildOfClass("Humanoid")
                    local r = ch and ch:FindFirstChild("HumanoidRootPart")
                    if p ~= plr and p.Team and p.Team.Name == "Apes" and r and h and h.Health > 0
                        and (r.Position - meuRoot.Position).Magnitude <= AURA_DIST then
                        firetouchinterest(meuRoot, r, 0)
                        task.wait()
                        firetouchinterest(meuRoot, r, 1)
                    end
                end
            end
        end
        task.wait(0.15)
    end
end)

-- ===== Speed (hook na escrita de WalkSpeed do LocalScript Speed do char) =====
-- jogo: WalkSpeed = v2*25 + 15, v2 enche em 1s (dt/1). Aqui: enche em ACCEL s e soma o boost.
_G.HubBoost = 0
_G.HubAccel = 1
if not _G.HubSpeedHook then
    _G.HubSpeedHook = true
    local oldNi
    oldNi = hookmetamethod(game, "__newindex", newcclosure(function(self, k, v)
        if k == "WalkSpeed" and type(v) == "number" and not checkcaller() and typeof(self) == "Instance"
            and self.ClassName == "Humanoid" and self.Parent == game.Players.LocalPlayer.Character then
            local v2 = math.clamp((v - 15) / 25, 0, 1)
            if v2 > 0 then v2 = math.min(1, v2 / _G.HubAccel) end
            return oldNi(self, k, v2 * 25 + 15 + _G.HubBoost)
        end
        return oldNi(self, k, v)
    end))
end
_G.BtmBoost = 0 -- desliga o hook antigo, se tiver
novaLinha("Speed Boost", function(v) _G.HubBoost = v and 3 or 0 _G.HubAccel = v and 0.5 or 1 end)
_G.HubSpeedOn = false
novaLinha("Velocimetro", function(v) _G.HubSpeedOn = v end)

-- ===== Remove Musics =====
local musOn = false
local volOrig = {}
local function ehMusica(snd)
    if not snd:IsA("Sound") then return false end
    local ch = snd:FindFirstAncestorOfClass("Model")
    if ch and ch:FindFirstChildOfClass("Humanoid") then return false end
    return snd.TimeLength >= 30 or snd.Name:lower():find("music") ~= nil or snd.Name == "LastApe"
end
local function restaurarMus()
    for snd, v in pairs(volOrig) do if snd.Parent then snd.Volume = v end volOrig[snd] = nil end
end
novaLinha("Remove Musics", function(v) musOn = v if not v then restaurarMus() end end)
task.spawn(function()
    local locais = {workspace, game:GetService("SoundService"), plr:WaitForChild("PlayerGui"), workspace.CurrentCamera}
    while gui.Parent do
        if musOn then
            for _, raiz in ipairs(locais) do
                for _, snd in ipairs(raiz:GetDescendants()) do
                    if ehMusica(snd) then
                        if volOrig[snd] == nil then volOrig[snd] = snd.Volume end
                        snd.Volume = 0
                    end
                end
            end
        end
        task.wait(0.5)
    end
    restaurarMus()
end)

-- ===== Lista de players + TP =====
ordem += 1
local listBox = Instance.new("ScrollingFrame")
listBox.Size = UDim2.new(1, 0, 0, 170)
listBox.BackgroundColor3 = C.row
listBox.BorderSizePixel = 0
listBox.ScrollBarThickness = 3
listBox.ScrollBarImageColor3 = C.line
listBox.CanvasSize = UDim2.new()
listBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
listBox.LayoutOrder = ordem
listBox.Parent = body
corner(listBox, 3)
local llay = Instance.new("UIListLayout") llay.Padding = UDim.new(0, 2) llay.SortOrder = Enum.SortOrder.LayoutOrder llay.Parent = listBox
local lpad = Instance.new("UIPadding") lpad.PaddingTop = UDim.new(0, 4) lpad.PaddingLeft = UDim.new(0, 4) lpad.PaddingRight = UDim.new(0, 6) lpad.Parent = listBox

ordem += 1
local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.new(1, 0, 0, 36)
tpBtn.BackgroundColor3 = C.tp
tpBtn.Text = "TP"
tpBtn.TextColor3 = Color3.new(1, 1, 1)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 13
tpBtn.AutoLocalize = false
tpBtn.LayoutOrder = ordem
tpBtn.Parent = body
corner(tpBtn, 3)

local selecionado = nil
local linhas = {} -- player -> button
local PRIO = {Monstro = 1, Sobrevivente = 2, Outro = 3}

local function atualizarLista()
    local presentes = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= plr then
            presentes[p] = true
            local b = linhas[p]
            if not b then
                b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 22)
                b.BackgroundColor3 = C.row
                b.BorderSizePixel = 0
                b.AutoButtonColor = false
                b.Font = Enum.Font.GothamMedium
                b.TextSize = 12
                b.TextXAlignment = Enum.TextXAlignment.Left
                b.TextTruncate = Enum.TextTruncate.AtEnd
                b.AutoLocalize = false
                b.Parent = listBox
                corner(b, 2)
                local pd = Instance.new("UIPadding") pd.PaddingLeft = UDim.new(0, 8) pd.Parent = b
                b.MouseButton1Click:Connect(function() selecionado = p atualizarLista() end)
                linhas[p] = b
            end
            local role = roleDe(p)
            b.Text = p.DisplayName .. (p.DisplayName ~= p.Name and ("  @" .. p.Name) or "")
            b.TextColor3 = ROLE[role]
            b.BackgroundColor3 = (selecionado == p) and C.sel or C.row
            b.LayoutOrder = PRIO[role] * 1000 + (string.byte(p.Name:lower()) or 0)
        end
    end
    for p, b in pairs(linhas) do
        if not presentes[p] then b:Destroy() linhas[p] = nil if selecionado == p then selecionado = nil end end
    end
end
Players.PlayerRemoving:Connect(function() task.defer(atualizarLista) end)
task.spawn(function() while gui.Parent do atualizarLista() task.wait(1) end end)

tpBtn.MouseButton1Click:Connect(function()
    local p = selecionado
    local me = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if not (p and me) then return end
    local ch = charDe(p)
    local parte = parteDe(ch)
    if not parte and ch then
        -- streaming: pede pro server carregar em volta do ultimo pivot conhecido
        pcall(function() plr:RequestStreamAroundAsync(ch:GetPivot().Position, 3) end)
        parte = parteDe(ch)
    end
    if parte then me.CFrame = parte.CFrame * CFrame.new(0, 0, 3) end
end)

-- ===== Save Config =====
local CFG_FILE = "BtmConfig.json"
local cfg = {}
pcall(function() if isfile(CFG_FILE) then cfg = HttpService:JSONDecode(readfile(CFG_FILE)) end end)
local estado = {}
local function salvar() pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(estado)) end) end
task.defer(function()
    for _, r in ipairs(body:GetChildren()) do
        local lbl = r:IsA("Frame") and r:FindFirstChildOfClass("TextLabel")
        local btn = r:IsA("Frame") and r:FindFirstChildOfClass("TextButton")
        if lbl and btn then
            local nome = lbl.Text
            estado[nome] = false
            btn.MouseButton1Click:Connect(function() estado[nome] = not estado[nome] salvar() end)
            if cfg[nome] then firesignal(btn.MouseButton1Click) end
        end
    end
end)

end

-- ================= Velocimetro (todos os places) =================
do
    if _G.HubSpeedUI then pcall(function() _G.HubSpeedUI:Destroy() end) end
    _G.HubSpeedOn = _G.HubSpeedOn or false
    local plr = game.Players.LocalPlayer
    local RS = game:GetService("RunService")
    local g = Instance.new("ScreenGui")
    g.Name = "HubSpeed"
    g.ResetOnSpawn = false
    g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    _G.HubSpeedUI = g
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(150, 46)
    f.Position = UDim2.new(0.5, -75, 0, 70)
    f.BackgroundColor3 = Color3.fromRGB(22, 23, 27)
    f.BorderSizePixel = 0
    f.Parent = g
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
    Instance.new("UIStroke", f).Color = Color3.fromRGB(46, 48, 56)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, -14)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 18
    t.TextColor3 = Color3.fromRGB(230, 231, 235)
    t.AutoLocalize = false
    t.Parent = f
    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, 0, 0, 14)
    sub.Position = UDim2.new(0, 0, 1, -16)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.GothamMedium
    sub.TextSize = 11
    sub.TextColor3 = Color3.fromRGB(140, 143, 152)
    sub.AutoLocalize = false
    sub.Parent = f
    local c
    c = RS.RenderStepped:Connect(function()
        if not g.Parent then c:Disconnect() return end
        g.Enabled = _G.HubSpeedOn == true
        if not g.Enabled then return end
        local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        local h = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
        local v = r and Vector3.new(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z).Magnitude or 0
        t.Text = string.format("%.1f studs/s", v)
        sub.Text = "WalkSpeed " .. (h and tostring(math.floor(h.WalkSpeed * 10) / 10) or "?")
    end)
end

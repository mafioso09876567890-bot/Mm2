-- Keller MM2 azul v2: tenta preservar a posição e as funções do painel original.
local Players = game:GetService('Players')
local TweenService = game:GetService('TweenService')
local player = Players.LocalPlayer
local original = 'https://raw.githubusercontent.com/mafioso09876567890-bot/Mm2/main/Murder-Mystery-2.lua'
local picture = 'https://raw.githubusercontent.com/mafioso09876567890-bot/Mm2/main/keller-imagem.txt'
local imageAsset
pcall(function()
    if type(writefile) ~= 'function' or type(getcustomasset) ~= 'function' then return end
    local encoded = game:HttpGet(picture)
    local alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
    local bytes, buffer, bits = {}, 0, 0
    for i = 1, #encoded do
        local c = encoded:sub(i,i)
        if c == '=' then break end
        local n = alphabet:find(c, 1, true)
        if n then
            buffer = buffer * 64 + n - 1
            bits = bits + 6
            if bits >= 8 then
                bits = bits - 8
                local value = math.floor(buffer / 2^bits)
                bytes[#bytes+1] = string.char(value)
                buffer = buffer % 2^bits
            end
        end
    end
    writefile('keller_mm2_imagem.jpg', table.concat(bytes))
    imageAsset = getcustomasset('keller_mm2_imagem.jpg')
end)
local roots, seenRoots = {}, {}
local function addRoot(root)
    if root and not seenRoots[root] then seenRoots[root] = true; roots[#roots+1] = root end
end
pcall(function() if type(gethui) == 'function' then addRoot(gethui()) end end)
pcall(function() addRoot(game:GetService('CoreGui')) end)
pcall(function() addRoot(player:WaitForChild('PlayerGui',5)) end)
local existing, connections = {}, {}
for _, root in ipairs(roots) do
    pcall(function() for _, child in ipairs(root:GetChildren()) do existing[child] = true end end)
end
local screens = setmetatable({}, {__mode='k'})
local function tint(obj)
    pcall(function()
        -- Não altera tamanho, posição, transparência, imagens nem ordem dos botões.
        if obj:IsA('Frame') or obj:IsA('TextButton') or obj:IsA('TextBox') then
            local c = obj.BackgroundColor3
            if obj.BackgroundTransparency < 1 and math.max(c.R,c.G,c.B) < 0.35 then
                obj.BackgroundColor3 = Color3.fromRGB(5,30,58)
            end
        elseif obj:IsA('UIStroke') then
            obj.Color = Color3.fromRGB(0,174,255)
        end
    end)
end
local function attach(screen)
    if screens[screen] or not screen:IsA('ScreenGui') then return end
    screens[screen] = true
    pcall(function()
        for _, obj in ipairs(screen:GetDescendants()) do tint(obj) end
        local con = screen.DescendantAdded:Connect(function(obj) task.defer(tint,obj) end)
        task.delay(15, function() con:Disconnect() end)
    end)
end
for _, root in ipairs(roots) do
    pcall(function()
        connections[#connections+1] = root.ChildAdded:Connect(function(child)
            if not existing[child] then task.defer(attach,child) end
        end)
    end)
end
local ok, err = pcall(function() loadstring(game:HttpGet(original))() end)
for _, root in ipairs(roots) do
    pcall(function() for _, child in ipairs(root:GetChildren()) do if not existing[child] then attach(child) end end end)
end
task.delay(15,function() for _,con in ipairs(connections) do con:Disconnect() end end)
if not ok then warn('Keller MM2: não foi possível abrir o painel original: '..tostring(err)) end
-- Imagem pequena separada, arrastável e sem bloquear o interior do painel.
if imageAsset then
    pcall(function()
        local target = player:WaitForChild('PlayerGui',5)
        if not target then return end
        local old = target:FindFirstChild('KellerImagemAzul')
        if old then old:Destroy() end
        local gui = Instance.new('ScreenGui')
        gui.Name = 'KellerImagemAzul'
        gui.ResetOnSpawn = false
        gui.Parent = target
        local art = Instance.new('ImageLabel')
        art.Name = 'ImagemMovel'
        art.Size = UDim2.fromOffset(48,48)
        art.Position = UDim2.new(0,8,1,-145)
        art.Image = imageAsset
        art.ImageTransparency = 0.12
        art.BackgroundColor3 = Color3.fromRGB(4,31,63)
        art.BackgroundTransparency = 0.2
        art.ScaleType = Enum.ScaleType.Crop
        art.Active = true
        art.Draggable = true
        art.Parent = gui
        local corner = Instance.new('UICorner'); corner.CornerRadius = UDim.new(0,10); corner.Parent = art
        local stroke = Instance.new('UIStroke'); stroke.Color = Color3.fromRGB(0,200,255); stroke.Thickness = 2; stroke.Parent = art
        TweenService:Create(stroke,TweenInfo.new(1.4,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Color=Color3.fromRGB(38,92,255)}):Play()
    end)
end

-- Keller MM2 azul sem imagem: tenta preservar a posição e as funções do painel original.
local Players = game:GetService('Players')
local player = Players.LocalPlayer
local original = 'https://raw.githubusercontent.com/mafioso09876567890-bot/Mm2/main/Murder-Mystery-2.lua'
-- Remove somente a imagem avulsa da versão anterior, se ainda estiver aberta.
pcall(function()
    local gui = player:WaitForChild('PlayerGui', 5)
    local old = gui and gui:FindFirstChild('KellerImagemAzul')
    if old then old:Destroy() end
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

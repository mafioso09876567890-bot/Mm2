-- Tema experimental para a cópia do MM2. O código original permanece separado.
local TweenService = game:GetService('TweenService')
local Players = game:GetService('Players')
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
pcall(function() addRoot(player:WaitForChild('PlayerGui', 5)) end)
local previous = {}
for _, root in ipairs(roots) do
    pcall(function() for _, child in ipairs(root:GetChildren()) do previous[child] = true end end)
end

local treated = setmetatable({}, {__mode = 'k'})
local screens = setmetatable({}, {__mode = 'k'})
local function tint(obj)
    if treated[obj] then return end
    treated[obj] = true
    pcall(function()
        if obj:IsA('GuiObject') and not obj:IsA('ImageLabel') and not obj:IsA('ImageButton') then
            if obj.BackgroundTransparency < 1 then
                obj.BackgroundColor3 = Color3.fromRGB(5, 31, 65)
                obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, 0.22)
            end
        end
        if obj:IsA('TextLabel') or obj:IsA('TextButton') or obj:IsA('TextBox') then
            obj.TextColor3 = Color3.fromRGB(216, 247, 255)
        elseif obj:IsA('UIStroke') then
            obj.Color = Color3.fromRGB(0, 180, 255)
            obj.Transparency = 0.2
        end
    end)
end
local function attach(screen)
    if screens[screen] or not screen:IsA('ScreenGui') then return end
    screens[screen] = true
    pcall(function()
        for _, obj in ipairs(screen:GetDescendants()) do tint(obj) end
        screen.DescendantAdded:Connect(function(obj)
            if obj.Name ~= 'KellerBlueArt' and obj.Name ~= 'KellerBlueStroke' then task.defer(tint, obj) end
        end)
    end)
    task.spawn(function()
        local best, bestArea
        for attempt=1,40 do
            task.wait(0.25)
            pcall(function()
                for _, obj in ipairs(screen:GetDescendants()) do
                    if obj:IsA('Frame') and obj.Visible and obj.AbsoluteSize.X >= 180 and obj.AbsoluteSize.Y >= 120 then
                        local area = obj.AbsoluteSize.X * obj.AbsoluteSize.Y
                        if not bestArea or area > bestArea then best, bestArea = obj, area end
                    end
                end
            end)
            if best then break end
        end
        if not best then return end
        pcall(function()
            local stroke = Instance.new('UIStroke')
            stroke.Name = 'KellerBlueStroke'
            stroke.Color = Color3.fromRGB(0, 196, 255)
            stroke.Thickness = 2
            stroke.Parent = best
            task.spawn(function()
                while stroke.Parent do
                    local a = TweenService:Create(stroke, TweenInfo.new(1.5), {Color=Color3.fromRGB(29, 86, 255), Transparency=0.25})
                    a:Play(); a.Completed:Wait()
                    if not stroke.Parent then break end
                    local b = TweenService:Create(stroke, TweenInfo.new(1.5), {Color=Color3.fromRGB(0, 228, 255), Transparency=0})
                    b:Play(); b.Completed:Wait()
                end
            end)
            if imageAsset then
                local art = Instance.new('ImageLabel')
                art.Name = 'KellerBlueArt'
                art.BackgroundTransparency = 1
                art.Image = imageAsset
                art.ImageTransparency = 0.38
                art.ScaleType = Enum.ScaleType.Crop
                art.Size = UDim2.fromScale(1,1)
                art.Position = UDim2.fromScale(0,0)
                art.ZIndex = best.ZIndex
                art.Active = false
                art.Parent = best
            end
        end)
    end)
end
for _, root in ipairs(roots) do
    pcall(function() root.ChildAdded:Connect(function(child) if not previous[child] then task.defer(attach, child) end end) end)
end
local ok, err = pcall(function() loadstring(game:HttpGet(original))() end)
for _, root in ipairs(roots) do
    pcall(function() for _, child in ipairs(root:GetChildren()) do if not previous[child] then attach(child) end end end)
end
if not ok then warn('Keller MM2: não foi possível abrir o original: '..tostring(err)) end

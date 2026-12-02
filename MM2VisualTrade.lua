-- bladecute | Run as a LocalScript in StarterPlayerScripts.
-- Optional integration: the experience's successful-trade handler can set
-- LocalPlayer:SetAttribute("BladecuteLastTradedPlayer", partner.Name).
-- The manual name and selected mode survive GUI restarts on the same client.

local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Tweens = game:GetService("TweenService")
local Assets = game:GetService("AssetService")
local U, px, hex = UDim2.new, UDim2.fromOffset, Color3.fromHex
local C = {
    base = hex("17131F"), panel = hex("221C2D"), row = hex("2C2537"), line = hex("42364F"),
    ink = hex("FAF6FF"), sub = hex("CEBFD9"), muted = hex("9F90AD"), purple = hex("7546B7"),
    violet = hex("B993FF"), lilac = hex("E6D8FF"), green = hex("326B53"), red = hex("703649"),
    icon = hex("211C2B"), white = Color3.new(1,1,1),
}
local UI, Player, VisualInventory, VisualTrade, Settings, Animations = {}, {}, {}, {}, {}, {}
local thumbnails -- embedded at the end of the file
local JSON = game:GetService("HttpService") -- client-side JSON codec
local catalog = {}
local function item(name, category, family)
    table.insert(catalog, {name = name, key = name:gsub(" ", ""), category = category, family = family})
end
for _, name in ipairs({"Candy", "Heat", "Gemstone", "Fang"}) do item(name, "Knives", "Normal") end
for _, name in ipairs({"Sugar", "Luger", "Lightbringer", "Darkbringer"}) do item(name, "Guns", "Normal") end
for _, name in ipairs({"Fire Cat", "Fire Bat"}) do item(name, "Pets", "Normal") end
for _, name in ipairs({"Chroma Fang", "Chroma Gemstone"}) do item(name, "Knives", "Chroma") end
for _, name in ipairs({"Chroma Luger", "Chroma Lightbringer"}) do item(name, "Guns", "Chroma") end
for _, name in ipairs({"Chroma Fire Cat", "Chroma Fire Bat"}) do item(name, "Pets", "Chroma") end
item("Icebreaker", "Knives", "Ancient")
item("Harvester", "Guns", "Ancient")
item("Icepiercer", "Guns", "Ancient")

local weaponCatalog = {
    {"Travelers Gun", "Guns", "Normal"},
    {"Evergun", "Guns", "Normal"},
    {"Evergreen", "Knives", "Normal"},
    {"Constellation", "Guns", "Normal"},
    {"Turkey", "Knives", "Normal"},
    {"Raygun", "Guns", "Normal"},
    {"Alienbeam", "Knives", "Normal"},
    {"Vampires Gun", "Guns", "Normal"},
    {"Darkshot", "Guns", "Normal"},
    {"Darksword", "Knives", "Normal"},
    {"Blossom", "Guns", "Normal"},
    {"Sakura", "Knives", "Normal"},
    {"Bauble", "Guns", "Normal"},
    {"Snowcannon", "Guns", "Normal"},
    {"Sunrise", "Guns", "Normal"},
    {"Sunset", "Knives", "Normal"},
    {"Soul", "Guns", "Normal"},
    {"Spirit", "Knives", "Normal"},
    {"Rainbow Gun", "Guns", "Normal"},
    {"Flora", "Guns", "Normal"},
    {"Xenoknife", "Knives", "Normal"},
    {"Xenoshot", "Guns", "Normal"},
    {"Rainbow", "Knives", "Normal"},
    {"Bloom", "Knives", "Normal"},
    {"Heart Wand", "Knives", "Normal"},
    {"Blizzard", "Guns", "Normal"},
    {"Snowstorm", "Knives", "Normal"},
    {"Ocean", "Guns", "Normal"},
    {"Flowerwood Gun", "Guns", "Normal"},
    {"Waves", "Knives", "Normal"},
    {"Flowerwood Knife", "Knives", "Normal"},
    {"Bat", "Knives", "Normal"},
    {"Snow Dagger", "Knives", "Normal"},
    {"Treat", "Guns", "Normal"},
    {"Sweet", "Knives", "Normal"},
    {"WaterGun", "Guns", "Normal"},
    {"Borealis", "Guns", "Normal"},
    {"Icecream", "Knives", "Normal"},
    {"Australis", "Knives", "Normal"},
    {"Embersickle", "Knives", "Normal"},
    {"Mortal", "Knives", "Normal"},
    {"Immortal", "Guns", "Normal"},
    {"Pearlshine", "Guns", "Normal"},
    {"Pearl", "Knives", "Normal"},
    {"Heartblade", "Knives", "Normal"},
    {"Beachy", "Knives", "Normal"},
    {"Sands", "Guns", "Normal"},
    {"Ornament", "Knives", "Normal"},
    {"Red Luger", "Guns", "Normal"},
    {"Phantom", "Knives", "Normal"},
    {"Spectre", "Guns", "Normal"},
    {"Iceblaster", "Guns", "Normal"},
    {"Elderwood Revolver", "Guns", "Normal"},
    {"Candleflame", "Knives", "Normal"},
    {"Makeshift", "Guns", "Normal"},
    {"Elderwood Blade", "Knives", "Normal"},
    {"Green Luger", "Guns", "Normal"},
    {"Amerilaser", "Guns", "Normal"},
    {"Laser", "Guns", "Normal"},
    {"Hallowgun", "Guns", "Normal"},
    {"Icebeam", "Guns", "Normal"},
    {"Shark", "Guns", "Normal"},
    {"Night Blade", "Knives", "Normal"},
    {"Swirlygun", "Guns", "Normal"},
    {"Iceflake", "Knives", "Normal"},
    {"Battle Axe II", "Knives", "Normal"},
    {"Pixel", "Knives", "Normal"},
    {"Ginger Luger", "Guns", "Normal"},
    {"Plasmabeam", "Guns", "Normal"},
    {"Old Glory", "Knives", "Normal"},
    {"Blaster", "Guns", "Normal"},
    {"Slasher", "Knives", "Normal"},
    {"Plasmablade", "Knives", "Normal"},
    {"Minty", "Guns", "Normal"},
    {"Luger Cane", "Guns", "Normal"},
    {"Vampires Edge", "Knives", "Normal"},
    {"Jinglegun", "Guns", "Normal"},
    {"Cookiecane", "Knives", "Normal"},
    {"Gingermint", "Guns", "Normal"},
    {"Nebula", "Knives", "Normal"},
    {"Swirlyblade", "Knives", "Normal"},
    {"Virtual", "Knives", "Normal"},
    {"Death Shard", "Knives", "Normal"},
    {"BattleAxe", "Knives", "Normal"},
    {"Gingerblade", "Knives", "Normal"},
    {"Eternal Cane", "Knives", "Normal"},
    {"Chill", "Knives", "Normal"},
    {"Clockwork", "Knives", "Normal"},
    {"Spider", "Knives", "Normal"},
    {"Tides", "Knives", "Normal"},
    {"Xmas", "Knives", "Normal"},
    {"Frostsaber", "Knives", "Normal"},
    {"Bioblade", "Knives", "Normal"},
    {"Handsaw", "Knives", "Normal"},
    {"Hallows Edge", "Knives", "Normal"},
    {"Ice Shard", "Knives", "Normal"},
    {"Boneblade", "Knives", "Normal"},
    {"Pumpking", "Knives", "Normal"},
    {"Saw", "Knives", "Normal"},
    {"Ghost Blade", "Knives", "Normal"},
    {"Eternal III", "Knives", "Normal"},
    {"Eternal IV", "Knives", "Normal"},
    {"Eternal II", "Knives", "Normal"},
    {"Eternal", "Knives", "Normal"},
    {"Flames", "Knives", "Normal"},
    {"Winters Edge", "Knives", "Normal"},
    {"Ice Dragon", "Knives", "Normal"},
    {"Hallows Blade", "Knives", "Normal"},
    {"Frostbite", "Knives", "Normal"},
    {"Eggblade", "Knives", "Normal"},
    {"Snowflake", "Knives", "Normal"},
    {"Prismatic", "Knives", "Normal"},
    {"Peppermint", "Knives", "Normal"},
    {"Cookieblade", "Knives", "Normal"},
    {"Red Seer", "Knives", "Normal"},
    {"Blue Seer", "Knives", "Normal"},
    {"Purple Seer", "Knives", "Normal"},
    {"Seer", "Knives", "Normal"},
    {"Orange Seer", "Knives", "Normal"},
    {"Yellow Seer", "Knives", "Normal"},
    {"Chroma Travelers Gun", "Guns", "Chroma"},
    {"Chroma Evergun", "Guns", "Chroma"},
    {"Chroma Evergreen", "Knives", "Chroma"},
    {"Chroma Bauble", "Guns", "Chroma"},
    {"Chroma Constellation", "Guns", "Chroma"},
    {"Chroma Vampires Gun", "Guns", "Chroma"},
    {"Chroma Alienbeam", "Knives", "Chroma"},
    {"Chroma Raygun", "Guns", "Chroma"},
    {"Chroma Sunrise", "Guns", "Chroma"},
    {"Chroma Snowcannon", "Guns", "Chroma"},
    {"Chroma Emberscythe", "Knives", "Ancient"},
    {"Chroma Sunset", "Knives", "Chroma"},
    {"Chroma Blizzard", "Guns", "Chroma"},
    {"Chroma Emberbow", "Guns", "Ancient"},
    {"Chroma Snowstorm", "Knives", "Chroma"},
    {"Chroma Heart Wand", "Knives", "Chroma"},
    {"Chroma Snow Dagger", "Knives", "Chroma"},
    {"Chroma Ornament", "Knives", "Chroma"},
    {"Chroma Treat", "Guns", "Chroma"},
    {"Chroma Sweet", "Knives", "Chroma"},
    {"Chroma Embersickle", "Knives", "Chroma"},
    {"Chroma Icecream", "Knives", "Chroma"},
    {"Chroma Mortal", "Knives", "Chroma"},
    {"Chroma Immortal", "Guns", "Chroma"},
    {"Chroma Sands", "Guns", "Chroma"},
    {"Chroma Beachy", "Knives", "Chroma"},
    {"Chroma Darkbringer", "Guns", "Chroma"},
    {"Chroma Laser", "Guns", "Chroma"},
    {"Chroma Candleflame", "Knives", "Chroma"},
    {"Chroma DeathShard", "Knives", "Chroma"},
    {"Chroma Swirlygun", "Guns", "Chroma"},
    {"Chroma Elderwood Blade", "Knives", "Chroma"},
    {"Chroma Shark", "Guns", "Chroma"},
    {"Chroma Slasher", "Knives", "Chroma"},
    {"Chroma Heat", "Knives", "Chroma"},
    {"Chroma Cookiecane", "Knives", "Chroma"},
    {"Chroma Tides", "Knives", "Chroma"},
    {"Chroma Seer", "Knives", "Chroma"},
    {"Chroma Gingerblade", "Knives", "Chroma"},
    {"Chroma Saw", "Knives", "Chroma"},
    {"Chroma Boneblade", "Knives", "Chroma"},
    {"Chroma WaterGun", "Guns", "Chroma"},
}
for _, weapon in ipairs(weaponCatalog) do item(table.unpack(weapon)) end

-- Each side stages its own hypothetical stock from the visual collection.
local bag = {}
local trade = {active = false, phase = "edit", revision = 0, mine = {}, theirs = {}}
local function count(stock, key) return stock[key] or 0 end
local function setCount(stock, key, n) stock[key] = n > 0 and n or nil end

function VisualTrade.invalidate()
    trade.revision += 1
    trade.phase = "edit"
    trade.theirReady = false
end
function VisualTrade.reset()
    table.clear(trade.mine)
    table.clear(trade.theirs)
    trade.active = false
    VisualTrade.invalidate()
end
function VisualInventory.change(entry, delta)
    local key = entry.key
    local n = math.max(0, count(bag, key) + delta)
    setCount(bag, key, n)
    for _, offer in ipairs({trade.mine, trade.theirs}) do
        if count(offer, key) > n then
            setCount(offer, key, n)
            VisualTrade.invalidate()
        end
    end
end
function VisualInventory.spawn(family)
    local total = 0
    for _, entry in ipairs(catalog) do
        if entry.family ~= "Ancient" and (family == "All" or entry.family == family) then
            VisualInventory.change(entry, 2)
            total += 2
        end
    end
    return total
end
function VisualInventory.clear()
    table.clear(bag)
    table.clear(trade.mine)
    table.clear(trade.theirs)
    VisualTrade.invalidate()
end
function VisualTrade.change(offer, entry, delta)
    if not trade.active then return false end
    local n = count(offer, entry.key) + delta
    if n < 0 or n > count(bag, entry.key) then return false end
    setCount(offer, entry.key, n)
    VisualTrade.invalidate()
    return true
end

local modeAttr, partnerAttr = "BladecuteNameMode", "BladecuteLastTradedPlayer"
local testNames = {"VioletComet27", "EchoMaple_8", "OrbitMoth51", "MintPixel_24", "LunaCedar19", "VelvetQuartz7"}
local rng = Random.new()
local previousRandom
local function username(value)
    if type(value) ~= "string" then return nil end
    local trimmed = value:match("^%s*(.-)%s*$")
    if #trimmed >= 3 and #trimmed <= 20 and trimmed:match("^[%w_]+$") then return trimmed end
    return nil
end
function Settings.enabled(player, mode)
    local flag=player:GetAttribute("BladecuteUse"..mode)
    if type(flag)=="boolean" then return flag end
    return player:GetAttribute(modeAttr)==mode
end
function Settings.mode(player)
    return Settings.enabled(player,"Last") and "Last" or (Settings.enabled(player,"Random") and "Random" or "Off")
end
function Settings.toggle(player, mode)
    player:SetAttribute("BladecuteUse"..mode,not Settings.enabled(player,mode))
end
local function readSaved(player, key)
    local ok,value=pcall(JSON.JSONDecode,JSON,player:GetAttribute(key) or "")
    return ok and type(value)=="table" and value or {}
end
function Settings.partner(player)
    local mode = Settings.mode(player)
    if mode == "Random" then
        local index = rng:NextInteger(1, previousRandom and #testNames - 1 or #testNames)
        if previousRandom and index >= previousRandom then index += 1 end
        previousRandom = index
        return testNames[index]
    elseif mode == "Last" then
        local name = username(player:GetAttribute(partnerAttr))
        if name then return name end
        return "TestPlayer", "No saved partner. Set a name in Main."
    end
    return "TestPlayer"
end

local screen, status
local external, particles, pictures = {}, {}, {}
local closing = false
local function disconnect()
    closing = true
    VisualTrade.reset()
    for _, conn in ipairs(external) do conn:Disconnect() end
    table.clear(external)
    for _, tween in ipairs(particles) do tween:Cancel() end
    table.clear(particles)
    for _, picture in pairs(pictures) do picture:Destroy() end
    table.clear(pictures)
end
local function report(err)
    warn("[bladecute] " .. tostring(err))
    if status and status.Parent then status.Text = "Action failed. See client output." end
end
local function guarded(fn)
    return function(...)
        if closing then return end
        local ok, err = pcall(fn, ...)
        if not ok then report(err) end
    end
end
local function make(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function round(obj, radius)
    make("UICorner", obj, {CornerRadius = UDim.new(0, radius)})
    return obj
end
local function frame(parent, pos, size, color)
    return make("Frame", parent, {Position = pos, Size = size, BorderSizePixel = 0,
        BackgroundColor3 = color or C.base, BackgroundTransparency = color and 0 or 1})
end
local function label(parent, text, pos, size, fontSize, color, bold)
    return make("TextLabel", parent, {Position = pos, Size = size, Text = text,
        TextColor3 = color or C.ink, TextSize = fontSize, Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
end
function Animations.play(obj, props, seconds)
    local tween = Tweens:Create(obj, TweenInfo.new(seconds or 0.18, Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end
local function button(parent, text, pos, size, color, fn)
    local b = round(make("TextButton", parent, {Text = text, Position = pos, Size = size,
        BackgroundColor3 = color, TextColor3 = C.ink, BorderSizePixel = 0, AutoButtonColor = false,
        Font = Enum.Font.GothamBold, TextSize = 13}), 7)
    -- Animate an independent overlay so a hover never overwrites a tab's selected color.
    local sheen = round(frame(b, px(0,0), U(1,0,1,0), C.white), 7)
    sheen.BackgroundTransparency = 1
    local function glow(n) Animations.play(sheen, {BackgroundTransparency = n}, 0.12) end
    b.MouseEnter:Connect(function() glow(0.90) end)
    b.MouseLeave:Connect(function() glow(1) end)
    b.MouseButton1Down:Connect(function() glow(0.80) end)
    b.MouseButton1Up:Connect(function() glow(0.90) end)
    b.Activated:Connect(guarded(fn))
    return b
end
local function textbox(parent, placeholder, pos, size)
    return round(make("TextBox", parent, {Position = pos, Size = size, BackgroundColor3 = C.row,
        BorderSizePixel = 0, Font = Enum.Font.GothamMedium, TextSize = 14, Text = "", TextColor3 = C.ink,
        PlaceholderColor3 = C.sub, PlaceholderText = placeholder, ClearTextOnFocus = false}), 7)
end
local function scroll(parent, pos, size)
    return make("ScrollingFrame", parent, {Position = pos, Size = size, BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = C.muted,
        ScrollingDirection = Enum.ScrollingDirection.Y, CanvasSize = px(0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y})
end
local function listLayout(parent)
    make("UIListLayout", parent, {Padding = UDim.new(0,5), SortOrder = Enum.SortOrder.LayoutOrder})
end
local rainbow = ColorSequence.new({
    ColorSequenceKeypoint.new(0, hex("F585B7")), ColorSequenceKeypoint.new(0.5, hex("B194FF")),
    ColorSequenceKeypoint.new(1, hex("6BDCCF")),
})
local function stripe(parent, chroma, pos, size)
    local line = frame(parent, pos, size, chroma and C.white or C.violet)
    if chroma then make("UIGradient", line, {Color = rainbow}) end
end
function Animations.background(parent)
    local layer = frame(parent, px(0,0), U(1,0,1,0))
    layer.ClipsDescendants = true
    for i = 1, 12 do
        local x, y = (i * 37 % 97)/100, (i * 53 % 91)/100
        local dot = round(frame(layer, U(x,0,y,0), px(2+i%3,2+i%3), C.violet), 5)
        dot.BackgroundTransparency = 0.48
        local tween = Tweens:Create(dot, TweenInfo.new(4+i%5, Enum.EasingStyle.Sine,
            Enum.EasingDirection.InOut, -1, true), {Position = U(x+0.035,0,y-0.09,0), BackgroundTransparency = 0.85})
        table.insert(particles, tween)
        tween:Play()
    end
end

-- One local texture per item. Places without EditableImage permission use the same
-- embedded pixels as native UI gradients. Neither path downloads anything at run time.
local codes = ".123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_"
local editable = true
local strips = {}
local function buildPicture(entry)
    local source = assert(thumbnails[entry.key], entry.key)
    local palette, cells = {}, source[2]
    local dim = source[3] or 40
    if source[3] then cells=cells:gsub("~(%d+);", function(n) return string.rep(".", tonumber(n)) end) end
    local i = 0
    for value in source[1]:gmatch("%x%x%x%x%x%x") do
        i += 1
        palette[codes:byte(i)] = hex(value)
    end
    if editable then
        local image
        local ok = pcall(function()
            image = assert(Assets:CreateEditableImage({Size = Vector2.new(dim,dim)}))
            local data = buffer.create(dim*dim*4)
            for n = 1, #cells do
                local c = palette[cells:byte(n)]
                local offset = (n-1)*4
                buffer.writeu8(data, offset, math.round(c.R*255))
                buffer.writeu8(data, offset+1, math.round(c.G*255))
                buffer.writeu8(data, offset+2, math.round(c.B*255))
                buffer.writeu8(data, offset+3, 255)
            end
            image:WritePixelsBuffer(Vector2.zero, Vector2.new(dim,dim), data)
        end)
        if ok then pictures[entry.key] = image; return end
        if image then image:Destroy() end
        editable = false
    end
    local result = {}
    for y = 0, dim-1 do
        local line = cells:sub(y*dim+1, y*dim+dim)
        for startX = 1, dim, 16 do
            local slice = line:sub(startX, startX+15)
            local first, last = slice:find("[^.].*[^.]")
            if not first then first, last = slice:find("[^.]") end
            if first then
                local keys = {}
                local width = last-first+1
                for x = first, last do
                    table.insert(keys, ColorSequenceKeypoint.new((x-first)/math.max(width-1,1), palette[slice:byte(x)]))
                end
                local gradient = width > 1 and ColorSequence.new(keys) or nil
                table.insert(result, {x = startX+first-2, y = y, width = width,
                    color = gradient and C.white or palette[slice:byte(first)], gradient = gradient})
            end
        end
    end
    result.dim = dim
    strips[entry.key] = result
end
local function icon(parent, entry, pos, size)
    if not pictures[entry.key] and not strips[entry.key] then buildPicture(entry) end
    local picture = pictures[entry.key]
    if picture then
        return make("ImageLabel", parent, {Name = entry.key, Position = pos, Size = size,
            BorderSizePixel = 0, BackgroundColor3 = C.icon, ImageContent = Content.fromObject(picture)})
    end
    local tile = frame(parent, pos, size, C.icon)
    tile.Name = entry.key
    local dim=strips[entry.key].dim
    for _, strip in ipairs(strips[entry.key]) do
        local bar = frame(tile, U(strip.x/dim,0,strip.y/dim,0), U(strip.width/dim,0,1/dim,0), strip.color)
        if strip.gradient then make("UIGradient", bar, {Color = strip.gradient}) end
    end
    return tile
end

function UI.library(parent, onItem, collection)
    local root = frame(parent, px(0,0), U(1,0,1,0))
    local view = {root = root, group = "All", owned = collection == true, offer = nil}
    local groupButtons, rows, columns = {}, {}, {}
    local search = textbox(root, "Search by name", px(0,0), U(1,-116,0,30))
    local bagButton = button(root, "My items", U(1,-110,0,0), px(110,30), C.row, function()
        view.owned = not view.owned
        view.refresh()
    end)
    local groups = {"All", "Knives", "Guns", "Pets", "Ancient"}
    for i, group in ipairs(groups) do
        groupButtons[group] = button(root, group, U((i-1)/5,0,0,36), U(0.2,-3,0,26), C.panel, function()
            view.group = group
            for _, col in ipairs(columns) do col.list.CanvasPosition = Vector2.zero end
            view.refresh()
        end)
    end
    for i, title in ipairs({"Normal Godlys", "Chroma Godlys"}) do
        local column = frame(root, U((i-1)/2,i==2 and 4 or 0,0,69), U(0.5,-4,1,-69))
        local heading = label(column, title, px(2,0), U(1,-4,0,22), 14, i==2 and C.lilac or C.sub, true)
        stripe(column, i==2, px(0,24), U(1,-4,0,2))
        local list = scroll(column, px(0,32), U(1,0,1,-32))
        listLayout(list)
        local empty = label(list, "No matching items", px(0,0), U(1,-4,0,38), 12, C.sub)
        columns[i] = {root = column, title = heading, list = list, empty = empty}
    end
    for order, entry in ipairs(catalog) do
        local side = entry.family == "Chroma" and 2 or 1
        local r = round(frame(columns[side].list, px(0,0), U(1,-6,0,49), C.row), 7)
        r.Name, r.LayoutOrder = entry.key, order

        label(r, entry.name, px(48,4), U(1,-86,0,21), 13, C.ink, true)
        local note = label(r, "", px(48,25), U(1,-86,0,18), 11, C.sub)
        local change = button(r, "+", U(1,-34,0,8), px(30,33), C.panel, function()
            if not r.Visible then return end
            onItem(entry, view)
            if r.Visible and r.Parent then
                r.BackgroundColor3 = C.purple
                Animations.play(r, {BackgroundColor3 = C.row})
            end
        end)
        rows[order] = {root = r, note = note, change = change, side = side}
    end
    local queued=false
    local function drawVisible()
        if queued then return end
        queued=true
        task.defer(guarded(function()
            queued=false
            for i,r in ipairs(rows) do
                local list=columns[r.side].list
                local y=r.root.AbsolutePosition.Y-list.AbsolutePosition.Y
                local show=r.root.Visible and y>=-55 and y<list.AbsoluteSize.Y+55
                if show and not r.art then r.art=icon(r.root,catalog[i],px(4,5),px(39,39))
                elseif not show and r.art then r.art:Destroy();r.art=nil end
            end
        end))
    end
    for _,col in ipairs(columns) do
        for _,prop in ipairs({"CanvasPosition","AbsoluteSize","AbsoluteCanvasSize"}) do
            col.list:GetPropertyChangedSignal(prop):Connect(drawVisible)
        end
    end
    function view.refresh()
        drawVisible()
        local ancients = view.group == "Ancient"
        local query = string.lower(search.Text)
        local shown = {0,0}
        bagButton.Visible = not collection and not view.offer
        bagButton.Text = view.owned and "Catalog" or "My items"
        search.Size = U(1,bagButton.Visible and -116 or 0,0,30)
        columns[1].root.Size = U(ancients and 1 or 0.5,ancients and 0 or -4,1,-69)
        columns[1].title.Text = ancients and "Ancients" or "Normal Godlys"
        columns[2].root.Visible = not ancients
        for group, b in pairs(groupButtons) do b.BackgroundColor3 = group == view.group and C.purple or C.panel end
        for i, entry in ipairs(catalog) do
            local r = rows[i]
            local owned = count(bag, entry.key)
            local available = view.offer and owned-count(view.offer, entry.key) or owned
            local matches = (ancients == (entry.family == "Ancient"))
                and (ancients or view.group == "All" or view.group == entry.category)
                and entry.name:lower():find(query, 1, true) ~= nil
                and ((not view.owned and not view.offer) or available > 0)
            r.root.Visible = matches
            if matches then
                shown[r.side] += 1
                r.note.Text = entry.category .. (view.offer and "  ·  Free ×" or "  ·  Owned ×") .. available
                r.change.Text = collection and "›" or (view.owned and not view.offer) and "−" or "+"
            end
        end
        for i, col in ipairs(columns) do
            col.empty.Visible = shown[i] == 0
            col.empty.Text = view.offer and "No available items" or "No matching items"
        end
    end
    function view.mount(host, pos, size, offer)
        root.Parent, root.Position, root.Size = host, pos, size
        view.offer, view.group = offer, "All"
        search.Text = ""
        for _, col in ipairs(columns) do col.list.CanvasPosition = Vector2.zero end
        view.refresh()
    end
    search:GetPropertyChangedSignal("Text"):Connect(guarded(view.refresh))
    return view
end

function Player.controls(parent, library, changed)
    local actions = {
        {"Spawn All Godlys", "All"}, {"Spawn Normal Godlys", "Normal"},
        {"Spawn Chroma Godlys", "Chroma"}, {"Clear Visual Inventory", "Clear"},
    }
    for i, action in ipairs(actions) do
        local x, y = (i-1)%2, math.floor((i-1)/2)
        button(parent, action[1], U(x/2,x*3,0,y*37), U(0.5,-3,0,32),
            i==1 and C.purple or (i==4 and C.red or C.row), function()
                if action[2] == "Clear" then
                    VisualInventory.clear()
                    status.Text = "Visual inventory and both draft offers cleared."
                else
                    local total = VisualInventory.spawn(action[2])
                    status.Text = ("Added %d visual items (two of each)."):format(total)
                end
                library.refresh()
                changed()
            end)
    end
end

function UI.settings(parent, player)
    label(parent, "Trade partner", px(0,0), U(1,0,0,32), 23, C.ink, true)
    local switches = {}
    for i, spec in ipairs({{"Last", "Last Traded Player", "Use the last recorded selected partner."},
        {"Random", "Random Player", "Choose a test username for each new trade."}}) do
        local row = round(frame(parent, px(0,40+(i-1)*65), U(1,0,0,58), C.panel), 9)
        label(row, spec[2], px(12,5), U(1,-105,0,25), 16, C.ink, true)
        label(row, spec[3], px(12,29), U(1,-104,0,21), 12, C.sub)
        local toggle = button(row, "", U(1,-80,0,13), px(68,32), C.row, function()
            Settings.toggle(player, spec[1])
        end)
        local knob = round(frame(toggle, px(5,7), px(18,18), C.lilac), 12)
        local state = label(toggle, "OFF", px(30,0), px(34,32), 10, C.ink, true)
        switches[spec[1]] = {button = toggle, knob = knob, state = state}
    end
    label(parent, "Last selected partner", px(0,178), U(1,0,0,23), 14, C.sub, true)
    local field = textbox(parent, "Roblox username", px(0,206), U(1,-87,0,36))
    local function save()
        local name = username(field.Text)
        if not name then status.Text = "Enter a Roblox username (3–20 letters, digits or underscores)."; return end
        local history=readSaved(player,"BladecuteNames")
        local old=table.find(history,name)
        if old then table.remove(history,old) end
        table.insert(history,1,name)
        if #history>20 then table.remove(history) end
        player:SetAttribute("BladecuteNames",JSON:JSONEncode(history))
        player:SetAttribute(partnerAttr,name)
        field.Text = name
        status.Text = "Saved for this session: @" .. name
    end
    button(parent, "Save", U(1,-80,0,206), px(80,36), C.purple, save)
    field.FocusLost:Connect(guarded(function(enter) if enter then save() end end))
    label(parent, "Saved on this client for the current game session.", px(0,248), U(1,0,0,24), 12, C.sub)
    local function refresh()
        local mode = Settings.mode(player)
        for key, switch in pairs(switches) do
            local on = Settings.enabled(player,key)
            switch.state.Text = on and "ON" or "OFF"
            switch.state.Position = px(on and 11 or 30,0)
            Animations.play(switch.knob, {Position = px(on and 45 or 5,7)})
            Animations.play(switch.button, {BackgroundColor3 = on and C.purple or C.row})
        end
    end
    local function readName() field.Text = username(player:GetAttribute(partnerAttr)) or "" end
    for _,mode in ipairs({"Last","Random"}) do
        table.insert(external,player:GetAttributeChangedSignal("BladecuteUse"..mode):Connect(guarded(refresh)))
    end
    local cursor=0
    button(parent,"Browse saved names",px(0,276),px(200,32),C.row,function()
        local history=readSaved(player,"BladecuteNames")
        if #history==0 then status.Text="No saved usernames.";return end
        cursor=cursor%#history+1
        field.Text=history[cursor]
        status.Text="Press Save to select this name."
    end)
    table.insert(external, player:GetAttributeChangedSignal(partnerAttr):Connect(guarded(readName)))
    readName()
    refresh()
end

local charcoal,slotColor=hex("292929"),hex("383838")
local function squareButton(parent,text,pos,size,color,callback)
    local b=button(parent,text,pos,size,color,callback)
    b:FindFirstChildOfClass("UICorner"):Destroy()
    return b
end
local function itemColor(entry)
    return entry.family=="Ancient" and hex("7626D2") or hex("B51488")
end
local function itemCaption(tile,entry)
    local strip=frame(tile,U(0,0,1,-18),U(1,0,0,18),itemColor(entry))
    if entry.family=="Chroma" then make("UIGradient",strip,{Color=rainbow});strip.BackgroundColor3=C.white end
    local caption=label(strip,entry.name,px(1,0),U(1,-2,1,0),11,C.white,true)
    caption.TextXAlignment=Enum.TextXAlignment.Center
end

-- Paginate the local collection to bound thumbnail allocations on low-memory clients.
local function itemGrid(parent,choose)
    local root=frame(parent,px(0,0),U(1,0,1,0),charcoal)
    local category,page="Weapons",1
    local search=textbox(root,"Search",U(.55,0,0,2),U(.44,0,0,26))
    local grid=frame(root,px(2,32),U(1,-4,1,-62))
    local cells,visible={},{}
    local refresh
    for i,cat in ipairs({"Weapons","Pets"}) do
        squareButton(root,cat,U((i-1)*.26,0,0,1),U(.255,0,0,28),slotColor,function()
            category,page=cat,1;refresh()
        end)
    end
    for i=1,12 do
        local cell=squareButton(grid,"",U(((i-1)%4)/4,1,math.floor((i-1)/4)/3,1),U(.25,-3,1/3,-3),slotColor,function()
            if visible[i] then choose(visible[i]) end
        end)
        cells[i]=cell
    end
    local info=label(root,"",px(40,0),U(1,-80,0,25),11,C.sub)
    info.Position=U(0,40,1,-26);info.TextXAlignment=Enum.TextXAlignment.Center
    for _,step in ipairs({-1,1}) do
        squareButton(root,step<0 and "‹" or "›",U(step<0 and 0 or 1,step<0 and 1 or -36,1,-27),px(35,25),slotColor,function()
            page+=step;refresh()
        end)
    end
    local offer
    refresh=function()
        local matches={}
        for _,entry in ipairs(catalog) do
            if count(bag,entry.key)>(offer and count(offer,entry.key) or 0) and (entry.category=="Pets")==(category=="Pets")
                and entry.name:lower():find(search.Text:lower(),1,true) then table.insert(matches,entry) end
        end
        local total=math.max(1,math.ceil(#matches/12));page=math.clamp(page,1,total)
        info.Text=#matches==0 and "No visual items" or ("%s   %d / %d"):format(category,page,total)
        for i,cell in ipairs(cells) do
            local e=matches[(page-1)*12+i]
            if visible[i]~=e then
                local previous=cell:FindFirstChild("Item")
                if previous then previous:Destroy() end
                if e then
                    local tile=frame(cell,px(0,0),U(1,0,1,0));tile.Name="Item"
                    local art=icon(tile,e,U(.5,0,.42,0),U(.68,0,.68,0))
                    art.AnchorPoint=Vector2.new(.5,.5)
                    make("UIAspectRatioConstraint",art,{AspectRatio=1})
                    itemCaption(tile,e)
                end
                visible[i]=e
            end
            cell.Visible=e~=nil
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(guarded(function() page=1;refresh() end))
    return {root=root,refresh=refresh,setOffer=function(value) offer=value;page=1;refresh() end}
end

function UI.tradeSide(parent,title,index,offer,pick,remove)
    local box=frame(parent,U(.5,4,0,index*132),U(.5,-4,0,130),charcoal)
    squareButton(box,title:upper(),px(0,0),px(122,26),charcoal,function() pick(offer,title) end)
    local name=label(box,"",px(125,0),U(1,-151,0,26),11,C.sub)
    name.TextXAlignment=Enum.TextXAlignment.Right
    local slots={}
    for i=1,4 do
        local record={}
        record.tile=squareButton(box,"",U((i-1)/4,1,0,29),U(.25,-3,0,96),slotColor,function()
            if record.entry then remove(offer,record.entry) else pick(offer,title) end
        end)
        slots[i]=record
    end
    local function draw()
        local entries={}
        for _,entry in ipairs(catalog) do if offer[entry.key] then table.insert(entries,entry) end end
        for i,slot in ipairs(slots) do
            local entry=entries[i]
            if slot.entry~=entry then
                if slot.art then slot.art:Destroy();slot.art=nil end
                if entry then
                    slot.art=frame(slot.tile,px(0,0),U(1,0,1,0))
                    icon(slot.art,entry,U(.5,-24,0,8),px(48,48))
                    itemCaption(slot.art,entry)
                    slot.qty=label(slot.art,"",px(3,1),px(35,16),10,C.white)
                end
                slot.entry=entry
            end
            if entry then slot.qty.Text="×"..offer[entry.key] end
        end
    end
    local portrait=make("ImageLabel",box,{Position=U(1,-24,0,1),Size=px(24,24),BackgroundColor3=C.row,BorderSizePixel=0})
    -- A local block avatar represents a test name without borrowing a real identity.
    local dummy=make("ViewportFrame",portrait,{Size=U(1,0,1,0),BackgroundColor3=C.row,
        BorderSizePixel=0,Ambient=Color3.fromRGB(205,205,205)})
    local camera=make("Camera",dummy,{CFrame=CFrame.lookAt(Vector3.new(0,.35,5),Vector3.new(0,.15,0)),FieldOfView=35})
    dummy.CurrentCamera=camera
    local function block(size,pos,color)
        return make("Part",dummy,{Size=size,Position=pos,Color=color,Anchored=true,Material=Enum.Material.SmoothPlastic})
    end
    block(Vector3.new(1.7,1.3,.75),Vector3.new(0,-.8,0),C.purple)
    local head=block(Vector3.new(1,1,1),Vector3.new(0,.45,0),Color3.fromRGB(238,193,137))
    make("SpecialMesh",head,{MeshType=Enum.MeshType.Head,Scale=Vector3.new(1.18,1.1,1.18)})
    for _,x in ipairs({-.19,.19}) do block(Vector3.new(.07,.12,.06),Vector3.new(x,.50,.53),C.base) end
    return {box=box,name=name,draw=draw,portrait=portrait,dummy=dummy}
end

function UI.window(surface, win, bar, handle, body)
    local anchor = win.Parent
    local scale = make("UIScale", win, {Scale = 1})
    local folded, x, y = false, nil, nil
    local width, height, zoom = 704, 514, 1
    local sizeTween, opened, dragged
    local function position(nx, ny)
        local a = surface.AbsoluteSize
        x = math.clamp(nx, 0, math.max(0, a.X-width*zoom))
        y = math.clamp(ny, 0, math.max(0, a.Y-(folded and 48 or height)*zoom))
        anchor.Position = px(x,y)
    end
    local function layout(smooth)
        local a = surface.AbsoluteSize
        if a.X <= 0 or a.Y <= 0 then return end
        zoom = math.min(1, a.X/486, a.Y/453)
        scale.Scale = zoom
        width = math.min(704, math.floor(a.X/zoom)-10)
        height = math.min(526, math.floor(a.Y/zoom)-10)
        local size = px(width, folded and 48 or height)
        if sizeTween then sizeTween:Cancel() end
        if not opened then win.Size = px(width,48) end
        if smooth or not opened then sizeTween = Animations.play(win, {Size = size},0.22) else win.Size = size end
        opened = true
        if dragged then
            position(x, y)
        else
            position((a.X-width*zoom)/2, (a.Y-height*zoom)/2)
        end
    end
    local minimize
    minimize = button(bar, "−", U(1,-85,0,6), px(34,34), C.row, function()
        folded = not folded
        body.Visible, minimize.Text = not folded, folded and "+" or "−"
        for _, particle in ipairs(particles) do
            if folded then particle:Pause() else particle:Play() end
        end
        layout(true)
    end)
    button(bar, "×", U(1,-44,0,6), px(34,34), C.red, function()
        anchor.Visible=false
    end)
    local drag, origin, start
    handle.InputBegan:Connect(guarded(function(e)
        if drag or not x then return end
        if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1 then
            drag, origin, start = e, e.Position, Vector2.new(x,y)
        end
    end))
    table.insert(external, Input.InputChanged:Connect(guarded(function(e)
        if not drag then return end
        if e == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1 and e.UserInputType == Enum.UserInputType.MouseMovement) then
            dragged = true
            position(start.X+e.Position.X-origin.X, start.Y+e.Position.Y-origin.Y)
        end
    end)))
    table.insert(external, Input.InputEnded:Connect(function(e) if e == drag then drag = nil end end))
    table.insert(external, Input.WindowFocusReleased:Connect(function() drag = nil end))
    surface:GetPropertyChangedSignal("AbsoluteSize"):Connect(guarded(function() layout(false) end))
    layout(false)
end

function VisualTrade.accept(update)
    if not trade.active or trade.phase == "waiting" then return end
    if not next(trade.mine) and not next(trade.theirs) then
        status.Text = "Add at least one item to an offer."
        return
    end
    if trade.phase == "ready" then
        -- Accept changes the local simulation status only. The collection is untouched.
        trade.active, trade.phase = false, "complete"
        trade.revision += 1
        status.Text = "Local trade confirmed."
        update()
        return
    end
    trade.phase = "waiting"
    local token = trade.revision
    status.Text = "Review both offers before confirming."
    local function tick(seconds)
        if closing or not screen.Parent or token ~= trade.revision then return end
        trade.seconds = seconds
        if seconds == 0 then trade.phase = "ready" end
        update()
        if seconds > 0 then task.delay(1, guarded(function() tick(seconds-1) end)) end
    end
    tick(3)
end

local function floating(surface,name,z)
    local box=round(frame(surface,U(.5,0,.5,0),px(650,430),C.panel),10)
    box.Name,box.AnchorPoint,box.Visible,box.ZIndex=name,Vector2.new(.5,.5),false,z
    box.Active=true
    local scale=make("UIScale",box,{Scale=1})
    local layer={box=box,open=false}
    local tween,token,zoom=nil,0,1
    function layer.layout()
        local area=surface.AbsoluteSize
        local target=layer.target
        local size=target and target.AbsoluteSize or area
        local center=target and target.AbsolutePosition-surface.AbsolutePosition+size/2 or area/2
        zoom=math.max(.02,math.min(1,size.X/650,size.Y/430))
        box.Position=px(center.X,center.Y)
        scale.Scale=zoom
    end
    function layer.show(open)
        if open==layer.open then return end
        layer.open=open;token+=1
        local revision=token
        if tween then tween:Cancel() end
        layer.layout()
        scale.Scale=zoom*(open and .86 or 1)
        box.Visible=true
        tween=Animations.play(scale,{Scale=zoom*(open and 1 or .86)})
        tween.Completed:Once(function() if revision==token then box.Visible=open end end)
    end
    surface:GetPropertyChangedSignal("AbsoluteSize"):Connect(layer.layout)
    return layer
end

local function keybinds(parent,player,actions)
    local keys,labels,pending={},{},nil
    local hint=label(parent,"",px(0,230),U(1,0,0,35),13,C.sub)
    local function reset()
        pending=nil;hint.Text=""
        for id,k in pairs(keys) do labels[id].Text=k.Name end
    end
    for i,b in ipairs({{"Menu","Menu Toggle","RightControl"},{"Trade","Fake Trade Toggle","T"},{"Their","Their Offer Accept","Y"}}) do
        local id=b[1]
        local saved=player:GetAttribute("BladecuteKey"..id)
        local ok,k=pcall(function() return Enum.KeyCode[saved] end)
        keys[id]=ok and k or Enum.KeyCode[b[3]]
        local row=round(frame(parent,px(0,(i-1)*65),U(1,0,0,56),C.panel),8)
        label(row,b[2],px(10,0),U(.45,0,1,0),15,C.ink,true)
        labels[id]=label(row,keys[id].Name,U(.48,0,0,0),px(110,56),13,C.lilac)
        button(row,"Change Key",U(1,-104,0,10),px(94,36),C.purple,function()
            reset();pending=id;labels[id].Text="Press a key…";hint.Text="Escape cancels assignment."
        end)
    end
    button(parent,"Cancel assignment",px(0,195),px(160,30),C.row,reset)
    table.insert(external,Input.InputBegan:Connect(guarded(function(e,processed)
        if Input:GetFocusedTextBox() or e.UserInputType~=Enum.UserInputType.Keyboard then return end
        local k=e.KeyCode
        if pending then
            if k==Enum.KeyCode.Escape then reset();return end
            if k==Enum.KeyCode.Unknown then return end
            for id,other in pairs(keys) do
                if id~=pending and k==other then hint.Text="Key already assigned.";return end
            end
            keys[pending]=k;player:SetAttribute("BladecuteKey"..pending,k.Name);reset()
        elseif not processed then
            for id,key in pairs(keys) do if key==k then actions[id]();return end end
        end
    end)))
    return reset
end

local function main()
    local player = assert(Players.LocalPlayer, "A local player is required")
    local host = assert(player:WaitForChild("PlayerGui",15), "PlayerGui unavailable")
    -- Keep the original GUI id so running this version replaces a previous instance.
    local id = "MM2VisualTrade_Local_v1"
    local previous = host:FindFirstChild(id)
    if previous and previous:IsA("ScreenGui") then previous:Destroy() end
    screen = make("ScreenGui", host, {Name = id, ResetOnSpawn = false, DisplayOrder = 20,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
    screen.Destroying:Connect(disconnect)
    if script and script:IsA("LocalScript") then
        table.insert(external, script.Destroying:Connect(function()
            disconnect()
            if screen.Parent then screen:Destroy() end
        end))
    end
    local surface = frame(screen, px(0,0), U(1,0,1,0))
    local anchor = frame(surface, px(0,0), px(0,0))
    local win = round(frame(anchor, px(0,0), px(704,48), C.base), 12)
    win.Active, win.ClipsDescendants = true, true
    make("UIStroke", win, {Color = C.line, Thickness = 1})
    Animations.background(win)
    local bar = frame(win, px(0,0), U(1,0,0,48), C.panel)
    local mark = round(frame(bar, px(15,13), px(21,21), C.purple), 6)
    local blade = round(frame(mark, px(8,3), px(5,15), C.lilac), 2)
    blade.Rotation = 32
    local handle = label(bar, "bladecute", px(46,0), U(1,-140,1,0), 24, C.ink, true)
    handle.Active = true
    local body = frame(win, px(12,56), U(1,-24,1,-62))
    local content = frame(body, px(0,41), U(1,0,1,-70))
    status = label(body, "", U(0,2,1,-25), U(1,-4,0,24), 12, C.sub)
    frame(body, U(0,0,1,-27), U(1,0,0,1), C.line)
    local tabs, pages = {}, {}
    local selectPage, refreshTrade, closePicker, cancelBinding, startTrade, endTrade
    local gameInv=floating(surface,"VisualInventory",4)
    local gameTrade=floating(surface,"VisualTrade",5)
    local covering,restoreMenu={},false
    local function coverMenu(key,active)
        if active and not covering[key] then
            if not next(covering) then restoreMenu=anchor.Visible end
            covering[key]=true
            anchor.Visible=false
        elseif not active and covering[key] then
            covering[key]=nil
            if not next(covering) then anchor.Visible=restoreMenu end
        end
    end
    local savedBag=readSaved(player,"BladecuteInventory")
    for _,entry in ipairs(catalog) do
        local n=savedBag[entry.key];if type(n)=="number" and n>0 then bag[entry.key]=math.floor(n) end
    end
    for i, name in ipairs({"Player", "Visuals", "Main","SOS"}) do
        pages[name] = frame(content, px(0,0), U(1,0,1,0))
        pages[name].Name = name
        tabs[name] = button(body, name, U((i-1)/4,0,0,0), U(.25,-3,0,32), C.panel, function()
            selectPage(name)
        end)
    end
    local visuals = pages.Visuals
    local home = frame(visuals, px(0,0), U(1,0,1,0))
    local deal = frame(gameTrade.box, px(10,8), U(1,-20,1,-16))
    gameTrade.box.BackgroundColor3=hex("161616")
    deal.BackgroundColor3=charcoal;deal.BackgroundTransparency=0
    local picker=frame(deal,px(2,94),U(.5,-4,1,-96),charcoal)
    local activeOffer=trade.mine
    local pickerTitle=label(deal,"",px(10,44),U(.5,-20,0,30),13,C.sub)
    local inventoryList,selected,nativeRefresh
    local function saveBag()
        player:SetAttribute("BladecuteInventory",JSON:JSONEncode(bag))
        if inventoryList then inventoryList.refresh() end
        if nativeRefresh then nativeRefresh() end
    end
    local library=UI.library(pages.Player,function(entry,view)
        VisualInventory.change(entry,view.owned and -1 or 1)
        saveBag();view.refresh()
        if trade.active then refreshTrade() end
    end)
    local pickList=itemGrid(picker,function(entry)
        local distinct=0
        for _ in pairs(activeOffer) do distinct+=1 end
        if distinct>=4 and not activeOffer[entry.key] then pickerTitle.Text="Four slots filled. Remove an item first.";return end
        if VisualTrade.change(activeOffer,entry,1) then refreshTrade() end
    end)
    local function mountPlayer() library.mount(pages.Player,px(0,117),U(1,0,1,-117),nil) end
    Player.controls(pages.Player,library,function() saveBag();if trade.active then refreshTrade() end end)
    label(gameInv.box,"Inventory  /  Local preview",px(12,5),U(1,-60,0,30),18,C.ink,true)
    button(gameInv.box,"×",U(1,-43,0,4),px(36,30),C.row,function() gameInv.show(false) end)
    local detail=label(gameInv.box,"Select a visual item",px(12,393),U(1,-152,0,32),14,C.lilac)
    inventoryList=UI.library(gameInv.box,function(entry)
        selected=entry;detail.Text=entry.name.."  ×"..count(bag,entry.key)
    end,true)
    inventoryList.mount(gameInv.box,px(10,42),U(1,-20,1,-90),nil)
    button(gameInv.box,"Remove one",U(1,-133,1,-38),px(123,32),C.red,function()
        if selected and count(bag,selected.key)>0 then
            VisualInventory.change(selected,-1);saveBag();library.refresh()
            detail.Text=selected.name.."  ×"..count(bag,selected.key)
            if trade.active then refreshTrade() end
        end
    end)
    button(pages.Player,"Open Visual Inventory",px(0,75),U(1,0,0,34),C.purple,function()
        gameInv.target=nil;gameInv.layout();inventoryList.refresh();gameInv.show(true)
    end)
    -- Observe visibility through the entire native hierarchy; never replace native handlers.
    local watched,links,containers=nil,{},{}
    local function unbind()
        coverMenu("Inventory",false)
        nativeRefresh=nil
        for _,c in ipairs(links) do c:Disconnect() end
        table.clear(links)
        for _,node in ipairs(containers) do node:Destroy() end
        table.clear(containers)
    end
    table.insert(external,{Disconnect=unbind})
    local function bindInventory()
        local gui=host:FindFirstChild("MainGUI")
        local gameFrame=gui and gui:FindFirstChild("Game")
        local inv=gameFrame and gameFrame:FindFirstChild("Inventory") or gui and gui:FindFirstChild("Inventory")
        local target=inv and (inv:FindFirstChild("Main") or inv)
        if target and not target:IsA("GuiObject") then target=nil end
        if watched==target and nativeRefresh then return end
        unbind();watched=target
        if not target then return end
        -- Parent this private collection tab to the game's panel. Its visibility,
        -- position, scale and lifetime then follow the native inventory directly.
        local toggle=squareButton(target,"Visual items",U(1,-116,1,-29),px(112,25),charcoal,function() end)
        toggle.ZIndex=90
        local panel=frame(target,U(.11,0,.12,0),U(.73,0,.79,0),charcoal)
        panel.Name="BladecuteLocalCollection";panel.ZIndex=89;panel.Active=true
        table.insert(containers,toggle);table.insert(containers,panel)
        local title=label(panel,"Visual items",px(5,0),U(1,-110,0,24),13,C.white,true)
        local chosen
        local grid=itemGrid(panel,function(entry)
            chosen=entry;title.Text=entry.name.."  ×"..count(bag,entry.key)
        end)
        grid.root.Position=px(2,28);grid.root.Size=U(1,-4,1,-30)
        squareButton(panel,"Remove one",U(1,-97,0,0),px(94,24),slotColor,function()
            if chosen then
                VisualInventory.change(chosen,-1);saveBag();library.refresh()
                title.Text=chosen.name.."  ×"..count(bag,chosen.key)
                if trade.active then refreshTrade() end
            end
        end)
        local function nonempty() return next(bag)~=nil end
        local userOpen=true
        nativeRefresh=function()
            panel.Visible=userOpen and nonempty()
            toggle.Text=panel.Visible and "Game items" or "Visual items"
            if panel.Visible then grid.refresh() end
        end
        toggle.Activated:Connect(guarded(function() userOpen=not panel.Visible;nativeRefresh() end))
        local function nativeVisibility()
            local node=target
            while node and node~=host do
                if (node:IsA("GuiObject") and not node.Visible) or (node:IsA("ScreenGui") and not node.Enabled) then break end
                node=node.Parent
            end
            coverMenu("Inventory",node==host)
        end
        local node=target
        while node and node~=host do
            local prop=node:IsA("GuiObject") and "Visible" or (node:IsA("ScreenGui") and "Enabled")
            if prop then table.insert(links,node:GetPropertyChangedSignal(prop):Connect(guarded(nativeVisibility))) end
            node=node.Parent
        end
        nativeVisibility()
        nativeRefresh()
    end
    local function treeChanged(node)
        if node==watched or node.Name=="Main" or node.Name=="Inventory" or node.Name=="Game" or node.Name=="MainGUI" then task.defer(guarded(bindInventory)) end
    end
    table.insert(external,host.DescendantAdded:Connect(guarded(treeChanged)))
    table.insert(external,host.DescendantRemoving:Connect(guarded(treeChanged)))
    bindInventory()
    UI.settings(pages.Main, player)

    local hero = round(frame(home, px(0,0), U(1,0,1,-60), C.panel), 10)
    label(hero, "Visual Trade", U(0.06,0,0.07,0), U(0.88,0,0,34), 25, C.ink, true)
    label(hero, "Build and confirm both sides on this client.", U(0.06,0,0.07,40), U(0.88,0,0,23), 14, C.sub)
    local function preview(entry, x)
        local tile = round(frame(hero, U(x,0,0.51,0), U(0.31,0,0,72), C.row), 8)
        icon(tile, entry, U(0.5,-20,0,3), px(40,40))
        local name = label(tile, entry.name, px(4,45), U(1,-8,0,22), 13, C.ink, true)
        name.TextXAlignment = Enum.TextXAlignment.Center
        stripe(tile, entry.family == "Chroma", U(0.14,0,1,-3), U(0.72,0,0,2))
    end
    local previewEntries = {}
    for _, entry in ipairs(catalog) do previewEntries[entry.key] = entry end
    preview(previewEntries.Fang, 0.12)
    preview(previewEntries.ChromaFang, 0.57)
    local arrows = label(hero, "⇄", U(0.44,0,0.51,0), U(0.12,0,0,68), 24, C.violet, true)
    arrows.TextXAlignment = Enum.TextXAlignment.Center
    local tradeStatus = label(deal, "", px(10,10), U(.5,-16,0,30), 13, C.lilac, true)
    local sides = {}
    local function pick(offer, title)
        if not trade.active then return end
        activeOffer=offer
        pickerTitle.Text="Adding to "..title
        pickList.setOffer(offer)
    end
    local function remove(offer, entry)
        if VisualTrade.change(offer, entry, -1) then
            status.Text = entry.name .. " removed from the offer."
            refreshTrade()
        end
    end
    sides[1] = UI.tradeSide(deal, "Your Offer", 0, trade.mine, pick, remove)
    sides[2] = UI.tradeSide(deal, "Their Offer", 1, trade.theirs, pick, remove)
    local accept = squareButton(deal, "ACCEPT", U(.62,0,1,-106), U(.26,0,0,35), hex("565656"), function()
        VisualTrade.accept(refreshTrade)
    end)
    squareButton(deal, "DECLINE", U(.59,0,1,-55), U(.32,0,0,44), hex("C60000"), function()
        endTrade()
        status.Text = "Local trade cancelled."
    end)
    refreshTrade = function()
        local labels = {edit = "Editing offers", waiting = "Reviewing offers", ready = "Ready to confirm", complete = "Confirmed"}
        tradeStatus.Text = "Local simulation   /   " .. labels[trade.phase] .. (trade.theirReady and "   •   Their offer accepted" or "")
        sides[2].box.BackgroundColor3=trade.theirReady and C.green or charcoal
        accept.Text = trade.phase == "waiting" and ("Wait  " .. trade.seconds .. "s")
            or (trade.phase == "ready" and "CONFIRM" or "ACCEPT")
        for _, side in ipairs(sides) do side.draw() end
        pickList.refresh()
        if trade.phase == "complete" then
            gameTrade.show(false)
            coverMenu("Trade",false)
        end
    end
    startTrade=function()
        VisualTrade.reset()
        trade.active = true
        local partner, note = Settings.partner(player)
        sides[1].name.Text, sides[2].name.Text = "@" .. player.Name, "@" .. partner
        for i,n in ipairs({player.Name,partner}) do
            local avatar=Players:FindFirstChild(n)
            sides[i].portrait.Image=avatar and ("rbxthumb://type=AvatarHeadShot&id="..avatar.UserId.."&w=150&h=150") or ""
            sides[i].dummy.Visible=avatar==nil
        end
        picker.Visible,deal.Visible=true,true
        pick(trade.mine,"Your Offer")
        gameTrade.show(true)
        coverMenu("Trade",true)
        refreshTrade()
        status.Text = note or "Build an offer on either side."
    end
    endTrade=function() VisualTrade.reset();picker.Visible=false;gameTrade.show(false);coverMenu("Trade",false) end
    button(home,"Start Visual Trade",U(0,0,1,-49),U(1,0,0,49),C.purple,startTrade).TextSize=17
    cancelBinding=keybinds(pages.SOS,player,{
        Menu=function() anchor.Visible=not anchor.Visible;restoreMenu=anchor.Visible end,
        Trade=function() if gameTrade.open then endTrade() else startTrade() end end,
        Their=function()
            if not trade.active then return end
            trade.theirReady=not trade.theirReady
            Animations.play(sides[2].box,{BackgroundColor3=trade.theirReady and C.green or C.panel})
            refreshTrade()
        end,
    })
    selectPage = function(name)
        cancelBinding()
        for key, page in pairs(pages) do
            page.Visible = key == name
            tabs[key].BackgroundColor3 = key == name and C.purple or C.panel
        end
        if name == "Player" then
            library.refresh()
            status.Text = library.owned and "My items  ·  Tap − to remove one copy." or "Catalog  ·  Add items individually or spawn a collection."
        elseif name == "Visuals" then
            if trade.active then refreshTrade() end
            status.Text = trade.active and "Edit either side of the local trade." or "Only you see this simulation."
        else
            status.Text = "Name settings apply when you start a new visual trade."
        end
    end
    deal.Visible = false
    mountPlayer()
    selectPage("Player")
    UI.window(surface, win, bar, handle, body)
end

-- Item thumbnail artwork from the MM2Values illustrated catalogs:
-- https://mm2values.com/?p=godly | ?p=chroma | ?p=pets | ?p=ancient
-- 40 × 40 pixels per item. The first string is its RGB palette, the second is its raster.
-- Zstandard-compressed thumbnail atlas (palette and pixel indices).
local function decodeAtlas(encoded)
    local codec=game:GetService("EncodingService")
    local pixels=codec:DecompressBuffer(codec:Base64Decode(buffer.fromstring(encoded)),Enum.CompressionAlgorithm.Zstd)
    local atlas={}
    for key,palette,data,dim in buffer.tostring(pixels):gmatch("([^|\n]+)|([^|]+)|([^|]+)|(%d+)") do
        atlas[key]={palette,data,tonumber(dim)}
    end
    return atlas
end
thumbnails=decodeAtlas("KLUv/aBSPAMAxL0F/idJZBgmAE2UygMuaQGIG0YcgPQ/X8n///+lFjapufyWDK3CoP///zt9CAFgGF8YThhpEfyDBAMXxAPLefV8+wc+iWkJMvU06DFJaM8/xZZjjHvqGbSYa5KzXHvpl2OPvWpYxFh61C+3hMTUo55KSqUmwbSExByhSVBUgAQYQAEJgATA2MvYcYySwjkzxvFBgsAP1lmnc20VRMfw3YyfxM9ilt3qPGdcydWZ9baz1g/kAWtqs2pDL3Vu24K36z0sgsDpXIuO0mu1tXxTzveDMy5wwrd3zQaX1W43qe29zjm1rlzneyek3zHOdGaCqBBWxlgwDD0XehIEfVKuBf4m2nZNJ9f7SfssiMlQaLo3rTxIyXLl6JvWzffWLS3LOUeMwuBzDpwfiDEMQ8LaX87p5BtO3THuRGxBu1c+SPfeuPcikUFilxtHsiw3kMtwHHEwkuOQ6809LEOQFmR+CwIWDPdAxDDM0zyzYNQ4UMHHvCcwDOM85jEm+gQfPhM9dJBxD3rOcxjTnF9PuXfrrccc5CAXMffCN/YfOWi9bxxcTYuachB7WNPaYo5pb7GGMSxSkCVGAQUcwMK1QOrGUZPSj5yzsvKVvpOBtnNTLeeWEOOwuakgPUQm9WxKh5IcitJV0FJXDkQqpbqhKEvSk96NoyvG92VBjDwcBqIohrW9ZcNA3uvKghzJYhcvyyHlJ8vSnWMUY1wohTT6jbCYr7Ses2mCiPNT24wlrQnOHaMXa4Lg29X69COS4Xib9H8G2lrggGMabJDB5jXvOeFFz/z7yDGOg49T/xST1PtntSYtpv3D9/5pD52HGnRPE741JgiPUU9LrWEQgyCjHCH9Uo5a7FkPe5aj1nKS45pbarHmNelJD0ssMUct1SgIKKBJQAHgArXGvafblLG1Jg5W/SD41lyw4KdgvWwMsqWglHHm+8Gs7ZeSlmIZLExQFbR5tb4rCHJh3QqetV3b2oJndBxrH4h97cTDsDm0nQ8Kp7kTxDD0jyt4XCH4MBQFUfCc9OE49jAQSfLkAIN3JMhxYANrgaogiDEsZ2At0BJIJIgxSHcgx8ApHJTF2FceC0GXscyn1D3bclIkQP8IT+REjuM0TvNOxJoHNtCBDK4X/XvmmU8fOeEdxzjGPadcc4Jz2tOg0BjmsMcac8yxaKnlLLiaJaxGRepRjGLqSUxqUgEUKMAC3i3AVlqzKfXqt2/LTW3hWhQSvVGtdYWtWe5yhWorbR3Ts02n+YIwCFi9y87WJrarySqZAQV/pRpQyxx8907VIKj1NaUYC4IYBO+UojB9fYjhvPBnvVBhjfGeqdUX5X3IO996d90oH4jCppqhe+6b1cRRDPVpzvW1IHiR0qEjR90b12mtgZQWeLRWCS3OtB/EMOQrcaYDoiSHHnS80vJD4YTxDKwFJDeUAtMBXz0MBtxa4EATJQhKDmwYBjKQgRJUT3jpMecIrmlMY1Zz2DPFGIsWtKLlLGY1tn5FKqnHUe6XgpJSLzUHcIACEBe0tVLQHAve/3OsxeeeC+C//X8xBqwF7j0HX6TfXkf6LWZrzkGOKMjR83OvG8miGLa6ZYAt8LAbRq4vuIiy7OK7kRyH0bnl1jKbc+9GkiDI3ny5SO/txZEkyJ2YpdoRg7co8YuYEjD4b4H91GA8DHqH/PpxZNrsQRQ6cipzUWxJeUFp1TL+YsGC8OEd7GIBw3jHZbPWWi7WWguw1kFgoxys5QPGlGIYJDtgbQP2B96BGBYxUfOEp0HsIUxO9M8xBmrNP0wDnzHfXmrvMQ8ZbMqlJjzXHMYaBJulXmCYtd6lxyyhQQ6u1yBrVmOMWetpDEYvepF79RRcEGMSVHA9FalmuaSYxFIjQIKDGJBaY+tbe7bYf4zNrcDFZ8zBe++c8t17H7N4KAqjXykNuAXwMBBEkWWcHyPMA3EcB2HjtK+x9P/4QAY55ZTPoj3wdSywh6IoyqIcAy7yjY5FmofhSBRFSZCDuPGxtYJoDwRBBms1lTBwD/FxaH2nvPfqKeMHrMUJ8YEoRkHkeSmlj603o8XEkXPWd+pN9YSrzUl1xgMxFIWmMAhm5fPagSiKou+9taaT0gDCOCuVehdHrfwVRlHwGbzcte4yZx0URtdzVs5Ys5exQFrY2AHWRFEUPeahAAlReut50OMcBnIewz417a13GOaY9xqoqW8wNa81qBrHIPegJzD1/16DLjHBraaYsFpLL1KstYfcoyLmtCixxTCooJXYq2gt1R5iQAEUSIADtJ3PLVfbSo8J+I5BzI3kKPiVzy1lncTd5iSpsko5a50SDjS5nSgGJ4iq1EmtjZMbdPN7CW0ox4F5t9R2zY3YXNDyR0U5MIJ0SzWS8CsfQogJHhddFIIryGBpNjSGBtYCEPP9iUIYi3GnnNVCxpgk+F6fj2IpMJ5SVi7ZqgRXlEgUglrCwso5VSpS4ygITOirjfgxOQrD6JtOPiyIa8bRFyN+pMuyGHvvPCRZNWr0TntOT5EkMTqNjyyLguS8qVMpJosy7L27jiu5nAdj2Ds7iiwJYmSq71ss6H3vPl+DO+8t5QfRzsEYupXyBbH2ZTHmrUprw7iYqM3y4jiIZ/RIOkwsYO0bY+2AEzkRFL2oRQzEQAt6Hvesxz0MBB+oYRzlRM0/UPPAyIEY9prGNbBhDcM45jUC414DHzKQMQuuF7332vumQcc5MPqoNQ96xzUvvWrtGbfce8Gt1tazx56lVmNtOcWstJx6aqkoRQmmlhjhCSkBCWAcCCggAciSFDOqGNmwgkVJEmSxlih1G8uyxKUgtO6vSLKYzDUXqyVbU0o3MpksEEorrZ9aTDTdlX7qra0CqbTqT60zmFRLkYSxvWulb0kQ1drAoJFkWhNkIsuSTNXWu4qSPMWQJbbn/P57rKlistbVJ6WKqXobmL1755wxVpTFemtszWncixQ4I0uS1CpmoeBcQPhmsiRRMiVRDIyLBL9gJorCVtDVRIzD0Ih+CSYGNRZkLqVYH1agFWvp63/JkhjITKqvoK1Yb1Hwq9xrq2EoBn7vYUj1siy1AlZMVTlfiILfe4goKwV9LsZenmnmQlkWbuBnIEHQW5ONMaYmkiBIoqmxKHyBnS0Zo5wz7ySpVFGWJTGm2IozYyTpjbGlYpEkUQW9KWRZihQMfWhtWQgVLLVgSgeUw5z3NDAxzoGgwLDmPeYlBmoP4zzv1FuN888r+E54jVONafChxjjPNc4xjb3mmOaee5CBkRJWcprmUZESmAcmthhsTHOWYs0xTn3DhH9ssXdvQQoySC2VFqSgAzQOYORzSXb8UuQ4twR5T6BSMUswSfQ1iNziUautF84hpqFi+zStdG8kJgaLAUZJqW7S2t3otQOi3NvqHVolhpYJIlmWOQtlmck4loVIliUmC9KaNgplabpAlJgSy4qSmUOU3FxqSEwORvcOPMxiFITggsJb0Hn3BMhe+ucpp+DzVnsge1B7zz2hORh9w5wnPGvrPUy59JqHjnGRg9h65yL2bjGGOQ2+s6DnOLeeh61pr9I/S8yxZ1Ct5ixBMQo4wAAMohzU+y3NBw6VizU5cIVPvbooWVJ4bT5moFat/EiSl1VR8GwpqZhpPpKYWLCWCqreR5K84zim1JpTlRycE88jS00QBFVPW2yhhgQRqTYwxrO4NEUCbm0LLC0usKRETK/vPA68hyQFxTWMWRfd2RZGPibWSfJUemgUBoLkiS2vKqXjyPm4c+LLByU48uVDXGlfXBh7SdaCvWfDMJalpkcHpA/KsihBYoHbnQ/KEhMLVFSUrQeqWPCqovX63RHDMJDmhm4gU7EgPWLnIK2APaXP2B+IGMY8j3kCdJ57z6+HDzH3mE/tfXvpIQU9xJ4Hmae5B72oNQ56jj2Oed+Ui74twTHvnOCaYv+aWuqjtZj65VqDWmKuQRW1aD2lGrSY1aynoAWZUw5LglIAAxiggANIgr/FLr15r9Rgo7atdOmVj621M5TTBWm1Vyu0e1jstSgvMbB4tc0BvHivSWWNge4zVQ5bJXQwU4o8X5ghHSYjboUtIzk9qokAwipbN3hKuXMbIcRVxl7MNQw5tYBWTXyqsmYaAz5TqxTSG+F9NsYsJcxFZS3LBjuGXRnSYpfCeqksEiOlV6+MFOtEmexlGhu+BXLMxSyFQb4EEtNPGm+gDWOn9LNKegklaYvlK6FGFGUxBmnryvIcm7EVC7cvQmM5grQWw8YQuGf3PvAe/Mc5L/w79czB9hxsD/u2WmoCc5bA3lpsNUstRqXFKKeegtQrpaBaSlBOOQUlmJJqkktOep+WSpGwkkrpERymPQooAAKt/b8WtH8vJUsbvvV+pLTdGGmdkdZeHLr+6+FAHuWXXjrs1vS9uT4dBvx+BvebmzrDx7uOWk+3h0E/11JyL3f8lOLBRnt5ptC9CbFO8fGTtqUmJaUTQ+ecs7PrfN1/lLkXvM6f0DlIHYwTTptSapprzm+9dNKn0sUZq+7QNbw5353o+db4U+ePVHfeMEIQnc+vhJ7zwZoznS8lGei990AQfH7Ml/6M/3NW6hwNtjFQGtx3EdY86axz1ouD5poljqLn+G7Oq3Odsd7A7gMpKu261ofVMIzj6Ln+5PX/USNBivyz/rSWYpwg18Wp3xwSZbgH8owlQZTFyiA9XCCGbS+Qsh5YL73IvXMabK6p5jCYGLSePesX46hXT71iSlCvosQkQQmKSS8llV6CIGGp9AiPIMBnDVAAARhgAAUYSoliz1fuEYmCJEniGG5HVzI325hiXTmlLmPMum+WDe9sW7BPZy1bBBFErQ0k25z7h6dhfHQ4E8ZlTgbBQcSO6A+ClxgfX/oPdH5UwideUimtqzXyjEz8ve3O4Wn+iBRZb7zWV2O4vyNFaoU48/voJBRsoC3wBoS0QIwa2punfgMBZfBqvYG3QHRO/YRav44gw5Dz5dfd4xmAC0Sc73sT56Lu4RlDvrdzxTCg0gK7wM/dYggMY9AwE/12RRpoaYGodZFplTgP/fbGj6nxPwitJY5G8P4KDXG+ti+Z6FwaWGoBg7CwuNxGA0wtUEB7jcv3cnBMCygNCGuBaYCtBQ5EbD3HWcxxq/nVXMQs1pyCjVpNwbRUU+8XxNKzfypajYPSWulhipKzWntqrdScFCnXovQqYio1lZpj0HqWs4QF1StBrfVKYFASlFqCatKTmBUJkcDSU1B4kpAiQUiQAgVYAAKYBbIFMdMSvkorwjxj+vRyh60nhgxSirknSmIolVJLFiUxeurLsih5SijjS5Kkz+GlJA3DyLcorHOwrShlpxxBhphSz0O1Ei7qJq36pQSHSe+9t9ZK4UqLzdyO2x9LK2Z7b7V2NhVIWy++dMKkYL0Xb4wttXmltObFdlcrm0pvb7zxti6tYd9reZ1LpUBTyvfefOvhl2KT6o0317pA8kofwJwJjjUvCK7hSqtruguC4Jc+5uhxFAXXxGL/emtojwPpHySVWIxBT17wDiQoepqHaZyGNQ42UMGoQYg95hzmce8ep5xjDXJusee41tjzIPcYpJKTWFPfRKpRDGzrUc2t9ZLDKLUSA530iXlLOcJ76p1LbiXG1jOpWU5qEpOY1NIjCIkRGHOESBBUJDSCIzArIYCBmgRABThAXIyxtVpzzjUXB/qae6sa1K13kqDNfSRqe9IYWGJREoRbK8ooX2ORPscYc//umfv35FrD8L/cL4JCZ+875xiFs3frWvuVFnXs/XJD7p3nGN89V4fqXM6Z8/bPvbheOWr79wGhVKuvle/WoBzVvX9CMQZ7r5XPNQhXPYj5jdVlIegM7HVyOUJRiGq1xllbDFlyA3EMsS6LMlR8++acb/cGQtJlOQ5i673dD8tSZNwTFwfWk2S7YkgtaO6A0zTNaxiTmAgq5yIF3WOQwQSZ5x57jFsPcu3VC980p73W1muaJqjGwGdOYl6j0lrfrEfBBimV4EfpSbAxxTDIGnMWtOCKlLCE5SionPSoJiWVFJSg9JJLLbEECZEACZDgMAkwx3MLPEMagNKAo4VSVMWoSdKWJSkSKZVFMZT3NUmSr0liPANPLfCMpLr2qIFXCzhnoKkFHirXGGwGBLXAgynFNmNSOOPGYVILTq6Sa4rZ3PgQlVo4603wZsBlDQ24tEA71KcFJs4Espa1F+tu4KUFHrkZG4BpgXcgxGBvjgaSWoAjB8HjYvc2A0ot8JQgiGHHZsCpBQz8WuCA885r4OPg/2Mu/fPRck5omsW0Bj7tOfZCc1rkhLXagk09U68RGmOPqcT+VYpWe0F4WIOC4Bh8giCw6AWhWe4FwS3IPUy1pj0LMqcJq61v0HIWZMwx6VlqCYytRrH1JKag9ZSgHuXcEiIVNSU89S0JUGKYBCADKOCAZL0h3/wYaw9urWOTsiF9x+loTHiA93QSKrm1OXfwcCClnFjKPduTcmYpG4OutQcjTClvR2e8+l78Vnq58/gelMF2bmvNO78pQSnlxrJFDReLU8454CkjvPrCfe+kdEopW4ta3xhvTAnpOtIZwNZkICfe+t4bF+95uqwvbvdGRyfOdzakT7w3x1LOSd856txTGrAEDcMY5sB7x5nv+sNAYUoveMNPg1djeErrMFhb7cM4GJ0bw6TVOIiCMGodqiWs3bVeAwcpMZz0ZVEIwjAIolaudY9wSY5jGIajIIiiIAxrax0035y/FygKPghiKApri4P3riMMVhqKoijsRgokOWCE0VCQwlYc4GRRimHBZelI8IK0AmVZghe8QTkCeEAx64EQAxPDMMw1UHCixp5joFfv/GvONQ9BhjWseYZBjGmOQewX85rTqMc1hi3XoG+JsfdsOYs1uNh61kuREtpDqJhqz5RSrcH0CVpNgtJbkfAITnJSU59WWpHQhMeg0IRIvcCESHBCEwQFFKABzAEOADWAAQlQwEwpZbdWWs1R2iiM0aqUFnUsWpqsW+2NHmtAGzt2tFdRxhgepoupsWcMdoJzHqOtK9F/BnvvvK5bO4Hh/0NIUIytc5Ebx/tnDxMkpc6ji/hZMbADqYvgMRoHfsbYK5YaFASRGHvjf2PQC03r2lwoycb//t/TWh5IVZRiY/z+6UVJC1mWY2/8nsY1JZrzHoxjv/eG48l9g1oQRLcQwj71UFR6EETnhKJIsgwYQjg1t/UiCNZaPi3lgKTbCS01nkaiksrJQUTe+XBXujdJtHySK0QxjEHOftdaaknmgzcXNxccRk5kmjuPkbhButbGfoOkMh+IIwdq1XtzcQ88Doyc6Jt3GidB9bDHeQ0+uP45UKOc0zgIXYIOPpaggwKM1vrnMQpyAnTMec29SnC5b8w9x6h3TBPaaq01CmLPPewpRkHlEvzGveDeYp9Sa56l1iLGBOYe9ULEklKJLYhBAqOe5AS4WEpJSI3wQJACar04q2zxvedkjHPGGt2TscrXYowuvsCl9Cox1CZzJgj33psxxovtJmqTMUbIDXgUKWJoJC4lzC1MyVVpuXFznjXYiGGtvUVKqTkIeWJYm3vvneNLFC8lay20OsF62S05aK21mdKeL8ZaG3zYMr2K782U5msxxjj3PgzELhCkIIaNL+ca42TvYFkQRVEQzpMjUzoQVxscQV56A/Ef1GRZFM45pTRzzbfcvbovkpooSnEYhsZaa4xxH2iPldg7WRZsGFobOHdKB5k++CqfguROh5o2sRzHMfTt9j7iF0dRFMSTxxGkWNT0wb8DDeMgBj3PNI7DXmsgRvjGKNiwBBmTmAPfRyw99HBBBz1TTWvf0rP0jRJeaL8axtojqF8sEhx7GBSe1qgXHhNUEhr75CSn0oKCWk2DhKXW+rQUU5FikpAgQUgqOQIkOIERmJCEJAgDUAB6QAWAwA4YWGuBBif8lv4l/XdSuiRhnPLnlHJS56akMr7/PCmF8X2V8rXUkrv1Pfnf0qzzSfkx5+hafHVGCP/F/FybMcr4oHyYW87vvRcjfK+lKDG28N+7VPm02zgObKVsEOO9CePY9mGxj00QxIFfSglbSjMp9t4bE9hBCKGE7z3XWqpLUmBsENu+9+CUEsIYH2zpcV0UexPWwUgppTPG59qLsSeGUWOM8R9GWSud8X3lXFGUmjmv7z++d2+d0aXkWnPvXWuz9/w+Qkqxng9O6Obk/E4oLSbqwylhwHm/1GKC0LbBgA+FxscxPFcSg9gHgiAFHIYkOfZxIHtYhnwchw7SV86LJRkCdzNXBq5e1LTH/YKLSezBqGmSal7TJOcJjKPSCw2knnvIUnIOwgY5xz2LWHKNQZZYS04TXlINE5ywGmtUS3A1l1Zbi0GCU4o5Sq1fMDXlFlOOahRLT2oUlB4Fk0tPEhRLUVpJSCu9JCRHeAQnvOCERjkpqQMJcMBlgALQAaAHMAokBxhwgAIwCWgQ4AACNCDH0dIKjuOm5XKSuBUgvxoEORH0Hug4TnogpokaB2IiRzmtESAEGaFxjsBE8GEePqY1CkKPYZyHUGKgZxwIqvcw0Gsc1LwHOag9jdMwjGLgexzzkGuaei41gTlLYBAm6GEO0Khf3y8daMyyI8hc9OhwmB+DoZBQvnnwe189oRD3uncUHUnWnPTCWyg00Yk5dOvCfty9ESKl26/LxYW3KIiYb4YOI897LrqDhYXHoj5RjiydxTArxpB8ogPv+EJY4S2QhcZE+ZFsWBdiJZWoFKe1FWZEGebOGFHov7K1JgaG1W5J0GAwigurru7uvhBHv1Br6ziiEIsaXMJgDlnKrWFxEHMtCR0vjCf4HYZCRXrEmfz6f7X+AMO4ZsHFPKi+gdBrwnMg9M83jnnmPXyc474JqvloMQl62B5jVPTaYtSvV49imTiU6xZbU9dCIeR9SQ5Dle9bpBE23fFi+a4UBCu5e781OLWe8roUvDmrLpJeb8UDgaWFbBZKle8eyqHnzLOxe7lC6Po/IUvZ0LtGOSXuA74v1ZsrbhFKY0FW4rYo7OxFUb9IkCAlQ7eYJPe9o8Mat2EQFbJaEDw755yS4Klx71AjiAFrkkRc9aHhcHStiT4YRs43KwkmYMPJoGmU+zj4u0tysYS4d2tjlPpQloEhpIW873JjT0utDdzim8tIIdN4wvZrwJO5nLmxB8O4iDEYCMLdYgFj7sByXMMwCTbMA9uDHnQefPZQa1p6j4saw/7TKxc19s1BjWFKWI17jClHKRWxZ496KSkotOQSUAACMOAACjBQ0Rx0/3DZh/AbrG3ON2d7cEH50nvZ3pvuTtcaZ3c2B9uF87X/+WTbmzrYFrSuObeJTX9OeH896qR7btnZZks7U/lehfDbe0u6GfG2lmJuX2uOEvLZuGLEw4Cdo5pYFkVbaX8NgzFYqZNN5fxl4EMhkoNICjkhu5UPCKEPdxx5wMRxIEiCUMgx1Qgi4WWQG10eCm0FIe26fDD2gsh8aAqNvneuwYJ86MWSSFuDeHEvCmlvsPhQZHwDhg1jwME1wNwCB4QVNaFhUrSSEyVnRYxBBz7MUQKD36RI/UOwwdXSo6LGkqCSY4lJkGLCcioppSLFLEE5CVJPgpDQCExSCQEIUOtVCOOK1K1lf7X31KPzNfc+zkjVECucli76Yn8NTsdeMRpbNtaVk9LalPq1GKqQDsptX3zZOeQ4kmP/orOyBY0kIRIM1c84ZXGNBMGxQgezkfNiyBgZe3NGl7OBLAek779C7SRyGImSobZKfYzNOXk3n/Ve40Ag7ralNyF0b61y5d301b+nqIbXUOQ9Ok1p2SoJ5cDEUVNSq+5MJEhBbKo+zm3kIiH661va4HUu5S108MT+6gi1IDYqtnkvuvWyNmCUHmiKsQfde8lRzPpn0lPtodSo5RgnpJecFrG0hAWxhjn1jEmuNSYsSL31FqSi5ZagoMQol1iCS70UCQ10AKYBCiigW2vYlN5aAdIpbcFKgoBLBMmUthYE34uDUohc2hp0HV/KOG2tvfhsIUinbRbEbJQ65BOCIG0ux8WyfdB+JQWxclG0Xg46mbOPGUafRT4udC86YmpFQ9sH2PBCEMf7ageDF7VRnSnFhO19iIGBde55Y0wU3FoJe0wylS8LjLFSJ1H0zhIlNwJXaw0kSQwbKIfWA0GsZEkQlvRqC6QHjCEK44Z7htKDhCwsPceH+Hx4zViGoHNrue3dPdtr68syBNa6lyjKwJ6tNXjOvVirTRIjWYZo66tDwmOAGIiy8LSCFfkQ1zoAQQ8kRO4RnpSa1jANg81JjYOOc55zEvz3HnKPix5hvSdiBMY0kDnM82u1b+mjxrSIOay1tR5jhKYWYysJBzCAUwAGKAA1CKhzypQ4n45ZwmI5Lfwm29TvNbZWclg29849CJ896F7Ndb47XOY+cLBiut4HXzW9d00bZ4UQWkwvvpR2yw3JJK05RssPxKAJD8hi55x2I4gclqKwV29pXMzzzQdRdM6Twa3WCUVJis7toDhlGZwbEoLzwmgYS+Q4XEIQiNF6Lwy2Cs65IZeE8wHToa1rJBcPy+IWNQbHDnz0QAzEHgFqnMS0ZzFO0xyGWY1qooeaBgoPwtUkxmkPMuhaa9gLjYMPI8eeeeGXY1zD3C/2GNOY1rBmRY5KTbHlqKSeoEADGOCA+M/UpwQzbtIFsF63nHPVZr7xnVOpiu/mOC71zeaU5MZsMYb3W0/jjPk7fePmMSXlpI1Q6hxbxPolpRrMN9ZYMXdOXlgrzjs2udIzCWGze9dW2yvnXLuxXpue75txgxU6NROON79NDym5x3neWcp7NXVJXykvkdC199V9QNYmaB+O4T16IIRTb1EKl5Tr/Q1KcgydpqRmPxCjrzQoBtH7gDiqDIgbBkNJigKZi6Igh1NBWs4hS+JUoObQ3TogMM0DGwjTe55j4K9vYPTOwxc56KL1zoEOawtqzItUWg57nqkoQYv55lhTbblHMca4pJ7FXlBvPceaEtaztKATlkoCIzgKOJCT3Tv2z8l/9xBG+ZyrEb57kcn43pMyxlhfexfjlO+bg7Pa+vDhpL2ydpfh1vk+ePFWBu/l1r725rRVzvfx3iorv07eaqvN/VYb/w0U75z1zvYO/HJuNcZ588uLQWPdO3U8MbDVxDAUXOON7APqvXE+igJvjfvQiXcBvJQSS4Igvej4WBJF2bsfkC4He2JZEmRjbCgHDzhXDEUhuHIkXLo5mQtcEz3oeVDjfKMah4GYiHG+cWBiHve8//SqYdBjHj5jUEsNMuWYBqmloiWwpdhaSjFRchKTPjWCY0ABDsBACiggpRhlhE/m9jtC5pbdB3595/yNTZ73zr8uL3o+cDOK4dDLMXaNYnIp37MSNvcqnBbXjJ2G0NYnZXvuOHbGtUrIuEaU/DA29wVflB5hk/CN4eAwQvhc8B6RzKmz5hIe+X/3YlCQnZvFO/8din5kxqzOywWGgXQZ7ZyQtc8b1xcE99oDOSbtm+dLDMWAHENjb4N1DYNIiKKgVELmgveCRzkjBjqHIy0jQY4hSQ773nIBcQ8IkHkWBKGmCcyCnEg57AnP85wWPbBFDq7XOKcWe89ji3kNg81brz3MWdGzxlpqTUXs1T8M9JAlFQmLQQIUHvXJKQWgBjABUCnIT/aXXu8YK9e1UeCon9b50CxIhta70C2AGr9Y2KmelCkOQ4y5t6jjk33rx4/3OqtuXxhYcgnp3/govZLWzJGXVxK858z38DLLzPku/kDkLqC7U8rMXc71bmMmN197M2HANmjCWMS9l+fDoHsgDEYY1ABTQzLA+kEYKlkIkfxCjOSVtpKlkoGlICaK1vM4zfNPayIIYmATPU8TMcLTMELzwPQ0jYPMiRgHMk6DDnSe4ED4zWoghmkcxsHUKGYxDvz3GPVU417zQuM8+JhLv1r0zLEWPao1jFlPtQVBILEFGEvprbaPJQNs/pqTD4o+mfmhDMoRj+aZs9V74Jmvxoees8tDzzPl9Y3JPNzk+oDx7Z1Lpl6tkvLB6Bdf2ZmB9l5ujmEQwMl0ffUNg6og+JwXYSCFtrXRrAystACrx3HYA6E5z08LOAQhtNV6y6YOZSGKPF2ih3LYV+g98OUgQRRP8y9VFITW9dFh6JzPVCCHLpAjc0Lbeo1n2gUqFsNQEPdig8FCscZBsIoYOEmSqGKyLAlrEXtatCCneZ73QI/TNAg6qome5rjmHcF56DgRA+EDneM4j1mvNU+zHOYIDGQcA8EmgsJjjMBATATdUw9aD7XnPa551xL7phakQMKkrtE1inevEkrcE03la3ZX+dq7p5NkZ9qmTpKea3RrRa0kPcsn656uvZ10mXeLO++k6J27FWkvdtYXF73vzO/LxMDtbCzJXijJcGFL7Oo7DEtBLNfcW0QhjOPg0CIL4Zjl11AMA0EGblvjCTLw+SulSyyLYSDGwOG3ASGGe+e6yDDcf6sQw2zrrbuDsiiIcRlbjnNkURACvrVwUBSFL3sJRZlBa9aYAfsJDzCRiyAIQs+zHgf6hznpgU5ynAc28GmaBzqNAMEH33nweex9k6DwiWkvcg6E4HPRWg96+JF7nHOpQf8NwtawxR7GsLeaRwFoAANgKKSVf12SSznYlKBCPKvtWl/MtDCOEceUmLYvarvY2zcLmxLTWNI+P7HiStqJlxKblVJOQJYYJwa3acWT68RRWxx3rfSb9yNGyOnevBNZs5Qsv/q4jrGkGAZ+C5wY5HVn3rvr/WbkLUPflfeV2mJpcpx370Q2PrWXGHzzOxCHfc3ifPBtdScOPXu3BcYG373fwgbYUAi33lWGi8y84IT9AehF6x/HuNTYa9AtB7WnsfaLYVFrC1JQe1jDGPZsscSe9RSkVKPeipSjGMelBjCytadaL6WUQr/eEUJ+dBr8Ozj7kJlyyWHpa1hbBZH39sxUsBDaKtzde42V5qSEdczdO8yA0eE4diFbe0oMx1zs31AMg31PdTEMRn47DFrrYeh4Sr1rfa0a3EGW1sSR0n1Y577GvkyllFraKIoodUdyAN/jhlEEX6PkRnEggWqVvmccR7IEAdZV9uI4ErZWAF2UEmNNFIcyIYtRHseioiyOZDlsA8mJqxRDjEvAaa/CJGEsOUgsWXKwgpznAeZpj2rgA531GFSQExrGPI45kGnachqoGMQ4+DAHJsiaAJ1nXGLYQ+7Z85BBhj2k4Hv31oKPtfWvmLCaBiXnLEc9zVFMQeWWUg7jtiQGQnJMDHdQcsyXH4dxIEnx+mLcuw1D05fs4R5711eTzg9jd9oVRE6kX0UnnWPMhkGLtA1qk0VGGCMkLLWFYsy64cad6LRei4ukHzNlgrgVF8mwZR4spdYmigw6jlLmTiRDrXUojqNbXCAyTVwV5dY6YIsVY+bj0j5YiwdshwWBEEa9FPTVPtjkSCkGWklwtXwokDklgiBJoiSYUqJIuhwsR5IC12BZhnsUSbENRbF8SPTUS8F7EaNMei8Uog8RKToRKMlN4DwIRBMbOYIYJI0gQQzi3DqIB1iUIggxx0HOaeDDOO99eww2KGIgB50IOu49DmTtaZgXsWfYg229xwnP/jXh+fcrNf9sRY36JjEwOUFB4WGMNUkQFlSNAdADmADU4zCWIymS2lpCBq311rMlgmvbe67xAxdY+xVz6yIO2NTw43yG4Wsa4zu5rWPtreasNdagxjJKrC3nNDkst754X/cw5dw+K/V7L2gs2Bw/aKFrFT6pueGqvvQlktQAc4Qi3QXuh8kmohRFESPNtRv16zEQexgy1YRDlK61bQWhNyGhhBHB9jFjUaAciILYRI4PsQ7qMRRD1xBeXQw9fnzS3hgkRqW1Z110GiGs0x3HTGkeRs8dUejRA2YkiKUdUZSMIDXOmTXGVGplMYLKjcWYmlfWgsRbYrO1dgA+6mGg8CSnvdNACL6nYGKrgSD0ibmXnmEO80xqD2vr+W/PsUb9t8Uo5lpzmFvPBPasSDm2FlRMY9hTSv1qCkrN8yhAARBQAIKAAg5g7+7dWJV2o+DzFXLOojgysYfjyDVBCJZrxTBGGMRg7sd4c1frnNtWCCvGlQ98ICTNGlc67Mn564eiTDrfXMN+A/1UBz7fm+/t93ZBsHRpLwaC7zn57nQPSN3vad/7FcbA94AYSLIcwSr408v5UAwGkjA6e6eXIHjn7z2+3x6QKmVdUM5HvH1h5nNvXiDFtbfv9wakmBJaTgdO73xJkiAHiwhiFAP/twejQJIEyTXQh2EUndL79G2CKJIck8MoEOXgnfMaHJRe3gmCiEFQj0uwY1kS4l6COCDLxJVwxUPGBmLRk55vGuhxGPg0QuPAB8HmP3oYxnFN08D17VHQMaZxDzLWvI/ck9pb77zEOB+x561/rbW3IIxcao5SzC1HQRBsWiOs5zBGwcdADqEox4QRrmJRCkszu8pRHFkynBRHcmT4zkgo/XeVoJPquygBVT6ISS18EELlLqEJIk977X0t8jx1zh2B1NLZP13EODLv2t7oZJSXazunLrSVMrbleq5z2oLQ+VbcEmLcOe1DvrmZjwNL94Lk7s3HgRQcUxswZFdj6MNgJIkxLMmRHBhXtoJ3q4zGoiR792BhxBj43o0FKhiC3l9XFMXYvPWumKEoSOH2oiDQDUqwLDFIqg31/QEmWhEDweiBoueBGuQ80PM8/zgQfN75pz2P84/jNKc1jfM4z2lOcp4Gar4RmtRAzMM0TGoYAyFjFJMYASrGQegtGL3npefAJvrn2T/nNLUcR3gCVEABDWDA+iCQuTaWLsEvt3Bm/NwqlE77ju7uPSSD7VYGN+9NY1HsGZnMu66viK2P2xqjtvLbM5LD0PGxzwdyEHoo9JUyWk3oK9laL/Om+MBzVln/53DYrXRI493xtQgh5dziWnT4jVVsJ3IUHRcHntW9bAybQmi3HQqdB1wlN5CjwNTS3vdQELfWy3K+x5EUBcF5va4FT8pKLYXWUrwHrnPWucoXtILzXnAeg3uJQymMgtA3Xp0Jw0AOgycHl0GrvBLJgiCHUaNGlCSRQbycUFzVR6JoGTR3jfsuaPG+1g5A0RO9SEUO9J7IcQ/kPAdyooY1D5Ocp2mMA12jGAg2GL3FNO95Bt8THnwF4auPnHouak1zz9hjzYpU46QnrfQowExgAgU4gFwpBQ9depdKl5as1NGKFJOl9ZdYkEiKeOSUWE4SDhn81YqkKGKwHkf87vULgsUwUeTpYEwSjPUwMHzcKuGhREwYScKccSudFsZEmazS3vugn0Uoe18Q495LJY6EHQZrDQO5lz4YjyQiSMYzYmwvZI84YjzwxFnzosC2Bg/HQ7GYFwTG+Mi1YUJRKOZFQeQjW0dtTgyMuF0YBpExYRD3vmFYtLQ5UQ5LETcsL21MjsMgFCsplawNisKkjcdtay8vwYqN4zgS+xaWXLUGlXToL7FAX2sU9iL0au0SCxDk24EG/cM88ImY5omaBzZHYBjzHNW0JzgNZJ5pIOO81AjMA99hoPsIPhC+5rmXHvQaCJejfv3DsPY8wXFYeg7TOMH9Y5Zyz2vPMOGp1pj6pjHsNWcxK7GnFksqAUwAGqAAA+EDkUxRTiux0r+LIJG1yg++nwWuseTQGs9HFyKpNfm9FL7pkix6fXoPfuz6SRZG0ZKLc0EIBJHrnzV+KbUsB3Fc+h4tjFj3cUAIi/boznRz2SDMVGt88eBSSskRD9JLbVyJxQrptjBrPRjFt/QgrXZSQ6kqqbcGftHaCbPeRVJUlVhz1m4iIZ6l1xpRkl9PK8ZXa57IqvmhKEQPknvHkURRnv1O+itXa+88kczFunS3VqBclIRqvRMEkigIW6vJ2juhJN/ax9oJZNUPkmLBYgcc5mEa+JgHLrggA1XDvOcTA6Hzlnte9JzW3lNvffMi9r5p7F94iDW3fjVNYOufe61hj0UrMUc96lHNSlAFCcJkYCmIwpQNVbIsSKJ1ECS4IBBJW6sAWZQg2DsrAy15OmcFleQNKLXYKQedc2LLomSlLMjKXClFQVa9EVkWQ3OGLIpb9U7GEDdwnpBe8J1cHAq+hyJhBlYveJIMrIpnLxLEwGr1yqJQlIFFe5EkA6xhShCHs5gS7GgYv4G3WB3WGgdjSoLw+cc9DsMwQvMQeql5Lz31ntOYAB8otMf847SGacxSEMM4MEXO8xiHtaYtyCjoIAY2zmEaxViTmia9RvhnTiO4TxFjnKY5DEvqufQwyDmLMY96x+ArRjGMvVKPgutRzXLWYrL4QMrcHkoIZeSQxWcNxqiVM6DfJGUvvuDXs/WavviO0gCy9+q9jqVmb4yRvfaOBZXS9y81GiNjX+9t7bGVKHOv1vjeLSxTYHDa2MdIaaTx6WOMuTzITORt/20rbY3f4EAgckFc8LxpfFhkImHr1YqH/Jos8qDslVwgHxcIoQRpvatxUOSc75vEoBiL3R5nzsTR7czKEsTeMzEg1jC4RrYLai8QRW9ESTgNgjWTPYnYeldc0O7xwUop/V6SFrhI/0DUvGI+YqK0XAMd5dzDKKnGnPDcC+oZw5hX7jXXBPdeYxSzoHPSs15jUluKPatZDIOUW81iDWuSo9hqUlNPPfVSJLwYWxq4dDWyJW2Aic95ttRkzkFriUlJbWvUvglnS2w1mSUMYN2RQT00Oa2UFGM4Zbb11rYSa9ZKOm2tt9iLzUzzpDYXl3BNwjl3pppLGlioe21uJTiDLDO+/O6dGNQ0wJwXRMGSzFPj3fuBF2NS92LgByLTkoMmek+ItWAujuNQYqKUSJLFYDMbR7K4lrdxKDhJWiAJ0pg0lGU+ZKkfLPeDFYlR78Bnt7YgCuUhhTH33Ieby0JQ+vLj876gomiaa+cFVwqdb5Z7PkWxVmoE4YuSVDmHJDEQ5ci4yaIXR3FYjGltTRKcWGbiic1ZEoQyZ6L6ciRcxhaJfsAECQU7JBTCQHZs0SCI/dJixGGQMeqDODhbkoqxJYqdkppHkjFBEJttZNrYYqtGYcD5semjOBC3v/XDYLsjNhJHsSSKQbiCeAnClwUpDre6m0XRD0QQ8zyO0zDMY6CnGPf+oX8gKDBOAx/GLOe//WpYxAQhOVABDKCAFOl7ULqcY4Labfg5/6DhOxbkH9UYP2RJaHqqMSSUo8WsMUQKHH932n4ShEFkpGjOfUSykzXGSVhC7vb7KNwuivgSQ/hyja1ReufDnONHiWSn5F1vg8v5DcmS8q4NJD6ulhqbMGRLSePPx7Ffa9UOh/E+TktpfD3II//bt8bnYiVu/LeLGG/MhBH/XlsY0UnXIkFMhHja4oH2GPY0DlINZM2n9SymPR+5ZjUvsEe9BrFPjUHJKSc9q0mLLWcx6RVbDx1gAAkogE7p70v/KU1jgDgjMDWsJMmbdyAucvxLeHsXPqLfwj89W2FFln9vIBzWlCwycD6z/fe290TPQaEtd5juhbIWxr4L8l628SlGgY2aWl6OWyg1gFHnSig1vYqHBbmFtkpu7eFi0XAXMP17LT1JoSUOCGmMu6DpaY22yK9aZWi0bqOmqI2bZrQG/qur8vY+lHYH4t3hm5RU1gMCg1bz1ENOi1r03guNOcWaJTDFJCc8NICnPumepfDJ92qFT1LZq3xySowlpPF1TCWt2NEaX424V2xvrdFiPavWxZDTmyk5I+GKsokiX2wjdQhfLq6GwZfjWJA8FM/oOdfMDYIvCVeMl9hq4+ALspEepaO6ULhicI0jfC797FgXCyf0rdXVWCAbKSZeFvlPcKDzPI2JmH/eS1BBymEQ1ED/DrqHcQ5y/6jGee8xLCmoHEgtKAmCWhBKADNXg7sVBS70a4sTpbhTEhcbCrJSRDoulBkRBGfkZVeGTCzXlSPT6JbDSpJtlPLX40QZctQ6pvbaxIXSreQ7tveIGyuMLmnZHsKo6S99694Ryq331JXzng+lQ1mjZqvNfrlyDMuy/1tNFk15W4Ssu+rNK9cTUgIxEmKy+b7WxbB0RsqRPtcjSh4Ww8pJ61SGY+n2TtYqwh661TCnMQJ0zX/zGAi1xwnOcYtp2runPc6Dz4PcWw9LDmrcayta7J9XLUpqCSpKb71qUgMSUIDOmjRaekTM0bn29d3nGMGI+I3NTBROPiK9KqV80V6i5uvetNLKaWTD1vtetco1ar5P1phvasq3w86aCRrp8qkd1lZiToq444hxFndlAuJBaQdHMguQAiMFe8jAk08XQTQydF0kSU6Fwl5SsABZigVhQXOgqIHN0yyHYaJGNQ3jPOexh61Pvx5ybzX1nmdWe4JqouY0RzFOYM167GGg6VKySyJdcvtGGV/O5DTn/V0n+4Xw//v9+O/+XrhtxC/1K5T9vxU7rWLE5xxM9tPvYrGhc8T7tHck5Eu2iO8R0f37f+4dDdIMqD7Q0iOoFDHGVIpWW8651RIkQARgAHOA6d5H+/7J915K7/4/O12bL/6LzWn67t/vzhuMMu5eaabNuTu3vcOOlL8ZCf4vjQRLvfeMVirLT2nsdgd5X6xEpsVLe2988fNCwBaxjU9OmY9CRkkc9J9r6UVppeQ825ncm9NKixzdtXaxtYOhH1vc93Ny+JZidM7ed08eSI/zmGoMc49qUmLRaslJiTVKQapJkbALQyZk4TJYjCLZA5F8MQqOdNkNozh42nZZDmuP7SgxuNnmTVMnifuvhJVO16SnZOl7A0EH4ladKMMPBLFlunVIhn+aSI6dgle1DIahDgohU02UZHhDEiQZ6FoJQt48DLq+IdmX/quvEkTSb0huwj8oRE32rImUQabODYq1OD+hyIuTQ8p9kw3sPQAxznsXQeEh5ZJjzjfG/KvnnXOMaf4FtpxXSkiCIAhRegkooIAD3OcARErNuWfvOYf3r3+OtcfevRffv4RwE/fFgZDv5QixfM3BSxiwa/nBzK7Bv0WO+7r2Ur6LNxKJkwiORnTsWzZ07q9JPihYFhXLD/7NzWciXYF3sZ/MS7EL4rZiyHocCV7OFbtaesidJMWe1BYuMBJj54ULnYsjOoaN4rEFi8KtXw2MnoPqmXec+8g598AHvn+/XMSaSy5qsEHswdaeWYxrTWsaw94S1tOUAzUGAQxgDlC4Wu279Cxdmtb7MIS0/oWQxgjprV/xjdhejG2MtzgOJ/eAIIUlkmRyIjn2+jmHRNGrST40vTuREMPW9tdHLbltC3IgFzkNa1oDHQi6hnn+IeMg+NGDnMZRzHvRi5jzVBMc5NJKj1GLsYg99YkpZkELpqXUExgFoAEkoADXSdZYcCFkD0P+sK31GlIYmywoWwwSFEq5KYzVtgQ3DXCSnAYZiWlTI85nzRqLweKxGI/Fg7XhrZXWWisiSv/GIrL0tWoyMNcYPPA0z7X0kYMfuYa5p6BK7mHLOahBzZOaw0ARKEDRUoI2oHSlN1z3jL7dLMhQT0xhexpyWV8nWaGsv2h91qSUTLq1WGvvXXwsrq+6MvaPuovvnKwRlKU3c8+38b1jy/kxzLXdCWuMPX0YRZEsy16PtRgNpHgJLsNLH7iH+2J5wGxm2xM2X4w5tRZ/NdhnTpLN4gfJBU8PPAcxtyJBvaY9ikXrCawttqIUKQg2yfmcoQhE6AANaMAP9hlj1GbGaA6SY3QP9DrCsJcaVdqdb7f94EhS2ddqp4Txp9SEluwNmzOnu0OXHpF3b4/1vLVsiRXGoC2/kKVXEK35fSw95dC8E1prydJLiM4MheuYHFz3GVt6yTHoVyB83gnTJ4h7CE0vUZSjsvaKZXmvxgiCT3KcJzxQA0HhgZj3wsM0ilnvfWsEqFxjoGOtMa5ByBx88D3Nqf/2LKg9zLFnMaWS8CgDMAeIKFEQ9A2CMBICGnW2pm+O77Veuls2xKA9Ruhskc8519J1wq83ypcasaN8alhaLHfOl1ibmdict0VporVSO/wqLK312p6DjxuzJLl2SxmzfW8ppDsoCmroF2ne+6UU7AHp91IcJc68y0xoiHUfWEeQXiT6ElHqYe97kV9FYiDD3jJeDfPeCNbLgbVBSEjzEJ8lI+FSStpa11nqjJfkGJDOLREZWz8gA1EspigF/PwUjJjHaR70IHzveeEZFrWowbfeNaelBjHBsaY9xiynYGMSTEKLFrQeS89SkGLqExPUag6gQAEggLCUFuO/vv/CBT0OTVCncd8J2zed+8S+Jvyf/bQygTlhaPoNU6wc/SjoSy3b+tRQlrr00O3hikEz5/Qjm6afvKhrUjYH461ZE+tY5cU7ivdeu2NLnyW2eaW20tQqnVU/9nrXt47FeA+kJrAnrad5JcAEnYIc6BpAgAEUYFhKqTrg+VSVqub51M+65lNvZ79Xqahmtna4c9FLVZs59xohsd+6c65lb+Wyb8yenU8psnbKeiHrMFBnrXUKFtJexD5YcMIYLoV0qqh0oqjUtZkSVIaO1AcrTypBghMIjtIwiNegUs91WCyK/C4pl4b8XqFU1LnJpd6EUhRKwblUXRK8DrHLfSiK0QcO2yPJts5RojAKLv9jVXIpKoLsnO3Vz8E68KWAkcAEAZWjSufG8oFSSsIoo6J8IGtfIjQq77xKA37B+1AHCI2BDzBBpYApQfgHFmzPMIJT35Rj2CM0xxRU/41qGrQWewwyll561EsvMMFRkWMABRgCIG3lgX8mhiFblyKWlRhyboOBc3xLzu7V1+Sdsv28s02jW/ZzK3bFazku7pVOF//4kWHFWr9EN08IkXeh5dRa8oTYxXHsewut766urWR3rYujuJUtq4+k874z7ndKjemqWHcDwVoXmvNvX3UvMEYMKY1ib8wbvlP3qzG/07JXa+9YXkTvmljA0qKIUuiO5bSKkhj8RmpswzmbJHtvA0ne2aXQm0CcXYpbYJoYVQ68o5oHQoYx/w5k8PnlEoQPW9MaZE5wrTkPnXvGMe3ZYmoJ7F3E0mraY89aS2jNWiqxZjHWEMBAia0krd40JX11bvfASzr3nNyuvua+pfRtzYnIqamTtNCJHlVS1iBrjrqJKVsraeSomlYo6UpUHhrn2xXenKRrHVomhu0Sp3QPSZOF0O6dxus/iAR1EePlUosDYavc8yeTcs+07paRMLil+a2kkWQgONRTQmJJOrFd2plumiSpIUcAOS3YsYuFuQOpQc07T0HMO42CHsQ8r3mQYQ20BBe5pJzWGEEJTj2WXnscsxyDC1qMao16pQQFQUABBzgAg9lK0DhwDVxiaxl0/eyJcVP6T+snnrDSxlJqky3W1vy30pzNLa2by5zzxxgbIFvxoJArCrFaVwoLO8vG/GLDnaNx24Y7UQj92NPL4aNKguiwuc8cPgRxFKlx6JA5x47DUeRCrh9zb9/E8IU8D4ulqaX7lwlFMV5dyf1TmiyLAdcqkjqJZSFidUFXEkKmZK8LHORE5zn4lzmXn+Xjw9Fif6EcLgW0Xvq85wnPP665px4EGaZpGnSW40TMwzxQKRY1SEGmknpc1JwVQSFqnL5mccwvuTkTxtb2OWdOr+ZhTnzvpXLih62lLz0rZ0w3TkkfllhGN3OGcTrsXHx560PZjZhadrx3caR0B4KQPUEM5ej2UBAkUfTLA5EcR9EjfdtAkgEfTx9Lchi8WBakOGKR2z647BFK2PqchYwNzmO2hOVATPqiw/q+92qQaFDtAeg5DHTQLSZiQmsgfN5q7n+xV6+xj1YUCYqJHKReUO1JTYBWWsITFAOYAxRAAQgB8UmC2zr3pWxfer9mKi3+h6m0kuIqWaopDztbzd7Q+0s3710kSteM1WwHawejYO8rzoeB7H82dXEkls5/jE0+FBdL+aYuBqPvZ9rQjKUE5wG1IEg9abn1JKZ5EqQahNSnBJlPS2BNUu8kR2DvCM96mrOc9bCUGNaWU5HABOiFlZ45gpDuNyih/E8NBjbQD7Yn9QsCKmmWKb2UQVaO4VN6MrDFohDp4SwSRaYk4zwSJH8KdJIoyDdK5ZAkC/FcD0lSpCR1plLS4UiCvKOkdschMZYj1U7sIjEWm/NWDqKlzDX/Wa0tEiNpLui7EssCa+/VUN6zm9BDYhhH+2kJPRgG8u3qfXlBtL93wPMWA4aPMccNXmwxpwkGB9RLS1iOU0097XFPixijHgWXsJx61KPWU25FiXmJCemlUu2bSkmpBh+2Bh/CFuOvJp1KLcLr2ILwOGqDMH5zRnIdlXfObOVw16PXWsIlsibGXQ570GCw7r/NmRPDDVlK+GY2lMVRx+TMNUJlGRIiz5kJCr/eJMlWWlwjfMSVDiHcoVwl4V/DGe4uSjYIOzGN8RGHkVzFAmWZ9kH4xkEkTA5HzUrCXOFYUKdLlNuRywKptWJD0emwA8bZcj2QK+BOJRZoPllScy7FDjBvveYh19zjGqec4BrUWMMw+ATHKIE9t5jQngmtPctBSy1HCc0xuIT1FCQ4AmtAVAACMAAyANNZkBRLLKqkXkwG2AIpsRQkKg2w4F05NW0TQRD9KYgrueI2y1IA6bAkVy74imLc5hRbxJEUt7mbD6O48psB9cNBDLjfh5sgJMyDknQJM2HghwRxl9uQZqKrTeBNUOIXhHEHwXLLPQQ1xqL3OItBDzYRa9D55awFHUi9Sw2kBPcYQTmNwbZYcyCjWlPQqahBr6mGNfBJ3xgWuUY5xj6pRzGrPUuP0BqUoAQJbAnrEwKYA0TQAZ4EMNMJaQEb37PvOvc3/p0/A2xguflv7f/99XPaf/Pfcx/ErRT44hltEFxraRBMHCd+c05tZwvsY26uxhRcTCULThLfmFhdDnYvTgxZMMM3qLkTmSkXaHsDSwzagDAEeNjRrdopYcBduwuFH0iysb2bG4pRdCLIg2FsAxAucIBpwlJtMYat1qgmWuoJq1GRevXqcUs96kmreZLT2ErOAw6ggAdAx3OAqpZKzLqlHGQK0mCp9RC+uNSr8CmvKngwuPxSpZq7z2pqjkWqAhe0R1lqBlg0sBZgtv7LD1ydgXszBiu+4L0gkNsoMlM1fhDQrekHedAEgVfwU1J+7dY5D7OpFrwgDsWdGCv2dWKjsLIeidHxjE2tmIkhD/waS7LjF4WhHH2rtftB9J57/2UhCE0cVvHbik4c9Q2EWPHYSgXrfmOsHXCYBjXnvfQ8DsT8L8eByjEMg+4ZbEz0/pvG4HIQU0t4UWPaWk5bEHuLUY1BymlpCWuppgDUAAYwB2ggJysXh+UiMfRn0A5vDvY5C9VKqkHnWFvRSaI3plpT6m2NSIL0Bjt08HvvcnYJoWpQutWIgkCmnL0o+hyK7tb33idREL2voFs7DIYx2Upqse/FshADzdw4imQpIJMFMtD3MtfJbMtNW/el91GDgEolJe99VCdFRwqoVJsEznmYBdIdUyxQrqnWjUxftwYBWRAsefA72DzMxZRqbhn3OAi4Bn0fxcVci2n6el+FMSAQIt/W4zSNYx4TMQLDwIcvOadFjTGNedbz4GtPYOy59xT0zD/rKeGhgxjjoIMLSlFrbLm1krAixSTloKZAAxxoAQ+tfBP+nFFvCo0a5zT0UNlA5CtjCzInhjnkAfehoClZAnkHxxy5dcdHkyPzoUhMDzSlVxicGy/F+u7mWx6YG+1AOi9utQrSe/3UjqW4RRGkVgws0nschnEkNjF5jSJJWLxFElOzScGCQxv0aFKyBVIzsBZwLwgOMFDkvEdoIAZCCDrMA9VjoHvMe97zEHvFQIw1UPPUAwUmUqk5HznmoqUS++WSa2pFTySkhgAFNCABDAGeOQZZ1XrKmZ3jfcpqXR2mrNfRYUp73ecpc2UTVktlvV33S2CHj8EZBFHcH/rmxYLl1kPOA7Jw95DeayAKho5FShiGrdQ9c+4x5/1W6iLlBHJwhxPM3AtePPDYs5yl2HKixjlCoxgHRsv59dC1b6tBgqBWUm05gD8Q7XEZgFAtSteSoEZ0s/FqA+8uI06JGOpbLemUh0PlwQ5HTPrILhGNDVbJ6VXst8k3LPlQFq2vshyJfl3wvY2FeElR8N2X4c1EG4dSM4LQOeuy6APONyyIUtQ5iQVJjGTQdyxLHTQ8loW+5J84FgQ+WhTIQjhmIMSb02rlnkjqMybcG9lAWgu4xzVR0zzseeY5jXHMg9CJnHful8M4zHuPweYZBzn2DWQcp0HtG6f55NJqHpYUU041zDPvWGvYs2YlJjSWAAgBTAIUINKDsK1WbVBfrTdCaO+NF9+aq63w0qxzQHO9hc24VdoJItbIlkLnvUkeQ+8FW2voRe9EobAn+tAba7v350TvhXIMh7TWmLPYz49B1j3pfk4ce7tY6/zn/8/7sZ2TLTnL/90ehuOgDNu9O99yOIZ+DEOXht7zGA7iOAa+uzSsTvTcfFaMEVwMBPHWCiiCsfHx0uI4lAAXh5IjvEe8vRecGAbXAiNJtNY5wrjp5psvBDG01kmG8WIc6Bvv3H2QUj6ZJMWWAUUMiix49r77CxAWyCXRk6WgoLIpSHgixjULpiY9BjLPedG798D1zzD3vkHXnvYMhIxzGoZ5fn1iEcO0xxrzLS3mseeakJyC7j0NMm8JTLm1nCcBDOJojBdW3RaCHFt/zfow+Apo3AdXyb7tGUEijXsjyW31O9G3secBB4LoWSOTKxAuS1EUfMvpmLGlNAx5aAjX3dMxRmncck7MDyRKQxu6TXwcBl+oc4ofx4FlrbeyQFkSGYmEH8ZxIYTXkHMgDnnXYjTe95bvA8EuoARhh4Ibx8FpsOhC2Ne1sY2ml6Jnw9jTOJSl/3eEqlu8XhTD68RAGAaDRH/EQrz3ulY09+FeQi8LcSg0WEwXzzG9vNcJhREtD/+GnlkueicuU/DWCg806EEKcprEvCNAEH7zj/Maxj3sGUh4HsZxmEcx7SFHQdgWdIzgJAeuBz/9c9qLnAhCjnHsI9e4d941MGqCY845zLP1NEyjoKSUBAjgMJBsTi1dp0vxKlK9YeFMNSmfak9K1eZTPgzyW7HxlfQthru2UU5CURS4ruY9uLfqgsrXUnrz1iJGyaFylJid2q15bknJgeADnUhBO3ZLQYJQFDkQw8CxlosPClTfkYFS7AiCHXxOrItfjgZ00ox1DJJSfPKON8sHwunQ8dZQreJQBmpAeBgENXK6R8GnvLw4XAqKg+AXE8hx1SeGcuyl7mIcMClYGIdm35PkCOkttlKT0gASwChAwJeac9EF1L3k8oRzQvjmhKlRB998Mw5S2kqpdRZTmoP6DWoZJ7Sy5vggjRbhddcJLYwIb3nvPV8Qkd3mrLvKe5c6uSGjDCRe+qNIllZePBwcwfgu28ZhGJae5FAssyLEMBD5GAbCQJb2SDEQxbEEiR4EURRH//RBPpYgfZ6NIvu9px4FuaY1AuQ0zNMcqKDzkgCh81BwhGg91ZhTToIOQtYCjNm17FMQxvcMMBVdYEBwK0m17FNr1rW4lPQ+m9cc5Nvm8FuDdE/RmTG8SinraGRLsieu1s/NOtz3oI6WDnsf0n1yPMMiS/qUG8c1oAhe6SsO2no/CvgdKQy05drF6EYndj+WbRfESJY5G1WW2AYsRNHzJOeBTkvQeUcQfj0MbB58jcC8h9bzyb2nCc8EIXLJQUEQoPQsYTXVqAMsQAEHFCul1B6zyQBkMBpoC7AVGVtQXdXYCiBTzzb5qtnHDAhUKsdfThsXnqlS+bf9jY+5xhSdeCcVyKeDXjlDpdlqsg4x5/eTEpEYpHTrOcGK6ySTvBd56Edik04bN5Ai29kRgiFHr/1QikHp6zC2chwDUruy5BcEeCHaDYIDryBIPY7AOA+TVnMYphHe4zRJeEE1DjLrGWQSfPUNBF9wzxzGsPRRWypiT63X/psgMEe98AtSTBKYghzQUnIXro8SRshSAFUQrPvU36dWW+rC1dowqcXwZmU7xTHSB5WlOWqlFm1ySzaZk25WQr/cmtbOueJ6jnlWV7uhaKIjRfxCsW8YkCJmZOhuOAoDbNEGmJGTwTiUVxZuoB3GkWD6OFmkAagh6DjQctqznNdA8NlrkYqUw9S7Z1YDwUhYLEpKQcgDHYs5mO1L3eWigOkR/Bdz8s2b52Ly5XAtns8kQXT6iUotfxVFnZofm8B1ckxgGLnx2f2hr7U0TkPqtAweoXH8SslQjluxpVArC1JpxpDy7dJrJBnoxbUahkt6WXjNN0ZjH8lRjS2XgcZIubGOZaiR0skNno4Ficfh2E6OGmnkiE6PIDpWGhFjaYQOye97la2N5EgtkNJJQ7L3PFCKlvOeBDlM898Y1ri0nhYx0Fvr+ecFxSy3hNZYS0xiQlIGIAIRRflEiQZ+gRZZLqKBlr8oiGibXtayxMUsSd6DOfmqk5RWfRbqWOthO2YG0nEkU+LrXKFvMt8/Hj4WEXdJ84rD4LhlG79Fv5zsixdXIEElHxLbbzKQkmU5ZtFxHxLjWKJyt3ejkAv2weE7qYTQ6HdN+pu/Y0gMa427JPURthpHre8YDiVhtyfL4gy8y5zGEZyIUYx7jYGcByEYNefacz69E9xz755pkQMx6SXHuLSgtBzmVloLWABUYCSILhmMm4zt4goQF11aOMYY3Wfnovv78oP/+ncIn+98g55+Q755UcC9eeRwXyS9927zL45r3LR3YewDMYxLEEgwIMc1iDuJWpXgiERdKyHiEjPh3IKkRcxY7SKp4qZzc6FxiS6x0VG9nKRRUhdQuaKm2jmM84Glopc+ao81ihGi9rhHgO+YI/wSHhSSE5bTmBexpzWCWwKkIOYESDHlFKABDAIYUAAFin+XJK//FEXOXZ+Mjloq3VuMEFchflg4Noolu0kUCnHcm34YFGPvgj5DuQUeppuXaye55gn/dHtGkuFfsWTkjyUnyPxj2T2xyQ2bJ8pMnx1d9EZmogvvxUt04Anxj3TkUWKpyRWJdJY69yDI4NOa5xzWfn3EGIPNveb55pN7EnTJKeYo5yLFoNJQFCM/mx80ZhXCUJxuzmn9Gm0T0ZxmmgolLaf1nklSTHPtKiITVRTlnOarRVwoTWu3lKSIojDtWPs5ZbT5Esmd0NLY4EQURQsM4xNKPsX4aHJmio1E+VirPBQF4r9HosTBRgptosgiQyjr31wgyrp5sLX+XXHKl23ii5PPl1J6XKMwLu3BKo4D56JQ10qiB4dRFEkP+jwQPZHDOEzjGohx4OPA1h5mrXff3j+uLfa0b49LDLrnni3llLCiFb0BDKDBq1nthBHkIeNvFT/8LWj/FacAoe3tvAkDce2ja9IOSk6vW3NPEsVAcYKbe/1Amnty2oIxCO8QnyUOLdvkR6bMxSe3kWh8l+ZkH3hP7pPWXuJorsb2z7ZX64uEghlrsvdnD8P9lQ7GSSjaBZIrEFaC0WRpeqEaP83jNA17z7wVPfVvwfeU84xrnGNLJaeSSs1yHCGCUAMK0LwcW3LcIGByfHL7opTRBUHN3z7nKGd+LZDTIGSdebcnDaT39w/rnSBb3/vgHpprFV49FEhS7P6CersuHMQdQRTa3MNabGQnSQuwRnaiaFcrLrZSJA12pegLkpLlLfrp53Ge51lNBKHzGFzRay698Myx5qzHnMOaBZ90Nr/LGz/t8lLn6r3w6cUInBkPGsl379cv3r34fOsmjMImN1SnFN0gXvpkeBpZiIdPHxYz5U0URnSad8OAxlOKKAdRXZoLtApUCG0oyTGTe8hiHDS5mOBiLDUl7uOQOHhAPWQeJsc4BZ3mPNcaB6nooYMOriY5LKlPTTGhJUABA2AUoJCTX0zpvZbibI3SVmtrRaZzYyy3lI/AyHFYSzRLSGRZEDu8lOKWG1mWjAcrB54kVht46HzY1h6H1TZqnm1R3H4dQWTiyMZtsXPNs5E5v9m23u+1SU7NWPpNlulsTwgjJpuiokDlxhgPQKdhGMhA4ddyDfNPgpYTVvSgBiX365n23GvOYopBCkANSEABAkBlogf92SutL2e/0lF8wMjvHZb+SV4E92BIEFxdghIf+BgI61K3Nk5MLMWxXUUIJeiHUijbRU0MMxmy40jOhcId75hwsy+Gwt33wjCUmp5bwrBLdn+zg9q5GQ8ITmCe1bBnHKgYRogaBB/hYQ10MEGGsebUchjk1GMSU4/AEqMY5iyTNj4vZvByMSHPK+gDpVZCSOVbEVdJYwAjjm5Jy2KmsFaX3NPXjeXsrQGGnT8H5R3gJ96PAUod/NTxyeLgMZj4febxKd5GtjyAhFyrE7ZQEErzDN5DiSSYcjzpSo7ygsaebLfyjtM48pMZQTAueoLxxnGtRQ9kOTTW0b1bjRGJgfWe/zAfxd6GEZNSPLGTBVESwrXgcaJwVD5LFJw9uRZL7GkaBmIe4zzhXYsea5haTlgNpBZUr3xrE1XC70WdGS+iy4rvM6t5nJ8kv/NSO+8AdYUEMhd7rOmzs0WqifnWQCRDtDy+imskJsQ7wszt5vzoucc42OeFMRwKgq2cN0my3fftocB1MPaze1PO621l43sgy3z42LfOa4QZMbhBtAWLIVkeFsXxLcdvsLLFWNQ852GgBgXntG8N1NKz1rMiAUrMYb24qbljgPPZQogpB3msxg0rb4QPOfGT27mgjjL2vqwOAnvXYi7QlV0pCyIl5n5Gfl2M/ZDtyvZsslxnGDzShyyzydv7QMj5qFa4c6tIkEr1cKdbSy5Kt0dPic1puabVWJK+kjyWRTYjWTi7yLFxNozpJnEUG+cuJ2IQG+cBSrfYI5wfSrGm/L4c7d3d2ViY48hhKEZKR+8F0QijuadpmIgR3tM4+Mx676W1oLUwWKuKTdJmwC2wYouRqq/PBcvFD1ZtDVMVMKYeY5eio63WVhfFLtnGpIpDVdXoQVJEbK8XLnb63gENJLaCoRgUhZhWFhPbpgbiUsNgy8CTIr0je1n23cWSSrLvJgaEX02kdPCse0R41gg04HRGhmKRRpKw9Z4HLUg563mcp4HMw9W8ex575lV7TNO8xqDgGgWhWox9exhTDFJNrU9JZQjdYwaaSjgpOE1tpYLgdMkgWJUj3MmKGP1GZWAd9iZL4V6d3RLaUBztFwdTs2sHGrAWu82UGWD44SEP9mI6mwFl7aVSHwlh8zTgerfEc5Qg8jCohpclF24xhpcUOCbQgHo+Z+BBCXKP8+8fRr30zr0mwIg95kH4HPc8xhpzDWtcc8xbDoMrSsJiigEKIMCF8c1OFLIRhTyKWJMCOSY8CuIlOLzXmOyKnoPu8n1ViK4lO4baJ9P/5KEYWsf54qAkLb2MkzAmxb22vim9OtYoab4ba+lmrLSz5NrrE/ONh9jS69Nmir9La9nrEmdjf7U8Gaaun17P3dv3izmfHaY30Js5jYxv/dIj6M30EfPmN0xL2/cJmYPuDzzMA5330EUNau4ftpr1GHPWvwQBBomBkWiGwAfZIa9kT897XyN7GvEmKHvOhvIaD4mCsYLMT8OyDDgfGqZPej768Hox8GTwbZ0o2sj7kA9C+QoEzuIYiPukfLlhmsPReUzvpdfDzk/nnSdL/+npTeDJHtYXw/ST2G9uQn9isCD6fC8noTd8mGfO2DwIQrPfBeaP8WKYDGL87+M9sJJizaf0kpBSYpTQGAGqRj3WCEwtBqP0a6m3GOGToyBLbQAJKIABFoAAB7RJr7sbU4lrpM21Fi+mUcrompSTd2s7MQzH0FKcLnJiILphFEahFC7Z5XB9SAx+FAVyGAsxLMvsi3EUUyFawftxJEasR6ItggzNKoSbBx5C7UGP/aPat8YeY8/6JylGWMlpoAQoQDaqb4t6QAJbIMq9Cu9Go7lVXIeWUqybZ4LKCZtO9uy31aqTAskakRPXCRtBHMmgdc/xKgiyc67OUHqiFLu3Ziy0I31Ld5urRdGHRAukGAYtEzIMMtFjOZDc7HEsRHNEkhB2UQgXj4VwjVhuu4tNdrHxiC3GA43TOM2BEDrfOOZxkFHwPQcFB0HFNOufeuZf+/S0h0FrqQUhJzMmrWQVUkunfZvO2iX7TqeLEM6N4XRyTzonQQwT3zeHAsn/4FAUxnvvpeYcYyz5cf/jc50Y//5h5PzgCHIg7kqYs2FkfiTKTX8j5tg4ECNBGHP/Glkui1AbBqIgLz42NMI+5uNg0FASY8lJUZheMtd/AHJWEzWuYQx0jtM8qnEC4/zDnIPtmaBWaxjzwn9yC0ZRYutze0Zx5O3Xb1zvwFjbmtabdYaNVgbjYxRLov18LH2G2NiNPXz0CdvKa02tL2yLXc51bIvpYdjzmX3tGDJk80gKPYmk0PATG5KD58QGJeGJFctM7YjvQHoco6CC74Rn2nNMg4xhvx4WLQZVlJr2IMAw4EkAVSZL6r8Gc3zJvWMMRtiajI5InruyfbX7+PuIl1Be/S/7S295j/DVgetdDI8virWb1ot10T+29OiiTKsQtN6+tz46SxAShYavZq73Jo54JTwWZF+cu95E0Z17rxB2FwZ3Tmq5C6O3VpfFxnvlxdvobOZ87zWGBu+1yQXcaDDf+zLOB/JezoQC73DwBgdEs4z0eMwfXqbXRBC0khOcaKUGOY1KDWIg9ZKz3mKMSs5BrEFISIth0WqWo5hzVGuE1iigAJKxRmeSMjoWW5vpSZYYTQz2WrR0Eu7hK9NswbY0ssStRDYbkjkRg8onuU46sda+jGAcsK50WlnTC9+0Mn7348NueSGy0q9tWeF3ZgXprNUsD0BNwwhMAwXmPUZ40KePWnKvQUwxwTkMruesSDmNOetZjXrgJ2F9wzCgAQxQgAJ2uZ+v3azTnk7L/olWYrkcoaa9Qp47TZn/MPRqbx2mS1Qh+uDSRIihz16rm4ox4PQFQvTa+0urQIih1uGllxhDHep6CULcTh9WiF4fG0X9JCHoY6MVx/65HO29ax6IeVQjRBDjMM3DIAiTgxjmQO9xHOY96JV7IPNeY3B90x4GP2LKCe3fYSxikWvNCY9BgAAYlanIrGpMGbwEvbOwEBNU6qIYYoJUz8agLnDRWUoBvTfr4rC5ODi1qfJZGSZsmpvlA6EFzUnlNyNKEjPPgxJwPUSukUVJbJLcaJkPiGKTnQOiKCkYDGQnuacdGtttzrbtgsSOtFQHNoN4AGqaxz0N42AEFcQ07qOGgY2DnOYxDHMRXP+g8435JLj2CM5qy4HMU4BkJTbdStNCtpaTkTW3I2NJ1mYlY5sX1sGVHI/L1so5TG1bK1eS3FUCT+mSi4nvgci7utgX3cvt4mreXOQGoW9bTMoOF95uNZkcfDerLAWyGEVlSIIJ0q07pILIViAwRUcPNO5xmFoNW68l5ainMeakBJmWmlcAegrg9nET1Ho72mCTQ5sE8VqEjlICpkQcDw6a6n3EVC8fuku7ICgftmK4NPeLe5hd6U4W2sqbcVdscjcb2ckDeXLoGFlsevd2bCg2tckzNhab3hw6fpcbOXl9IFlZbFrgm0dz2v08ksQ9mfDm9GvNMw58IPSef4zwnINYco2LltMe59xq7mGtOQtSUIP/qIep1SwDKKAACBjAUcAB4ExJK2+xOd+CFKa1IHvv17+cBzGhTWKKkjiMAuMdfxaLXmnFtX5aYzl4f6npAWNjwXUtmSe0RtFfYsxyg89F+00rD5cjOy6qL09yatQOjF7lU2oprbnZ02xRttY74LzUCGk10XLQeZYcwREEyPzDOM0pBjrpm8A0JiTFQEpI6TnLpUc1ltQBDlAAAszG1loG2gKutRW4vX/9dQ1H98sp9yp4hdOOGHbC5XY5ceD7eWl91fBw0vKvlt2VdCIH+8yVi9MeyatgK1wuR8GUvi/LhVErURyNqNQeC7HnoBTLq835khDJ2kqBLJUfGSkMOvtW98jMAONzWIzt9LAoGsm3SBZrJOoSx4RLM9AKCZWdDwPvSN61AxGEUIDQc94/9s8rB5/mtAe1BjGHubaaj17E1nONtUelJSihHYBJgAJQAypfqd0BHkQ3FsSoqyt0psQTJFkQWlfiSufLgPviS08MqmyM9eGQHdOietuMh39a5iF1/q60NG6Y1mMcZTHTM3C0xfxDS1vcRWm0RU3vuO2PbWG+Kcr9h565PYRb+g78Bvz3LSZiHOM89gL0UnNa8w1rLXKOa1aDFLOgtZqgILUWFBRkT3LqU2vrndV/dJcsyIbLwX1slyRtKy3HXFvJwdfYu4XXwysxuSlkDbP0jm3hixCuKrV79H6CbWlbdC3rzFg+tMtSfGLbqHjNrJflIsNdUto3IOfPI4R44BnnlwmeVy2IXDN9bNlCacti/JGKnidy3lkO1LimYV7DNALz4PPUi1576JWLnHvnWsQe+4at9h5LLE5Yq2RwVgobm3a6RmWdrj3q6oxNWsnkpG7KegdNIXvU6sUwcJuVIA6l2A/SAulIUlxsGP1ICgshM7ihzMYPXiS6MskPfhx6zhkbLxD9knPsFcsmlO02w8geEpsusgckptq5653YrhPX4T4vQe0g6YsHUtMwiXkmMQ8yBoIOQrB5Cvrmo29eweWEj5wIEgAhQAMYiKbkqHXJUYtjcrPGjbj5DlmGnx8Ez2Glz4k7f+m7/Yvnz6//sd6v7nP+9Mf+TcRjeLog+M9c7BtpntzQNFYcU1/0k/XG1A1NZ72f+rKzvPdTXwYauzLM+kdBJ30uPXLYSad7+LJ5z7f2T2tK+IapBF20IIFpv5wFsSYkwbHECI+lpQ7AOKABChRgeW/pYr6FXOjS5BGuj3CtNz+9l3sW8+uTEG5dfPE4vTXC4sK4pyskjLHqWkzjOGQ9EuRQDM4v5nt/mkmtOXepkzoQHUYkqfQWM0E6rp8c8OY8xLpfKeJADNRSvV8rFn47pfUVyo2WI8qNPOeB1r3SU5KIB6JHup9y0N5nmgtCY3FjLF7ShXbzWBbDuWc8B72jnvesBmqcoxiGiRgIGwMxD2z//HrC0xzjIMY1wTUXNYFp1sMcgQktYo1JjiXY3IIrXUOmZ+QWkYFl5yochs916O907MXQa5bdtSDLgcOoJ9SVuswzjDTqp4P8w0s4e7UsLcm5k7kFNMKfmFgTiXLoV0YoZ3FXSqxdG6OTk9iN2VkjrPg42JoYbwq1LdYsiiuhtBYfM73DapkYi1COGaOjxdISxcIYNU5eWrewUtNKJPPYu+NkB9vYBE6rGZhgqR3KkhTHeztZlGOmdRNkTQYfoVFP40CvaSLYXvTNE5r7pqXnOPbeas1hrDXGoAWXwFxjmJPWw5okKOYADmigIQ9D0e5kbBXG0KMsjmGujRhXugiff4ywMGJbS2otnbwDgQwPk+XoeT7Kh5eSgs7Vd6aTwj5frfS1L/qdl0dXY2N8uDkX77ViuAePUk76jV/FSAhs6xoMYrFEMi+xicSYz9U738gDkWVkjRe74G5e+m0Rr1/6DmWR8xZ5I0p1PUl+YpwvQSwHDJwDFXTMO++FBxv2mvfAxziONYgp17yHOe5hIMat5Z690xrl1K+nMW0txmFOUk0DElAABKy551NKUauV+5g902iJY1GIZet77T+IDLxwii1buZ61vhQSus7tlKI9qATo6OblZLSxTFGj0DlkNBoAANMS4DAohBIGw0GxeGzE9gMUAHg9EwXiUDgYDIbCAYFYMBqmaZiUkJEAAAAkAKx7Pp4Up0wlT7fL6FZzyhLlwSqIKXhoxnBc91h1Prftz7JKqJHA7HEE3uR42XuZY+SjZ61+81pW6bP7av6tVXHZOSM6kh/S3LGt8Wu30alx1NGJG38Qjnt0KIEuzE3EURSOUu0rgkwvlCYiRZBe1UGEFcE5j3kgmz0S5rtp+vrAUULRgx7cQjxjOCwqQNE6ouHh70MoEFSD583RfhpoXdD3ufLLoA71cgMs7Qy06QY/gqHSz/JN3rENp46XbmjrHuVigOTugvbN/feZwkmmQEZD2J4ioiu6ifblnO/tf+e0bcMnZR6ph8EUjgvKuiWPjOP1T8hQhsLkMWjamA3di8lJZpqL8CoPKQgY6e4kdcG9Ikkg/YLpPx1ROxXJ52pZiYFgMTGJKR+rSLrmxkEp9KgzkUHM4v2VlNgNkJqOCHQ3o0Mnf0RdNp22u7cBpxhs+U5wkmGjvII2Lm8MJheWAioixHBuUvTG3EOQC0iKYgg7WK58pNTxbcRpA4pkgiNp6o/hrlJ/UKUUolk25V+IG4Mj/2/HIu9wTiWicSGLWHlK7X8OHBmQblDXnB5wJ9BRzeX8EZuABSK1CgGKVbXouabDURQcwcyDvmLdl1ll9fWBx6aXxQO8HSnc+7vpMx8ZAoQqqLiq5CQIsY+zTvyz3upiKVpJZ1KLfjAYT6W8squFV380JwzIQG5MWP+d/o0MCTHy4OkQ6EBOAEzY6soW/Vn9QnQ7gtPhEbd68UhNzABsT9jsy2MEPt8DHeWETEIEksaSHjsXwyPYoNmm/uKVcGvNpOP+2duaGXNACyxuadgreUYAfXE1ww+LzI5adHKFf76gMEVPXoKNKq2DcMSY/G4gWAQMZYla0u+SvFWa02BtBDZX7R6ZP78relGqBz65+iJqBzb6DloZ+8ig/VmIiNEb9hnxUvvUl61UHEiF+UyuwFq4ir0l819mRQQEPoUjrqiHwsjcXYJHSv0zAUPFus445mQ47jWPlO10LrYi99MXNTWw+Rl/j5BS2O9UtaehqGKWEduDf0CgsESgeSyj+a+KWYO5O9Qx69CXK7j070EpXnY8wmjpwaNJkAsSqGmHWNgeegZjInDHgnM4GU1+tnrERA9YVDOSieF3UzqfUu8HwG3ukAXiFGwYDCIJMlVcYqYLjgSG7nDC4TvoIQWsWTVAzmH6oR0Cic/wedHkbPni4HldZ3VgWjJlJXPD1UgNdb2hiMSC4DMk/tYQCJgYqvcvx29vpK80E3z0tkQL+uWljM0bFnm8fQHPIN1EL2jsGtsGlpBlg6CYcUq/qj/xoP//Z7SkaqGIvU73l7bv3glI8bHxLG+L5TgrKElPkkVvpHKv3a+Ffv/bP9D8t6tcwPBLy+7PshZGhg4G4fshoHxAOx8p9xQr4De6dgE9EZrueWgwxHSUTxpvytXd5RvMHpAFdqpc8ISBWVrBIoITILjnlRvqK+gCoWeLhATxqbHfa05pB2CMN2BwGOv81yjj3CAghvPfO/lOKg68cblgp4iexGEQ7URVSFp50EijDptqwsjbMoWomINFKmxyHr5SVAIDg1NgUGOlEGTMb+n2b58nkIFkulpyidga58LNOcZKVfi59JSvRonqqL/Gmyr4ZVwBxkSZyNo6gXq4EciXunGjOK2RLzCdWNN6sQjrU8iqT95c/Y2DjimZbk4IHpGNSg3pACH+ExcFsST/ggBV7B+XOCjCSiPkinQcqFRLNAFLNk7NPYjuI32fDDJ26CSHsQu28oTpN0IXdtAcITn+gi1F9Nc7+G4niuhgQ9c8iq8WMF+KoVRDg4fDbwFOGjlPXXB7YO/9mMB+NIWBGht14ogGuwKiD4AtjGS6Ss+ND/vvj1e/4a62iv1/BkV5r4ma7EBG7AmtMqGqwi5ZBP6FOyjHYzip3A3R2xwl6D2ZFGs0oM9dEXCTNbaJOM7otfbddgj4OglwrBYIgIrda8XQ3B1JuDMwhqLcfgqYqLE0ecywmOWkH91bgS9OAb8LRxyVc5SFFYxIBtequKwwSwrZN663vUXEIDP4g+TA/OOB1US3N4jZRyU0c8mZdZB+eoo0PeOFLAVN8C5dyi04YbUHYVYEX4yu4Wly3QcgPq4l08hZy8noT0lRm8RzZfYYyMLLjQ+/SolAgdxy+dZP0O7dq6Xj+NH6f/w9tjCM5jnhflwnGEnX1uvQhZ/Qe88LRf0E9hjTpkY3YUgPB4pZihsJ398kln46WV6kyHxg0qHczJhAaDSE5GeagMZ3jJcjC2WY2eg509FfMf3jpAZRTIErx9q0LRseIie0Mo7zA4ci91acP7QlxeZdiw7YHYHiCI7gKAKM7j0FObifBwBu2+VTDfeICRudA2WBT0XFuxgkTi6wjdeVnIezw8feSXYTQoq9Dc9hNr+y/hb9hRhVi6B6qxKGtVb+u/IBmK//vzAjJsapV6VGFJfiEJ0wLafP6Or/xEkZxnTrtnq5Dz0ojfkx5NMhZ1flH3Sobpp63FM2hB3r668QxTFgx1Titk1oUNs6ZlODchiXL0P6kHO9QmBHEUODd514nXMNYoyjD2PksoxwHKf0Dfqx2GvYx2PklQ10I6GW0NKA/VuO6imCY+ZdhoWADkreiyKWN1iG4kQPo91k4+CskK0LoUnJHjC8xZLdVl21mA+BXxwHyahX3uC+hUJbNBrVIBFqrix6csUJpIB9E19K5R04AdU9s99fOXpJh+HD4KcLTnwaUG9p8rwyTDs1LWNR4mZgW5d3Y0JPeutCiomBI+rWoe6dEnYEexxiWIohh8MKMrSj3FDz29cm4vl7k8k9OdKDJqsy4/FVUKoNALmO5DxZE1rwxrikjyKra/2cIzKhBRqGmAPY9ieIUyWSi08eVPEJW/otKbB5FoPRNrDFGZhUIyhktIwRJGwOJffABRY7CnQ9GjyHr0I1FD3Nxe7yfbXHtNj+fLOtSYmiFdNGAQ7Ourk2aTQGZ7g0GIDFPEpjNJuD3yvTISK7fOgYkn2lUT9UNcUWDTFopzAMTIUcUcHgy/QIVj1mUI9KG6iqu5Q7VB1UXGzsiRMdjZVfGHNJFMPKiAtZYKrB+PjTkk/E4tMxNzis+3wZdYwSe62unluJwewayiFMoaR86W+pdndPwEp9S1jBlGhqi0x45r781wQWKDzfbhAQ6zykJiMPbxLoK0lmWq7/U8Y8fbDqICUbRncdWg1a9oolqh0AaohYx8GCLg6XMCSiDuSfG+HbFxvL4mljIGp1NXVgY1juglh9crbpA9wve4fQfTWZK9bfuBypJ92oP2MWqjbxoOrlPn74I3EtwwnbEmkbkmu9q/SMK9iSHQtzIvD1KN7xCgweyrBhcZdKvizcQ5y1idrwyw9jz29i4+tDSqNy8KJOVinygynA/bLwI6T3iaHB7/jfBx6l/fZ/dw3ELuDRBRYpy8j5xcfSCz8X1QgoJ1B2TdSYsdc0DgqB/8OwfPVoT6S7Bh8ckrRjm6pD9YiSpxkOrFsfOze/pfIj2fVRdBM/S4ObB9RFgLQsnJ4yjcFbDf4CtoZp1eQ2OevpXm9XJplmdleQ54Vu0Nztrb12rkq3wcokgC3c0kL0Q+2ISWRNpPBpo0yVLWU9bPev+eUP33HPIgxuAnF5MJ7PGnwFDnfT1QsH8WYciwxJ+MDHuQqkFymC/dnYjB0gs2Uq4XvYxQsfelAeveTT5JwnUXWSS/II00HhIprsOliD2QEET9XO7NHpUl8H6SqPRVNWxrPQcS22XosVc2zE6VCxQQNNOmIB0C/UTEaBSNKK1hGZ7Cjbh0FcDeChxfGOWTfQ8jwYC6DLF0gquOR1bu7MTnlz5qI6tAmqIc54HyAcxjkjQH95K/jR/A2fcnJ9LTlxJwVmE/gwCAlgsUbS0I6VO5LAgoNVKYLl/wP0B/UqXEGvL9eNBIUxxBxMhiQJknEAclO15Q5sD8HbsbXqgNZICTVv+5/MUPR7ge64lnRPMNT++wN3w4IrBxUix6c4RjD5XhI7ubdfG8UKJ9/xkIcuLpSnl38s+KmgqrVIGs5Gm6mvI8nPhVEthWvJ1MbZyIoM9CIFilw/3zqfz96zePCrw35orIVG50v2KCSZfsDuWcyvS27hfzkz+NquQxV8Xf8kLLIKjOAXDgOKUQRCidjlyHvFq7XYpxi4Jc+xWuIzVtSJMeidTxhOFRWBALccaOds/JQYfhoo+yA5qugW/bva8Vn38onhI7gfGvH60PDruTu6EkHNELlloooboMrzG5Lwff72jsTTzojyPXAwQrRGKpfB913p2/4H7bFCjYgS10Y5ZMOX/5K+F0vsNVpKH8MgwVjGKIRtx0SzSw3N2ONWEPj0QZ11OubvAHZHsemN3Gacwxz+ECBzQxYCpFr3GUY5OdElgKMjxnDFKlhicjzhPc+ria7J2dLQGPjS3fs4moTh3+QgXewlB0olxzdP978BuRwCliXR6xLIS4gy0GrXMPwERnrdQWsOq8pzqen0XTRAY4MkpDI0dv+U1eJUrlsegoXjjiGxcVplCwlSpLc1hEFCGktiNyxmIAsEIs3TJKtJIDCs3BORiWkPCqQweO44mkAdt1i9+QHgZ4XJ1rKfxr9qUxDWuVbFOLKVSPXKRZXciC0M8FT6qXDd10CEBwc1QYW9w5Y3oIX1m23VWG9e3xvz60PTHeaMz7ey6YmIMJJ/ndF08tEU2b40+tbj0AGR0mJuLi3zeJDgDZENOpiPBSkFm57WcCIw40y2S0bI5S8+cMrdJGPC1vNkkqfjdrrQhMLETqEsP6DYFfOTVxA6Stra8qrjdKlU/KhdjBB3kl6I8+DkljGjXevFKZu6sUPuftL1o5nMm/4flYF4k8lF9n141MT0ObDl5yYw1V5vE1Y4INXcj/qy5ahecomH2jIOt5xDGnoARaAdDDTS6dhlCp9KeD1MdvG9qq/Cb4soUUw3PMzdYdTAFX6ePlKc6bbnoLyjlSXaS8LZK43J934pwBdMNeUYNdrWhpYAd9cwLgwuIvJHXD8LB12Zri3I2y8LkkT2d+WXCWCiW9t4Q994qMVAR687bcSoGef6K8ZaxmqM5UG2ZyUgSH7bT9GndADofQljHYFEguCUZ32eZA0DhSc2mOp0SjzYzd/DoAKZ6UMOsVUdsy5gn5UTsdRxiAFHtqzkHPF8UbjazcEwN2gHqZQdd8pci/oonl81t4crZNyUFrEX/OsctOcf/azdQbfCvQVYpxFGhKHDNbQZFCuoMKyOgT4iF3FUfS0IaFz6W9V+A3myg++vUxeWSf0w2axBZ4H1YtDXKPh1ozt5xqnxS272OJpOf4U4xdO2wkPXN3r/6uqNqy1nwxtT7bwq5d6MQi8rg41NkzIsVA4ZS+3Wx9M/zExunxQrLxVMyFChu1WUiEFJHYtyGXwn8miB3r1ol09s+8toZaACR3+90jHPQB6EhhUqOhYSTJa+QT4qPMnR58bagFaD/Vaw5hiDjqthXoTusaNab0vho88gLqR9Dvh4TyoYaYy+EHiloG+ygxHDP3YDPwcDuptDnkkGZTVM5inQxKCNFJgcfDlUdJmsw1WWk2sNuKt/O0ZRDhAHzos2pjWaOi20ZzBlqJ/2A4IxsvrxDbNi4Q55iSq/EE3aq0c3aOgTiSKSAkvCKlRcv7pg3XcOXpr11yo6+Ah/U7Rs/3FUgGEm6dxDzHh9V9X9WMZIyMrq61DLDCJPca3vfoCFL4mqrbv1A7IHZpFd5boaFPrEXOU8QkOg2HBm2yul0RePZ9sz8y8JgaADmrVNGmc1vu14rY8b3droNWiJn1+VZxdWlvpzCFHOGYyoG2AGM5nrD5Xb8li3vs4MB7Exj5kzPySEqk+Rh1HJBRdFMVDtV4aMty22ybu8lMINec5LhwGfUC29mFuI3e5Duwb5ZeEQQe8QA2+xX9owZhd36tVYhkcFPCpjq5pjn6GhM2BuxPu0jsnweT9UJiOMPGzjdwNoaRgGPs+bjlCoVK/86x60I90yaAVwHq7xMzpDBe4YgJOTbdew75VGFI2pnvq+fjbW/USrRY8h/inq/b+IqgstIHAsWeQWHVXv373tnooFGx17PwKGnSAiA6dlzIU9G2m66kSpRY+OLKL33GcpIA1Qkd4JCgK3Ou6tzyDkwFXpQiuC8nhunC31Hg/hGT6GKvoZ97s5tIJRuynglSDmweqgkTisfEwEjz8Ih1EcZogPgMjPbCyNvHBaWudLmfHpnn0JlKEDX7i1j5nj7oULhQWlDvqAlYS2+F5JGoCsyUupV3u8EDkk99MoDrNO2wTm9EF8mV1jDPXJIMTkvcdrwP8FJZrxaEzoATCMVKhysKMnchlZRtkAvaeTiM/8FmRoznT2SjYZ0K7RqZ71x7zyySpEnopcHQcrLaVxoNPi6PBzDlrOheuCngmKD31L0SeB+5cAXc1lAhMGF487oI1Zu3RMPxggwR6VXrYPactQtgnPq1lk9iljO4KHqbEDybrjsehjFKq0rcehwcao38VtKakfHN3+wKNJhKRdhVW6UA99BRo8KoR0m2/hhTrjasJJCUX6Aot3jbd3Rk7C6zNp6f+smKapppHK8Rqvp1DGX/1rhseLUgkYmblh2wZh2g1ZPtDcsZLQUQj9+qr+0NH4abJ9tFq9kOQu9GDN8F9w/qSBz9DtMdskZLQyThrudYdk6XgewezK6Dkc354eroIffYIaBFTdGj+gZuL8U8IcaRdIgKxlYoqWaTiTwMhRRwQxCX2BvryACTme+nyWRf8FyiDwDhCmHasaZ2KgeK+ip/M1nKCD5nw2v6+PMLidbMFQn1i3BgeaYh5WNfhgnK6cdgQPeghunag0mXL0OE7XeI6iwfFPjSXQuGkQDeFPKsMRl4ZNzo7b0ZDfokeTLDwnjbjLq5D4iTSxgIEjYV0YWcTy8qjLDMijj40AGzhWxyPTAuCf+bNFoicbTabi0oAPPPwMff/ipBJwVrFCCohvf20MMMHF/2j+dRYuU3IsGih7XsgqLZz4m2Ab2MrjPZvzBn4Ru8dTFtmXgoUTLBZfM4TuBGj4zAprZJmRDp8OxkwYaS1D6saAWhrv7tCzgjR3wOuFbnuONmKk4aoXeQnkj1t2n2FMwurAoDamDNXCDbORKqLhLDHzcHYhQ1ICqY4XuVHgOK64LL4zdzKe0VrPNUCb2FLGAB/4WTJFixgS6cFouP4yHxDemHGIj8yAalYu4HfXvGax6bdhA594SKcQE34dr+Vrg8xnf7EKAEYHrfIfcy1LprmOCk1ocHIezdR01mIgk+mnlljKpVhQnAm4ANxcgX3pwS8DPXKUziRvGNIxJdIPfQz4I5rfz8W5KFQHQG8fe8KAvsyIdpUfrBwUNsCm3UhV9+0xssUSlnsZwSEWyR/z2f3V7Ihjq1jaMjvspwowP/JrNIZa+RDY95MagR2KoNRSYjX0Ickw5EJeBsbNtASSdIybGoD9GcCqVJjUHkEa36A0ZRnoRSqFJVMbZFabWJumOf+8QcCSQVDGCozWTFtfabU3CckDsGrY7zIphy934p6Mj1ZTb59yiK2ke6DTwySrkDDCW8p7CTlouMQC/3tEmiQ3hPWKeSpPbjlCZTgsb7Zvw0hEN4QFEmPQUY0AQ3flbmeLNTekWF1hLdsxdxm4jDSeYsmjwki39jkYJa9Je1DfMHl0IpxecPXE0aB2fuVAufdBOXMNuvJ9CH/b4agfOCI0Zve+MFauvbpFMzr9v1js6LbWatZttjwiweJcZKgzFcUvxpaOSHUcc4tge8+6SSxiy+gub2/SnEHI3yeVIbp2L7oFW5DDHAT8KpbAsjsZqf/qjly3qGf6RlhnV6Gbb2hZ3Eo1W7WjCaRNEPkkA1VQQbBbqlosS3luUn2fVpNHLThwCEWRMbNLljijiK6S3wcoYTxcAeJDBNzeeMz1lfpjEQsTPZRLoXW0ACBMjSQ71XEld8+qfw1xKKvgm/2uIZYB7qbsS6zP4PnynOz9wnNxK5k9YF0Kzui+vblS+XAZi4yVvbPGcDnSznTSKUrmeQJCgBADCtBzN+cYKsk0AHJHbjpuPW3176ZTbq1NIBRkZskoOlIn39sPy5aYsJi2lNf3+ai0M1dB39Uh9OBq9vATTUFWOi8KQuHEceGhbBdW/C7e92bj4AGzs8F3mPLNsFk4xoUtkdWZikW7hEf3gethO61AxTJmyMCSsDNju3IN8BBc2CXVIrczXd8UYv43qhOiuqPN15OHg+HUmMBNpE97a4QJDJGnvvj4qlTHHbzj14j6g9XNAcJ+4o72z2RLQ0gMzhw+0EWc0n57cK0VHUO9dS+F2O9bWDcwl6cPp5eijh7T5WeCTlVbSKrBNOM0mcsPSA8qHkcRndCVE5APOUp30p0DAWKGLDgVKXvDGdxgh4uBkJLspaaFETUQ4rTIqJ/MIigXjhjOTTL2dgA/6nTIhdzIVJqdJx2YtXVmIlivhZxN5YvDeLsLa2uAKzD/8ZqJLMt4W0TDvdpWgmLsEaua2g4y7piir0x5UixD/WFf8jZ0ye0Lwwe+yeCtIPR70jaeOPsFbimHkACMsE2iLAMVbjkA5KMMdbMmaJvhUIwS9jgDYAhBlwD7Fgt9sszh8lPmy0evn9B3dbYlsG8gYlmjYh2C0sphcOcb5BQiNScONOGAHac8mngGKQYsrZXlPMzDjn5NPKfOsLwqp7I1Qrh5GkQUIoNZVNjkjEtp+Nas0PgipFpkOLQs0anjHVTENZAPcW9RniB75zzLshzdox6yOOhPBWlRVePYcAvwiA/vGLEcoxjjEKV6SGoL8s8HFKLantfeekC9rVpkxELXgJ4DFMv0cKIbuXAyDydqGOhe8l199cHvAf6WFWCEduL1Bq1K7M7LepO7FOnRNwy9CZalcyazhdDyZpPyqDpzkd/AqGqJDI/7BaN/Zh5AFR/BNMdXoTRERz8XYFEvKroljiTD7c3AeC3NUX/7eCGzArv8Xu4/+6/DwPxPuGdBPxpN/7z+fuExbtKg2hrmUsdXB2hd05FBWMfqtM3k/Abkl53HoQbjmw7HPAckzF1Nrv2DhTyYhpKY7XSGXcQ59xEHWpijhmkgf7zI9QdUO2aQTy2+UfzG9OD50fqySuj/XXjFB8DXt6fsprVxMXNeaF6FUP67IxVPOBIMwrJ4sjEBNOrO1ok1Tob+bGBJMUi1mwEnvNyOydTx+E8H58LUEGgwD4Up5o+D956aYWE+7CMGDlzYVXxheORAKpBgVNsiupLR/5DabXRrhGy8VmvDgphYIupVV9nhvJMA6HjJcxo/16sGXuuF4z1Qri2VY7Qp1PkWhiLAHreH5t33jeoavjHhTxWm81DSGNwa1QoC4JoupWWUoFB1Xo88YvWFbqvjwOG6EQVhG5U0MKGFLXgYxcvOAPORNVgZK31vGI4swUzVY+EPpoKwtQLWNYl2o48M/UBcRX/C2DHTYr6ZPKHd5JOlRejnDzTaoLzGHrWoke5nvSJGdNMxIM8cM2BkCjfLGmBrlbtB3Z1HbWhQWdIlgn4hYsMnEuSxrxUiPQ+aGZ6+iyk/Gt0LaziYm//AXL89r2p44rLNpHo5pwztY6/pjfVZTEGFxMGgkzdwUt9T9Fa9pCxlnVSWcGDbBr3aldzq/QllmJWYcnJDY/0ngoOMG8aHOEn5Sfocl111wdtunrS6mN5jVpYZB4N/1b9p2EliffqJMKABQvyX1THIEy2Uu83jUqymB9mDxodvJzkSuiLxBf1gYxz355kOXRE2N9bQleBhNxr7nxCbAqu3Lkb5VYRpP7MmiJ0MxIE3IHQCaGSMtfQO6iGGHfKI7asRKxkVGnx2uyE2U4ow0ZIfbVjQZvUqWqILD00AIRXqRawCtuvs1UmAJY/F0YgPFEPu+9CqV5dLXUmOMSZYJGVmSZ9x0nWwSmgt09V2BwrhSgNvTpd53/CHDZoUym5JGegp7fgCXvQH+9UlPxJXAyxPxOZSvkRXR791l36hDPE1QOTm6TpvDkWaOIu/uvR16mcjnTAgMTbungQEDzqD8ygkSNaXcGFYokqdyB5lpj0Q59lDY+54OVGstGbx7ESt5+ww9dXjJa9qKgbNlq56O+eHYuomdkX1P/Q28ekYTYKHy6VlYzb6EI14Nvo0xCiC5t0in1uNTWuB0Z6dojCnju/vx+5MNT+ZI5grqAoi7TwG7OS6eCPKw5sFHqs6mcZsj+vlngcJ7RYemz2ozpqnFlCOrVgm0cAGjQWIDuPjpOC5BsIgsXs/BjUH4kfKCNZiXhrxGQcdunrj4rFCcv8h4IuGtrIE6W6AiA10iAOCVgFJr7TTBg2zr9oyLolX42WhikwcHMFK0LFwMkyPDBcDmdxAcWeEaYrqrFs/mEgV1e6q9iyE/E4ipvBkVt/8HTJfHaeXiqAxksp0VsGX7/BJbAiNWRN/rJFBrfrKOIB4Zj3ICPQBkuuIg3JsaXCQxUcOnWFncHPBa0p1zSDREW6EeQBTIUvmcMagoApS9+c6BxRrwNgb0l+0vgbI3tCd3KgHEUKocdrMhk4veJh8nFj46BxnsYb7LUSmgaM4eQRx72iEvJZPWzhxtRyJNCCSm7xhdH2EYnD91PmutTGL64Q+7Z0529SHMLqf68Fpu0ixG0QJt0F3UoblbaoNejyFJV/dWwZqnj6q7cSgUhEgWPozJU5hKB2NBQThw1L6Lym/hHZGRrOR4ocLfny0DxwdxvlYiYHoWVg5YUUDvKj5h18IDovlDb+m0PDhGjC0UAyf/nEDZchpdE+oGjpUHxFEERrmcF4RBDHGd57/qp0udmMupGXTj3VbRQ2cBT56JnPffNgHtalNtDVz2W4HIqJ6F+BUN/VIJzNcAH/D6LG+F1itU9wmxlR18kcUvMjUH8cl3soLTiZB/nqN5jOBfC/YqZOcRSFTQNUyOt7J3MqzZoK5Ri7sCR5B/lj7N7vthhDvT0Fxt4KM9HQ1kH+dt+vDn1wMDgef7kZLMcIcY9aPTp4yMhxsj05teXiwCKJm6CjFHKorvvJd5EsTHpE9K8PF9aHjB+1krNqYZoaEcSk3iREdXzIG6EKCWc9otguy+jgaIxCyK5TZMkf92HvQsAuWSQXC8zbJiiXomldSlkDYDYTcReayY8EmMvqHmd4Ac351FWQ7GBTjhbVcg9EVC7LTg7l4gPM+3m83OAsWCMDq38jrB8fUERtRR0NUhI04lIxP3OFqmGcyPAu3tX7egkM8kTr9NffxioMvkWdGY+NaAKuqhiSlFQ4DIAzgbliawZEiJJoKmk4ZsBeg1eGRLiK50dQdNgaUXG08+ql6wxGpTvqQioGMBqAB+TAP10/MBjJ12gWwzOHBnAGDaZ2oGGHE+76eQwiYtWHHpnRhmu0FZZ+dMXu/NqkSuAQPZgvrMGJvYt4yoHJcmIg5MiAtCu91mhQLcrGEjOLvjqIL/N3UNdin+sqq2TN7RKMMQpAyr6SKdNBdd/2/a3gg8mpx1eNFAelo3UHqnOa5nJM5HeCuV8+U0EzLU6eKWPuVJt0Q2ChLYEPpj0uzYGiw7UZAbjQwR2xsnE4hhb93mQM+AM1DUi+EMCNfIgs7d/Hf3Crym3xC2hOcGm1BOGwdXf4bSvgAgdv+LeMwE6v8pSpImcw9SjJMnpGADlOt4kDDJhUjHWxiFnro9kmi46VjH5TSaq5zmFZnMLEEzO+RWGndeoXwLMr3PYshLr2n6/9GjGJUDMho5XCY3mXzWA52ncXaj8e675+7mdv4NgwVXMD5YT7rZtDTQFNSwYsCQDWaKw35womynhFcEy1qC3CsjKIYQA9vYyG5g9ukl3G/7FUxTie0Wu6pARDOv5ssAIBBBSyD/noYDEzDo8Z9Aq5gPVJzehON3DK03MREiboisYjSdSXc2WcsgZQieHrZCx1ko9hxaVKKHHpsUL6QBXHA3ef2Wuie37GbtNJ34oPDvtJDQFEIj9V6cVCfjQ12LaDDpL4A5R6RyEG88gy4+6chS3j8J981thWcFe0+6GZcBallVL7dg+VX7x4LYMMhTMVinll3S8wMPFBsWFMdm0wDdBGPto+cBWnesEwDGBiFa45mtjviFLlEYIOOZrEOPmAk2kDzdjKmGXEyKu1LxU4WSWVt5qR7nk+s5C/mQ8RD/TVRskJhp6NfFb3yIIcrnLs4koKfqnDarMe3M+OOOibd4mIUukvdwheFBwuC66i2tzvGvKYfD9pQ/035DT7olNE9Ic1Jh+G6yDjulGk2RYr4O4yiqBzLwpDD4BFYT+wcNNnWjUNzHWLgAIqXqM+UzKkDBD8MIIwWdmxBm0LHGRMvOyAvynXKzEaspI4IRqXOcHU7mNbMGeWUCxoxyscG++D1Uy3cwFpGff8BSw37E4YnxelNWP0Szu4Uj08uhftJdREQpiPwqs8IOFs+rAmDWmOlRHrRp065oMnKTSEMIsWLwqaPLf5w9Co2CI7Rt7/SMUbyEAVhHEB9RI7VPTaM7YkaOACT1LFDM/UMr7YVRHzOWvtzHKMKn2s3pFpVtVq9zQEKqCRe3d+lB3Vo7yl5lmQyoI61WTT+iwHsLjBWiWsTpJLKmq13Ddre6+zxQJyYQJI6nijeLCGnc7F3ccwd4ztbNPMBlInOwpiN1lWB9xacU2SxAyZ5GbR+GYwAZLa4xlInf6nMSNt/FVbszyyNMM1JM+LOMSZi+ZwojWTylfPBYBeFuH7JYSjDfnoCqFyI351UJvxtchBCwtxm7Ercqp5jj7pQzV7AiGl6k7Nf3wGQpTZhgMHpV8Mwz4/VITuOqMNwgMu3MubD6zG6pR4sF34N9rH7f4JWbegAsUKaTT+T/+cpliZ4WwwAXjVQWbVTsIGckWLOGzJ7hbwntas+apgDBjfAmWyIOso36eH4tPFjK2f/Z2cZMt/9V2OJCTR8UWBTJ8Y0WQVcsgIljIE7DkUBJ4IstgK+4vWGfMeagmt+xZl3gptkoHpwBuWuuUEdgIDJUSuCr6AR6MTXF0v5x/tMM35Q3CgwA4uqxnCY92E81udx6Rl1TRQ2k6ONuCxpsDtCqaDxrSuJgD8iqi2UxCJf4tgYtoms0VkY2Ylc9riTS26gFhZUhiAUIgoW90yUxWS1Xn1qbAJDzy8W+L8Wvp+ZVTTrrrHifP38BJJ6TpWkUiNeXY1NM5Ej4jjBeXhK1/sdOZsDmk6KP50DQ4USZ++5t9xCla7Le+IeCktpuFrdmoe3oA/Fz2wonYlmZM2y5CM6VpAdpS0K7LlP7yDlHzfG2FEHv2hApAxZ00Sj0GiX7W8ZTgcFfPN/Cx0SEb1jJVTIkPgK5+1b1CUSeWUNEgYgj2g3/7Z4icDVDGft4k+dOOTrkTIaAg14RJh/BDxCmrTYsCoeSL3ggIpETeeACkQ+B7HDnnQAl48vOycc24daLQuldXQ2QM6T+RJyRR0mVqLPwewSBeBhJb1IyB2A4tp9sv0uv4nmX52jI0A1MOmy/YmcRgQCHoZSyKziuQX+eoCn85jWvwz3P3n+ayXbThZMDW/C13E5InhoNC6DW3UUeAVsOAe2/ktJ/Q6o1hM8GU2/7748jFzZqjpa+k1fNRT3o6BowFi6Tj/uSGxzMRnOlYcZ3AChQVD2MD+LQK+O7WI3KVVJZuzAadAeWZTfOcidoAzcLjW9H6kVqz9SIxAwCqo5xF+VJsTLwfE4ZOQY2RIl8Zi2yNBS+PY+Jha4vFaD6m2kBkS7/2HGW22Pg2uVTndSWhrqrgp4KJgcuqOEV01dfB+HPrUaDMgHHI+ZL3i1EgzMseVNe9TuG43lQPZoh3aAHKdToslGWuiGWEXktFOW0xxRMqkNiYq96kM3xOaSi8xm0bsNj2JXC23txLeZkeNWYZwWCvAYNqmlxzFsZiRpb01FbNAB/XXdCGMgoUHRq9/WkQ9kluf2d58vYh18KUlnOQAsm9XHP+BqUzqonpM51BAQuFqfaj4RBwD+cBOPDrqnjPume8LbG0HvKp7yhIix74G9bS9gdsAJ2yMJKj/IOp39rua+99jHF0sFqpwA07X0bc89IGOv3Sm0EPFQ9JgnXyFxwlt/HGs+GwT0xjAJNi6dH+i4DXvJBw57MAKBOA61T9oVtvmwKqpGRe0jPJmx1GnGlcdBNbkw50Q3ZgBbPzBipLETZAQTGpDKodt73O8fGPgrwV4crj+nmB8wxpMCvHwiVFA2u8xQvlzOtLL67ydO5A+Zd52n8hX/WYSZlP5GQrQWVqeGM9sxe7ZgA7f51AbsirCskVVq7SISOPqCpbN4hEVhhT8KoscA/DkarSHNfQNEoGrU1pM3f242xMgzgQb90/ThVS7+LZZBU+yWYYS4KqPFkVxT/RC9BZ579hJIWpKzsJBeLxyzGkI3keglZWohZe35wRPhmhuAYatJ/K1WEQSfzIleNkTeVAie4t0azp9kPiq9hpUaoOMdowb1YWEB19UaBfsrV417+0t2e09KxGNQj4A14zSjOA4vMjxHlxx3WfeYpwuDU7wxN7EX0+AgCY9zk1SaJIDHagjMIqqkRZCmyK7CDgItEsneC9OEXoWnUGrnLLqDHWmFsTVDStd9hmPtbqIUDt3wAfRmDOfTebW/TjlbSZrZjQwAEcyZq6wEdL7uQPNUXvqExpS3h1MVw9HF6vsgFqz+2hO0ki0nxcIMiwWXPqp/dIcz+AN7GYLDsTaKGNtVdPgrFMcIRzLDlG2iy+IMZXWkJdzh+B6P1xWZc4qbL60dD7RI5tQzcQo6QMVNc/a1zMmaDpe5slHtrobkCkLqADVmMnJito6g5C4XPArdJLycQ4oCEgq3+sNXAAxuFh1RhNWEbJb6pZJdFMtPWdgwYYPj1a3ucLStz7/k0lppzzZys8YQDgdDaTTcdrFkeAU4LBhPI2CIRINggyn7sbC23Oa3maUHWbtArtFglgb7qP/x5t4rSPPnuWREtYvv0s52suyhhY1bqfrykejwE96g2yHTkQ5ofoxxDB+D+B2w9EufOqdPOLLURaMULd4vAM5/NeGSQsaP973uArzvq1mszg+ycJ+fyXgOqWDm1gooEW+yz7nOB2mmIhMGPBXdC7d74Og7gftMKkJ6mjkCmjOjABTT4tfZyDPfylhOBuPxYQGAvQi7A+KQxb+RLWgUuZm1HKAtpMbzQS4N0kdEaPRoAV13ebJD9RHKWRHfUYGwWyl4jz8rIc4VK8T1MSR1OeMYyMJqYZwEeVDsFCrn628dSHyqcTyjEgLwLs5NFI50prII2nWiJo99OxKQBkkFOzHQLAWF0J5VhuS770QyVW97+jQFiTjUxlb02XP9HOg4iE+oRWIiirSRMyRwjfh8p7HoY/yQYl0+FQ6ldEqymcYZfg8TtWJWL9GY6zG3P3BELJJPRIPvcoHNoPBRWkj4slzPl+1ko5Y/QcPkSb/FLKEILusiMknXEZy0JaEd1RUug8gd007YcfJdLplzRWyXXJibyd1YdFxFUpWAOcxaHYw+RCPQZQ7jijPU1lSRudYsJpRJLOU92mLthxkq28YFs+2eGHmQJYeR6Zl30EbJebyTcqq1cnPGmMR/KeVS47T8kOee0VrPUbz2SF7UUfe52Jh1pGMIl9hTlPnRy24ppJyYQwe4lz9MxbEQ30YqqR6oCt3yijQfAw1sH4I38JEyMlO08bbBBky3GzoV6tiohfG50Ap5PMoWFXj33mknNzRECJS4v53uMIqBTIlNaVOEhrsKWoUi51OqSmZGgHg/JerXcmHEsCyU6rAVhLcuaIFO2LLcdtBrUnDdwEow7ysMVPhQxcjL6HE7lPvB42lCZOgf2+n4Z8iF/3DpGphm2EZ9DLwHeAeJUyuRDqtNDbd60jB1ZPUPjcwhDtBwe+zY0+kKEAzBVkifHoOVNOAZBfuUUymORufr1qxbgU89fivTPA/eeAxNVxE7xQLJmUnLMnb73ph4aN0kGJVitgFosiY58a45zOLSHkDANfjqkF2KLpaAUf4e5w7WsfLQQEe33JZAo1VXl6/m7k7gH8zQfBzucCIEGoXrkTaNWvucdGGP92vU2H4pmNFbeCI4owTxcZNRzY/ofCTMwJiIjQqQxXAgaCyOQhPtCm4VcPCZQ9UpCLCGUcoXQDZgKgu6R6yl4YR0ThJMaK2Ks21qZdleZI4uC4+7z2e1F2SE7hWJLN+a0+Hs4ElSatNbMzQF76dAEcJdjmBHkChspGx5RehI5Lq+84kmw8bzHlMi4R2YbVc8PYsDAPbaNOksllE7WmkCzIHsnkF1WlmM8dkAR0feg7sDQ2sIoMjCE9OZNIc85XDDQUu4uijdQDZgTa4t1w8uxbG04BkjGPKpAczjnyavHsXKPo3xIVxepHocXWyU2ip5J6df/2OXidBWmYU4SKHtdX9rJeQN4rWUFx3LaU3tFcZL4CDSvjTGjm+mYbpXBGlfyaxqLL6FkHvR0eG5IyDkyCTWSebQEWJTVfFF3mF7CRQRRiFTDEq6mlKH/Cbh5IJ9p21aiXdbYpUYHIRzJ9jB9Ohyd0YtEuVHWKTBhaV3T2eCMFX/0Niq0v0kYBGQkicZcFupEiGOWAH75Ehn9ib8A1OwEZp0yFXEe6XBpyHfiTCPp3DB7173IkKRkDsaBQmWZjbo9Az5Iy6p59a1DUfQOa1OKPCufN9Z8vSXC6mICDuuG2tb8NgyjPxOakiVtHqS4SGejJu+7tPEzfBljDHjLvsrs4HGUTK2mAz2BbYEgoTwYl0H4ipAVab8ddGQP1MOw5BPESfTzVzQ7XeO4qzcCzafAutd3rN4pjz0KWAGBHij3kd/EWXzVUpJ3YG+BJFosmcg1Y5hSRd/OPL1IAX6IIO4TuihRUzGQuYpl4LUqgyo7EiWhqlDdgi13dopyNMZhZkF6CsfZ6zlwiSLFd2DvM2ELfBySMXOI5zay/OG2tZFf1cOEcUms78yFQ0YfGByw04SLYaCcdKkTzQhjG0wUDpf0txKVesyhC9WinNyKyidy0PvhJo+fwsTCHNDLY/swlDUNPPGp9I4MUV9I/VVFbwpvfnD2xhdDonulKSnOhXNsCV4ddsFBB9tK5gizpDKsRD4JMPvCaOUOgyBoNSS34o89r2STy/r7QOup1fGlvxi/ke1NJjMte0ab+1rjWmwuYz5ByFAeWdhrP6gec3/ctopDA5k/2PnQTLuAYLoGMIaXC5/UtoTjrmJkCT9fhxIrqcx2YVkhhSFBTLnEHzK2Agw8n7hwyGgybAy8GOweX55bRDtTAUNR+jLzn4YFY0GWWML4zV1KIpJKHYgoS1tEf4HLR8SK6wWj/8WVYQs8obYoPyxpoR7scFv71p5aH4yEkxW0/zqwj3LqYF8Ps+SC856gB77LpwTp2eKc1raO8QNwaJZijICVvoG6ENyZcLsxwSkn20H25D24E+f8nZ38jvTCH72ha6rFgbvduMtGjg28n0NrbmSmUZBh4JzyGf6mU1r9GDF6O40LGm7tfiSaouayiNiO3QqUjWnOTWN/7TvAQRjn7QJJb2LgXnJC9m+ux4JpyA9Ym4Yrmng8JQkb23ho2T1k0nzZvJkf1q0LB7aKgEAs84jnr3pq6tyr0Qc064uqKhGq6dkNHqngcgpUg58rUANwpHC5HJxgCYMnuZ40EvAmYJfR88Ms/KpFn5ZokfqRHIejSSdds6k68pIuiqEEMeDrWtgEh5Ce5w/evv0qDQa7nN0yHE51+SmUSBwZmkYYOQe7d+tICxltaMqB1aadRx1IVJhezBwTjOXmV6VTb9fBzGkPiipMRwRgb8Rl/vIVqkY1bxp548gSigmYFy484p65HUSewYf8nyuEafwstDYSBLeixSpJ/Tbvsf2GK2kPaj/9qEEs19Dnkx3glkuKgjq1cBQLuLGdaQ0BTiDEiZLZespthUJbMyH4AUW/mLr8QbZ9P6bCq+DbsGnJGYbJDBSa2gWAB2ccQS9Pg7dA/XZVXCOWoSETB4pelJDkOnk3404k65iGyqHbDu+0wY87BC8zNC/fyFjoSWl6RiPAWC6jcU5uTP2BnY0xENHSKNG5wC+gJX19bLvjj2hkZU20Itai0BkrqbGJNERGFigbelCfQs9W+hjqlNcfh4pXudcepD+W93OMeIGh5DPPuRwkYeipdpTyiAYXIKYa2tb0Ib+tRG5EauDr4KIVCqc/FPr7T53XYpQejdM06gkgMwUdEA5TrfN6bSq8vauXMgeOKrh5QMLRDyPwdJ1vkCP4lqlhW37CBncc8zpdRaUoVSKjEZoI20gDjS6pWfDpkrpBiSQbOu8alnGe3f01Dwa5UzAxDr/lD6Z/HBSNu6KYxbqRfURRiHGFV/ut2m3TUO3s/hA/dw3IDDhSOJ9RRkYEWFvhl17WoM9BgJJ5erlw+jYBMHSPi+TwABGAGIawlE/PxuMrh0T3QeN0OXleaPh8A8NxWDKItpRN9p0Fx8fxbBzD5jPXQ4BAIhuwDxwyCGm/xTriAyzTRGxJ+wD68rSY9vae4wihXVoHUKYQxoleGfTlfSuJrbRrG3Fz0UsMLwPg3I7T39EcEpV66QgevY9IPMdDFuXPArAIQcxjJs0TnvbKCHMMX8cPF/1Vwf75npoci1kWjszyxio1zQk3nImFyPUcd1ce40Mn0Epl/i5sCIs5xr8oGsQwa/Acs6YdcXF3RMV6PRdFMxmbcH4/M2AL8HN9GZfo2BvzrzBu9BjsxC6yQBp8WqNmaxuxwM7hgIxap4sBZUrScaBkbqLy/Q0JUkMbg3+OKAwjm4cAyOz/Hayr4cMsagZLDUMxd4Q5Kxpw2wUkFqiLsMvMVkU6ZIwSOCi5RmiKMUP0sXKAqwZYXHfad6X9fiiXjZ+aEdB0feQomRgGf13bztAkVRwBUb+dlZ3QTXLGW692raeB6vazjn68TJesXUQm3nEg06BMRQYNwKuB4EKtIF7UHN7lOVzznCbNClO62ErlMN2hAoIMapEmeKWpjNCsMCUWWQWVhOhNUFc8CTMICb06s4QUW9l4VayxR2L8GHCbDtJ6Lsrvi8Xs+JPM7KyNBh1ByhMWA9q+yOSf6i8GHKOc3uzSyP6hEqDs2OyKMblkeTuYKJaYddJlHQctoTymsuSfsg1nOt/Ww/b5D891B+vc/CEgLwbvPW8tzts3hTgtQNkldRp4bm2CJPceLbv2Obcs2fCX4i5GrhuMMUupjW4sPX81PoDnG0aTlQdaAqz55QT3zeN6IyhDGXlEXeaDJcfiqy1IVTYPPYBD4IhTQAf6B/clhrUgyVdRGlUjuGIjFHS23Mv+9BP88EHMhuUwbs/AQa8T/oDx31GVeJl1diBLvuikW6b+0R4iBcGNpIJxiNI+YJj3Q5A+Cu7ssVaID0oszKyMIapURpzdDVSuxkDcBk8rz6LvaIRY1nO1XyGWA5lrtMd9m4KcQ/EZ1dBLgcO+Mn9kgtHUN9oiGycl1Bms7qhRSk5U/xxFzWWSwwxl4U3zLtXgRamxpD1FVSycgIZjmMR2RbxQgyMiKEeBiuaaBw/nwPrZmXNuqtAimWMX0MTn+zFI33ulPBcwwHGJzN4aE3nF3lHqdoKRo6vqfbYmREoqc8PMAUblWUc1SdRdEA0mbKEXvLXzBXpwF7J5g5ubMiwnk8LYTfLYyGqWNcRDOrEkKKhdOA3SgjhWWjxMHMeQgcGgS0P2rIoGlLX+GxxI8E6HhzcT/IAdR42WR24C3iiy7Fkvpx4jbENPegKnLz/XOFO6muUAm/YTs/UgunML7XkEnfuoYBgZmb2TV4TRGHlL0Q/VV2WFriDOwABn0k+xT9HfGh4R0IubkngxdH7FmFNBUOTbAUfsYCFwsZHjzmjTPItj0VkO4cvP/7HYUST61IfZDkEp4Id9pd3nFHG8PiNa8qS+CwQqMcQtI1gF6yC+/pdAjXNgbB09cshD21muV4cjYz6dIn5R281J+JBxgjambb9DAMju77cMETrYLXWtVtnGiA1WMaymmlZRVgP1ONiHBxQxwyir90yZqFlajm6JrjGA/xxw+sxUzEKXiqfh+/hqfzDHavHYKg1sM8zZ/jXumTwejH0kAkFi6S049ZZxRTFmKwqw/VO4lotzLJ0BDiuZZBYzGRmHAyxy4mz0RHRFkUMo2VST0RpYj6mRWyRKkJulDyU0fQa0vBLgA0aZtU0yQgnLlnb5lzHzx58nXd6C6spTrBXPes1kMSwtRKlKj+DoTyL4tcPoY8jp6gofNhoG2m1lxliTHwREv8ZhCpmV1qUDwM/X6wzZbTRqZRyyv9T1Moy+JqkH4QlaTkoZOCcuh7Q8IH158fe4CZbh9cfekYJKIvLwcStmWkAWDNjibO3kJkfwDeed+7q9ltwWCV2F0ik2i179a+0lKJ9xoySruQa+qP+FGheA8IceomwS1i6d2N8HkEwX4HGe7I/0/48VHqsIhJfVs7k5oIMKFZpLNmcn5MJSE3MwFSyxDTLnjQCZHxNt2asCB76vNAwofEfeF/Z73iGW99nE8CZQcZWSPsuZTYjuuFMAmeTiep/YNV1Ky+zoI4sAipSsLqBqy3ub4/8EXRpxmeWxSmxp1Be/T7km0N/gFW4vmO2JtLmIYN50M/zTQ3b2mQcv96ZMCfYC7RGFN4K/6kcCQiTRJ49TmOQsYnAKPUu/KnF9BhIIhjtagA0H/deh2A1cQmdJzqjOyPF55p/lfxj/AVdfOx7O6AFGc8n9DUwaO7HHQVJhx7ESrMhWCK0lX4wtTjfdhhIYCW4ILvDtBCMhVqEjIZNRYFnTI4Kyr1vlpUJHhwIfzGdM0f8Pz1aHlZbogBKq6fLKPcWHayGy+VE5CO7ciYPQ9xltWIwWqHJKGrKRpcotnGWIGZ+ijEPXGOiE6BCqIndlpQNgYSObgWQNdj9cioqLQ2a2qwhMGGBTVuclXd3Byog4zMF1aSV0sZCq09PgwUhSqeIxlpwhwiS6o383xZ8QN1D4pRg4Z8hhQjC0hJRhCAGSC9wjbxbVNiNrLkbxQcqR7sg+mZRuOVyEI8y5JDCsDEuKZ2eyKclYYiJ4Kloc8IBrQtx9Ify94BpSG5vHIp7wwR7pMToBs73jbvTwND4Vay2Sh0s8MGOkYFNw0wouDUmPR5R9dDX2LPkR5hAzeTGYrSAE+sg7MlHXGuBbMDpcwZoLUaGlDCq2YXh8Z2hQmIOZmkYV9VeO5zOHPWdRRLw9QD60cjs1BN7NxzfjZEwNCOyoedEv33STpQj2pAkEMoawPFSwkL3paS9FQLMe+ZVssc4cxLIZEBFXaG3Ykl2nC6hxnVL6ZqzlQgSMC2oFtH83+nrAniSjeiW0dLtgKkdy1xonXfoKWNh13jVwKyVZZrtvjnAtDLeoR1SRokG+FAxsQBEOhl1BkANtdj1MccgAa0z9I9XbnFoLPzWTIDVrwRTR2+XNm8ZWilnvzxcU2JNtwW9T4zmjdvxvJiUfohUfGsVa4z5pg4dKvRJh2217kNPdeIbBEz04xIkY8jPs1j9KqkYOU9Yw6bLUYok5WgccuzVHXnF7AiWwYA4czn9EDRi4oHtd18xXvAZl6CeFIMbaWUou5o1c372xD+z0JvHHj4ceDlfFXtdE4+Hs5vLicTGLkTDND158d2KOBAgFM52HbaiaUkJme7phI9Xak7cEGF1DACwD6kLbmOtbkCKJbfdeixTn8d0vAUv4dWuCLpvg5hujVATHN67xwIUYO3Mszs0KDeCjIHNNHP08TbrIyoc9PDhjvUSJj74aHlYpY5QlFZser7AA8IKVGEwYPQWoFFNGbj+nreK7AeJNFVxAQHJvDIseBDStEeW9QIURMOUDELq3xfXqZvPR7WrRFYxEkDB60aQlbgc7Ci7f4fegetM1FwymCnEdJKt2M0e/RSJrATTRfZn1wo3foZy/Twfb2Y35yDqJJQx9JbzFgl0ZXdJq0gYif7jRGiN4k8MCdEYz0q/M0LuJ1vo5eu6vBRXzPrwzpsrlIrwR5aBoCaQlc6ERJToOovpxGxOVhXMmE6hScTzNVL/o6hae+pkWdISb0Zbe0heo+gHXkupL5q9POGhiEYa0D7rcJclWTF0dEmUNWlX6oNC92VzDx94TZjzNAfdRNvaEHOO0AzIkiGb3Ocff7/s/0jbkY+oo8lyDHF/DAo1pJzpCHsZn1V9txvQIskXmh4duIqEg9PclhyKAdpxmboSmslrai/81mFkZ4mMkFHkKpQybfTbmFN+BYfrWfkNdPrVWiSHmNCuIspa+9WfpTdNi4LuxfYkcPgr/E3AoK5VFOeAAyt+WyIPKQNXjv+BgY+MW6+Ep4tjuHSYP1G+xocqN8I0kcaeCBkB1B3WVdZDBhsvf9ZSHRYqmO7R6njw8N8lCRzjFNazwNGAAycDN9ieDCoA3qUHNXxuS6cLpPGoQsVHOAS16mDKTmNygT79V+jjocv/WqKVYih7G2CXGHXpxKUtWeYYpGbGRtMTy9D/lGVq/M4BFG47ZsuWbkrc72apvDeDt6VUBvFTee4Yg0CN6vDI8IrPgG49BqAW4NLgW53UscN0bHSGGBRKoTC8CiBgMrMNfQk+LEr8/OGYe6gRGpuQCHvQoIBGN3zD4Q32bTiwx1HGd6RLwSB0nos9r0l6ikpX4oeRcWOTSc8+BQpR/MG2PkAlHlnGmIzGpwdEZ5HezQJzdIsjvV3u8O6OkHm4Z67Wu0AXYBpsAa1wnEcON+jM2t5E4DnP2K4aWOk6OyQs9bCyqUuPxQ4Vhba210KAzLDNv1VZU0uMNWA+SoCQPXR8VAaUFIZ64Lq03o+voy3zwU6sITacVRqr0h4vXoRggc4As1VpLNJGXmCG1iNDtvCCjdZ6UOERCPxx7ntJM0wNkhUXRkMvwyBEsKljOcYFQSXacjc8pWLVzNm/i+znwq7fHyAXWZvSMUpkXYnh2OkvJJEqbieWOTdAAv0duWLHXiQMBBUXEgct7u8dDAOyTXJhlnZaXlDX7yqJVc5cNjq9Ann0I/GVvEEH9vDpNDd3v4uEfLKfxThoFONsYaspbdHDG2I8DStVRXXPaedRM8kjxSIOaTBsUDx8o3oMyd7Bo9U/nFL/BpHqGyptzFjx6VQIJkkLm2mwk5X5h/1aljGNF683CJqd0i7Zex8+vmJADHHoE6bSmM8I9fEnFHcLl25kT1WfRV+hg05MEpoMVKKzfOsr7OH+7Vpx1IWWwmUsuEq5ozGGMmg4TYDcIREy/sciZjHEZ5kI83I7fJhjMBlQP/N1k+BJDttCUb4PFzMn6Ts8in0dXvckftXhOA5MIjiO9F0ittyHERQbwqgetGk0HB83RyP6j3z4x/nAY39wK69FUHxh5+DJ2UAOrPuyjWa4nA6JalvlOzPWrN3855tiSYS+Tn3JRa8ZzrSy6NCs7lgVDsvDFdEN/Dg9ADomkVgbGuoIyX81B0To9n/lVtOMSFGweRBGmOE+q30JISRm3+ryNqu9CXNd3fGLDN52zh17LzvPU24uaWDL0xNVoxWMkbF6GOIy6WsZyhHTf58RelazQzSxTtPOI9FCH9r6GECiGdl/zuZjQ11b6h9u2EowMSZouB7HuU5ZjnvalzWse8i4Ef0CO0rpYIhMtDqejseQ9FiGDST/mIO7sIZwxRVPPjF+xAI3+KuvKCGsT/zaM5X9obbP8w8rUp/jVi846auvZwmFY8jUdGKChu+kTnNQSxJajImNiBiLbhVCZtHVcVPba8aDGqPF+81oi3VI5LAPtj/cesTCP2rbLKEBH/BvUyb0aNmJyTgCaaq1UVUT8CQYvZRayEob7q4zWBfliRQ5W6FeRw8seyVfZ6nhRQHb/IKMN6CzzS+0mdDFP1DCebtKHLSY9aSgki4gKCcICbVx/o6XMzt08BV5HHQ0Q+fnBil22rCIRAlHSJFFR8KLbWpniVz4U5giDfftafxM3haMXxoLmzUVNmV2Xk553vZOOujnlJOUXFbyvwU78mPxAs4et5bAf9jO+KXs8hs6JD52svALxvJo3VAccrxqYPh8TOL/NUz38eoC0PY8x7Y35d+N0PTjWjIr8WMiDmsDGQZe+7F5aYbfZxgg8OzdUw7/CaP63TnIiajqQxuuQGkecEjl2rbplOEawTXNICaUJPAb7rnkmYdVegnbEJOFQYmG10kHkzsS2fJqVFyXd4SzHOgBh6aJNm5oDF/9ggR61LN9HAJNgTdMdYd0U+IWq3+BAVYp+QDiYMzceKBRWPnc6sTwizuvlW3QjoMr5tzhUVIJiao+2q8iFRGDx8CF1dHbpeNKNgL98bICG8YqYUaOI51Vs2WRZbczwqIIbLfbXYaoGZ7xHUVYCBJElNfHZNJwjdxo2tNg1wgzPUb7shd/8DLoarLIrHEWgPACHsgUIV26R4UPoDMU2kbdAk4VCGRHPTnamOiHhL5Xvt+sIVzMgAogMIQSdmtowkjiCPRHFyShdGUkPGMID8agnaWxxKYrtm+8Lm1UUxT+UMb9flSQkFcpJvjA+E8KEcWIywCRizD1ITxCGPSEAO7fO4ndcKRki+iZNdYTsJAzvJxOC8D3GDwx3BsUOlxsIBrhMYnOcfGauvpDzPUDR9LY0+Jcj2UCfxzbRDfIMQMoZkcwuD0NH6uMVVGjMYMx2No6UgeuDYyYg4OZgST4kgGsBmYn0nBp13hTcIgLDXT4jRE1UlPJMzSnjuQHccO3pXiCRtQDQQFLbgbkqy7qdA4BRX5yrIFFg7hSP7LJPYDMzkmltHTCDrG0o1UecGBmrRCdM4WkKwtGySawMs4AqeJ8oX9oBK7okh+S4EKR6nDvfidFwtTksDXbmoxy+fy0ErO0EekAKI9roajeUSOBSGTW6ocZ0eZ3Io3sJLOqJYB9qOgiIhVh8h+TUupijgMTp3IITeRDhvspA4lUo2Ojkg2BMnodXoxECe9lPH5pDG0jeOIkKo+ZnSbyGsxC5mXX58KOr5wd9Bhy2aBp49ZcMDLnAACGOXZvgqgQA1oqiY1SBrODeITF9hL2RBCenbdSO7uxKMdclT4CNeqi7GwEaMam1uH3kIceUrlEEE3QtU67UNWbTs/QpxqynnYHap9fOVCz8leIHGG7fjMdZPGVIZKcaCWZAt4EwByAY7Xlo1Chi+4yWWZvID7A7+Armf1z6PQ4w3MgpKyupleccJUmqa5nIBc0sbh0IAwQrKUPYgYQQK4+sh2Bdo5n1zjGVflkwLhbK0DnPgPNe5+4RYee7fI+R1kKaFjfggj2HG5rLzPsN4iZAy0aFCq9zcC4lzpxZPUQCGyvQaQHCyzDbwvaXhX27y245wtCrvcYtyxXNEpgD6haGYQr6H5eCN6HT4YvhmRS1pyl4EUy192MsYor3ILhgDJQb7lYFk6srD/LCWULkZ/+ag0aVkc8E23O5cSqZSReWxhalNmXjRLHsesyxcIZUTFg1A/ikxG0cIaDNeRqkQwyjX0YYcN7xMN+iNdj4zvAKoEL90afHPR+Eoojna5RgBmEY+XtRdmH7tlI4KOc9hm0pKZmrZb7UhKtULOGzuA1XaoO1mxDWyLKoeEgOrhsLINoM6xrXXQQRx9dumhkk02GR2Cvb0HX5hhlMAO+LEALnP1xkpEA9E8guwtvJe7kIuhPx+Dy6IZKVYnbIfNdxws0ZovnHbH9Ashy7qXfHKjecUoBfje9YZJlnmfgxa4cFJ4hgBFEH44oq48AjLWjOWWS9UNEAxylDyfXFAoxOAIngMGq4oYJyjwFzufV035ayRKxHDhgBQudbwhyPP50szXAF70kCpT/1WYnt3TbeI2RPbMZqHz/tvHmmrZU6yPsfDYmMUKQDEVNCHVUVCBs+wtyFLmSxzV6U6q/QjckKkrviwocIFVpF9z5/JeeOA6gspddBSnR8bPT5p4u3njFcHJhkDCA2leC37Hz+Fyre/bWzCQUdM6TlVC4vriD4ertjXUp8PWB2MD2EI2GFARyju1bDXe3QC5FuI/ZFeuxDOs3TgS0U5ioi5PGikpuQy8I5O2ZNqywilYoc7uduI1266HmO6cwuucd0sUAFDFg5aXCmEFHMxhChVxvH7hRntm4CFNWi4WG1LXZElXyKNqIqNn7KgAjnjOnlBPT/KQbwZ9+CfV1BgV1tYxyC/dMmfV9PryJd8Qm73b9ZLgMkYSAXVPJ/Gpa89jxUeTflulU/avHsifOdJ4kM6uPy8rjPjj68kEQGHWT9uQwy+/ZaZQWYxJ6R7lX6DsoHT2jRbmenW1MVapfr2Yrh0SC5mnSE7+7UC1gUYEOAZV1DeAKqjENqNML9SM76w/KF7SPoiIR4eG5Yhkwyf0Gg9FYE6WjS+9TU9zOxXFXKP4KKi2KDoCxRDpI9mWEmezTasf2DpqyxzGNwxZhY75+bWC5vlAitLmpqRDhKgSvVrckIOGHI9UTmxIa35kimDFPUEIjD1OEMiZr0YamjLkGWc/A2XXYwBDi34Bl1oNbJQgYbYFw3bZcprlPBq1tvh+RmeHEOJn8AVY/roX6OgVNUuGVUDis1nbSnpB1Y5MyDTFJBPhG0e7R7IS54Mn2TR9eRzllTOZcYMVMptBoyeWhaNOjqRS5WDHoIrbS44dN8DL+9LAOFAfHtIKpD8SGMryYm/IBQBlfxagOBpB0dJzG9ryDkCxxDzZHOCGX1eIZ9PDfDUEDrXKOJ4agzexoXkPr7N25i1rg/aIz5PECgCqKKTfND2LwyL6NkL5cabBfhAUFIwj2+FIxEQbMvAgrByxAY2A24UxDcGl93ZxxTAhdmY3ZYu4yHoHqgQegrFVEO3QP5IQt+I/lb/9COICambycVBDupIeLikGPVJV94S8xcahumAjG6QPIVnhCbm4/qFW8F1MD9EigYyM8DkC+Teu3ZYwxysXW9AM3uf4fweJu7MrBmUGSzYOy7z3WmOQQqbPWAnB0IzYnlU5fjMB8UrCSFLe+FYcdMNuvLZxSa0XjcmO/qmPnqdSnxPtILzX1utI5Z75woHHwODYD+x5WYQ1mi4g+oEYa6xuBzUrrmMd3IZoL2mClY8RM7eMno/m7jelrYGiOx4XNaR11wjPZjFBD1dHd+gLjDbZeJtebzn7pIQuNBnT1xDeuf3ByGORsyl7aAyI+opxGtpab7GhdElIx3Ngxc9V4WuhphrF2J0cEJ//uMkL5ZJVeLkUPMcPSzgo+nNI8WSUC2oEWqYQSIC99yGrXZYXCed4S4HOAm40Vj0hY6II9h49dE+pQuRPiqUIWAy+4GeAqxPifK2nTD4NcV8lbhUDRsOCkAvFo3far7EgDRClSwUj4QhB1GU0/sGRT1gbFXkAzg8RQSkx3TxvgRWeXearrbK2+N4w/R7GGgliTXujpLCYUMI/qhLG2e5beuNNvDsODtrSiHUKpkHxAVoVvD1oto1gnqhrSTBOdvO1/2T8WXRrJ8tqEz7ks1nsKe1m5LUKjDpDzHmWBkBlFXdUPqdZ12QHGsKQ0jg4Sg0I4dDB/hs/heDeiySYVHMxJ5uwPImvHThUwaFiZm+Tfi+HAOfMGx7hYBHCk5kLhK/Ioak0kcWXBjXdBhxyZmklcsYB9q4CON6gbHDUpm+ILB0HKsVBKH4V7PSSLL05wLwYooyGf9nH3j9B6wNlRY5GjhlBkc/43avzAXeoFZNhwoAjxQ6iE08PA8SalotYbdWJGyG+AgiY6HrT8P3FICSh1myG/IoEhctP9zJPIiHIMvxxyA1EVzaBftRz7OBki+YOG1OU4ISMM3/uN94fiY3Dsb/DE/Qlw67kFU1bZgtKl0W5lmDM2C8VuL/kwDQ4Yi/kUhwcQOvv7ADzS4CQOX8F41GEFpJ9uk0jHBuxKWtRjgrXADN3V//0j0w2Cn7qRJowLPszdNIivyWh4aRCKgQYHGQh4Qk0B7yA1FYmPTDfBvCCNX60FHTgCI0boEDgbJawNVYwZQOw7OpvtprWKApyFVdbYVIr6WixNC2IShqOcs19D33WcM4bbxg+uUWqeDJLZzsoCzP3Iiz+o2ODya/zk5p03At2z0Nxg9B/FWziuGl/iHhju+CAID5xhViNP22/ippdxHUBkHQdC5iOiP3HJXlfc+KLnHBGh4Ksgil/XDpNUh8610GgNxXbubAgFZPc0pCNNdd80RnfRn//rDj0bV2Dnh11mDUJyVnQTt25j9aFhwoXpMp7lAKPt8rHNQoIv//3vQ9E1kMMfowYOcqmEWxUGZOHzg43c1zl+fWP8Xr/fEMg3oZnmpPPVE3ZvCELMURe7eh5wfSIYRb+Q9db8Tdq3asUqc9L/FMlORW3+bSe45Yn4miAVKFnRM/HbvVgSkgBRZZyzqa049kbdpwNUdG5c2ZrDjE8vQG3lVArK/7VdkHoM8loxDcMsqBwME/pgG3DlwYuQVPbmPMYfmBNx63GJ14IKP97H0Oe/3cg/iZhtxEoJliOFQCxxWEMZ03xRDqBalHo2OoEcTDjNFVA8XzY7Vib6INzWdtlA1RfEtfi1RS6ogvxlDUg4mag02bRaiFOpiZm1CAiTbb3PL8NwrI9r3Bv/wuz9ElxnNGUPGlqYIaT6ZhGdOAxTHzRjtcc03SjFCNt7Xx3G53G1jMpDe72hGsEMdlUk3MYe8yMxpcByUGXRMAk4pug98C6u9o3ZHZyjfQv9AOMBI3r9SI19COChDWvDvqnkQ4b5+quIuDciCEZ/X7zPan+Zpw9KKm01uxyhse6cvsg8iP8svwUZcAsAm5FWrv2jgPF1QZayYGxUGSK6Gz94qTo0qJ9iUuIDy6BSyTfnMLxy9mdc5Fp9gxKLfqUiUsZyLcnWse1hmwaRJMVXEoQ5qtCFU/wTuuXUukHWlYgbtiJPkiWfzEVYuPegpLl8yeYScjaHdHw4/h5MnOZAY1beKA1WfzAlDJMzlh8/9H/PuWk+ENNFywLuhlEP/HUOVN509G/cnpHew3FA1e428YmzF/QeshWWwP9xkbH93TsbirqkLOVZATggD6/W3IcM2jshhFbF5QKwJPqu0Kav5TZbC3pQ526MwPnAhKKTRgO6WNs2j2ANfk00/lGwQJKJMTJuXBGhm2Ek02IDGYjpUbOwz+I77BWMZIl9bcGKo120uo3SWCAkANkKEhsWonGj1iLxAer3y3bqMFRVsLBWvPxIore2O1TdPVxHvKPhX8qU/BsZm1eCwF8LginmLEUZDaPuPRpsxwEdFvj7mXt9kEE5Q/PHou1zGDECEkEtyy1Qaht385hjQzJg4WGsSBxOhF0jgOkDMBBjjfP75tA5RPz6UHXJANBDyj3e/5vFBNkpcPY63J+9HVUxWXwEbQc2vNYRUXbEwF4mowTAmgcaC0cghZ4sOajjMKPDnA1YWgIgfHvUKCB7OzLaBtTE5h+LVDDbcCeDpjregqp7MNfmyQWQD5/1N3wdrKSRHl0dD9uodqwSGBDVC18fhqU56F0hPen0wqiHqBtgBpcwtZsM6j/gbq1NKLj+c1L/Dy0LBC7oRGwOJQBl7A5SxRoUIF9akB8vBcotJJAQBSLh8PqKJLupdXbp////H1bADdUN7g74iiYUXY0Gal16uufdJtImyEqep/nronq1zaVpfpKupd7HaX5qHOmitI7z1FTpJFHbp3Ed5/1Um+cDOa7TB3oykIPovVz3cd439T7Xf1nmrW2s77JsqtZSXJb1CT23b9ms9GYgSC+dTkNBlU6obyDY+Upnc22lE3JsQ3UbnbR2OimATXJSl6UoXpEUxdDyGnLNhOLOOvNafkxmnZmsS37FKl6dM81WIGeYtihKVwGddVGUYdjNVKSje2mEYRjGDp33eZ5c7366Dou4xRhmTReStgNBkbcqSkd4S5i1KMnzusgK7KsdyMum/ESQhHHeZdZEL5YkjGXN5vuqqOR5by7tbMmreO825HlV07uuaRvnKRpBXjc1Tdc1bfMebDTNW9Z23WezbzSOo9jXzex51+Vo5otv3DRVlI5AO6vV+Gorv3FVgPuLuyw9aWsFKOWzAHMDAAjDUBTHKupP/i/qsHK98Wd+/cxmLrnrzjvnMGerueWlvpjsl+ddnpdpUre1bmBzNVrvmOex7q1ooqKKcayZ1fIH6hqWUZlDENc1Xt4cghzswlfvFQVdt1JKb7feqsL2frB2r3vRez0OtnUdtm3YzlrnBmLXBoK2Ytd+39Y1Hghe0GumnRv+QPC6Jq3Xw2ZtMIBdluRI6tGSlryjmP8WSzFz+0WRc7rrSDJV5CJzR0aLDB8/acfM9yfFUMQ2/GKtI8/XliKzbSbp3/3bPM/D0/L69znWpz2rOx/Yr2vDlk5sWVYHNwxf2NXxnPY+27G8bVtOjzQNP7737dprq3asvu05n271rWP7Abe117erdq6+6adzsMvBtsvR3aO3g2Fae5aFd6YdcF8Hu65asQtiuzPNwSzMsTbrupl1tnWijV33Ws+6HJvZrk13f87N5pxmfawNY1hHFrMuZ95nmuZ8Ls+yUYSxbmF6Oh+e+G51VgzPzepWs/uyLM+pddb64GtfV9dzZrxhq1kHc2rl2L0anbbWWnNuIMiyLn1vxtPrD5/3wU2D79y6FdmnwZN9eNNA4DTn1i2nX5dl7b56d/ee8/M8b/M878MwvOfGvH7ORS6GeNxZM2Kp/w7FP9qw5l3J8OLczC41dvbpOhIHTtI0OY1tpInzOMniPnHcxHHd4/tzm+7zPF/N6vM8rnos9917OI7qD/cTJHFVQ3EQBVI6gizsmZc6jhNF1WY183ZJgiIM67xpgrSOqAjDtlU9DX4eKnqepnvveZ62XZfV580T2pp29ckntU2nrKvf7+u67+u+7wJ9n71qKu/79F01+eOf3DRNb2bmAKrIxS/qr0l7uRhaMSQ13uX+IUlmEt+L/8j3FbHNodXc2n2zJS9jS6akpQ2ZWumn0NM0TcOn+0CN40AXeqDHuqx7reuZLIqCLk9V0KWTRVVV/iLs8bwUmqzMNZdTVvVB/Mkbi6Bomj7NcbvPiNNRFGGaR9sWcT4frXM+oUzTetPwr8OwaE6pQ/OBJKiBomhyPicATY66LK1Y/k1HsixHMmfG8s9kO+qRckt/xaPmV9+x3JWWVfPMiKIYVqYULSdHKiENJH7rxtEXRdaasA5zHKzOOl3YczlO5Di74g6KHKyxW4fNyIkqS5IEboA+fRyDcIRh2d5VfrCumgbqrm0b7PK7Xm9pa04XFkET8j5nV58ubV1Yv7yoYoy1zPq0rvI578beZ5rWzcz5nWlN66jvmdymvc40SsAGyJjSND6rlWlPbRro8W1dW7W+q0/gZ1UW3io7XbVPvct66t0FQZbytq7Kj7VNWwdVlX2sPecEgMnKq5hxtvZnrMWyas1FG5ZfpCIlGYr/mMmqExKLSOnWufrNqnTWld5507Ku0yon52v15iEM7LSda6+02jLIbu6LINtl1Xbx54k8aLIur1183us70PuqXt99VuddEOcX9DjXnBnYbZ/nK633bcCtA7fNcnJzQfNurz3OlV1XYzUGds9zTRN3NZyXTRx4XeC388V5HHd94MdxnGbZNXXfdfOXcd43UTtBbpqch+H7eZSE6fThubEPzK4J4pzCMi67Ot6dAkGqS3iS9J2orsM6z7JdczmSe4vlWEktfpH8ZKnzeMMf6nAMMRct/eEYimO4MZPLvMfP6f2YtBnbvPGjdc4b7+exkL4a3/1AERRFXeo2kpqGsgFwo6FnmiinofDzTJ2aE0dT11nW1FHUdZblKQpjyx3HU5N3HmdVF8Sj3lXV5U3HMO3CrqvijmNZ/tIoy1P++raN+kCKs03TMo2aG7htWM9s2zQGcMuxLD+zy5FnsrRkyWvJf1nqzPCwrFjUZC25Di+lmKm8XhqS5HiZ8mNxM+UPGQYzdvw1a+bW0m7O926c3p3GsTZM4s6zsc3i+3mszXK6tWES1mWbcmpvytqY5PDNne1gTbcyasouqekTJTkO375pmm05HPPVfJpnonrTuZVh3ZGkTvWpS5KTbdncwKyanKZvGyZJPYOiSLOk3swpZZk1gRumRZGGdc3jDtVsILhlWsRlWEP5zDasyzJMa/jEKKoDvTm5j/tAp7EeDgSzbXUa5v/DPzKkuPm+mtrx2vsZ5terbSXDem0mmX/pJWkTcRw1fvINbrz309Q8HvOTnzAsAzM/eT9xTLPmoTLvsZyriXtrorSZcqYmjqupspq8aYjSydogx+F8orShdIcopnTvHIVp15FDH8+TIkxpmudJEqbUoU7vXIQphygpws7EkSR13zWdKV0SxlfXRdd1dZHDJ8eRfx4A4chLXu7LiJzMZDnuEDMkie9Yb1hihnKLSTqGXMS0LO9IlpthmMjTtGhWz15rvRtdAWu5dWi9nFfuZAK4VseZkJZxijnEcQLccTiOYw7NyW0BL7DnhDh1aNZgx8GeRg7NuKzzljYzLssyBHnQavIzJ8XYY48ADwBlOWMIZ+2z7no6Jn1X5r2f1vdAlnVdUPZUjyRVH3RZj9WnT+q9mipK4D59qiYqgiYqigDUkGJu66dZtJSLuFYya0xSfhnN0DGX2+Z9GZurHjemzBZvZkYrckuZirnldt+7s6qy+OYY5hvvgiDvdFbT3AqCHu+vdSz/cOuZj3c9+z6WlV0Wdyr/OFbzOM7Gj/NwD7Meq+L8Vpn1NBa3nWNZ1pNz1CtL+6pv2l0YpmlTZ1nVdl1alk3a5Dhz07SXJN9l09O0CfO6LKs2buum7vLXdffcIm7bPu5YqsucyOkf6H1UV0XVxc4GQXDeubduYgD5lyHPmNuRhyP/jHhtqDPnO+exjiEl+R4tHemuvMy/rPxXDewuaWII0pyvy3zWZdpn2msaxC+fSV53h3fP68xnhzeZ5rX3uGt+b03rvMmy/eSpT96zD8v9A7+p6T6Drg/CGIY9+Xk6z9pEod5Q2mggdE1XtrGrd2jqwK873/dhG7u0SZrT130a1GA+XVp1UZLWUdynTVDTYNrUQP3Z11V9ncVtG3R1s5ImpDl8Qnya03Vx2+Zl89I+rU9oTkj6tg2akNSBUtOvroOwBoITBIIShyTeAKgjF3FY8lLcYrk1F//X3HLGWr6xzmPG+OOxZkpqBoeU2YxmyvstrTrrrLm6fVWtY+8lZWlyJMlLV3U50r3W5bkJSfdeqcIZ5E3p4sx7Nud5/eOg27ProlRzYPdxGHQvhnXZ56fscJX3OgjDt/J6l00YxmytjveBm6Zl1ESpJHHgxs1vozZwV9SUZTjD2ZZ103ybRCevgxmmUVVnFOV9lDZRFPdViZs0jlKJ+7bP2d+3HY63eEPOeab189DSvK0uGc5Hy5kfUnJbi2uJdx0xzyXGmRSzrXfqPEotjfFmWZu7L7s6fnEYV55Z24e13ntz3ne77/pba9e18u6rTb2+aSjt+7TU1NpcazvX5dQmkjApcjpvkijKqb2pDoZhUdNUb/VO9aZTPaoNBj3b8ddx7uV64zhXc9N2ncrCpnyd7tNmBEHShDk3gqJpwjBn+rQ5OdOnzW1yHK7T5sdxnzY1HpZjOZblqMmQ3Jy0m/k5xJZTXa24+efjzpb/H4bb8nwpzxzfkYqU3jJfi+14K2XqtuP9jK37Ug+GPZfFH4zz/TzOdTn+4tOF8euvacKeacL3Ztk0PVd2TY/DsWVhy6IeK3NnT37aeE8bT3djD+Q8UxZpmkZp0eNoWkfbcaY9XZ6k9TRt6qKsPGE6cZHW03Rhz3N5a+PJmjynOW9tyqKy7KF8vrJs4tza08Vll7X95taucrVdE3VR029VNeHGwR5qXtvmVAZyHthNjvNAzuOy3rs2OU7rHjd35jmP2wBQnm8ZMuOIP2aq+MO7MRYrvfVrzYyc4ZgpL5MtpfQzmmEq35Sx9TceBYnn9or15lrgBsiY4n3trLjvbrvG2T5QrdbuUX0s53a7nWsrJE0VVeuFGmsfey+K4hRf6D7RRWVOUc5jVRjnXIdea+LTA13I0jgKsrQus95vGBewnWU5vssErveaBlKf5rUtm7wpb2CleWAm9Sx9YKMxitaRpKM4lrUMuRhabW+93/4wrIzI7w9veHHVuLxZWybMjM7MyPDKb0hL0pCtpCtvGoc3ufJ6LdeSvtdCtkq6RlHFWMOlXqPrwVDelPZkXSOommq9UI62qdmmybKmrk0OFPXnqpzqiXZ0cd+UXb1fW9czF7Addm2s2wQuOHVf5WEY1/GP4zjP2zrQ4RqvdIfkWBmtxZARqWUwHsXxM3akI+bMvUze2jK/Zsbaf+sYm9wh3uRIhroyoi0vJy+Dc4A6Z9VpFZZwB+JanafSuioAgpLW2VmlOjveSXR6NK2rJMepFnOp07aDqdU2rroH7Ka8K6lPmd+n07Ke+sa33bSNNtK22Q3bMGzvJmuwrNOajrHs+6ZJ2s1tuvdWwFrbEbjV7j66+oWkKOqNQO7UwyWMAfB6yyzqnEl8Mc2UtDyPdl9tq6zTmFOBXVN9zhOBWvVVTxWBmYc5jxVJGKaaBVnblal1Jkzq3Ws9Sdx5uETRLNKbaqhGY33zrdmiaW9KajDK2Xx7+ObbdkFbeqLNKQqSsuYs7mhO6tr3rssvfr2ZvXXOonj1iOtnsEi5pjwToD3rtPaIalrXBHIAmmWWonNmddKMVlRWm4z1hgUYS3mTKa+bJIqbmyZNVM5mjygO5ECO1kiiPIZVkwO5LvmKojBleWvvdRrqsmy9jtNk1r1OhqDHyQ7UQDp7nm7vb2O2HmtpL+WUIXO4K0OtmJnP6FwZzGiumREzm485ZDadHgHeH+kRwAE4vhfkMa8wrOLYX9gVXc1fr3Uc9hjP63C4sqKus3KUo87zOO/jrN0s5agArlTnNR/I0WnrQKrRPieoCWxw0zjNccgw/FSTJBMy9lOSirVkRh3Sm8u8K8WMHUmxZmpz/kxJc+N9xDfvTdNZEGRFkOP0TpIiTJJAzVMVRqn2+YmavBZt6v0TUdh+nstHGOXRBPWOXZzvlLNpRWFb1CEoopHWcdqW+Yg206ZhlPttm7JP25RD1cdpmAaCGNUx8OMaqlE94k3Vde3jdkNB2fdhkeZsZ4Kgzu1m6pQHgrvpnvtAD/Qcr30f9xynDcZhPPIT5wB++EMq5vyxGI42tLmWFdfN1OhifGe0QZfSPqmqa73rOk3DMgH86ZpdFufW6mp3nfY6Avu5GeeIklcsy0ySt2Qu8zetDInFn5nKiLq0O5ckvRWTtOSa75AcRUrqsJZ10zJPmifAWO99WpTrZD2Tj6A5u9Z1UI28RGsG0Zqz3WfNWd+m3g6vte86bZB2OM223PDMQrlpKIbpk0EX14eiHaLsVb102WxdNcuo6nOVKFQzlCMBzPW/fMTkyNga1hqOTFgrI9bPMJSpDKfjrbayqnUrSqBSGnanxjBM+6s2eTqN9j7D+JG09lz2TJIzQdTkM47Tkp2NYzdHQdG2V/MN2NXobs6r5nEdmHXe3K2p7yorkHl2L6pqs/OsAA9goc/T2tbsqjaYcVojwAPU3X1gZV1c5itV+azhOO89nzWNFtC+8Q2AzFyOdw33xXnkn96/Q7zLe0MsaiYz5C3zpzy8lVttvzMnpTROKa/xvMo3VPOe5/GJecp7XvN+apSDmqZVFudUpVHUvK7MU29SVDUbz8+KoiSPcg8EM49ypwKxSU2KUwpsHEqrpmXxaVEapbTy1fc13nuapVmTA1aVpzT9zK3bNsrbtrlx0NM6rvGaxlGgplkaqGmevzTP4Z52eR7lec9zz/MoEGymNiFqAhgvxuK+mrH121H/cY8ipddSVHXxRYGQvg4IYSywIWjmy3G8CNfstcnWpuvYd72rAnpmPhsOeo3jPNfrtTYQ9p9vuufO6WkeC8IP9nSdjyIHX+3ykJXdDEUWhnnnsSIry5ycHctyPLDLuCuKnEttUL8+x1OVN3FcBFVVvpD/8sNNDsVtkXOlzhFgtI2TrECdokkCrwWCVbVROOQW76zHkIuk3TnUzC13rTaXmLyYITO91gagjkCeLgQ9kdUyXS8ERQ+zM47bUdd303UtoDf3XlsBHWB3r/l3BdDebwq0vokCqe0CJ6qitgnnqcL4Zoyzpt37LS3rLq1IkvaPJDlarvc4WkxyPYp4DMdtQ635H8U63pJXzKnlIhOWNdcQk+PImWw3r9d+vC+u4x2reBkdgEeRQKVRRKs0ZdmcVMBmnMTRSTWOyyKqgZo26dy2rm5ZJGADZNZegWq1A2VNo3WjvdYCOrow66K6REW9907WK/Ly05Cx+9+QCZlQ/8xULVouUlxDSuoxZDL/I5krU2qdRYapddQMU16GvJpaG4ALZO+yWY0+L7oiT7q4ywrgaqN85UrzVbsOslpDAvaymnKus5pniTpO1nXglkHccty1Wfs8mbNFVk9Ha8/lbM+zcd5gbMOyJ0Ma3rZqj4dprR1tPlhnDVEK07QJojDGVJ0mitIQRE2YNLGp1u+rsqpqy7J6pd2yWYDySKoEKq+61a0uwAVuAAD/k/XqL4qZ//COJEM/ySmD9974izfTasly/LqOn1Zbrd7Wamf22egqWZt1hraqtX62LYoovZsMbZvmG23bvF6nM59GUyDHOdlKHOtGP1rV95YwDDcNNBuenSbr7+NACNq2p1bpsrqu5qapXAdtErVVTd1d92m6MEyrdHV6bqoEaRplnSpynDw9EMQ8yulN1VM3u8Ewq/Jdsr7Lara2tVNdmtVKFtVtdSTJbgDMOJL8altF+0V7+SWzaEMe4oxD/av+TKZZ51pih6IgfBrH4rh7XoZx82KPZdiFJ3ep97LGaRxvZY2Xecw7F7gbEHQ65jGv4cDMOxjkrO6B4PM0VuY1DnZV17Scy7uuzHIaR8tZX530PE11OZamae36rl5tvJun0prWOJ95j7ZpWWssy/qzH1DrnXNgp+kNy56pXdszQQjqwK+a85moLwMrKOrAKAOrh/K4B++9OT4n6pvbxyNKmvib96kw3gA0E4727xrqXXIrbvz/1by8uJJk1qIV8bchHsNKflJbJjMldqbo2c7GzxQ5EsdZonLWPvuqmahI6tHUk9RpX9W79XWV1ybvfNd0mu/808zq85VmTdMXRdVXRZP3X/RMUTRRnf98FFlPNHVU11m+mfqJqKj3zH+fZ1VV13vPtK+SpEqKKKtvGZdpnffsPf1XeU/tWWmfhn3c8rznH2vzMGtqTeMyLJpN0/DIiiwQxDDLg54HQQzyOu8jELKabYHgnpq3HhxuvTkTUp7/zTrknDNZf12KeeS5pGImNcPtF+vVVdcvWl1zWJnNWB2Aoq45XRTFBXiAaZouTmGUAA5AUXNiWcIEcABswiZFZXyvi5qUdM3J5zTRmy8BG4DC91ICOOMJ0yaW750Ect6u6V6LSbjSq8mahsJyxdnkeZZnVZqoCZvqxTJqurptovVWLF3d3Ciqyy5Ls3YJWHp13VRJE8W7DDfOoyVMgOE69EgXtXHR8+QNbWratAjal7bpx6ouTOOqDe0qWdKFddr2FaZ1lt+kiXsV1n2bGP5xZzxaism7LfO1Hq0d6bjrF+2/e1O86Uj5WKsqqr3WGnWrimqtlVUpjmaPomhuR2NH080tARugciILO/rBHl4tf3hU6dM0F3bla7HVNNfl+XxVWGsrV1lf72n38lqNBHaAWllX47LL69k2bds0dQEsdVLHn/RFHYAdkmG95R1HLpZ319F+O247WipyWtJbqw5t3Zt+ppK4/DiTubxZrEzl/dkbotSSpuX7Mx/LX5ezIevCMgjDLs+7Hgd6MKzrkoZBGt1QpvVuWc+FWVZ/Hto9DJM878K8q9HSI2EelkEahnlYQ1WZwzPNw6qv61L2bdCWQAqiGwK/Tsqy7uMd2D18guDTdSD38Ok9fHag90hdNx0AlMyfhliPP+uQLEuMdc07a55r5jWHNeRZxPViLWpaqy0pYxnN/52QtDmaV+E5GyjiOMdrUtT11Hvm+3Ec5lAXTWhuvttQ1TTOli6oqhoIkjSnA6+rabiOOK3Z0Hc1eUt+5t5dTVVJ2ubo6Lo+Z0KSJml9dZb1PJOVZZt3KqvJ1kNNONO4jZo83/A5rUqCtA2bfJZhm+e8zWsT9Wyc44AfN0kT5efUvJeaKNo2DoKmRuMiSNKmNkGQNB1tgjbn5+SmaEOYNxw3QdHHgRuXvOc+b6sm5pLXJgBKilX8IhmKIRNqsfx4k5trjscflpZnapmRbhugSppLAjqzmGebzmnrzvCs3N791t1rj+6VbgRxTwvgzSVv6zqJS1BTq6lxaONcuXmmywow0wd2k6VpmH68RVUbZqu3G5a1Z9HKs1gWyJuH6cp9Hv4+TPMPywLbUvR/Lt6Q/P//z2xS0x/uMl8mpHz84qc73DtkON38l5+Lpc5iDi+3sifLrPs8TVNtO/Wr2qLHX/7DLJ9p24Y1mRZV3Z4YVUUb+FVUZDW2UVSDYV9FVZieTdRQVcS3avssy2+NnibNaxzu3lZpWFVNW9dVU7VVGF/YFnVgha/mqzqw2rA0bdi1GBh53oRxc+flnfd53eV5HXPOtcjKuNv69l7rvCqyIGs7zfvu43rqDrRw9zxp8qqJoqCrS9IE7Zlz5rhOkj6v8vi0muOaC1KfVz3R1iAIQo7T7Alu1Rc93bSYbuYFsMtKkiVD0jAsSxKPTEh+zS9JWlL8Jac4FPHPd8SYh3X8I95Vi/aOpf1kuHPelIpk746mqIvqjm4kiuqzodrpFOWBVqMfirIk6es0arKaRmup85dkNVKnbQ/FIMvrD9elr9v6o7X0dSvLHi7KIq5XkxR9ntc91LG27fu6Rvq+z+oqxwKt6vK2SSVw67yr8h7cHupV2yOBnQRKVAL9xTlU8rz3fX7qrEZfl/c9E+xAT6La+rptcySu26hp6p5mZpmnbRIHbs2kkuXMxgGwR1JkfhiOIhPuX3Lmhz/kJN4hyXlYR5HmX8WtyVriT7fFYc06l2WtlKm5csuyNueWn3KlNXPrg5pcfV31NNdSYFdpHY7zPM7VKW3bsl6BzgN6qvAcHDDa+lRVVJaBjwMWLi4TI2K2SRVFPY5jaZbEiQEDl0iWTQTHcUSu67LJwCUMCduWWRGxcg5i120dF3Vq2yIDkImB2ZYZKAGRDBYOBZBgbVzXKa7TLpQMwygX/IwWpWUZNVIgkGo+LoeCV3LbVmpRt1ngBUEglIIjfl9pRRLFkdyUbVtlGEGn0HUdp02TlkmEA/cpvESiLDstkjKOJKPIGzTv8z7F93lSlzKyJLnO+xaLg4ODxadQfF4mZdlWEiDKMgMVioVC8XVWYkGQ8LSmUefBQaVycLBYECjKEWxEjuvKxOeRXaFOBAJBkEggSk40PFlUKBSlhEAx5oJIep1n1GkwEEQCwWA4OJeQUCQQBgYGBRGERygcnEYtlF8ZMYgc6Iwl4VDghILjGMS8C07TNJ5GnY/Go86KAfxQl7v+shQ3mem+uSwZrcPQlrwUSaYUqcXipuPX470MyZSM+P9nLHMrU2lI5s2z3aSm+mee74gtM0UDiryzgRFsaP7j1FBom7bHKIpL5fZwzMtNQ1n9OkC8kbqN04P0HCZ/eTpJVPrZ/riP4K9Iivqk6BTiJI8LpysjiKEF9Wdj+Ax13jY9lEWhaV7IRY2VOHCYhZBxYtfwQwM1/JK2A4YRuK0Uq6aBsm9raGUYXZ21eeCCah66Jy8RWv0hVJ5oPd17zRIVJfU9DCYBVPTk/PStgolg9SAvlImC8s0VFRa9YnQGF0SFEsCgMuWeEpveqYAJpYKoHDAUfOdICimNuhVwoVQQkgPERJuH0FmKgAPJNzDo8sFTjMWBARkxyGgHv4J7i9IgQiiAQPTKELMxZZAImaOpyTmDGHyDR0Pz5IAQUBwNbQoSx1AhmDgamqdhQkB5NNTRUKcgSRwYnAIkYWBwok2bAiSMOCBd5oWHoaAgoD+OiCFCwWh3FDwIETFHXOXAQVYmZ/Z/sYilM2l2ugPkzGwzF7/9mH5LfsuElo4ic5nPkFUMOVMZztRRi0wYjgxTXqvJKo6VV71rppvfbHPG/1ZrKw3DTC9GOH7PkjRlmebTlBkMHT/TVP3wf0OFpynDGqL4PdbZlIkNUcQw5RnkG41GmLMMOkAa4pzZIfzY80iZbpAjZdPMOvfszCVOg4vQoiqIW99PUu5UJpL94fxR4DBQ06bNLlJQ4LgkzaE+QiloGHqWTe3ZBoPBYB0ijkbjT97DkpAIpMRCKSgooEAaDkfpOIgHDEsJOdvJHgRZRiiVAgjEUZYGsgARFHjQsyfucXDW0YFSAHGUY3dYEBQYB5NE93HaUEoKCgpIbXcESSIMF+JgYjBmzyM93IRxpg4PyuVCKSjzRU4GAhAbNGWaI02MPSoVSuVyMdAKBBAzJCYDA4svex6N47mZB4nEYLEwkFhAvUGFYvzlwUBAossgaazwQyBQjD9cTCaJLpuwRlAQvOsnDg4Qj1QoELjKusZO474tqyoCuElc3t+XKeZbAhCKZDiKO/yb15BbTu59K4mx3rrMI8aMHfW1d9eQsQytJUNzbZracI3H23BcoRqOKWNVuZaVs0mmKJTP1kK+Uj01GSvIWqeqQBk1YjY6oFAolUkkUTLsurKJxHkkktDDMkySSCSNhhdWjUZ/5ryE27hzetfkmqSpUUC41bskU6M/vdEoGBgoIGgHB70/jQKDgQEDSOE+CgoKDC4GAwYQ0HJ5EAwGDAICItdygUAGBgICrmeJQCKFSECEoKAVLAUQLBAQaB6BVhJsZVl2HFcXCZLkqqGWCgSC3BIMBMKwMRiHwwF/8dA0s2GIfOb/bVmSYi4zz3ckSzGHZElmkrw7HMcwY7KSJWZKUrxkiUtxJEtyJK++4ki1DstdeTjqUBRr/pVm8VuNc8hzxj9bPG6r88815GTeuIq8ZktW8VuNw315WLHO4i4prjcztKzYVlFXmy19po3AERaUyyUgIIJt2HYQIRQKpQ/l4KCQFTjOLyCUikGUTZVFpDIxMKAgFIpEYmCQed4DoUQoE4lEYuB5IraISBiNQ38eCIVCUUgkBCNlYXWL8xjbVrlULpcLAaRyQVAEFTFSoVAqBCygwOFAUIRLpVJZGAyiRYVgeQuDQBiMy0JhYIBAqIvSCASPkUiQCsWCXh0ikShJRKVCgUAiFM5hMBAIkqBCiUAWEO55NIfDkYBMJhOIeOBEyOLAcCQUkslEYiAQRMhCvCzP8XAkEmRZlhOOmxgQLDh/MRIkAYFiwhEuBgcVyOEgLggXhk2PxEaIMAgUiolicnBwQBEJ4kJcRK6u+x6PB4NwwBQKgyg6ODioRERuI3BUmo3Gw+FxIoFwCQgwyAoHB5bKQaQsqDQLCiLe+0PAI+CatoGBS5YdWCyWgEtkIYrihk0KRHQo5S6XinW5BAwcZIWQsjgQMOchDAQMDBwUCDiMAllQBgbC/y0Wy0AA5VAJ/wcLLgMU7rCoDAxY/iESETm6LQYGBgIiFJEycAkIuGDXJEIuAQEBl+70yXKoNCULAEmG5CgyoQ3FX2pmFLcVuQ1tycPNcI1DciTpDW/J8chtyLUm983UjqFYyYq5DXEmy4/tz6GueQwrST+lDKZ+Vu8/ZlcwCanJjQbg/AsDkLqTCePe6VVC6nqXgMre9agL2gkyQOr+Sb4e9XgsJpUA6kswuAo+KAsaGCwKPjwZD8RkIm5NEXCXId6woE7NMVUB5/wB1JxTbzypyoQn41cTrbAJz21qGpo1mHZdk78iKard4Wh0s4GgSHJAGh11IslBoSg6OyUHhEJRKDraoFAsFkVXMNSOYrEMSAqFA84yMHC5GMYDYSoIusXB4UASpuFQliQ3K4FwKMfJHcg6CXcCYOwlS/JmHoYfk2FlQv1HHNq7NUla/kmbbfkZXmtod7aZ6zHvspKUM3nMV4sV11BvemkNa7V2/DXXkt7P1JFuXnFJQzpektrwlgz+dZNUtLXc9CExaJASrtXSAxly7qj0QI4Uf1UICCyWhsVisZ73yYEBSkBAJeBSuSgCLhZCnU4NCNCXS8DlcrkwLBdCvR8Iem0jWDgsF8sAA/y+w3cgSc4lacFgEAh1Nt5hDDWCBcSxB/FgsPZQa60TYg0iSZKjeDj8/w/WcRxrOIiiKI7fAMHW8H+Yr4MbDLGGMdybf+01hv+3w69j0NqqvJ+8rHVFGRioWJpFTfaiXAlF4WaqKs0amLaNklQCKCeiUdqmVQYwjJozoGIbS9OoiqRCnykJsJikPhJKBesdspLIk2SRJOGJJHXsPNET9YT39AeSJCmBMY56IkGgWCgi+D6JRCJB0Jhc7CQIFo6H42IcKRUKxcLRcDQaiLK8GF9bWsQD0WggvHsxvhXxeCAQDATGt2wwGBfx1et9TqS5HviBBAIB9GyDvSZS5yRC+DwPEpnUeT1Ph+Ll5Scz3qQ4hiOD6XjFEn99SxrWcBTDkFPKKWc2znokw7Ck1pZh/pZSkWsGi3q8oUiGIbc8pKXOIqeba5Ju5rGIRECAxXJZUAYC7IDFEhBwCQiYBFQcAxWLpbpcLpMJhRJAoQxUKgOIRLn31TUMIpRKpcITiXL7y/M0LGIUPB6GAp1fFcUwEygIBAIFe6FQKIhiyDthHMdRDP/nI2JEiCHI+cdFBBli/n3xfl9Zaq0x5xgM9QeGYZ4EWEAQ64GBgEnlLQoEr96WAYsoUpMLBV7J+84amMwpiQOT+mFJkqjtEnBwMLNJQL+si5pMDiZ6ENBBqfMoCmsa7GAyqR+0tEcCPk7zQSnTFgR3ghwIZMGxCHqexWLRKIBAIARXUhkLgoICA4WkTga/CgICiAEkEolACByPx+PhUNC5WDQWBASS+797KYGBgUEEUqlUKpGHg15FoVAgKBQKhURy7+dUEYlEHhVHxVEw9Ht7/x10PByFQsFRIBAMhM4LBoIlWAKBdwLhWtB23jsHreWST1LngeTAzlsvBSCGWqziyHXJP2ZC8tPyM7rcNGRGBpPh3Yz9Ja55ZPYnORXpZxiaNWbqHcXN/y9FyvDPhJQptUiSWAw3+fe+DINLzdDyl1kMQ8018+nGov15000WKBxnQs8kkDjzspbqd86eKctOKzeWNafU2GlarE9757TeO3Rpdjvn9mW2U5LVYJXeHH9fU2nusNGpsndvbptfRrNkVc2lfGcFwt8+ITcXc95thIIYEPCzOrdXD/OLnzgQ0bJKN04LCLVs1t2FAQORTxz42sUd4YsDkS9C0SblwoHIR4Hc7KuZ9imUD2LABQ0TNg0C0bRPm9PwAB+IB1hJIBKkZXFJNAocJcOAMZYED0GkcMboITiApuIhOHCig8ghgA4Uj2I+iuhxpvNMALj+yv/If/2/4hvesu5aRc5svLl4SWvrriUe6894U15FO2ay1lDbW9LQ/hrWkQlvpZaWTP6dd6xT2kkanTMsFImOFYO2JYJPkOgEcRRkezSwKB6KhVJOFYPuYRh8V78S3zBRDdQ2zRIJylSBB21zBxXFB1ZjpSC7PkLH++Fw+Pzlv8PnUZtQqCzPIzwbIvGAhFZ1bdoRFEaWmEAI3dLo6CYjkakzCgzUHhkSRM8oCMS0LQEUTkIgFNPzeBQ2YaHg1w83CiUoBkXj8VBsibIwFFgoARlXPMIG49JouER4GRgQO0fQKJvZdAC7HMdxvGV4Q7LMPPMb7r91yITlz1/kIt88fx5mXH7+6f7k1pqxdrQ2cybMJC2ZEVtGx8+Uo6ksinTOuqjJ13ZdFPWnQ9Z3nb6X8iwHcna1tWftpoIqam+rnyd65nXprKEocra/9r4UREkXpe2VeV2XsJ+0vjDG04T5tReW+Wm6pufZj4Z1WOqiR/ssmyaMsSy7UhZFd5oybptynll/mj2nRFFZ77aZ9QM50qRUNnHb17mZJyXNLZNynntLWadtW/a+TGfvfT1XXiZ5v8M82nKLpA2tFe34x1DjUJd8rN+WmN5ty09yRo+4boZjnPF2Ot8bO44UbRO0pYZH2CTt3atHb43x3tvp0CRN14Tp5pnKvOO9lVmelWnjgVluustbHuyUoqzvoZjyMovqvM09T8s8OFHp87QMBPn2X3d5D4JAjWcPxXEdCFkPxHGez5y7NEq7PCfrJNx8XMI8B3pHUbQfTalUQZo+UBRtSjdJRpGmeFcWST4UQwTPW2TkYIUC5wsMIAp5v22FzRscPKSm2nuveQWD5wsOHkpSCiyKKxDUMI0zKDzq4CA8OICiJ/ywAndQdJRBoYwoaSHQNLADJwyDQqFhmvMQWCx/68rCpzAUh8fDopKDUbEwvk9hcFQOD8glYNwGFIYlgOAzGBqNysNCoQyQj5UoeJr2K5DMGiORTaEEYkKhMLjtqsrHhdxVwIVCyCKa0ggxmSASiL91aEPVwUBCR5dGx2kRji4XxCSBCCUISwYKnElUFLzKcgkgELJNMTYIIIjigcCxR0slqx5pAYEsQO6gqBTgMNt4hEACEl7jHJQBQscWAkFNWne5JDDvPBbl89p+SFEB1oMRBhK9Ex6JC9uYQpcDvBMTjOAniasCdmxNQnx9y6JPoCORXWNDoqWSkMgI12QyOS4UC+OLwLJIkBCGTTAMxPBEqFQwDC0QFd78ATDur0U8MmLm+4+55s+1KN5R3P+K9e/whqIl8b8U1x/yX1ZuyZ9HBtfKLyNyzOQ80q9xvvlWXWn9iINuU60YKURBQWmqG4epN5pLH8El6LKIi9zztSnqn1qQmdRgBoggZj0q+FD69lXQemOoOqx31KU2KfoPhEUNb/pm2ITrU5QiEWQi7Nyi9BLGhNZQ6h8KHZcVxnDqWihBEK7mDuNB6yCFxHBp2GETN30HLdP0QRBuodO+wmEUFdC1HvpWBa3TPLAQjgiJRKKwvEuv/4WvMElYofDFESGhUCgIxaUXAh8BEyZ1oyiS5cGEckBKCBqbOE0sy0bkYGKZlA8qMgQQZAcUSCMSqTR1CYhALBZIA3IwCbggQuUSMSANIg2DAqoiuFy8DXEAuR7IcWlsYagZIF05Bh4E3vavizBAoB0KhIHL3w7/LgouhS0keK6CxrchDNd9roEGtiUuxqMQem1goHg43w+Ay+0mQybzUIf6f5y5GJK4zJhzLu5N7hJvq0X9/+eWh6XlWe+8qS5reH8mK1nHSl48UtKO2N56rd0VXwYzlW7OaHqQN4cDAolAoJ0pi8Ty8LzHIZFA/AVBkojEwzqtJBJIRsgwrkckkl8oELwOsUQKhYKHcsQiKQi5raokKkksFgtkEZFYHFR/oBVBkssk4mBsUJdA34A1msUikSysi7NUz4E0WJrEYmFcICWpcp4hibg0iWXyqBiQLioUmCaxSCIQBtQ1MGs8giQxzWIxgEAqKh0OYylijVFBUMDok9IMCgVJGghgd40Qg8SDMU0ggjQYCAfPN6apQIxAGIvG9lggAlGWoqY1Cj5k0ZgUFBhAqt5choQoUcvjmu+AciCBNBYMRtUhbkyU0ub+w7I+hXIQcTQWjEXPlHf4oVRFLAMPyxdUKpPF1vcWEPD94aBR5X4ZCDj4T6lULhZIg0FVkoGJ5/8B5XKRQBaMgYCHt/7BweUiNQYGLF9j/QJqAQm4RLSPki4Xy0XyVAOWB3okx/aM5FiKo/hDvnVIw/KXn4fkH/nfm9n545Eky3/tSIpjaX9IViuK2dqQ/B8zu3Jsw71rqENd5mp1LjGpSXuxzvmLdO+Q2nKT4a//00sUL6mSLr2iQcJ6pApXAwOCS9qShHX5Zs6HV67n4KNoh9be2mBgOf4wjtCmHEPCYGVtqJzHi12ynmlgdSg6HJrIIxCwaZIMGHyaK5WKpPFlk0coGpawWjC+iQPBTRmD4WAUPA+jHA/IJLS2D4RACgTPm1woX9Zhkf+fLEQODj7piDAYBUIBpeDCUJDch5B0E1XhYqFQgAQCyLgUFFwUoGgwGHgVHcSfCR6WMQooB5jCvK5bRB6EKbugqkpIuvEKEQplQpkwCAUQQSYM+xMkKkhQPCiTyCPyiEQmilDC+HEq639phx8D8ngUIg+I4kEBw6dL3uC161sTyqUAnLrMWXCTKq8flvUPQDrEQcHjUdAo3LVt82EUUF4UE6IhbCxArEshOFl8VESBig5ljOhaXIkGAdPbYgRMwIj6Pqh5GBFw+iaXppAkjKwGTBbf9JFSQzEUmJdB3AKSJf41YUAQiegP1U3O5HBlJAsb/nm+j6qmDMym7WFQfBQEfRyFMRwkl4XZshD8ZVwUWOQLkxDj+KLrtUFcIp3jcFvHKJ2FmIOYc+tuns/DpqnZsDydL9Q3d2/C9nS4MiFiCmqaRQHI+MivmQ5Co7hSvJDfqGtrNsfBNh8EYpsmMHQaqGkq/zkExIEgD0oq6//7Ko4lKGr0FSYS33BZjcklIGAg4BJwEbftJ0KwEXoJqkSCiqRiINlCi6QyoTgWBB/iUzuzSOAosVA0MCCoWBKiJWGxTAoeCoTiV42iyLDBUjHIl5tEHoqS4LIuCu4mEmI1KBUQhWhNQ4AjcSUNaqeU2Cxsv8GSZDiOIUnqkX9RJL/4Q8vLX445rDsURVH/8pMhyaneH/NxjzlzXnIylxaH9O+t98eVl3fUO/Nc4nK8TL76ljZfbSmtYgGpgOBtzFlfBdq0qCZuHwafs32zsnOAoMgWFIzappsOumMigRA1a3l/Nk+Unyhe23g5WUN41QeKiMSDM5SJB6aw8hFl/1gNpKoPq0Rx7MZOs8HCMJUJUvuD40zdYNUHgmVBRGd9Te0QlggDx5JsVk8I4ji9/a4AIgq4JYDkkMN2uLrO2s0FgYQgItFhSUDFYMKdBUEOEXToIu4QIb0PFAtbPgRQGosCt1HHzfvsQ8T6QJF8cMorFQWBYNA0tdahm1lKRJEVNTMqVFhBTGz5UqEoCAQCzVLnmk2EMFSeIfHId5IUxsIATpZ26xYKzTQdDg4OIt1JFOQCBcHwzZlpDeS5zrvIQVd5HyFBXveaMBQEssl6bheHoi9ZGAoX3iYUBkgoOHM3HOcPB8hiq4s0llQaCgJCwYIgzuL+ZruBgMpEAR46zmq4f9H+Lw0F4kMgW2M5NlxREEAcBwcI+gdOGQsChIEg1JxuyzS6VCiLxUJBgKCo8LKVhmJhQIAEDtwtFsulMSEgIGBMONdcUrk0GAxGgY4GLpQGhWJ1loGAgQi+JBYLiyJZ6vL/XFYyj5ks9y+Z8W6SFMUs6nDkeuQ7tL/8ophJkhlL8XPMy/tD+3nO4eVkrlx/hpea7lDjHWZNr7afM7rE1Y767mytxhRv/RefLMDNV/HLRcMVP7hsTWRVFZdtEcY7n7pt4ybisN00FndxifNeVVjXDt6mVVGUMSCQgki4XQ2/pANEIoE4FheLIZE8CC7fDrk2aTQeDXKzMH68iAPyIBg3zoUOCIQgYeCawSGBMBQIw8ZhiilSgUCEGKbNqIhAIA+HAjH2SUg6DCSQx4MgkfGNORciHhJIo0GQiAx4bBUcEohCLCvfxzlBYVBQIHpYZ9E9JS4WC0GBgIh4WhksAYuGI4FATDDKt1KjEI5GQ1xQ+PW764+KRwNhuSi2tAokIAgaisQB56DBUI6NRMRTzLGPoCDAlEMh0UhQcCPxqa8sEAlDVXEhYvF5Q6LbFlwPNUof3D0dA/Cz5TocqfjtiEv9bSly5tfMiJqSzNZZZMQxpAzzqXgZe0UeamZXusP8w48ZzXyOt8hsS2aSU6bU5P2coSFDiswnJ4So+EnEY0xLAIJxGfB3asfFAj0GBip58igrOC7foEEgjNv0S9s8Alj4AiJgn0gMYI84vxyWem8THrCMMdlIQNXU4PUdHE+Svl4hdnW+TuHLEgHOmonvBTYSV5oWlb4ILKB9pkbDzzklhoQdGktRiwY0L8jvdQplQ5IWF8XM2jNVqWLQXImqMOasJEkmrgNm9dRY+ArBYxvDNxFUE3V7YiHNrFUg0KMTFvKhIB/LemYKC4OUclbYU9fSaxxiLCZdG2jWqzlmr6iJ4vmty1aNFUIJl3P/CgdJ1Dk09ZOfhwMUDyiSbU7ITzwtxZyV11VdhEKYWQh6kpyQQgHNaD6eATl8BggB6S0FNKVEZcByCbhAyImAQAzKajbjNTVtAiC33VmTWfNLt4iptprEGjP4/iqKdOtbWpGWlLnZakzW/Sk5KfjTo2n2oJnymIOA4MmTNygQtGeZopoynRwPcqqeTCGIJ18L/2TN9+aUZT39mTQCPlVVvxaYvxwRik9TAbsYkMiFoo/3jQxDVBLQtcAWC3J7j12LBvlLzy8szhHKAufAskQwgBtoMG7KLYiC5gmCBQaDg0lpnhyXXlCwNZtWPEbD1myGTtqZexvBQtmijYIyZXBAAR1nS/ANFhQURJGzeYbSoICL8vwKDIYCgkcoGCnqGbrSABI4faRuAw/hL0SGwyEkRA2UHTA8fAOeZ3dgEE4KOkPAmKODgIlkYjhMPgpRBgK+5B9EQx4RiFHyJ5MQorxgMDARJU/Wm6KIA532cTLmDmU9f0luuvXISTIctQ7v+PPHmJMjLUly1CIuOSn+UPzlrzrc4b5Y7zFnjO+9zBYvv2FoQ1zefENd2nxLTN7Slje0tVryKxgKX94ixoUDl1Vfxli6c2tswheFGw1lKsO8oQKnyhOkOyVs07LHA0H49gVKOWcPCASCKBAq67JAByIQ/MNgQDy89RU077FN0wwXZnggDATt8XgYQKfyEAjkgSgYCM3TQJG/PATyIJAIRAG0rCvbsEeBQCA8II/CjqJmsjiv+erSIBBCoXwc/LdlPiswyuvwABEQzKq+ymMYxnUFx4CDgT0IiENmWSCmddzlMW5jDDgcBzwYQLBCWREekPvflwMNWisGOVALR2NqulCCYY4GpbQ6AQwNYVfmr0Jj0ZiZ5mjYiMq2zgs97NoM4Ky+RYPxRU21XVyVbRn1MXz0YFXW/Y7TsOz6HkJ3gc9XEQgc12WY5hgO1EV4REN2dWEk7Lqu8DTek1AiXsFxwM4LI6EXhh98npGAMBR+RCKRRCaTSUH3DxoBhJ7H2VpDDCgUyYEh8mgejLBcLpYDwgFCcEgDg0jlcrFMSk04PB/E4MBysVQOvvwQwMcpEeXBxHJA6iaCIEs+Dg4IFhLvFBuQLEEciXcCsGPJw/zFMLSliDMpkuIYkpykomhJLm7yjvjzUu8yfzF/kdE0HDcdqWjD+/+vP+SZflIzD89Nnc1+6mwa3hx489T5gI7jNA5IaRR0gdhpQE2LLpA7jIKm9WzbqqvA8FSXJkIhm8GoFIvK5zXSVA2zkDGaoQEAgxHgQDCAEoeCAYFgRCwe2wcUAIlImkfiYBSGYRSGURTGYRRjSCmEZmZIAAAAYF0RDmma2TAzXXQIepyMFEyXd6FboGcWa+POl330WQNTgDu0qg/qlLlX97Lql/miIPA50GSvwHut8r3KJww/v/+ceve1oC5DDFXRf8v9pZAAgsA8LVhjF3bujr4R78qZMWfY9nTBblIA7cJFcLExq72+JdjTc3oHcYMl/Uy+8JhJcBFt1bviEuvFuzWp/+EAff4H6MHVvD2VkjGbKaVtey6rqfK5hGwz8WL6IkIzd5CgVWx5LRdk8O3dxOcNDkBVctaM72kCp3O3MTgJmPJIOGgueAJss9ZMQFzf8qsGeLhGWWuqBzIAvILKmws0V+rWilKZkFRkJ+ashaJMqNrg0Wi81JwH8pb2yv/TL4xdANo/xch23c6NJrF/lOqETLMZbSOWdt9pBWc2fxux2uTAtmfaGnvUUYqQ1is73zsrj4ex2hCzsciyfmoOMlbslAffsUsoceBZaqE8g5pbCsRdLVabU4+rVD27cVdnISJrIzNKzdVc8yfPhhqY8hQE0iqdMLbL1id8BNtbCk60Y3ffzMJQ3r160uICaVfCUF0eIbdvwMoe+ku5BQqo3VsKdIwmBvRR9m/uYjKvb5VDd48Y8CZ5l7Ebe25NUS3GK0uq054eVaMEroLe/tbpuGDLQMe9sle59E0LM1YVJWz0BLp4Aq9h0aXQuSIQ+NWKFxYvDDmphJGnnuJ+fj+TsWY4ed0Af+lbqVT9zpVkJxXSHglhGS1yv2N8dSgarZPFTvT8ZE8gsXu5TJx9HVeUahU/DQLuSqjvwWSYA/93me7c5nkFXuF8XYiquo2EJg6Pw/HTCSI+1ZDtXmSaS2AaKxlrxLGxfYZEMG0eKCzND1NFfs/WslB6m+IugdJTWT0+yd5gnuhfD7Zep+r8XZnVt3/L0vYVGWjQJ9ugrNyL+eJLg6WYlh3K6GHjRGKZZlncufXla4TqnEpiiIqItaDxzVJNt6Yqoxj2MsoEMUrlAlzZmohAS5t/4/5ECpp1kD+v5tmFAAsHdfF/9CCj95h2j1KMFm84apwZuzlCmEKe1LSWcJTS31b9ZwfhaUf31myZ4OCa3qzS+Cwo7cPdsJKMvpVxQDvt7GA7HM6KXBPz+rna1Za6BG4j0yvplXrCY8AeCGQlIsNKS6QSZKJ+kWvM71pDuIHNItEgR4BWPZAW+58cneW8+sV9/u/uqGMbKqrpqmKDni0jify4ihJ1mU3wpg8BRASNaHDHXTZTH6PzlkMMg48cqIdvMYqDFK7sWw0sjE+nj8+PKiIMbXSefID/YdXs0NxiAg7JEC8XLZ7Sh9PMf/GK8D+jP4dus33PlZeJ1zWHOZjogEB7/n8IiygcbXgHuIrlxJmwLi39gzH9vTHuBL0TQshi476XyBkWFo0XYy/hmbEYWmFxkcdZQaFIu+ZSO3dAP1vdbCGQWn36O4jHp+6TcQKYSbPNS7BVceRQGldiZqL4NvNRjMO6xleQiW9iw3ZfB+yTi/kmmSYheEK2LDnyWNk8x/TaS1qbllkPX62hNCOuCJnHdvuVKr6FHPaVyhGLzLsYvjRWju4Jz0rLdON8qwyU9w1bYA1yFkSU1EzlXxQeVRrMXq/dS7qjm7ZNgclxu4ci8QeXgiydJ4vVi56hzoMqckm5m3OqyDFI4R+5x2PcTuDXBgo9WNq3ZG/BHmVW3+2oVs7kdBkgYFnXZAm7KGTYCCm925GF72/Uj+ibKXZN1i8XWi8KL9YSTiP7z8S8CFgbjWF+JeOvKO5+GeRfmcfFyPo0QpHlWvTUKSbaAvFIPzTiCTJWyGXeJOj/1roAs/ELaPGbNaXJXT6lqQBQ7m0LyNjllPA8aZnuHpPulLE7hKTEeB+C5qqgpdO0ekFVWIbIWGhi4zgu4I/jtTUyXdndSfOgIGUzT6RLVowbfuK8Yq+y3/33SI3Ut4RXaX6WD3o2ySoPE1K4oYqe1gWWLN/pAYCxVXSbFbJmNdxLbuc7YN3uhqS7Oi/QdjFJ104BAqyw2pPJKr3yC5hQ4ASKrY5Zps05ik8iwHHZiXkSTGwgmzi+VpXnHSHYxWdBLKeB+CsU1HVZ+e8uUl0LsgK0DFDrtiWsPlkYDg0nVrWgozFcxHwgwDz7UE6jbZyF/4p60eHTkmdVTDAx+6Ny3l9/sSuioMBQrsN3xvUVaa8q5/0P72aoOtkiaBP8zniDKP103Thw7RCDxm5Rn/jfvy7eQVvWH8Skay2GuZOqVQjTgtkDvLGSTUWTGfqVY0FfOoC8cUW6bzk/pX/129fvOEfrytA7XCJEnCM0Jw83IsY+eu+pEfXU81+vReQyeTTDzYrFPyNwLJlPF+We3Y5RvBFexughS2ScTmxxfP6Zlg6Vlqk4HcGGOypkzwzNRRpqY0blcRBdlsMhrp8usLMtD5YRuNT3VyVJZjWR3gcQZDRhhXJfS+aHWpVL8PJSAAFIrCGLRO0pJbOz4M1NmLvRt1w9rd+bQlFAzts7Mjvke4WVyd+Obovm/TBs0UdiKXFOg0X/El50WHmnr5UcxNg7678ZVqN3BUamOrKATITG31gN+JvW+uN+QJqUFpVG9RhcPoiNw1TuXP2DK++zJs1FcF0VHp6bnVxIX8j6iTbdVuOOjGtEK3xcH8Sm/sGBO3UxJrxZJdBHzFRq50o59u4Nl15g8d5TB65mYV0AnS7RgquJM010JMOhAPwrSOdmggUV/z+msi1P68gCAdky/y+QpvcnUhwSar3V7OX1ffv2Lq4De5Y9yLC7mP7N7u5lKt7q4tq++8KJs8nEP0YBzh+xd+axAJB0ooBMaQrpawGBHRwjMCJY2QUbW6B9Tm4VnroFzs3pg6OOT9gQns7EXbogU1HmsLf+JvIsQTdln+EqWeyl5pLg5JcoT95h0vdRCLPasVrAw2PYD49a0BxMC8MDFQ7JKrVN5jod5HbNB75mOZsUGZA38qs2xG01RYAdHFZRnoupvIMCJTMrrEsufx4L4Ew2bYaPSzsxRYzNN70RLDY05bvP2Qr4ILJOt9ADp9M6xzXbRL4pO/A2aODijQ+LX4nK2frNY5mF/YsI8POqwYjYeUwPpAD60VurRPe2gwpDT/kqSmdkWh4zvEf9Lehx1WOsGU0EagLXPTaxti2dVoNpn6JTVo4B0wE3/kHTmcIK495KCXrN90oDGjk0+cqBEkmFPaqFXaL9ILck8tE8xZ2GvAyRONoDJafIB0bqQDLtckdzSHhkLBwcibKbWCY3azTi0t3c3Nr6gtu8QFhNTzeLBhEGW31z0DPp/w9gHK/VIyRhWV7isNQqMjuZCCgdYoYERk1zM5Lxbk5glKgSRas+6PCbSc27DiycSfcgLsvKygWbsy5WNnrS3cklsAVeJEPHnCCDKFBUvUJP8ApPhXauWwLWgRq+EuR9HusgToXOvRP+RZ1CAIzzcMGYQb7N4DwUXVGyrBfqjR70o5CBjHCMEK/phRPPca/QcD9emSfmZbHCE9iEYjO0u8ibLyWYOvX/HQz2Yvv8HahlA5R1fC6ASODsY0ci25h+AB+6NbdESAFsMUpkLtQLGH/bf3gdek+ewJdwcSuYmdwxo2kahuuyA4VhvE6EMKaPc3V9tcBa/ft14sYcJlBqpiFDZjOxH2LLN74leiymm4Dxbx5gISL1YtboQIcQTelFJXeysav+aOzocGfXMEeId5J/B3vmESz3O4ik1VGDlfDn5pK0CRsnX8A+2MtxkwaZeF1sdyZo9j6tJ4Wur086dvmnAZlvu0VJjb/zk5cZwTt8r8dAnRFGxyprr9OLVPfBrcbj5jZANKiR/vsvfWib9LS7du4EKYz41SvRnaASKWowxI/Idrpij4JnjVL38jLKtJCTfaKds86lr3YJ+nt7/MvRAQNPZHG+VUSN4Y1kfpiD2Sp5HknldKBWgCkLa+UEk9pu21ctmmamBPxbfPu7O60SVLLFvU97fZ/wP7T20t/4yAOrVYMvW7zrPDRuWTvR3hCSziRasSVGLCQR1lY1ZIb+J1oPL7fGmUVgS8IVfJuLnnXBgSvt1+97OP5jNy0+wucvrgVvFUiIA7xsYizHRPROuliA0YEZbNFja9d3HDpsvZHll7yE1b0DFB+V5soRrHAJr9t7sjPOu/9MqobSm8TS2M4pn7DXu8QPUbxKKU7jzvLSw6Z80+nHjkGzLN/J8RLMwhwssa1ALt56/lU9yuYuBHRtia8yUnTc/d0DTBvy6DoIcIFM1oA/ZjKvwJr9hVAKhgiAt/r39cEOMy7BO9bjK8sl1hBPBCZCz1sKX0d1siE/fjtSPQ69No5pkAD1tu/Y0Yzp9/glCJJWgdWxVZqy4isn1E7kZL+FNXs0d7cj+DPgASQLdcZtKcUYRZWj+DrahYqOzjiaDOAk2+7x8kfTVash81DIbUXe0OMJhbEhzBAOCGkpGjoSz6o0LttceuZuDTQNrIPfe3K2Bj74BamWlPfz2wcCG/6H5rUogOom0h6ynR+XvW38GqepIGMj7DtAwXYEcN8/r7++XZu+TFswZkuSTUEP+G+0/1/hz4ibwOlEd5UWZbogqF0D2oim1UyUkx2peRIDYJUtyLVea5ZVWMVaV4LW3K1wN67WlZlgocGaP6zlxBgbkaouTC/k05LXwsGjkxycllbu0FYQM2iErFTDFgfVPAC2v8y6RVgjzgteFupjnUKicJB1DXyFa4XECD5pm5iEm0dARQvUq41Mp123AILCTIbykh+6sywr2EjV3z4K8MLpT5cRc0qMmJ1pdcT5NA1BtnL25a081VXDqpz96R9MePVXNM0i+6O/IudyQMeLZqvG1xRipApbmGO1UraS6HoNvGyeu/jV6zC9y6VywzeW6REcfElfNMN4BRFX8pKcN1xF9o/4lStFHXqEZkOTIghpdnVKbLPqlQ4nAu3YZgIJ4RWgiqzv/A8GkEvzoLW6P9cz4MCmJHLbhAysLxu0QV+thXEkpLilM5YG/PRfrN64dJ6wEkcDTkoHtSKQqvAbjfPESw85HZGEuTFaX/3CYK1jC+Dy3H0TCylwYhDSa9MaQqGywxvgRSNGYnE597PTMgmX3rUDH2++SzlQ27JU+oQYJkrpzpoYuGoaA0tVljg5JNrsiYp3/sn15LLAjSm9J0Ev80b+jzSmIGRbLlDPoBhDo/erbYTn8mJRK7rJXgvvFURv23rj1Ksx1oKr3K4HM7ACaLECVJdUq4g4g0Xhoah9ExDzKmIVLEbPJ15WFUph9j+1rHCDfZ0/aj4ul6qz0iCWr4nhbWJzFKWq+xAKNrrdbCCUZVQbmK6sCLmsLX+UnWhIxzqWXNej8znJW4NGNaLDhTLqo+Q6v7Fc6feeLkDevayNtxLjfYm2nhbbdvnvdGgqs3dMpsDvCVamUhX23Yl3QrgcqyAUzTOKA3rg987mTXQ9vG5GsX7JWVwKey8gSEp15XDtK9wHsBKy+uyXNyVUuTPxSraxeRjn+3VmgOlvZu6eBCcbXQOiHbg12kz97c5/K33t73La/zIQ9iGJR85FpBd0o2bp1fMl9v1gjdKORjrod6GPGlfFRehj1AQwCjgj1e9GXe5+HHtF/ojS10Jhv08k8WiFWMYlItvAaajPSFm20ItB8hiYuuwgKdEgTM8dqQ7nW4zamoTh8OXJ62/BfnGLWj9PXP/ktfiT7oMTSkfBTNzF2FpW/A1gGL//xwTEAC8l+1eRaaxRRqlY7wxdl91oCfbfsTXa76zVSC6NL1DKdtKGITjEOluI7dEqrjZCfAGM8+AHZjjJpHokqI1CTOEjGA50ey4ZXSdWuR8+ENbkrkjtPk37WHX8YQHTjCYqWATqe54QWGZUq88MWDPvgCzNZpABoHAJihsi8JmmKuvlVpiWdH2n6n2hZb3UL1QPqF3lIGnOl72ONL/YeV1Zj4syV2sEBowbvaosKKHZYr+hmYlvSOo9WJ67cJeiBppp96J+137lipaXndQN6vsA1/y6303PTTX3KHyPvumiE0TIq4AGIt8k1Hy0lUVBSLsqJQgrBXQ57WcuWVm2tbNHp4LbX4P5JejjeajSbN0lnkNOFNjXlsNPF6Fv71hqH6AZotZAD3sVaCYPIY6coeBIFcybxfh6MTrZFtikIAjfumoSGEPZIhJwL086Gw6Qb+SjQk8hyxYN1uBWFASA5FoABNn//p8+xUz8C40pr6Oo+Wpywfsb2/PtACK2ZthdL+7Nb0CHpDd8exO9k/X9ecgBChk4DtxAsv3WGPcmLy8Fo3uRVFuG4s2/LvubCpI3WosMd4IZhNZqOBm0djylepELDOU+Qn6AY280hc+stOEn1NiRB2OMSLF+M7GSuMwWLtGBTgO2KiOccIJHiNUOQbsy9KHrZKAOhY0EjUoIOocP/9+F0ItCJrZhI+HPHR4TudO9JzKJgDRgcgpMuQXOSbppJr3bSjN12aw/9Lm53awdtfTrE3/7aM8nFFV/mKdYswIotq0UMwFi4+0eLMnJ1JiXx7v5bhIdCHbWkul56oK9sb/EvjvMxNuXfON2CX6cZMlWJ6GOcaK23DxyXyGbxbpZyVl2XalojRRowr4OxI1krZc90HPLB9PffBUCr+fWFd5d1kGygFhVrSg3/tCWvQwcuOJiesAZI8IMwMBquxeUr2HwmG3xmbJc0GjlqvroVsoR8A+G8MY3ll2bB/BhRd7P9qVAmxAaJ1IJXgVpuc+3PQef1CW+zFsWg1W21h/4XgWyVBNi+pZmy50SDrttkuEJ/GokbYM3yr3VmgxkQe54fzJ2p5s6AsMCNy/MUxl+EJvO6IGJd2sehIOa41kauTRuqjAsnJ4xrwMVbYTftF6MLSkflP/7Uchn10P4byUwLChJSVTzxQb+9EZnPkuxRJfFYbtt0esWVH96kbkRouxk+pLP/pbHy0Itz/k1UXOrCvomiIp8RBw7rBoMKj6912v/UgA+xjeblW+xC7HYKnQg1MfVXooUFuLI+A0yo2gLrIGN0SjLxKd8AlxCbO4BdEOv6mnb9JQWXePampTDh/C8QEsRVZcMpK6+qVt1/Y8OOxyKuE/mA8Y1nVGgMLSG387M2pb59A885+zQvnhn+rR/jpE3mi1VFj54Fp+AmKgAcq+ZWR2LLTrPDWB7Bc5mI+1NAQxIK+22CYm86X2IGPvhwiUjYIWJ7WNHKcKdJ0vIodQrW8HM9rkwMw5y38aZ8BHErwB6N0XDREIFFUgmC9HWhZvr7GWGG25FhVZMFj3k01KIWWJbqMl0uRrYdEE9KZOTgDyUVQ8KEUTd6MgzF63ST27022NuaqkUVBejsPfprls9LiiFd91joWLvqqZZPN7gHs3Z9TnWJkEMGlfBOlaQgdJfh4n03g+W6lt7G9/5gfXaXmoP8R7R57CkcWvY5IUkd07M0bmI2iOMcYrO87Ukvdo7f3+KriaQ6CS4GoWB87ccRQxEjQsME5qLSXu7ns9J9hkWgChI2iEg9lhYmDyQWiGcZFPzbuXzfZR+EVhPMHmX22Tu/ehwyk7miwh/Iq6mSoZTvqnJ1b3D7Q33jenqeBZW9WCawd+Puf0IDI50qsQeaU/JgjuIDL0iCtMdqFhRMntc4yAf4beB7JW0q1y3+GPZoMiPfafiMxzEBUR0o8ID0K4/VQSfbyTS2ffGYCvnmwPNfJrWm+ukFVZifJCXK6Xcs9/rqjMGQ64s8l+fLAVOQftpnwILDbCLF2R9ccxcuObPbldgfqTH6J4X/ukqftC4WOeNKuXrCPaskWvKxT0B6LiGPSlPyhzp/IqJ/HDBiLVXNEcJ7Z53aQtiSY2wzTo9xvUXyYk6unqFlyS6GAv+X5fe3E7QFiK8AJYazeb9GHTb+odVtbKUEm49DzWPHwwzfxIIiHMHw6VMq0aeZDD7waL9mdyAOY8HgAGwxQAe63K5anoIgALbMF3jYoXwXhCJJvagr5Cz9sFa2n72eKeGMEqffFPFQ6HiPUf+fbZqN7NRdtN7vv2ew8c3KtUySVVhCQHHcYyW1f/YhlVI0V2lVXhELDvyrjfT31jPMNCqOa46jtA7Vrtj33nK+OZgvTWiFtO1SRw6Ab6QZj3tC+OIvCxhS/QOhFQlJVOizQIsiApz7oaJt3Kg+SDU/rkiyWACFywBazU8QRWWlXBpI7ODL8y8SGtnBB+1psxpUmgHYhWnAkFbZW0a+UhrpHu0d62yhD+Mt/bOjHRmV991Y+LZlziqNH9AcDDa1+6UzRw4TIdghi76Vbp3D7bLjxQj5lNly5xoOeDeKgLD6xbSDANQpZ2C6cWwUqyTcjVfa8Q9DjqTbnEILzrjDzPBIXPbXuAF7vQVCV8TV49+0/HrUfvMGX2b/EiOpo7sMrLSmzI1ybfF1zTF28+uUj7RFS6M3ILRLBRJnU0/VSFxIHulNquIs/GLp0nsqCpVDxUakFN0a56Fv6jE01dPHqg3GFnIxVKgKJqU4+mdWPzGj03Aq6U3gSEwbnRdJcUBsyBP/tYi2k2IQ0O/i6VyMDeA6TU42FDonX3E1r/VTnYpsf8txU+gZbHr25KOq01ldx0tPR9h3SmV2HN9LPob5N9qAZdHFcFsL8ne4soLMVad2nemBCcWKJw4bPYSpJVvYbpSFNZWqdysDA+WyXkZr+uCvGn5wLdzthmaCKYH52O2dlDusZGvi4ecIL05VO5CZvtRMuyAYjGgzqTA9FISchj1TP6/qoXcULr8ZJx342vEVdqkKLt2gTPOf8j02D9X74U7u71Cqd7bQMxTHy9VtcKOHpYR7K4ltfnz69KQZgO6xHIytAS+MaAs9vWZg+Xc/RkHrYDaxvJX+354RlHXXykOtjslFFoot4y/0y/Jup6vjS7mDsq9yv0aAil9zYkD8JgHgg2Eyl2yTU+hd3juH/4H90Is994n6BmPXbtx627Zng5Ej+0NwqrzsaxpdMVbXm9g8tvBVVguSonpwFRgBuoYb8xtR3kyR7ipV6pTO51hu0Jx4OVDjJzAoaAEUJlDx5I+PYCHbM5MCz9t103oNP3OJy9i3LHwy4cHTo0yWs+clMYcJChoA/vB9+Gyntk+i/h5uAO4/hJZ0HQHakSpoM8OTJKpUm19aMeemxrXxo26rZhfZKrPzyoMemrTs8Fw+q8yDHC49S8uF4poqxmMqzomOr3U2j38ZKI0f0XtMuleqSAun2kPWe6TmIHgrYWsAVaROYb+B/5vMlXfU7gN04dxG7jhcVu4n+ncyvXEUty0zE7xCyZ0aqtN880nK7ilQsq36ewZWwYgmiZVgn4IIxff85HyWkY9+Mcome86gxsDiSHmmoBW3HhPZgX3OpkVVpd9DJR6u5FryZ7bCAae2MLr1r1xOXmFqBgaHnw/YwIbY/ElHRRv5t5Ov5yf3w+rPGbYEMJfCjHrdQd2mrKD1XmSvjuGq7a+m4pYpiAcPU/2UM8vbQse4tXvcu4lArqM/FgYSwxGGRV8aejSxwOL7q4Jh2a4XlxaIXfvqcuLkwkFYxGiRyb1XxNZJN4u6mxYs/NdXd9v+hW0l4Y31ZxcFO6t1AjtRR7iSVzqEI5ioRbl29pgs7AwhXlIU83gPh2bxkyKj651PRCDS2V74AqJXUliD+TC5EE60qk7FOtwBlEqLvQQeeXtQjQ5xiJCgEXuPBQhHI2n1BEs/9/Ak3vi/YKGZPqGuCmGXRriKb3Z0tCeJAc1S4NrLeYbdTQK22AacOw5J79Z5aMkPL44HHYiX0Y3/zD+GhECDxFbssWA3GU8BDMzecPvkCn/JzQIpNgZVG7w0bFnu5zUfwaL9DCak3fI4lS6G5B3YgVQp8sJ0fRiwv7AgCpPvSoxLPBvVvrci8mtWSBNu35vfYXL2LfGGIbviMvXIyHNCP8sqERMoiULUtcp4x6NfWXUrV7mYWcgYNsLtnHKdaF3aANlH72UNX23l2G77TcaDBtZHEDwXU+JdhJYR3bIYjaYkf5x6NJKwZAhQuB+F7LGqv8ckGZseq5KJf/DRgi737gY9pB1w44NscMsyQbDZEcG7ylVuFw746NzwdB5BIkMGqxe/W6pPMGqAxUlhbOrhmWxA9PwsDmlLJZPw5A/NfQXSQuzeHyEQ8cujukSklbTc3UO8f7IekcXwwSyt661AR58QjL7OlTpqjF6LNNzC10w5Mb9bUBZuqh43RUWJ1kGAE3Y6IsEgULzRDWnFLEV/A1IEWida9sc/FsUtQXxLvvvU4R87zpZyPFT064lvlFFxCl2vYkKT6gxQRw0mgZDW/sg9mhcg3jmI2AipPnSW9AddRIzGsbaLz/Vwc8hD3mBH+wB1lDLZFK2/68rMZLHejyT1e/JDrkQi94fxXjv2IWcsXy8AaAYCPHLY+pD4gsat1U+CYVbqCDI50Bm36QHHOMGgDd4EYCqLTw3zSMFEQz0MVuOhhncm7IVDZiqYrtv+5tLEeMugu8vYs70qPgnLWRoPbT37qbLKasBCeh+ZBcTR02OkAim5OjFnJE1i5yeyV+J8DehiFy811Q4mgzwo6znTJYOEiwxEq2NI5qotYc9CKpI024ldprJ0cBzJmmsdWgpdi52BFw5XEPERGPf6Z3b3Uw7nejOC24NNdKuvdqHo0zIYIgHdIzbfNCYM0neMYHBHS1MTgB1tIw4crvEzF0mnoCPMau/QrffwJyz/DYV7YFxfeR4VS2WnFCAcgscU2rBC2Uhpmzkc2qWOg04oSqEP4tVzvnuLjXhH94dleQIAHmaOZPDL0vYeS/lkDvZWmUgZOgZgsTy+nyczQTax8ihH+38ysXpjF1nWlHesPlj4Uf2XA56IGwamVwF4r0yziksaZgRzsrcPaOTUVOxR38K+QFb0o8xym4KCxKu4/YT5tZkJ0JRKVuzpuO7e2WUBZyauJr/lvZCE2UGPg01YJRZq1vAvM03RUR7rsdtiNGaorE78fmKJYt7Kq6YrQcALceIJLzypRULTqkRc2O38EF5rEsW8j2IQsRgSCxTlNszVOIOXcAxtQVYW6hHUmUyT58YgQxXVv6IZsJy0pjFkKbu1zxMWiS8pOC0yc12rcw3V9gNsXnIiRfmT95OxjZuZWuMLLbSSJqN5EIFJG8ZpmWJXyyITTqHjDdEZVg3LH5h/nYR5QTGMvufhgeTPu6CNXTEdVSSbsWdCzDUqX+xoMd+CKgSRJCA9wczM6y7O9rCLozMFL9HGHdQlQGTW7vRR2ESCL5J2hp50FHbQclHQmnAom1iWJ0dHCP2NVYgUUCi7fAWyhPTQ5JkPUs6m1TCXKvtH0Yej6xmSwIN0oWaQ/GLYC2E42WGcsgQEo4wpYmL5p9+Dewsud201kPROsPMpuj82JH4qg07smgSYX9zRC4b7OAAki8fbvJPEV3+RrbsAsMxVqZQxYcpmTRB6AU9deihqvJN0/NvaHlv4GqnIg9RQAC/Kh+xUwlag4zbGoctnsnDPkwHJZfIWQN5EZzQ9qAobYcMZQxu5aRLgvPI1pCvdsKzj00jZO1MZiRc0JLSMIVq4A5l2Ayh7AuhtChwWx4m5dtDAaexZ3VkTLYMWNY1YqCBi4RxxoGaTK+Nln3SqwfQIN1MjHxiC25+HGOmckdaJbBonmSPeNGZOKxipTxB9EqlFbg0DGt6cTImVihTP9KZP8D4/IDkERn5aIUiPT6kgzqoDlw9cWc4Lo15rE2A2zABxaejlIDHB33wGbTYXgIgRN+HacK+JW6dsob3jTTk4Zzak9zxzsg46DS6DlXjYtPlinOWd8OonPiX35IiWCiXE4ApZX5+p1Yx3kCWXCofaXEPqEAYtxUdIElX+SMzrvy78aG7dpxjZJd1l13jtFYcm8TFmsowM2j4Z5Ym1wKOZ/9pjjVnorGO6Jn+dY59/o2HsT0NGEJEmwx3IMAXhaTblvCcR/Kof+FHZfuJfkM57DoAC+UwoEodaWKh/9S0IcCQulYVSmJLgKBu2TzWlW1f9TW2KiT24W1FNZQe08uWAjgjlRsqaS3pcsya1OTj+9stYGsJ/vLhPYmiDl8MKTRY7lUL2ptF4NJgUEZeyI+YhfRZy4dx4MY4ZshBev1aefTGFmYFvvHYiDj85H8V9Cw6M+dDq8liaV+g/StHTPtkgVMGZ4PEIfkL/WLDL1vqPz7Cfjhd8bUGWQx6kMYjUKlEkdgbBxcJTM2s+a+ty3eac8yYlJu4zCm4rfdgGTez8hWQwSTwHwGWj6cxONPoe8G+i4jKD15TCovSLzFzpcqLHeTXdYNT5UMC17Dt/tbus8ZedWYp+wgCnSDnUfgTl6ft3idAeO4VcfUIzXYoPfDtNNcwCDNFHxinioIXg6VWYxq6YXEP3hUlYsS7o4t9SVljzb17Bz4ZgJxFqQlCVqJwJWOvXhYm+FDr+aHuZHlRGOaDTgw9+qKfdkOZQKK5hxwZ9x9dT30CZnvEoZmYyzuHahhndC8j1X1Ivb0MLCXTtPPWBjUVPKkCdKhVfFKMsSAsSZDUjKT5CYt/ZTc3VsYfQMIvZUIMxXg0I3cHDdZUIizF1YaGuRobly0HEgHycHRBKYn2anVs6sZiwuCJMMCaVRCO8HB1/xRQG2fxpEsjpVfH2kGkYZlPU1bT/XXkU7XqDmToI1BKGxo+crJRpmn2GrwVznaQzQyEOBvGKx9xuwxU7itrHCARpUQ/7vLdIHhIcCVq/IBwYGciFgw5MB8wnVXm4cg55y+ITOfWxaG/+loof/BmEAjecAilK6A3+WpwumJ1Q91GeYuBpJpytlTj7GD41ACs3USEo4VWrclFgXBM+JRPEJ1oTS0YJFr1MKUtyTrnVdWt2QNyUt0TSVPcbgI67G0urjmhtKKU2gCBkFJX+SaYASVgTYovm0Oz+jC33dMlSa3reViOW+V+J4dX2RSQMgQ5r1LD+jqgfTULqWWrPYenuP157Sx6lUsWi3xWUskMNjtIH50PvgSSHXUtCAFrgcc5PjgnhKYV2qNXPlkPFHEdCkW4aYPYQalG+ogSdt7KNggfn6MqkII7CCgbxLGZBAho+x+19O+eQ6Rk1ovcfy8ncrKHOkeVkVpAfSKhXShiqXZUa6Cph1djbzPG5cPraVVTD0zJFHq0OghE5if9rjHgyEoqOyZ1FqOTD7qiw3YHM1KBA3XSKg3GDcOsd9aUgoeiKZ1kGp/hlx81wRs3iodxv0xpGe1f4UMlNo4syRPob0AXyJFzhxMEsCSuh1BPOc3h9FHwiIRqEubIuGICR6apBF5A/wtn47pzkqouiKrl78x61MrCKbR6LItuwrU2h84zMU+SjJein2BWNZl4V4squqRxrjrF/4am0kZw5bltG/IXCAS9XwKQ3eYGhxto/LEpwomTOruc2PRMGv4HZw9Pk/dhK4xTPGys71Xs/muUXRIHE1Yh+VBAqi/1Ik8dbhXozCCPl4wJwKGHM2C1YFWAc6a1z8glEYauNlOJJ6sFslQ/DJnhtm4ZYFJuYrSiAN7Q9Capl59xNv4BrDqDAUg0kQIu6MN8J9+uQhNMnvvb166tCm2JdjkPvocZDD9+2P2yDMphCF0MBK9ILjh5Ecr3aID2hL+wgRaZURocAs3DiubnGHznsZ0Ck/tXnJeke72YllGpZ+iqy00lO/23PUB6dddCM18uR5BpYeReVkvhrCzFO7Xps8nF3RoyW5OUBpuK6imsGTfgjGqBWV3EgtP0YC2QWYZ0sjjn+Gi4mVg7mCPzFmLvqaZFxH4/2M750gG9WmiuwWAQ/57zZcB3tBVRRJUENHTu3DvyUlw35vNqHmdGo08k+t3tSuAJJRJlF+Ncl5uhtVeop0m3QVy4RC+2N8YGsGC3gqk3V3sheD23RaZKEQhQE9K84wnKZ/neiufngKGLPAwA4hjJjrn4AU3wjmgyxIJZlvLj3I4wD2+N9yeyurpPQooxeXvXZhaJ47tPzYSRf4Hk1/33XUkDLLSR7C1qO6bXOX9EMHqv05J0ObAFJTB9EQASEILZwn3S2NEmCezlmoqJ3gQo4SIF0jTNGzPrDcpZD38+3rp7lNoHeeEZcgkjJmoEGbu9JdE+nm8Kh2kCOnxXxBb/HkPAdPCiPPpF+VKkReiOMna7/jNvBMy7AOtV166vhto1lJ7p0UMa7hP/8jn62k3+ch/gdEBgRQiK7L2AYJT78mOdSjak3oyBsTFz7CIMSxv0vNHRAGp5rHUoGOV0IeFKBanBmMtb7bF7OMBaOTgvQxCoTLpzBDa3NPKTV3i1/RMYUVHPKciQdvVC95RiNHBHzWCP6Kyu6IUfJaSEVOzUVUa/qmOMdEabyN9Cjs9gMXyBwiOxmqvK2g0+6GKoPIafPOuDSVOAiB8Eh1xMzKlRvjddihBGtVoL3uPACiysdPLBQodzWdDPA+5BHN7AGHZCKCvGhzxdn8e594atWGQ8UegK160YvTl8JrdmTwOwyh14f8K92z3lLwNSHH8pu1QRSfvsgP6OfIQtTpYOdFZkSrSKJokofGbzq20G8Zq+59NbHATQueKzR9JcfqGjH3GhBlQ4kyBCpi5ATuwng8YHpgpD79fGXud6vcKSqBpm4oTj7+qRDKfWCovGgCoob2DvTgOITO1R6hBXbFmmZ8kG6YmqngfOJzUuQXoK3x9XQFSVsUfBwtEQBm+AQ4IOWghAIkgnopukGY4QlRE5+vYoTFyRQe8wxs9QVnuN+kPxhgRykMIdus1DKksjfa1AoixDNJ4R06ChkXbb4oJEeQNia43uIsffLBiAo58t516J+pqKPWCBjaeiWE+1rCL/+kn9EYYPBwELgk/1nRhZLOPijsGEDsF+1lRt9K/+ZY2AYxkdJqnLizGzSnB2tDn1aAwEsEDLz4DE+65y1wOcTpJXt+7ZXDQNA6tP0yWJIzbZwXzPsZ+WZ4+muzrvgZFfVo2dQhgFU0+PitiuEZ1aKUAIS6gxdMXHlVXrxAQM/BU8Ep74EUtMMmntcHgVhd09YkaHFaOWJGVRvwUS422974dUkv2HCoizWRqBWz4DAboxzcwsHemrM6Vijl4e9SQ0vBr9GDEMMOAaAhERWj+8adiwulCxOgL4XJLdVNO/A3Dr4qtICu9wvyUdxvWgjgfICTvlUL5JcCwZ+58BGd0UFhH5KiBLZSQeSc8niH9phPuDbbPTQRXhdp4ULYZvZMa4B6MYFZgBased+5xIUFdojfBChPEAZ8DNQHsYvzjJQuKTa3ApA8YjuA/mdt67doK7xRoYuRp93wqoSHPAAUICjZJgBKHQNIsRz0K3/hQzT4NZk/p7xgpWulSYHF0lIvfb0VyvjRjr5ClH0U6tC7wzYeDRoukE1rPorJ6iIaEEhYi/+kMn5IvJ31DF1vwNIyOlpeYWnVD7PwAYd4gr1v3IsIOcOrLwgHkNK/w+X9OxGHpeS5osZChdJBUvi5I79zUhq8EW3FLwRH1EKBaWJtr6bj4ygWBLiJ9r2VuN5c7DmsVrb5vz6d22EX3F9r4p5/YIEcUOCu6IC5xI0cEQ+n88npTTT9yU7fxIMESO4zkjbIzoHLcOoFvaq6wNE74o9QZ5ZBmi7UqPHmTLYhjjTFizKvgFmH9hIfI+kyaGDSDqcf/XdxmPE70yulAf3thM2tXz0MfdHA531YN5VcCOnk/lPgyrStAiaYaSe3x/OkPq4R3DppXEmSIv6JbYCg7dyWf5m5mddq6qKl9xntsn9eLI1VcuVuuNRwoxOPhrfLwXqz7mLFfBH+LHpJJFgEZWhZj1jHyOHbWCETurvD8r6xxussybtto3T8i3TN/uJe4vwjc4yXH7PKmqJRiSVjHNjmbG4Fr0du6GVcvDCdzXTEICE2JpQAW3FwImeLkSFlE+iJax33yh4szBAhjs1dwTsVpziXKqZCywYcxOFFvw/CmRyooM+Z/Y6neJ9EGE/xgGfuJYioltaCNIMeBMjcZHl9g0PaQGeVh4wUn5rwIviTxDxGdDpZaGTlV/gs/EXZiBbniE2fylavjm3AOq/7Eq07tXhrqQ/9h+XTyo36DomoGE6go4x57KrnLZwCSiaTOu+ZGLcgCYSZAs56zLOY0hsMLwwgnUQ7h/Y1fXm1R9SXEJ8RhIAjkQCGRYv46rApmR5qTIXtZJ58f05JXBi8QhTgThTABa40znRAdTSynMAVeNVdKbZDEY9KN0ToLrw4Ephwwg+TycIokeg/CVCx+bguyRP6+Nxt4yawd3NKQ3ORTDsDDTEiquTPdoMzTjKMUSeOpBqqvACpl7KP5x4bcSMjjX/wI2jllUaOwOkggwTtY0FtsL0guBcdijXeqO+a6mKB4h6ZWCOjzOQ7VzKwYgRG965fn4mSx95EmwFd2agXwHgZzvXoFuWMO3VhofoPSZKJZcar94NDoyWNkuCxzgCme4/gY4jjfE1iaZx/j8YPCDO6RWqnu89u3pxhmtCPjQFYwPrQtB86GaUwVQ23jwbN39kP286nEwQeaMhQYRT2vHG8e9zgt+kdHM44ZjoloLT7QoXstgcMY0zS4N0fT/jua2vzaVRQZZSyR8pzHBcrUF/PqszWIOrF6pfl7i1LgCV4npoktv8Uj30YDSMHD+EfGKR2tMXiD1eX1u3+dZE0KIPYaBnN0zwwqYEMWW4fBaSIOD48mCynTysAiBsi7IB9egJhDEAN6uswjcFos4WDWD5rrqlCd/fVnBOG0xx14nxEBFLsEkzGSbE4VnIcXAsmlJHsOyPHOiZAKy6enLsr77geealbAQMNUAJW41VkEXjQj2W1TzMFt9IQkeJNhON43II/XjqXsBGRcUxr4zDQXlAAnf3lY0lat+Qcm6jFs1/i1nq9EA8+7XsFslj/mUlJ4jax17hBrGNEbRXAShk9jvtkG3WfsTYIHXRtr1XNuyL4Mc1sNFry6W/lqRIHvMPsMCZJpwt1ZT2YfMlqevfJBsOcchgPleif4M6wZ2XNvlT27+DFpf27gLd9LeVUiTQwcJ5Sr4Q9vUltouRLe+24F/mO3ayPEFpu9jkVpHpxHBCdmvBSDOIv+DwW/EClOFYFPtKgbtuFC5qgbShd4oFUsV8C3BqgfdQ6lgWqk/GS8XkIWEDZ0gg4d85cgdwPAIylnyoQ6QodV2KFAWlsRxrwdM7GeBNYxmFcTPJd0OgPykYL/N7JWKBj6mHHLO1EnACnLKFhFCypF3r2og24RyLOUNLsInKfZ5mxR9OECl0V898lch/fj47XCg8xE855BdPOhw9fktph9MWECgTUwxL+dOtuWs4p4BsqgVx9yPQoiiyiKUsEAaW3ML4X55KuXhFQiJ5aTKoMYrW3njUeHXXTK/kA3W2oRyZ0UNkK7uI7GL66B0GALvYnp7jT4YQFLrrfIR6/jzb8M7Aj82r0qEvezmjVJRLGBJ4Sb4nO2LYvF+Dy6w100Ik0cIuAPBuDbKX0icRVkeT+4TgFTKbB0gE3MWUccAfFFa5aAKJDPz4mI4AHBH96+ZfQXNN+bRS5O2ZWwlyBScupzwMfoiJfYAljIcLahhKR/BK4/CbziGB2cfA9mv92IAbIT65JDAA+7/uB+SMIbOj1HHoxg5CLoc/bOmeMeeHUGeJE9dGV3RQe6uAHHWjm9K122XBr5xQNqu6tnlTCQ/xeVglTRhdPL2DlrgCarSJwcfN5iFVJbB/FEOvZBiQ6UkFzdBYKbkaqOG0sEN2JeqkDcm97Xe+ZV02nAKWTHRBF7X/hREx+mhC0NoP1bSWBgpO9KVOCW7kknuJqDJi4CLcHrXG9fYWU8uw4WE8m0cUjuOUYlIPTKp5F0CKD6qpLR7VDhvxR4KcIwqKeJ8R5mwmUQpq1N30MNktDbaeypEXWC0BraJcN7dl24dlgGGbQUDZKAFGZfoQd6ZCNeVNTOO6zKA/RGYqs43AOHYubTsgPzVsDCz7kE2tjvg1y3QjeND7AZnnuMyLVVZFsw4CtTm4TI8oqBPi1LWZetbluSkHsO4IL86txvYTPBSgxN0gvgQV6TUhi1fTUEKp3R3M7QEHRPHQr/LaqRV79CXnS1PvZOmSuArrtxsemBL4t5QA6sXEa0UGVPAMHjTFjoQ25GMAPb5GGa1DzteZLAtZFLbZw+iUtNzoxM0jDacXsK5PjKnHeBwe8oIY/z+yN9qgvo4e7Cunk38T/ZM06nKPq9yehRfkZm+Xzhlclc0/T4FsJ2bNXfusdhRCMBWQtHgrUqJXDLzX0G9+cDKeL+aBx5WEEB3FFP81f7ClWXCp+f+XPk4x+5NXacQF3KbcwHRd4Zdxw6qQimfOYIsrjQtaYguzJ+xpJnWJmksqOyIncpOf9tbv5zIj14IWbNsVCjkfHl/OR9E/BevJYt9fYEQlyk3aW/Byj+wjE+Md+VC3Ls8F3ADcH4KLzT7E+NuF27eWj/nsKmiP/Vdz8eWuHw6U9gGgXy1WgAhsrL3aVfCnHLsEjBhiyN7rbX/Yj5IMw0PQk/3naUpJr0yN1n4QYr0rLVYTg2WaHr9qDzjWHq2IWIymi0GAyoaqE3MFcnC6VEI23v78k+8A5Tsxk4N5xDusG6MkCNIA6LzGd67j2rpN5BO44XD8vUb3Jly6qQ7F+puhI6ALgapAAq+kfmVUy1yNKscr174yCjKB0cTbTEAKE4mLA1x6v66GyRlNTmxgocVTnNSo5RYw4eORrplIvdgBtdLxvfX4MLmnZFZbajHJzCg9D8D4JfoBs+uRYzVGQtWH2k+Fd6k3T2MrJvWl4Y9oo9ANmJDrHt/JUmBzfppXkv7DeDNMzP8VQB0kSDfXyNgeLyE+Uh2U/eMC8el+MTwhoFI0BYwI3MAUdMUVBQcUErdeFc8r7YHX4OKHVk65LXAi/zwbAwoewxCRt9UGBzxzD+wGV8cz7tYolvlEBb2oMqkIga+DuWHSENGQofIQfNzd9D8sL0wX9qykY3Sb57Rm2F05oOHxZIOLFO2xGc0gSA805iz2Y6hemaO5JEGiuLfGDw0vgDlCIQoS7lBrmhHQ04Va4a+1TJo0kM+KEq3tzoKYKNvhuyDqBxOVcHvHsFggo59duQxsPvZediBQPE7TMIlGzWPSR1jUWzpd5wjaJTMd1wBQ4bG5SQ02xQmYPtRiGVZ2LPq4+wC1hhAs0sMJhAeX8CdgFOu+lNJfcg58RPaAC39WZwY166PN200S/bslg86WuUW/tRXZVYXxIMCJrKWNqgd2M/tyMPL7bfQctOzOexWSpWp8uVyZC5eCR3Ti1x+h8ncHO6JwpkKygr3LxnrgkYRmnx+sJH73BgylLpyGqybdZxSFcSKii+Fl5InOX9Od1T1UZ5K+5bEo3nzhkX7e5rhK4MHrxgYFTT0mCIrmpTDkeWHfS2Yi4tiGPybY1pvQQ5DJZT5KCwhn9r/quOXrrew58RQUeLn6mLr+U8FOhu3jJjZTh9p6C/Fmarh65qQONlKsiS9gOpDANCJlSTYZTl/Czo+l6Yw9BMPSmRTLDtOZOkvJvE9LE0D3G7geRpE/ISu3BCp8P2pqC2PWcaeeF8jZ3Ob+9HJ+iZHwe+lL2KvDpcUN3y3OYlxOD6IcawwHG4mWjVxxJVvcSohRSNbpAKEJExDmZq8BKXV/iladhVyA4/0UJ+QM9WVf4VDLtcSYTO2F5+E6mx27kIUUBFEY2gnZpWgaWKtVlIBiZxk29yZzoY6BKCsj/DhwSVp3CDWw8SrdiWiEdCPoSRXRRAGUx20YlyvKchiT8ccXSZ4hQSPaUPol2lcuqzZ+KNUW8fy5QPub3QMluUZpkDlMVrgUxFb9hlucCzpYIX6ADvwD8dBp8uFBBV77sgjD6qtlYZTVTU6KH3FHT4w+AbqNAnljChrjaL+nc3258VPJDVZkZOivI7wrYc5ha1hMZTu1ypeuiAGo5lIBGZHHDLWyiLbfaYohiDPc8zNLOJMovumVeEXOJF6yDad4BTS0zSokiqMuZVyuj0FFjsNY+GHT8MXO6VsBTZDX81Ig934Wz9uom9JHm4kRbQFbAiFXH2WrdilJ6v94jCqd5Pbr4lRgyjHOwoL9h7asBRI9itTHve4KU5mjFjYovFvBBmWbrR2aHpHXD9wuL8lbpq1cAEBMpdrbxDJ8Kwfk5NUlj2yjUFMQRxw/CzfE7Hsvr/Y3JCul9ggziksPkKEmZ4+N/jkkEobRHN2HbFyG7Hux4Z1fWnN3c4fhVSFzUtR4wAP6+2jcUJD3/HNVwgMwRlQI8YYMM04VlZ6ANiCELyxUYUnPI4DQ/Q9D7pCTsMe9UxZDoHvub6QYypcu5D9QoX5UBvwaIgXnzcgh0TDVqJFBcr/0GqY73B9ani6y7g5o0uRnlqrau1utHPC9kA/scCTLcYst4BzZusxIXAUNH7VfbofeWt03yNV1aJ178YUhs2sLtG8dycBzON0wdFRvjHkYlH39kj5BQDd8nAGg+eEvT5OHP6B5Syjt7AAydbwC9hWz+Itz+oWnAZidLDHg47HtaAdB2yIanXEYwo54pytQYlUp2LUVoxW0aAfFz8d+ZB9NqywqtvNwygNc1eOFoHraLU76oRrsES+L3rsfB8fAV3ts1UCRzKDYzwsRieu8pqwNkw3FoYhM3eMWdb5wNDLPxS88Htj7slPDdZRr+c1g8GL6eql1W+4QCUIvx0oqdi1K9wsMHwXS4i1oomkxsjkGLST/LBOFnYW3DF8mnzNwtMEQm4oGpwOJuOL+RI5lrpFWwnmTe9VU/bOOoDvkofdO2eRcRYDnTwxMbW3ftAOE0QAlw5EkO5ST8MpCgTEKfCaEGOtWKWiScQeBiwqGnWA22CDM5A3xZK4XHAwGGmcGL99EPpbPBeWihyMqAjoU4bc8NEJLjNRMBhgOMyrD7GCJn3aGCggmJCBGqHyeyecDZr4tc034yUjDU5XnUr0FdSDUGqem4EFIIikb9pIHRtB3I4QDlyp3HYze2uGHYLGhYKnE+cuDgyqEKVV7DkMYR5oK9ZXzBEEyAGdqPVUC5Gv1ANQP2OIpEXgNuRpkvB8z0xeHGq4XTEKpo6s8hJxUL4I0m+zTuTHmzI/e8Jb2PuemDAb6QwgRL9Zd4M2HgDiwLQjvhSHikSA3SUZPTA+IFrpNCQhIIVm5gpgAYiNa0wQNsu6SRlrqFt189yGYcBEJ2xVPZlDg5myISiQ99QtLK+evCfEqYjJru+C6fB3bIUGHVxOX0pGda/dUC42Ve/znIWbX8cIUC0L/yf3uVV/+3AZ4r80qcyxrp8jxT3A4uAYsgNFTQ2kwHkHNGROxRbLkFWeTvSIbU6Ek4speOSjS2S1Q7x980YMk1J+/CGr/+k3/Z48wcGtUd8JUlgowPv30as8+MVuoMEPJfYD/XW1rzyNH+IDsz6rUBnmduMYJe2ztmYY8D6WVQAZ/zhaUWW715svZ3WaMxNKXzjoYbc4w8B5qz8wo7lWaDImG9Qh9oF7TdPmFqFZwcPLWoHpIHKefMi/XTHjUgwsFwRqh/ihgGOGBD7QQaBOoMSGRLS+cnXa3gXNvThALMk8QVJoSaJRlIOIdXoDISq9v+kXYQBXyH2QIBLYx/hj/NNIlgfigUrViDjj0xivDHh1BEj24Xin6EYgqQ1nHMtx1T4qAqLGGSxW62DQl2PQrsVissntjK4/eFDk+wOW4sc1sO1BckkY04yhli0fYD4ACSN2QMZUhJh95MVKQILA9N9uzGnixDg+VJrUiI0DgN1WLTq3hV5sI54sNZfiLgxcXjaVICMMo6k5qvaOpnuBqGAIugUNhQS8yhWNJH3rmgfsEev40gmozAIQM4O+s7+DiIfoz/LLWJxmgArXMSRmfZLaUiWTTvSW0DPN52GckeROW3lDH1SdWkKq1gdvbc/EltUJnFpY0RXwJXSpAucPHDKSkuX8JeYGgadoNyDK+b4DCbVAX63uDuh95Bv/HkxSId36AeZZiemKWigOMRfSuYAS5LRBWP/oAWsPj7cUCu2VYKg8uFuu05MvnfJsTtrQ4SdryvDj6QICOFLcyDIA65T8XfrI4hjk2gGMwdEbqDWuSzy6TIZdTrj8HfshNApm3izIUymKkU+zZRNvGy37M9f5k2gAOLp+Rzxtt0hro8YzQS05AkREX4I9IlV1ZobOlyTVI4VcNWhCUXIcu1GCI+cYxpWbRjCiwMF9YNaltex8v2Uauw9XzhoXUwjKN1BIAPQds/lL/LJ4JpPXPxrjFxBRaq+tVVP+iAyFlLXOzXAoDpnq2AdoEj1uAhYAHwMtIsQ4Mv03/Qa0BGSQKz0qgTQ78PljIVrZcwmjdDU0INhiNR1ZC426dfV2R1vBgQhxxRi64wY+A0dwR0ogUXtOwyDDepXt3tAu9hamip0W2x6JButEHIi4+TdV7q9DONbByUn4WzSkmJouWid4OVysqbc1ETDxUHgk540UCzWDxskgGyPg7xomo5zQ9l7vrwc6UMbuXa3zpIoaF4ZLpj2MMGTc4d77K7a6kEXwUHhSJRakBJDlr3Tl458+GQenxrTVPkqPWv+5MS6sJ+GirfVuV4K3AdSaneezGVOqe0Kea0VAU2u7LJmHpDlJwwV0DeHFY6ErSi/09wYDh6BrmbErNvBqDlqOA6iP7V21FWvK/V7MjlWfjGfqhhYpQV+RuFC7o+cKwu4TYZ1HW6EsmBA8Jpbmdq5YybjJSoFpqOd4ClMDAfqPnHQ43jMu2YBRaJpwG6DUU/WxboDPAtg8H8QsnH6V9I3+gzEqqDjAztOoS1vLtxjC571iNY2iEuVYlRUZZMnGIEkWUVSMc+iV4NWJZqDnjOqP93vVGEkYajxaqpeoqox9LrKlShxk2EjpolAqXJ0qsk3IeWl66Ah0IAEiwVQFWSxlcUbxPRbtaCJVgb5Eu2vE0xj4zyz9tRYcexSupS6DL05LZMaJY+ah4kw1pw3CV/2MUcwjE1xXR2CMQPnm96xCS4G/KLON5JTcQC6sy8F5HQG2pKWt/9M3l/rVa7hXKTSnBsv4qfDsoH4lUrY8lPm8xVR3AWT0+0CnmQe2StoMxBksLBqJ5zbOv8USBhev1tHgYzrACHpzGocGpJPB4qtIsbFR4EAGsP7O/NKWqkNLDpQROA+860dSKrJc3JbKdY13/cgUIflpv36N8B9zbjoEy24N98A9yfKO4Tyy6HXGkI4ynsPnbIGqZ6hAG0V7k2P8vqGyNRxf8L2DI8oPxtZpR2eZveeYPuoRgKppD86JexI74CQUkelSbcFZg2rdgFZK6r0lDTHt9tjPmw26rIADLIAvpf7FJ7FK9M9VdNH/ObZkjuE0ir8XsFD3nKaMqx0TCg5Ut3oJQ69D8U9MWwBDIwF3N5eO+aEQ7zLgv2BVs7RMFAt40Q5WPaDKIIVnbfEA+AEb3BivF8VyfJnpLVWvCt6YTA5IvFFs8c1OdWNYloANcufjTB6+sbMxGD/7+HNghhAkfoVPHxH3UAOlJI85lVriUiGH4E7gaAWHqsyZLw5lkBSexQEkHkRmxiFg0sUIwT2NVTovg8h9yKJFa8xAW8wTsg9L6DVcyq4G3yOgsSihdsD1A1wEx9EBFoMre+VAwY9BvTxjMiS7shbMI8eGSuuBUxyKgafwtHjup9bvmvR2E8//+YXYZMw4tt/lZ3P3pN2cIQ6wT2+LcLAK3ZIjW+6s6CucVBc7nHmbrnlXUIy0LdYGvFb9lg8JXPpy4QYSqRbMu7HqgYPHd8sfFxf6VgPgB/T2ywbjqMaT0+IYC0eiRM55cGRps+X248DQFnuTWF+tvNG9PYkwmqhSbndoeym3t1RIhp46IMfc9CCSRiCfVEAN6BhVqTU3OF7bVkGH8BuMIQLjpVwMw7wA/cg62sBHCaDit53IOPwSB2koBA5ZDG3kvyleW1+Q+qFs3rHJUw9XHUxBMM350QRggrZbdKYytZafwvPiHEfH7YDu/N4g1vAxB5ZltHYwvXEgXSeFmxZpGMbrIMJXNSqo3zUch4AeRZnWDQVe7NSWPcC0lsN4TiJm6UYb/EkWaXs0zAtdWgNO2l5Ni9MAroVFjSumOLSGWhb0t24iQFuyQ8hIWppcM92tHpCA9Zsd2rSJFoEUtHmlYmhxMA5B79D6kgcYVP6N6d6C+INKhasR4ZXFeDcwWXGXaABaCUvLvXKVKXlZSUPgEWiT1OFrDa4OVuO6whX5nEl5FUL3SLOJPFmfb1ky4lZubiV3GZcO+gprShvQWuezdVaDeyupLic/S5kQ1mDM3wOlTJ8oaxl1mT7EX/stI/1oYyPb7E6dO2JYECcZ7H+IlTFp2xUk7cjcnYdK+VDkMEO05EmXMIhA/QssjCnGr6gPdKew4rKbcebMmKXsmKXUGR4JBiqPNSZiAZk8vAf3CG66Bn9N2lqRV4XnYG0XcwkozgeYYpHHGphFnLEGqZGHUFTPwscVJkXzG+mQFxf4PfEJi2oxQLDHgwHbWDe39rH+w3HCWsJYnAVtmamKPBxhuXY6e18wNUQgoeNFt9d67mB4OszUJmT7+gS9/3P+29VbuC6uUeSlxpYsqMqX5ePeRleACUdqv9g43fPTWasBAeqf0QyizNOA5h9H555gNqwI")

local ok, err = pcall(main)
if not ok then
    report(err)
    disconnect()
    if screen then screen:Destroy() end
end

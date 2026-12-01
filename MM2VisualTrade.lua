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

-- Each side stages its own hypothetical stock from the visual collection.
local bag = {}
local trade = {active = false, phase = "edit", revision = 0, mine = {}, theirs = {}}
local function count(stock, key) return stock[key] or 0 end
local function setCount(stock, key, n) stock[key] = n > 0 and n or nil end

function VisualTrade.invalidate()
    trade.revision += 1
    trade.phase = "edit"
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
function Settings.mode(player)
    local mode = player:GetAttribute(modeAttr)
    return (mode == "Last" or mode == "Random") and mode or "Off"
end
function Settings.toggle(player, mode)
    player:SetAttribute(modeAttr, Settings.mode(player) == mode and "Off" or mode)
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
    local i = 0
    for value in source[1]:gmatch("%x%x%x%x%x%x") do
        i += 1
        palette[codes:byte(i)] = hex(value)
    end
    if editable then
        local image
        local ok = pcall(function()
            image = assert(Assets:CreateEditableImage({Size = Vector2.new(40,40)}))
            local data = buffer.create(40*40*4)
            for n = 1, #cells do
                local c = palette[cells:byte(n)]
                local offset = (n-1)*4
                buffer.writeu8(data, offset, math.round(c.R*255))
                buffer.writeu8(data, offset+1, math.round(c.G*255))
                buffer.writeu8(data, offset+2, math.round(c.B*255))
                buffer.writeu8(data, offset+3, 255)
            end
            image:WritePixelsBuffer(Vector2.zero, Vector2.new(40,40), data)
        end)
        if ok then pictures[entry.key] = image; return end
        if image then image:Destroy() end
        editable = false
    end
    local result = {}
    for y = 0, 39 do
        local line = cells:sub(y*40+1, y*40+40)
        for startX = 1, 40, 16 do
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
    for _, strip in ipairs(strips[entry.key]) do
        local bar = frame(tile, U(strip.x/40,0,strip.y/40,0), U(strip.width/40,0,1/40,0), strip.color)
        if strip.gradient then make("UIGradient", bar, {Color = strip.gradient}) end
    end
    return tile
end

function UI.library(parent, onItem)
    local root = frame(parent, px(0,0), U(1,0,1,0))
    local view = {root = root, group = "All", owned = false, offer = nil}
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
        icon(r, entry, px(4,5), px(39,39))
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
    function view.refresh()
        local ancients = view.group == "Ancient"
        local query = string.lower(search.Text)
        local shown = {0,0}
        bagButton.Visible = not view.offer
        bagButton.Text = view.owned and "Catalog" or "My items"
        search.Size = U(1,view.offer and 0 or -116,0,30)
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
                r.change.Text = (view.owned and not view.offer) and "−" or "+"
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
    for i, spec in ipairs({{"Last", "Last Traded Player", "Use the last recorded real trade partner."},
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
    label(parent, "Last real trade partner", px(0,178), U(1,0,0,23), 14, C.sub, true)
    local field = textbox(parent, "Roblox username", px(0,206), U(1,-87,0,36))
    local function save()
        local name = username(field.Text)
        if not name then status.Text = "Enter a Roblox username (3–20 letters, digits or underscores)."; return end
        player:SetAttribute(partnerAttr, name)
        field.Text = name
        status.Text = "Saved for this session: @" .. name
    end
    button(parent, "Save", U(1,-80,0,206), px(80,36), C.purple, save)
    field.FocusLost:Connect(guarded(function(enter) if enter then save() end end))
    label(parent, "Saved on this client for the current game session.", px(0,248), U(1,0,0,24), 12, C.sub)
    local function refresh()
        local mode = Settings.mode(player)
        for key, switch in pairs(switches) do
            local on = key == mode
            switch.state.Text = on and "ON" or "OFF"
            switch.state.Position = px(on and 11 or 30,0)
            Animations.play(switch.knob, {Position = px(on and 45 or 5,7)})
            Animations.play(switch.button, {BackgroundColor3 = on and C.purple or C.row})
        end
    end
    local function readName() field.Text = username(player:GetAttribute(partnerAttr)) or "" end
    table.insert(external, player:GetAttributeChangedSignal(modeAttr):Connect(guarded(refresh)))
    table.insert(external, player:GetAttributeChangedSignal(partnerAttr):Connect(guarded(readName)))
    readName()
    refresh()
end

function UI.tradeSide(parent, title, index, offer, pick, remove)
    local box = round(frame(parent, U(index/2,index*4,0,36), U(0.5,-4,1,-86), C.panel), 9)
    label(box, title, px(10,4), U(1,-78,0,24), 16, C.ink, true)
    local name = label(box, "", px(10,27), U(1,-16,0,22), 12, C.lilac)
    button(box, "+ Add", U(1,-68,0,8), px(60,29), C.purple, function() pick(offer, title) end)
    frame(box, px(6,54), U(1,-12,0,1), C.line)
    local list = scroll(box, px(6,61), U(1,-12,1,-67))
    make("UIGridLayout", list, {CellSize = U(0.5,-6,0,81), CellPadding = px(5,5),
        SortOrder = Enum.SortOrder.LayoutOrder, FillDirectionMaxCells = 2})
    local tiles = {}
    local function draw()
        local offered = {}
        for _, entry in ipairs(catalog) do
            if offer[entry.key] then table.insert(offered, entry) end
        end
        local n = math.max(4,#offered)
        for i = 1, math.max(n,#tiles) do
            local entry, slot = offered[i], tiles[i]
            if not slot then
                local tile = round(frame(list, px(0,0), px(0,0), C.row), 6)
                tile.LayoutOrder = i
                local plus = button(tile, "+", px(0,0), U(1,0,1,0), C.row, function() pick(offer, title) end)
                plus.TextColor3, plus.TextSize = C.muted, 22
                local qty = label(tile, "", px(4,1), px(32,18), 10, C.lilac, true)
                local caption = label(tile, "", px(3,56), U(1,-6,0,23), 11, C.ink, true)
                caption.TextXAlignment = Enum.TextXAlignment.Center
                slot = {tile = tile, plus = plus, qty = qty, caption = caption}
                local function subtract() if slot.entry then remove(offer, slot.entry) end end
                slot.minus = button(tile, "−", U(1,-24,0,2), px(22,22), C.panel, subtract)
                tiles[i] = slot
            end
            slot.tile.Visible = i <= n
            if slot.entry ~= entry then
                if slot.art then slot.art:Destroy(); slot.art = nil end
                if entry then
                    slot.art = icon(slot.tile, entry, U(0.5,-20,0,14), px(40,40))
                    slot.caption.Text = entry.name
                end
                slot.entry = entry
            end
            slot.plus.Visible, slot.minus.Visible = not entry, entry ~= nil
            slot.caption.Visible, slot.qty.Visible = entry ~= nil, entry ~= nil
            if entry then slot.qty.Text = "×" .. offer[entry.key] end
        end
    end
    return {box = box, name = name, draw = draw}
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
        disconnect()
        if sizeTween then sizeTween:Cancel() end
        local shrink = Animations.play(win, {Size = px(width,0)},0.17)
        shrink.Completed:Once(function() if screen.Parent then screen:Destroy() end end)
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
    local selectPage, refreshTrade, closePicker
    for i, name in ipairs({"Player", "Visuals", "Main"}) do
        pages[name] = frame(content, px(0,0), U(1,0,1,0))
        pages[name].Name = name
        tabs[name] = button(body, name, U((i-1)/3,0,0,0), U(1/3,-3,0,32), C.panel, function()
            selectPage(name)
        end)
    end
    local visuals = pages.Visuals
    local home = frame(visuals, px(0,0), U(1,0,1,0))
    local deal = frame(visuals, px(0,0), U(1,0,1,0))
    local picker = round(frame(visuals, px(0,0), U(1,0,1,0), C.panel), 9)
    picker.Name, picker.Visible = "VisualInventoryPicker", false
    local pickerTitle = label(picker, "", px(10,4), U(1,-85,0,30), 16, C.ink, true)
    button(picker, "Back", U(1,-71,0,5), px(62,27), C.row, function() closePicker() end)
    local library = UI.library(pages.Player, function(entry, view)
        if view.offer then
            if not VisualTrade.change(view.offer, entry, 1) then return end
            closePicker()
            status.Text = entry.name .. " added to the offer."
        else
            local delta = view.owned and -1 or 1
            VisualInventory.change(entry, delta)
            status.Text = (delta == 1 and "Added to collection: " or "Removed from collection: ") .. entry.name
            view.refresh()
        end
    end)
    local function mountPlayer()
        library.mount(pages.Player, px(0,78), U(1,0,1,-78), nil)
    end
    Player.controls(pages.Player, library, function() if deal.Visible then refreshTrade() end end)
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
    local tradeStatus = label(deal, "", px(0,0), U(1,0,0,30), 15, C.lilac, true)
    local sides = {}
    local function pick(offer, title)
        if not trade.active then return end
        pickerTitle.Text = "Visual inventory  /  " .. title
        deal.Visible, picker.Visible = false, true
        library.mount(picker, px(9,43), U(1,-18,1,-51), offer)
        status.Text = "Choose an item from your visual inventory."
    end
    local function remove(offer, entry)
        if VisualTrade.change(offer, entry, -1) then
            status.Text = entry.name .. " removed from the offer."
            refreshTrade()
        end
    end
    sides[1] = UI.tradeSide(deal, "My Offer", 0, trade.mine, pick, remove)
    sides[2] = UI.tradeSide(deal, "Their Offer", 1, trade.theirs, pick, remove)
    local accept = button(deal, "Accept", U(0.5,4,1,-40), U(0.5,-4,0,40), C.green, function()
        VisualTrade.accept(refreshTrade)
    end)
    button(deal, "Cancel", U(0,0,1,-40), U(0.5,-4,0,40), C.red, function()
        VisualTrade.reset()
        home.Visible, deal.Visible = true, false
        status.Text = "Local trade cancelled."
    end)
    refreshTrade = function()
        local labels = {edit = "Editing offers", waiting = "Reviewing offers", ready = "Ready to confirm", complete = "Confirmed"}
        tradeStatus.Text = "Local simulation   /   " .. labels[trade.phase]
        accept.Text = trade.phase == "waiting" and ("Wait  " .. trade.seconds .. "s")
            or (trade.phase == "ready" and "Confirm" or "Accept")
        for _, side in ipairs(sides) do side.draw() end
        if trade.phase == "complete" then
            home.Visible, deal.Visible = true, false
        end
    end
    closePicker = function()
        picker.Visible, deal.Visible = false, true
        mountPlayer()
        refreshTrade()
        status.Text = "Build an offer on either side."
    end
    button(home, "Start Visual Trade", U(0,0,1,-49), U(1,0,0,49), C.purple, function()
        VisualTrade.reset()
        trade.active = true
        local partner, note = Settings.partner(player)
        sides[1].name.Text, sides[2].name.Text = "@" .. player.Name, "@" .. partner
        home.Visible, deal.Visible = false, true
        refreshTrade()
        status.Text = note or "Build an offer on either side."
    end).TextSize = 17
    selectPage = function(name)
        if picker.Visible then closePicker() end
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
thumbnails = {
    Candy = {
        "211c2b 000000 000000 000000 000000 000000 000000 000000 050707 0d0d12 0f0d14 0f0d14 100b0f 1e0505 0f0d14 181516 242020 272828 360b0c 500606 590505 660303 3d1010 392223 383939 4b1b1c 5c2021 4f3d3d 602e30 770505 8e0b0b a90e0e 811e1e 7c383a 923639 a71414 a42427 a53b3f 535555 635b5b 815859 756f6f 9a4a4d 9c6464 7e7d7d 8e8687 a78b8c 989c9c a69fa0 af6d70 b08b8c bf7173 d37373 b3a8a8 bba0a1 c19496 c39596 fe9595 b9b4b4 b9c0bf c5c8c8 d8d4d5 d6dddd f8faf9",
        "FAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.911111111111111111111111111111111111111.A11111111111111111111111111111111111111.A11111111111111111111111111111111111111.A11111111111111111111111111111111111111." ..
        "A11111111111111111111111111111111111111.A11111111111111111fmjRF1111111111111111.A1111111111111111c__zbhR111111111111111.A111111111111111Amzlmboi911111111111111.A111111111111111O-wyrYkwG11111111111111." ..
        "A111111111111118ioomiYwhD11111111111111.A111111111111111QbaM9ikWD11111111111111.A111111111111118XooCHiggG11111111111111.A11111111111111Rw-y8HggwO11111111111111.A1111111111111Fgtld8IYrlF11111111111111." ..
        "A1111111111111Hqqe81SmyR111111111111111.A1111111111111FWpvhOlwgF111111111111111.A1111111111118MJKbpohgQ1111111111111111.A111111111111CWTTKJXWLIDD81111111111111.A111111111111ITUZUKLLKTVUTLM11111111111." ..
        "A111111111111CCDIIKTTJLUZZZF11111111111.A11111111111111119SWTTTLLUM111111111111.A1111111111111111OrxdJVUTT9111111111111.A111111111111111AixuR8PZVJ1111111111111.A111111111111111HwhhO18PVP1111111111111." ..
        "A111111111111111HYah1119MF1111111111111.A111111111111111MUsl1111111111111111111.A11111111111111CSsxH1111111111111111111.A11111111111111fwywC1111111111111111111.A11111111111111iysd81111111111111111111." ..
        "A1111111111111OrnpH11111111111111111111.A1111111111111GWajG11111111111111111111.A1111111111118PYxd111111111111111111111.A111111111111Gwyl9111111111111111111111.A111111111111FmtS1111111111111111111111." ..
        "A1111111111111FNF1111111111111111111111.A11111111111111111111111111111111111111.A11111111111111111111111111111111111111.911111111111111111111111111111111111111.........................................",
    },
    ChromaFang = {
        "211c2b 0c1016 0f1720 1d0d20 1b1525 17192c 23162c 191738 15124b 1c1b5d 2c0f30 2c1d2e 401d2b 61212a 782124 321239 37163e 33174b 3b143e 3c1852 42154c 49134f 912243 5a1c76 102f31 1f2832 182f3c 1b2d49 202e60 23287a 1c383d 1b3c3c 114040 134245 268839 1a3b58 214852 23626a 268a8d 5f2823 3e4c27 6a5924 358127 677225 802427 962b27 737128 8c6327 8a8c27 998928 27992e 289953 28958f 47432b 4a2e2a 842632 b52b2b 32a045 2aa789 61a32a 9da92b adab2c 2aa9a9 2fc5c5",
        "..........................................CB.....................................BCEiC....................................iCiuiC..................................DjBEuE................................" ..
        "..BujCiE...................................DujCEd..................................BiEjCjf....................................dlslf....................................fnrmh............................" ..
        "........fzrmh....................................kzrmh....................................kzrmh....................................kzrmh....................................kyehg......................." ..
        ".............hxVog....................................goVoY..P......UP.........................goPppPQW5....PX5.........................YpUwwaPO2....UO4.........................pwUq_bPO2....R1........" ..
        ".................PwqUq_caW2...S54........................Pa_cUq_-bO2..S82........................OPb_cUq-PRQ1P934........................2OPq_cUca.Z2T84..........................2Oa--cXWQS9954A6......" ..
        "...................2WaQaWXO8914AJKG6........................1OU.QR8843JH6.BF....................P....1QZR789AAJAA6......................UU....15987JNAKGIF3......................OUQ..RT813FLI6..GF....." ..
        "..................2OZT9766JGGFL3..G6.......................115143HFFB.FN3.B..........................44.AH3AG..KKA..............................6K.3IF..KI6..............................F..4FF..FI3...." ..
        ".........................6B.......3MC.....................................BtjB......................................CD.......................................BB.........................................",
    },
    ChromaFireBat = {
        "211c2b 2f2d33 313132 353434 333538 2e2e48 0d1186 0c0ba3 0d13c5 383938 13751a 07970d 11b10a 0bce0d 16fa19 343a3b 24455f 107f50 078482 0554a2 0488a4 045ec7 018bc5 05db49 01be75 05ec7f 01b0a9 01d9a5 01becf 01e4d5 393939 3a3636 502b2a 951d18 cc1a0d 393939 3a383a 442057 6c0d69 9e0175 5c00a1 5c00c1 9e00aa a80cd8 4f432d 626e1e 5fa308 4be50d 73d30b ab4b18 f06106 b6a70a f1a502 b2e205 ebe403 3d3d3c 444240 587f70 919868 ba824f 6f769f 79a0a0 a3a29d c2c7bc",
        "142222222222222222222222222222222222224.3uttttttttttttttttttttttttttttttttttttu.2tUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUt.2tUUUUUUUUUUUUUU9UUUUUUUUUUUUUUUUUUUUUt.2tUUUUUUUUU999933V9FFUUUUUUUUUUUUUUUUUt." ..
        "2tUUUUUUU9F33333V34WWFUUUUUUUUUUUUUUUUt.2tUUUUUU9WW3WWWWW3WYXFUUUUUUUUUUUUUUUUt.2tU9UUUUFWYWWXnXXXnonVFUUUUUUUU944444at.2tFF44FUFWYYXnxnxoqqqi19UUUUa44ttiiiitu.2tWXXXi41noqxxxxpqsssj144Ua4tjjkmmmmmkk." ..
        "1inoooonjpqqqpssssssspjji49jkmmmmmlllll.2tipqqqsssssssssssrrmmmmkjkllllllllEEEE.2t4jppprrrrrrrrrrrrmkkkCCDEEEEEEEEEEEEN.2t49kppmmmmmkkmllllDCBBBDEEEEDEENNNNNNH.2tU4jkkkkkkCCCCDCDDDBBBCDDEENNNPPPPPOGV." ..
        "2tUaABCCCCCCCCBBDDDDBBBNNNNNPOOPRRTRHVt.2tUaACABCCCCCDCBBNNNHHHOPPRRRQQRTTTKVUt.2tUa2vvuBCCCNAANOOOOOIIIQTTTSQQQSTSGVUt.2tUVF-u1ANOOHuvvORRQIIIIQSSSQMKMKMMFVUt.2tU9F-v..OOO.uu-zQSQKKIKKMMMLJJGGGG5VUt." ..
        "2tUU2v_cGQQQ5..v_KSMKJJLLJLLJG4VVVV4UUt.2tU9VIzvIQQQGccy_yLLJJ6J88874VUUUUU9UUt.2tUUVIKKKKKLJv-__J8876677875VUUUUUUUUUt.2tUUVGJJJJ6687y-v78777676bbVUUUUUUUUUUt.2tUUVGJ77667777778877777bV59UUUUUUUUUUt." ..
        "2tUU9577776667777ffeeeeb999UUUUUUUUUUUt.2tUUU46777777eeeeffeeeca9UUUUUUUUUUUUUt.2tUUUU95beeeeeeeggggggc9UUUUUUUUUUUUUUt.2tUUUU999Vbcegggggggdgda9UUUUUUUUUUUUUt.2t999999999aabcdgggddddWF9999999999999t." ..
        "2t9999999999933VbccXXXXWF9999999999999t.2F44411111111222222WXXXVF9999999999999t.1WWWijjjjjAAHHHGGG6bcc2433333333333333U.1XYooqqssrlENPTTML8fhh23333333333333339.1XYxxxwqsmlENPTSM88fhg23333333333333339." ..
        "1XY_xx_ww-wwvvzzzJyyhg23333333333333339.1Xx_nx-----v--z--yy_hg23333333333333333.1XY-_wwwwwkzvzzzyy--hg22222222222222223.1XYooqqssrlENPTSM88fhh23333333333333339.........................................",
    },
    ChromaFireCat = {
        "211c2b 29282e 323034 343534 323439 383839 181e78 191995 1a18a6 1c19c6 393939 373938 26572f 1b9e10 139c30 1bb21c 1ecb1b 1b5472 148379 114da1 107ca3 1150c2 1179c0 11a472 11c770 13a6b2 14c7ad 0fd5d6 393939 403333 801d1f b21a1b e5230d 393939 413144 791466 580f94 5912b6 99119b 9210bc bd0adb 42482f 886b1f 47ad11 77a716 5fc415 94d115 d15918 d09c1c c3d215 e0d416 3b3b3b 3d3d3d 3d3d3d 3d3d3d 3c4b52 3d3d3d 42473e 5d5e85 6e9986 af9461 a1a398 9fa2a9 bbbcb7",
        "14222222222222211UUTT122222222222222224.2vqqqqqqqqqqqpTTUWVUTTqqqqqqqqqqqqqqqqv.2qAAAAAAAAT5A3TVWWWVUVT4AAAAAAAAAAAAAAq.2qAAAAAAABUT42Ulllllllg4AAAAAAAAAAAAAAq.2qAAAAAAA4UVTTllmmmmmmmf4AAAAAAAAAAAAAq." ..
        "2qAAAAAA55glggmmmmmmmoog245AAAAAAAAAAAq.2qAAAA544Tgmmgooooooooog3f345AAAAAAAAAq.2qAAA54ffgmmnmooonnoonnkiiifq5AAAAAAAAq.2qAA54gooononnnnnnnnnnkkkkkjhB5AAAAAAAq.2qAA4vmnnnnnnnkkkkkkkkkjjhhhhC45AAAAAAq." ..
        "2qAA5qikiiiiiiijjjjjjjjhhDDDDFE55AAAAAq.2qAA55iiiiijhhhhhhhhGGGDDDDDDCFCTAAAAAq.2qAA54hhhhhhhhhFFFFFGGFDDDDDECECB5AAAAq.2qAAA5CDDDFFFFFFDDFFGGFEEEEEEOOONv5AAAq.2qAAA5CDDDFFFFFFEEEEGGEEEEEEEOOOOtTAAAq." ..
        "2qAAA5CEt3DFFEEEEEEEOOONNNNNNQQQNtTAAAq.2qAAA5CxwtCEEEEC2tNOOONNNNNQQQPPPtTAAAq.2qAAA53-t..ENNC1xtxNQQQNIPRRQQPPKtTAAAq.2qAAAA3x-..INNC..._xPQPIIPRRPPKKKqAAAAq.2qAAA5BI-xtIQQH...__KPPKIPPPKKJJH5AAAAq." ..
        "2qAAAA5IIIIPRRPt4w__KPKKJKMMJJJJ65AAAAq.2qAAAA3HIKPPIIPKx__wJMJJJJLJJJ776AAAAAq.2qAAAATHIKKPHHMMJHHJLLJ7678887776AAAAAq.2qAAAATHKMMJHHLLJ767898778987777YAAAAAq.2qAAAAB4JLLJ66689777788778887776BAAAAAq." ..
        "2qAAAAAA467986799877888778877aaYBAAAAAq.2qAAAAAAAT47878999978bbaabbaaaaYBAAAAAq.2qAAAAAAAAB69988bbbbbbaabbbaaadY3AAAAAq.2p555555A5B46bbbbbbbbaaddddcccdY35A5A5p.2p5555555553YaaadddddcddcdcccZY3555555p." ..
        "2pBB555555B3ZaaaZZcdeeedccccY33BBBBBBBp.244441111222ZZZZZ33YZccccccZ3BBBBBBBBBp.1VVllmmmkjFFOOPML99bdZZZZZZT3333333333A.2WWllmoookGGORRRM99eeZUZUUVT3333333333A.2Wl_yzynkjGGOQQPL9bbeZUUVVVU43333333335." ..
        "2Wzylzzzz-zzx----7--eZUUVVVU2333333333B.2Wy_yzyz-izxz-x--w__eaTUVVVT22222222223.2WWyyymyyjjxOQPPMLwdeZ1UUVU222222222223.2WWllmoonkGGOQRRL99beZ13222333333333335.........................................",
    },
    ChromaGemstone = {
        "211c2b 182826 282328 382c26 3e2f2d 1c2637 3b3233 1a1c5a 1d1e82 3421a5 0f4a1f 17511b 2e4523 156c19 2a6c19 1e9227 40931d 124543 453d3a 174f6b 1f5298 1b824d 20a359 1c7284 1f939a 26bf93 2ad3bd 543229 524b21 57483a 5e414b 645747 852428 794a21 b34b25 dd3f2c 745e40 6d584b 755260 9e3331 eb3132 ff3e38 81603d a84599 6d7117 796c48 93683b 906c51 66851b 68a922 907b4c 80af23 93af38 ac763e a67e63 c3993e e7843b c3995d a7bb25 d0aa60 cfd82b e5ab2e e3b964 efe430",
        "..................................................................................4W......................................2eZR.....................................dfZWW2..............................." ..
        "...ReffZY...................................WeZZukSji...............................WZdYzz__y2..............................RuXXt_yywS..............................2YXSiyywwm1........................." ..
        ".....2SiiwwpnG1...............................3SiwwnGEB1..............................3SSmpnGEDDA..............................SmnnGGFDDFA..............................2EGEDFFFML......................" ..
        "..........CBBDFMMMH................................BAABMMPN................................CBAALPQO5................................1AAHQQN55.................................5HNJ1HJ5......al.........." ..
        "................5H1HKK.....axI..........................5ONKK87...I-a...........................5JKK7887..VxI2............................5778997.2rb4..............................7999cl4RjI.........." ..
        ".....................78cvvgolI................................5UrkssV3..............................IoV2RlhU2..............................I-xvkooIT4.............................6va4IVlV.3V4.........." ..
        "..................IT..24I6..4b4....T6................................IV4...jg.................................4T4IbxT..................................44lvv4..................................IVska...." ..
        "...............................VsdR..................................IbvrS...................................IoaT2......................................................................................",
    },
    ChromaLightbringer = {
        "211c2b 000000 000000 000000 000000 000000 000000 001500 000000 000000 000000 010202 040404 013d61 0251a0 0a090c 0d0b11 0e0d0f 1e250b 0d0b11 131213 1d1e14 262521 36423e 2139ad 4a3a38 4f5342 565455 762a12 7b6a35 a4431f e65c4b 5b5f5d 57478c 616c7a 736d70 952690 a162a8 767678 8e7a88 2cba26 2dbd4a 629031 6fd438 3da48e 778a7c 858786 9b9b39 d59f45 b8db41 edeb57 908f90 9b9a9b bfa48f 3198bb 39c2c1 838cd0 7fbcc2 a5a3a6 abacb6 c7a3c7 bcbabe d0cfce edebee",
        "KGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG.G11111111111111111111111111111111111111.G11111111111111111111111111111111111111.G11BKKKKKHFB111111111111111111111111111.G11Fz---zpcH111111111111111111111111111." ..
        "G1MNz--z_wcH111111111111111111111111111.G1cwq-___kQ1111111111111111111111111111.RcqqZay__xkZR11111111111111111111111111.w_zrVaab-___x11111111111111111111111111.Zw-_yyyaab__wkpwN1111111111111111111111." ..
        "Rjq-__yyyaXu__-_WCB111111111BCCCB111CCC.NWZkw-__yybXOu_-zzM111111111KxzzR11Bcpw.NQccckqz-yyyuOOz__QMKKKF111HM-o-ZLLLqrr.G1kwcZcckqxyuuXOs--zWWcN111RTnommVVVVVU.G1RWQRcZZZZqxuuuEEsiiNZWNMLPlooomVVVUSS." ..
        "G1111MqkckcWcwuuuviviijlqWQhoooomVUSSM1.G1111HNNMWkcZZpxuszWRvijjehnnonlUSSSML1.G11111111RkjkcZZpsvRRvfffehhnonTSSSMML1.G11111111KMckpcWWYtvvtiffeehnooomlTTTQ1.G1111111111ZkpcRZcpvvvpffeehhnnnmmVVVPC." ..
        "G1111111111CFFFCRpkpqwxjeeehhggllUUUSMB.G111111111111111RwqppwxxgefhhgTTTSSSSM1.G111111111111111RwqkiiwxxgeehhlTWWPIMI1.G111111111111111RppYsikzxxgeehllppNKLK1.G111111111111111WxkEsYkxxxzWIgnnr-N1111." ..
        "G111111111111111Wxwwxqcxzzz-jIglll.1111.G111111111111111WxwzxpjzzzxzxQQlTRK1111.G111111111111111FKkwdjttiwwwpKKKKHC1111.G111111111111111CFZmltttiwwqk1111111111.G111111111111111NcTTstttvwqwpC111111111." ..
        "G111111111111111NTTOssttwwpwpC111111111.G111111111111111ITOOOssvxqkxpC111111111.G1111111111111HMPOOOOEsxwpkRNB111111111.G1111111111111LRRXOXuuwxwpkC11111111111.G1111111111111CKKKw----wpcZQNNNNNNNNQN1." ..
        "G11111111111111111q--zzwkWRWWWWWWWWWWQ1.G11111111111111111HKKKKHHFFFFFFFFFFFFC1.G11111111111111111111111111111111111111.G11111111111111111111111111111111111111.........................................",
    },
    ChromaLuger = {
        "211c2b 3c0b1b 2f2632 3d064c 2f3043 5b0d1d 5b1145 751217 77153c 95222a c73235 2f1064 251f8c 521f67 592295 3532b9 4d2aa8 4c32bc 712773 752790 ab2677 a32494 782cb3 ac2eb8 b936d3 214f3f 45523c 369312 29c23f 35586e 35599b 26a670 3682a8 4acaa3 8d592f c35626 6a5e57 726396 d86c69 b65bad 7ba50f 73ac61 b8ab23 9bba62 ccbf5a 67db92 8fb771 dcbc7c 474ed5 517ef4 52a3ed 4dd6cf 5fe4ce 58caf0 5fe2ea 7455e7 8a6bdd b84ee6 ea49ef eb6cf0 74bed4 6edee9 6ff1d2 6ceff3",
        "............................................aa6....................................9clA....................................AAZca...................................5ZZZlla.............................." ..
        ".....QYgglhQ...................................Qeggif2...................................Yeehha...................................2ReehkQ...................................2RRSfffQ...................." ..
        "..............PRRSSjfP..................................PSSSVjT4................................PjjXVVXyXP..............................Xjq-qXqpqyT............................4--qqqs__ppzy4..........." ..
        "...............4q--sqsss_sWozyT4........................Vps_szsrrroUUUFC........................4Xps__srooonmCFFuuD......................PWr__roonnmmFCFmHtM4....................T24WronnnmFFFFHGHMvM..." ..
        ".................TT..4mnmmFHHGGGMMMOD....................4W4..CFmmFGGGEMMMOJ......................4WbTmmtttGEEJMNON2........................TbttCBtvOMMNOwI...........................GHBBBEvxwwwN......" ..
        "......................uEBB333NdIOL...........................DxJB33DJI...I2..........................dvD333IL2..............................2xLD336LL...............................IwI6336LL..........." ..
        "....................vO66168KK..............................4xJ66158KK..............................dw665158AK.............................4xL555159AY.............................Ix8551159Aa..........." ..
        "..................4d8711579A4..............................2697777A9..................................2899A2.....................................22.....................................................",
    },
    Darkbringer = {
        "211c2b 000000 000000 000000 000000 020404 060707 0d0909 0d0c11 0f0e12 0f0d14 0f0f15 101319 111821 1d0a09 1a1314 18171b 191a20 260a0b 281c1e 37090a 361618 430c0d 451719 1b1e25 202227 21242d 28272c 35272d 41232a 303139 3e383b 404146 434850 541313 571b1d 621b1b 6e1f1f 781f20 562f31 673333 793232 654345 794042 504e55 5e6066 814c4e 796768 8f2324 8e2c2c 8e3535 a13131 a33939 b23a3a 954c4c a74848 996464 a96464 bb4748 cb4d4d b75a5a db5758 be6e6e cf7b7b",
        "GAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.811111111111111111111111111111111111111.A11111111111111111111111111111111111111.A11111111111111111111111111111111111111.A11111111111111111111111111111111111111." ..
        "A11111111111111111111111111111111111111.A11111191111111111111111111111111111111.A111516UU811111111111111111111111111111.A116RGQVW811111111111111111111111111111.A116JJOQURP1111111111111111111111111111." ..
        "A11SdMKJRWXXG11111111111111111111111111.A1CguuhaMTWiWP1111111111111111111111111.A5HOShvvkbadijWC111111111111115555555Jd.A7CGDOSh-_ufadiiV871111111111VytskksttZ.A69RPCCOUk__vhYNVWXPB1111111PszzxwxxoN5." ..
        "A157GBPOHDQg-_veMKTTMI751116frwzzwoZI65.A11115HRCGCCOdsvugMYgeegF8PerrrtfYKE511.A11111157RUCBCDShvulXjkZSdfnprwZE761111.A111111115BCRH8CDTrjDXeYffnpprxwqfegF77.A11111111115COB8BDfylucZnfnnmpwrrrwyteW." ..
        "A11111111111166168GhyoTHammnqZKYYYYMME5.A111111111111111118CP.OOFYmrwqLEIII7551.A111111111111111111BHOO.PGMnrrqS1111111.A111111111111111111GCGL.PQHIYnro9111111.A111111111111111119CFecFQPPOIKbpoF61111." ..
        "A11111111111111111GHLaK9DHOPPJIKbkV1111.A111111111111111117RG968CHQRRR6659F1111.A111111111111111111O.HOGBDQQQQ611111111.A1111111111111111116GCCNabZO..611111111.A111111111111111111111JcmpZDOO611111111." ..
        "A111111111111111111116bmmmLDO9111111111.A11111111111111111115NccmcOHO7111111111.A1111111111111111115LaccmNOHH7111111111.A111111111111111115JYaabaJHHC5111111111.A11111111111111111FYYZZZTOHH91111111111." ..
        "A111111111111111117LJJJOOHGG61111111111.A11111111111111111155555555511111111111.A11111111111111111111111111111111111111.811111111111111111111111111111111111111.........................................",
    },
    Fang = {
        "211c2b 000000 000000 000000 000000 000000 000304 000000 000001 070508 0b0c0d 0e0c14 0f0f14 160d0e 171317 181b1c 2b1010 271b1c 451813 550e09 561b11 212322 252b2c 362621 36272a 323332 4a2521 58281f 462f2e 57322b 503636 4e4b46 6e201a 89110c 881521 652c22 6b3926 853322 903d24 86541a 69272c 673931 723534 843b2d 6d4637 834c2e 734f45 8a584f 827470 a2100d b10c0c b62310 c20d07 d20904 c82209 bc2e0a d43004 c0480c d13b03 ae3a15 a23623 ac4418 9c492f 9f6636",
        "EBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB.BDZSB6111111111111111111111111111111111.BfcyzaF61111111111111111111111111111111.BHxenuxRE111111111111111111111111111111.B6cqWornF111111111111111111111111111111." ..
        "B1NwqYqnC111111111111111111111111111111.B1F-rrYoX911111111111111111111111111111.B16SpnqbpXA1111111111111111111111111111.B118EBYshpXB111111111111111111111111111.B11111BYuhtXB11111111111111111111111111." ..
        "B111111AnuhtXF6111111111111111111111111.B1111111AowjvY.611111111111111111111111.B11111111AnvjxYB11111111111111111111111.B111111111AnvjtXA1111111111111111111111.B1111111111AnwjpnH611111111111111111111." ..
        "B11111111111AosaspO66A11111HE6111111111.B111111111111AoseqpOHmMC111.gOM11111111.B1111111111111DprWqsfkTMF119iaVF1111111.B11111111111111OsqesuklILF119ZGF8111111.B111111111111116Sssatu-iKLF11SWCA111111." ..
        "B111111111111111Hgutgxwz-KFE11bGE611111.B1111111111111189iluxgxwv-IFFAcIL911111.B1111111111111116Il-wxgzsSlJFkXEM911111.B111111111111111ALIivwzeoJVcNxQFC611111.B1111111111111116CEI-vsoUIficKPLLFC1111." ..
        "B11111111111111111CEKcTJQSNKWCFKbhTH811.B111111111111111111CAIkVTQKSMEbfPmQUO11.B11111111111111DN611AAJcfQRWNNZQGM9AD11.B11111111111111AZTL119AScROWyNRZhKA1111.B111111111111111ERbTPPiyICHQTSD6LlQC111." ..
        "B1111111111111116FDKbcWOMHbRTGRD1FiH111.B11111111111111111CFEGEMLWURU8OaG1GH111.B111111111111111111CALMLHZCGZ19QSGA9111.B11111111111111111111991DZMFKIA8INGA111.B111111111111111111111116TN9CQfG9IINL11." ..
        "B111111111111111111111118HQ66CED1AHda61.B1111111111111111111111116A811111AVd_O8.B11111111111111111111111111111111166i_E.B111111111111111111111111111111111116VH.........................................",
    },
    FireBat = {
        "211c2b 252126 323035 323035 323134 332d2e 323232 323232 333333 343434 363636 363939 393939 6a0103 7b0201 7e0103 830103 6e0409 840107 64090e 84070d 6f0b12 5e0f1f 43024a 930004 94030a a00107 a4060c b7070f cd0710 e20814 4b2426 621e20 413030 543130 403434 393939 4e304d 7a2123 8c1a1d b21218 c51218 cb1e23 de171c f11620 ed232c fe2c39 3b3b3b 3d3d3d 3d3d3d 3f3e3f 666869 8c473c a75d3b b77547 db5840 ff3d4b 895f64 816e8c ff4351 a28f7b a3a1a4 b0b2b3 ddebea",
        "522222222222222222222222222222222222222.2ommmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmmo.2mCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCm.2mCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCm.2mCCCCCCCCCAAAA99AAABCCCCCCCCCCCCCCCCCm." ..
        "2mCCCCCCCCA99666X86cYBCCCCCCCCCCCCCCCCm.2mCCCCCCBXW9XYYYYZWfdBCCCCCCCCCCCCCCCCm.2mCBBBCCBVRcYrrrrqfUfXBCCCCCCCBBBBBBBBB.2mBZXABBBWTgqrsssghihW4BCCCBBBZYYWWcWYY.2lLSTecX6dijtsssrfiiic6ABBBCYcRfghhjggg." ..
        "2XPUUUUSeTUhhgghfUUUTSRRcAVdfijkkuuxxuu.2mAPSSSTTTTTTUhhhjkhSSSSQKSUiikuuxxukii.2mBVOQQRRRRSSSSffgjfQOOGOTUiiUkuuukkUTS.2mCAKQQQQQQQRRRRRefeOGFGTUUiUTUkkkjhTPY.2mCBLEEQQQQQRQQRReeROGEPSffhhTSUiiiURZm." ..
        "2mCBWGOQQQQQQPHHPeeROGERSSeeeeSSUUUSXBm.2mCBVdYJQQQQQQQOHReRIGEKfTTSSRRefUUcBCm.2mCBXwppDQQQPMVKQSeRIGEEPfSSSQQQRfTXBCm.2mCBZzo.JQQQJppwdReRIGEIOSSSQQOPIKdXBCm.2mCC5zwNNOQO111wzPSRIFEQQQSRQKWVXZXVBCm." ..
        "2mCC6q-wYOQOVN.p_qQQIFERSQSScZBBBBBCCCm.2mCCBJcqKOQQWbbz_vQQIFEOSSRcBBCCCCCCCCm.2mCCBWOOOOHOOqz_-cRQIFEGKPKBBCCCCCCCCCm.2mCCBWOOIIJGQOcqcORPGFFFMXVBCCCCCCCCCCm.2mCCBVOOIJJHFOOOOQRPGFFEVBZCCCCCCCCCCCm." ..
        "2mCCBXIOOIIJLOOPPQRPGFFVBCCCCCCCCCCCCCm.2mCCCBVJFOOOOOOOOQQPIFMBCCCCCCCCCCCCCCm.2mCCCCBBXWHGOOOOOQQPFILBCCCCCCCCCCCCCCm.2lCCCCCCBBXMJHGOOQQOFPPXBCCCCCCCCCCCCCl.2lCCCCCCCCBBB9VMEOOIIPPVBCCCCCCCCCCCCCl." ..
        "2lAAAAAAAAABBBBB5VMDIPIVBAAAAAAAAAAAAAl.2lAAAAAAAAAAAAAABBBVJLMAAAAAAAAAAAAAAAC.2CAAAAAAAAAAAAAAAAAA9ZAAAAAAAAAAAAAAAAC.2C999999999999999999A99999999999999999C.2C999999999999999999999999999999999999A." ..
        "2C888888888888888888888888888888888888A.2A6666666666666666666666666666666666669.2A6666666666666666666666666666666666669.2C999999999999999999999999999999999999A.........................................",
    },
    FireCat = {
        "211c2b 070607 13202c 302d31 323035 323034 323434 363131 353535 353535 373838 2e3b3d 343a3b 393939 393a3a 393939 3a3a3a 681916 831612 931310 9e0f0b a01412 aa130f ae1714 bc1613 c01b17 c81815 ca1d18 d11c18 eb1b1a 443130 582d2b 702a27 8d2f2c a62f2c ca2a27 e12826 fb2928 3d3d3d 483b38 7c3f2f 944236 a53d36 3d3d3d 3d3d3d 483c3d 4e4d4d 804b49 817d7c 969e9e b43f3c c1423c e4403c ea5940 d14e4d eb4e4c d57a4c ec9551 e6605d f6a65c f3bb64 f5ca6b cac29f d3e0e0",
        "344444444444444443373544444444444444444.4ccccccccccccccE5VfeVAccccccccccccccccc.4cDDDDDDDDDEDD83Wuuoe3DDDDDDDDDDDDDDDDc.4cDDDDDDDDDDEA7euyvufgfBDDDDDDDDDDDDDDc.4cDDDDDDDCVWC6UuxyzyuspUCDDDDDDDDDDDDDc." ..
        "4cDDDDDDDCVZW7fvyzzxqsseBDDDDDDDDDDDDDc.4cDDDDDDDCWpZWuyzzytsssg5CADDDDDDDDDDDc.4cDDDDDCBBXoqYvyzzutwwsp778BCDDDDDDDDDc.4cDDDDCDVWPZaSrvvvqtttqaXYgWdCDDDDDDDDc.4cDDDCVabbTbbbbbbbbbbqbTTTTTSVBDDDDDDDc." ..
        "4cDDDBXTTTTTTTbTbbbbqwtTSSSQQLACDDDDDDc.4cDDDCXQQQQRRSSSaaaabqbSOONNMOYcCDDDDDc.4cDDDCWQPPPPQQRRRRRSaaaPNNNNMIZYBDDDDDc.4cDDDCWPNOPPPQQRRSRRaaaPNNNNMWWJUCDDDDc.4cDDDCVJILPPPPQRONPSaaaPNNNMLQTTSWCDDDc." ..
        "4cDDDCUMONPPPPPRNIINSaSONNNMJSTTTNCEDDc.4cDDDCULlUIPPPPROQOJRaSONNMLOTTTQJAEDDc.4cDDDEUlmkUKPPQJ.VYQSaSONMNTbTSQOICDDDc.4cDDDE3mn11HPPO.mkmXSaSOMLqbTTOMNWCDDDc.4cDDDD7l-B2HPPL111mnNSRMKNtbSQMMMWCDDDc." ..
        "4cDDDDAHmnkIZpN221m_fSRMKLaaROMLKVCDDDc.4cDDDDCWJfXNpsZVBBn_lQRNLMRSPNMLKVCDDDc.4cDDDDCVKKOZgWoNln_nXSRNLNRRONNLJUCDDDc.4cDDDDCVJKNpgVoZMflXORQNKLOQONMKJUCDDDc.4cDDDDCULZofXWppPMJLPRQMJLRPMMLKHAEDDDc." ..
        "4cDDDDE8XopoWWWXoNJJJNQNLNROMKKJUCDDDDc.4cDDDDDADVXggeWoppLJNNPMLNQOKKKHCEDDDDc.4cDDDDDDACAWYXgopppLLRPMJNPMKKKHCDDDDDc.4cDDDDDDDDBVYoggggooPQOLLPQNKJMLCDDDDDc.4cAAAAAADDD8WYgoogggYNMYPPQNLLPXCDAAADc." ..
        "4cAAAAAAAAACUKLYgooogYYoPPPMLWWDAAAAAAc.4cAAAAAAAAABVKMKJWXgpppoOPPOI66AAAAAAAG.4cAAAAAAAAACVMMKJU8UWgooOPQNVBAAAAAAAAG.4G88888888888WLJH6866VJYLNOI6888888888D.4G888888888868UU888887IMMMOI6888888888A." ..
        "4G88888888888666688885IMOQQK5888888888A.4G66666666666666666666HKOQQN76666666668.4G56666666666666666656UJORZX55666666668.4c888888888888888888886UXYXU6888888888A.........................................",
    },
    Gemstone = {
        "211c2b 000000 000000 000000 000000 000000 040504 0e0d13 100e13 1b181b 220e24 291038 272521 2c2b2f 3c1945 3a3231 3b3240 423b30 423f3f 523c39 584439 624e40 775f41 90663f 9a7147 b48d4d 431f5e 542459 562a72 4f375a 5b3b70 623e7b 6b4078 794480 73438c 80469b 964a9c 9444a6 b247d3 66556f 87556d 87548e 6d6361 7f6f7b 917954 998b72 af8b56 ac8b66 b77e7a ce9f57 c1ac7d eec676 f1dd8d 83569e 955aac ba5bc4 aa70ca c26ad4 b77dd4 928996 be87d0 e9dd9a c781e0 f18efa",
        "977777777777777777777777777777777777777.711111111111111111111111111111111111111.76DF61111111111111111111111111111111111.76dvdF111111111111111111111111111111111.71F_cwI87611111111111111111111111111111." ..
        "71Ctcv_sX911111111111111111111111111111.711Dbvvatdggd61111111111111111111111111.711DYcZata-_wD1111111111111111111111111.7111UvZYvtv-uE6111111111111111111111111.7111d-YSrvbsuS.611111111111111111111111." ..
        "71119RRUVsaZbVB611111111111111111111111.71116DAEWbZZYVQ.11111111111111111111111.711116BBEXabZVQSGC111111111111111111111.7111119WVYfZZYVSYT111111111111111111111.7111111IdrWTWrYYrU.61111111111111111111." ..
        "711111116CQQERrsfYT11111111111111111111.7111111111GQBEErrrV81111111111111111111.71111111119hQBBVwusI1111111111111111111.71111111116DIQEQwyWQT911111178111111111.71111111111168GSYQAQYd11111Goi711111111." ..
        "711111111111117CBQAQrrD111FznH611111111.7111111111111111.usYrVV.61ipK9111111111.71111111111111118dsVQVYWG6NnK9111111111.711111111111111116IRRXfWR9KkLH611111111.71111111111111111169TfaemkMNLL811111111." ..
        "711111111111111111111ARekkNkML811111111.71111111111111111111DhxgNOmLLC111111111.7111111111111111111IzqplMNXHH9111111111.711111111111111111IqnMLNkMFJJH911111111.711111111111111111jPHCKJKMFCKKH9111I911." ..
        "7111111111111111118676888976CLKH911kM11.71111111111111111111111111116CKKHCgpM11.711111111111111111111111111116CJHeonH11.7111111111111111111111111111116HJiOOF11.7111111111111111111111111111111giYLH611." ..
        "7111111111111111111111111111CjjnNLI6111.7111111111111111111111111111CjoOMH61111.711111111111111111111111111117C71111111.711111111111111111111111111111111111111.........................................",
    },
    Harvester = {
        "211c2b 130e1a 161221 181622 1a1726 1c1728 1a1b26 1b1b2a 1a2228 21232c 1d282a 1d2e2a 1e2030 242331 252731 223230 212736 1e2c3e 203145 282836 2a3037 283240 1f3c2f 19472c 1e4532 243f36 234735 274036 2f3d3d 28483a 18512c 205135 27503a 175a2c 1f5c36 1a6333 23633b 1b6834 296c3d 23793b 273a4b 28404a 2e3947 2d414c 363d48 2a4153 2f4555 324d58 35505f 285945 2d5b4d 38575e 356152 2b734b 37715c 298344 3a814f 2f8d4d 43975b 3b5d69 40626f 456c76 4e7683 55838e",
        ".......................................................................................................PP......................................MdA....................................Jfsppg............" ..
        ".....................epz-zy_xhG..........................DiKLejpYUZplLC...........E.............DiiD.eeLVbO...............WwqSJSTJ..DDJKiK.5.LD..Q9................twucVnoC6EJJJC7.D.....9F............." ..
        "...EtZXUF66HD.434.........M.................RtbXN17CC723..........M9................KaVV84.51HIJ..........FF.................nP42.DA27HklD........9P.................Lf27.8XO6Gelyi........O9..........." ..
        "......7GD416NapICeyh.......MF.................7CD67.3pxP6.GkhE.....FQ....................4IHJjHUYA3CjxL.....Q..................7.1.kmH73NZMheee.....QF.................7C2..lxIG4AsxG2HC....FP.........." ..
        ".......6.3...izkGGmfXB44D...9V.................4.4....DmkII3AZNGlG...Q9................4.4......LmmHC3Vyj27..MM...............675.7......JkHG4hmVM45.AO................45.............jG6UXB46N........." ..
        "......DCGG..............74NbM2MM..............LeeL................7BZUMV7.JD..........hmeC................556NZbA442..........hynM......99EFKRRTWWWVVYtv82315.......FVq-UXVRTTTWWWWWWWTQPMFBFFFA4lppP..." ..
        "....PYaznXOE99..................6x__o9........Dyzn....................7.4L_zlQ.........g-y......................4.lTqvF.........Lx...........................FF..........gD............................." ..
        "........................................................................................................................................................................................................",
    },
    Heat = {
        "211c2b 000000 000000 000000 000000 000102 000000 000000 010101 060b0c 0e0d11 0f0c12 0f0d14 0f0d14 100f12 161415 1c1712 270e0a 41120a 1b1f1c 26221b 1d2324 2a2725 2c3230 402618 3e2e26 592f1e 3b3a32 4e3a31 534836 454843 5c5a4e 7f1c0a 941301 97280e 6e380c 893d25 933d1a ab1a04 a82705 ab3306 a63a1a b81701 bc2807 b93c01 bc4304 c13617 af5002 b95001 bd4f01 c06403 c67803 b24e17 c0620b c47a09 cf8605 73553d 955730 7a6a54 997f64 c45d3a c16a3a d16961 b7936a",
        "FCCCNFCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC.B119S5111111111111111111111111111111111.C11PbF111111111111111111111111111111111.C11RkQ111111111111111111111111111111111.C11ShYL11111111111111111111111111111111." ..
        "C11UkgbRJ111111111111111111111111111111.C11JYhgkxL11111111111111111111111111111.C111ahmgkxL1111111111111111111111111111.C115whmhXZw5111111111111111111111111111.C115whjiWUN9511111111111111111111111111." ..
        "C111LqhmdfYYV91111111111111111111111111.C1119uhimjgWVJPK51111111111111111111111.C1111MygmoidaMSaM1111111111111111111111.C11119wkcmmngIPfQ9111111111111111111111.C11111Nvgghnmk-yYJ111111111111111111111." ..
        "C111111LqgWXjyyzhH811111111111111111111.C1111111KSNTcrrsiW911111111111111111111.C1111119UUxfciptnXK51111111111111111111.C111111L_qhjmmptogbR9511111111111111111.C11111189OhjooptsnebvF11111111111111111." ..
        "C111111115OdginoppqidA11111111111111111.C1111111115NbggiossoeI51111111111111111.C11111111115RQYgilptnYP9111111111111111.C1111111111119KQYhjppnbR911111111111111.C111111111111119GQdjopnqTC5111111111111." ..
        "C11111111111111115KQemommvP911111111111.C1111111111111111119NbloomQL91111111111.C1111111111111111118UzjottlHJF111111111.C111111111111111111KzknpttpZGM911111111.C111111111111111111AMQbqrpplOEE11111111." ..
        "C111111111111111111119AJPQTZPAE91111111.C11111111111111111111111FNJJF99G9111111.C11111111111111111111111MR88EGKG9111111.C11111111111111111111111AUF9AAOSH511111.C111111111111111111111118NREA58QSH91111." ..
        "C1111111111111111111111115JKF9NEQORJ111.C111111111111111111111111119GJKEAQzu911.C1111111111111111111111111111ENJ5Pzz911.B11111111111111111111111111111JUA5JK811.........................................",
    },
    Icebreaker = {
        "211c2b 000000 000000 070607 0f0d14 100e13 19161a 1e1c21 251e33 2a282a 2c2739 333338 302447 373146 393c48 46454c 32405c 404157 313e6c 2b4c80 4b4757 4e4368 52585e 335581 455c78 556679 62606d 69647b 70717d 325f93 3d709a 3e74a7 4176b8 527397 4d7ab4 78778b 858196 697fa6 5790a7 6a8a92 6e94a7 4e8fb4 6090b6 69a3ba 4f95d6 649acf 69acdc 61b0ee 6cc4f7 868b9a 80a2ab 948fa3 999fab 85b7c2 82b9d7 9db7c6 b1b3c4 89ccee 84d0fa 8fe6fe aed3d7 a6e2f6 aaf7fe c0f8fc",
        "644444444444444444444444444444444444444.411111111111111155111111111111111111111.411111111111111KytM91111111111111111111.411111111111115q_-_yS611111111111111111.41111111111111Kwwmwz_E11111111111111111." ..
        "41111111111117rlllmzxt97911111111111111.41111111111119vljjjvmzyyyF1111111111111.41111111111115njVgYkimxw__K111111111111.41111111111113MbIIgjikkkwxzE11111111111.411111111111116QSBPbjYgjklzE11111111111." ..
        "4111111111111119ZaDDZunpjixE11111111111.4111111111111115QnKAQppagimzaF111111111.4111111111111111MaRAKRSZVivx-_S11111111.4111111111111113QaRKRDDKXWjimxt51111111.41117ESK5111113DZZLRRA8.BXWVlwvQ1111111." ..
        "415MXYktaE1111CLLHD9MQ.76AeWilvM1111111.4MehWUTJSuqS9FRLDAPO.QB13.UYWir61111111.4MrhVUUVBFquuuZHHAXX4KF13HVYklweK511111.46ohYTJYgEAEQLADDAAA.MB13PjWWiwxz611111.41QhcXNJXE.AEKEEhG6.SZK317PYWWixx911111." ..
        "419oecVUUL8.KqZ8C4.RSESE1139Xkmw-Z11111.416QXcVUTeqZRESZDEZpDKSQ31115Hsx-t11111.41115ShgVbppMA8KSSMZQZpE3111119e-y51111.411119rgVXSaQDA63117RRDD.7511113QtK1111.41111BsgfbZPOAA51111334.MR5111111761111." ..
        "411117qrfVVUJNA7.BB1111.ZL6111111111111.4111117ehfVVVTOHYks9111548L611111111111.4111111FdSdccJNUJIVP311113CL61111111111.4111111111EofTTTUNIXA111113CL6111111111.41111111115ohfYTTNINO5111113CL611111111." ..
        "41111111115RohgcVUJTgP1111113CI63111111.411111111111BMdQMccUfh911111138CF511111.41111111111111933Pcghhd11111114DSAB3111.411111111111111117QPdrrF1111113EDDZB611.411111111111111111116KQF31111116KRaso11." ..
        "411111111111111111111111111111139HJkH11.411111111111111111111111111111111KOPrM1.411111111111111111111111111111111766dQ1.411111111111111111111111111111111111351.........................................",
    },
    Icepiercer = {
        "211c2b 000000 050505 0d0b11 0e0d0f 151416 211e26 28282e 2e2b33 353437 302d41 343745 3b3746 3f384f 473959 3b424c 45444d 324b65 424860 4d4958 555658 544f63 5a5f67 375978 46627a 565d78 54687e 587081 476b8d 44739f 577492 5a819a 5788aa 5991b6 676464 685d74 6d6f73 6f7b83 7d7f81 6f6e92 697f97 718496 6e899d 84898e 6d92a9 889095 7d95a8 719eb9 889eab 83a9c0 6fa7cc 7faecb 82b6d2 87c0e0 9b9e9f 9da8af 93b5ca 9ac5da 99ccea a6abae b2c3cc a9d7ee bde5f4 dbeef4",
        "53Ya3333333333333333333333335KQhG333333.31mt2111111111111111111111114hn-Y111111.KcipifsG111111111112chhG11114RizK111111.MjfioqvR555111111146sxyY44445OiwP421111.32aigiorvyy4111111hychyxjsscbNfnjc61111." ..
        "31agUjknwvxG999999tybQtsxtxjcJDGLb61111.31amVbhaQQcz-z-_--zvmKMYahhbM7AEDG51111.319JUUaFOIfuegnpgRMJJKaJJJLLJAADAB41111.3111bVHHQggC.QunQAQMIQLDJLLLJDAA8841111.3114cfRIPgB.AUeUlVrkRRLGEEDCAADIB766651." ..
        "3114cchfRB.8BHRRNSNIIFGCC98778HTF677861.311147bUB.6NQAHHNTUCA89622224BNV9222221.311115bO7INFQRBBSqzgA97511112FSk9111111.311115RNbvXNFQRLENizlM1111114LWyK111111.311116bORenlNIRUDDIUiY1111114LoyK111111." ..
        "311116bQHOVOHJIUUCCLmb1111114OqyK111111.311116fRBHBHSICFgeDDlvMah8113OpyK111111.311116kRDOTNilIAGeUHUkv-_K112OltG111111.311116iPMvUHVqlCADUUIEVv-lK87NWmhbbbbM1.312228kMElODFiVIEUOSPIUkvVbGFNVmmkkkmb1." ..
        "31YchccLIrlC.QQMRwP8OSNXoorugSp_a444421.31YchfbaMfI.7GGGRkBOSHVlooorzwvyK111111.31KaMPLYLGF65111CbVwoipoqXooplUb9111111.318GaaKJBC876555GbivqqoqoqvwoiWV9111111.3112hjaEED799998YhegVXWlvwvwwqXTA111111." ..
        "31127GhJJD85444467MOHWoqkONOOSSTNI51111.311116hJJD72111111GMQNuwrlOHNNHNTW61111.3112acZEJB6111119YYYcVizrrzlVWWVii61111.5556kkbJEA744433GgUReilzrwrWXllqne74111.auuqXeaaLENSOUWWWWTTTVVwzvTTWXppVUQK211." ..
        "bvponZLLLINTTXlnllOHRgnvUHNTWlkPPPLJ558.bymigLEDCBHOUmtxxx61as_tHHNWWTEAZZEDFKs.CKGFcLCBABCGJYYYYY76KYhYBNRRQI8DddZLBKs.3111YMBB99999888889C88788KbMKG.8EELZCMx.311255444444444444444444456559C..ALMKht." ..
        "311111111111111111111111111119BB88GMjss.3111111111111111111111111111125JGCKhsc4.3111111111111111111111111111114GJGMccM1.311111111111111111111111111111119Maa211.........................................",
    },
    Lightbringer = {
        "211c2b 000000 000000 000000 000000 000000 0a0a0d 0f0d14 131010 2d1d0b 49300d 0f0d14 17171a 1e1e1d 30281d 262728 3f3a33 393c47 474443 50504f 654616 755a1b 865b19 99681c a66d1c 67543e 636363 7e5f36 926732 866945 826f57 987b33 b17b28 bb8022 c88b35 92805a a2895e b78e52 cca336 cca151 e7a832 ebae4d e1c743 fdc251 eed34a feed5a 707176 79787b 838080 8c8c92 a4998a 9d9d9d a6a7ae c4a474 b9ac96 afafb3 d6c18b bab7b0 f0d185 f1e79b b9bac0 cfcdcf dedde5 f4f3fa",
        "C77777777777777777777777777777777777777.711111111111111111111111111111111111111.711111111111111111111111111111111111111.7111111QnG11111111111111111111111111111.7111CDCy_J11111111111111111111111111111." ..
        "711CtzyzzG11111111111111111111111111111.711IUPqz-pk1111111111111111111111111111.71IraKAUy__m111111111111111111111111111.7GzzuuaKLo-_l11111111111111111111111111.7kptzzwuaLTv_tJ111111111111111111111111." ..
        "7IlmpyzxxwaLZ-_zF1111111111111111111111.76JmlmpyzxxuZLa--Q811111111111111111111.716FQkmmptvxxrLKo_yqJ11111111GbaZlUUUTI.71116FklkmnquwwaKKoaR8111111GfjjjhhhdRD.711111FJllkmptuwuUARTKPI611GchjjjhYMA61." ..
        "71111111FJkkkmpsrrvmkparmPPcffggVKAE611.7111111111CQmklpqcrHHmLTZWYYegV99881111.71111111111CIIHHlohspdMSVWYeeiiYPI.1111.7111111111111111FlrjidmNWWWWcgghffdZZG1.71111111111111111JppsyyPNeegLALMNNOVPF1." ..
        "71111111111111111DlpqtytPNiicA9AAA88111.71111111111111111FplJovytPMgeb.66611111.71111111111111111JtIVMlyytPKYeZC1111111.71111111111111111JyRMKkttyyPANYaD111111.71111111111111111JtFDQlnqvztDEKVU711111." ..
        "711111111111111111nytqkpyyyt611CG611111.711111111111111111GJJQRbrtyq61111111111.71111111111111111111DLXXXqyp61111111111.7111111111111111111FTWXXattq61111111111.711111111111111111FRNOWOpttJ11111111111." ..
        "71111111111111111FPMNNNTtqtD11111111111.7111111111111111DPMLLMLpttnC11111111111.7111111111111111ILRSTToytyI111111111111.711111111111111168DpqppnnQ6111111111111.711111111111111111111111111111111111111." ..
        "711111111111111111111111111111111111111.711111111111111111111111111111111111111.711111111111111111111111111111111111111.711111111111111111111111111111111111111.........................................",
    },
    Luger = {
        "211c2b 000000 000000 000000 000001 000000 000001 07090c 0f0d14 181208 22190a 0f0d14 111015 201f1e 2c200d 362710 463117 523b1b 322e29 3d3833 493826 4f422f 4c4a43 5d3e1d 5e4521 684720 764e20 614928 735229 644d2e 76562e 6a5135 615545 7a5b2f 715f45 865f2e 87693f 956931 95713d a3753b 9a7b43 9e8d4a aa7f45 bc8443 776a53 8d7e55 6c685f 827f67 938f59 8e886e 998356 9c9959 9a9661 97956f a6975e bc965a a7a35a b7a960 bdb961 a9a175 b3b46d a7a083 c4be86 b5b394",
        "C88888888888888888888888888888888888888.811189941111111111111111111111111111111.811Ciss71111111111111111111111111111111.811LbXolM111111111111111111111111111111.811LhQNm_MC1111111111111111111111111111." ..
        "8114MYgQUmrMC11111111111111111111111111.811118JjbQXzrk4111111111111111111111111.8111111CJaZQaz_W11111111111111111111111.8111111114LXZPj_WMM11111111111111111111.811111111118iaQTjo_nJ111111111111111111." ..
        "8111111111117DYPbbQmznDC111111111111111.811111111111111MpugQTzzjJ11111111111111.81111111111111IrsmqsesqzxWD111111111111.81111111111111M-vupmpyypq-zI71111111111.81111111111111JyyyuqqmpwuOj-YEI11111111." ..
        "81111111111111IofvyvuqmffcPRHNN87411111.811111111111117WteuwvufeccdSGNH-oVD4111.8111111111111114igwwwtgdcaXXNGHXUXaL411.8111111111111114TKitttgdbXVTNNROPSPXJ41.8111111111111117oK4DicdZXUSRROHNPSXXJ41." ..
        "8111111111111114WgC17OPZURRONHRHNSbL411.81111111111111114YtiDSPZdZOHOOOTVUR7111.811111111111111114WgtbPFHbdXORSXZaI1111.81111111111111111117LPGEAAPhdaabcW41111.811111111111111111111KFEA99FbhegeI11111." ..
        "81111111111111111111IaGA99EENTMWcW41111.81111111111111111118YQFA9AENO711DI11111.8111111111111111111CaGEA9EGQI1111111111.8111111111111111114ISFA99FNSJ1111111111.8111111111111111114YPAA9AFPXM1111111111." ..
        "8111111111111111118UGAA9AFPbM1111111111.811111111111111111LXEE99AFOcW1111111111.81111111111111111DYNAA99EGOek1111111111.81111111111111111IaFEA99EHPaC1111111111.81111111111111111RcAA999EOSj41111111111." ..
        "81111111111111111DjUG97AFHZm71111111111.8111111111111111117IiXHEEHgI41111111111.811111111111111111114JVSSdi711111111111.81111111111111111111111CKK8111111111111.........................................",
    },
    Sugar = {
        "211c2b 000000 000000 000000 000000 000202 000000 020202 0e0d13 0f0d14 0f0d14 1c0f0e 181819 27211c 292726 350603 34221e 450202 4e1816 3e2e26 44403c 65130f 771007 6f2a1d 6a3836 890905 9c0d04 b40c04 92250d ab1a06 ae3008 90271c 8f392f ab1e19 b3361a b73425 af413a 584a3d 687a1a 5c514a 645f5e 915a3c 905c52 8c605f b85124 b8543c a85e52 c15c54 a86858 c1674d c47a4c c79355 3a6287 696d6a 7c7b7b 957978 929694 a87976 b19896 c08779 d58d83 c59a97 cbaaa8 d9bbba",
        "C99999999999999999999999999999999999999.811111111111111111111111111111111111111.911111111881111111111111111111111111111.91111115JgkD111111111111111111111111111.9111115NxxWH111111111111111111111111111." ..
        "911115NVNNvNND1111111111111111111111111.9111ehSOFFkyjM5111111111111111111111111.95KwznHvvMWOhWfG11111111111111111111111.97tmdMOhnVHFkyaM51111111111111111111111.9bvK5FVxMhvLWNvh85111111111111111111111." ..
        "9uzD158NMhoWFFh_WNC11111111111111111111.9K-K111IVxMhvIbaQMNC1111111111111111111.91KC111CBLNhzzSPHIggKC11111111111115111.911111111FW_wnRPLh-ppd5111111111118Ob51.91111111118rxiZRVkppkG5111111111CJOxyd8." ..
        "911111111119VUnjZccW-s5111111518OWW-zyJ.911111111111DSTXicHBr_t811115DGbghvgzzE.9111111111115EPRSmzE7h_uJD8DFQaghgvvgE1.91111111111117qOWwz-J8ezofJMQRlwwvghD11.91111111111118qqd_ww-KOpxaPPTXyywwhC111." ..
        "91111111111111CKCe_wwyoxmmYYUj-ylws8111.911111111111111111d-zpoZxnYiUUlyxlnG111.9111111111111111111KooZilwaXfSQayyjC111.911111111111111111BPNPiiYlvVSVPPjye1111.91111111111111111EfXsISiZRXNVQPPUbC1111." ..
        "911111111111111EDuubuuITiYRPNPVVJ511111.911111111111111Krwe1CurLTYXTPLLL7111111.9111111111111117eC711CusLQXQQLLD1111111.9111111111111111111111DsrLRXXNB51111111.91111111111111111111111EeKLTWD511111111." ..
        "91111111111111111111111CeeKJ85111111111.91111111111111111111117EEee811111111111.91111111111111111111118EEDC111111111111.9111111111111111111117DJG11111111111111.911111111111111111117CGGD11111111111111." ..
        "911111111111111111118EEE811111111111111.9111111111111111111177C9111111111111111.911111111111111111111111111111111111111.811111111111111111111111111111111111111.........................................",
    },
}

local ok, err = pcall(main)
if not ok then
    report(err)
    disconnect()
    if screen then screen:Destroy() end
end

-- MM2 Visual Trade | client-side, session-only
local screen, status
local external = {}

local function cleanup()
    for _, connection in ipairs(external) do connection:Disconnect() end
    table.clear(external)
end

local function report(err)
    warn("[MM2 Visual Trade] " .. tostring(err))
    if status and status.Parent then status.Text = "Action failed. See client output." end
end

local function guarded(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then report(err) end
    end
end

local function main()
    local players = game:GetService("Players")
    local input = game:GetService("UserInputService")
    local tweens = game:GetService("TweenService")
    local player = assert(players.LocalPlayer, "A local player is required")
    local host = assert(player:WaitForChild("PlayerGui", 15), "PlayerGui unavailable")

    local U, px = UDim2.new, UDim2.fromOffset
    local hex = Color3.fromHex
    local base, panel, tile = hex("100F15"), hex("1B1822"), hex("282430")
    local red, purple, ink = hex("A52F4A"), hex("68469B"), hex("F4EEF9")
    local sub = hex("C8BBD3")
    local items = {
        -- Name, category, silhouette, accent
        {"Candy", "Knives", "knife", "FF526C"},
        {"Sugar", "Guns", "gun", "ED7595"},
        {"Luger", "Guns", "gun", "E6BC5B"},
        {"Heat", "Knives", "knife", "FF793E"},
        {"Lightbringer", "Guns", "gun", "F1CE7C"},
        {"Darkbringer", "Guns", "gun", "A873DF"},
        {"Gemstone", "Knives", "knife", "B58AFF"},
        {"Chroma Fang", "Chroma", "knife", "61DDD2"},
        {"Chroma Luger", "Chroma", "gun", "F588CC"},
        {"Chroma Lightbringer", "Chroma", "gun", "75CFFF"},
        {"Icebreaker", "Ancient", "axe", "78D6FD"},
        {"Harvester", "Ancient", "bow", "89CF88"},
        {"Icepiercer", "Ancient", "bow", "9BE5F6"},
    }
    local groups = {"All", "Knives", "Guns", "Chroma", "Ancient"}
    local bag, mine, theirs = {}, {}, {}
    local mode, group, revision, phase = "Catalog", "All", 0, "edit"
    local function count(stock, name) return stock[name] or 0 end
    local function add(stock, name, delta)
        local n = count(stock, name) + delta
        stock[name] = n > 0 and n or nil
    end
    local function resetReady()
        revision = revision + 1
        phase = "edit"
    end

    local function make(class, parent, props)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function round(o, radius)
        make("UICorner", o, {CornerRadius = UDim.new(0, radius)})
        return o
    end
    local function frame(p, pos, size, color)
        return make("Frame", p, {Position = pos, Size = size, BorderSizePixel = 0,
            BackgroundColor3 = color or base, BackgroundTransparency = color and 0 or 1})
    end
    local function label(p, value, pos, size, fontSize, color)
        return make("TextLabel", p, {Position = pos, Size = size, Text = value,
            TextColor3 = color or ink, TextSize = fontSize, Font = Enum.Font.GothamMedium,
            BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd})
    end
    local function button(p, value, pos, size, color, fn)
        local b = round(make("TextButton", p, {Position = pos, Size = size, Text = value,
            BorderSizePixel = 0, BackgroundColor3 = color, TextColor3 = ink,
            Font = Enum.Font.GothamBold, TextSize = 14}), 8)
        b.Activated:Connect(guarded(fn))
        return b
    end
    local function animate(o, props)
        local tween = tweens:Create(o, TweenInfo.new(0.18, Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out), props)
        tween:Play()
        return tween
    end
    local function scroll(p, pos, size)
        local s = make("ScrollingFrame", p, {Position = pos, Size = size,
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
            ScrollBarImageColor3 = sub, ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = px(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y})
        make("UIListLayout", s, {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder})
        return s
    end
    local function clearRows(s)
        for _, child in ipairs(s:GetChildren()) do
            if child:IsA("GuiObject") then child:Destroy() end
        end
    end

    local id = "MM2VisualTrade_Local_v1"
    local previous = host:FindFirstChild(id)
    if previous and previous:IsA("ScreenGui") then previous:Destroy() end
    screen = make("ScreenGui", host, {Name = id, ResetOnSpawn = false,
        DisplayOrder = 20, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
    screen.Destroying:Connect(cleanup)
    local surface = frame(screen, px(0, 0), U(1, 0, 1, 0))
    local anchor = frame(surface, px(0, 0), px(0, 0))
    local win = round(frame(anchor, px(0, 0), px(680, 480), base), 12)
    win.Active, win.ClipsDescendants = true, true
    local scale = make("UIScale", win, {Scale = 1})
    local bar = frame(win, px(0, 0), U(1, 0, 0, 46), panel)
    make("UIGradient", bar, {Color = ColorSequence.new(hex("FFE0EC"), hex("BAA3E6"))})
    local handle = label(bar, "MM2  /  LOCAL SIMULATOR", px(12, 0), U(1, -104, 1, 0), 15)
    handle.Active = true
    local body = frame(win, px(10, 52), U(1, -20, 1, -58))
    local content = frame(body, px(0, 43), U(1, 0, 1, -70))
    status = label(body, "Add items to build your local collection.", U(0, 2, 1, -25),
        U(1, -4, 0, 25), 12, sub)

    local catalog = frame(content, px(0, 0), U(1, 0, 1, 0))
    local trade = frame(content, px(0, 0), U(1, 0, 1, 0))
    local switch, refreshList, refreshTrade
    local invTab = button(body, "Inventory", px(0, 0), U(0.5, -3, 0, 37), red,
        function() switch("Catalog") end)
    local tradeTab = button(body, "Visual Trade", U(0.5, 3, 0, 0), U(0.5, -3, 0, 37), tile,
        function() switch("Trade") end)
    local modeButton = button(catalog, "My items", U(1, -100, 0, 0), px(100, 36), purple, function()
        if mode == "Catalog" then switch("Bag")
        elseif mode == "Bag" then switch("Catalog")
        else switch("Trade") end
    end)
    local search = round(make("TextBox", catalog, {Position = px(0, 0), Size = U(1, -106, 0, 36),
        BackgroundColor3 = tile, BorderSizePixel = 0, Font = Enum.Font.Gotham,
        Text = "", TextSize = 14, TextColor3 = ink, PlaceholderColor3 = sub,
        PlaceholderText = "Search by name", ClearTextOnFocus = false}), 8)
    local filters = {}
    local list = scroll(catalog, px(0, 80), U(1, 0, 1, -80))
    for i, g in ipairs(groups) do
        filters[g] = button(catalog, g, U((i-1)/5, 0, 0, 41), U(0.2, -3, 0, 34), tile, function()
            group = g
            list.CanvasPosition = Vector2.zero
            refreshList()
        end)
    end

    local function icon(p, item)
        local accent = hex(item[4])
        local badge = round(frame(p, px(4, 6), px(36, 36), base), 7)
        local function stroke(x, y, w, h, angle, color)
            local f = round(frame(badge, px(x, y), px(w, h), color or accent), 2)
            f.Rotation = angle
            return f
        end
        local shape = item[3]
        if shape == "gun" then
            stroke(5, 11, 25, 6, -8)
            stroke(9, 15, 7, 12, 18, sub)
        elseif shape == "bow" then
            stroke(6, 16, 25, 4, -42, sub)
            stroke(10, 9, 14, 4, 15)
            stroke(22, 14, 4, 13, -10)
        elseif shape == "axe" then
            stroke(15, 6, 4, 25, 36, sub)
            stroke(17, 7, 12, 10, 32)
        else
            stroke(11, 12, 21, 5, -45)
            stroke(9, 19, 10, 3, 45, sub)
            stroke(5, 24, 10, 4, -45, sub)
        end
        if item[2] == "Chroma" then
            make("UIGradient", badge, {Color = ColorSequence.new(hex("FF83C5"), hex("79EFFF"))})
            badge.BackgroundColor3 = hex("695C70")
        end
    end
    local function row(s, i, item, note, action, fn, flash)
        local r = round(frame(s, px(0, 0), U(1, -6, 0, 48), flash and purple or tile), 8)
        r.LayoutOrder = i
        icon(r, item)
        label(r, item[1], px(46, 3), U(1, -100, 0, 22), 14)
        label(r, note, px(46, 24), U(1, -100, 0, 20), 12, sub)
        button(r, action, U(1, -50, 0, 3), px(46, 42), panel, fn)
        if flash then animate(r, {BackgroundColor3 = tile}) end
    end
    local function empty(s, message)
        label(s, message, px(0, 0), U(1, -6, 0, 35), 13, sub)
    end

    local function side(title, pick)
        local box = round(frame(trade, px(0, 0), px(0, 0), panel), 9)
        label(box, title, px(8, 0), U(1, -68, 0, 44), 15)
        button(box, "+ Add", U(1, -57, 0, 3), px(53, 38), purple, function() switch(pick) end)
        return box, scroll(box, px(4, 46), U(1, -8, 1, -50))
    end
    local left, leftList = side("My Offer", "PickMine")
    local right, rightList = side("Their Offer", "PickTheirs")
    local function finish(message)
        table.clear(mine)
        table.clear(theirs)
        resetReady()
        status.Text = message
        refreshTrade()
    end
    local accept
    accept = button(trade, "Accept", U(0, 0, 1, -42), U(0.5, -3, 0, 42), purple, function()
        if not next(mine) and not next(theirs) then
            status.Text = "Add at least one item to an offer."
            return
        end
        if phase == "waiting" then return end
        if phase == "ready" then
            for name, n in pairs(mine) do
                assert(count(bag, name) >= n, "Offer exceeds local stock")
            end
            for name, n in pairs(mine) do add(bag, name, -n) end
            for name, n in pairs(theirs) do add(bag, name, n) end
            finish("Local trade complete. Collection updated.")
            return
        end
        phase = "waiting"
        local token = revision
        status.Text = "Review both offers before confirming."
        task.spawn(guarded(function()
            for seconds = 3, 1, -1 do
                if not screen.Parent or revision ~= token then return end
                accept.Text = "Wait  " .. seconds .. "s"
                task.wait(1)
            end
            if not screen.Parent or revision ~= token then return end
            phase, accept.Text = "ready", "Confirm"
        end))
    end)
    button(trade, "Cancel", U(0.5, 3, 1, -42), U(0.5, -3, 0, 42), red,
        function() finish("Local trade cancelled.") end)

    refreshTrade = function(changed, name)
        local function draw(s, stock)
            clearRows(s)
            for i, item in ipairs(items) do
                local key = item[1]
                if count(stock, key) > 0 then
                    row(s, i, item, "Offered  ×" .. stock[key], "−", function()
                        add(stock, key, -1)
                        resetReady()
                        status.Text = "Removed from offer: " .. key
                        refreshTrade(stock, key)
                    end, stock == changed and key == name)
                end
            end
            if not next(stock) then empty(s, "Empty offer") end
        end
        draw(leftList, mine)
        draw(rightList, theirs)
        if changed then
            local box = changed == mine and left or right
            box.BackgroundColor3 = purple
            animate(box, {BackgroundColor3 = panel})
        end
        if phase == "edit" then accept.Text = "Accept" end
    end

    refreshList = function(flash)
        clearRows(list)
        for g, b in pairs(filters) do b.BackgroundColor3 = g == group and purple or tile end
        local visible = 0
        local query = string.lower(search.Text)
        for i, item in ipairs(items) do
            local name, category = item[1], item[2]
            local owned = count(bag, name)
            local free = owned - count(mine, name)
            local show = (mode ~= "Bag" or owned > 0) and (mode ~= "PickMine" or free > 0)
            if show and (group == "All" or group == category)
                and string.find(string.lower(name), query, 1, true) then
                visible = visible + 1
                local note = category .. "  ·  Owned ×" .. owned
                if mode == "PickMine" then note = category .. "  ·  Available ×" .. free end
                row(list, i, item, note, mode == "Bag" and "−" or "Add", function()
                    if mode == "Catalog" then
                        add(bag, name, 1)
                        status.Text = "Added to collection: " .. name
                    elseif mode == "Bag" then
                        add(bag, name, -1)
                        if count(mine, name) > count(bag, name) then
                            add(mine, name, -1)
                            resetReady()
                        end
                        status.Text = "Removed from collection: " .. name
                    else
                        local stock = mode == "PickMine" and mine or theirs
                        if stock == mine and count(mine, name) >= count(bag, name) then return end
                        add(stock, name, 1)
                        resetReady()
                        switch("Trade", stock, name)
                        status.Text = "Added to offer: " .. name
                        return
                    end
                    refreshList(name)
                end, flash == name)
            end
        end
        if visible == 0 then
            empty(list, mode == "PickMine" and "No matches. Add stock in Inventory." or "No matching items.")
        end
    end

    switch = function(target, changed, name)
        mode = target
        local picking = mode == "PickMine" or mode == "PickTheirs"
        local trading = picking or mode == "Trade"
        catalog.Visible, trade.Visible = mode ~= "Trade", mode == "Trade"
        invTab.BackgroundColor3 = trading and tile or red
        tradeTab.BackgroundColor3 = trading and red or tile
        if mode == "Trade" then
            status.Text = phase == "edit" and "Build an offer on either side." or "Review both offers before confirming."
            refreshTrade(changed, name)
        else
            group = "All"
            search.Text = ""
            list.CanvasPosition = Vector2.zero
            modeButton.Text = picking and "Back" or (mode == "Bag" and "Catalog" or "My items")
            if picking then status.Text = mode == "PickMine" and "Choose for My Offer." or "Choose for Their Offer."
            elseif mode == "Bag" then status.Text = "My items  ·  Tap − to remove one copy."
            else status.Text = "Catalog  ·  Tap Add for each copy." end
            refreshList()
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(guarded(function() refreshList() end))

    local folded, x, y = false, nil, nil
    local width, height, zoom = 680, 480, 1
    local function position(nx, ny)
        local area = surface.AbsoluteSize
        x = math.clamp(nx, 0, math.max(0, area.X - width * zoom))
        y = math.clamp(ny, 0, math.max(0, area.Y - (folded and 46 or height) * zoom))
        anchor.Position = px(x, y)
    end
    local sizeTween
    local function layout(smooth)
        local a = surface.AbsoluteSize
        if a.X <= 0 or a.Y <= 0 then return end
        zoom = math.max(0.05, math.min(1, a.X / 334, a.Y / 354))
        scale.Scale = zoom
        width = math.min(680, math.floor(a.X / zoom) - 12)
        height = math.min(510, math.floor(a.Y / zoom) - 12)
        local size = px(width, folded and 46 or height)
        if sizeTween then sizeTween:Cancel() end
        if smooth then sizeTween = animate(win, {Size = size}) else win.Size = size end
        if width < 510 then
            left.Position, left.Size = px(0, 0), U(1, 0, 0.5, -27)
            right.Position, right.Size = U(0, 0, 0.5, -22), U(1, 0, 0.5, -27)
        else
            left.Position, left.Size = px(0, 0), U(0.5, -3, 1, -48)
            right.Position, right.Size = U(0.5, 3, 0, 0), U(0.5, -3, 1, -48)
        end
        position(x or (a.X - width * zoom)/2, y or (a.Y - height * zoom)/2)
    end
    local minimize
    minimize = button(bar, "−", U(1, -88, 0, 2), px(41, 42), tile, function()
        folded = not folded
        body.Visible, minimize.Text = not folded, folded and "+" or "−"
        layout(true)
    end)
    button(bar, "×", U(1, -44, 0, 2), px(41, 42), red, function()
        cleanup()
        screen:Destroy()
    end)
    local drag, origin, start
    handle.InputBegan:Connect(function(e)
        if drag or not x then return end
        if e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1 then
            drag, origin, start = e, e.Position, Vector2.new(x, y)
        end
    end)
    table.insert(external, input.InputChanged:Connect(function(e)
        if not drag then return end
        if e == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1
            and e.UserInputType == Enum.UserInputType.MouseMovement) then
            position(start.X + e.Position.X - origin.X, start.Y + e.Position.Y - origin.Y)
        end
    end))
    table.insert(external, input.InputEnded:Connect(function(e)
        if e == drag then drag = nil end
    end))
    table.insert(external, input.WindowFocusReleased:Connect(function() drag = nil end))
    surface:GetPropertyChangedSignal("AbsoluteSize"):Connect(guarded(layout))
    layout()
    switch("Catalog")
end

local ok, err = pcall(main)
if not ok then
    report(err)
    cleanup()
    if screen then screen:Destroy() end
end

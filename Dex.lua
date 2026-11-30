local UI = (function()    local cr = cloneref or function(x) return x end    local TweenService = cr(game:GetService("TweenService"))    local UserInputService = cr(game:GetService("UserInputService"))    local HttpService = cr(game:GetService("HttpService"))    local Players = cr(game:GetService("Players"))    if not game:IsLoaded() then game.Loaded:Wait() end    local C = {        Bg = Color3.fromRGB(15, 15, 17),        Card = Color3.fromRGB(24, 24, 27),        Accent = Color3.fromRGB(255, 255, 255),        Muted = Color3.fromRGB(160, 160, 165),        On = Color3.fromRGB(255, 255, 255),        Off = Color3.fromRGB(55, 55, 58),    }    local IS_PC = not UserInputService.TouchEnabled    local listening = false    local hotkeyEntries = {}    local shutdownHooks = {}    local ROW_H, TAB_H, TAB_GAP, TOP_H, SIDE_W, FLOAT_SIZE = 26, 28, 2, 34, 96, 46    local TOGGLE_KEY = Enum.KeyCode.RightShift    local CONFIG_FOLDER = "BB_Dex"    local CONFIG_FILE = CONFIG_FOLDER .. "/config.json"    local ICON_URLS = {        player = "https://img.icons8.com/material-rounded/24/ffffff/user.png",        settings = "https://img.icons8.com/material-rounded/24/ffffff/settings.png",        brand_logo = "https://raw.githubusercontent.com/genjutsu-one/sakuramenu/main/file_000000001c7481f48fc3b980f109afe6.png",        floating_button = "https://raw.githubusercontent.com/genjutsu-one/sakuramenu/main/file_0000000001308210b2a1abcfd640b720.png",    }    local assetCache = {}    local function getCachedAsset(name, url)        local setter = getcustomasset or getsynasset        if not setter or not writefile or not game.HttpGet then return nil end        if assetCache[name] then return assetCache[name] end        local folder = CONFIG_FOLDER .. "/assets"        local path = folder .. "/" .. name .. ".png"        pcall(function()            if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end            if makefolder and isfolder and not isfolder(folder) then makefolder(folder) end        end)        local exists = false        if isfile then            local ok, result = pcall(isfile, path)            exists = ok and result        end        if not exists then            local ok, data = pcall(function() return game:HttpGet(url) end)            if not ok or type(data) ~= "string" then return nil end            local a, b, c, d = string.byte(data, 1, 4)            if a ~= 137 or b ~= 80 or c ~= 78 or d ~= 71 then return nil end            if not pcall(writefile, path, data) then return nil end        end        local ok, asset = pcall(setter, path)        if ok then            assetCache[name] = asset            return asset        end        return nil    end    local saved = {}    pcall(function()        if isfile and isfile(CONFIG_FILE) then            local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))            if type(decoded) == "table" then saved = decoded end        end    end)    if type(saved.controls) ~= "table" then saved.controls = {} end    if type(saved.hotkeys) ~= "table" then saved.hotkeys = {} end    if type(saved.hotkeys.binds) ~= "table" then saved.hotkeys.binds = {} end    local function keyFromName(n)        if type(n) ~= "string" then return nil end        local ok, k = pcall(function() return Enum.KeyCode[n] end)        return ok and k or nil    end    if IS_PC and keyFromName(saved.hotkeys.menu) then TOGGLE_KEY = keyFromName(saved.hotkeys.menu) end    local function savedValue(key, default)        local c = saved.controls[key]        return c and tonumber(c.value) or default    end    local saveToken = 0    local function persist(key, value)        saved.controls[key] = { value = value }        saveToken = saveToken + 1        local my = saveToken        task.delay(0.4, function()            if my ~= saveToken then return end            pcall(function()                if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end                if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(saved)) end            end)        end)    end    local T = savedValue("settings_menu_transparency", 50) / 100    local SCALE = savedValue("settings_menu_size", 120) / 100    local conns = {}    local function bind(signal, fn)        local c = signal:Connect(fn)        conns[#conns + 1] = c        return c    end    local function corner(radius, parent)        local c = Instance.new("UICorner")        c.CornerRadius = UDim.new(0, radius)        c.Parent = parent        return c    end    local function stroke(parent, color, transparency, thickness)        local s = Instance.new("UIStroke")        s.Color = color or C.Accent        s.Transparency = transparency or 0.9        s.Thickness = thickness or 1        s.Parent = parent        return s    end    local function tween(obj, time, props, style, dir)        local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)        t:Play()        return t    end    local function newFrame(props, parent)        local f = Instance.new("Frame")        f.BackgroundColor3 = C.Bg        f.BorderSizePixel = 0        for k, v in pairs(props) do f[k] = v end        f.Parent = parent        return f    end    local function newLabel(props, parent)        local l = Instance.new("TextLabel")        l.BackgroundTransparency = 1        l.Font = Enum.Font.GothamMedium        l.TextColor3 = C.Accent        l.TextSize = 11        for k, v in pairs(props) do l[k] = v end        l.Parent = parent        return l    end    local function newButton(props, parent)        local b = Instance.new("TextButton")        b.BackgroundTransparency = 1        b.BorderSizePixel = 0        b.AutoButtonColor = false        b.Text = ""        for k, v in pairs(props) do b[k] = v end        b.Parent = parent        return b    end    local function isPointer(i)        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch    end    local function isMove(i)        return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch    end    local function fire(cb, ...)        if not cb then return end        local ok, err = pcall(cb, ...)        if not ok then warn("Dex:", err) end    end    local registry = {}    local themed = {}    local function themedFrame(obj)        themed[#themed + 1] = obj        obj.BackgroundTransparency = T        return obj    end    local function drawLogo(parent, size)        local asset = getCachedAsset("brand_logo_white", ICON_URLS.brand_logo)        if asset then            local img = Instance.new("ImageLabel")            img.Size = UDim2.fromOffset(size, size)            img.BackgroundTransparency = 1            img.Image = asset            img.ScaleType = Enum.ScaleType.Fit            img.Parent = parent            corner(math.max(3, math.floor(size * 0.18)), img)            return img        end        local holder = newFrame({ Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)        for i = 1, 5 do            local angle = (360 / 5) * i            local rad = math.rad(angle)            local petal = corner(size, newFrame({                Size = UDim2.fromOffset(size * 0.3, size * 0.46),                Position = UDim2.new(0.5, math.sin(rad) * size * 0.19, 0.5, -math.cos(rad) * size * 0.19),                AnchorPoint = Vector2.new(0.5, 0.5),                Rotation = angle,                BackgroundColor3 = C.Accent,            }, holder))            stroke(petal.Parent, C.Accent, 0.35, 1)        end        corner(size, newFrame({            Size = UDim2.fromOffset(size * 0.24, size * 0.24),            Position = UDim2.fromScale(0.5, 0.5),            AnchorPoint = Vector2.new(0.5, 0.5),            BackgroundColor3 = C.Accent,            ZIndex = 2,        }, holder))        return holder    end    local function makeDraggable(object, handle, onClick)        handle.Active = true        local dragging, moved, startInput, startPos = false, false, nil, nil        handle.InputBegan:Connect(function(input)            if not isPointer(input) then return end            dragging, moved = true, false            startInput, startPos = input.Position, object.Position        end)        bind(UserInputService.InputChanged, function(input)            if not dragging or not isMove(input) then return end            local d = input.Position - startInput            if math.abs(d.X) + math.abs(d.Y) > 5 then moved = true end            object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)        end)        bind(UserInputService.InputEnded, function(input)            if not dragging or not isPointer(input) then return end            dragging = false            if onClick and not moved then onClick() end        end)    end    local gui = Instance.new("ScreenGui")    gui.Name = "DexMenu"    gui.ResetOnSpawn = false    gui.IgnoreGuiInset = true    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling    gui.Enabled = false    do        local mounted = false        local okHui, hui = pcall(function() return gethui and gethui() end)        if okHui and hui then            mounted = pcall(function() gui.Parent = hui end) and gui.Parent ~= nil        end        if not mounted then            mounted = pcall(function() gui.Parent = cr(game:GetService("CoreGui")) end) and gui.Parent ~= nil        end        if not mounted then            gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")        end        for _, g in ipairs(gui.Parent:GetChildren()) do            if g ~= gui and g.Name == "DexMenu" then g:Destroy() end        end    end    local function fullSize()        local cam = workspace.CurrentCamera        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)        local w = math.clamp(vp.X * 0.52, 400, 520) * SCALE        local h = math.clamp(vp.Y * 0.66, 250, 330) * SCALE        return UDim2.fromOffset(math.min(w, vp.X - 16), math.min(h, vp.Y - 16))    end    local FULL = fullSize()    local Main = newFrame({        Name = "MainFrame",        AnchorPoint = Vector2.new(0.5, 0.5),        Position = UDim2.fromScale(0.5, 0.5),        Size = FULL,        BackgroundTransparency = T,        ClipsDescendants = true,        Active = true,    }, gui)    corner(12, Main)    stroke(Main, C.Accent, 0.88, 1)    local TopBar = newFrame({        Name = "TopBar",        Size = UDim2.new(1, 0, 0, TOP_H),        BackgroundTransparency = 1,    }, Main)    local function trafficLight(x, color)        local b = newButton({            Size = UDim2.fromOffset(13, 13),            Position = UDim2.new(0, x, 0.5, 0),            AnchorPoint = Vector2.new(0, 0.5),            BackgroundTransparency = 0,            BackgroundColor3 = color,            ZIndex = 5,        }, TopBar)        corner(7, b)        local glyph = newLabel({            Size = UDim2.fromScale(1, 1),            Font = Enum.Font.GothamBold,            TextSize = 11,            TextColor3 = Color3.fromRGB(60, 20, 18),            TextTransparency = 1,            ZIndex = 6,        }, b)        return b, glyph    end    local btnClose, glyphClose = trafficLight(12, Color3.fromRGB(255, 95, 86))    local btnMin, glyphMin = trafficLight(31, Color3.fromRGB(254, 188, 46))    glyphClose.Text = "×"    glyphMin.Text = "−"    local function showGlyphs(v)        glyphClose.TextTransparency = v and 0 or 1        glyphMin.TextTransparency = v and 0 or 1    end    for _, b in ipairs({ btnClose, btnMin }) do        b.MouseEnter:Connect(function() showGlyphs(true) end)        b.MouseLeave:Connect(function() showGlyphs(false) end)    end    local logoHolder = newFrame({        Size = UDim2.fromOffset(22, 22),        Position = UDim2.new(0, 58, 0.5, 0),        AnchorPoint = Vector2.new(0, 0.5),        BackgroundTransparency = 1,    }, TopBar)    drawLogo(logoHolder, 22)    local title = newLabel({        Text = "Dex",        Position = UDim2.new(0, 86, 0, 0),        Size = UDim2.new(0, 100, 1, 0),        TextXAlignment = Enum.TextXAlignment.Left,        Font = Enum.Font.GothamBold,        TextSize = 15,    }, TopBar)    local grad = Instance.new("UIGradient")    grad.Color = ColorSequence.new({        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 82, 145)),        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(255, 195, 225)),        ColorSequenceKeypoint.new(1, Color3.fromRGB(174, 92, 255)),    })    grad.Parent = title    newFrame({        Size = UDim2.new(1, 0, 0, 1),        Position = UDim2.new(0, 0, 1, 0),        BackgroundColor3 = C.Accent,        BackgroundTransparency = 0.9,    }, TopBar)    makeDraggable(Main, TopBar)    local Body = newFrame({        Name = "Body",        Size = UDim2.new(1, 0, 1, -TOP_H),        Position = UDim2.new(0, 0, 0, TOP_H),        BackgroundTransparency = 1,    }, Main)    local Sidebar = newFrame({        Name = "Sidebar",        Size = UDim2.new(0, SIDE_W, 1, 0),        BackgroundTransparency = 1,    }, Body)    newFrame({        Size = UDim2.new(0, 1, 1, 0),        Position = UDim2.new(1, 0, 0, 0),        BackgroundColor3 = C.Accent,        BackgroundTransparency = 0.9,    }, Sidebar)    local TabList = Instance.new("ScrollingFrame")    TabList.Name = "TabList"    TabList.Size = UDim2.new(1, -12, 1, -16)    TabList.Position = UDim2.new(0, 6, 0, 8)    TabList.BackgroundTransparency = 1    TabList.BorderSizePixel = 0    TabList.ScrollBarThickness = 0    TabList.CanvasSize = UDim2.new()    TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y    TabList.ScrollingDirection = Enum.ScrollingDirection.Y    TabList.Parent = Sidebar    local Selector = themedFrame(newFrame({        Name = "Selector",        Size = UDim2.new(1, 0, 0, TAB_H),        BackgroundColor3 = C.Card,        ZIndex = 0,        Visible = false,    }, TabList))    corner(8, Selector)    local Content = newFrame({        Name = "Content",        Size = UDim2.new(1, -SIDE_W, 1, 0),        Position = UDim2.new(0, SIDE_W, 0, 0),        BackgroundTransparency = 1,    }, Body)    local tabs = {}    local firstSelected = false    local activeTab    local function layoutTabs()        local i = 0        for _, pinned in ipairs({ false, true }) do            for _, t in ipairs(tabs) do                if t.pinned == pinned then                    i = i + 1                    t.pos = UDim2.new(0, 0, 0, (i - 1) * (TAB_H + TAB_GAP))                    t.btn.Position = t.pos                end            end        end        if activeTab then Selector.Position = activeTab.pos end    end    local function selectTab(tab, instant)        activeTab = tab        for _, t in ipairs(tabs) do            local on = t == tab            t.page.Visible = on            if t.lock then t.lock.Visible = on end            tween(t.label, 0.2, { TextColor3 = on and C.Accent or C.Muted })            if t.icon then tween(t.icon, 0.2, { ImageColor3 = on and C.Accent or C.Muted }) end        end        Selector.Visible = true        tween(Selector, instant and 0 or 0.25, { Position = tab.pos })    end    local Float    local visible = true    local function setVisible(v)        if v == visible then return end        visible = v        if v then            Main.Visible = true            Main.Size = UDim2.fromOffset(0, 0)            Main.BackgroundTransparency = 1            tween(Main, 0.4, { Size = FULL, BackgroundTransparency = T }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)        else            local t = tween(Main, 0.3, { Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)            t.Completed:Connect(function()                if not visible then Main.Visible = false end            end)        end        if Float then Float.Visible = (not v) and not IS_PC end    end    Float = newButton({        Name = "FloatBtn",        Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),        Position = UDim2.fromOffset(70, 230),        AnchorPoint = Vector2.new(0.5, 0.5),        BackgroundTransparency = 0,        BackgroundColor3 = Color3.fromRGB(8, 8, 10),        Visible = false,        ZIndex = 80,    }, gui)    corner(FLOAT_SIZE, Float)    stroke(Float, C.Accent, 0.35, 2)    local floatingImage = getCachedAsset("floating_button", ICON_URLS.floating_button)    if floatingImage then        local image = Instance.new("ImageLabel")        image.Name = "BrandImage"        image.Size = UDim2.fromScale(1, 1)        image.BackgroundTransparency = 1        image.Image = floatingImage        image.ScaleType = Enum.ScaleType.Fit        image.ZIndex = 81        image.Parent = Float    else        newLabel({            Text = "F",            Size = UDim2.fromScale(1, 1),            Font = Enum.Font.GothamBlack,            TextSize = 20,            ZIndex = 81,        }, Float)    end    makeDraggable(Float, Float, function() setVisible(true) end)    btnMin.MouseButton1Click:Connect(function() setVisible(false) end)    local confirmOpen = false    local function confirmClose()        if confirmOpen then return end        confirmOpen = true        local backdrop = newButton({            Name = "CloseConfirm",            Size = UDim2.fromScale(1, 1),            BackgroundColor3 = Color3.fromRGB(0, 0, 0),            BackgroundTransparency = 0.5,            ZIndex = 200,        }, gui)        local card = newFrame({            AnchorPoint = Vector2.new(0.5, 0.5),            Position = UDim2.fromScale(0.5, 0.5),            Size = UDim2.fromOffset(320, 140),            BackgroundColor3 = C.Card,            ZIndex = 201,        }, backdrop)        corner(12, card)        stroke(card, C.Accent, 0.85, 1)        newLabel({            Text = "Close menu",            Position = UDim2.fromOffset(16, 12),            Size = UDim2.new(1, -32, 0, 22),            TextXAlignment = Enum.TextXAlignment.Left,            Font = Enum.Font.GothamBold,            TextSize = 16,            ZIndex = 202,        }, card)        newLabel({            Text = "Are you sure you want to close the menu? This will turn off the script.",            Position = UDim2.fromOffset(16, 40),            Size = UDim2.new(1, -32, 0, 40),            TextXAlignment = Enum.TextXAlignment.Left,            TextYAlignment = Enum.TextYAlignment.Top,            TextWrapped = true,            TextColor3 = C.Muted,            TextSize = 13,            ZIndex = 202,        }, card)        local function dialogButton(text, x, bg, fg)            local b = newButton({                Text = text,                AnchorPoint = Vector2.new(0.5, 1),                Position = UDim2.new(x, 0, 1, -14),                Size = UDim2.fromOffset(110, 30),                BackgroundTransparency = 0,                BackgroundColor3 = bg,                TextColor3 = fg,                Font = Enum.Font.GothamBold,                TextSize = 14,                ZIndex = 202,            }, card)            corner(8, b)            return b        end        local yes = dialogButton("Yes", 0.3, C.Accent, Color3.fromRGB(15, 15, 17))        local no = dialogButton("No", 0.7, C.Off, C.Accent)        yes.MouseButton1Click:Connect(function()            for _, obj in pairs(registry) do                if obj.get and obj.set then                    local ok, v = pcall(obj.get, obj)                    if ok and v == true then pcall(obj.set, obj, false) end                end            end            for _, fn in ipairs(shutdownHooks) do pcall(fn) end            for _, c in ipairs(conns) do c:Disconnect() end            gui:Destroy()        end)        no.MouseButton1Click:Connect(function()            backdrop:Destroy()            confirmOpen = false        end)    end    btnClose.MouseButton1Click:Connect(confirmClose)    bind(UserInputService.InputBegan, function(input, processed)        if processed or listening then return end        if input.KeyCode == TOGGLE_KEY then setVisible(not visible) end    end)    local function buildGroup(tab, titleText, side)        local right = side == "right"        local col = right and tab.right or tab.left        if right then            tab.left.Size = UDim2.new(0.5, -4, 0, 0)            tab.right.Visible = true        end        tab.count = tab.count + 1        local group = themedFrame(newFrame({            Name = "Group",            Size = UDim2.new(1, 0, 0, 0),            AutomaticSize = Enum.AutomaticSize.Y,            BackgroundColor3 = C.Card,            LayoutOrder = tab.count,        }, col))        corner(8, group)        stroke(group, C.Accent, 0.9, 1)        local layout = Instance.new("UIListLayout")        layout.Padding = UDim.new(0, 2)        layout.SortOrder = Enum.SortOrder.LayoutOrder        layout.Parent = group        local pad = Instance.new("UIPadding")        pad.PaddingLeft = UDim.new(0, 8)        pad.PaddingRight = UDim.new(0, 8)        pad.PaddingBottom = UDim.new(0, 5)        pad.Parent = group        local order = 0        local function row(h)            order = order + 1            return newFrame({                Size = UDim2.new(1, 0, 0, h),                BackgroundTransparency = 1,                LayoutOrder = order,            }, group)        end        newLabel({            Text = titleText,            Size = UDim2.new(1, 0, 0, 24),            TextXAlignment = Enum.TextXAlignment.Left,            Font = Enum.Font.GothamBold,            TextSize = 12,            LayoutOrder = 0,        }, group)        local api = {}        function api:create_toggle(flag, opts)            opts = opts or {}            local state = opts.default == true            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -38, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local track = newFrame({                Size = UDim2.fromOffset(30, 16),                Position = UDim2.new(1, 0, 0.5, 0),                AnchorPoint = Vector2.new(1, 0.5),                BackgroundColor3 = state and C.On or C.Off,            }, r)            corner(8, track)            local knob = newFrame({                Size = UDim2.fromOffset(10, 10),                AnchorPoint = Vector2.new(0, 0.5),                Position = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),                BackgroundColor3 = C.Bg,            }, track)            corner(5, knob)            local obj = {}            function obj:set(v, silent)                state = v == true                tween(track, 0.18, { BackgroundColor3 = state and C.On or C.Off })                tween(knob, 0.18, { Position = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })                if not silent then fire(opts.callback, state) end            end            function obj:get() return state end            newButton({ Size = UDim2.fromScale(1, 1), ZIndex = 5 }, r).MouseButton1Click:Connect(function()                obj:set(not state)            end)            if state then fire(opts.callback, state) end            if flag then                registry[flag] = obj                if string.sub(flag, 1, 9) ~= "settings_" then                    hotkeyEntries[#hotkeyEntries + 1] = { flag = flag, title = opts.title or flag, group = titleText }                end            end            return obj        end        function api:create_slider(flag, opts)            opts = opts or {}            local min, max = opts.minimum or 0, opts.maximum or 100            local value = opts.default or min            local rounding = opts.rounding            local r = row(36)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -40, 0, 16),                Position = UDim2.new(0, 0, 0, 2),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local valueLabel = newLabel({                Size = UDim2.fromOffset(40, 16),                Position = UDim2.new(1, 0, 0, 2),                AnchorPoint = Vector2.new(1, 0),                TextXAlignment = Enum.TextXAlignment.Right,                Font = Enum.Font.GothamBold,            }, r)            local hit = newFrame({                Position = UDim2.new(0, 0, 0, 20),                Size = UDim2.new(1, 0, 0, 14),                BackgroundTransparency = 1,                Active = true,            }, r)            local track = newFrame({                Size = UDim2.new(1, 0, 0, 6),                Position = UDim2.new(0, 0, 0.5, 0),                AnchorPoint = Vector2.new(0, 0.5),                BackgroundColor3 = C.Off,            }, hit)            corner(3, track)            local fill = newFrame({ Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.On }, track)            corner(3, fill)            local handle = newFrame({                Size = UDim2.fromOffset(12, 12),                AnchorPoint = Vector2.new(0.5, 0.5),                BackgroundColor3 = C.Accent,            }, track)            corner(6, handle)            local function render()                local t = math.clamp((value - min) / (max - min), 0, 1)                fill.Size = UDim2.new(t, 0, 1, 0)                handle.Position = UDim2.new(t, 0, 0.5, 0)                valueLabel.Text = rounding and tostring(math.floor(value + 0.5)) or string.format("%.1f", value)            end            local function setValue(v)                v = math.clamp(v, min, max)                if rounding then v = math.floor(v + 0.5) else v = math.floor(v * 100 + 0.5) / 100 end                if v == value then return end                value = v                render()                fire(opts.callback, value)            end            local scroller = tab.page            local dragConn, endConn            local function update(x)                setValue(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))            end            local function stop()                if dragConn then dragConn:Disconnect() dragConn = nil end                if endConn then endConn:Disconnect() endConn = nil end                scroller.ScrollingEnabled = true            end            hit.InputBegan:Connect(function(input)                if not isPointer(input) then return end                stop()                scroller.ScrollingEnabled = false                update(input.Position.X)                dragConn = UserInputService.InputChanged:Connect(function(i)                    if isMove(i) then update(i.Position.X) end                end)                endConn = UserInputService.InputEnded:Connect(function(i)                    if isPointer(i) then stop() end                end)            end)            render()            fire(opts.callback, value)            local obj = {}            function obj:set(v) setValue(tonumber(v) or value) end            function obj:get() return value end            if flag then registry[flag] = obj end            return obj        end        function api:create_dropdown(flag, opts)            opts = opts or {}            local options = opts.options or {}            local selected = opts.default or options[1]            local expanded = false            local openH = ROW_H            local r = row(ROW_H)            r.ClipsDescendants = true            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -88, 0, ROW_H),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local selector = themedFrame(newButton({                Size = UDim2.fromOffset(84, 20),                Position = UDim2.new(1, 0, 0, 3),                AnchorPoint = Vector2.new(1, 0),                BackgroundColor3 = C.Bg,                ZIndex = 2,            }, r))            corner(6, selector)            stroke(selector, C.Accent, 0.85, 1)            local selectedLabel = newLabel({                Text = tostring(selected or "None"),                Position = UDim2.new(0, 7, 0, 0),                Size = UDim2.new(1, -22, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,                TextSize = 10,                ZIndex = 3,            }, selector)            local arrow = newFrame({                Size = UDim2.fromOffset(10, 10),                Position = UDim2.new(1, -11, 0.5, 0),                AnchorPoint = Vector2.new(0.5, 0.5),                BackgroundTransparency = 1,                ZIndex = 3,            }, selector)            for _, rot in ipairs({ 45, -45 }) do                corner(1, newFrame({                    Size = UDim2.fromOffset(6, 2),                    Position = UDim2.new(0.5, 0, 0.5, rot > 0 and -2 or 2),                    AnchorPoint = Vector2.new(0.5, 0.5),                    Rotation = rot,                    BackgroundColor3 = C.Muted,                    ZIndex = 3,                }, arrow))            end            local list = Instance.new("ScrollingFrame")            list.Position = UDim2.new(0, 0, 0, ROW_H + 2)            list.BackgroundTransparency = 1            list.BorderSizePixel = 0            list.ScrollBarThickness = 2            list.ScrollBarImageColor3 = C.Accent            list.ScrollBarImageTransparency = 0.6            list.Parent = r            local lay = Instance.new("UIListLayout")            lay.Padding = UDim.new(0, 2)            lay.SortOrder = Enum.SortOrder.LayoutOrder            lay.Parent = list            local items = {}            local function refresh()                for value, item in pairs(items) do                    local on = value == selected                    item.btn.BackgroundTransparency = on and T or 1                    item.label.TextColor3 = on and C.Accent or C.Muted                end                selectedLabel.Text = tostring(selected or "None")            end            local function collapse()                expanded = false                tween(r, 0.18, { Size = UDim2.new(1, 0, 0, ROW_H) })                tween(arrow, 0.18, { Rotation = 0 })            end            local function build()                for _, child in ipairs(list:GetChildren()) do                    if child:IsA("GuiButton") then child:Destroy() end                end                items = {}                local shown = math.min(#options, 5)                openH = ROW_H + 4 + shown * 24                list.Size = UDim2.new(1, 0, 0, shown * 24)                list.CanvasSize = UDim2.new(0, 0, 0, #options * 24)                for i, value in ipairs(options) do                    local btn = newButton({                        Size = UDim2.new(1, -6, 0, 22),                        BackgroundTransparency = 1,                        BackgroundColor3 = C.Bg,                        LayoutOrder = i,                    }, list)                    corner(6, btn)                    local label = newLabel({                        Text = tostring(value),                        Position = UDim2.new(0, 8, 0, 0),                        Size = UDim2.new(1, -16, 1, 0),                        TextXAlignment = Enum.TextXAlignment.Left,                        TextTruncate = Enum.TextTruncate.AtEnd,                        TextColor3 = C.Muted,                    }, btn)                    items[value] = { btn = btn, label = label }                    btn.MouseButton1Click:Connect(function()                        selected = value                        refresh()                        collapse()                        fire(opts.callback, value)                    end)                end                refresh()                if expanded then r.Size = UDim2.new(1, 0, 0, openH) end            end            selector.MouseButton1Click:Connect(function()                expanded = not expanded                tween(r, 0.18, { Size = UDim2.new(1, 0, 0, expanded and openH or ROW_H) })                tween(arrow, 0.18, { Rotation = expanded and 90 or 0 })            end)            build()            if selected ~= nil then fire(opts.callback, selected) end            local obj = {}            function obj:set(v)                if items[v] then                    selected = v                    refresh()                    fire(opts.callback, v)                end            end            function obj:get() return selected end            function obj:set_options(newOptions)                options = newOptions or {}                local found = false                for _, v in ipairs(options) do                    if v == selected then found = true end                end                if not found then selected = options[1] end                build()            end            if flag then registry[flag] = obj end            return obj        end        function api:create_info(flag, opts)            opts = opts or {}            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -64, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local valueLabel = newLabel({                Text = tostring(opts.value or ""),                Size = UDim2.fromOffset(64, ROW_H),                Position = UDim2.new(1, 0, 0, 0),                AnchorPoint = Vector2.new(1, 0),                TextXAlignment = Enum.TextXAlignment.Right,                Font = Enum.Font.GothamBold,            }, r)            local obj = {}            function obj:set(v) valueLabel.Text = tostring(v) end            return obj        end        function api:create_button(opts)            opts = opts or {}            local r = row(ROW_H)            local btn = themedFrame(newButton({                Size = UDim2.new(1, 0, 0, 22),                Position = UDim2.new(0, 0, 0.5, 0),                AnchorPoint = Vector2.new(0, 0.5),                BackgroundColor3 = C.Bg,            }, r))            corner(6, btn)            stroke(btn, C.Accent, 0.85, 1)            local label = newLabel({                Text = opts.title or "",                Size = UDim2.fromScale(1, 1),                Font = Enum.Font.GothamBold,            }, btn)            local token = 0            local obj = {}            function obj:flash(text)                token = token + 1                local my = token                label.Text = text                task.delay(1, function()                    if my == token then label.Text = opts.title or "" end                end)            end            btn.MouseButton1Click:Connect(function() fire(opts.callback, obj) end)            return obj        end        function api:create_input(flag, opts)            opts = opts or {}            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -92, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local box = Instance.new("TextBox")            box.Size = UDim2.fromOffset(84, 20)            box.Position = UDim2.new(1, 0, 0.5, 0)            box.AnchorPoint = Vector2.new(1, 0.5)            box.BackgroundColor3 = C.Bg            box.BorderSizePixel = 0            box.TextColor3 = C.Accent            box.PlaceholderText = opts.placeholder or ""            box.PlaceholderColor3 = C.Muted            box.Font = Enum.Font.GothamMedium            box.TextSize = 10            box.TextXAlignment = Enum.TextXAlignment.Left            box.ClearTextOnFocus = false            box.ClipsDescendants = true            box.Text = opts.default or ""            box.Parent = r            themedFrame(box)            corner(6, box)            stroke(box, C.Accent, 0.85, 1)            local pad = Instance.new("UIPadding")            pad.PaddingLeft = UDim.new(0, 6)            pad.PaddingRight = UDim.new(0, 6)            pad.Parent = box            box.FocusLost:Connect(function() fire(opts.callback, box.Text) end)            local obj = {}            function obj:get() return box.Text end            function obj:set(v) box.Text = tostring(v) end            return obj        end        function api:create_keybind(flag, opts)            opts = opts or {}            local key = opts.default            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -92, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local btn = themedFrame(newButton({                Size = UDim2.fromOffset(84, 20),                Position = UDim2.new(1, 0, 0.5, 0),                AnchorPoint = Vector2.new(1, 0.5),                BackgroundColor3 = C.Bg,            }, r))            corner(6, btn)            stroke(btn, C.Accent, 0.85, 1)            local lbl = newLabel({                Size = UDim2.fromScale(1, 1),                TextSize = 10,                Font = Enum.Font.GothamBold,            }, btn)            local function show() lbl.Text = key and key.Name or "None" end            show()            btn.MouseButton1Click:Connect(function()                if listening then return end                listening = true                lbl.Text = "..."                local c                c = UserInputService.InputBegan:Connect(function(input)                    if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.Unknown then return end                    c:Disconnect()                    local changed = true                    if input.KeyCode == Enum.KeyCode.Escape then                        if opts.required then changed = false else key = nil end                    else                        key = input.KeyCode                    end                    task.defer(function() listening = false end)                    show()                    if changed then fire(opts.callback, key) end                end)            end)            local obj = {}            function obj:set(k) key = k; show() end            function obj:get() return key end            return obj        end        return api    end    local Category = {}    local function resolveDecal(id)        local ok, tex = pcall(function()            local obj = game:GetObjects("rbxassetid://" .. id)[1]            if obj and (obj:IsA("Decal") or obj:IsA("Texture")) then return obj.Texture end            return nil        end)        if ok and tex and tex ~= "" then return tex end        return id    end    local function createTab(name, iconId, pinned)        if type(iconId) == "string" and iconId:sub(1, 6) == "decal:" then            iconId = resolveDecal(iconId:sub(7))        end        if iconId and ICON_URLS[iconId] then            iconId = getCachedAsset(iconId .. "_white", ICON_URLS[iconId])        end        local btn = newButton({            Name = name,            Size = UDim2.new(1, 0, 0, TAB_H),            ZIndex = 2,        }, TabList)        local icon        if iconId then            local image = tostring(iconId)            icon = Instance.new("ImageLabel")            icon.Size = UDim2.fromOffset(14, 14)            icon.Position = UDim2.new(0, 10, 0.5, 0)            icon.AnchorPoint = Vector2.new(0, 0.5)            icon.BackgroundTransparency = 1            icon.Image = string.find(image, "^rbx") and image or ("rbxassetid://" .. image)            icon.ImageColor3 = C.Muted            icon.ScaleType = Enum.ScaleType.Fit            icon.Parent = btn        end        local label = newLabel({            Text = name,            Position = UDim2.new(0, icon and 31 or 12, 0, 0),            Size = UDim2.new(1, icon and -35 or -16, 1, 0),            TextXAlignment = Enum.TextXAlignment.Left,            TextSize = 12,            TextColor3 = C.Muted,        }, btn)        local page = Instance.new("ScrollingFrame")        page.Name = name .. "Page"        page.Size = UDim2.fromScale(1, 1)        page.BackgroundTransparency = 1        page.BorderSizePixel = 0        page.ScrollBarThickness = 2        page.ScrollBarImageColor3 = C.Accent        page.ScrollBarImageTransparency = 0.6        page.CanvasSize = UDim2.new()        page.AutomaticCanvasSize = Enum.AutomaticSize.Y        page.ScrollingDirection = Enum.ScrollingDirection.Y        page.Visible = false        page.Parent = Content        local holder = newFrame({            Position = UDim2.new(0, 8, 0, 8),            Size = UDim2.new(1, -16, 0, 0),            AutomaticSize = Enum.AutomaticSize.Y,            BackgroundTransparency = 1,        }, page)        local holderPad = Instance.new("UIPadding")        holderPad.PaddingBottom = UDim.new(0, 8)        holderPad.Parent = holder        local function column(pos2, size)            local f = newFrame({                Position = pos2,                Size = size,                AutomaticSize = Enum.AutomaticSize.Y,                BackgroundTransparency = 1,            }, holder)            local l = Instance.new("UIListLayout")            l.Padding = UDim.new(0, 8)            l.SortOrder = Enum.SortOrder.LayoutOrder            l.Parent = f            return f        end        local tab = {            btn = btn,            icon = icon,            label = label,            page = page,            pinned = pinned,            count = 0,            left = column(UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 0)),            right = column(UDim2.new(0.5, 4, 0, 0), UDim2.new(0.5, -4, 0, 0)),        }        tab.right.Visible = false        tabs[#tabs + 1] = tab        layoutTabs()        btn.MouseButton1Click:Connect(function() selectTab(tab) end)        if not pinned and not firstSelected then            firstSelected = true            selectTab(tab, true)        end        local api = {}        function api:create_group(titleText, side)            return buildGroup(tab, titleText, side)        end        function api:set_locked(text)            if tab.lock then tab.lock:Destroy() end            local lock = newFrame({                Name = "LockOverlay",                Size = UDim2.fromScale(1, 1),                BackgroundColor3 = Color3.fromRGB(0, 0, 0),                BackgroundTransparency = 0.25,                Active = true,                ZIndex = 20,                Visible = (activeTab == tab),            }, Content)            local label = newLabel({                Text = text or "TEMPORARILY UNAVAILABLE",                AnchorPoint = Vector2.new(0.5, 0.5),                Position = UDim2.fromScale(0.5, 0.5),                Size = UDim2.new(0.9, 0, 0, 90),                Font = Enum.Font.LuckiestGuy,                TextColor3 = Color3.fromRGB(255, 255, 255),                TextScaled = true,                TextWrapped = true,                Rotation = -4,                ZIndex = 21,            }, lock)            local limit = Instance.new("UITextSizeConstraint")            limit.MaxTextSize = 34            limit.MinTextSize = 12            limit.Parent = label            stroke(label, Color3.fromRGB(0, 0, 0), 0, 3)            tab.lock = lock        end        function api:create_canvas()            page.ScrollingEnabled = false            page.AutomaticCanvasSize = Enum.AutomaticSize.None            page.CanvasSize = UDim2.new()            holder.Visible = false            return page        end        function api:select()            selectTab(tab)        end        return api    end    function Category:create_tab(name, iconId)        return createTab(name, iconId, false)    end    local Settings = createTab("Settings", "decal:9405931596", true)    local settingsGroup = Settings:create_group("Menu", "left")    local ready = false    settingsGroup:create_slider("settings_menu_size", {        title = "Size",        minimum = 50,        maximum = 130,        default = math.floor(SCALE * 100 + 0.5),        rounding = true,        callback = function(v)            SCALE = v / 100            FULL = fullSize()            if visible then Main.Size = FULL end            if ready then persist("settings_menu_size", v) end        end,    })    settingsGroup:create_slider("settings_menu_transparency", {        title = "Transparency",        minimum = 0,        maximum = 95,        default = math.floor(T * 100 + 0.5),        rounding = true,        callback = function(v)            T = v / 100            if visible then Main.BackgroundTransparency = T end            for _, o in ipairs(themed) do                if o.Parent then o.BackgroundTransparency = T end            end            if ready then persist("settings_menu_transparency", v) end        end,    })    ready = true    local CONFIG_DIR = CONFIG_FOLDER .. "/configs"    local function writeMain()        pcall(function()            if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end            if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(saved)) end        end)    end    local function cleanName(text)        local name = string.gsub(tostring(text or ""), "[^%w _%-]", "")        name = string.gsub(name, "^%s+", "")        name = string.gsub(name, "%s+$", "")        return name    end    local function listConfigs()        local names, seen = {}, {}        local function add(n)            if n ~= "" and not seen[n] then                seen[n] = true                names[#names + 1] = n            end        end        pcall(function()            if listfiles and isfolder and isfolder(CONFIG_DIR) then                for _, path in ipairs(listfiles(CONFIG_DIR)) do                    local n = string.match(path, "([^/\\]+)%.json$")                    if n then add(n) end                end            end        end)        if type(saved.configNames) == "table" then            for _, n in ipairs(saved.configNames) do                local exists = true                if isfile then                    local ok, res = pcall(isfile, CONFIG_DIR .. "/" .. n .. ".json")                    exists = ok and res                end                if exists then add(n) end            end        end        table.sort(names)        return names    end    local function saveConfig(name)        local data = {}        for flag, obj in pairs(registry) do            if string.sub(flag, 1, 9) ~= "settings_" then data[flag] = obj:get() end        end        local ok = pcall(function()            if makefolder and isfolder then                if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end                if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end            end            writefile(CONFIG_DIR .. "/" .. name .. ".json", HttpService:JSONEncode(data))        end)        if not ok then return false end        if type(saved.configNames) ~= "table" then saved.configNames = {} end        local known = false        for _, n in ipairs(saved.configNames) do            if n == name then known = true end        end        if not known then            saved.configNames[#saved.configNames + 1] = name            writeMain()        end        return true    end    local function loadConfig(name)        local ok, data = pcall(function()            return HttpService:JSONDecode(readfile(CONFIG_DIR .. "/" .. name .. ".json"))        end)        if not ok or type(data) ~= "table" then return false end        for flag, value in pairs(data) do            local obj = registry[flag]            if obj and string.sub(flag, 1, 9) ~= "settings_" then                pcall(obj.set, obj, value)            end        end        return true    end    local configGroup = Settings:create_group("Config", "right")    local nameInput = configGroup:create_input("settings_cfg_name", { title = "Name", placeholder = "config name" })    local configDrop    configGroup:create_button({        title = "Save",        callback = function(btn)            local name = cleanName(nameInput:get())            if name == "" then btn:flash("Enter name") return end            if saveConfig(name) then                configDrop:set_options(listConfigs())                configDrop:set(name)                btn:flash("Saved")            else                btn:flash("Error")            end        end,    })    configDrop = configGroup:create_dropdown("settings_cfg_select", {        title = "Config",        options = listConfigs(),    })    configGroup:create_button({        title = "Load",        callback = function(btn)            local name = configDrop:get()            if not name then btn:flash("Select config") return end            btn:flash(loadConfig(name) and "Loaded" or "Not found")        end,    })    local refreshHotkeys    if IS_PC then        local hotkeyGroup = Settings:create_group("Hotkeys", "left")        local labelToFlag = {}        local funcDrop, funcKey        hotkeyGroup:create_keybind("settings_hk_menu", {            title = "Menu Key",            default = TOGGLE_KEY,            required = true,            callback = function(key)                if not key then return end                TOGGLE_KEY = key                saved.hotkeys.menu = key.Name                writeMain()            end,        })        local function currentFlag()            return funcDrop and labelToFlag[funcDrop:get()] or nil        end        local function syncKey()            if not funcKey then return end            local flag = currentFlag()            funcKey:set(flag and keyFromName(saved.hotkeys.binds[flag]) or nil)        end        funcDrop = hotkeyGroup:create_dropdown("settings_hk_func", {            title = "Function",            options = {},            callback = function() syncKey() end,        })        funcKey = hotkeyGroup:create_keybind("settings_hk_key", {            title = "Key",            callback = function(key)                local flag = currentFlag()                if not flag then return end                if key then                    for f, n in pairs(saved.hotkeys.binds) do                        if f ~= flag and n == key.Name then saved.hotkeys.binds[f] = nil end                    end                    saved.hotkeys.binds[flag] = key.Name                else                    saved.hotkeys.binds[flag] = nil                end                writeMain()            end,        })        refreshHotkeys = function()            local counts = {}            for _, e in ipairs(hotkeyEntries) do counts[e.title] = (counts[e.title] or 0) + 1 end            table.clear(labelToFlag)            local labels = {}            for _, e in ipairs(hotkeyEntries) do                local label = counts[e.title] > 1 and (e.title .. " (" .. e.group .. ")") or e.title                labels[#labels + 1] = label                labelToFlag[label] = e.flag            end            funcDrop:set_options(labels)            syncKey()        end        bind(UserInputService.InputBegan, function(input, processed)            if processed or listening then return end            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end            if input.KeyCode == TOGGLE_KEY then return end            for flag, name in pairs(saved.hotkeys.binds) do                if input.KeyCode.Name == name then                    local obj = registry[flag]                    if obj and obj.get then obj:set(not obj:get()) end                end            end        end)    end    local UI = {}    function UI:create_category()        return Category    end    function UI:finalize()        if refreshHotkeys then pcall(refreshHotkeys) end        gui.Enabled = true    end    function UI:on_shutdown(fn)        shutdownHooks[#shutdownHooks + 1] = fn    end    function UI:destroy()        for _, c in ipairs(conns) do c:Disconnect() end        gui:Destroy()    end    return UI
end)()

local Category = UI:create_category()
local HttpService = cloneref and cloneref(game:GetService("HttpService")) or game:GetService("HttpService")

local C = {
    Bg = Color3.fromRGB(15, 15, 17),
    Card = Color3.fromRGB(24, 24, 27),
    Accent = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(160, 160, 165),
    Off = Color3.fromRGB(55, 55, 58),
    Sel = Color3.fromRGB(70, 70, 78),
    Bad = Color3.fromRGB(255, 95, 86),
    Good = Color3.fromRGB(80, 220, 130),
}

local ROW = 22
local POOL = 30
local SHOW_MAX = 30000
local ROOT_DIR = "BB_Dex"
local IGNORE = { CoreGui = true, CorePackages = true, Chat = true }

local E = {
    decompile = decompile,
    saveinstance = saveinstance,
    writefile = writefile,
    makefolder = makefolder,
    isfolder = isfolder,
    isfile = isfile,
    readfile = readfile,
    setclipboard = setclipboard or toclipboard,
    bytecode = getscriptbytecode,
    nilinstances = getnilinstances or get_nil_instances,
}

local ICONS = {Accessory=1,Actor=2,AdGui=3,AdPortal=4,AirController=5,AlignOrientation=6,AlignPosition=7,AngularVelocity=8,Animation=9,AnimationConstraint=10,AnimationController=11,AnimationFromVideoCreatorService=12,Animator=13,ArcHandles=14,Atmosphere=15,Attachment=16,AudioAnalyzer=17,AudioChannelMixer=18,AudioChannelSplitter=19,AudioChorus=20,AudioCompressor=21,AudioDeviceInput=22,AudioDeviceOutput=23,AudioDistortion=24,AudioEcho=25,AudioEmitter=26,AudioEqualizer=27,AudioFader=28,AudioFilter=29,AudioFlanger=30,AudioGate=31,AudioLimiter=32,AudioListener=33,AudioPitchShifter=34,AudioPlayer=35,AudioRecorder=36,AudioReverb=37,AudioTextToSpeech=38,AuroraScript=39,AvatarEditorService=40,AvatarSettings=41,Backpack=42,BallSocketConstraint=43,BasePlate=44,Beam=45,BillboardGui=46,BindableEvent=47,BindableFunction=48,BlockMesh=49,BloomEffect=50,BlurEffect=51,BodyAngularVelocity=52,BodyColors=53,BodyForce=54,BodyGyro=55,BodyPosition=56,BodyThrust=57,BodyVelocity=58,Bone=59,BoolValue=60,BoxHandleAdornment=61,Breakpoint=62,BrickColorValue=63,BubbleChatConfiguration=64,Buggaroo=65,Camera=66,CanvasGroup=67,CFrameValue=68,ChannelTabsConfiguration=69,CharacterControllerManager=70,CharacterMesh=71,Chat=72,ChatInputBarConfiguration=73,ChatWindowConfiguration=74,ChorusSoundEffect=75,Class=76,Cleanup=77,ClickDetector=78,ClientReplicator=79,ClimbController=80,Clouds=81,Color=82,ColorCorrectionEffect=83,CompressorSoundEffect=84,ConeHandleAdornment=85,Configuration=86,Constant=87,Constructor=88,Controller=89,CoreGui=90,CornerWedgePart=91,CylinderHandleAdornment=92,CylindricalConstraint=93,Decal=94,DepthOfFieldEffect=95,Dialog=96,DialogChoice=97,DistortionSoundEffect=98,DragDetector=99,EchoSoundEffect=100,EditableImage=101,EditableMesh=102,Enum=103,EnumMember=104,EqualizerSoundEffect=105,Event=106,Explosion=107,FaceControls=108,Field=109,File=110,Fire=111,FlangeSoundEffect=112,Folder=113,ForceField=114,Frame=115,Function=116,GameSettings=117,GroundController=118,Handles=119,HapticEffect=120,HapticService=121,HeightmapImporterService=122,Highlight=123,HingeConstraint=124,Humanoid=125,HumanoidDescription=126,IKControl=127,ImageButton=128,ImageHandleAdornment=129,ImageLabel=130,InputAction=131,InputBinding=132,InputContext=133,Interface=134,IntersectOperation=135,Keyword=136,Lighting=137,LinearVelocity=138,LineForce=139,LineHandleAdornment=140,LocalFile=141,LocalizationService=142,LocalizationTable=143,LocalScript=144,MaterialService=145,MaterialVariant=146,MemoryStoreService=147,MeshPart=148,Meshparts=149,MessagingService=150,Method=151,Model=152,Modelgroups=153,Module=154,ModuleScript=155,Motor6D=156,NegateOperation=157,NetworkClient=158,NoCollisionConstraint=159,Operator=160,PackageLink=161,Pants=162,Part=163,ParticleEmitter=164,Path2D=165,PathfindingLink=166,PathfindingModifier=167,PathfindingService=168,PitchShiftSoundEffect=169,Place=170,Placeholder=171,Plane=172,PlaneConstraint=173,Player=174,Players=175,PluginGuiService=176,PointLight=177,PrismaticConstraint=178,Property=179,ProximityPrompt=180,PublishService=181,Reference=182,RemoteEvent=183,RemoteFunction=184,RenderingTest=185,ReplicatedFirst=186,ReplicatedScriptService=187,ReplicatedStorage=188,ReverbSoundEffect=189,RigidConstraint=190,RobloxPluginGuiService=191,RocketPropulsion=192,RodConstraint=193,RopeConstraint=194,Rotate=195,ScreenGui=196,Script=197,ScrollingFrame=198,Seat=199,Selected_Workspace=200,SelectionBox=201,SelectionSphere=202,ServerScriptService=203,ServerStorage=204,Service=205,Shirt=206,ShirtGraphic=207,SkinnedMeshPart=208,Sky=209,Smoke=210,Snap=211,Snippet=212,SocialService=213,Sound=214,SoundEffect=215,SoundGroup=216,SoundService=217,Sparkles=218,SpawnLocation=219,SpecialMesh=220,SphereHandleAdornment=221,SpotLight=222,SpringConstraint=223,StandalonePluginScripts=224,StarterCharacterScripts=225,StarterGui=226,StarterPack=227,StarterPlayer=228,StarterPlayerScripts=229,Struct=230,StyleDerive=231,StyleLink=232,StyleRule=233,StyleSheet=234,SunRaysEffect=235,SurfaceAppearance=236,SurfaceGui=237,SurfaceLight=238,SurfaceSelection=239,SwimController=240,TaskScheduler=241,Team=242,Teams=243,Terrain=244,TerrainDetail=245,TestService=246,TextBox=247,TextBoxService=248,TextButton=249,TextChannel=250,TextChatCommand=251,TextChatService=252,TextLabel=253,TextString=254,Texture=255,Tool=256,Torque=257,TorsionSpringConstraint=258,Trail=259,TremoloSoundEffect=260,TrussPart=261,TypeParameter=262,UGCValidationService=263,UIAspectRatioConstraint=264,UICorner=265,UIDragDetector=266,UIFlexItem=267,UIGradient=268,UIGridLayout=269,UIListLayout=270,UIPadding=271,UIPageLayout=272,UIScale=273,UISizeConstraint=274,UIStroke=275,UITableLayout=276,UITextSizeConstraint=277,UnionOperation=278,Unit=279,UniversalConstraint=280,UnreliableRemoteEvent=281,UpdateAvailable=282,UserService=283,Value=284,Variable=285,VectorForce=286,VehicleSeat=287,VideoDisplay=288,VideoFrame=289,VideoPlayer=290,ViewportFrame=291,VirtualUser=292,VoiceChannel=293,Voicechat=294,VoiceChatService=295,VRService=296,WedgePart=297,Weld=298,WeldConstraint=299,Wire=300,WireframeHandleAdornment=301,Workspace=302,WorldModel=303,WrapDeformer=304,WrapLayer=305,WrapTarget=306,Color3Value=284,IntValue=284,NumberValue=284,ObjectValue=284,RayValue=284,StringValue=284,Vector3Value=284}
local ICON_ID = "rbxassetid://135148380892747"
local ICON_SIZE, ICON_COLS = 32, 18

local function iconIndex(cn)
    local i = ICONS[cn]
    if not i then i = cn:find("Service") and ICONS.Service or ICONS.Placeholder end
    return (i or 1) - 1
end

local cfg = { decompile = true, nilinst = false, chars = true, timeout = 10, threads = 3 }

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function round(r, p)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = p
end

local function outline(p, tr)
    local s = Instance.new("UIStroke")
    s.Color = C.Accent
    s.Transparency = tr or 0.88
    s.Thickness = 1
    s.Parent = p
end

local function label(props, parent)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Enum.Font.GothamMedium
    props.TextColor3 = props.TextColor3 or C.Accent
    props.TextSize = props.TextSize or 11
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return mk("TextLabel", props, parent)
end

local function button(props, parent)
    props.AutoButtonColor = false
    props.BorderSizePixel = 0
    props.BackgroundColor3 = props.BackgroundColor3 or C.Card
    props.Font = props.Font or Enum.Font.GothamBold
    props.TextColor3 = props.TextColor3 or C.Accent
    props.TextSize = props.TextSize or 11
    local b = mk("TextButton", props, parent)
    round(6, b)
    outline(b, 0.88)
    return b
end

local function box(props, parent)
    props.BackgroundColor3 = C.Bg
    props.BorderSizePixel = 0
    props.TextColor3 = C.Accent
    props.PlaceholderColor3 = C.Muted
    props.Font = Enum.Font.GothamMedium
    props.TextSize = props.TextSize or 11
    props.TextXAlignment = Enum.TextXAlignment.Left
    props.ClearTextOnFocus = false
    local b = mk("TextBox", props, parent)
    round(6, b)
    outline(b, 0.85)
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 6)
    pad.PaddingRight = UDim.new(0, 6)
    pad.Parent = b
    return b
end

local function scroller(props, parent)
    props.BackgroundColor3 = C.Card
    props.BackgroundTransparency = 0.4
    props.BorderSizePixel = 0
    props.ScrollBarThickness = props.ScrollBarThickness or 3
    props.ScrollBarImageColor3 = C.Accent
    props.ScrollBarImageTransparency = 0.5
    local s = mk("ScrollingFrame", props, parent)
    round(6, s)
    return s
end

local function bar(parent, pos, size, defs)
    local f = mk("Frame", { BackgroundTransparency = 1, Position = pos, Size = size }, parent)
    local n, gap = #defs, 4
    for i, d in ipairs(defs) do
        local b = button({
            Text = d[1],
            Size = UDim2.new(1 / n, -gap * (n - 1) / n, 1, 0),
            Position = UDim2.new((i - 1) / n, (i - 1) * gap / n, 0, 0),
        }, f)
        b.MouseButton1Click:Connect(function() task.spawn(d[2], b) end)
    end
    return f
end

local function isInst(o) return typeof(o) == "Instance" end

local NIL = { Name = "Nil Instances", ClassName = "nil" }
function NIL:GetChildren()
    if not E.nilinstances then return {} end
    local ok, r = pcall(E.nilinstances)
    return ok and type(r) == "table" and r or {}
end

local function getPath(o)
    if not isInst(o) then return "" end
    local chain, cur = {}, o
    while cur and cur ~= game do
        chain[#chain + 1] = cur
        cur = cur.Parent
    end
    if cur ~= game then return "-- nil: " .. o.Name end
    local s = "game"
    for i = #chain, 1, -1 do
        local n = chain[i].Name
        if i == #chain then
            s = s .. ":GetService(\"" .. chain[i].ClassName .. "\")"
        elseif n:match("^[%a_][%w_]*$") then
            s = s .. "." .. n
        else
            s = s .. "[\"" .. n:gsub("[\\\"]", "\\%0") .. "\"]"
        end
    end
    return s
end

local function safe(s)
    s = tostring(s):gsub("[%c\\/:*?\"<>|]", "_"):gsub("^%s+", ""):gsub("[%s%.]+$", "")
    if #s > 80 then s = s:sub(1, 80) end
    if s == "" then s = "_" end
    return s
end

local made = {}
local function ensureDir(path)
    if not (E.makefolder and E.isfolder) then return false end
    local acc
    for seg in path:gmatch("[^/]+") do
        acc = acc and (acc .. "/" .. seg) or seg
        if not made[acc] then
            local ok, ex = pcall(E.isfolder, acc)
            if not (ok and ex) then pcall(E.makefolder, acc) end
            made[acc] = true
        end
    end
    return true
end

local function parentDir(p) return p:match("^(.+)/[^/]+$") end

local function write(path, data)
    if not E.writefile then return false end
    local d = parentDir(path)
    if d then ensureDir(d) end
    return (pcall(E.writefile, path, data))
end

local pd
local function placeDir()
    if pd then return pd end
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
    end)
    pd = safe(ok and info or "Place") .. "_" .. tostring(game.PlaceId)
    return pd
end

local function viable(o)
    if not isInst(o) then return false end
    if o:IsA("ModuleScript") then return true end
    local ok, rc = pcall(function() return o.RunContext end)
    if o:IsA("LocalScript") then
        return not ok or rc == Enum.RunContext.Client or rc == Enum.RunContext.Legacy
    end
    if o:IsA("Script") then return ok and rc == Enum.RunContext.Client end
    return false
end

local function decomp(o, timeout)
    if not E.decompile then return nil, "no decompile" end
    local done, ok, res = false, nil, nil
    task.spawn(function()
        ok, res = pcall(E.decompile, o)
        done = true
    end)
    local t = os.clock()
    while not done and os.clock() - t < (timeout or 10) do task.wait() end
    if not done then return nil, "timeout" end
    if not ok then return nil, tostring(res) end
    if type(res) ~= "string" then return nil, "empty" end
    return res
end

local function copy(t)
    local n = {}
    for k, v in pairs(t) do n[k] = v end
    return n
end

local ssi
local function runSave(obj, path)
    local d = parentDir(path)
    if d then ensureDir(d) end
    local flat = path:match("[^/]+$") or path
    local opts = {
        Decompile = cfg.decompile,
        DecompileTimeout = cfg.timeout,
        DecompileIgnore = { "Chat", "CoreGui", "CorePackages" },
        NilInstances = cfg.nilinst,
        RemovePlayerCharacters = obj == game and cfg.chars or false,
        SavePlayers = false,
        MaxThreads = cfg.threads,
        ShowStatus = true,
        IgnoreDefaultProps = true,
        IsolateStarterPlayer = true,
    }
    local lastErr
    if E.saveinstance then
        local attempts = {
            function() return E.saveinstance(obj, path, opts) end,
            function()
                local o2 = copy(opts)
                o2.FileName = path
                o2.Object = obj
                return E.saveinstance(o2)
            end,
            function() return E.saveinstance(obj, flat, opts) end,
        }
        for _, f in ipairs(attempts) do
            local ok, err = pcall(f)
            if ok then return true end
            lastErr = err
        end
    end
    local ok, err = pcall(function()
        if not ssi then
            ssi = loadstring(game:HttpGet("https://raw.githubusercontent.com/luau/SynSaveInstance/main/saveinstance.luau", true), "saveinstance")()
        end
        local o3 = copy(opts)
        o3.FilePath = path
        o3.Object = obj
        return ssi(o3)
    end)
    if ok then return true end
    return false, err or lastErr
end

local selected
local listeners = {}
local infoLabel
local toastToken = 0

local function baseInfo()
    if not selected then return "nothing selected" end
    if isInst(selected) then return getPath(selected) end
    return tostring(selected.Name)
end

local function toast(t, col)
    if not infoLabel then return end
    toastToken = toastToken + 1
    local my = toastToken
    infoLabel.Text = t
    infoLabel.TextColor3 = col or C.Accent
    task.delay(3, function()
        if my == toastToken then
            infoLabel.Text = baseInfo()
            infoLabel.TextColor3 = C.Muted
        end
    end)
end

local function setSelected(o)
    selected = o
    toastToken = toastToken + 1
    if infoLabel then
        infoLabel.Text = baseInfo()
        infoLabel.TextColor3 = C.Muted
    end
    for _, f in ipairs(listeners) do task.spawn(f, o) end
end

local function lazy(page, fn)
    local dirty = true
    local function try()
        if page.Visible and dirty then
            dirty = false
            fn()
        end
    end
    page:GetPropertyChangedSignal("Visible"):Connect(try)
    listeners[#listeners + 1] = function()
        dirty = true
        try()
    end
    return function()
        dirty = true
        try()
    end
end

local ExplorerTab = Category:create_tab("Explorer")
local PropsTab = Category:create_tab("Properties")
local ScriptTab = Category:create_tab("Script")
local SpyTab = Category:create_tab("Remote Spy")
local SaveTab = Category:create_tab("Save")

local exPage = ExplorerTab:create_canvas()
local expanded = { [game] = true }
local roots = { game }
if E.nilinstances then roots[#roots + 1] = NIL end
local flat = {}
local results = {}
local viewMode = "tree"
local kidCache = setmetatable({}, { __mode = "k" })
local pool = {}

local search = box({
    Position = UDim2.fromOffset(4, 4),
    Size = UDim2.new(1, -8, 0, 22),
    PlaceholderText = "Search name or class",
    Text = "",
}, exPage)

local list = scroller({
    Position = UDim2.fromOffset(4, 30),
    Size = UDim2.new(1, -8, 1, -76),
    CanvasSize = UDim2.new(),
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, exPage)

infoLabel = label({
    Position = UDim2.new(0, 6, 1, -42),
    Size = UDim2.new(1, -12, 0, 14),
    TextSize = 10,
    TextColor3 = C.Muted,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = baseInfo(),
}, exPage)

local function hasKids(o)
    local c = kidCache[o]
    if c == nil then
        if o == NIL then
            c = true
        else
            local ok, r = pcall(function() return o:FindFirstChildWhichIsA("Instance") ~= nil end)
            c = ok and r or false
        end
        kidCache[o] = c
    end
    return c
end

local function flatten()
    table.clear(flat)
    if viewMode == "search" then
        for i, o in ipairs(results) do flat[i] = { o = o, d = 0 } end
        return
    end
    local function walk(o, d)
        flat[#flat + 1] = { o = o, d = d }
        if expanded[o] then
            local ok, kids = pcall(o.GetChildren, o)
            if ok then
                for _, k in ipairs(kids) do walk(k, d + 1) end
            end
        end
    end
    for _, r in ipairs(roots) do walk(r, 0) end
end

local function render()
    local first = math.floor(list.CanvasPosition.Y / ROW) + 1
    for i, r in ipairs(pool) do
        local idx = first + i - 1
        local e = flat[idx]
        if e then
            local o = e.o
            r.idx = idx
            r.f.Visible = true
            r.f.Position = UDim2.fromOffset(0, (idx - 1) * ROW)
            r.arrow.Position = UDim2.fromOffset(e.d * 10, 0)
            r.name.Position = UDim2.fromOffset(e.d * 10 + 22, 0)
            r.name.Size = UDim2.new(1, -(e.d * 10 + 22), 1, 0)
            r.nl.Text = o == game and "game" or o.Name
            r.cl.Text = o.ClassName
            local ix = iconIndex(o.ClassName)
            r.icon.ImageRectOffset = Vector2.new(ICON_SIZE * (ix % ICON_COLS), ICON_SIZE * math.floor(ix / ICON_COLS))
            local has = viewMode == "tree" and hasKids(o)
            r.arrow.Text = has and (expanded[o] and "v" or ">") or ""
            r.f.BackgroundTransparency = o == selected and 0.3 or 1
        else
            r.idx = nil
            r.f.Visible = false
        end
    end
end

local function refresh()
    flatten()
    list.CanvasSize = UDim2.fromOffset(0, #flat * ROW)
    render()
end

for i = 1, POOL do
    local r = {}
    r.f = mk("Frame", {
        Size = UDim2.new(1, -4, 0, ROW),
        BackgroundColor3 = C.Sel,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
    }, list)
    round(4, r.f)
    r.arrow = mk("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(22, ROW),
        Text = "",
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = C.Muted,
        AutoButtonColor = false,
    }, r.f)
    r.name = mk("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Position = UDim2.fromOffset(22, 0),
        Size = UDim2.new(1, -22, 1, 0),
    }, r.f)
    r.icon = mk("ImageLabel", {
        BackgroundTransparency = 1,
        Image = ICON_ID,
        ImageRectSize = Vector2.new(ICON_SIZE, ICON_SIZE),
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(0, 0, 0.5, -8),
    }, r.name)
    r.nl = label({
        Position = UDim2.fromOffset(20, 0),
        Size = UDim2.new(0.62, -20, 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, r.name)
    r.cl = label({
        Position = UDim2.new(0.62, 4, 0, 0),
        Size = UDim2.new(0.38, -8, 1, 0),
        TextColor3 = C.Muted,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, r.name)
    r.arrow.MouseButton1Click:Connect(function()
        local e = flat[r.idx or 0]
        if not e or viewMode ~= "tree" then return end
        expanded[e.o] = not expanded[e.o] or nil
        refresh()
    end)
    r.name.MouseButton1Click:Connect(function()
        local e = flat[r.idx or 0]
        if not e then return end
        if selected == e.o and viewMode == "tree" and hasKids(e.o) then
            expanded[e.o] = not expanded[e.o] or nil
            refresh()
            return
        end
        setSelected(e.o)
        render()
    end)
    pool[i] = r
end

list:GetPropertyChangedSignal("CanvasPosition"):Connect(render)

local searchToken = 0
local function runSearch(q)
    searchToken = searchToken + 1
    local my = searchToken
    if q == "" then
        viewMode = "tree"
        refresh()
        return
    end
    viewMode = "search"
    q = q:lower()
    results = {}
    refresh()
    toast("Searching...")
    task.spawn(function()
        local sources = { game:GetDescendants() }
        if E.nilinstances then
            local all = {}
            for _, n in ipairs(NIL:GetChildren()) do
                all[#all + 1] = n
                local ok, d = pcall(n.GetDescendants, n)
                if ok then for _, x in ipairs(d) do all[#all + 1] = x end end
            end
            sources[2] = all
        end
        local n = 0
        for _, src in ipairs(sources) do
            for i = 1, #src do
                if my ~= searchToken then return end
                local o = src[i]
                local ok, hit = pcall(function()
                    return o.Name:lower():find(q, 1, true) or o.ClassName:lower():find(q, 1, true)
                end)
                if ok and hit then
                    results[#results + 1] = o
                    if #results >= 400 then break end
                end
                n = n + 1
                if n % 3000 == 0 then task.wait() end
            end
        end
        if my ~= searchToken then return end
        refresh()
        toast(#results .. " found" .. (#results >= 400 and "+" or ""), C.Good)
    end)
end

local debounce = 0
search:GetPropertyChangedSignal("Text"):Connect(function()
    debounce = debounce + 1
    local my = debounce
    task.delay(0.5, function()
        if my == debounce then runSearch(search.Text) end
    end)
end)

local function saveScriptFile(o)
    if not viable(o) then toast("Not decompilable", C.Bad) return end
    toast("Decompiling...")
    local src, err = decomp(o, cfg.timeout)
    if not src then toast("Failed: " .. tostring(err), C.Bad) return end
    local path = ROOT_DIR .. "/" .. placeDir() .. "/Scripts/" .. safe(o.Name) .. ".lua"
    if write(path, src) then toast("Saved " .. path, C.Good) else toast("writefile failed", C.Bad) end
end

local function saveSelected()
    local o = selected
    if not isInst(o) then toast("Select an instance", C.Bad) return end
    if o:IsA("LuaSourceContainer") then saveScriptFile(o) return end
    toast("Saving...")
    local path = ROOT_DIR .. "/" .. placeDir() .. "/" .. safe(o.Name) .. "_" .. os.time()
    local ok, err = runSave(o, path)
    if ok then toast("Saved " .. path, C.Good) else toast("Failed: " .. tostring(err), C.Bad) end
end

bar(exPage, UDim2.new(0, 4, 1, -26), UDim2.new(1, -8, 0, 22), {
    { "Refresh", function()
        table.clear(kidCache)
        if viewMode == "search" then runSearch(search.Text) else refresh() end
    end },
    { "Path", function()
        if not isInst(selected) then return end
        if E.setclipboard then
            E.setclipboard(getPath(selected))
            toast("Path copied", C.Good)
        else
            toast("No setclipboard", C.Bad)
        end
    end },
    { "Props", function() PropsTab:select() end },
    { "Script", function()
        if viable(selected) then ScriptTab:select() else toast("Not a decompilable script", C.Bad) end
    end },
    { "Save", saveSelected },
})

refresh()

local pPage = PropsTab:create_canvas()
local pHead = label({
    Position = UDim2.fromOffset(6, 4),
    Size = UDim2.new(1, -12, 0, 16),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "Select an instance",
}, pPage)
local pFilter = box({
    Position = UDim2.fromOffset(4, 24),
    Size = UDim2.new(1, -8, 0, 22),
    PlaceholderText = "Filter",
    Text = "",
}, pPage)
local pList = scroller({
    Position = UDim2.fromOffset(4, 50),
    Size = UDim2.new(1, -8, 1, -54),
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
}, pPage)
mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, pList)

local API, apiLoading
local function loadAPI()
    if API then return API end
    if apiLoading then
        while apiLoading do task.wait(0.2) end
        return API
    end
    apiLoading = true
    local ok, res = pcall(function()
        local raw
        local path = ROOT_DIR .. "/api.json"
        if E.isfile and E.readfile then
            local okf, ex = pcall(E.isfile, path)
            if okf and ex then raw = E.readfile(path) end
        end
        if not raw or raw == "" then
            raw = game:HttpGet("https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json")
            write(path, raw)
        end
        local data = HttpService:JSONDecode(raw)
        raw = nil
        local out = {}
        for _, c in ipairs(data.Classes) do
            local props = {}
            for _, m in ipairs(c.Members) do
                if m.MemberType == "Property" then
                    local sec = m.Security
                    local rs = type(sec) == "table" and sec.Read or sec
                    local ws = type(sec) == "table" and sec.Write or sec
                    local bad, ro = rs ~= "None", ws ~= "None"
                    if m.Tags then
                        for _, t in ipairs(m.Tags) do
                            if t == "NotScriptable" or t == "Deprecated" or t == "Hidden" then
                                bad = true
                            elseif t == "ReadOnly" then
                                ro = true
                            end
                        end
                    end
                    if not bad then props[#props + 1] = { n = m.Name, ro = ro } end
                end
            end
            out[c.Name] = { s = c.Superclass, p = props }
        end
        return out
    end)
    apiLoading = false
    if ok then API = res else warn("Dex API:", res) end
    return API
end

local function propList(o)
    local api = loadAPI()
    local out, seen = {}, {}
    if api then
        local cls = o.ClassName
        while cls and api[cls] do
            for _, p in ipairs(api[cls].p) do
                if not seen[p.n] then
                    seen[p.n] = true
                    out[#out + 1] = p
                end
            end
            cls = api[cls].s
        end
    end
    table.sort(out, function(a, b) return a.n < b.n end)
    return out
end

local function fmt(v)
    local t = typeof(v)
    if t == "string" then return v end
    if t == "Instance" then return v:GetFullName() end
    if t == "EnumItem" then return v.Name end
    if t == "Color3" then
        return string.format("%d, %d, %d", math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5))
    end
    return tostring(v)
end

local editable = {
    string = true, number = true, boolean = true, EnumItem = true, Color3 = true,
    Vector3 = true, Vector2 = true, UDim2 = true, UDim = true, CFrame = true,
}

local function nums(s)
    local t = {}
    for n in s:gmatch("%-?%d*%.?%d+") do t[#t + 1] = tonumber(n) end
    return t
end

local function parse(cur, s)
    local t = typeof(cur)
    if t == "string" then return true, s end
    if t == "number" then
        local n = tonumber(s)
        return n ~= nil, n
    end
    if t == "boolean" then
        local l = s:lower()
        if l == "true" or l == "1" then return true, true end
        if l == "false" or l == "0" then return true, false end
        return false
    end
    if t == "EnumItem" then
        local ok, v = pcall(function() return Enum[tostring(cur.EnumType)]:FromName(s) end)
        return ok and v ~= nil, v
    end
    local n = nums(s)
    if t == "Color3" and #n >= 3 then return true, Color3.fromRGB(n[1], n[2], n[3]) end
    if t == "Vector3" and #n >= 3 then return true, Vector3.new(n[1], n[2], n[3]) end
    if t == "Vector2" and #n >= 2 then return true, Vector2.new(n[1], n[2]) end
    if t == "UDim2" and #n >= 4 then return true, UDim2.new(n[1], n[2], n[3], n[4]) end
    if t == "UDim" and #n >= 2 then return true, UDim.new(n[1], n[2]) end
    if t == "CFrame" and #n >= 12 then return true, CFrame.new(table.unpack(n, 1, 12)) end
    return false
end

local pToken = 0
local function buildProps()
    for _, c in ipairs(pList:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    pToken = pToken + 1
    local my = pToken
    local o = selected
    if not isInst(o) then
        pHead.Text = "Select an instance"
        return
    end
    pHead.Text = o.Name .. "  [" .. o.ClassName .. "]" .. (API and "" or "  loading API...")
    local props = propList(o)
    if my ~= pToken then return end
    pHead.Text = o.Name .. "  [" .. o.ClassName .. "]"
    local f = pFilter.Text:lower()
    local order = 0

    local function addRow(name, get, set, ro)
        if f ~= "" and not name:lower():find(f, 1, true) then return end
        local ok, v = pcall(get)
        if not ok then return end
        local can = not ro and editable[typeof(v)] == true
        order = order + 1
        local row = mk("Frame", {
            Size = UDim2.new(1, -6, 0, 22),
            BackgroundTransparency = 1,
            LayoutOrder = order,
        }, pList)
        label({
            Position = UDim2.fromOffset(4, 0),
            Size = UDim2.new(0.42, -4, 1, 0),
            Text = name,
            TextSize = 10,
            TextColor3 = can and C.Accent or C.Muted,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local tb = mk("TextBox", {
            Position = UDim2.new(0.42, 2, 0, 1),
            Size = UDim2.new(0.58, -2, 1, -2),
            BackgroundColor3 = C.Bg,
            BorderSizePixel = 0,
            TextColor3 = can and C.Accent or C.Muted,
            Font = Enum.Font.GothamMedium,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            TextEditable = can,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = fmt(v),
        }, row)
        round(4, tb)
        tb.FocusLost:Connect(function()
            if not can then return end
            local okc, cur = pcall(get)
            if okc then
                local okp, nv = parse(cur, tb.Text)
                if okp then pcall(set, nv) end
            end
            local okn, now = pcall(get)
            tb.Text = okn and fmt(now) or tb.Text
        end)
    end

    for _, p in ipairs(props) do
        local name = p.n
        addRow(name, function() return o[name] end, function(x) o[name] = x end, p.ro)
    end
    local okA, attrs = pcall(o.GetAttributes, o)
    if okA then
        local keys = {}
        for k in pairs(attrs) do keys[#keys + 1] = k end
        table.sort(keys)
        for _, k in ipairs(keys) do
            addRow("@" .. k, function() return o:GetAttribute(k) end, function(x) o:SetAttribute(k, x) end, false)
        end
    end
end

local refreshProps = lazy(pPage, function() task.spawn(buildProps) end)

local fDebounce = 0
pFilter:GetPropertyChangedSignal("Text"):Connect(function()
    fDebounce = fDebounce + 1
    local my = fDebounce
    task.delay(0.4, function()
        if my == fDebounce and pPage.Visible then task.spawn(buildProps) end
    end)
end)

local sPage = ScriptTab:create_canvas()
local sHead = label({
    Position = UDim2.fromOffset(6, 4),
    Size = UDim2.new(1, -12, 0, 16),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "Select a script in Explorer",
}, sPage)
local sScroll = scroller({
    Position = UDim2.fromOffset(4, 52),
    Size = UDim2.new(1, -8, 1, -56),
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.XY,
    ScrollingDirection = Enum.ScrollingDirection.XY,
    ScrollBarThickness = 4,
}, sPage)
local sBox = mk("TextBox", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(4, 4),
    Size = UDim2.fromOffset(0, 0),
    AutomaticSize = Enum.AutomaticSize.XY,
    TextEditable = false,
    MultiLine = true,
    TextWrapped = false,
    ClearTextOnFocus = false,
    Font = Enum.Font.Code,
    TextSize = 11,
    TextColor3 = C.Accent,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Text = "",
}, sScroll)

local curSrc, curObj
local sToken = 0
local function loadScript()
    sToken = sToken + 1
    local my = sToken
    local o = selected
    curSrc, curObj = nil, nil
    if not isInst(o) or not o:IsA("LuaSourceContainer") then
        sHead.Text = "Select a script in Explorer"
        sBox.Text = ""
        return
    end
    sHead.Text = o.Name .. "  [" .. o.ClassName .. "]"
    if not viable(o) then
        sBox.Text = "-- server script: cannot be decompiled"
        return
    end
    sBox.Text = "-- decompiling..."
    local src, err = decomp(o, cfg.timeout)
    if my ~= sToken then return end
    if not src then
        sBox.Text = "-- failed: " .. tostring(err)
        return
    end
    curSrc, curObj = src, o
    if #src > SHOW_MAX then
        sBox.Text = src:sub(1, SHOW_MAX) .. "\n-- truncated, use Save for the full source"
    else
        sBox.Text = src
    end
end

local refreshScript = lazy(sPage, function() task.spawn(loadScript) end)

bar(sPage, UDim2.fromOffset(4, 24), UDim2.new(1, -8, 0, 22), {
    { "Decompile", function() task.spawn(loadScript) end },
    { "Copy", function()
        if not curSrc then return end
        if E.setclipboard then E.setclipboard(curSrc) sHead.Text = "Copied" end
    end },
    { "Save", function()
        if not curSrc or not curObj then return end
        local path = ROOT_DIR .. "/" .. placeDir() .. "/Scripts/" .. safe(curObj.Name) .. ".lua"
        sHead.Text = write(path, curSrc) and ("Saved " .. path) or "writefile failed"
    end },
    { "Bytecode", function()
        local o = curObj or selected
        if not isInst(o) or not E.bytecode then sHead.Text = "No getscriptbytecode" return end
        local ok, bc = pcall(E.bytecode, o)
        if not ok or type(bc) ~= "string" then sHead.Text = "Bytecode failed" return end
        local path = ROOT_DIR .. "/" .. placeDir() .. "/Scripts/" .. safe(o.Name) .. ".luac"
        sHead.Text = write(path, bc) and ("Saved " .. path) or "writefile failed"
    end },
})

-- =====================================================================
-- Remote Spy (SimpleSpy port) -- tab "Remote Spy"
-- =====================================================================
local function initRemoteSpy()
    local cr = cloneref or function(x) return x end
    local Players = cr(game:GetService("Players"))
    local RunService = cr(game:GetService("RunService"))
    local IsA = game.IsA
    local running = coroutine.running

    local MAX_LOGS = 150
    local CODE_MAX = 8000
    local SROW = 24
    local ARG_LIMIT = 300
    local DEPTH_LIMIT = 6
    local STR_LIMIT = 2000

    local TEXT_COL = Color3.fromRGB(212, 214, 220)
    local SYN = {
        keyword = "#ff6e9f",
        lit = "#ffb870",
        number = "#ffb870",
        str = "#98e6a8",
        comment = "#6b7280",
        func = "#82b4ff",
        builtin = "#c39bff",
        prop = "#9fd6ff",
        op = "#8f95a3",
    }

    local spy = {
        on = false,
        caller = false,
        spam = false,
        logs = {},
        queue = {},
        black = {},
        block = {},
        hist = {},
        sel = nil,
        nextId = 0,
        hooked = false,
    }
    local bypass = setmetatable({}, { __mode = "k" })

    ---------------------------------------------------------------------
    -- Lua syntax highlighter (RichText)
    ---------------------------------------------------------------------
    local KW, BI, LIT = {}, {}, {}
    for w in ("and break continue do else elseif end for function if in local not or repeat return then until while"):gmatch("%S+") do KW[w] = true end
    for w in ("true false nil"):gmatch("%S+") do LIT[w] = true end
    for w in ([[game workspace script print warn error pcall xpcall select unpack require tostring tonumber type typeof
        pairs ipairs next table string math task Instance Vector3 Vector2 CFrame Color3 UDim2 UDim Enum Random os
        coroutine getgenv setmetatable getmetatable rawget rawset rawequal assert wait spawn delay tick getNil]]):gmatch("%S+") do
        BI[w] = true
    end

    local EMAP = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
    local function rt(s)
        return (s:gsub("[&<>\"']", EMAP))
    end

    local function highlight(src)
        local out, n = {}, 0
        local i, len = 1, #src
        local last = "x"

        local function emit(txt, col)
            n = n + 1
            if col then
                out[n] = '<font color="' .. col .. '">' .. rt(txt) .. "</font>"
            else
                out[n] = rt(txt)
            end
        end

        while i <= len do
            local c = src:sub(i, i)
            local e, col, nl = i, nil, "x"

            if c == "-" and src:sub(i + 1, i + 1) == "-" then
                local eq = src:match("^%-%-%[(=*)%[", i)
                if eq then
                    local _, ce = src:find("]" .. eq .. "]", i, true)
                    e = ce or len
                else
                    e = (src:find("\n", i, true) or (len + 1)) - 1
                end
                col = SYN.comment
            elseif c == '"' or c == "'" then
                local j = i + 1
                while j <= len do
                    local d = src:sub(j, j)
                    if d == "\\" then
                        j = j + 2
                    elseif d == c or d == "\n" then
                        break
                    else
                        j = j + 1
                    end
                end
                if src:sub(j, j) == c then e = j else e = j - 1 end
                if e > len then e = len end
                if e < i then e = i end
                col = SYN.str
            elseif c == "[" and src:match("^%[=*%[", i) then
                local eq = src:match("^%[(=*)%[", i)
                local _, ce = src:find("]" .. eq .. "]", i + 1, true)
                e = ce or len
                col = SYN.str
            elseif c == "." then
                if src:sub(i + 1, i + 1) == "." then
                    local dd = src:match("^%.%.%.?", i)
                    e = i + #dd - 1
                    col = SYN.op
                elseif src:sub(i + 1, i + 1):match("%d") then
                    local num = src:match("^%.%d+", i)
                    e = i + #num - 1
                    col = SYN.number
                else
                    nl = "."
                end
            elseif c:match("%d") then
                local num = src:match("^0[xX]%x+", i)
                    or src:match("^%d+%.?%d*[eE][%+%-]?%d+", i)
                    or src:match("^%d+%.?%d*", i)
                e = i + #num - 1
                col = SYN.number
            elseif c:match("[%a_]") then
                local id = src:match("^[%a_][%w_]*", i)
                e = i + #id - 1
                local nxt = src:match("^%s*([%(\"'{])", e + 1)
                if last == "." or last == ":" then
                    col = nxt and SYN.func or SYN.prop
                elseif LIT[id] then
                    col = SYN.lit
                elseif KW[id] then
                    col = SYN.keyword
                elseif BI[id] then
                    col = SYN.builtin
                elseif nxt then
                    col = SYN.func
                end
            elseif c:match("[%+%-%*/%%%^#=~<>]") then
                local op = src:match("^[%+%-%*/%%%^#=~<>]+", i)
                e = i + #op - 1
                col = SYN.op
            elseif c == ":" then
                nl = ":"
            elseif c:match("%s") then
                local ws = src:match("^%s+", i)
                e = i + #ws - 1
                nl = last
            elseif c:byte() >= 128 then
                local hb = src:match("^[\128-\255]+", i)
                e = i + #hb - 1
            end

            emit(src:sub(i, e), col)
            last = nl
            i = e + 1
        end
        return table.concat(out)
    end

    ---------------------------------------------------------------------
    -- Value -> Lua source serializer
    ---------------------------------------------------------------------
    local function isIdent(s)
        return s:match("^[%a_][%w_]*$") ~= nil and not KW[s] and not LIT[s]
    end

    local function esc(s)
        return '"' .. (s:gsub('[%c"\\]', function(ch)
            if ch == "\n" then return "\\n" end
            if ch == "\t" then return "\\t" end
            if ch == "\r" then return "\\r" end
            if ch == '"' then return '\\"' end
            if ch == "\\" then return "\\\\" end
            return "\\" .. ch:byte()
        end)) .. '"'
    end

    local function fnum(v)
        if v ~= v then return "0/0" end
        if v == math.huge then return "math.huge" end
        if v == -math.huge then return "-math.huge" end
        if v == math.floor(v) and math.abs(v) < 1e15 then return string.format("%d", v) end
        return string.format("%.14g", v)
    end

    local function ipath(o, st)
        if o == game then return "game" end
        local chain, cur = {}, o
        while cur and cur ~= game do
            chain[#chain + 1] = cur
            cur = cur.Parent
        end
        if cur ~= game then
            st.needNil = true
            return "getNil(" .. esc(o.Name) .. ", " .. esc(o.ClassName) .. ")"
        end
        local lp = Players.LocalPlayer
        local s = "game"
        for i = #chain, 1, -1 do
            local c = chain[i]
            if i == #chain then
                if c.ClassName == "Workspace" then
                    s = "workspace"
                elseif pcall(function() return game:GetService(c.ClassName) end) then
                    s = s .. ':GetService("' .. c.ClassName .. '")'
                else
                    s = s .. "[" .. esc(c.Name) .. "]"
                end
            elseif lp and c == lp then
                s = s .. ".LocalPlayer"
            elseif isIdent(c.Name) then
                s = s .. "." .. c.Name
            else
                s = s .. "[" .. esc(c.Name) .. "]"
            end
        end
        return s
    end

    local ser
    ser = function(v, ind, st, stack)
        local t = typeof(v)
        if t == "nil" then
            return "nil"
        elseif t == "boolean" then
            return tostring(v)
        elseif t == "number" then
            return fnum(v)
        elseif t == "string" then
            if #v > STR_LIMIT then
                return esc(v:sub(1, STR_LIMIT)) .. " --[[truncated, " .. #v .. " chars]]"
            end
            return esc(v)
        elseif t == "table" then
            if stack[v] then return "{} --[[cyclic]]" end
            stack[v] = true
            local pad, inner = string.rep("    ", ind), string.rep("    ", ind + 1)
            local len, total = #v, 0
            for _ in next, v do total = total + 1 end
            local isArr = len > 0 and total == len
            local parts, cnt = {}, 0
            for k, val in next, v do
                cnt = cnt + 1
                if cnt > ARG_LIMIT then
                    parts[#parts + 1] = inner .. "-- ... more entries"
                    break
                end
                if isArr then
                    parts[#parts + 1] = inner .. ser(val, ind + 1, st, stack) .. ","
                else
                    local ks
                    if type(k) == "string" and isIdent(k) then
                        ks = k
                    else
                        ks = "[" .. ser(k, ind + 1, st, stack) .. "]"
                    end
                    parts[#parts + 1] = inner .. ks .. " = " .. ser(val, ind + 1, st, stack) .. ","
                end
            end
            stack[v] = nil
            if #parts == 0 then return "{}" end
            return "{\n" .. table.concat(parts, "\n") .. "\n" .. pad .. "}"
        elseif t == "Instance" then
            return ipath(v, st)
        elseif t == "Vector3" then
            return ("Vector3.new(%s, %s, %s)"):format(fnum(v.X), fnum(v.Y), fnum(v.Z))
        elseif t == "Vector2" then
            return ("Vector2.new(%s, %s)"):format(fnum(v.X), fnum(v.Y))
        elseif t == "CFrame" then
            local comps = { v:GetComponents() }
            for i = 1, #comps do comps[i] = fnum(comps[i]) end
            return "CFrame.new(" .. table.concat(comps, ", ") .. ")"
        elseif t == "Color3" then
            return ("Color3.new(%s, %s, %s)"):format(fnum(v.R), fnum(v.G), fnum(v.B))
        elseif t == "UDim2" then
            return ("UDim2.new(%s, %s, %s, %s)"):format(fnum(v.X.Scale), fnum(v.X.Offset), fnum(v.Y.Scale), fnum(v.Y.Offset))
        elseif t == "UDim" then
            return ("UDim.new(%s, %s)"):format(fnum(v.Scale), fnum(v.Offset))
        elseif t == "EnumItem" then
            return tostring(v)
        elseif t == "Enum" then
            return "Enum." .. tostring(v)
        elseif t == "BrickColor" then
            return "BrickColor.new(" .. esc(v.Name) .. ")"
        elseif t == "NumberRange" then
            return ("NumberRange.new(%s, %s)"):format(fnum(v.Min), fnum(v.Max))
        elseif t == "Ray" then
            return "Ray.new(" .. ser(v.Origin, ind, st, stack) .. ", " .. ser(v.Direction, ind, st, stack) .. ")"
        elseif t == "Rect" then
            return "Rect.new(" .. ser(v.Min, ind, st, stack) .. ", " .. ser(v.Max, ind, st, stack) .. ")"
        elseif t == "function" then
            return "function() end --[[function]]"
        end
        return "nil --[[" .. t .. "]]"
    end

    local function gen(e)
        local st = { needNil = false }
        local callee = ipath(e.remote, st)
        local out = {}
        out[#out + 1] = "-- Remote Spy | " .. e.class .. " | " .. e.time .. " | " .. e.mm
        if e.blocked then out[#out + 1] = "-- this call was BLOCKED by Remote Spy" end
        local call
        if e.n > 0 then
            local parts = {}
            for i = 1, e.n do
                parts[#parts + 1] = "    [" .. i .. "] = " .. ser(e.args[i], 1, st, {}) .. ","
            end
            out[#out + 1] = "local args = {\n" .. table.concat(parts, "\n") .. "\n}\n"
            call = "(unpack(args, 1, " .. e.n .. "))"
        else
            call = "()"
        end
        out[#out + 1] = callee .. ":" .. e.fn .. call
        local code = table.concat(out, "\n")
        if st.needNil then
            code = "local function getNil(name, class)\n    for _, v in next, getnilinstances() do\n        if v.ClassName == class and v.Name == name then return v end\n    end\nend\n\n" .. code
        end
        return code
    end

    ---------------------------------------------------------------------
    -- Hooking / recording
    ---------------------------------------------------------------------
    local function dclone(v, depth, seen)
        if type(v) ~= "table" then return v end
        if depth > DEPTH_LIMIT then return "<depth limit>" end
        if seen[v] then return seen[v] end
        local c = {}
        seen[v] = c
        local k = 0
        for key, val in next, v do
            k = k + 1
            if k > ARG_LIMIT then break end
            c[dclone(key, depth + 1, seen)] = dclone(val, depth + 1, seen)
        end
        return c
    end

    local function record(remote, method, mm, ...)
        if bypass[running()] then return false end
        if typeof(remote) ~= "Instance" then return false end
        if not (IsA(remote, "RemoteEvent") or IsA(remote, "RemoteFunction") or IsA(remote, "UnreliableRemoteEvent")) then
            return false
        end
        if not spy.caller and checkcaller and checkcaller() then return false end

        local name = remote.Name
        local blocked = (spy.block[remote] or spy.block[name]) and true or false
        if spy.black[remote] or spy.black[name] then return blocked end

        if spy.spam then
            local now = os.clock()
            local h = spy.hist[remote]
            if not h then
                h = { t = now, c = 0 }
                spy.hist[remote] = h
            end
            if now - h.t > 1 then
                h.t, h.c = now, 0
            end
            h.c = h.c + 1
            if h.c > 12 then return blocked end
        end

        local q = spy.queue
        if #q > 400 then return blocked end

        local n = select("#", ...)
        local args = dclone({ ... }, 0, {})
        local src
        if getcallingscript then
            local ok, cs = pcall(getcallingscript)
            if ok and typeof(cs) == "Instance" then src = cs end
        end
        spy.nextId = spy.nextId + 1
        q[#q + 1] = {
            id = spy.nextId,
            remote = remote,
            name = name,
            class = remote.ClassName,
            fn = (method == "InvokeServer" or method == "invokeServer") and "InvokeServer" or "FireServer",
            mm = mm,
            args = args,
            n = n,
            time = os.date("%H:%M:%S"),
            src = src,
            blocked = blocked,
        }
        return blocked
    end

    local inNamecall = setmetatable({}, { __mode = "k" })

    local function install()
        if spy.hooked then return true end
        if not (hookmetamethod and getnamecallmethod) then
            return false, "hookmetamethod is not supported by this executor"
        end
        local ncc = newcclosure or function(f) return f end

        local oldnc
        local ok, err = pcall(function()
            oldnc = hookmetamethod(game, "__namecall", ncc(function(self, ...)
                local method = getnamecallmethod()
                if spy.on and (method == "FireServer" or method == "fireServer" or method == "InvokeServer" or method == "invokeServer") then
                    local th = running()
                    local okr, blocked = pcall(record, self, method, "__namecall", ...)
                    if okr and blocked then return nil end
                    if setnamecallmethod then setnamecallmethod(method) end
                    inNamecall[th] = true
                    local res = table.pack(oldnc(self, ...))
                    inNamecall[th] = nil
                    return table.unpack(res, 1, res.n)
                end
                return oldnc(self, ...)
            end))
        end)
        if not ok then return false, tostring(err) end

        if hookfunction then
            local function hookDirect(cls, mname)
                local inst = Instance.new(cls)
                local fn = inst[mname]
                local old
                old = hookfunction(fn, ncc(function(self, ...)
                    if spy.on and not inNamecall[running()] then
                        local okr, blocked = pcall(record, self, mname, "__index", ...)
                        if okr and blocked then return nil end
                    end
                    return old(self, ...)
                end))
                inst:Destroy()
            end
            pcall(hookDirect, "RemoteEvent", "FireServer")
            pcall(hookDirect, "RemoteFunction", "InvokeServer")
            pcall(hookDirect, "UnreliableRemoteEvent", "FireServer")
        end

        spy.hooked = true
        return true
    end

    ---------------------------------------------------------------------
    -- UI
    ---------------------------------------------------------------------
    local spPage = SpyTab:create_canvas()

    local function actionbar(parent, pos, size, defs)
        local f = mk("Frame", { BackgroundTransparency = 1, Position = pos, Size = size }, parent)
        local n, gap = #defs, 4
        local map = {}
        for i, d in ipairs(defs) do
            local b = button({
                Text = d[2],
                TextSize = 10,
                Size = UDim2.new(1 / n, -gap * (n - 1) / n, 1, 0),
                Position = UDim2.new((i - 1) / n, (i - 1) * gap / n, 0, 0),
            }, f)
            b.MouseButton1Click:Connect(function() task.spawn(d[3], b) end)
            map[d[1]] = b
        end
        return map
    end

    local spHead = label({
        Position = UDim2.fromOffset(158, 30),
        Size = UDim2.new(1, -162, 0, 16),
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
    }, spPage)
    local spSub = label({
        Position = UDim2.fromOffset(158, 46),
        Size = UDim2.new(1, -162, 0, 13),
        TextSize = 10,
        TextColor3 = C.Muted,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
    }, spPage)

    local spList = scroller({
        Position = UDim2.fromOffset(4, 30),
        Size = UDim2.new(0, 150, 1, -34),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3,
    }, spPage)
    mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, spList)
    mk("UIPadding", {
        PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
        PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 5),
    }, spList)

    local codeScroll = scroller({
        Position = UDim2.fromOffset(158, 62),
        Size = UDim2.new(1, -162, 1, -92),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.XY,
        ScrollingDirection = Enum.ScrollingDirection.XY,
        ScrollBarThickness = 4,
    }, spPage)
    local gutter = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(2, 4),
        Size = UDim2.fromOffset(28, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(90, 94, 104),
        TextXAlignment = Enum.TextXAlignment.Right,
        TextYAlignment = Enum.TextYAlignment.Top,
        Text = "",
    }, codeScroll)
    local codeLbl = mk("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(38, 4),
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        Font = Enum.Font.Code,
        TextSize = 11,
        TextColor3 = TEXT_COL,
        RichText = true,
        TextWrapped = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Text = "",
    }, codeScroll)

    local function setCode(src)
        spy.shown = src
        local shown = src
        local cut = #src > CODE_MAX
        if cut then
            shown = src:sub(1, CODE_MAX)
        end
        local lines = 1
        for _ in shown:gmatch("\n") do lines = lines + 1 end
        local nums = {}
        for i = 1, lines do nums[i] = tostring(i) end
        local text = highlight(shown)
        if cut then
            text = text .. "\n" .. '<font color="' .. SYN.comment .. '">-- truncated, use Copy for the full script</font>'
            nums[#nums + 1] = tostring(lines + 1)
        end
        gutter.Text = table.concat(nums, "\n")
        codeLbl.Text = text
        codeScroll.CanvasPosition = Vector2.new(0, 0)
    end

    local PLACEHOLDER = table.concat({
        "-- Remote Spy",
        "-- 1) press \"Spy: OFF\" to start listening",
        "-- 2) trigger remotes in the game",
        "-- 3) click a call to get a ready-to-run script",
        "",
        "local args = {",
        "    \"example\",",
        "    42,",
        "    true,",
        "}",
        "game:GetService(\"ReplicatedStorage\").Remote:FireServer(unpack(args, 1, 3))",
    }, "\n")

    local ab = {}
    local tb = {}
    local statTok = 0

    local function refreshHead()
        local e = spy.sel
        if e then
            spHead.Text = e.name .. "  [" .. e.class .. "]"
        else
            spHead.Text = "Remote Spy  -  " .. #spy.logs .. " calls"
        end
    end

    local function refreshSub()
        local e = spy.sel
        if e then
            spSub.TextColor3 = C.Muted
            spSub.Text = e.fn .. "  |  " .. e.mm .. "  |  " .. e.time .. "  |  " .. e.n .. (e.n == 1 and " arg" or " args") .. (e.blocked and "  |  BLOCKED" or "")
        elseif spy.on then
            spSub.TextColor3 = C.Good
            spSub.Text = "Listening for remotes..."
        else
            spSub.TextColor3 = C.Muted
            spSub.Text = "Spy is off"
        end
    end

    local function say(text, col)
        statTok = statTok + 1
        local my = statTok
        spSub.Text = text
        spSub.TextColor3 = col or C.Accent
        task.delay(2.5, function()
            if my == statTok then refreshSub() end
        end)
    end

    local flashTok = setmetatable({}, { __mode = "k" })
    local function flash(b, text, restore)
        flashTok[b] = (flashTok[b] or 0) + 1
        local my = flashTok[b]
        b.Text = text
        task.delay(1, function()
            if flashTok[b] == my then b.Text = restore end
        end)
    end

    local function updateBlockBtn()
        local e = spy.sel
        if ab.block then
            ab.block.Text = (e and spy.block[e.remote]) and "Unblock" or "Block"
        end
    end

    local selectEntry

    local function addRow(e)
        local row = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, SROW),
            BackgroundColor3 = C.Sel,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Text = "",
            LayoutOrder = -e.id,
        }, spList)
        round(5, row)
        local ix = iconIndex(e.class)
        mk("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.fromOffset(5, 4),
            Image = ICON_ID,
            ImageRectSize = Vector2.new(ICON_SIZE, ICON_SIZE),
            ImageRectOffset = Vector2.new(ICON_SIZE * (ix % ICON_COLS), ICON_SIZE * math.floor(ix / ICON_COLS)),
        }, row)
        label({
            Text = e.name,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -30, 1, 0),
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextColor3 = e.blocked and C.Bad or C.Accent,
        }, row)
        row.MouseButton1Click:Connect(function() selectEntry(e) end)
        e.row = row
    end

    selectEntry = function(e)
        if spy.sel and spy.sel.row and spy.sel.row.Parent then
            spy.sel.row.BackgroundTransparency = 1
        end
        spy.sel = e
        if e.row then e.row.BackgroundTransparency = 0.35 end
        if not e.code then
            local ok, code = pcall(gen, e)
            e.code = ok and code or ("-- failed to generate script:\n-- " .. tostring(code))
        end
        refreshHead()
        refreshSub()
        updateBlockBtn()
        setCode(e.code)
    end

    local function addLog(e)
        local logs = spy.logs
        logs[#logs + 1] = e
        addRow(e)
        if #logs > MAX_LOGS then
            local old = table.remove(logs, 1)
            if old.row then old.row:Destroy() end
            if spy.sel == old then spy.sel = nil end
        end
        if not spy.sel then refreshHead() end
    end

    local function removeWhere(pred)
        local keep = {}
        for _, e in ipairs(spy.logs) do
            if pred(e) then
                if e.row then e.row:Destroy() end
                if spy.sel == e then spy.sel = nil end
            else
                keep[#keep + 1] = e
            end
        end
        spy.logs = keep
        if not spy.sel then
            setCode(PLACEHOLDER)
            updateBlockBtn()
        end
        refreshHead()
        refreshSub()
    end

    -- toolbar
    tb = actionbar(spPage, UDim2.fromOffset(4, 4), UDim2.new(1, -8, 0, 22), {
        { "spy", "Spy: OFF", function(b)
            if not spy.on then
                local ok, err = install()
                if not ok then
                    say(tostring(err), C.Bad)
                    return
                end
                spy.on = true
                b.Text = "Spy: ON"
                b.TextColor3 = C.Good
            else
                spy.on = false
                b.Text = "Spy: OFF"
                b.TextColor3 = C.Accent
            end
            refreshSub()
        end },
        { "clear", "Clear", function()
            spy.queue = {}
            removeWhere(function() return true end)
            spy.sel = nil
            refreshHead()
            refreshSub()
        end },
        { "caller", "Own calls: OFF", function(b)
            spy.caller = not spy.caller
            b.Text = spy.caller and "Own calls: ON" or "Own calls: OFF"
            b.TextColor3 = spy.caller and C.Good or C.Accent
        end },
        { "spam", "Spam filter: OFF", function(b)
            spy.spam = not spy.spam
            spy.hist = {}
            b.Text = spy.spam and "Spam filter: ON" or "Spam filter: OFF"
            b.TextColor3 = spy.spam and C.Good or C.Accent
        end },
    })

    -- actions
    ab = actionbar(spPage, UDim2.new(0, 158, 1, -26), UDim2.new(1, -162, 0, 22), {
        { "copy", "Copy", function(b)
            local e = spy.sel
            local text = spy.shown
            if not e or not text then return end
            if E.setclipboard then
                E.setclipboard(text)
                flash(b, "Copied", "Copy")
            else
                say("No setclipboard", C.Bad)
            end
        end },
        { "run", "Run", function(b)
            local e = spy.sel
            if not e then return end
            local th = running()
            bypass[th] = true
            local ok = pcall(function()
                if e.fn == "InvokeServer" then
                    e.remote:InvokeServer(unpack(e.args, 1, e.n))
                else
                    e.remote:FireServer(unpack(e.args, 1, e.n))
                end
            end)
            bypass[th] = nil
            flash(b, ok and "Sent" or "Error", "Run")
        end },
        { "block", "Block", function(b)
            local e = spy.sel
            if not e then return end
            if spy.block[e.remote] then
                spy.block[e.remote] = nil
            else
                spy.block[e.remote] = true
            end
            updateBlockBtn()
            say(spy.block[e.remote] and "Remote blocked" or "Remote unblocked", C.Accent)
        end },
        { "ignore", "Ignore", function(b)
            local e = spy.sel
            if not e then return end
            local target = e.remote
            spy.black[target] = true
            removeWhere(function(x) return x.remote == target end)
            say("Remote ignored", C.Accent)
        end },
        { "select", "Select", function(b)
            local e = spy.sel
            if not e then return end
            setSelected(e.remote)
            say("Selected in Explorer", C.Good)
        end },
        { "source", "Source", function(b)
            local e = spy.sel
            if not e then return end
            local s = e.src
            if not isInst(s) then say("Calling script not found", C.Bad) return end
            if not viable(s) then say("Script is not decompilable", C.Bad) return end
            spHead.Text = s.Name .. "  [" .. s.ClassName .. "]"
            setCode("-- decompiling " .. s.Name .. "...")
            local src, err = decomp(s, cfg.timeout)
            if spy.sel ~= e then return end
            setCode(src or ("-- failed: " .. tostring(err)))
        end },
    })

    setCode(PLACEHOLDER)
    refreshHead()
    refreshSub()

    -- drain the queue on Heartbeat
    local conn = RunService.Heartbeat:Connect(function()
        local q = spy.queue
        local take = math.min(#q, 6)
        for _ = 1, take do
            local e = table.remove(q, 1)
            if e then pcall(addLog, e) end
        end
    end)

    UI:on_shutdown(function()
        spy.on = false
        spy.queue = {}
        conn:Disconnect()
    end)
end
initRemoteSpy()

local status
local gGame = SaveTab:create_group("Game", "left")
local gScripts = SaveTab:create_group("Scripts", "right")

gGame:create_toggle("dex_decompile", {
    title = "Decompile",
    default = true,
    callback = function(v) cfg.decompile = v end,
})
gGame:create_toggle("dex_nil", {
    title = "Nil instances",
    default = false,
    callback = function(v) cfg.nilinst = v end,
})
gGame:create_toggle("dex_chars", {
    title = "Remove chars",
    default = true,
    callback = function(v) cfg.chars = v end,
})
gGame:create_slider("dex_timeout", {
    title = "Timeout",
    minimum = 1,
    maximum = 60,
    default = 10,
    rounding = true,
    callback = function(v) cfg.timeout = v end,
})
gGame:create_slider("dex_threads", {
    title = "Threads",
    minimum = 1,
    maximum = 8,
    default = 3,
    rounding = true,
    callback = function(v) cfg.threads = v end,
})
local nameInput = gGame:create_input("dex_name", { title = "Name", placeholder = "auto" })
gGame:create_button({
    title = "Save game",
    callback = function(btn)
        task.spawn(function()
            local custom = nameInput:get()
            local base = custom ~= "" and safe(custom) or (placeDir() .. "_" .. os.date("%d-%m-%Y_%H-%M-%S"))
            status:set("saving")
            local ok, err = runSave(game, ROOT_DIR .. "/" .. placeDir() .. "/" .. base)
            status:set(ok and "saved" or "error")
            if not ok then warn("Dex save:", err) end
            btn:flash(ok and "Saved" or "Error")
        end)
    end,
})

local function withDesc(o)
    local t = { o }
    local ok, d = pcall(o.GetDescendants, o)
    if ok then
        for i = 1, #d do t[#t + 1] = d[i] end
    end
    return t
end

local function gather(root)
    local items = {}
    local function scan(tbl)
        for i = 1, #tbl do
            if viable(tbl[i]) then items[#items + 1] = tbl[i] end
            if i % 4000 == 0 then task.wait() end
        end
    end
    if root == game then
        for _, s in ipairs(game:GetChildren()) do
            if not IGNORE[s.Name] then scan(withDesc(s)) end
        end
        if cfg.nilinst then
            for _, n in ipairs(NIL:GetChildren()) do scan(withDesc(n)) end
        end
    elseif root == NIL then
        for _, n in ipairs(NIL:GetChildren()) do scan(withDesc(n)) end
    elseif isInst(root) then
        scan(withDesc(root))
    end
    return items
end

local function dumpScripts(root)
    if not E.decompile then return nil, "no decompile" end
    status:set("scanning")
    local items = gather(root)
    local total = #items
    if total == 0 then return 0, 0 end
    local base = ROOT_DIR .. "/" .. placeDir() .. "/Project"
    local used = {}
    local nextI, done, fail, alive = 0, 0, 0, 0

    local function pathFor(o)
        local segs, p = {}, o.Parent
        while p and p ~= game do
            table.insert(segs, 1, safe(p.Name))
            p = p.Parent
        end
        if p ~= game then table.insert(segs, 1, "nil") end
        local dir = #segs > 0 and (base .. "/" .. table.concat(segs, "/")) or base
        local nm = safe(o.Name)
        local key = dir .. "/" .. nm
        used[key] = (used[key] or 0) + 1
        if used[key] > 1 then nm = nm .. "_" .. used[key] end
        return dir .. "/" .. nm .. ".lua"
    end

    local function work()
        while true do
            nextI = nextI + 1
            local o = items[nextI]
            if not o then return end
            local path = pathFor(o)
            local src, err = decomp(o, cfg.timeout)
            if not src then
                fail = fail + 1
                src = "-- decompile failed: " .. tostring(err)
            end
            write(path, src)
            done = done + 1
            status:set(done .. "/" .. total)
        end
    end

    for _ = 1, math.clamp(cfg.threads, 1, 8) do
        alive = alive + 1
        task.spawn(function()
            work()
            alive = alive - 1
        end)
    end
    while alive > 0 do task.wait(0.25) end
    return total, fail
end

local function dumpHierarchy()
    local buf, count = {}, 0
    local function walk(o, d)
        count = count + 1
        buf[#buf + 1] = string.rep(" ", d) .. o.Name .. " [" .. o.ClassName .. "]"
        if count % 3000 == 0 then
            task.wait()
            status:set(tostring(count))
        end
        if d == 1 and IGNORE[o.Name] then return end
        local ok, kids = pcall(o.GetChildren, o)
        if ok then
            for _, k in ipairs(kids) do walk(k, d + 1) end
        end
    end
    walk(game, 0)
    if cfg.nilinst and E.nilinstances then walk(NIL, 0) end
    local path = ROOT_DIR .. "/" .. placeDir() .. "/hierarchy.txt"
    return write(path, table.concat(buf, "\n")), count
end

gScripts:create_button({
    title = "Dump all scripts",
    callback = function(btn)
        task.spawn(function()
            local total, fail = dumpScripts(game)
            if not total then status:set("error") btn:flash("No decompile") return end
            status:set("done " .. total)
            btn:flash(fail > 0 and ("Done, " .. fail .. " failed") or "Done")
        end)
    end,
})
gScripts:create_button({
    title = "Dump selected",
    callback = function(btn)
        task.spawn(function()
            if not selected then btn:flash("Select first") return end
            local total, fail = dumpScripts(selected)
            if not total then status:set("error") btn:flash("No decompile") return end
            status:set("done " .. total)
            btn:flash(total == 0 and "No scripts" or "Done")
        end)
    end,
})
gScripts:create_button({
    title = "Dump hierarchy",
    callback = function(btn)
        task.spawn(function()
            status:set("working")
            local ok, count = dumpHierarchy()
            status:set(ok and ("done " .. count) or "error")
            btn:flash(ok and "Done" or "Error")
        end)
    end,
})
status = gScripts:create_info("dex_status", { title = "Status", value = "idle" })

UI:finalize()

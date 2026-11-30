-- SurfHUD v2 (route line + PB path)
local UI = (function()    local cr = cloneref or function(x) return x end    local TweenService = cr(game:GetService("TweenService"))    local UserInputService = cr(game:GetService("UserInputService"))    local HttpService = cr(game:GetService("HttpService"))    local Players = cr(game:GetService("Players"))    if not game:IsLoaded() then game.Loaded:Wait() end    local C = {        Bg = Color3.fromRGB(15, 15, 17),        Card = Color3.fromRGB(24, 24, 27),        Accent = Color3.fromRGB(255, 255, 255),        Muted = Color3.fromRGB(160, 160, 165),        On = Color3.fromRGB(255, 255, 255),        Off = Color3.fromRGB(55, 55, 58),    }    local IS_PC = not UserInputService.TouchEnabled    local listening = false    local hotkeyEntries = {}    local shutdownHooks = {}    local ROW_H, TAB_H, TAB_GAP, TOP_H, SIDE_W, FLOAT_SIZE = 26, 28, 2, 34, 96, 46    local TOGGLE_KEY = Enum.KeyCode.RightShift    local CONFIG_FOLDER = "BB_SurfHUD"    local CONFIG_FILE = CONFIG_FOLDER .. "/config.json"    local ICON_URLS = {        player = "https://img.icons8.com/material-rounded/24/ffffff/user.png",        settings = "https://img.icons8.com/material-rounded/24/ffffff/settings.png",        brand_logo = "https://raw.githubusercontent.com/genjutsu-one/sakuramenu/main/file_000000001c7481f48fc3b980f109afe6.png",        floating_button = "https://raw.githubusercontent.com/genjutsu-one/sakuramenu/main/file_0000000001308210b2a1abcfd640b720.png",    }    local assetCache = {}    local function getCachedAsset(name, url)        local setter = getcustomasset or getsynasset        if not setter or not writefile or not game.HttpGet then return nil end        if assetCache[name] then return assetCache[name] end        local folder = CONFIG_FOLDER .. "/assets"        local path = folder .. "/" .. name .. ".png"        pcall(function()            if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end            if makefolder and isfolder and not isfolder(folder) then makefolder(folder) end        end)        local exists = false        if isfile then            local ok, result = pcall(isfile, path)            exists = ok and result        end        if not exists then            local ok, data = pcall(function() return game:HttpGet(url) end)            if not ok or type(data) ~= "string" then return nil end            local a, b, c, d = string.byte(data, 1, 4)            if a ~= 137 or b ~= 80 or c ~= 78 or d ~= 71 then return nil end            if not pcall(writefile, path, data) then return nil end        end        local ok, asset = pcall(setter, path)        if ok then            assetCache[name] = asset            return asset        end        return nil    end    local saved = {}    pcall(function()        if isfile and isfile(CONFIG_FILE) then            local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))            if type(decoded) == "table" then saved = decoded end        end    end)    if type(saved.controls) ~= "table" then saved.controls = {} end    if type(saved.hotkeys) ~= "table" then saved.hotkeys = {} end    if type(saved.hotkeys.binds) ~= "table" then saved.hotkeys.binds = {} end    local function keyFromName(n)        if type(n) ~= "string" then return nil end        local ok, k = pcall(function() return Enum.KeyCode[n] end)        return ok and k or nil    end    if IS_PC and keyFromName(saved.hotkeys.menu) then TOGGLE_KEY = keyFromName(saved.hotkeys.menu) end    local function savedValue(key, default)        local c = saved.controls[key]        return c and tonumber(c.value) or default    end    local saveToken = 0    local function persist(key, value)        saved.controls[key] = { value = value }        saveToken = saveToken + 1        local my = saveToken        task.delay(0.4, function()            if my ~= saveToken then return end            pcall(function()                if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end                if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(saved)) end            end)        end)    end    local T = savedValue("settings_menu_transparency", 50) / 100    local SCALE = savedValue("settings_menu_size", 100) / 100    local conns = {}    local function bind(signal, fn)        local c = signal:Connect(fn)        conns[#conns + 1] = c        return c    end    local function corner(radius, parent)        local c = Instance.new("UICorner")        c.CornerRadius = UDim.new(0, radius)        c.Parent = parent        return c    end    local function stroke(parent, color, transparency, thickness)        local s = Instance.new("UIStroke")        s.Color = color or C.Accent        s.Transparency = transparency or 0.9        s.Thickness = thickness or 1        s.Parent = parent        return s    end    local function tween(obj, time, props, style, dir)        local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)        t:Play()        return t    end    local function newFrame(props, parent)        local f = Instance.new("Frame")        f.BackgroundColor3 = C.Bg        f.BorderSizePixel = 0        for k, v in pairs(props) do f[k] = v end        f.Parent = parent        return f    end    local function newLabel(props, parent)        local l = Instance.new("TextLabel")        l.BackgroundTransparency = 1        l.Font = Enum.Font.GothamMedium        l.TextColor3 = C.Accent        l.TextSize = 11        for k, v in pairs(props) do l[k] = v end        l.Parent = parent        return l    end    local function newButton(props, parent)        local b = Instance.new("TextButton")        b.BackgroundTransparency = 1        b.BorderSizePixel = 0        b.AutoButtonColor = false        b.Text = ""        for k, v in pairs(props) do b[k] = v end        b.Parent = parent        return b    end    local function isPointer(i)        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch    end    local function isMove(i)        return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch    end    local function fire(cb, ...)        if not cb then return end        local ok, err = pcall(cb, ...)        if not ok then warn("SurfHUD:", err) end    end    local registry = {}    local themed = {}    local function themedFrame(obj)        themed[#themed + 1] = obj        obj.BackgroundTransparency = T        return obj    end    local function drawLogo(parent, size)        local asset = getCachedAsset("brand_logo_white", ICON_URLS.brand_logo)        if asset then            local img = Instance.new("ImageLabel")            img.Size = UDim2.fromOffset(size, size)            img.BackgroundTransparency = 1            img.Image = asset            img.ScaleType = Enum.ScaleType.Fit            img.Parent = parent            corner(math.max(3, math.floor(size * 0.18)), img)            return img        end        local holder = newFrame({ Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)        for i = 1, 5 do            local angle = (360 / 5) * i            local rad = math.rad(angle)            local petal = corner(size, newFrame({                Size = UDim2.fromOffset(size * 0.3, size * 0.46),                Position = UDim2.new(0.5, math.sin(rad) * size * 0.19, 0.5, -math.cos(rad) * size * 0.19),                AnchorPoint = Vector2.new(0.5, 0.5),                Rotation = angle,                BackgroundColor3 = C.Accent,            }, holder))            stroke(petal.Parent, C.Accent, 0.35, 1)        end        corner(size, newFrame({            Size = UDim2.fromOffset(size * 0.24, size * 0.24),            Position = UDim2.fromScale(0.5, 0.5),            AnchorPoint = Vector2.new(0.5, 0.5),            BackgroundColor3 = C.Accent,            ZIndex = 2,        }, holder))        return holder    end    local function makeDraggable(object, handle, onClick)        handle.Active = true        local dragging, moved, startInput, startPos = false, false, nil, nil        handle.InputBegan:Connect(function(input)            if not isPointer(input) then return end            dragging, moved = true, false            startInput, startPos = input.Position, object.Position        end)        bind(UserInputService.InputChanged, function(input)            if not dragging or not isMove(input) then return end            local d = input.Position - startInput            if math.abs(d.X) + math.abs(d.Y) > 5 then moved = true end            object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)        end)        bind(UserInputService.InputEnded, function(input)            if not dragging or not isPointer(input) then return end            dragging = false            if onClick and not moved then onClick() end        end)    end    local gui = Instance.new("ScreenGui")    gui.Name = "SurfHUDMenu"    gui.ResetOnSpawn = false    gui.IgnoreGuiInset = true    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling    gui.Enabled = false    do        local mounted = false        local okHui, hui = pcall(function() return gethui and gethui() end)        if okHui and hui then            mounted = pcall(function() gui.Parent = hui end) and gui.Parent ~= nil        end        if not mounted then            mounted = pcall(function() gui.Parent = cr(game:GetService("CoreGui")) end) and gui.Parent ~= nil        end        if not mounted then            gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")        end        for _, g in ipairs(gui.Parent:GetChildren()) do            if g ~= gui and g.Name == "SurfHUDMenu" then g:Destroy() end        end    end    local function fullSize()        local cam = workspace.CurrentCamera        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)        local w = math.clamp(vp.X * 0.52, 400, 520) * SCALE        local h = math.clamp(vp.Y * 0.66, 250, 330) * SCALE        return UDim2.fromOffset(math.min(w, vp.X - 16), math.min(h, vp.Y - 16))    end    local FULL = fullSize()    local Main = newFrame({        Name = "MainFrame",        AnchorPoint = Vector2.new(0.5, 0.5),        Position = UDim2.fromScale(0.5, 0.5),        Size = FULL,        BackgroundTransparency = T,        ClipsDescendants = true,        Active = true,    }, gui)    corner(12, Main)    stroke(Main, C.Accent, 0.88, 1)    local TopBar = newFrame({        Name = "TopBar",        Size = UDim2.new(1, 0, 0, TOP_H),        BackgroundTransparency = 1,    }, Main)    local function trafficLight(x, color)        local b = newButton({            Size = UDim2.fromOffset(13, 13),            Position = UDim2.new(0, x, 0.5, 0),            AnchorPoint = Vector2.new(0, 0.5),            BackgroundTransparency = 0,            BackgroundColor3 = color,            ZIndex = 5,        }, TopBar)        corner(7, b)        local glyph = newLabel({            Size = UDim2.fromScale(1, 1),            Font = Enum.Font.GothamBold,            TextSize = 11,            TextColor3 = Color3.fromRGB(60, 20, 18),            TextTransparency = 1,            ZIndex = 6,        }, b)        return b, glyph    end    local btnClose, glyphClose = trafficLight(12, Color3.fromRGB(255, 95, 86))    local btnMin, glyphMin = trafficLight(31, Color3.fromRGB(254, 188, 46))    glyphClose.Text = "×"    glyphMin.Text = "−"    local function showGlyphs(v)        glyphClose.TextTransparency = v and 0 or 1        glyphMin.TextTransparency = v and 0 or 1    end    for _, b in ipairs({ btnClose, btnMin }) do        b.MouseEnter:Connect(function() showGlyphs(true) end)        b.MouseLeave:Connect(function() showGlyphs(false) end)    end    local logoHolder = newFrame({        Size = UDim2.fromOffset(22, 22),        Position = UDim2.new(0, 58, 0.5, 0),        AnchorPoint = Vector2.new(0, 0.5),        BackgroundTransparency = 1,    }, TopBar)    drawLogo(logoHolder, 22)    local title = newLabel({        Text = "SurfHUD v2",        Position = UDim2.new(0, 86, 0, 0),        Size = UDim2.new(0, 100, 1, 0),        TextXAlignment = Enum.TextXAlignment.Left,        Font = Enum.Font.GothamBold,        TextSize = 15,    }, TopBar)    local grad = Instance.new("UIGradient")    grad.Color = ColorSequence.new({        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 82, 145)),        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(255, 195, 225)),        ColorSequenceKeypoint.new(1, Color3.fromRGB(174, 92, 255)),    })    grad.Parent = title    newFrame({        Size = UDim2.new(1, 0, 0, 1),        Position = UDim2.new(0, 0, 1, 0),        BackgroundColor3 = C.Accent,        BackgroundTransparency = 0.9,    }, TopBar)    makeDraggable(Main, TopBar)    local Body = newFrame({        Name = "Body",        Size = UDim2.new(1, 0, 1, -TOP_H),        Position = UDim2.new(0, 0, 0, TOP_H),        BackgroundTransparency = 1,    }, Main)    local Sidebar = newFrame({        Name = "Sidebar",        Size = UDim2.new(0, SIDE_W, 1, 0),        BackgroundTransparency = 1,    }, Body)    newFrame({        Size = UDim2.new(0, 1, 1, 0),        Position = UDim2.new(1, 0, 0, 0),        BackgroundColor3 = C.Accent,        BackgroundTransparency = 0.9,    }, Sidebar)    local TabList = Instance.new("ScrollingFrame")    TabList.Name = "TabList"    TabList.Size = UDim2.new(1, -12, 1, -16)    TabList.Position = UDim2.new(0, 6, 0, 8)    TabList.BackgroundTransparency = 1    TabList.BorderSizePixel = 0    TabList.ScrollBarThickness = 0    TabList.CanvasSize = UDim2.new()    TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y    TabList.ScrollingDirection = Enum.ScrollingDirection.Y    TabList.Parent = Sidebar    local Selector = themedFrame(newFrame({        Name = "Selector",        Size = UDim2.new(1, 0, 0, TAB_H),        BackgroundColor3 = C.Card,        ZIndex = 0,        Visible = false,    }, TabList))    corner(8, Selector)    local Content = newFrame({        Name = "Content",        Size = UDim2.new(1, -SIDE_W, 1, 0),        Position = UDim2.new(0, SIDE_W, 0, 0),        BackgroundTransparency = 1,    }, Body)    local tabs = {}    local firstSelected = false    local activeTab    local function layoutTabs()        local i = 0        for _, pinned in ipairs({ false, true }) do            for _, t in ipairs(tabs) do                if t.pinned == pinned then                    i = i + 1                    t.pos = UDim2.new(0, 0, 0, (i - 1) * (TAB_H + TAB_GAP))                    t.btn.Position = t.pos                end            end        end        if activeTab then Selector.Position = activeTab.pos end    end    local function selectTab(tab, instant)        activeTab = tab        for _, t in ipairs(tabs) do            local on = t == tab            t.page.Visible = on            if t.lock then t.lock.Visible = on end            tween(t.label, 0.2, { TextColor3 = on and C.Accent or C.Muted })            if t.icon then tween(t.icon, 0.2, { ImageColor3 = on and C.Accent or C.Muted }) end        end        Selector.Visible = true        tween(Selector, instant and 0 or 0.25, { Position = tab.pos })    end    local Float    local visible = true    local function setVisible(v)        if v == visible then return end        visible = v        if v then            Main.Visible = true            Main.Size = UDim2.fromOffset(0, 0)            Main.BackgroundTransparency = 1            tween(Main, 0.4, { Size = FULL, BackgroundTransparency = T }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)        else            local t = tween(Main, 0.3, { Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)            t.Completed:Connect(function()                if not visible then Main.Visible = false end            end)        end        if Float then Float.Visible = (not v) and not IS_PC end    end    Float = newButton({        Name = "FloatBtn",        Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),        Position = UDim2.fromOffset(70, 230),        AnchorPoint = Vector2.new(0.5, 0.5),        BackgroundTransparency = 0,        BackgroundColor3 = Color3.fromRGB(8, 8, 10),        Visible = false,        ZIndex = 80,    }, gui)    corner(FLOAT_SIZE, Float)    stroke(Float, C.Accent, 0.35, 2)    local floatingImage = getCachedAsset("floating_button", ICON_URLS.floating_button)    if floatingImage then        local image = Instance.new("ImageLabel")        image.Name = "BrandImage"        image.Size = UDim2.fromScale(1, 1)        image.BackgroundTransparency = 1        image.Image = floatingImage        image.ScaleType = Enum.ScaleType.Fit        image.ZIndex = 81        image.Parent = Float    else        newLabel({            Text = "F",            Size = UDim2.fromScale(1, 1),            Font = Enum.Font.GothamBlack,            TextSize = 20,            ZIndex = 81,        }, Float)    end    makeDraggable(Float, Float, function() setVisible(true) end)    btnMin.MouseButton1Click:Connect(function() setVisible(false) end)    local confirmOpen = false    local function confirmClose()        if confirmOpen then return end        confirmOpen = true        local backdrop = newButton({            Name = "CloseConfirm",            Size = UDim2.fromScale(1, 1),            BackgroundColor3 = Color3.fromRGB(0, 0, 0),            BackgroundTransparency = 0.5,            ZIndex = 200,        }, gui)        local card = newFrame({            AnchorPoint = Vector2.new(0.5, 0.5),            Position = UDim2.fromScale(0.5, 0.5),            Size = UDim2.fromOffset(320, 140),            BackgroundColor3 = C.Card,            ZIndex = 201,        }, backdrop)        corner(12, card)        stroke(card, C.Accent, 0.85, 1)        newLabel({            Text = "Close menu",            Position = UDim2.fromOffset(16, 12),            Size = UDim2.new(1, -32, 0, 22),            TextXAlignment = Enum.TextXAlignment.Left,            Font = Enum.Font.GothamBold,            TextSize = 16,            ZIndex = 202,        }, card)        newLabel({            Text = "Are you sure you want to close the menu? This will turn off the script.",            Position = UDim2.fromOffset(16, 40),            Size = UDim2.new(1, -32, 0, 40),            TextXAlignment = Enum.TextXAlignment.Left,            TextYAlignment = Enum.TextYAlignment.Top,            TextWrapped = true,            TextColor3 = C.Muted,            TextSize = 13,            ZIndex = 202,        }, card)        local function dialogButton(text, x, bg, fg)            local b = newButton({                Text = text,                AnchorPoint = Vector2.new(0.5, 1),                Position = UDim2.new(x, 0, 1, -14),                Size = UDim2.fromOffset(110, 30),                BackgroundTransparency = 0,                BackgroundColor3 = bg,                TextColor3 = fg,                Font = Enum.Font.GothamBold,                TextSize = 14,                ZIndex = 202,            }, card)            corner(8, b)            return b        end        local yes = dialogButton("Yes", 0.3, C.Accent, Color3.fromRGB(15, 15, 17))        local no = dialogButton("No", 0.7, C.Off, C.Accent)        yes.MouseButton1Click:Connect(function()            for _, obj in pairs(registry) do                if obj.get and obj.set then                    local ok, v = pcall(obj.get, obj)                    if ok and v == true then pcall(obj.set, obj, false) end                end            end            for _, fn in ipairs(shutdownHooks) do pcall(fn) end            for _, c in ipairs(conns) do c:Disconnect() end            gui:Destroy()        end)        no.MouseButton1Click:Connect(function()            backdrop:Destroy()            confirmOpen = false        end)    end    btnClose.MouseButton1Click:Connect(confirmClose)    bind(UserInputService.InputBegan, function(input, processed)        if processed or listening then return end        if input.KeyCode == TOGGLE_KEY then setVisible(not visible) end    end)    local function buildGroup(tab, titleText, side)        local right = side == "right"        local col = right and tab.right or tab.left        if right then            tab.left.Size = UDim2.new(0.5, -4, 0, 0)            tab.right.Visible = true        end        tab.count = tab.count + 1        local group = themedFrame(newFrame({            Name = "Group",            Size = UDim2.new(1, 0, 0, 0),            AutomaticSize = Enum.AutomaticSize.Y,            BackgroundColor3 = C.Card,            LayoutOrder = tab.count,        }, col))        corner(8, group)        stroke(group, C.Accent, 0.9, 1)        local layout = Instance.new("UIListLayout")        layout.Padding = UDim.new(0, 2)        layout.SortOrder = Enum.SortOrder.LayoutOrder        layout.Parent = group        local pad = Instance.new("UIPadding")        pad.PaddingLeft = UDim.new(0, 8)        pad.PaddingRight = UDim.new(0, 8)        pad.PaddingBottom = UDim.new(0, 5)        pad.Parent = group        local order = 0        local function row(h)            order = order + 1            return newFrame({                Size = UDim2.new(1, 0, 0, h),                BackgroundTransparency = 1,                LayoutOrder = order,            }, group)        end        newLabel({            Text = titleText,            Size = UDim2.new(1, 0, 0, 24),            TextXAlignment = Enum.TextXAlignment.Left,            Font = Enum.Font.GothamBold,            TextSize = 12,            LayoutOrder = 0,        }, group)        local api = {}        function api:create_toggle(flag, opts)            opts = opts or {}            local state = opts.default == true            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -38, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local track = newFrame({                Size = UDim2.fromOffset(30, 16),                Position = UDim2.new(1, 0, 0.5, 0),                AnchorPoint = Vector2.new(1, 0.5),                BackgroundColor3 = state and C.On or C.Off,            }, r)            corner(8, track)            local knob = newFrame({                Size = UDim2.fromOffset(10, 10),                AnchorPoint = Vector2.new(0, 0.5),                Position = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),                BackgroundColor3 = C.Bg,            }, track)            corner(5, knob)            local obj = {}            function obj:set(v, silent)                state = v == true                tween(track, 0.18, { BackgroundColor3 = state and C.On or C.Off })                tween(knob, 0.18, { Position = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })                if not silent then fire(opts.callback, state) end            end            function obj:get() return state end            newButton({ Size = UDim2.fromScale(1, 1), ZIndex = 5 }, r).MouseButton1Click:Connect(function()                obj:set(not state)            end)            if state then fire(opts.callback, state) end            if flag then                registry[flag] = obj                if string.sub(flag, 1, 9) ~= "settings_" then                    hotkeyEntries[#hotkeyEntries + 1] = { flag = flag, title = opts.title or flag, group = titleText }                end            end            return obj        end        function api:create_slider(flag, opts)            opts = opts or {}            local min, max = opts.minimum or 0, opts.maximum or 100            local value = opts.default or min            local rounding = opts.rounding            local r = row(36)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -40, 0, 16),                Position = UDim2.new(0, 0, 0, 2),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local valueLabel = newLabel({                Size = UDim2.fromOffset(40, 16),                Position = UDim2.new(1, 0, 0, 2),                AnchorPoint = Vector2.new(1, 0),                TextXAlignment = Enum.TextXAlignment.Right,                Font = Enum.Font.GothamBold,            }, r)            local hit = newFrame({                Position = UDim2.new(0, 0, 0, 20),                Size = UDim2.new(1, 0, 0, 14),                BackgroundTransparency = 1,                Active = true,            }, r)            local track = newFrame({                Size = UDim2.new(1, 0, 0, 6),                Position = UDim2.new(0, 0, 0.5, 0),                AnchorPoint = Vector2.new(0, 0.5),                BackgroundColor3 = C.Off,            }, hit)            corner(3, track)            local fill = newFrame({ Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.On }, track)            corner(3, fill)            local handle = newFrame({                Size = UDim2.fromOffset(12, 12),                AnchorPoint = Vector2.new(0.5, 0.5),                BackgroundColor3 = C.Accent,            }, track)            corner(6, handle)            local function render()                local t = math.clamp((value - min) / (max - min), 0, 1)                fill.Size = UDim2.new(t, 0, 1, 0)                handle.Position = UDim2.new(t, 0, 0.5, 0)                valueLabel.Text = rounding and tostring(math.floor(value + 0.5)) or string.format("%.1f", value)            end            local function setValue(v)                v = math.clamp(v, min, max)                if rounding then v = math.floor(v + 0.5) else v = math.floor(v * 100 + 0.5) / 100 end                if v == value then return end                value = v                render()                fire(opts.callback, value)            end            local scroller = tab.page            local dragConn, endConn            local function update(x)                setValue(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))            end            local function stop()                if dragConn then dragConn:Disconnect() dragConn = nil end                if endConn then endConn:Disconnect() endConn = nil end                scroller.ScrollingEnabled = true            end            hit.InputBegan:Connect(function(input)                if not isPointer(input) then return end                stop()                scroller.ScrollingEnabled = false                update(input.Position.X)                dragConn = UserInputService.InputChanged:Connect(function(i)                    if isMove(i) then update(i.Position.X) end                end)                endConn = UserInputService.InputEnded:Connect(function(i)                    if isPointer(i) then stop() end                end)            end)            render()            fire(opts.callback, value)            local obj = {}            function obj:set(v) setValue(tonumber(v) or value) end            function obj:get() return value end            if flag then registry[flag] = obj end            return obj        end        function api:create_dropdown(flag, opts)            opts = opts or {}            local options = opts.options or {}            local selected = opts.default or options[1]            local expanded = false            local openH = ROW_H            local r = row(ROW_H)            r.ClipsDescendants = true            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -88, 0, ROW_H),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local selector = themedFrame(newButton({                Size = UDim2.fromOffset(84, 20),                Position = UDim2.new(1, 0, 0, 3),                AnchorPoint = Vector2.new(1, 0),                BackgroundColor3 = C.Bg,                ZIndex = 2,            }, r))            corner(6, selector)            stroke(selector, C.Accent, 0.85, 1)            local selectedLabel = newLabel({                Text = tostring(selected or "None"),                Position = UDim2.new(0, 7, 0, 0),                Size = UDim2.new(1, -22, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,                TextSize = 10,                ZIndex = 3,            }, selector)            local arrow = newFrame({                Size = UDim2.fromOffset(10, 10),                Position = UDim2.new(1, -11, 0.5, 0),                AnchorPoint = Vector2.new(0.5, 0.5),                BackgroundTransparency = 1,                ZIndex = 3,            }, selector)            for _, rot in ipairs({ 45, -45 }) do                corner(1, newFrame({                    Size = UDim2.fromOffset(6, 2),                    Position = UDim2.new(0.5, 0, 0.5, rot > 0 and -2 or 2),                    AnchorPoint = Vector2.new(0.5, 0.5),                    Rotation = rot,                    BackgroundColor3 = C.Muted,                    ZIndex = 3,                }, arrow))            end            local list = Instance.new("ScrollingFrame")            list.Position = UDim2.new(0, 0, 0, ROW_H + 2)            list.BackgroundTransparency = 1            list.BorderSizePixel = 0            list.ScrollBarThickness = 2            list.ScrollBarImageColor3 = C.Accent            list.ScrollBarImageTransparency = 0.6            list.Parent = r            local lay = Instance.new("UIListLayout")            lay.Padding = UDim.new(0, 2)            lay.SortOrder = Enum.SortOrder.LayoutOrder            lay.Parent = list            local items = {}            local function refresh()                for value, item in pairs(items) do                    local on = value == selected                    item.btn.BackgroundTransparency = on and T or 1                    item.label.TextColor3 = on and C.Accent or C.Muted                end                selectedLabel.Text = tostring(selected or "None")            end            local function collapse()                expanded = false                tween(r, 0.18, { Size = UDim2.new(1, 0, 0, ROW_H) })                tween(arrow, 0.18, { Rotation = 0 })            end            local function build()                for _, child in ipairs(list:GetChildren()) do                    if child:IsA("GuiButton") then child:Destroy() end                end                items = {}                local shown = math.min(#options, 5)                openH = ROW_H + 4 + shown * 24                list.Size = UDim2.new(1, 0, 0, shown * 24)                list.CanvasSize = UDim2.new(0, 0, 0, #options * 24)                for i, value in ipairs(options) do                    local btn = newButton({                        Size = UDim2.new(1, -6, 0, 22),                        BackgroundTransparency = 1,                        BackgroundColor3 = C.Bg,                        LayoutOrder = i,                    }, list)                    corner(6, btn)                    local label = newLabel({                        Text = tostring(value),                        Position = UDim2.new(0, 8, 0, 0),                        Size = UDim2.new(1, -16, 1, 0),                        TextXAlignment = Enum.TextXAlignment.Left,                        TextTruncate = Enum.TextTruncate.AtEnd,                        TextColor3 = C.Muted,                    }, btn)                    items[value] = { btn = btn, label = label }                    btn.MouseButton1Click:Connect(function()                        selected = value                        refresh()                        collapse()                        fire(opts.callback, value)                    end)                end                refresh()                if expanded then r.Size = UDim2.new(1, 0, 0, openH) end            end            selector.MouseButton1Click:Connect(function()                expanded = not expanded                tween(r, 0.18, { Size = UDim2.new(1, 0, 0, expanded and openH or ROW_H) })                tween(arrow, 0.18, { Rotation = expanded and 90 or 0 })            end)            build()            if selected ~= nil then fire(opts.callback, selected) end            local obj = {}            function obj:set(v)                if items[v] then                    selected = v                    refresh()                    fire(opts.callback, v)                end            end            function obj:get() return selected end            function obj:set_options(newOptions)                options = newOptions or {}                local found = false                for _, v in ipairs(options) do                    if v == selected then found = true end                end                if not found then selected = options[1] end                build()            end            if flag then registry[flag] = obj end            return obj        end        function api:create_info(flag, opts)            opts = opts or {}            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -64, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local valueLabel = newLabel({                Text = tostring(opts.value or ""),                Size = UDim2.fromOffset(64, ROW_H),                Position = UDim2.new(1, 0, 0, 0),                AnchorPoint = Vector2.new(1, 0),                TextXAlignment = Enum.TextXAlignment.Right,                Font = Enum.Font.GothamBold,            }, r)            local obj = {}            function obj:set(v) valueLabel.Text = tostring(v) end            return obj        end        function api:create_button(opts)            opts = opts or {}            local r = row(ROW_H)            local btn = themedFrame(newButton({                Size = UDim2.new(1, 0, 0, 22),                Position = UDim2.new(0, 0, 0.5, 0),                AnchorPoint = Vector2.new(0, 0.5),                BackgroundColor3 = C.Bg,            }, r))            corner(6, btn)            stroke(btn, C.Accent, 0.85, 1)            local label = newLabel({                Text = opts.title or "",                Size = UDim2.fromScale(1, 1),                Font = Enum.Font.GothamBold,            }, btn)            local token = 0            local obj = {}            function obj:flash(text)                token = token + 1                local my = token                label.Text = text                task.delay(1, function()                    if my == token then label.Text = opts.title or "" end                end)            end            btn.MouseButton1Click:Connect(function() fire(opts.callback, obj) end)            return obj        end        function api:create_input(flag, opts)            opts = opts or {}            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -92, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local box = Instance.new("TextBox")            box.Size = UDim2.fromOffset(84, 20)            box.Position = UDim2.new(1, 0, 0.5, 0)            box.AnchorPoint = Vector2.new(1, 0.5)            box.BackgroundColor3 = C.Bg            box.BorderSizePixel = 0            box.TextColor3 = C.Accent            box.PlaceholderText = opts.placeholder or ""            box.PlaceholderColor3 = C.Muted            box.Font = Enum.Font.GothamMedium            box.TextSize = 10            box.TextXAlignment = Enum.TextXAlignment.Left            box.ClearTextOnFocus = false            box.ClipsDescendants = true            box.Text = opts.default or ""            box.Parent = r            themedFrame(box)            corner(6, box)            stroke(box, C.Accent, 0.85, 1)            local pad = Instance.new("UIPadding")            pad.PaddingLeft = UDim.new(0, 6)            pad.PaddingRight = UDim.new(0, 6)            pad.Parent = box            box.FocusLost:Connect(function() fire(opts.callback, box.Text) end)            local obj = {}            function obj:get() return box.Text end            function obj:set(v) box.Text = tostring(v) end            return obj        end        function api:create_keybind(flag, opts)            opts = opts or {}            local key = opts.default            local r = row(ROW_H)            newLabel({                Text = opts.title or "",                Size = UDim2.new(1, -92, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)            local btn = themedFrame(newButton({                Size = UDim2.fromOffset(84, 20),                Position = UDim2.new(1, 0, 0.5, 0),                AnchorPoint = Vector2.new(1, 0.5),                BackgroundColor3 = C.Bg,            }, r))            corner(6, btn)            stroke(btn, C.Accent, 0.85, 1)            local lbl = newLabel({                Size = UDim2.fromScale(1, 1),                TextSize = 10,                Font = Enum.Font.GothamBold,            }, btn)            local function show() lbl.Text = key and key.Name or "None" end            show()            btn.MouseButton1Click:Connect(function()                if listening then return end                listening = true                lbl.Text = "..."                local c                c = UserInputService.InputBegan:Connect(function(input)                    if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.Unknown then return end                    c:Disconnect()                    local changed = true                    if input.KeyCode == Enum.KeyCode.Escape then                        if opts.required then changed = false else key = nil end                    else                        key = input.KeyCode                    end                    task.defer(function() listening = false end)                    show()                    if changed then fire(opts.callback, key) end                end)            end)            local obj = {}            function obj:set(k) key = k; show() end            function obj:get() return key end            return obj        end        return api    end    local Category = {}    local function resolveDecal(id)        local ok, tex = pcall(function()            local obj = game:GetObjects("rbxassetid://" .. id)[1]            if obj and (obj:IsA("Decal") or obj:IsA("Texture")) then return obj.Texture end            return nil        end)        if ok and tex and tex ~= "" then return tex end        return id    end    local function createTab(name, iconId, pinned)        if type(iconId) == "string" and iconId:sub(1, 6) == "decal:" then            iconId = resolveDecal(iconId:sub(7))        end        if iconId and ICON_URLS[iconId] then            iconId = getCachedAsset(iconId .. "_white", ICON_URLS[iconId])        end        local btn = newButton({            Name = name,            Size = UDim2.new(1, 0, 0, TAB_H),            ZIndex = 2,        }, TabList)        local icon        if iconId then            local image = tostring(iconId)            icon = Instance.new("ImageLabel")            icon.Size = UDim2.fromOffset(14, 14)            icon.Position = UDim2.new(0, 10, 0.5, 0)            icon.AnchorPoint = Vector2.new(0, 0.5)            icon.BackgroundTransparency = 1            icon.Image = string.find(image, "^rbx") and image or ("rbxassetid://" .. image)            icon.ImageColor3 = C.Muted            icon.ScaleType = Enum.ScaleType.Fit            icon.Parent = btn        end        local label = newLabel({            Text = name,            Position = UDim2.new(0, icon and 31 or 12, 0, 0),            Size = UDim2.new(1, icon and -35 or -16, 1, 0),            TextXAlignment = Enum.TextXAlignment.Left,            TextSize = 12,            TextColor3 = C.Muted,        }, btn)        local page = Instance.new("ScrollingFrame")        page.Name = name .. "Page"        page.Size = UDim2.fromScale(1, 1)        page.BackgroundTransparency = 1        page.BorderSizePixel = 0        page.ScrollBarThickness = 2        page.ScrollBarImageColor3 = C.Accent        page.ScrollBarImageTransparency = 0.6        page.CanvasSize = UDim2.new()        page.AutomaticCanvasSize = Enum.AutomaticSize.Y        page.ScrollingDirection = Enum.ScrollingDirection.Y        page.Visible = false        page.Parent = Content        local holder = newFrame({            Position = UDim2.new(0, 8, 0, 8),            Size = UDim2.new(1, -16, 0, 0),            AutomaticSize = Enum.AutomaticSize.Y,            BackgroundTransparency = 1,        }, page)        local holderPad = Instance.new("UIPadding")        holderPad.PaddingBottom = UDim.new(0, 8)        holderPad.Parent = holder        local function column(pos2, size)            local f = newFrame({                Position = pos2,                Size = size,                AutomaticSize = Enum.AutomaticSize.Y,                BackgroundTransparency = 1,            }, holder)            local l = Instance.new("UIListLayout")            l.Padding = UDim.new(0, 8)            l.SortOrder = Enum.SortOrder.LayoutOrder            l.Parent = f            return f        end        local tab = {            btn = btn,            icon = icon,            label = label,            page = page,            pinned = pinned,            count = 0,            left = column(UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 0)),            right = column(UDim2.new(0.5, 4, 0, 0), UDim2.new(0.5, -4, 0, 0)),        }        tab.right.Visible = false        tabs[#tabs + 1] = tab        layoutTabs()        btn.MouseButton1Click:Connect(function() selectTab(tab) end)        if not pinned and not firstSelected then            firstSelected = true            selectTab(tab, true)        end        local api = {}        function api:create_group(titleText, side)            return buildGroup(tab, titleText, side)        end        function api:set_locked(text)            if tab.lock then tab.lock:Destroy() end            local lock = newFrame({                Name = "LockOverlay",                Size = UDim2.fromScale(1, 1),                BackgroundColor3 = Color3.fromRGB(0, 0, 0),                BackgroundTransparency = 0.25,                Active = true,                ZIndex = 20,                Visible = (activeTab == tab),            }, Content)            local label = newLabel({                Text = text or "TEMPORARILY UNAVAILABLE",                AnchorPoint = Vector2.new(0.5, 0.5),                Position = UDim2.fromScale(0.5, 0.5),                Size = UDim2.new(0.9, 0, 0, 90),                Font = Enum.Font.LuckiestGuy,                TextColor3 = Color3.fromRGB(255, 255, 255),                TextScaled = true,                TextWrapped = true,                Rotation = -4,                ZIndex = 21,            }, lock)            local limit = Instance.new("UITextSizeConstraint")            limit.MaxTextSize = 34            limit.MinTextSize = 12            limit.Parent = label            stroke(label, Color3.fromRGB(0, 0, 0), 0, 3)            tab.lock = lock        end        return api    end    function Category:create_tab(name, iconId)        return createTab(name, iconId, false)    end    local Settings = createTab("Settings", "decal:9405931596", true)    local settingsGroup = Settings:create_group("Menu", "left")    local ready = false    settingsGroup:create_slider("settings_menu_size", {        title = "Size",        minimum = 50,        maximum = 130,        default = math.floor(SCALE * 100 + 0.5),        rounding = true,        callback = function(v)            SCALE = v / 100            FULL = fullSize()            if visible then Main.Size = FULL end            if ready then persist("settings_menu_size", v) end        end,    })    settingsGroup:create_slider("settings_menu_transparency", {        title = "Transparency",        minimum = 0,        maximum = 95,        default = math.floor(T * 100 + 0.5),        rounding = true,        callback = function(v)            T = v / 100            if visible then Main.BackgroundTransparency = T end            for _, o in ipairs(themed) do                if o.Parent then o.BackgroundTransparency = T end            end            if ready then persist("settings_menu_transparency", v) end        end,    })    ready = true    local CONFIG_DIR = CONFIG_FOLDER .. "/configs"    local function writeMain()        pcall(function()            if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end            if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(saved)) end        end)    end    local function cleanName(text)        local name = string.gsub(tostring(text or ""), "[^%w _%-]", "")        name = string.gsub(name, "^%s+", "")        name = string.gsub(name, "%s+$", "")        return name    end    local function listConfigs()        local names, seen = {}, {}        local function add(n)            if n ~= "" and not seen[n] then                seen[n] = true                names[#names + 1] = n            end        end        pcall(function()            if listfiles and isfolder and isfolder(CONFIG_DIR) then                for _, path in ipairs(listfiles(CONFIG_DIR)) do                    local n = string.match(path, "([^/\\]+)%.json$")                    if n then add(n) end                end            end        end)        if type(saved.configNames) == "table" then            for _, n in ipairs(saved.configNames) do                local exists = true                if isfile then                    local ok, res = pcall(isfile, CONFIG_DIR .. "/" .. n .. ".json")                    exists = ok and res                end                if exists then add(n) end            end        end        table.sort(names)        return names    end    local function saveConfig(name)        local data = {}        for flag, obj in pairs(registry) do            if string.sub(flag, 1, 9) ~= "settings_" then data[flag] = obj:get() end        end        local ok = pcall(function()            if makefolder and isfolder then                if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end                if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end            end            writefile(CONFIG_DIR .. "/" .. name .. ".json", HttpService:JSONEncode(data))        end)        if not ok then return false end        if type(saved.configNames) ~= "table" then saved.configNames = {} end        local known = false        for _, n in ipairs(saved.configNames) do            if n == name then known = true end        end        if not known then            saved.configNames[#saved.configNames + 1] = name            writeMain()        end        return true    end    local function loadConfig(name)        local ok, data = pcall(function()            return HttpService:JSONDecode(readfile(CONFIG_DIR .. "/" .. name .. ".json"))        end)        if not ok or type(data) ~= "table" then return false end        for flag, value in pairs(data) do            local obj = registry[flag]            if obj and string.sub(flag, 1, 9) ~= "settings_" then                pcall(obj.set, obj, value)            end        end        return true    end    local configGroup = Settings:create_group("Config", "right")    local nameInput = configGroup:create_input("settings_cfg_name", { title = "Name", placeholder = "config name" })    local configDrop    configGroup:create_button({        title = "Save",        callback = function(btn)            local name = cleanName(nameInput:get())            if name == "" then btn:flash("Enter name") return end            if saveConfig(name) then                configDrop:set_options(listConfigs())                configDrop:set(name)                btn:flash("Saved")            else                btn:flash("Error")            end        end,    })    configDrop = configGroup:create_dropdown("settings_cfg_select", {        title = "Config",        options = listConfigs(),    })    configGroup:create_button({        title = "Load",        callback = function(btn)            local name = configDrop:get()            if not name then btn:flash("Select config") return end            btn:flash(loadConfig(name) and "Loaded" or "Not found")        end,    })    local refreshHotkeys    if IS_PC then        local hotkeyGroup = Settings:create_group("Hotkeys", "left")        local labelToFlag = {}        local funcDrop, funcKey        hotkeyGroup:create_keybind("settings_hk_menu", {            title = "Menu Key",            default = TOGGLE_KEY,            required = true,            callback = function(key)                if not key then return end                TOGGLE_KEY = key                saved.hotkeys.menu = key.Name                writeMain()            end,        })        local function currentFlag()            return funcDrop and labelToFlag[funcDrop:get()] or nil        end        local function syncKey()            if not funcKey then return end            local flag = currentFlag()            funcKey:set(flag and keyFromName(saved.hotkeys.binds[flag]) or nil)        end        funcDrop = hotkeyGroup:create_dropdown("settings_hk_func", {            title = "Function",            options = {},            callback = function() syncKey() end,        })        funcKey = hotkeyGroup:create_keybind("settings_hk_key", {            title = "Key",            callback = function(key)                local flag = currentFlag()                if not flag then return end                if key then                    for f, n in pairs(saved.hotkeys.binds) do                        if f ~= flag and n == key.Name then saved.hotkeys.binds[f] = nil end                    end                    saved.hotkeys.binds[flag] = key.Name                else                    saved.hotkeys.binds[flag] = nil                end                writeMain()            end,        })        refreshHotkeys = function()            local counts = {}            for _, e in ipairs(hotkeyEntries) do counts[e.title] = (counts[e.title] or 0) + 1 end            table.clear(labelToFlag)            local labels = {}            for _, e in ipairs(hotkeyEntries) do                local label = counts[e.title] > 1 and (e.title .. " (" .. e.group .. ")") or e.title                labels[#labels + 1] = label                labelToFlag[label] = e.flag            end            funcDrop:set_options(labels)            syncKey()        end        bind(UserInputService.InputBegan, function(input, processed)            if processed or listening then return end            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end            if input.KeyCode == TOGGLE_KEY then return end            for flag, name in pairs(saved.hotkeys.binds) do                if input.KeyCode.Name == name then                    local obj = registry[flag]                    if obj and obj.get then obj:set(not obj:get()) end                end            end        end)    end    local UI = {}    function UI:create_category()        return Category    end    function UI:finalize()        if refreshHotkeys then pcall(refreshHotkeys) end        gui.Enabled = true    end    function UI:on_shutdown(fn)        shutdownHooks[#shutdownHooks + 1] = fn    end    function UI:destroy()        for _, c in ipairs(conns) do c:Disconnect() end        gui:Destroy()    end    return UI
end)()


-- ============================================================
--  SURF HUD: скорость, угол, стрелка к цели, стадии, сплиты, PB
--  Ничего не шлёт на сервер и не трогает физику игры: только читает позицию.
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

pcall(function() if getgenv and getgenv().__SURFHUD then getgenv().__SURFHUD() end end)

local RED, GREEN = Color3.fromRGB(255, 70, 90), Color3.fromRGB(90, 235, 150)
local S = { show = true, arrow = true, splits = true, zones = false, pos = "Top", units = "u/s", scale = 100, opac = 30, line = "Best", lineLen = 30 }
local alive = true
print("[SurfHUD] v2: route line, PB path")
local conns = {}

-- ---------- константы из конфига игры (только чтение) ----------
local UPS, cfgKeys = 1, {}
pcall(function()
    local cfg = require(RS:WaitForChild("Surf", 5):WaitForChild("Config", 5))
    if type(cfg.UNITS_PER_STUD) == "number" and cfg.UNITS_PER_STUD > 0 then UPS = cfg.UNITS_PER_STUD end
    for k, v in pairs(cfg) do
        if type(v) ~= "table" and type(v) ~= "function" then cfgKeys[#cfgKeys + 1] = tostring(k) .. " = " .. tostring(v) end
    end
    table.sort(cfgKeys)
end)

-- ---------- PB ----------
local PB_DIR, PB_FILE = "BB_SurfHUD", "BB_SurfHUD/pb.json"
local pbAll = {}
pcall(function()
    if isfile and isfile(PB_FILE) then
        local d = HttpService:JSONDecode(readfile(PB_FILE))
        if type(d) == "table" then pbAll = d end
    end
end)
local function savePB()
    pcall(function()
        if makefolder and isfolder and not isfolder(PB_DIR) then makefolder(PB_DIR) end
        writefile(PB_FILE, HttpService:JSONEncode(pbAll))
    end)
end

-- ---------- GUI ----------
local function mk(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end
local function mount(g)
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui and pcall(function() g.Parent = hui end) and g.Parent then return end
    if pcall(function() g.Parent = game:GetService("CoreGui") end) and g.Parent then return end
    g.Parent = lp:WaitForChild("PlayerGui")
end

local hud = mk("ScreenGui", { Name = "SurfHUD", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 50,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
mount(hud)
local zonesFolder = mk("Folder", { Name = "SurfHUDZones" }, hud.Parent)

local panel = mk("Frame", { Size = UDim2.fromOffset(268, 108), BackgroundColor3 = Color3.fromRGB(8, 8, 10),
    BackgroundTransparency = 0.3, BorderSizePixel = 0, Active = false }, hud)
mk("UICorner", { CornerRadius = UDim.new(0, 12) }, panel)
mk("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.88, Thickness = 1 }, panel)
local uiScale = mk("UIScale", { Scale = 1 }, panel)

local arrowHolder = mk("Frame", { Size = UDim2.fromOffset(64, 64), Position = UDim2.fromOffset(12, 22),
    BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93, BorderSizePixel = 0 }, panel)
mk("UICorner", { CornerRadius = UDim.new(1, 0) }, arrowHolder)
mk("UIStroke", { Color = RED, Transparency = 0.5, Thickness = 1.5 }, arrowHolder)
local arrow = mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "▲",
    Font = Enum.Font.GothamBlack, TextSize = 30, TextColor3 = RED }, arrowHolder)

local speedLbl = mk("TextLabel", { Position = UDim2.fromOffset(88, 6), Size = UDim2.fromOffset(170, 36),
    BackgroundTransparency = 1, Text = "0", RichText = true, Font = Enum.Font.GothamBlack, TextSize = 30,
    TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left }, panel)
local infoLbl = mk("TextLabel", { Position = UDim2.fromOffset(88, 44), Size = UDim2.fromOffset(172, 58),
    BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamMedium, TextSize = 12, RichText = true,
    TextColor3 = Color3.fromRGB(200, 200, 208), TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top }, panel)
local splitLbl = mk("TextLabel", { Position = UDim2.fromOffset(14, 108), Size = UDim2.fromOffset(240, 72),
    BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 12, RichText = true,
    TextColor3 = Color3.fromRGB(200, 200, 208), TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top }, panel)

local function applyLayout()
    uiScale.Scale = S.scale / 100
    panel.BackgroundTransparency = S.opac / 100
    splitLbl.Visible = S.splits
    panel.Size = UDim2.fromOffset(268, S.splits and 184 or 108)
    arrowHolder.Visible = S.arrow
    hud.Enabled = S.show
    if S.pos == "Left" then
        panel.AnchorPoint, panel.Position = Vector2.new(0, 0), UDim2.new(0, 12, 0, 60)
    elseif S.pos == "Right" then
        panel.AnchorPoint, panel.Position = Vector2.new(1, 0), UDim2.new(1, -12, 0, 60)
    elseif S.pos == "Bottom" then
        panel.AnchorPoint, panel.Position = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -90)
    else
        panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 60)
    end
end

-- ---------- карта: триггеры ----------
local stages, order, finish, mapKey = {}, {}, nil, "?"
local function scan()
    stages, order, finish, mapKey = {}, {}, nil, "?"
    local map = workspace:FindFirstChild("SurfMap")
    if not map then return end
    for _, v in ipairs(map:GetDescendants()) do
        if v:IsA("BasePart") then
            local t = v:GetAttribute("Trigger")
            if t == "Stage" then
                local n = v:GetAttribute("Stage")
                if type(n) == "number" then stages[n] = v end
            elseif t == "Finish" then
                finish = v
            end
        end
    end
    for n in pairs(stages) do order[#order + 1] = n end
    table.sort(order)
    if order[1] then mapKey = (stages[order[1]].Parent and stages[order[1]].Parent.Name or "?") end
end
local function nextStage(cur)
    for _, n in ipairs(order) do
        if n > cur then return n end
    end
    return nil
end

local function drawZones()
    for _, c in ipairs(zonesFolder:GetChildren()) do
        if c.Name == "Zone" then c:Destroy() end
    end
    if not S.zones then return end
    local function box(part, col)
        if part.Size.Magnitude > 600 then return end
        mk("BoxHandleAdornment", { Name = "Zone", Adornee = part, Size = part.Size, Color3 = col, Transparency = 0.78,
            AlwaysOnTop = true, ZIndex = 1 }, zonesFolder)
    end
    for _, p in pairs(stages) do box(p, RED) end
    if finish then box(finish, GREEN) end
end

-- ---------- линия маршрута ----------
local curPts, pool, lastIdx = {}, {}, 1
local function buildPath()
    curPts, lastIdx = {}, 1
    if S.line == "Off" then return end
    local pb = pbAll[mapKey]
    if S.line == "Best" and pb and type(pb.path) == "table" and #pb.path >= 6 then
        for i = 1, #pb.path - 2, 3 do
            curPts[#curPts + 1] = Vector3.new(pb.path[i], pb.path[i + 1], pb.path[i + 2])
        end
        return
    end
    for _, n in ipairs(order) do curPts[#curPts + 1] = stages[n].Position end
    if finish then curPts[#curPts + 1] = finish.Position end
end
local function getSeg(i)
    local a = pool[i]
    if not a then
        a = Instance.new("LineHandleAdornment")
        a.Adornee = workspace.Terrain
        a.Thickness = 4
        a.AlwaysOnTop = true
        a.ZIndex = 2
        a.Transparency = 0.25
        a.Color3 = Color3.fromRGB(255, 70, 90)
        a.Visible = false
        a.Parent = zonesFolder
        pool[i] = a
    end
    return a
end
local function updateLine(pos)
    local n = #curPts
    if n < 2 or S.line == "Off" then
        for _, a in ipairs(pool) do a.Visible = false end
        return
    end
    -- ближайшая точка (окно вокруг прошлой позиции, потом полный поиск)
    local best, bd = lastIdx, math.huge
    local from, to = math.max(1, lastIdx - 15), math.min(n, lastIdx + 40)
    for i = from, to do
        local d = (curPts[i] - pos).Magnitude
        if d < bd then best, bd = i, d end
    end
    if bd > 120 then
        for i = 1, n do
            local d = (curPts[i] - pos).Magnitude
            if d < bd then best, bd = i, d end
        end
    end
    lastIdx = best
    local shown = 0
    for k = 0, S.lineLen - 1 do
        local i = best + k
        if i >= n then break end
        local a, b = curPts[i], curPts[i + 1]
        local seg = getSeg(k + 1)
        local len = (b - a).Magnitude
        if len > 0.01 then
            seg.CFrame = CFrame.lookAt(a, b)
            seg.Length = len
            seg.Visible = true
            shown = k + 1
        else
            seg.Visible = false
        end
    end
    for i = shown + 1, #pool do pool[i].Visible = false end
end

-- ---------- состояние забега ----------
local running, armed, finished = false, false, false
local cur, t0, total = 0, 0, 0
local splitsCur, lastDelta, lastDeltaStage = {}, nil, nil
local peak, gain, lastSpd = 0, 0, 0
local vel, lastPos = Vector3.zero, nil
local runPath, lastRec = {}, 0

local function resetRun()
    running, armed, finished = false, false, false
    cur, t0, total = 0, 0, 0
    splitsCur, lastDelta, lastDeltaStage = {}, nil, nil
    peak = 0
    runPath, lastRec = {}, 0
end

local function fmt(t)
    return string.format("%d:%04.1f", math.floor(t / 60), t % 60)
end
local function colorize(hex, s) return '<font color="' .. hex .. '">' .. s .. "</font>" end
local function deltaStr(d)
    if not d then return "" end
    return colorize(d <= 0 and "#5aeb96" or "#ff465a", string.format("%+.2f", d))
end

-- сегмент (прошлая позиция -> текущая) против коробки триггера, чтобы не пролетать зону между кадрами
local function segHit(part, a, b)
    local cf = part.CFrame
    local p0, p1 = cf:PointToObjectSpace(a), cf:PointToObjectSpace(b)
    local h = part.Size / 2 + Vector3.new(1, 2, 1)
    local d = p1 - p0
    local tmin, tmax = 0, 1
    for _, ax in ipairs({ "X", "Y", "Z" }) do
        local o, dd, hh = p0[ax], d[ax], h[ax]
        if math.abs(dd) < 1e-6 then
            if math.abs(o) > hh then return false end
        else
            local t1, t2 = (-hh - o) / dd, (hh - o) / dd
            if t1 > t2 then t1, t2 = t2, t1 end
            if t1 > tmin then tmin = t1 end
            if t2 < tmax then tmax = t2 end
            if tmin > tmax then return false end
        end
    end
    return true
end
local function insideBox(part, pos)
    local rel = part.CFrame:PointToObjectSpace(pos)
    local h = part.Size / 2 + Vector3.new(1, 3, 1)
    return math.abs(rel.X) <= h.X and math.abs(rel.Y) <= h.Y and math.abs(rel.Z) <= h.Z
end

local function onFinish()
    running, finished = false, true
    total = os.clock() - t0
    local pb = pbAll[mapKey]
    if pb and pb.total then lastDelta, lastDeltaStage = total - pb.total, "FIN" end
    if not pb or not pb.total or total < pb.total then
        local sp = {}
        for n, tt in pairs(splitsCur) do sp[tostring(n)] = tt end
        local flat, last = {}, nil
        for _, v in ipairs(runPath) do
            if not last or (v - last).Magnitude >= 20 then
                flat[#flat + 1] = math.floor(v.X * 10 + 0.5) / 10
                flat[#flat + 1] = math.floor(v.Y * 10 + 0.5) / 10
                flat[#flat + 1] = math.floor(v.Z * 10 + 0.5) / 10
                last = v
            end
        end
        pbAll[mapKey] = { total = total, splits = sp, path = flat }
        savePB()
        buildPath()
    end
end

-- ---------- главный цикл ----------
local acc, acc2 = 0, 0
local infoMap, infoStage, infoPB
local function pbText()
    local pb = pbAll[mapKey]
    return (pb and pb.total) and fmt(pb.total) or "—"
end

conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
    local char = lp.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then lastPos = nil return end
    local pos = root.Position
    local cam = workspace.CurrentCamera
    local tele = lastPos ~= nil and (pos - lastPos).Magnitude > 150
    if lastPos and dt > 0 and not tele then vel = (pos - lastPos) / dt end

    local hv = Vector3.new(vel.X, 0, vel.Z)
    local spd = hv.Magnitude
    if dt > 0 then gain = gain + (((spd - lastSpd) / dt) - gain) * 0.08 end
    lastSpd = spd
    if spd > peak then peak = spd end

    -- логика забега (только на карте с финишем)
    local raceMap = finish ~= nil and #order >= 2
    if raceMap then
        local function hit(part)
            if not part then return false end
            if lastPos and not tele then return segHit(part, lastPos, pos) end
            return insideBox(part, pos)
        end
        local first = stages[order[1]]
        if hit(first) then
            if running or finished or cur > 0 then resetRun() end
            armed = true
        elseif armed then
            armed, running, finished = false, true, false
            t0, cur = os.clock(), order[1]
        end
        if running then
            local nxt = nextStage(cur)
            if nxt and hit(stages[nxt]) then
                cur = nxt
                local tt = os.clock() - t0
                splitsCur[cur] = tt
                local pb = pbAll[mapKey]
                local ref = pb and pb.splits and pb.splits[tostring(cur)]
                lastDelta, lastDeltaStage = ref and (tt - ref) or nil, cur
            end
            if hit(finish) and cur >= order[#order] then onFinish() end
        end
    end
    if running and os.clock() - lastRec >= 0.1 then
        lastRec = os.clock()
        runPath[#runPath + 1] = pos
    end
    lastPos = pos

    -- UI обновляем ~15 раз в секунду
    acc = acc + dt
    if acc < 0.066 then return end
    acc = 0
    updateLine(pos)

    local m = (S.units == "u/s") and UPS or 1
    speedLbl.Text = string.format("%d  <font size='12'>%s</font>", math.floor(spd * m + 0.5), S.units)

    local ang = ""
    if spd > 8 then
        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if look.Magnitude > 0.01 then
            look = look.Unit
            local dir = hv.Unit
            local a = math.deg(math.acos(math.clamp(look:Dot(dir), -1, 1)))
            if look:Cross(dir).Y < 0 then a = -a end
            ang = string.format("%+.0f°", a)
        end
    end

    local lines = {}
    local target
    if raceMap then
        local nxt = nextStage(running and cur or order[1])
        target = (not finished) and ((nxt and stages[nxt]) or finish) or nil
        local dist = target and (target.Position - pos).Magnitude or 0
        lines[1] = string.format("Stage <b>%d</b>/%d  ·  <b>%d</b> st", math.max(cur, 1), order[#order], math.floor(dist + 0.5))
    else
        lines[1] = "Lobby / нет забега"
    end
    lines[2] = string.format("Angle <b>%s</b>  ·  Gain <b>%+d</b>", ang ~= "" and ang or "—", math.floor(gain * m + 0.5))
    if raceMap then
        local tnow = running and (os.clock() - t0) or (finished and total or 0)
        lines[3] = string.format("≈ <b>%s</b>  %s  ·  PB %s", fmt(tnow), deltaStr(lastDelta), pbText())
    else
        lines[3] = string.format("Peak <b>%d</b> %s", math.floor(peak * m + 0.5), S.units)
    end
    infoLbl.Text = table.concat(lines, "\n")

    if target and S.arrow then
        local rel = cam.CFrame:VectorToObjectSpace(target.Position - pos)
        arrow.Rotation = math.deg(math.atan2(rel.X, -rel.Z))
        arrow.TextColor3 = (target == finish) and GREEN or RED
        arrow.Visible = true
    else
        arrow.Visible = false
    end

    if S.splits then
        local rows, ids = {}, {}
        for n in pairs(splitsCur) do ids[#ids + 1] = n end
        table.sort(ids)
        local pb = pbAll[mapKey]
        local from = math.max(1, #ids - 4)
        for i = from, #ids do
            local n = ids[i]
            local ref = pb and pb.splits and pb.splits[tostring(n)]
            rows[#rows + 1] = string.format("S%-3d %s  %s", n, fmt(splitsCur[n]), ref and deltaStr(splitsCur[n] - ref) or "")
        end
        if finished then
            rows[#rows + 1] = string.format("FIN  %s  %s", fmt(total), (lastDeltaStage == "FIN") and deltaStr(lastDelta) or "")
        end
        splitLbl.Text = table.concat(rows, "\n")
    end

    acc2 = acc2 + 0.066
    if acc2 > 0.25 and infoMap then
        acc2 = 0
        infoMap:set(raceMap and mapKey:gsub("^SurfTriggers_", "") or "Lobby")
        infoStage:set(raceMap and (math.max(cur, 1) .. "/" .. order[#order]) or "-")
        infoPB:set(pbText())
    end
end)

-- пересканируем карту, когда меняется состав SurfMap
task.spawn(function()
    local sig
    while alive do
        local map = workspace:FindFirstChild("SurfMap")
        local parts = {}
        if map then for _, c in ipairs(map:GetChildren()) do parts[#parts + 1] = c.Name end end
        local s = table.concat(parts, "|")
        if s ~= sig then
            sig = s
            scan()
            resetRun()
            drawZones()
            buildPath()
        end
        task.wait(0.75)
    end
end)

-- ---------- меню (каркас UI) ----------
local Category = UI:create_category()

local tabHud = Category:create_tab("HUD")
local gShow = tabHud:create_group("Display", "left")
gShow:create_toggle("hud_show", { title = "Show HUD", default = true, callback = function(v) S.show = v applyLayout() end })
gShow:create_toggle("hud_arrow", { title = "Arrow", default = true, callback = function(v) S.arrow = v applyLayout() end })
gShow:create_toggle("hud_splits", { title = "Splits", default = true, callback = function(v) S.splits = v applyLayout() end })
gShow:create_toggle("hud_zones", { title = "Show zones", default = false, callback = function(v) S.zones = v drawZones() end })
gShow:create_dropdown("hud_pos", { title = "Position", options = { "Top", "Left", "Right", "Bottom" }, default = "Top",
    callback = function(v) S.pos = v applyLayout() end })
gShow:create_dropdown("hud_units", { title = "Units", options = { "u/s", "studs/s" }, default = "u/s",
    callback = function(v) S.units = v end })

local gStyle = tabHud:create_group("Style", "right")
gStyle:create_slider("hud_scale", { title = "Scale", minimum = 60, maximum = 160, default = 100, rounding = true,
    callback = function(v) S.scale = v applyLayout() end })
gStyle:create_slider("hud_opac", { title = "Transparency", minimum = 0, maximum = 90, default = 30, rounding = true,
    callback = function(v) S.opac = v applyLayout() end })
gStyle:create_dropdown("hud_line", { title = "Route line", options = { "Best", "Stages", "Off" }, default = "Best",
    callback = function(v) S.line = v buildPath() end })
gStyle:create_slider("hud_linelen", { title = "Line length", minimum = 5, maximum = 60, default = 30, rounding = true,
    callback = function(v) S.lineLen = v end })
gStyle:create_button({ title = "Reset run", callback = function(btn) resetRun() btn:flash("Done") end })
gStyle:create_button({ title = "Reset PB (map)", callback = function(btn)
    pbAll[mapKey] = nil savePB() lastDelta = nil btn:flash("Cleared")
end })

local tabInfo = Category:create_tab("Info")
local gRun = tabInfo:create_group("Run", "left")
infoMap = gRun:create_info("info_map", { title = "Map", value = "-" })
infoStage = gRun:create_info("info_stage", { title = "Stage", value = "-" })
infoPB = gRun:create_info("info_pb", { title = "PB", value = "—" })
local gDbg = tabInfo:create_group("Debug", "right")
gDbg:create_button({ title = "Copy game Config", callback = function(btn)
    if setclipboard and #cfgKeys > 0 then setclipboard(table.concat(cfgKeys, "\n")) btn:flash("Copied") else btn:flash("No config") end
end })
gDbg:create_button({ title = "Rescan map", callback = function(btn) scan() drawZones() buildPath() btn:flash(#order .. " stages") end })

local function cleanup()
    alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() hud:Destroy() end)
    pcall(function() zonesFolder:Destroy() end)
end
UI:on_shutdown(cleanup)
pcall(function() if getgenv then getgenv().__SURFHUD = cleanup end end)

applyLayout()
UI:finalize()

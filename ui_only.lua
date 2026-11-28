local UI = (function()    local cr = cloneref or function(x) return x end    local TweenService = cr(game:GetService( "TweenService "))    local UserInputService = cr(game:GetService( "UserInputService "))    local HttpService = cr(game:GetService( "HttpService "))    local Players = cr(game:GetService( "Players "))    if not game:IsLoaded() then game.Loaded:Wait() end    local C = {        Bg = Color3.fromRGB(15, 15, 17),        Card = Color3.fromRGB(24, 24, 27),        Accent = Color3.fr omRGB(255, 255, 255),        Muted = Color3.fromRGB(160, 160, 165),        On = Color3.fromRGB(255, 255, 255),        Off = Color3.fromRGB(55, 55, 58),    }    local IS_PC = not Us erInputService.TouchEnabled    local listening = false    local hotkeyEntries = {}    local shutdownHooks = {}    local ROW_H, TAB_H, TAB_GAP, TOP_H, SIDE_W, FLOAT_SIZE = 26, 28, 2 , 34, 96, 46    local TOGGLE_KEY = Enum.KeyCode.RightShift    local CONFIG_FOLDER =  "BB_FckCM "    local CONFIG_FILE = CONFIG_FOLDER ..  "/config.json "    local ICON_URLS = {        player =  "https://img.icons8.com/material-rounded/24/ffffff/user.png ",        settings =  "https://img.icons8.com/material-rounded/24/ffffff/settings.png ",        brand_logo =  "https://raw.githubusercontent.com/genjutsu-one/sakuramenu/main/file_000000001c7481f48fc3b980f109afe6.png ",        floating_button =  "https://raw.githubusercontent.com/genjutsu-one/sakuramenu/main/file_0000000001308210b2a1abcfd640b720.png ",    }    local assetCache = {}    local function getCachedAsset(name, url)        local setter = getcustomasset or getsynasset        if not setter or not writefile or not game.H ttpGet then return nil end        if assetCache[name] then return assetCache[name] end        local folder = CONFIG_FOLDER ..  "/assets "        local path = folder ..  "/ " .. name ..  ".png "        pcall(function()            if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end            if makefolder and isfolder and not isf older(folder) then makefolder(folder) end        end)        local exists = false        if isfile then            local ok, result = pcall(isfile, path)            exists = ok and  result        end        if not exists then            local ok, data = pcall(function() return game:HttpGet(url) end)            if not ok or type(data) ~=  "string " then return nil end            local a, b, c, d = string.byte(data, 1, 4)            if a ~= 137 or b ~= 80 or c ~= 78 or d ~= 71 then return nil end            if not pcall(writ efile, path, data) then return nil end        end        local ok, asset = pcall(setter, path)        if ok then            assetCache[name] = asset            return asset         end        return nil    end    local saved = {}    pcall(function()        if isfile and isfile(CONFIG_FILE) then            local decoded = HttpService:JSONDecode(readfile(CONFIG _FILE))            if type(decoded) ==  "table " then saved = decoded end        end    end)    if type(saved.controls) ~=  "table " then saved.controls = {} end    if type(saved.hotkeys) ~=  "table " then saved.hotkeys = {} end    if type(saved.hotkeys.binds) ~=  "table " then saved.hotkeys.binds = {} end    local function keyFromName(n)        if type(n) ~=  "string " then return nil end        local ok, k = pcall(function() return Enum.KeyCode[n] end)        return ok and k or nil    end    if IS_PC and keyFromName(saved.hotkeys.menu) then TO GGLE_KEY = keyFromName(saved.hotkeys.menu) end    local function savedValue(key, default)        local c = saved.controls[key]        return c and tonumber(c.value) or default    e nd    local saveToken = 0    local function persist(key, value)        saved.controls[key] = { value = value }        saveToken = saveToken + 1        local my = saveToken        t ask.delay(0.4, function()            if my ~= saveToken then return end            pcall(function()                if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then m akefolder(CONFIG_FOLDER) end                if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(saved)) end            end)        end)    end    local T = savedValue( "settings_menu_transparency ", 50) / 100    local SCALE = savedValue( "settings_menu_size ", 100) / 100    local conns = {}    local function bind(signal, fn)        local c = signal:Connect(fn)        conns[#conns + 1] = c        return c    end    local function corne r(radius, parent)        local c = Instance.new( "UICorner ")        c.CornerRadius = UDim.new(0, radius)        c.Parent = parent        return c    end    local function stroke(parent, color, transparency, thickness)        local s = Ins tance.new( "UIStroke ")        s.Color = color or C.Accent        s.Transparency = transparency or 0.9        s.Thickness = thickness or 1        s.Parent = parent        return s    end    local funct ion tween(obj, time, props, style, dir)        local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)         t:Play()        return t    end    local function newFrame(props, parent)        local f = Instance.new( "Frame ")        f.BackgroundColor3 = C.Bg        f.BorderSizePixel = 0        for k, v in pairs(props) do f[k] = v end        f.Parent = parent        return f    end    local function n ewLabel(props, parent)        local l = Instance.new( "TextLabel ")        l.BackgroundTransparency = 1        l.Font = Enum.Font.GothamMedium        l.TextColor3 = C.Accent        l.TextSize = 11        for k, v in pairs(props) do l[k] = v end         l.Parent = parent        return l    end    local function newButton(props, parent)        local b = Instance.new( "TextButton ")        b.BackgroundTransparency = 1        b.BorderSizePixel = 0        b.AutoButtonColor = false        b.Text =  " "        for k, v in pairs(props) do b[k] = v end        b.Parent = parent        return b    end    local function isPointer(i)        return i.UserInputType == Enum.UserInputType .MouseButton1 or i.UserInputType == Enum.UserInputType.Touch    end    local function isMove(i)        return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType  == Enum.UserInputType.Touch    end    local function fire(cb, ...)        if not cb then return end        local ok, err = pcall(cb, ...)        if not ok then warn( "FuckCM: ", err) end    end    local registry = {}    local themed = {}    local function themedFrame(obj)        themed[#themed + 1] = obj        obj.BackgroundTransparency = T        retu rn obj    end    local function drawLogo(parent, size)        local asset = getCachedAsset( "brand_logo_white ", ICON_URLS.brand_logo)        if asset then            local img = Instance.new( "ImageLabel ")            img.Size = UDim2.fromOffset(size, size)            img.BackgroundTransparency = 1            img.Image = asset            img.ScaleType = Enum.ScaleType.Fit             img.Parent = parent            corner(math.max(3, math.floor(size * 0.18)), img)            return img        end        local holder = newFrame({ Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, parent)        for i = 1, 5 do            local angle = (360 / 5) * i            local rad = math.rad(angle)            local petal = corner(siz e, newFrame({                Size = UDim2.fromOffset(size * 0.3, size * 0.46),                Position = UDim2.new(0.5, math.sin(rad) * size * 0.19, 0.5, -math.cos(rad) * size * 0. 19),                AnchorPoint = Vector2.new(0.5, 0.5),                Rotation = angle,                BackgroundColor3 = C.Accent,            }, holder))            stroke(petal .Parent, C.Accent, 0.35, 1)        end        corner(size, newFrame({            Size = UDim2.fromOffset(size * 0.24, size * 0.24),            Position = UDim2.fromScale(0.5, 0.5),             AnchorPoint = Vector2.new(0.5, 0.5),            BackgroundColor3 = C.Accent,            ZIndex = 2,        }, holder))        return holder    end    local function mak eDraggable(object, handle, onClick)        handle.Active = true        local dragging, moved, startInput, startPos = false, false, nil, nil        handle.InputBegan:Connect(functio n(input)            if not isPointer(input) then return end            dragging, moved = true, false            startInput, startPos = input.Position, object.Position        end)         bind(UserInputService.InputChanged, function(input)            if not dragging or not isMove(input) then return end            local d = input.Position - startInput             if math.abs(d.X) + math.abs(d.Y)  > 5 then moved = true end            object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)        end)        bind(UserI nputService.InputEnded, function(input)            if not dragging or not isPointer(input) then return end            dragging = false            if onClick and not moved then onCl ick() end        end)    end    local gui = Instance.new( "ScreenGui ")    gui.Name =  "FuckCMMenu "    gui.ResetOnSpawn = false    gui.IgnoreGuiInset = true    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling    gui.Enabled = false    do        local mounted = false        loca l okHui, hui = pcall(function() return gethui and gethui() end)        if okHui and hui then            mounted = pcall(function() gui.Parent = hui end) and gui.Parent ~= nil         end        if not mounted then            mounted = pcall(function() gui.Parent = cr(game:GetService( "CoreGui ")) end) and gui.Parent ~= nil        end        if not mounted then            gui.Parent = Players.LocalPlayer:WaitForChild( "PlayerGui ")        end        for _, g in ipairs(gui.Parent:GetChildren()) do            if g ~= gui and g.Name ==  "FuckCMMenu " then g:Destroy() end        end    end    local function fullSize()        local cam = workspace.CurrentCamera        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720 )        local w = math.clamp(vp.X * 0.52, 400, 520) * SCALE        local h = math.clamp(vp.Y * 0.66, 250, 330) * SCALE        return UDim2.fromOffset(math.min(w, vp.X - 16), math. min(h, vp.Y - 16))    end    local FULL = fullSize()    local Main = newFrame({        Name =  "MainFrame ",        AnchorPoint = Vector2.new(0.5, 0.5),        Position = UDim2.fromScale(0.5, 0.5),        Size = FULL,        BackgroundTransparency = T,        ClipsDescendants = true,         Active = true,    }, gui)    corner(12, Main)    stroke(Main, C.Accent, 0.88, 1)    local TopBar = newFrame({        Name =  "TopBar ",        Size = UDim2.new(1, 0, 0, TOP_H),        BackgroundTransparency = 1,    }, Main)    local function trafficLight(x, color)        local b = newButton({            Size = U Dim2.fromOffset(13, 13),            Position = UDim2.new(0, x, 0.5, 0),            AnchorPoint = Vector2.new(0, 0.5),            BackgroundTransparency = 0,            BackgroundCo lor3 = color,            ZIndex = 5,        }, TopBar)        corner(7, b)        local glyph = newLabel({            Size = UDim2.fromScale(1, 1),            Font = Enum.Font.Goth amBold,            TextSize = 11,            TextColor3 = Color3.fromRGB(60, 20, 18),            TextTransparency = 1,            ZIndex = 6,        }, b)        return b, glyph     end    local btnClose, glyphClose = trafficLight(12, Color3.fromRGB(255, 95, 86))    local btnMin, glyphMin = trafficLight(31, Color3.fromRGB(254, 188, 46))    glyphClose.Text =  "× "    glyphMin.Text =  "− "    local function showGlyphs(v)        glyphClose.TextTransparency = v and 0 or 1        glyphMin.TextTransparency = v and 0 or 1    end    for _, b in ipairs({ btnClose, btnMin  }) do        b.MouseEnter:Connect(function() showGlyphs(true) end)        b.MouseLeave:Connect(function() showGlyphs(false) end)    end    local logoHolder = newFrame({        Size  = UDim2.fromOffset(22, 22),        Position = UDim2.new(0, 58, 0.5, 0),        AnchorPoint = Vector2.new(0, 0.5),        BackgroundTransparency = 1,    }, TopBar)    drawLogo(logo Holder, 22)    local title = newLabel({        Text =  "FuckCM ",        Position = UDim2.new(0, 86, 0, 0),        Size = UDim2.new(0, 100, 1, 0),        TextXAlignment = Enum.TextXAlignment.Left,        Font = Enum.Font.GothamBold,        Tex tSize = 15,    }, TopBar)    local grad = Instance.new( "UIGradient ")    grad.Color = ColorSequence.new({        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 82, 145)),        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(255, 195, 225)),         ColorSequenceKeypoint.new(1, Color3.fromRGB(174, 92, 255)),    })    grad.Parent = title    newFrame({        Size = UDim2.new(1, 0, 0, 1),        Position = UDim2.new(0, 0, 1,  0),        BackgroundColor3 = C.Accent,        BackgroundTransparency = 0.9,    }, TopBar)    makeDraggable(Main, TopBar)    local Body = newFrame({        Name =  "Body ",        Size = UDim2.new(1, 0, 1, -TOP_H),        Position = UDim2.new(0, 0, 0, TOP_H),        BackgroundTransparency = 1,    }, Main)    local Sidebar = newFrame({        Name = "Sidebar ",        Size = UDim2.new(0, SIDE_W, 1, 0),        BackgroundTransparency = 1,    }, Body)    newFrame({        Size = UDim2.new(0, 1, 1, 0),        Position = UDim2.new(1, 0, 0,  0),        BackgroundColor3 = C.Accent,        BackgroundTransparency = 0.9,    }, Sidebar)    local TabList = Instance.new( "ScrollingFrame ")    TabList.Name =  "TabList "    TabList.Size = UDim2.new(1, -12, 1, -16)    TabList.Position = UDim2.new(0, 6, 0, 8)    TabList.BackgroundTransparency = 1    TabList.BorderSizePixel = 0    TabList.ScrollBarT hickness = 0    TabList.CanvasSize = UDim2.new()    TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y    TabList.ScrollingDirection = Enum.ScrollingDirection.Y    TabList.Parent =  Sidebar    local Selector = themedFrame(newFrame({        Name =  "Selector ",        Size = UDim2.new(1, 0, 0, TAB_H),        BackgroundColor3 = C.Card,        ZIndex = 0,        Visible = false,    }, TabList))    corner(8, Selector)    local Content = n ewFrame({        Name =  "Content ",        Size = UDim2.new(1, -SIDE_W, 1, 0),        Position = UDim2.new(0, SIDE_W, 0, 0),        BackgroundTransparency = 1,    }, Body)    local tabs = {}    local firstSelected  = false    local activeTab    local function layoutTabs()        local i = 0        for _, pinned in ipairs({ false, true }) do            for _, t in ipairs(tabs) do                 if t.pinned == pinned then                    i = i + 1                    t.pos = UDim2.new(0, 0, 0, (i - 1) * (TAB_H + TAB_GAP))                    t.btn.Position = t.pos                 end            end        end        if activeTab then Selector.Position = activeTab.pos end    end    local function selectTab(tab, instant)        activeTab = tab         for _, t in ipairs(tabs) do            local on = t == tab            t.page.Visible = on            if t.lock then t.lock.Visible = on end            tween(t.label, 0.2, { Text Color3 = on and C.Accent or C.Muted })            if t.icon then tween(t.icon, 0.2, { ImageColor3 = on and C.Accent or C.Muted }) end        end        Selector.Visible = true         tween(Selector, instant and 0 or 0.25, { Position = tab.pos })    end    local Float    local visible = true    local function setVisible(v)        if v == visible then return e nd        visible = v        if v then            Main.Visible = true            Main.Size = UDim2.fromOffset(0, 0)            Main.BackgroundTransparency = 1            tween(Main , 0.4, { Size = FULL, BackgroundTransparency = T }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)        else            local t = tween(Main, 0.3, { Size = UDim2.fromOffset(0,  0), BackgroundTransparency = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)            t.Completed:Connect(function()                if not visible then Main.Visible = false  end            end)        end        if Float then Float.Visible = (not v) and not IS_PC end    end    Float = newButton({        Name =  "FloatBtn ",        Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),        Position = UDim2.fromOffset(70, 230),        AnchorPoint = Vector2.new(0.5, 0.5),        BackgroundTransparency =  0,        BackgroundColor3 = Color3.fromRGB(8, 8, 10),        Visible = false,        ZIndex = 80,    }, gui)    corner(FLOAT_SIZE, Float)    stroke(Float, C.Accent, 0.35, 2)    lo cal floatingImage = getCachedAsset( "floating_button ", ICON_URLS.floating_button)    if floatingImage then        local image = Instance.new( "ImageLabel ")        image.Name =  "BrandImage "        image.Size = UDim2.fromScale(1, 1)        image.BackgroundTransparency = 1        image.Image = floatingImage        image.ScaleType = Enum.ScaleType.Fit        image.ZInd ex = 81        image.Parent = Float    else        newLabel({            Text =  "F ",            Size = UDim2.fromScale(1, 1),            Font = Enum.Font.GothamBlack,            TextSize = 20,            ZIndex = 81,        }, Float)    end    makeDraggable(Floa t, Float, function() setVisible(true) end)    btnMin.MouseButton1Click:Connect(function() setVisible(false) end)    local confirmOpen = false    local function confirmClose()         if confirmOpen then return end        confirmOpen = true        local backdrop = newButton({            Name =  "CloseConfirm ",            Size = UDim2.fromScale(1, 1),            BackgroundColor3 = Color3.fromRGB(0, 0, 0),            BackgroundTransparency = 0.5,            ZIndex = 200,        }, gui)         local card = newFrame({            AnchorPoint = Vector2.new(0.5, 0.5),            Position = UDim2.fromScale(0.5, 0.5),            Size = UDim2.fromOffset(320, 140),             BackgroundColor3 = C.Card,            ZIndex = 201,        }, backdrop)        corner(12, card)        stroke(card, C.Accent, 0.85, 1)        newLabel({            Text =  "Close menu ",            Position = UDim2.fromOffset(16, 12),            Size = UDim2.new(1, -32, 0, 22),            TextXAlignment = Enum.TextXAlignment.Left,            Font = Enum.Font.Got hamBold,            TextSize = 16,            ZIndex = 202,        }, card)        newLabel({            Text =  "Are you sure you want to close the menu? This will turn off the script. ",            Position = UDim2.fromOffset(16, 40),            Size = UDim2.new(1, -32, 0, 40),            TextXAlignment = Enum.TextXAlignment.Left,            TextYAlignment = Enu m.TextYAlignment.Top,            TextWrapped = true,            TextColor3 = C.Muted,            TextSize = 13,            ZIndex = 202,        }, card)        local function dialo gButton(text, x, bg, fg)            local b = newButton({                Text = text,                AnchorPoint = Vector2.new(0.5, 1),                Position = UDim2.new(x, 0, 1,  -14),                Size = UDim2.fromOffset(110, 30),                BackgroundTransparency = 0,                BackgroundColor3 = bg,                TextColor3 = fg,                 Font = Enum.Font.GothamBold,                TextSize = 14,                ZIndex = 202,            }, card)            corner(8, b)            return b        end        local  yes = dialogButton( "Yes ", 0.3, C.Accent, Color3.fromRGB(15, 15, 17))        local no = dialogButton( "No ", 0.7, C.Off, C.Accent)        yes.MouseButton1Click:Connect(function()            for _, obj in pairs(registry) do                if obj.get and obj.set then                    l ocal ok, v = pcall(obj.get, obj)                    if ok and v == true then pcall(obj.set, obj, false) end                end            end            for _, fn in ipairs(shutdow nHooks) do pcall(fn) end            for  , c in ipairs(conns) do c:Disconnect() end            gui:Destroy()        end)        no.MouseButton1Click:Connect(function()            backdrop:Destroy()            confirmOpen  = false        end)    end    btnClose.MouseButton1Click:Connect(confirmClose)    bind(UserInputService.InputBegan, function(input, processed)        if processed or listening then  return end        if input.KeyCode == TOGGLE_KEY then setVisible(not visible) end    end)    local function buildGroup(tab, titleText, side)        local right = side ==  "right "        local col = right and tab.right or tab.left        if right then            tab.left.Size = UDim2.new(0.5, -4, 0, 0)            tab.right.Visible = true        end         tab.count = tab.count + 1        local group = themedFrame(newFrame({            Name =  "Group ",            Size = UDim2.new(1, 0, 0, 0),            AutomaticSize = Enum.AutomaticSize.Y,            BackgroundColor3 = C.Card,            LayoutOrder = tab.count,        }, col ))        corner(8, group)        stroke(group, C.Accent, 0.9, 1)        local layout = Instance.new( "UIListLayout ")        layout.Padding = UDim.new(0, 2)        layout.SortOrder = Enum.SortOrder.LayoutOrder        layout.Parent = group        local pad = Instance.new( "UIPadding ")        pad.PaddingLeft = UDim.new(0, 8)        pad.PaddingRight = UDim.new(0, 8)        pad.PaddingBottom = UDim.new(0, 5)        pad.Parent = group        local order = 0         local function row(h)            order = order + 1            return newFrame({                Size = UDim2.new(1, 0, 0, h),                BackgroundTransparency = 1,                 LayoutOrder = order,            }, group)        end        newLabel({            Text = titleText,            Size = UDim2.new(1, 0, 0, 24),            TextXAlignment = Enum. TextXAlignment.Left,            Font = Enum.Font.GothamBold,            TextSize = 12,            LayoutOrder = 0,        }, group)        local api = {}        function api:create _toggle(flag, opts)            opts = opts or {}            local state = opts.default == true            local r = row(ROW_H)            newLabel({                Text = opts.titl e or  " ",                Size = UDim2.new(1, -38, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)             local track = newFrame({                Size = UDim2.fromOffset(30, 16),                Position = UDim2.new(1, 0, 0.5, 0),                AnchorPoint = Vector2.new(1, 0 .5),                BackgroundColor3 = state and C.On or C.Off,            }, r)            corner(8, track)            local knob = newFrame({                Size = UDim2.fromOffs et(10, 10),                AnchorPoint = Vector2.new(0, 0.5),                Position = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),                BackgroundCol or3 = C.Bg,            }, track)            corner(5, knob)            local obj = {}            function obj:set(v, silent)                state = v == true                tween(t rack, 0.18, { BackgroundColor3 = state and C.On or C.Off })                tween(knob, 0.18, { Position = state and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) })                 if not silent then fire(opts.callback, state) end            end            function obj:get() return state end            newButton({ Size = UDim2.fromScale(1, 1), ZIndex =  5 }, r).MouseButton1Click:Connect(function()                obj:set(not state)            end)            if state then fire(opts.callback, state) end            if flag then                 registry[flag] = obj                if string.sub(flag, 1, 9) ~=  "settings " then                    hotkeyEntries[#hotkeyEntries + 1] = { flag = flag, title = opts.title or flag, group = titleText }                end            end            return obj         end        function api:create_slider(flag, opts)            opts = opts or {}            local min, max = opts.minimum or 0, opts.maximum or 100            local value = o pts.default or min            local rounding = opts.rounding            local r = row(36)            newLabel({                Text = opts.title or  " ",                Size = UDim2.new(1, -40, 0, 16),                Position = UDim2.new(0, 0, 0, 2),                TextXAlignment = Enum.TextXAlignment.Left,                TextTru ncate = Enum.TextTruncate.AtEnd,            }, r)            local valueLabel = newLabel({                Size = UDim2.fromOffset(40, 16),                Position = UDim2.new(1, 0,  0, 2),                AnchorPoint = Vector2.new(1, 0),                TextXAlignment = Enum.TextXAlignment.Right,                Font = Enum.Font.GothamBold,            }, r)             local hit = newFrame({                Position = UDim2.new(0, 0, 0, 20),                Size = UDim2.new(1, 0, 0, 14),                BackgroundTransparency = 1,                 Active = true,            }, r)            local track = newFrame({                Size = UDim2.new(1, 0, 0, 6),                Position = UDim2.new(0, 0, 0.5, 0),                 AnchorPoint = Vector2.new(0, 0.5),                BackgroundColor3 = C.Off,            }, hit)            corner(3, track)            local fill = newFrame({ Size = UDim2.new(0,  0, 1, 0), BackgroundColor3 = C.On }, track)            corner(3, fill)            local handle = newFrame({                Size = UDim2.fromOffset(12, 12),                AnchorPo int = Vector2.new(0.5, 0.5),                BackgroundColor3 = C.Accent,            }, track)            corner(6, handle)            local function render()                local t  = math.clamp((value - min) / (max - min), 0, 1)                fill.Size = UDim2.new(t, 0, 1, 0)                handle.Position = UDim2.new(t, 0, 0.5, 0)                valueLabel .Text = rounding and tostring(math.floor(value + 0.5)) or string.format( "%.1f ", value)            end            local function setValue(v)                v = math.clamp(v, min, max)                if rounding then v = math.floor(v + 0.5) else v = math.floo r(v * 100 + 0.5) / 100 end                if v == value then return end                value = v                render()                fire(opts.callback, value)            end             local scroller = tab.page            local dragConn, endConn            local function update(x)                setValue(min + (max - min) * math.clamp((x - track.Absolute Position.X) / track.AbsoluteSize.X, 0, 1))            end            local function stop()                if dragConn then dragConn:Disconnect() dragConn = nil end                i f endConn then endConn:Disconnect() endConn = nil end                scroller.ScrollingEnabled = true            end            hit.InputBegan:Connect(function(input)                 if not isPointer(input) then return end                stop()                scroller.ScrollingEnabled = false                update(input.Position.X)                dragConn = U serInputService.InputChanged:Connect(function(i)                    if isMove(i) then update(i.Position.X) end                end)                endConn = UserInputService.InputEn ded:Connect(function(i)                    if isPointer(i) then stop() end                end)            end)            render()            fire(opts.callback, value)             local obj = {}            function obj:set(v) setValue(tonumber(v) or value) end            function obj:get() return value end            if flag then registry[flag] = obj end             return obj        end        function api:create_dropdown(flag, opts)            opts = opts or {}            local options = opts.options or {}            local selected =  opts.default or options[1]            local expanded = false            local openH = ROW_H            local r = row(ROW_H)            r.ClipsDescendants = true            newLabe l({                Text = opts.title or  " ",                Size = UDim2.new(1, -88, 0, ROW_H),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            },  r)            local selector = themedFrame(newButton({                Size = UDim2.fromOffset(84, 20),                Position = UDim2.new(1, 0, 0, 3),                AnchorPoint  = Vector2.new(1, 0),                BackgroundColor3 = C.Bg,                ZIndex = 2,            }, r))            corner(6, selector)            stroke(selector, C.Accent, 0.85,  1)            local selectedLabel = newLabel({                Text = tostring(selected or  "None "),                Position = UDim2.new(0, 7, 0, 0),                Size = UDim2.new(1, -22, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTru ncate = Enum.TextTruncate.AtEnd,                TextSize = 10,                ZIndex = 3,            }, selector)            local arrow = newFrame({                Size = UDim2.fr omOffset(10, 10),                Position = UDim2.new(1, -11, 0.5, 0),                AnchorPoint = Vector2.new(0.5, 0.5),                BackgroundTransparency = 1,                 ZIndex = 3,            }, selector)            for _, rot in ipairs({ 45, -45 }) do                corner(1, newFrame({                    Size = UDim2.fromOffset(6, 2),                     Position = UDim2.new(0.5, 0, 0.5, rot  > 0 and -2 or 2),                    AnchorPoint = Vector2.new(0.5, 0.5),                    Rotation = rot,                    BackgroundColor3 = C.Muted,                    ZInde x = 3,                }, arrow))            end            local list = Instance.new( "ScrollingFrame ")            list.Position = UDim2.new(0, 0, 0, ROW_H + 2)            list.BackgroundTransparency = 1            list.BorderSizePixel = 0            list.ScrollBarThickness = 2             list.ScrollBarImageColor3 = C.Accent            list.ScrollBarImageTransparency = 0.6            list.Parent = r            local lay = Instance.new( "UIListLayout ")            lay.Padding = UDim.new(0, 2)            lay.SortOrder = Enum.SortOrder.LayoutOrder            lay.Parent = list            local items = {}            local function  refresh()                for value, item in pairs(items) do                    local on = value == selected                    item.btn.BackgroundTransparency = on and T or 1                     item.label.TextColor3 = on and C.Accent or C.Muted                end                selectedLabel.Text = tostring(selected or  "None ")            end            local function collapse()                expanded = false                tween(r, 0.18, { Size = UDim2.new(1, 0, 0, ROW_H) })                tween(arro w, 0.18, { Rotation = 0 })            end            local function build()                for _, child in ipairs(list:GetChildren()) do                    if child:IsA( "GuiButton ") then child:Destroy() end                end                items = {}                local shown = math.min(#options, 5)                openH = ROW_H + 4 + shown * 24                 list.Size = UDim2.new(1, 0, 0, shown * 24)                list.CanvasSize = UDim2.new(0, 0, 0, #options * 24)                for i, value in ipairs(options) do                     local btn = newButton({                        Size = UDim2.new(1, -6, 0, 22),                        BackgroundTransparency = 1,                        BackgroundColor3 = C.Bg ,                        LayoutOrder = i,                    }, list)                    corner(6, btn)                    local label = newLabel({                        Text = to string(value),                        Position = UDim2.new(0, 8, 0, 0),                        Size = UDim2.new(1, -16, 1, 0),                        TextXAlignment = Enum.TextXAli gnment.Left,                        TextTruncate = Enum.TextTruncate.AtEnd,                        TextColor3 = C.Muted,                    }, btn)                    items[value]  = { btn = btn, label = label }                    btn.MouseButton1Click:Connect(function()                        selected = value                        refresh()                         collapse()                        fire(opts.callback, value)                    end)                end                refresh()                if expanded then r.Size = UDi m2.new(1, 0, 0, openH) end            end            selector.MouseButton1Click:Connect(function()                expanded = not expanded                tween(r, 0.18, { Size = UDi m2.new(1, 0, 0, expanded and openH or ROW_H) })                tween(arrow, 0.18, { Rotation = expanded and 90 or 0 })            end)            build()            if selected ~=  nil then fire(opts.callback, selected) end            local obj = {}            function obj:set(v)                if items[v] then                    selected = v                     refresh()                    fire(opts.callback, v)                end            end            function obj:get() return selected end            function obj:set_options(newOp tions)                options = newOptions or {}                local found = false                for _, v in ipairs(options) do                    if v == selected then found = t rue end                end                if not found then selected = options[1] end                build()            end            if flag then registry[flag] = obj end             return obj        end        function api:create_info(flag, opts)            opts = opts or {}            local r = row(ROW_H)            newLabel({                Text = opts. title or  " ",                Size = UDim2.new(1, -64, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)             local valueLabel = newLabel({                Text = tostring(opts.value or  " "),                Size = UDim2.fromOffset(64, ROW_H),                Position = UDim2.new(1, 0, 0, 0),                AnchorPoint = Vector2.new(1, 0),                TextXAlignmen t = Enum.TextXAlignment.Right,                Font = Enum.Font.GothamBold,            }, r)            local obj = {}            function obj:set(v) valueLabel.Text = tostring(v) e nd            return obj        end        function api:create_button(opts)            opts = opts or {}            local r = row(ROW_H)            local btn = themedFrame(newButto n({                Size = UDim2.new(1, 0, 0, 22),                Position = UDim2.new(0, 0, 0.5, 0),                AnchorPoint = Vector2.new(0, 0.5),                BackgroundColo r3 = C.Bg,            }, r))            corner(6, btn)            stroke(btn, C.Accent, 0.85, 1)            local label = newLabel({                Text = opts.title or  " ",                Size = UDim2.fromScale(1, 1),                Font = Enum.Font.GothamBold,            }, btn)            local token = 0            local obj = {}            funct ion obj:flash(text)                token = token + 1                local my = token                label.Text = text                task.delay(1, function()                    if  my == token then label.Text = opts.title or  " " end                end)            end            btn.MouseButton1Click:Connect(function() fire(opts.callback, obj) end)            return obj        end        function api:crea te_input(flag, opts)            opts = opts or {}            local r = row(ROW_H)            newLabel({                Text = opts.title or  " ",                Size = UDim2.new(1, -92, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)             local box = Instance.new( "TextBox ")            box.Size = UDim2.fromOffset(84, 20)            box.Position = UDim2.new(1, 0, 0.5, 0)            box.AnchorPoint = Vector2.new(1, 0.5)            box.BackgroundColor3  = C.Bg            box.BorderSizePixel = 0            box.TextColor3 = C.Accent            box.PlaceholderText = opts.placeholder or  " "            box.PlaceholderColor3 = C.Muted            box.Font = Enum.Font.GothamMedium            box.TextSize = 10            box.TextXAlignment = Enum.TextXAlignment.Left             box.ClearTextOnFocus = false            box.ClipsDescendants = true            box.Text = opts.default or  " "            box.Parent = r            themedFrame(box)            corner(6, box)            stroke(box, C.Accent, 0.85, 1)            local pad = Instance.new( "UIPadding ")            pad.PaddingLeft = UDim.new(0, 6)            pad.PaddingRight = UDim.new(0, 6)            pad.Parent = box            box.FocusLost:Connect(function() fire(opts.callba ck, box.Text) end)            local obj = {}            function obj:get() return box.Text end            function obj:set(v) box.Text = tostring(v) end            return obj         end        function api:create_keybind(flag, opts)            opts = opts or {}            local key = opts.default            local r = row(ROW_H)            newLabel({                 Text = opts.title or  " ",                Size = UDim2.new(1, -92, 1, 0),                TextXAlignment = Enum.TextXAlignment.Left,                TextTruncate = Enum.TextTruncate.AtEnd,            }, r)             local btn = themedFrame(newButton({                Size = UDim2.fromOffset(84, 20),                Position = UDim2.new(1, 0, 0.5, 0),                AnchorPoint = Vecto r2.new(1, 0.5),                BackgroundColor3 = C.Bg,            }, r))            corner(6, btn)            stroke(btn, C.Accent, 0.85, 1)            local lbl = newLabel({                 Size = UDim2.fromScale(1, 1),                TextSize = 10,                Font = Enum.Font.GothamBold,            }, btn)            local function show() lbl.Text = ke y and key.Name or  "None " end            show()            btn.MouseButton1Click:Connect(function()                if listening then return end                listening = true                lbl.Text =  "... "                local c                c = UserInputService.InputBegan:Connect(function(input)                    if input.UserInputType ~= Enum.UserInputType.Keyboard or input.Ke yCode == Enum.KeyCode.Unknown then return end                    c:Disconnect()                    local changed = true                    if input.KeyCode == Enum.KeyCode.Escape t hen                        if opts.required then changed = false else key = nil end                    else                        key = input.KeyCode                    end                     task.defer(function() listening = false end)                    show()                    if changed then fire(opts.callback, key) end                end)            e nd)            local obj = {}            function obj:set(k) key = k; show() end            function obj:get() return key end            return obj        end        return api     end    local Category = {}    local function resolveDecal(id)        local ok, tex = pcall(function()            local obj = game:GetObjects( "rbxassetid:// " .. id)[1]            if obj and (obj:IsA( "Decal ") or obj:IsA( "Texture ")) then return obj.Texture end            return nil        end)        if ok and tex and tex ~=  " " then return tex end        return id    end    local function createTab(name, iconId, pinned)        if type(iconId) ==  "string " and iconId:sub(1, 6) ==  "decal: " then            iconId = resolveDecal(iconId:sub(7))        end        if iconId and ICON_URLS[iconId] then            iconId = getCachedAsset(iconId ..  "_white ", ICON_URLS[iconId])        end        local btn = newButton({            Name = name,            Size = UDim2.new(1, 0, 0, TAB_H),            ZIndex = 2,        }, TabList)         local icon        if iconId then            local image = tostring(iconId)            icon = Instance.new( "ImageLabel ")            icon.Size = UDim2.fromOffset(14, 14)            icon.Position = UDim2.new(0, 10, 0.5, 0)            icon.AnchorPoint = Vector2.new(0, 0.5)            icon.BackgroundT ransparency = 1            icon.Image = string.find(image,  "^rbx ") and image or ( "rbxassetid:// " .. image)            icon.ImageColor3 = C.Muted            icon.ScaleType = Enum.ScaleType.Fit            icon.Parent = btn        end        local label = newLabel({             Text = name,            Position = UDim2.new(0, icon and 31 or 12, 0, 0),            Size = UDim2.new(1, icon and -35 or -16, 1, 0),            TextXAlignment = Enum.TextXAlignment .Left,            TextSize = 12,            TextColor3 = C.Muted,        }, btn)        local page = Instance.new( "ScrollingFrame ")        page.Name = name ..  "Page "        page.Size = UDim2.fromScale(1, 1)        page.BackgroundTransparency = 1        page.BorderSizePixel = 0        page.ScrollBarThickness = 2        page.ScrollBarImageColor 3 = C.Accent        page.ScrollBarImageTransparency = 0.6        page.CanvasSize = UDim2.new()        page.AutomaticCanvasSize = Enum.AutomaticSize.Y        page.ScrollingDirection  = Enum.ScrollingDirection.Y        page.Visible = false        page.Parent = Content        local holder = newFrame({            Position = UDim2.new(0, 8, 0, 8),            Size  = UDim2.new(1, -16, 0, 0),            AutomaticSize = Enum.AutomaticSize.Y,            BackgroundTransparency = 1,        }, page)        local holderPad = Instance.new( "UIPadding ")        holderPad.PaddingBottom = UDim.new(0, 8)        holderPad.Parent = holder        local function column(pos2, size)            local f = newFrame({                Position  = pos2,                Size = size,                AutomaticSize = Enum.AutomaticSize.Y,                BackgroundTransparency = 1,            }, holder)            local l = Inst ance.new( "UIListLayout ")            l.Padding = UDim.new(0, 8)            l.SortOrder = Enum.SortOrder.LayoutOrder            l.Parent = f            return f        end        local tab = {             btn = btn,            icon = icon,            label = label,            page = page,            pinned = pinned,            count = 0,            left = column(UDim2.new(0, 0, 0, 0 ), UDim2.new(1, 0, 0, 0)),            right = column(UDim2.new(0.5, 4, 0, 0), UDim2.new(0.5, -4, 0, 0)),        }        tab.right.Visible = false        tabs[#tabs + 1] = tab         layoutTabs()        btn.MouseButton1Click:Connect(function() selectTab(tab) end)        if not pinned and not firstSelected then            firstSelected = true            selec tTab(tab, true)        end        local api = {}        function api:create_group(titleText, side)            return buildGroup(tab, titleText, side)        end        function api :set_locked(text)            if tab.lock then tab.lock:Destroy() end            local lock = newFrame({                Name =  "LockOverlay ",                Size = UDim2.fromScale(1, 1),                BackgroundColor3 = Color3.fromRGB(0, 0, 0),                BackgroundTransparency = 0.25,                Active = tru e,                ZIndex = 20,                Visible = (activeTab == tab),            }, Content)            local label = newLabel({                Text = text or  "TEMPORARILY UNAVAILABLE ",                AnchorPoint = Vector2.new(0.5, 0.5),                Position = UDim2.fromScale(0.5, 0.5),                Size = UDim2.new(0.9, 0, 0, 90),                Font = En um.Font.LuckiestGuy,                TextColor3 = Color3.fromRGB(255, 255, 255),                TextScaled = true,                TextWrapped = true,                Rotation = -4,                 ZIndex = 21,            }, lock)            local limit = Instance.new( "UITextSizeConstraint ")            limit.MaxTextSize = 34            limit.MinTextSize = 12            limit.Parent = label            stroke(label, Color3.fromRGB(0, 0, 0), 0, 3)            tab.lock =  lock        end        return api    end    function Category:create_tab(name, iconId)        return createTab(name, iconId, false)    end    local Settings = createTab( "Settings ",  "decal:9405931596 ", true)    local settingsGroup = Settings:create_group( "Menu ",  "left ")    local ready = false    settingsGroup:create_slider( "settings_menu_size ", {        title =  "Size ",        minimum = 50,        maximum = 130,        default = math.floor(SCALE * 100 + 0.5),        rounding = true,        callback = function(v)            SCALE = v / 100             FULL = fullSize()            if visible then Main.Size = FULL end            if ready then persist( "settings_menu_size ", v) end        end,    })    settingsGroup:create_slider( "settings_menu_transparency ", {        title =  "Transparency ",        minimum = 0,        maximum = 95,        default = math.floor(T * 100 + 0.5),        rounding = true,        callback = function(v)            T = v / 100            if v isible then Main.BackgroundTransparency = T end            for _, o in ipairs(themed) do                if o.Parent then o.BackgroundTransparency = T end            end             if ready then persist( "settings_menu_transparency ", v) end        end,    })    ready = true    local CONFIG_DIR = CONFIG_FOLDER ..  "/configs "    local function writeMain()        pcall(function()            if makefolder and isfolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end            if write file then writefile(CONFIG_FILE, HttpService:JSONEncode(saved)) end        end)    end    local function cleanName(text)        local name = string.gsub(tostring(text or  " "),  "[^%w _%-] ",  " ")        name = string.gsub(name,  "^%s+ ",  " ")        name = string.gsub(name,  "%s+$ ",  " ")        return name    end    local function listConfigs()        local names, seen = {}, {}        local function add(n)            if n ~=  " " and not seen[n] then                seen[n] = true                names[#names + 1] = n            end        end        pcall(function()            if listfiles and isfolder and  isfolder(CONFIG_DIR) then                for _, path in ipairs(listfiles(CONFIG_DIR)) do                    local n = string.match(path,  "([^/\]+)%.json$ ")                    if n then add(n) end                end            end        end)        if type(saved.configNames) ==  "table " then            for  , n in ipairs(saved.configNames) do                local exists = true                if isfile then                    local ok, res = pcall(isfile, CONFIG_DIR ..  "/ " .. n ..  ".json ")                    exists = ok and res                end                if exists then add(n) end            end        end        table.sort(names)        return names    end     local function saveConfig(name)        local data = {}        for flag, obj in pairs(registry) do            if string.sub(flag, 1, 9) ~=  "settings " then data[flag] = obj:get() end        end        local ok = pcall(function()            if makefolder and isfolder then                if not isfolder(CONFIG_FOLDER) then makefo lder(CONFIG_FOLDER) end                if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end            end            writefile(CONFIG_DIR ..  "/ " .. name ..  ".json ", HttpService:JSONEncode(data))        end)        if not ok then return false end        if type(saved.configNames) ~=  "table " then saved.configNames = {} end        local known = false        for  , n in ipairs(saved.configNames) do            if n == name then known = true end        end        if not known then            saved.configNames[#saved.configNames + 1] = name             writeMain()        end        return true    end    local function loadConfig(name)        local ok, data = pcall(function()            return HttpService:JSONDecode(readf ile(CONFIG_DIR ..  "/ " .. name ..  ".json "))        end)        if not ok or type(data) ~=  "table " then return false end        for flag, value in pairs(data) do            local obj = registry[flag]            if obj and string.sub(flag, 1, 9) ~=  "settings " then                pcall(obj.set, obj, value)            end        end        return true    end    local configGroup = Settings:create_group( "Config ",  "right ")    local nameInput = configGroup:create_input( "settings_cfg_name ", { title =  "Name ", placeholder =  "config name " })    local configDrop    configGroup:create_button({        title =  "Save ",        callback = function(btn)            local name = cleanName(nameInput:get())            if name ==  " " then btn:flash( "Enter name ") return end            if saveConfig(name) then                configDrop:set_options(listConfigs())                configDrop:set(name)                btn:flash( "Saved ")            else                btn:flash( "Error ")            end        end,    })    configDrop = configGroup:create_dropdown( "settings_cfg_select ", {        title =  "Config ",        options = listConfigs(),    })    configGroup:create_button({        title =  "Load ",        callback = function(btn)            local name = configDrop:get()            if not name then btn:flash( "Select config ") return end            btn:flash(loadConfig(name) and  "Loaded " or  "Not found ")        end,    })    local refreshHotkeys    if IS_PC then        local hotkeyGroup = Settings:create_group( "Hotkeys ",  "left ")        local labelToFlag = {}        local funcDrop, funcKey        hotkeyGroup:create_keybind( "settings_hk_menu ", {            title =  "Menu Key ",            default = TOGGLE_KEY,            required = true,            callback = function(key)                if not key then return end                TOGGLE_KEY = key                 saved.hotkeys.menu = key.Name                writeMain()            end,        })        local function currentFlag()            return funcDrop and labelToFlag[funcDrop: get()] or nil        end        local function syncKey()            if not funcKey then return end            local flag = currentFlag()            funcKey:set(flag and keyFromName (saved.hotkeys.binds[flag]) or nil)        end        funcDrop = hotkeyGroup:create_dropdown( "settings_hk_func ", {            title =  "Function ",            options = {},            callback = function() syncKey() end,        })        funcKey = hotkeyGroup:create_keybind( "settings_hk_key ", {            title =  "Key ",            callback = function(key)                local flag = currentFlag()                if not flag then return end                if key then                    for f, n i n pairs(saved.hotkeys.binds) do                        if f ~= flag and n == key.Name then saved.hotkeys.binds[f] = nil end                    end                    saved.hotkeys. binds[flag] = key.Name                else                    saved.hotkeys.binds[flag] = nil                end                writeMain()            end,        })        refresh Hotkeys = function()            local counts = {}            for _, e in ipairs(hotkeyEntries) do counts[e.title] = (counts[e.title] or 0) + 1 end            table.clear(labelToFla g)            local labels = {}            for _, e in ipairs(hotkeyEntries) do                local label = counts[e.title]  > 1 and (e.title ..  " ( " .. e.group ..  ") ") or e.title                labels[#labels + 1] = label                labelToFlag[label] = e.flag            end            funcDrop:set_options(labels)            syncKey()         end        bind(UserInputService.InputBegan, function(input, processed)            if processed or listening then return end            if input.UserInputType ~= Enum.UserInputT ype.Keyboard then return end            if input.KeyCode == TOGGLE_KEY then return end            for flag, name in pairs(saved.hotkeys.binds) do                if input.KeyCode.Na me == name then                    local obj = registry[flag]                    if obj and obj.get then obj:set(not obj:get()) end                end            end        end)     end    local UI = {}    function UI:create_category()        return Category    end    function UI:finalize()        if refreshHotkeys then pcall(refreshHotkeys) end        gui.En abled = true    end    function UI:on_shutdown(fn)        shutdownHooks[#shutdownHooks + 1] = fn    end    function UI:destroy()        for _, c in ipairs(conns) do c:Disconnect()  end        gui:Destroy()    end    return UIend)()

-- ==========================================================
-- TELEMETRY SILENCER (from script2.lua)
-- ==========================================================
local RS = game:GetService("ReplicatedStorage")
pcall(function()
    if type(hookfunction) ~= "function" or type(newcclosure) ~= "function" then return end
    local function silence(rem)
        local orig
        orig = hookfunction(rem.FireServer, newcclosure(function(self, reason, payload, ...)
            if self == rem and reason ~= "hb" then return end
            return orig(self, reason, payload, ...)
        end))
    end
    local rem = RS:FindFirstChild("Remotes")
    rem = rem and rem:FindFirstChild("Combat")
    rem = rem and rem:FindFirstChild("SessionTelemetry")
    if rem then silence(rem) return end
    task.spawn(function()
        local ok, r = pcall(function()
            return RS:WaitForChild("Remotes", 30):WaitForChild("Combat", 30):WaitForChild("SessionTelemetry", 30)
        end)
        if ok and r then pcall(silence, r) end
    end)
end)

-- ==========================================================
-- CHEAT LOGIC INTEGRATION
-- ==========================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- Global Config Table
local CheatConfig = {
    -- Visuals
    espEnabled = false,
    espBox = true,
    espNames = true,
    espDistance = true,
    espHeadDot = true,
    espChams = true,
    espEnemyOnly = true,
    
    -- Aimbot
    aimEnabled = false,
    aimSmooth = 0.25,
    aimFov = 130,
    aimTargetHead = true,
    
    -- Silent Aim (Script 1)
    silentAimEnabled = false,
    silentHitPart = "Head",
    
    -- Weapon
    noRecoil = false,
    noSpread = false,
    noSway = false,
    infAmmo = false,
    rapidFire = false,
}

-- Modules from Script 1 & 2
local GunController, CameraPOV, MercNpc, MercNpcController, MercPlayerController, Hostility, WeaponCartridge, BulletDefs
local localGun, gunObj, camCtrl

-- Helper: Find GC Objects
local function findGCObject(type, keys, kvPairs, all)
    if filtergc then
        return filtergc(type, { Keys = keys, KeyValuePairs = kvPairs }, all)
    end
    return nil
end

local function scanGC()
    if not GunController then GunController = findGCObject("table", { "GetFireDirectionUnspread", "GetActiveProjectileMuzzleWorldCFrame" }, { IsPuppet = false }, true) end
    if not CameraPOV then CameraPOV = findGCObject("table", { "GetEyePosition", "GetEyeCFrame" }, nil, true) end
    if not MercNpc then MercNpc = findGCObject("table", nil, { PUPPET_FOLDER = "MercPuppets" }, true) end
    if not Hostility then Hostility = findGCObject("table", { "AreTeamsHostile" }, { NEUTRAL = "Neutral" }, true) end
    if not WeaponCartridge then WeaponCartridge = findGCObject("table", { "SpecFor" }, { SLOT = "Ammo" }, true) end
    if not BulletDefs then BulletDefs = findGCObject("table", { "Bullet9mm" }, nil, true) end
end

-- Initial Scan
task.spawn(function()
    local deadline = os.clock() + 10
    repeat
        scanGC()
        task.wait(0.5)
    until (GunController and Hostility) or os.clock() >= deadline
end)

-- Target Acquisition
local function getTargets()
    local targets = {}
    local myTeam = Hostility and Hostility.TeamOfPlayer(LocalPlayer) or nil
    
    local mercPlayers = Workspace:FindFirstChild("MercPlayers")
    if mercPlayers then
        for _, rig in mercPlayers:GetChildren() do
            if rig:IsA("Model") and rig:GetAttribute("Dead") ~= true then
                local ownerId = rig:GetAttribute("OwnerUserId")
                if ownerId and ownerId ~= LocalPlayer.UserId then
                    local hostile = true
                    if Hostility and myTeam then
                        local targetTeam = rig:GetAttribute("Team")
                        hostile = Hostility.AreTeamsHostile(myTeam, targetTeam)
                    end
                    
                    if CheatConfig.espEnemyOnly and not hostile then continue end
                    
                    local head = rig:FindFirstChild("Head")
                    if head then
                        table.insert(targets, { model = rig, head = head, enemy = hostile })
                    end
                end
            end
        end
    end
    return targets
end

-- ESP Logic (Hybrid: Drawing if available, else Highlights)
local espFolder
local drawingObjects = {}
local highlightObjects = {}

local function cleanupESP()
    for _, obj in pairs(drawingObjects) do
        if obj.Remove then obj:Remove() end
    end
    drawingObjects = {}
    
    for _, hl in pairs(highlightObjects) do
        hl:Destroy()
    end
    highlightObjects = {}
end

local function updateESP()
    if not CheatConfig.espEnabled then
        cleanupESP()
        return
    end

    local targets = getTargets()
    local currentModels = {}
    
    -- Use Drawing library if available (from Script 2), otherwise fallback to Highlights (Script 1)
    local useDrawing = Drawing and typeof(Drawing.new) == "function"
    
    if not useDrawing and not espFolder then
        local parent = gethui and gethui() or game:GetService("CoreGui")
        espFolder = Instance.new("Folder")
        espFolder.Name = "ESP_Highlights"
        espFolder.Parent = parent
    end

    for _, t in ipairs(targets) do
        currentModels[t.model] = true
        local pos, onScreen = Workspace.CurrentCamera:WorldToViewportPoint(t.head.Position)
        
        if onScreen then
            if useDrawing then
                -- Drawing Logic
                if not drawingObjects[t.model] then
                    drawingObjects[t.model] = {
                        box = Drawing.new("Square"),
                        name = Drawing.new("Text"),
                        dist = Drawing.new("Text"),
                        head = Drawing.new("Circle")
                    }
                    local objs = drawingObjects[t.model]
                    objs.box.Thickness = 1
                    objs.box.Filled = false
                    objs.name.Size = 13
                    objs.name.Center = true
                    objs.name.Outline = true
                    objs.dist.Size = 12
                    objs.dist.Center = true
                    objs.head.Thickness = 1
                    objs.head.Filled = false
                end
                
                local objs = drawingObjects[t.model]
                local color = t.enemy and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(90, 200, 120)
                
                if CheatConfig.espBox then
                    objs.box.Visible = true
                    objs.box.Color = color
                    objs.box.Position = Vector2.new(pos.X - 20, pos.Y - 30)
                    objs.box.Size = Vector2.new(40, 60)
                else
                    objs.box.Visible = false
                end
                
                if CheatConfig.espNames then
                    objs.name.Visible = true
                    objs.name.Text = t.model.Name
                    objs.name.Color = color
                    objs.name.Position = Vector2.new(pos.X, pos.Y - 40)
                else
                    objs.name.Visible = false
                end
                
                if CheatConfig.espHeadDot then
                    objs.head.Visible = true
                    objs.head.Color = color
                    objs.head.Position = Vector2.new(pos.X, pos.Y)
                    objs.head.Radius = 5
                else
                    objs.head.Visible = false
                end

            else
                -- Highlight Logic
                if not highlightObjects[t.model] then
                    local hl = Instance.new("Highlight")
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                    hl.Parent = espFolder
                    highlightObjects[t.model] = hl
                end
                
                local hl = highlightObjects[t.model]
                hl.Adornee = t.model
                hl.Enabled = true
                hl.FillColor = t.enemy and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(90, 200, 120)
            end
        end
    end
    
    -- Cleanup old objects
    for model, _ in pairs(useDrawing and drawingObjects or highlightObjects) do
        if not currentModels[model] then
            if useDrawing then
                for _, obj in pairs(drawingObjects[model]) do obj:Remove() end
                drawingObjects[model] = nil
            else
                if highlightObjects[model] then
                    highlightObjects[model]:Destroy()
                    highlightObjects[model] = nil
                end
            end
        end
    end
end

-- Aimbot Logic (Camera Manipulation from Script 2)
local aiming = false
game:GetService("UserInputService").InputBegan:Connect(function(i, gpe) 
    if not gpe and i.UserInputType == Enum.UserInputType.MouseButton2 then aiming = true end 
end)
game:GetService("UserInputService").InputEnded:Connect(function(i) 
    if i.UserInputType == Enum.UserInputType.MouseButton2 then aiming = false end 
end)

RunService.RenderStepped:Connect(function()
    if CheatConfig.aimEnabled and aiming then
        local targets = getTargets()
        local bestDist = math.huge
        local bestPos = nil
        local center = Workspace.CurrentCamera.ViewportSize / 2
        
        for _, t in ipairs(targets) do
            local part = CheatConfig.aimTargetHead and t.head or t.model.PrimaryPart
            if part then
                local screenPos, onScreen = Workspace.CurrentCamera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < CheatConfig.aimFov and dist < bestDist then
                        bestDist = dist
                        bestPos = part.Position
                    end
                end
            end
        end
        
        if bestPos then
            local cam = Workspace.CurrentCamera
            local alpha = math.clamp(1 - CheatConfig.aimSmooth, 0.06, 1)
            cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, bestPos), alpha)
        end
    end
    
    updateESP()
end)

-- Silent Aim Logic (Hooking from Script 1)
if GunController and type(GunController.GetFireDirectionUnspread) == "function" then
    local origGetFireDirection = GunController.GetFireDirectionUnspread
    GunController.GetFireDirectionUnspread = newcclosure(function(self)
        if CheatConfig.silentAimEnabled and not self.IsPuppet then
            local targets = getTargets()
            if #targets > 0 then
                local t = targets[1]
                local part = CheatConfig.silentHitPart == "Head" and t.head or t.model.PrimaryPart
                if part then
                    local muzzleCF = GunController.GetActiveProjectileMuzzleWorldCFrame()
                    local origin = muzzleCF.Position
                    local dir = (part.Position - origin).Unit
                    return dir
                end
            end
        end
        return origGetFireDirection(self)
    end)
end

-- Weapon Cheats (Hooking from Script 2)
task.spawn(function()
    while true do
        if getgc then
            for _, o in ipairs(getgc(true)) do
                if type(o) == "table" and rawget(o, "Fire") ~= nil then
                    localGun = o
                    break
                end
            end
        end
        task.wait(2)
    end
end)

RunService.Heartbeat:Connect(function()
    if localGun then
        if CheatConfig.infAmmo then
            localGun.MagAmmo = localGun.MaxMagSize + 1
        end
        if CheatConfig.rapidFire then
            localGun.CanFire = true
            localGun.FireRate = 0.05
        end
    end
end)

-- Hooking Recoil/Sway (Simplified from Script 2)
pcall(function()
    local RS = game:GetService("ReplicatedStorage")
    local GC = require(RS.Modules.Client.Controllers.GunController)
    if GC then
        local origRecoil = GC.ApplyRecoil
        if origRecoil then
            GC.ApplyRecoil = function(...) 
                if CheatConfig.noRecoil then return end 
                return origRecoil(...) 
            end
        end
        
        local origBloom = GC.GetBloomFraction
        if origBloom then
            GC.GetBloomFraction = function(...) 
                if CheatConfig.noSpread then return 0 end 
                return origBloom(...) 
            end
        end
    end
end)

-- ==========================================================
-- UI BINDING
-- ==========================================================

local Category = UI:create_category()

-- Tab 1: Visuals
local tabVisuals = Category:create_tab("Visuals")
local grpEsp = tabVisuals:create_group("ESP", "left")

grpEsp:create_toggle("esp_enabled", {
    title = "Enable ESP",
    default = false,
    callback = function(v) CheatConfig.espEnabled = v end
})

grpEsp:create_toggle("esp_box", {
    title = "Boxes",
    default = true,
    callback = function(v) CheatConfig.espBox = v end
})

grpEsp:create_toggle("esp_names", {
    title = "Names",
    default = true,
    callback = function(v) CheatConfig.espNames = v end
})

grpEsp:create_toggle("esp_chams", {
    title = "Chams",
    default = true,
    callback = function(v) CheatConfig.espChams = v end
})

grpEsp:create_toggle("esp_enemy_only", {
    title = "Enemies Only",
    default = true,
    callback = function(v) CheatConfig.espEnemyOnly = v end
})

-- Tab 2: Aimbot
local tabAim = Category:create_tab("Aimbot")
local grpAim = tabAim:create_group("Settings", "left")

grpAim:create_toggle("aim_enabled", {
    title = "Enable Aimbot (RMB)",
    default = false,
    callback = function(v) CheatConfig.aimEnabled = v end
})

grpAim:create_slider("aim_fov", {
    title = "FOV",
    min = 10, max = 360, default = 130,
    callback = function(v) CheatConfig.aimFov = v end
})

grpAim:create_slider("aim_smooth", {
    title = "Smoothness",
    min = 0, max = 1, default = 0.25,
    callback = function(v) CheatConfig.aimSmooth = v end
})

grpAim:create_toggle("silent_aim", {
    title = "Silent Aim",
    default = false,
    callback = function(v) CheatConfig.silentAimEnabled = v end
})

-- Tab 3: Weapon
local tabWeapon = Category:create_tab("Weapon")
local grpWep = tabWeapon:create_group("Mods", "left")

grpWep:create_toggle("no_recoil", {
    title = "No Recoil",
    default = false,
    callback = function(v) CheatConfig.noRecoil = v end
})

grpWep:create_toggle("no_spread", {
    title = "No Spread",
    default = false,
    callback = function(v) CheatConfig.noSpread = v end
})

grpWep:create_toggle("inf_ammo", {
    title = "Infinite Ammo",
    default = false,
    callback = function(v) CheatConfig.infAmmo = v end
})

grpWep:create_toggle("rapid_fire", {
    title = "Rapid Fire",
    default = false,
    callback = function(v) CheatConfig.rapidFire = v end
})

UI:finalize()

--[[
    RezeGlass.lua — Library UI สำหรับ Roblox (Lua)
    พอร์ตมาจาก Reze Glass 1.1 (C++ / Dear ImGui) แบบ 1:1
    การใช้งาน: local RezeGlass = loadstring(readfile("RezeGlass.lua"))()
    ต้องรันในสภาพแวดล้อมที่มี Drawing API (executor) และ UserInputService
]]

local VERSION = "1.1"

-- ============================== utils ==============================

local function clamp(x, a, b)
    if x < a then return a end
    if x > b then return b end
    return x
end

local function unit(x) return clamp(x, 0, 1) end

local function lerp(a, b, t) return a + (b - a) * t end

local function smooth(x)
    x = unit(x)
    return x * x * (3 - 2 * x)
end

local function outCubic(x)
    x = 1 - unit(x)
    return 1 - x * x * x
end

local function wrap(k, n)
    if n == nil then n = 6 end
    return (k % n + n) % n
end

local function fmtPercent(v)
    return string.format("%.0f%%", v * 100)
end

-- colors (RGB 0-255 tables)
local white = {250, 248, 255}
local body = {230, 228, 237}
local soft = {183, 181, 192}
local ink = {16, 14, 21}
local black = {0, 0, 0}
local grey = {141, 137, 150}
local lilac = {192, 123, 228}

local function colmix(a, b, t)
    return {lerp(a[1], b[1], t), lerp(a[2], b[2], t), lerp(a[3], b[3], t)}
end

-- ImGui::ColorConvertHSVtoRGB (h, s, v in 0..1)
local function hsvToRgb(h, s, v)
    if s <= 0 then return v, v, v end
    h = h * 6
    local i = math.floor(h)
    local f = h - i
    local p = v * (1 - s)
    local q = v * (1 - s * f)
    local t = v * (1 - s * (1 - f))
    i = i % 6
    if i == 0 then return v, t, p
    elseif i == 1 then return q, v, p
    elseif i == 2 then return p, v, t
    elseif i == 3 then return p, q, v
    elseif i == 4 then return t, p, v
    else return v, p, q end
end

local function rgbToHsv(r, g, b)
    local mx = math.max(r, g, b)
    local mn = math.min(r, g, b)
    local d = mx - mn
    local h
    if d == 0 then h = 0
    elseif mx == r then h = ((g - b) / d) % 6
    elseif mx == g then h = (b - r) / d + 2
    else h = (r - g) / d + 4 end
    local s
    if mx == 0 then s = 0 else s = d / mx end
    return h / 6, s, mx
end

local function hsvColor(h, s, v)
    local r, g, b = hsvToRgb(h, s, v)
    return {r * 255, g * 255, b * 255}
end

-- ============================== Canvas ==============================
-- จัดการ Drawing objects แบบ reuse ตามลำดับการวาด (painter order)

local Canvas = {}
Canvas.__index = Canvas

function Canvas.new()
    local c = setmetatable({}, Canvas)
    c.slots = {}
    c.kinds = {}
    c.n = 0
    c.measureText = nil
    return c
end

function Canvas:begin()
    self.n = 0
end

function Canvas:take(kind)
    self.n = self.n + 1
    local i = self.n
    local o = self.slots[i]
    if o == nil then
        o = Drawing.new(kind)
        self.slots[i] = o
        self.kinds[i] = kind
    elseif self.kinds[i] ~= kind then
        pcall(function() o:Remove() end)
        o = Drawing.new(kind)
        self.slots[i] = o
        self.kinds[i] = kind
    end
    o.Visible = true
    return o
end

function Canvas:finish()
    for i = self.n + 1, #self.slots do
        local o = self.slots[i]
        if o.Visible then o.Visible = false end
    end
end

function Canvas:destroy()
    for i = 1, #self.slots do
        pcall(function() self.slots[i]:Remove() end)
    end
    if self.measureText then pcall(function() self.measureText:Remove() end) end
    self.slots = {}
    self.kinds = {}
    self.n = 0
end

local function toColor3(color)
    return Color3.new(color[1] / 255, color[2] / 255, color[3] / 255)
end

function Canvas:rect(x, y, w, h, color, alpha, round, outline, thickness)
    local o = self:take("Square")
    o.Position = Vector2.new(x, y)
    o.Size = Vector2.new(w, h)
    o.Color = toColor3(color)
    o.Transparency = 1 - alpha
    o.Filled = not outline
    o.Roundness = round or 0
    if outline then o.Thickness = thickness or 1 end
    return o
end

function Canvas:circle(x, y, r, color, alpha, outline, thickness)
    local o = self:take("Circle")
    o.Position = Vector2.new(x, y)
    o.Radius = r
    o.Color = toColor3(color)
    o.Transparency = 1 - alpha
    o.Filled = not outline
    if outline then o.Thickness = thickness or 1 end
    return o
end

function Canvas:line(x1, y1, x2, y2, color, alpha, thick)
    local o = self:take("Line")
    o.From = Vector2.new(x1, y1)
    o.To = Vector2.new(x2, y2)
    o.Color = toColor3(color)
    o.Transparency = 1 - alpha
    o.Thickness = thick or 1
    return o
end

function Canvas:triangle(x1, y1, x2, y2, x3, y3, color, alpha)
    local o = self:take("Triangle")
    o.PointA = Vector2.new(x1, y1)
    o.PointB = Vector2.new(x2, y2)
    o.PointC = Vector2.new(x3, y3)
    o.Color = toColor3(color)
    o.Transparency = 1 - alpha
    return o
end

function Canvas:text(str, x, y, size, color, alpha, center, bold, outline)
    local o = self:take("Text")
    o.Text = str
    o.Position = Vector2.new(x, y)
    o.Size = size
    o.Color = toColor3(color)
    o.Transparency = 1 - alpha
    o.Center = center or false
    o.Outline = outline or false
    o.Font = bold and 3 or 0
    return o
end

-- ประมาณความกว้างตัวอักษร ใช้เมื่อ TextBounds ใช้ไม่ได้
local function estimateWidth(str, size)
    local w = 0
    for i = 1, #str do
        local ch = string.byte(str, i)
        local cw
        if ch == 32 then cw = 0.32
        elseif ch >= 48 and ch <= 57 then cw = 0.55
        elseif ch >= 65 and ch <= 90 then cw = 0.72
        elseif ch >= 97 and ch <= 122 then cw = 0.52
        elseif ch == 46 or ch == 44 then cw = 0.28
        else cw = 0.38 end
        w = w + cw
    end
    return w * size
end

function Canvas:measure(str, size, bold)
    if str == nil or str == "" then return 0 end
    if self.measureText == nil then
        self.measureText = Drawing.new("Text")
    end
    local m = self.measureText
    pcall(function()
        m.Text = str
        m.Size = size
        m.Font = bold and 3 or 0
        m.Center = false
        m.Outline = false
    end)
    local w = 0
    pcall(function() w = m.TextBounds.X end)
    if w == nil or w <= 0 then w = estimateWidth(str, size) end
    return w
end
-- ============================== glyphs ==============================

local function pointInTri(px, py, ax, ay, bx, by, cx, cy)
    local d1 = (bx - ax) * (py - ay) - (by - ay) * (px - ax)
    local d2 = (cx - bx) * (py - by) - (cy - by) * (px - bx)
    local d3 = (ax - cx) * (py - cy) - (ay - cy) * (px - cx)
    local hasNeg = d1 < 0 or d2 < 0 or d3 < 0
    local hasPos = d1 > 0 or d2 > 0 or d3 > 0
    return not (hasNeg and hasPos)
end

-- ear clipping (สำหรับ polygon เล็ก ๆ ของไอคอน)
local function triangulate(pts)
    local n = #pts
    if n < 3 then return {} end
    local area = 0
    for i = 1, n do
        local a = pts[i]; local b = pts[i % n + 1]
        area = area + a[1] * b[2] - b[1] * a[2]
    end
    local V = {}
    if area < 0 then
        for i = n, 1, -1 do V[#V + 1] = i end
    else
        for i = 1, n do V[#V + 1] = i end
    end
    local tris = {}
    local guard = 0
    while #V > 2 do
        guard = guard + 1
        if guard > 3000 then break end
        local m = #V
        local clipped = false
        for i = 1, m do
            local iPrev = V[(i - 2) % m + 1]
            local iCur = V[i]
            local iNext = V[i % m + 1]
            local a, b, c = pts[iPrev], pts[iCur], pts[iNext]
            local crossV = (b[1] - a[1]) * (c[2] - a[2]) - (b[2] - a[2]) * (c[1] - a[1])
            if crossV > 0 then
                local ok = true
                for j = 1, m do
                    local pj = V[j]
                    if pj ~= iPrev and pj ~= iCur and pj ~= iNext then
                        local p = pts[pj]
                        if pointInTri(p[1], p[2], a[1], a[2], b[1], b[2], c[1], c[2]) then
                            ok = false
                            break
                        end
                    end
                end
                if ok then
                    tris[#tris + 1] = {a, b, c}
                    table.remove(V, i)
                    clipped = true
                    break
                end
            end
        end
        if not clipped then break end
    end
    return tris
end

local triCache = setmetatable({}, {__mode = "k"})

local Glyph = {}
Glyph.__index = Glyph

function Glyph.new(canvas, k, ox, oy, color, alpha, hole)
    return setmetatable({
        canvas = canvas, k = k, ox = ox, oy = oy,
        color = color, alpha = alpha, hole = hole,
    }, Glyph)
end

function Glyph:dot(x, y, r)
    self.canvas:circle(self.ox + x * self.k, self.oy + y * self.k, r * self.k, self.color, self.alpha)
end

function Glyph:holeDot(x, y, r)
    self.canvas:circle(self.ox + x * self.k, self.oy + y * self.k, r * self.k, self.hole, self.alpha)
end

function Glyph:ring(x, y, ro, ri)
    self.canvas:circle(self.ox + x * self.k, self.oy + y * self.k,
        (ro + ri) * .5 * self.k, self.color, self.alpha, true, (ro - ri) * self.k)
end

function Glyph:box(x, y, x2, y2, r)
    self.canvas:rect(self.ox + x * self.k, self.oy + y * self.k,
        (x2 - x) * self.k, (y2 - y) * self.k, self.color, self.alpha, (r or 0) * self.k)
end

function Glyph:holeBox(x, y, x2, y2, r)
    self.canvas:rect(self.ox + x * self.k, self.oy + y * self.k,
        (x2 - x) * self.k, (y2 - y) * self.k, self.hole, self.alpha, (r or 0) * self.k)
end

function Glyph:poly(pts)
    local tris = triCache[pts]
    if tris == nil then
        tris = triangulate(pts)
        triCache[pts] = tris
    end
    local ox, oy, k = self.ox, self.oy, self.k
    for _, t in ipairs(tris) do
        self.canvas:triangle(
            ox + t[1][1] * k, oy + t[1][2] * k,
            ox + t[2][1] * k, oy + t[2][2] * k,
            ox + t[3][1] * k, oy + t[3][2] * k,
            self.color, self.alpha)
    end
end

function Glyph:holePoly(pts)
    local tris = triCache[pts]
    if tris == nil then
        tris = triangulate(pts)
        triCache[pts] = tris
    end
    local ox, oy, k = self.ox, self.oy, self.k
    local hole = self.hole
    for _, t in ipairs(tris) do
        self.canvas:triangle(
            ox + t[1][1] * k, oy + t[1][2] * k,
            ox + t[2][1] * k, oy + t[2][2] * k,
            ox + t[3][1] * k, oy + t[3][2] * k,
            hole, self.alpha)
    end
end

function Glyph:line(w, pts)
    local ox, oy, k = self.ox, self.oy, self.k
    for i = 1, #pts do
        local p = pts[i]
        self.canvas:circle(ox + p[1] * k, oy + p[2] * k, w * .5 * k, self.color, self.alpha)
    end
    for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        self.canvas:line(ox + a[1] * k, oy + a[2] * k, ox + b[1] * k, oy + b[2] * k,
            self.color, self.alpha, w * k)
    end
end

function Glyph:holeLine(w, pts)
    local ox, oy, k = self.ox, self.oy, self.k
    local hole = self.hole
    for i = 1, #pts do
        local p = pts[i]
        self.canvas:circle(ox + p[1] * k, oy + p[2] * k, w * .5 * k, hole, self.alpha)
    end
    for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        self.canvas:line(ox + a[1] * k, oy + a[2] * k, ox + b[1] * k, oy + b[2] * k,
            hole, self.alpha, w * k)
    end
end

local GlyphShapes = {}

GlyphShapes.Movement = function(m)
    m:dot(16, 3.8, 2.7)
    m:line(3, {{3, 10}, {6, 6}, {11, 7}, {16, 12}, {20, 12}})
    m:line(4.5, {{12, 8}, {9, 14}})
    m:line(3.2, {{9, 14}, {15, 16}, {17, 21}})
    m:line(3, {{8, 14}, {6, 18}, {2, 18}})
end

GlyphShapes.Profiles = function(m)
    m:box(1, 4, 11, 13, 2)
    m:poly({{8, 4}, {10, 4}, {14, 7}, {8, 7}})
    m:box(1, 6.6, 23, 20, 2)
end

GlyphShapes.Hotkeys = function(m)
    m:box(1, 4, 23, 20, 2.6)
    for _, y in ipairs({7.8, 11.9}) do
        for x = 4, 20, 4 do m:holeDot(x, y, 1.2) end
    end
    m:holeBox(6.5, 15, 17.5, 17.3, 1)
end

GlyphShapes.Aimbot = function(m)
    m:ring(12, 12, 8.7, 4.7)
    m:line(3, {{1.8, 12}, {22.2, 12}})
    m:line(3, {{12, 1.8}, {12, 22.2}})
    m:holeDot(12, 12, 4.7)
    m:dot(12, 12, 2.4)
end

GlyphShapes.Triggerbot = function(m)
    m:poly({{15, 1}, {3, 14}, {10, 14}, {8, 23}, {21, 9}, {14, 9}, {16, 1}})
end
GlyphShapes.Bolt = GlyphShapes.Triggerbot

GlyphShapes.Visuals = function(m)
    m:poly({{.5, 12}, {2, 9.5}, {5, 6.5}, {8, 5}, {12, 4}, {16, 5}, {19, 6.5},
            {22, 9.5}, {23.5, 12}, {22, 14.5}, {19, 17.5}, {16, 19}, {12, 20},
            {8, 19}, {5, 17.5}, {2, 14.5}})
    m:holeDot(12, 12, 4.8)
    m:dot(12, 12, 2.7)
end

GlyphShapes.Search = function(m)
    m:ring(10, 10, 8.1, 5.1)
    m:line(3.6, {{15, 15}, {20.5, 20.5}})
end

GlyphShapes.Bell = function(m)
    m:dot(12, 4, 2.8)
    m:dot(12, 10, 7.3)
    m:poly({{4.7, 9}, {19.3, 9}, {19.6, 13.7}, {22, 17}, {21, 18}, {3, 18}, {2, 17}, {4.4, 13.7}})
    m:dot(12, 19, 3.3)
    m:holeBox(8, 18, 16, 19.5, 0)
end

GlyphShapes.Gear = function(m)
    m:ring(12, 12, 8.7, 4.3)
    for i = 0, 7 do
        local t = i * .78539816
        m:dot(12 + math.cos(t) * 9, 12 + math.sin(t) * 9, 2.3)
    end
end

GlyphShapes.Support = function(m)
    m:ring(12, 11, 10, 7.5)
    m:holeBox(1, 11, 23, 22, 0)
    m:box(2, 10, 7, 18, 1.7)
    m:box(17, 10, 22, 18, 1.7)
    m:line(2, {{20, 16}, {19, 19}, {17, 20.5}, {12, 20.5}})
    m:dot(12, 20.5, 2)
end

GlyphShapes.YouTube = function(m)
    m:box(1, 4, 23, 20, 4.8)
    m:holePoly({{10, 8}, {16.5, 12}, {10, 16}})
end

GlyphShapes.Discord = function(m)
    m:poly({{1, 17}, {1.6, 11}, {4, 5.5}, {8.5, 4}, {9.5, 6}, {14.5, 6}, {15.5, 4},
            {20, 5.5}, {22.4, 11}, {23, 17}, {20, 19}, {17, 20}, {15.8, 18}, {18, 16.3},
            {14, 17.2}, {10, 17.2}, {6, 16.3}, {8.2, 18}, {7, 20}, {4, 19}})
    m:holeDot(8.3, 12, 2)
    m:holeDot(15.7, 12, 2)
end

GlyphShapes.TikTok = function(m)
    m:dot(9, 16, 6.4)
    m:holeBox(10, 9, 16, 14, 0)
    m:holeDot(9, 16, 2.6)
    m:poly({{11.6, 16}, {11.6, 2}, {15.4, 2}, {16, 4.4}, {18, 6.4}, {21, 7},
            {21, 11}, {18, 10.6}, {15.4, 9.3}, {15.4, 16}})
end

GlyphShapes.Pulse = function(m)
    m:line(2.6, {{2, 12}, {6, 12}, {10, 4}, {14, 20}, {17, 12}, {22, 12}})
end

GlyphShapes.Shield = function(m)
    m:poly({{12, 1}, {21.5, 5}, {21, 12}, {19, 16.5}, {16, 20}, {12, 23}, {8, 20},
            {5, 16.5}, {3, 12}, {2.5, 5}})
    m:holeLine(2.1, {{7.5, 11.5}, {10.5, 14.5}, {16.5, 8.5}})
end

GlyphShapes.Clock = function(m)
    m:dot(12, 12, 10)
    m:holeLine(2.6, {{12, 6}, {12, 12}, {16, 15}})
end

GlyphShapes.Range = function(m)
    m:line(3, {{4, 20}, {20, 4}, {20, 12}})
    m:line(3, {{20, 4}, {12, 4}})
    m:line(3, {{4, 12}, {4, 20}, {12, 20}})
end

GlyphShapes.Mouse = function(m)
    m:box(4.5, 1, 19.5, 23, 7.5)
    m:holeLine(2.4, {{12, 5}, {12, 9}})
end

GlyphShapes.Sliders = function(m)
    for i = 0, 2 do
        local y = 5 + 7 * i
        m:line(2.3, {{2.5, y}, {21.5, y}})
        m:dot(i == 1 and 16.5 or 7.5, y, 3.1)
    end
end

GlyphShapes.Filter = function(m)
    m:poly({{1.5, 3}, {22.5, 3}, {22.5, 5}, {14.5, 13}, {14.5, 21},
            {9.5, 18}, {9.5, 13}, {1.5, 5}})
end

GlyphShapes.Flag = function(m)
    m:line(2.8, {{4, 3}, {4, 21}})
    m:poly({{4, 4}, {9, 2}, {17, 4}, {21, 2.5}, {21, 13}, {17, 14.5}, {9, 12.5}, {4, 14}})
end

GlyphShapes.Stars = function(m)
    m:poly({{9, 3}, {11.8, 10.2}, {19, 13}, {11.8, 15.8}, {9, 23}, {6.2, 15.8},
            {1, 13}, {6.2, 10.2}})
    m:poly({{18, 1}, {19.5, 4.5}, {23, 6}, {19.5, 7.5}, {18, 11}, {16.5, 7.5}, {13, 6}, {16.5, 4.5}})
end

GlyphShapes.Check = function(m)
    m:line(3.6, {{3, 12}, {9, 18}, {21, 6}})
end

GlyphShapes.Down = function(m)
    m:line(3, {{4, 8}, {12, 16}, {20, 8}})
end

GlyphShapes.Left = function(m)
    m:line(3, {{16, 4}, {8, 12}, {16, 20}})
end

GlyphShapes.Close = function(m)
    m:line(3, {{5, 5}, {19, 19}})
    m:line(3, {{19, 5}, {5, 19}})
end

GlyphShapes.Minus = function(m)
    m:line(2.8, {{4, 12}, {20, 12}})
end

GlyphShapes.Reset = function(m)
    m:ring(12.5, 12, 9.5, 6.7)
    m:holeBox(1, 9, 8, 14, 0)
    m:poly({{1, 3}, {9, 11}, {1, 11}})
end

GlyphShapes.Palette = function(m)
    m:dot(12, 12, 10.5)
    m:holeDot(18, 18, 5.8)
    m:holeDot(6, 12, 1.7)
    m:holeDot(9, 7, 1.7)
    m:holeDot(15, 7, 1.7)
end

GlyphShapes.Pin = function(m)
    m:poly({{14, 1}, {23, 10}, {20, 11}, {15, 16}, {15, 21}, {3, 9}, {8, 9}, {13, 4}})
    m:line(2.7, {{10, 14}, {3, 21}})
end

GlyphShapes.Save = function(m)
    m:box(2, 2, 22, 22, 2)
    m:holePoly({{17, 1}, {23, 7}, {23, 1}})
    m:holeBox(6, 2, 15, 9, 1)
    m:holeDot(12, 15.5, 3.5)
end

GlyphShapes.Copy = function(m)
    m:box(2, 2, 17, 17, 3)
    m:holeBox(4.5, 4.5, 18, 18, 1)
    m:box(7, 7, 22, 22, 3)
end

-- วาดไอคอน (ชื่อ, จุดกึ่งกลางใน virtual space, ขนาด, สี, ความทึบ, สีพื้นหลังสำหรับรูรั่ว)
local function drawGlyph(canvas, name, x, y, size, color, alpha, holeColor, sx, sy)
    local shape = GlyphShapes[name]
    if not shape or size <= 0 or alpha <= 0.004 then return end
    local k = size / 24
    local p = Glyph.new(canvas, k, x - 12 * k, y - 12 * k, color, alpha, holeColor)
    shape(p)
end
-- ============================== catalog ==============================

local Catalog = {}

Catalog.Pages = {
    {name = "Movement",   description = "Adjust movement and control response.",      middleTab = "Controls",  icon = "Movement"},
    {name = "Profiles",   description = "Manage features for each profile.",          middleTab = "Switching", icon = "Profiles"},
    {name = "Hotkeys",    description = "Configure activation keys and input behavior.", middleTab = "Bindings", icon = "Hotkeys"},
    {name = "Aimbot",     description = "Customize the aim preview and its motion.",  middleTab = "Tracking",  icon = "Aimbot"},
    {name = "Triggerbot", description = "Control the response and activation timing.", middleTab = "Timing",   icon = "Triggerbot"},
    {name = "Visuals",    description = "Player overlays and visual feedback.",        middleTab = "Overlay",   icon = "Visuals"},
}

-- kind: "Limits" "Response" "Binding" "Display" "Filter" "Timing"
Catalog.Cards = {
    { -- Movement (index 0)
        {title = "Movement input",       tag = "Controls",  description = "Choose which controls appear in the preview.",         icon = "Movement",   kind = "Filter",   enabled = true},
        {title = "Smooth transitions",   tag = "Response", description = "Adjust how quickly the direction indicator turns.",   icon = "Pulse",      kind = "Response", enabled = true},
        {title = "Direction indicator",   tag = "Display",  description = "Show the current direction beside the movement pad.",  icon = "Range",     kind = "Display",  enabled = true},
        {title = "Input history",        tag = "History",  description = "Keep recent directions visible on the timeline.",      icon = "Clock",     kind = "Timing",   enabled = false},
        {title = "Activation binding",   tag = "Input",    description = "Assign a shortcut and choose Hold or Toggle.",        icon = "Mouse",     kind = "Binding",  enabled = true},
        {title = "Input threshold",      tag = "Limits",   description = "Set the smallest movement the preview will show.",   icon = "Sliders",   kind = "Limits",   enabled = false},
        {title = "Center dead zone",     tag = "Filter",   description = "Ignore small changes near the center of the pad.",   icon = "Filter",    kind = "Filter",   enabled = true},
        {title = "Return to center",     tag = "Response", description = "Set how quickly the indicator moves back to rest.",   icon = "Reset",     kind = "Response", enabled = true},
        {title = "Speed readout",        tag = "Display",  description = "Show a numeric value next to the speed bar.",         icon = "Pulse",     kind = "Display",  enabled = false},
        {title = "Motion trail",         tag = "Trace",    description = "Fade older positions as the indicator moves.",        icon = "Stars",     kind = "Response", enabled = false},
        {title = "Idle timeout",         tag = "Timing",   description = "Hide the pad after a period of inactivity.",          icon = "Clock",     kind = "Timing",   enabled = true},
        {title = "Reset shortcut",       tag = "Input",    description = "Pick a key to clear the movement timeline.",         icon = "Hotkeys",   kind = "Binding",  enabled = false},
    },
    { -- Profiles (index 1)
        {title = "Profile selection",     tag = "Profiles",  description = "Choose a profile for the current layout.",           icon = "Profiles",  kind = "Filter",   enabled = true},
        {title = "Shared settings",       tag = "Defaults",  description = "Choose which settings carry over between profiles.", icon = "Sliders",  kind = "Filter",   enabled = true},
        {title = "Remember last profile", tag = "Filter",    description = "Reopen the last profile and confirm changes.",       icon = "Visuals",   kind = "Filter",   enabled = true},
        {title = "Favorites first",       tag = "Priority",  description = "Keep pinned profiles at the top of the list.",      icon = "Stars",     kind = "Filter",   enabled = true},
        {title = "Profile priority",      tag = "Range",     description = "Set the priority of this profile.",                  icon = "Flag",      kind = "Limits",   enabled = true},
        {title = "Activation binding",   tag = "Input",     description = "Assign a shortcut and choose Hold or Toggle.",        icon = "Mouse",     kind = "Binding",  enabled = true},
        {title = "Switch delay",          tag = "Smoothing", description = "Wait before switching when the selection changes.", icon = "Pulse",     kind = "Timing",   enabled = true},
        {title = "Profile blending",      tag = "Switching", description = "Adjust the transition between two profiles.",        icon = "Gear",      kind = "Response", enabled = true},
        {title = "Profile badge",        tag = "Display",   description = "Show the active profile in the header.",               icon = "Pin",       kind = "Display",  enabled = false},
        {title = "Switch notification",   tag = "Alerts",    description = "Choose how long the profile name stays visible.",    icon = "Bell",      kind = "Timing",   enabled = false},
        {title = "Profile transition",    tag = "Timing",   description = "Adjust how long the profile change takes.",           icon = "Pulse",     kind = "Timing",   enabled = true},
        {title = "Previous profile",     tag = "Shortcut",  description = "Set a key to return to the last profile.",           icon = "Hotkeys",   kind = "Binding",  enabled = false},
    },
    { -- Hotkeys (index 2)
        {title = "Quick activation",      tag = "Activation", description = "Choose when shortcuts are active.",                 icon = "Hotkeys",   kind = "Limits",   enabled = true},
        {title = "Hold response",        tag = "Response",   description = "Adjust how the interface responds to held inputs.", icon = "Pulse",     kind = "Response", enabled = true},
        {title = "Check input state",    tag = "State",      description = "Choose which conditions allow a shortcut to run.", icon = "Gear",      kind = "Filter",   enabled = false},
        {title = "Prefer primary binding", tag = "Priority", description = "Set which key takes precedence when bindings overlap.", icon = "Sliders", kind = "Filter", enabled = true},
        {title = "Activation threshold", tag = "Range",      description = "Set the threshold for analog input.",               icon = "Range",     kind = "Limits",   enabled = false},
        {title = "Activation binding",   tag = "Keybind",    description = "Assign the key and choose Hold or Toggle.",         icon = "Mouse",     kind = "Binding",  enabled = false},
        {title = "Key repeat",           tag = "Timing",     description = "Set the delay between repeated keystrokes.",        icon = "Pulse",     kind = "Timing",   enabled = false},
        {title = "Chord window",         tag = "Timing",     description = "Set how far apart the keys in a shortcut can be pressed.", icon = "Clock", kind = "Timing",   enabled = true},
        {title = "Conflict warning",     tag = "Alerts",     description = "Flag shortcuts that share the same key.",           icon = "Bell",      kind = "Filter",   enabled = true},
        {title = "Shortcut hints",       tag = "Display",    description = "Show the assigned keys next to their actions.",      icon = "Hotkeys",   kind = "Display",  enabled = true},
        {title = "Release delay",        tag = "Response",   description = "Keep the active state briefly after a key is released.", icon = "Clock", kind = "Timing",  enabled = false},
        {title = "Clear all bindings",   tag = "Reset",      description = "Choose a shortcut to reset the current bindings.",   icon = "Reset",     kind = "Binding",  enabled = false},
    },
    { -- Aimbot (index 3)
        {title = "Aim preview",        tag = "Preview",    description = "Choose which guides appear in the preview.",          icon = "Aimbot",    kind = "Display",  enabled = true},
        {title = "Adaptive smoothing",  tag = "Response",   description = "Adjust the motion of the preview marker.",            icon = "Pulse",     kind = "Response", enabled = true},
        {title = "Distance filter",     tag = "Range",     description = "Limit the distance shown on the preview scale.",      icon = "Filter",     kind = "Limits",   enabled = true},
        {title = "Activation binding", tag = "Input",      description = "Assign a shortcut and choose Hold or Toggle.",       icon = "Mouse",     kind = "Binding",  enabled = false},
        {title = "Tracking circle",    tag = "Display",    description = "Set the color and size of the guide circle.",         icon = "Range",     kind = "Display",  enabled = true},
        {title = "Marker priority",    tag = "Priority",   description = "Choose which marker appears above the others.",      icon = "Flag",      kind = "Filter",   enabled = true},
        {title = "Transition speed",   tag = "Motion",     description = "Set how quickly the highlight changes position.",    icon = "Pulse",     kind = "Response", enabled = true},
        {title = "Focus duration",     tag = "Timing",     description = "Set how long the selected marker stays highlighted.", icon = "Clock",     kind = "Timing",   enabled = false},
        {title = "Center dot",         tag = "Crosshair",  description = "Show a small point at the center of the guide.",      icon = "Aimbot",    kind = "Display",  enabled = false},
        {title = "Preview scale",      tag = "Range",      description = "Set the minimum and maximum size of the preview.",    icon = "Sliders",   kind = "Limits",   enabled = true},
        {title = "Show labels",        tag = "Display",    description = "Display short labels beside the markers.",            icon = "Visuals",   kind = "Display",  enabled = false},
        {title = "Reset preview",      tag = "Shortcut",   description = "Choose a key to recenter the guide.",                  icon = "Reset",     kind = "Binding",  enabled = false},
    },
    { -- Triggerbot (index 4)
        {title = "Activation preview", tag = "Preview",   description = "Choose the states shown on the timing diagram.",      icon = "Triggerbot", kind = "Display",  enabled = true},
        {title = "Input sequence",     tag = "Filter",    description = "Select which inputs appear on the timeline.",         icon = "Filter",     kind = "Filter",   enabled = true},
        {title = "Distance filter",    tag = "Range",     description = "Set the maximum distance for activation.",             icon = "Flag",       kind = "Limits",   enabled = true},
        {title = "Activation binding", tag = "Input",     description = "Assign the key and select Hold or Toggle.",            icon = "Mouse",      kind = "Binding",  enabled = true},
        {title = "Burst timing",      tag = "Timing",    description = "Adjust spacing between pulses in a sequence.",         icon = "Pulse",      kind = "Timing",   enabled = true},
        {title = "Cooldown window",   tag = "Timing",     description = "Set a minimum pause between two activations.",         icon = "Clock",      kind = "Timing",   enabled = true},
        {title = "Input debounce",    tag = "Input",      description = "Ignore repeated inputs that arrive too close together.", icon = "Shield",   kind = "Timing",   enabled = false},
        {title = "Re-arm delay",      tag = "Recovery",   description = "Set the delay before the indicator is ready again.",   icon = "Reset",      kind = "Timing",   enabled = true},
        {title = "Ready indicator",   tag = "Display",    description = "Change the color of the ready state.",                icon = "Bolt",       kind = "Display",  enabled = true},
        {title = "Pulse fade",        tag = "Response",   description = "Tune the fade after each input pulse.",                icon = "Pulse",      kind = "Response", enabled = false},
        {title = "Event history",     tag = "History",   description = "Limit the number of events shown on the timeline.",     icon = "Sliders",    kind = "Limits",   enabled = false},
        {title = "Reset on release",  tag = "State",     description = "Return the preview to idle when the key is released.",  icon = "Reset",      kind = "Filter",   enabled = true},
    },
    { -- Visuals (index 5)
        {title = "Player overlay",        tag = "Primary module", description = "Choose what the player overlay displays.",   icon = "Visuals",  kind = "Display",  enabled = true},
        {title = "Adaptive sizing",       tag = "Adaptive",   description = "Tune overlay appearance as targets move.",          icon = "Pulse",    kind = "Response", enabled = true},
        {title = "Visible players only", tag = "Filter",     description = "Choose the conditions for showing a player label.", icon = "Visuals",  kind = "Filter",   enabled = true},
        {title = "Highlight local target", tag = "Priority", description = "Choose which marker gets the highlight color.",     icon = "Sliders",   kind = "Filter",   enabled = false},
        {title = "Render limit",         tag = "Range",     description = "Set how far the player overlay reaches.",           icon = "Range",    kind = "Limits",   enabled = true},
        {title = "Activation binding",   tag = "Input",     description = "Assign the key and select Hold or Toggle.",         icon = "Mouse",    kind = "Binding",  enabled = false},
        {title = "Label scale",          tag = "Overlay",   description = "Adjust the size of names and distance labels.",      icon = "Pulse",    kind = "Response", enabled = true},
        {title = "Health bar size",      tag = "Overlay",   description = "Set the thickness of each player's health bar.",     icon = "Gear",     kind = "Display",  enabled = true},
        {title = "Distance fade",        tag = "Range",     description = "Fade distant labels as they approach the render limit.", icon = "Filter", kind = "Response", enabled = false},
        {title = "Edge indicators",      tag = "Display",   description = "Show a marker when a label leaves the preview area.", icon = "Range",   kind = "Display",  enabled = true},
        {title = "Label duration",       tag = "Timing",    description = "Set how long a highlighted label stays visible.",    icon = "Clock",    kind = "Timing",   enabled = false},
        {title = "Color palette",        tag = "Color",     description = "Choose a tint for icons, outlines and labels.",      icon = "Palette",  kind = "Display",  enabled = true},
    },
}
-- ============================== Pen ==============================

local CARD_RADIUS = 21
local POP_RADIUS = 21
local INPUT_RADIUS = 13
local CORNER_RADIUS = 36

local FROST_HOLE = {44, 46, 51}   -- พื้นหลัง glass เฉลี่ย (ใช้เป็นสีของรูรั่วไอคอน)
local CARD_HOLE = {33, 34, 39}
local POPUP_HOLE = {28, 28, 36}

local Pen = {}
Pen.__index = Pen

function Pen.new(canvas, s, accent)
    return setmetatable({
        canvas = canvas, s = s,
        ox = 0, oy = 0,        -- ตำแหน่งหน้าต่างบนจอ (พิกเซล)
        alpha = 1, accent = accent or lilac,
        ty = 0,               -- ty: เลื่อนแนวตั้งชั่วคราว (popup appear)
        clipStack = {},
    }, Pen)
end

function Pen:p(x, y)
    return self.ox + x * self.s, self.oy + (y + self.ty) * self.s
end

-- คัดลอก pen พร้อมคูณ alpha (เทียบกับ Pen b=a ใน C++)
function Pen:fork(alphaMul)
    local b = setmetatable({}, Pen)
    for k, v in pairs(self) do b[k] = v end
    b.alpha = self.alpha * alphaMul
    return b
end

function Pen:box(x, y, w, h, col, opacity, radius)
    opacity = opacity or 1
    if w <= 0 or h <= 0 or self.alpha * opacity < .004 then return end
    local cr = self.clipRect
    if cr then
        local x2, y2 = x + w, y + h
        if x2 <= cr.x or y2 <= cr.y or x >= cr.x + cr.w or y >= cr.y + cr.h then return end
        x = math.max(x, cr.x); y = math.max(y, cr.y)
        x2 = math.min(x2, cr.x + cr.w); y2 = math.min(y2, cr.y + cr.h)
        w, h = x2 - x, y2 - y
    end
    local X, Y = self:p(x, y)
    self.canvas:rect(X, Y, w * self.s, h * self.s, col, self.alpha * opacity, (radius or 0) * self.s)
end

function Pen:edge(x, y, w, h, col, opacity, radius, thick)
    opacity = opacity or 1
    if w <= 0 or h <= 0 or self.alpha * opacity < .004 then return end
    local cr = self.clipRect
    if cr then
        local x2, y2 = x + w, y + h
        if x2 <= cr.x or y2 <= cr.y or x >= cr.x + cr.w or y >= cr.y + cr.h then return end
        x = math.max(x, cr.x); y = math.max(y, cr.y)
        x2 = math.min(x2, cr.x + cr.w); y2 = math.min(y2, cr.y + cr.h)
        w, h = x2 - x, y2 - y
    end
    local X, Y = self:p(x, y)
    self.canvas:rect(X, Y, w * self.s, h * self.s, col, self.alpha * opacity,
        (radius or 0) * self.s, true, (thick or 1) * self.s)
end

function Pen:disc(x, y, r, col, opacity, thick)
    opacity = opacity or 1
    if r <= 0 or self.alpha * opacity < .004 then return end
    local cr = self.clipRect
    if cr then
        if x + r <= cr.x or y + r <= cr.y or x - r >= cr.x + cr.w or y - r >= cr.y + cr.h then return end
    end
    local X, Y = self:p(x, y)
    if thick then
        self.canvas:circle(X, Y, r * self.s, col, self.alpha * opacity, true, thick * self.s)
    else
        self.canvas:circle(X, Y, r * self.s, col, self.alpha * opacity)
    end
end

-- Liang-Barsky line clip
function Pen:line(x1, y1, x2, y2, col, opacity, w)
    opacity = opacity or 1
    if self.alpha * opacity < .004 then return end
    local cr = self.clipRect
    if cr then
        local t0, t1 = 0, 1
        local dx, dy = x2 - x1, y2 - y1
        local P = {-dx, dx, -dy, dy}
        local Q = {x1 - cr.x, cr.x + cr.w - x1, y1 - cr.y, cr.y + cr.h - y1}
        local ok = true
        for i = 1, 4 do
            if not ok then break end
            if P[i] == 0 then
                if Q[i] < 0 then ok = false end
            else
                local r = Q[i] / P[i]
                if P[i] < 0 then
                    if r > t1 then ok = false
                    elseif r > t0 then t0 = r end
                else
                    if r < t0 then ok = false
                    elseif r < t1 then t1 = r end
                end
            end
        end
        if not ok then return end
        local nx1, ny1 = x1 + t0 * dx, y1 + t0 * dy
        x2, y2 = x1 + t1 * dx, y1 + t1 * dy
        x1, y1 = nx1, ny1
    end
    local X1, Y1 = self:p(x1, y1)
    local X2, Y2 = self:p(x2, y2)
    self.canvas:line(X1, Y1, X2, Y2, col, self.alpha * opacity, (w or 1) * self.s)
end

function Pen:width(txt, size, bold)
    if txt == nil or txt == "" then return 0 end
    return self.canvas:measure(txt, size * 1.065 * self.s, bold) / self.s
end

function Pen:text(txt, x, cy, size, col, opacity, align, bold, maxw)
    opacity = opacity or 1
    if txt == nil or txt == "" or self.alpha * opacity < .004 then return end
    local w = self:width(txt, size, bold)
    if maxw and maxw > 0 and w > maxw then
        size = size * maxw / w
        w = maxw
    end
    local px = size * 1.065 * self.s
    local x0 = x - (align or 0) * w
    local cr = self.clipRect
    if cr then
        local half = px * .5 / self.s
        if x0 > cr.x + cr.w or x0 + w < cr.x or cy - half < cr.y or cy + half > cr.y + cr.h then
            return
        end
    end
    local X = self.ox + math.floor(x0 * self.s + .5)
    local Y = self.oy + math.floor((cy + self.ty) * self.s - px * .5 + .5) - 1
    self.canvas:text(txt, X, Y, px, col, self.alpha * opacity, false, bold, false)
end

function Pen:icon(glyph, x, y, size, col, opacity, hole)
    opacity = opacity or 1
    if self.alpha * opacity < .004 then return end
    local cr = self.clipRect
    if cr then
        if x + size < cr.x or x - size > cr.x + cr.w or y + size < cr.y or y - size > cr.y + cr.h then
            return
        end
    end
    local X, Y = self:p(x, y)
    drawGlyph(self.canvas, glyph, X, Y, size * self.s, col, self.alpha * opacity,
        hole or CARD_HOLE)
end

function Pen:clip(x, y, w, h)
    local new
    if self.clipRect then
        local x2, y2 = x + w, y + h
        local cx2, cy2 = self.clipRect.x + self.clipRect.w, self.clipRect.y + self.clipRect.h
        if x >= cx2 or y >= cy2 or x2 <= self.clipRect.x or y2 <= self.clipRect.y then
            new = {x = x, y = y, w = 0, h = 0}
        else
            local nx = math.max(x, self.clipRect.x)
            local ny = math.max(y, self.clipRect.y)
            new = {x = nx, y = ny, w = math.min(x2, cx2) - nx, h = math.min(y2, cy2) - ny}
        end
    else
        new = {x = x, y = y, w = w, h = h}
    end
    if self.clipRectStack == nil then self.clipRectStack = {} end
    table.insert(self.clipRectStack, self.clipRect)
    self.clipRect = new
end

function Pen:endclip()
    if self.clipRectStack and #self.clipRectStack > 0 then
        self.clipRect = table.remove(self.clipRectStack)
    else
        self.clipRect = nil
    end
end

function Pen:glow(x, y, w, h, radius, col, amt, spread)
    for i = 1, 13 do
        local t = i / 13
        local d = spread * t
        self:box(x - d, y - d, w + 2 * d, h + 2 * d, col, amt * (1 - t) * (1 - t) * .28, radius + d)
    end
end

-- gradient แนวตั้ง (แทน AddRectFilledMultiColor)
function Pen:fade(x, y, w, h, col, top, bottom)
    local n = 10
    for i = 0, n - 1 do
        local a = lerp(top, bottom, (i + .5) / n)
        self:box(x, y + h * i / n, w, h / n + 1, col, a, 0)
    end
end

-- แถบเฉียงที่ขอบขวาของการ์ด (แสงสะท้อน)
function Pen:hatch(right, y, strength)
    local r, inset = CARD_RADIUS, 2
    local function topv(d)
        local v = inset
        if d < r - inset then
            local t = .5 * (r - inset) * (r - inset) - .25 * d * d
            v = r - d * .5 - math.sqrt(math.max(0, t))
        end
        return v
    end
    for i = 0, 15 do
        local d = i * 13 - 6
        local light = unit(1 - d / 204)
        for pass = 0, 1 do
            local width = pass == 1 and 5.8 or 13
            local va = topv(d + width)
            local vb = topv(d)
            local x1, y1 = right - d - width - va, y + va
            local x2, y2 = right - d - vb, y + vb
            local x3, y3 = right - d - 59, y + 59
            local x4, y4 = right - d - width - 59, y + 59
            local a = strength * light * light * (pass == 1 and .39 or .13)
            local fadeA = unit(1 - ((y1 + y2 + y3) / 3 - y) / 58)
            local fadeB = unit(1 - ((y1 + y3 + y4) / 3 - y) / 58)
            local X1, Y1 = self:p(x1, y1)
            local X2, Y2 = self:p(x2, y2)
            local X3, Y3 = self:p(x3, y3)
            local X4, Y4 = self:p(x4, y4)
            self.canvas:triangle(X1, Y1, X2, Y2, X3, Y3, self.accent, a * fadeA)
            self.canvas:triangle(X1, Y1, X3, Y3, X4, Y4, self.accent, a * fadeB)
        end
    end
end

-- พื้นหลัง popup: เงา + กรอบขาว + gradient
function Pen:pop(x, y, w, h)
    self:glow(x, y + 5, w, h, POP_RADIUS, black, .54, 30)
    self:box(x, y, w, h, white, .982, POP_RADIUS)
    local n = 12
    for i = 0, n - 1 do
        local t = .42 * .5 + .8 * (i + .5) / n
        local col = colmix({38, 38, 47}, {18, 17, 23}, t)
        self:box(x, y + h * i / n, w, h / n + 1, col, .9, 0)
    end
    self:edge(x, y, w, h, white, .115, POP_RADIUS)
end

-- gradient ทั่วไป (แทน vertex recolor ของ ImGui)
function Pen:ramp(x, y, w, h, radius, from, to, vertical, fadeIn)
    local n = 12
    for i = 0, n - 1 do
        local t = (i + .5) / n
        local col = colmix(from, to, t)
        local a = fadeIn and t or 1
        if vertical then
            self:box(x, y + h * i / n, w, h / n + 1, col, a, 0)
        else
            self:box(x + w * i / n, y, w / n + 1, h, col, a, 0)
        end
    end
end

-- ลูกศรชี้ตำแหน่ง (โหมดบันทึกภาพ)
function Pen:pointer(x, y)
    local ax, ay = x, y
    local bx, by = x + 1, y + 18
    local cx, cy2 = x + 5, y + 14
    local dx, dy = x + 8, y + 20
    local ex, ey = x + 11, y + 18
    local fx, fy = x + 8, y + 12
    local gx, gy = x + 14, y + 12
    local pts = {{ax, ay}, {bx, by}, {cx, cy2}, {dx, dy}, {ex, ey}, {fx, fy}, {gx, gy}, {ax, ay}}
    for i = 2, #pts do
        self:line(pts[i - 1][1], pts[i - 1][2], pts[i][1], pts[i][2], black, .9, 3)
    end
    local X1, Y1 = self:p(ax, ay)
    local X2, Y2 = self:p(bx, by)
    local X3, Y3 = self:p(gx, gy)
    self.canvas:triangle(X1, Y1, X2, Y2, X3, Y3, white, self.alpha)
    local XC, YC = self:p(cx, cy2)
    local XD, YD = self:p(dx, dy)
    local XE, YE = self:p(ex, ey)
    local XF, YF = self:p(fx, fy)
    self.canvas:triangle(XC, YC, XD, YD, XF, YF, white, self.alpha)
    self.canvas:triangle(XD, YD, XE, YE, XF, YF, white, self.alpha)
end
-- ============================== Model ==============================

local POPUP_NAMES = {
    none = true, search = true, settings = true, history = true,
    mode = true, modules = true, colorpicker = true, help = true, info = true,
}

local function newView(page, tab, focus, expanded, expand, scrollTo, scroll)
    return {
        page = page or 2, tab = tab or 0, focus = focus or 0,
        expanded = (expanded == nil) and true or expanded,
        expand = expand or 1, scrollTo = scrollTo or 0, scroll = scroll or 0,
    }
end

local function copyView(v)
    return {
        page = v.page, tab = v.tab, focus = v.focus, expanded = v.expanded,
        expand = v.expand, scrollTo = v.scrollTo, scroll = v.scroll,
    }
end

local function newValues(card)
    local v = {}
    v.enabled = card.enabled or false
    v.knob = v.enabled and 1 or 0
    v.flags = {true, false, true, true, false, false, false, true}
    v.check = {1, 0, 1, 1, 0, 0, 0, 1}
    v.value = {.18, .68, .6, .8, .3, .62, .72, .41}
    if card.kind == "Response" then
        v.value = {.72, .73, .69, .34, .22, .33, .87, .44}
    end
    v.hue, v.saturation, v.light, v.alpha = .946, .88, .96, 1
    v.mode = 2
    v.modules = 7
    v.key = nil
    return v
end

local Model = {}
Model.__index = Model

function Model.new()
    local m = setmetatable({}, Model)
    m.now = newView()
    m.prev = newView()
    m.data = {}
    for p = 0, 5 do
        m.data[p] = {}
        for i = 0, 11 do
            m.data[p][i] = newValues(Catalog.Cards[p + 1][i + 1])
        end
    end
    m.target, m.held, m.slider, m.binding = 2, 0, 0, -1
    m.time, m.travel, m.start, m.position, m.transition = 0, 1, 2, 2, 1
    m.tabX, m.tabW = 797, 90
    m.transparency = .14
    m.motion, m.mouseDown, m.press, m.release = true, false, false, false
    m.locked, m.record, m.popupLayer, m.typing, m.firstSearch = false, false, false, false, false
    m.dt, m.x, m.y, m.navWheel, m.wheel = 1 / 60, 0, 0, 0, 0
    m.hover, m.hot = {}, {}
    for i = 0, 2047 do m.hover[i] = 0; m.hot[i] = false end
    m.popup = "none"
    m.px, m.py, m.pw, m.ph, m.appear = 0, 0, 0, 0, 0
    m.query, m.result, m.info = "", 0, ""
    m.log, m.matching, m.count = {}, {}, 0
    m.request = "none"
    return m
end

function Model:note(msg)
    table.insert(self.log, 1, msg)
    if #self.log > 5 then table.remove(self.log) end
end

function Model:close()
    self.popup = "none"
    self.binding = -1
    self.slider = 0
    self.held = 0
    self.typing = false
end

function Model:show(what, x, y, w, h)
    self:close()
    self.popup = what
    self.px, self.py, self.pw, self.ph = x, y, w, h
    self.appear = 0
    if what == "search" then
        self.query = ""
        self.result = 0
        self.firstSearch = true
    end
end

function Model:settingsPopup()
    self:show("settings", 728, 54, 292, 266)
end

function Model:select(dest, tab, focus)
    tab = tab or 0
    if focus == nil then focus = -1 end
    self:close()
    self.prev = copyView(self.now)
    self.transition = 0
    if dest ~= self.target then
        self.start = self.position
        self.target = dest
        self.travel = 0
    end
    self.now = newView(wrap(dest), tab, focus, focus >= 0, focus >= 0 and 1 or 0, 0, 0)
end

function Model:expandCard(i)
    self:close()
    local n = self.now
    if n.focus == i and n.expanded then
        n.expanded = false
    else
        n.focus = i
        n.expanded = true
    end
end

function Model:inside(a, b, w, h)
    return self.x >= a and self.x < a + w and self.y >= b and self.y < b + h
end

function Model:over(a, b, w, h)
    if self.locked then return false end
    if self.popupLayer ~= (self.popup ~= "none") then return false end
    return self:inside(a, b, w, h)
end

function Model:button(id, a, b, w, h)
    if not self:over(a, b, w, h) then return false end
    self.hot[id] = true
    if self.press then self.held = id end
    if self.release and self.held == id then
        self.held = 0
        return true
    end
    return false
end

function Model:light(id)
    local m = 1
    if self.held == id and self.mouseDown then m = .48 end
    return self.hover[id] * m
end

function Model:appr(pos, to, rate)
    if self.motion then
        pos = lerp(pos, to, 1 - math.exp(-self.dt * rate))
    else
        pos = to
    end
    if math.abs(pos - to) < .0006 then pos = to end
    return pos
end

-- ตัวแปรสถานะกลาง (กำหนดโดย window ทุกเฟรม)
local u = nil
local activeWindow = nil

-- forward declarations (กำหนดค่าในส่วน frost ภายหลัง)
local drawFrost, fadeFrost
local frostRings = 3   -- จำนวนชั้นวงรีต่อจุดแสง (ลดลงได้เพื่อ perf)

local function keyIn(input, name)
    local keys = input.pressedKeys
    if not keys then return false end
    for i = 1, #keys do
        if keys[i] == name then return true end
    end
    return false
end

local function searchResults(m)
    local q = string.lower(m.query or "")
    m.count = 0
    for p = 0, 5 do
        for i = 0, 11 do
            local j = wrap(m.now.page + p)
            local card = Catalog.Cards[j + 1][i + 1]
            local line = Catalog.Pages[j + 1].name .. " " .. card.title .. " " .. card.tag
            if q == "" or string.find(string.lower(line), q, 1, true) then
                m.count = m.count + 1
                m.matching[m.count] = j * 12 + i
            end
        end
    end
    m.result = clamp(m.result, 0, math.max(0, m.count - 1))
    m.ph = 46 + clamp(m.count, 1, 7) * 43
end

local function inputSearch(m, input)
    local q = m.query
    if keyIn(input, "Backspace") and #q > 0 then
        q = string.sub(q, 1, #q - 1)
        m.result = 0
    end
    local chars = input.chars
    if chars then
        for i = 1, #chars do
            local ch = chars[i]
            local code = string.byte(ch)
            if #q < 79 and not input.ctrl and code >= 32 and code <= 126 then
                q = q .. ch
                m.result = 0
            end
        end
    end
    m.query = q
    searchResults(m)
    local delta = (keyIn(input, "DownArrow") and 1 or 0) - (keyIn(input, "UpArrow") and 1 or 0)
    if m:inside(m.px, m.py, m.pw, m.ph) then
        delta = delta - (input.wheel or 0)
    end
    if m.count > 0 then
        m.result = wrap(m.result + delta, m.count)
        if keyIn(input, "Return") then
            local id = m.matching[m.result + 1]
            m:select(m.target + wrap(math.floor(id / 12) - m.now.page + 3) - 3, 0, id % 12)
        end
    end
end

function Model:update(input)
    self.dt = clamp(input.dt, .0001, .075)
    self.time = self.time + self.dt
    self.x = input.mouseX / input.scale
    self.y = input.mouseY / input.scale
    self.mouseDown = input.mouseDown
    self.press = input.press
    self.release = input.release
    self.wheel = input.wheel or 0
    self.request = "none"
    self.popupLayer = false
    self.locked = false
    for i = 0, 2047 do
        self.hover[i] = self:appr(self.hover[i], self.hot[i] and 1 or 0, 20)
        self.hot[i] = false
    end
    if self.popup ~= "none" and self.press
        and not self:inside(self.px, self.py, self.pw, self.ph)
        and not (self.popup == "search" and self:inside(662, 5, 270, 42)) then
        self:close()
        self.press = false
        self.locked = true
    end
    if self.binding >= 0 then
        local keys = input.pressedKeys
        if keys and #keys > 0 then
            local k = keys[1]
            if k ~= "Escape" then
                local card = self.data[self.now.page][self.binding]
                if k == "Backspace" then card.key = nil else card.key = k end
            end
            self.binding = -1
        end
        if self.press then self.binding = -1 end
    elseif keyIn(input, "Escape") or input.rightClick then
        if self.popup ~= "none" then
            self:close()
        elseif self.now.expanded then
            self:expandCard(self.now.focus)
        elseif keyIn(input, "Escape") then
            self.request = "Close"
        end
    elseif self.popup == "search" then
        inputSearch(self, input)
    elseif self.popup == "none" and not self.locked then
        if input.ctrl and keyIn(input, "F") then
            self:show("search", 566, 49, 368, 347)
            searchResults(self)
        elseif keyIn(input, "UpArrow") then
            self:select(self.target - 1)
        elseif keyIn(input, "DownArrow") then
            self:select(self.target + 1)
        elseif keyIn(input, "LeftArrow") then
            self:select(self.target, wrap(self.now.tab - 1, 3))
        elseif keyIn(input, "RightArrow") then
            self:select(self.target, wrap(self.now.tab + 1, 3))
        elseif keyIn(input, "Return") and not self.now.expanded then
            self:expandCard(self.now.tab * 4)
        elseif self:inside(0, 55, 267, 585) and (input.wheel or 0) ~= 0 then
            self.navWheel = self.navWheel - (input.wheel or 0)
            if math.abs(self.navWheel) >= .95 then
                local steps = math.floor(self.navWheel + .5)
                self.navWheel = self.navWheel - steps
                self:select(self.target + steps)
            end
        end
    end
    local d = self.motion and self.dt or 1
    self.travel = unit(self.travel + d / .34)
    self.position = lerp(self.start, self.target, 1 - (1 - self.travel) ^ 3.8)
    self.transition = unit(self.transition + d / .43)
    self.now.expand = unit(self.now.expand + d * (self.now.expanded and 3.15 or -3.35))
    self.appear = unit(self.appear + d / .15)
    for p = 0, 5 do
        for i = 0, 11 do
            local v = self.data[p][i]
            v.knob = unit(v.knob + (v.enabled and 1 or -1) * d / .17)
            for k = 1, 8 do
                v.check[k] = unit(v.check[k] + (v.flags[k] and 1 or -1) * d / .13)
            end
        end
    end
end
-- ============================== chrome ==============================

-- รางนำทางวงกลมด้านซ้าย (โค้ง arc + ป้ายหน้าเลื่อนตาม)
local function rail(a)
    local mid, step = 291, 82.5
    a:clip(2, 55, 272, 585)
    for i = 0, 121 do
        local p = -.38 + i * .00745
        local q = p + .00737
        local y1 = mid + 636 * math.sin(p)
        local y2 = mid + 636 * math.sin(q)
        local x1 = 817 - 636 * math.cos(p)
        local x2 = 817 - 636 * math.cos(q)
        local opacity = unit((y1 - 66) / 63) * unit((600 - y1) / 73)
        a:line(x1, y1, x2, y2, white, .22 * opacity, 1.3)
        if i % 3 == 0 then
            a:disc(x1, y1, 1.65, a.accent, .35 * opacity)
        end
    end
    local base = math.floor(u.position)
    for i = base - 3, base + 5 do
        local idx = wrap(i)
        local d = i - u.position
        local y = mid + step * d
        local iconX = 138 + 6.37 * d * d
        local vis = smooth((y - 60) / 58) * smooth((608 - y) / 64)
        if vis >= .01 then
            local q = 1 - smooth(math.abs(d))
            local page = Catalog.Pages[idx + 1]
            local hover = u:light(20 + idx)
            local width = math.min(iconX - 40, a:width(page.name, 20) + 15)
            if u:button(20 + idx, iconX - 37 - width, y - 32, width + 69, 64) then
                if i ~= u.target then
                    u:select(i)
                elseif u.now.expanded then
                    u:expandCard(u.now.focus)
                elseif u.now.tab ~= 0 then
                    u:select(i)
                end
            end
            local intensity = vis * (.81 + .19 * math.max(hover, q))
            local w = 38 + 20 * q
            a:glow(iconX - w / 2, y - 22, w, 44, 21, a.accent, .26 * vis * q, 24)
            a:box(iconX - w / 2, y - 22, w, 44, colmix(a.accent, white, .16),
                vis * (.92 * q + .095 * hover), 21)
            local navHole = colmix(FROST_HOLE, colmix(a.accent, white, .16), .9)
            a:icon(page.icon, iconX, y, 18 + 1.6 * q, colmix(body, ink, q), intensity, navHole)
            a:text(page.name, iconX - 32 - 7 * q, y, 20, colmix(body, white, q), intensity, 1, false, iconX - 40 - 7 * q)
        end
    end
    a:glow(171, 288, 20, 6, 3, a.accent, .38, 13)
    a:box(171, 288, 20, 6, colmix(a.accent, white, .18), .95, 4)
    a:endclip()
end

-- หัวเรื่อง + แท็บ General / ... / Misc พร้อมแถบไฮไลต์เลื่อนตาม
local function heading(a)
    local p = Catalog.Pages[u.now.page + 1]
    a:text("Features", 31, 26, 17, body, .86)
    a:text("/", 110, 26, 17, soft, .6)
    a:text(p.name, 132, 26, 17, body)
    local t = outCubic(u.transition)
    a:text(p.name, 280, 86 + 9 * (1 - t), 29, white, .56 + .44 * t)
    a:text(p.description, 280, 113 + 8 * (1 - t), 17.4, soft, .33 + .64 * t)
    local labels = {"General", p.middleTab, "Misc"}
    local center = {798, 894, 984}
    local w = {88, 94, 63}
    local shift = math.max(0, a:width(labels[2], 17) - 65)
    center[1] = center[1] - shift
    center[2] = center[2] - shift * .5
    w[2] = w[2] + shift
    u.tabX = u:appr(u.tabX, center[u.now.tab + 1], 21)
    u.tabW = u:appr(u.tabW, w[u.now.tab + 1], 20)
    a:glow(u.tabX - u.tabW / 2, 82, u.tabW, 30, 15, a.accent, .22, 12)
    a:box(u.tabX - u.tabW / 2, 82, u.tabW, 30, a.accent, .56, 15)
    a:edge(u.tabX - u.tabW / 2, 82, u.tabW, 30, white, .055, 15)
    for i = 0, 2 do
        if u:button(30 + i, center[i + 1] - w[i + 1] * .5, 76, w[i + 1], 44)
            and i ~= u.now.tab then
            u:select(u.target, i)
        end
        local op
        if u.now.tab == i then op = 1 else op = .73 + .27 * u:light(30 + i) end
        a:text(labels[i + 1], center[i + 1], 97, 17, white, op, .5)
    end
end

-- ช่องค้นหา + กระดิ่ง + เฟืองตั้งค่า
local function tools(a)
    local open = u.popup == "search"
    if u:button(51, 664, 10, 261, 33) then
        u:show("search", 566, 49, 368, 347)
        searchResults(u)
    end
    a:box(664, 10, 261, 33, black, .33 + .12 * u:light(51), 16.5)
    a:edge(664, 10, 261, 33, open and a.accent or white,
        open and .67 or .044 + .07 * u:light(51), 16.5)
    a:icon("Search", 682, 26, 15, body, .9, {40, 41, 47})
    a:clip(699, 10, 213, 33)
    if not open or u.query == "" then
        a:text("Search everything...", 700, 26, 17, soft, .93)
    end
    local w = a:width(u.query, 17)
    local tx = 700 - math.max(0, w - 204)
    if open then
        a:text(u.query, tx, 26, 17, white)
        if math.fmod(u.time, 1) < .6 then
            a:box(tx + w, 17, 1.3, 19, a.accent)
        end
    end
    a:endclip()
    for i = 0, 1 do
        local x = 956 + i * 43
        if u:button(52 + i, x - 18, 8, 36, 36) then
            if i == 1 then
                u:settingsPopup()
            else
                u:show("history", 678, 52, 340, 248)
            end
        end
        local selected = u.popup == (i == 1 and "settings" or "history")
        local active = selected and 1 or u:light(52 + i)
        a:disc(x, 26, 17, black, .29 + .14 * active)
        a:disc(x, 26, 16.75, colmix(white, a.accent, active), .055 + .25 * active, 1)
        a:icon(i == 1 and "Gear" or "Bell", x, 26, 16, colmix(body, a.accent, active), 1, {40, 41, 47})
    end
end

-- ลิงก์ท้ายหน้าต่าง
local function footer(a)
    local links = {"Support", "YouTube", "Discord", "TikTok"}
    local x = {43, 178, 300, 411}
    local icons = {"Support", "YouTube", "Discord", "TikTok"}
    for i = 1, 4 do
        local w = a:width(links[i], 17)
        if u:button(60 + i - 1, x[i] - 17, 650, w + 45, 43) then
            if i == 1 then
                u:show("help", 23, 396, 395, 247)
            else
                u.info = links[i]
                u:show("info", x[i] - 32, 516, 352, 126)
            end
        end
        local col = colmix(body, a.accent, u:light(60 + i - 1))
        a:icon(icons[i], x[i], 670, 16, col, .86, FROST_HOLE)
        a:text(links[i], x[i] + 17, 670, 17, col, .86)
    end
    a:text("v1.1", 1012, 670, 16, soft, .94, 1)
end

local function drawChrome(a)
    a:box(0, 0, 1040, 53, black, .238, CORNER_RADIUS)
    a:line(6, 53, 1034, 53, white, .033)
    a:box(0, 646, 1040, 50, black, .20, CORNER_RADIUS)
    a:line(6, 646, 1034, 646, white, .025)
    rail(a)
    heading(a)
    tools(a)
    footer(a)
end
-- ============================== cards ==============================

local modesList = {"Hold key", "Toggle key", "While aiming", "Always"}
local modulesList = {"Aim assistance", "Player overlay", "Movement", "Input timing", "Hotkeys"}

local function tint(v)
    local r, g, b = hsvToRgb(v.hue, v.saturation, v.light)
    return {r * 255, g * 255, b * 255}
end

local function notifyToggle(page, idx, title, enabled)
    local win = activeWindow
    if win and win.OnToggle then
        pcall(win.OnToggle, win, page, idx, title, enabled)
    end
end

local function notifyValue(page, idx, key, value)
    local win = activeWindow
    if win and win.OnValue then
        pcall(win.OnValue, win, page, idx, key, value)
    end
end

-- สวิตช์เลื่อน (track + ปุ่มกลม)
function switchTrack(a, x, y, progress, h)
    local k = smooth(progress)
    a:glow(x - 15, y - 8, 30, 16, 8, a.accent, .35 * k + .19 * h, 17)
    a:box(x - 17, y - 9, 34, 18, colmix({17, 15, 23}, a.accent, k), .86 + .12 * h, 10)
    a:edge(x - 17, y - 9, 34, 18, white, .055 + .09 * h, 10)
    local cx = x - 8 + k * 16
    a:disc(cx, y + 1, 7, black, .19)
    a:disc(cx, y, 6.65, white, .65 + .35 * k)
end

local function toggle(a, id, x, y, v, cardTitle, page, cardIdx)
    if u:button(id, x - 25, y - 22, 53, 44) then
        v.enabled = not v.enabled
        u:note(cardTitle .. (v.enabled and "   /   On" or "   /   Off"))
        notifyToggle(page, cardIdx, cardTitle, v.enabled)
    end
    switchTrack(a, x, y, v.knob, u:light(id))
end

local function checkbox(a, v, idx, x, y, text)
    local id = 610 + idx
    if u:button(id, x - 4, y - 15, 316, 31) then
        v.flags[idx + 1] = not v.flags[idx + 1]
    end
    local q = smooth(v.check[idx + 1])
    local h = u:light(id)
    a:glow(x, y - 8, 17, 17, 6, a.accent, .21 * q, 10)
    a:box(x, y - 8.5, 17, 17, colmix({9, 8, 13}, a.accent, q), .60 + .34 * q, 6)
    a:edge(x, y - 8.5, 17, 17, white, .04 + .25 * h, 6)
    if q > .01 then
        a:icon("Check", x + 8.5, y, 13 * q, white, q, CARD_HOLE)
    end
    a:text(text, x + 27, y, 18, colmix(body, white, h), .95)
end

-- slider: container[key] คือค่าที่แก้ไข (อ้างอิงแบบ C++ float&)
local function slider(a, container, key, idx, x, y, text, w)
    if w == nil then w = 323 end
    local id = 640 + idx
    local value = container[key]
    if value == nil then value = 0 end
    local hover = u:over(x - 5, y + 9, w + 10, 29)
    if hover then
        u.hot[id] = true
        if u.press then u.slider = id end
    end
    local drag = u.slider == id and not u.locked
    if drag then
        value = math.floor(unit((u.x - x) / w) * 100 + .5) * .01
        container[key] = value
        notifyValue(u.now.page, u.now.focus, key, value)
    end
    local h = drag and 1 or u:light(id)
    local str = fmtPercent(value)
    a:text(text, x, y, 18, body)
    a:text(str, x + w, y, 17, soft, .87 + .13 * h, 1)
    a:box(x, y + 21, w, 6, black, .38, 4)
    a:glow(x, y + 21, w * value, 6, 3, a.accent, .16 + .15 * h, 7)
    a:box(x, y + 21, w * value, 6, a.accent, .95, 4)
    a:disc(x + w * value, y + 24, 6.5 + h * 1.6, ink, .5)
    a:disc(x + w * value, y + 24, 4.6 + h * 1.6, white, 1)
end

local function dropdown(a, v, multi, x, y, title)
    local id = multi and 682 or 681
    local chosen
    if multi then
        local parts = {}
        for i = 1, 5 do
            if math.floor(v.modules / 2 ^ (i - 1)) % 2 == 1 then
                parts[#parts + 1] = modulesList[i]
            end
        end
        chosen = #parts > 0 and table.concat(parts, ", ") or "None"
        if a:width(chosen, 17) > 287 then
            while #chosen > 3 and a:width(chosen, 17) > 265 do
                chosen = string.sub(chosen, 1, #chosen - 1)
            end
            chosen = chosen .. "..."
        end
    else
        chosen = modesList[v.mode + 1]
    end
    a:text(title, x, y, 18, body)
    if u:button(id, x, y + 12, 323, 33) then
        u:show(multi and "modules" or "mode", x, y + 48, 323, multi and 191 or 156)
    end
    a:box(x, y + 12, 323, 33, black, .27 + .13 * u:light(id), INPUT_RADIUS)
    a:edge(x, y + 12, 323, 33, white, .032 + .095 * u:light(id), INPUT_RADIUS)
    a:text(chosen, x + 10, y + 28, 17, body)
    a:icon("Down", x + 306, y + 29, 12, body, 1, {22, 22, 28})
end

-- รายละเอียดของการ์ดที่ขยาย (3 แบบตาม kind)
local function details(a, card, v, y)
    local x, r = 306, 666
    if card.kind == "Limits" or card.kind == "Filter" then
        local limits = card.kind == "Limits"
        dropdown(a, v, false, x, y + 139, "Activation mode")
        dropdown(a, v, true, r, y + 139, "Active modules")
        checkbox(a, v, 0, x, y + 212, limits and "Prevent repeated actions" or "Require a match")
        checkbox(a, v, 1, r, y + 212, limits and "Check input state" or "Skip empty entries")
        a:text(limits and "Limits" or "Filter", 300, y + 250, 18, soft)
        checkbox(a, v, 2, x, y + 289, limits and "Use custom limits" or "Include selected items")
        checkbox(a, v, 3, r, y + 289, "Use profile defaults")
        slider(a, v.value, 1, 0, x, y + 320, limits and "Minimum distance" or "Lower bound")
        slider(a, v.value, 2, 1, r, y + 320, limits and "Maximum distance" or "Upper bound")
        slider(a, v.value, 3, 2, x, y + 374, limits and "Near threshold" or "Match threshold")
        slider(a, v.value, 4, 3, r, y + 374, limits and "Far threshold" or "Priority")
        checkbox(a, v, 4, x, y + 434, limits and "Clamp to valid range" or "Hide duplicates")
        checkbox(a, v, 5, r, y + 434, limits and "Apply range hysteresis" or "Preserve order")
        checkbox(a, v, 6, x, y + 471, limits and "Scale by distance" or "Include disabled items")
        checkbox(a, v, 7, r, y + 471, limits and "Invert distance test" or "Invert selection")
    elseif card.kind == "Binding" then
        a:text("Activation key", x, y + 143, 18, body)
        if u:button(692, x, y + 162, 108, 33) then
            u.binding = u.now.focus
        end
        local keyName
        if u.binding >= 0 then
            keyName = "Press key"
        elseif v.key == nil then
            keyName = "—"
        else
            keyName = v.key
        end
        a:box(x, y + 162, 108, 33, black, .35, INPUT_RADIUS)
        a:edge(x, y + 162, 108, 33, a.accent,
            u.binding >= 0 and .9 or .15 + u:light(692) * .3, INPUT_RADIUS)
        a:text(keyName, x + 54, y + 178, 17, body, 1, .5, false, 98)
        for i = 0, 1 do
            local left = x + 117 + i * 78
            if u:button(693 + i, left, y + 162, 74, 33) then
                v.mode = i
            end
            local on = (v.mode == 1) == (i == 1)
            a:box(left, y + 162, 74, 33, on and a.accent or black,
                on and .52 or .17 + u:light(693 + i) * .15, 16.5)
            a:text(i == 1 and "Toggle" or "Hold", left + 37, y + 178, 17, body, 1, .5)
        end
        checkbox(a, v, 0, x, y + 227, "Use activation binding")
        checkbox(a, v, 1, r, y + 146, "Respect cooldown")
        dropdown(a, v, true, r, y + 186, "Active modules")
        a:text("Activation", 300, y + 275, 18, soft)
        checkbox(a, v, 2, x, y + 319, "While activation is held")
        checkbox(a, v, 3, r, y + 319, "Reset on release")
        slider(a, v.value, 1, 0, x, y + 352, "Activation delay")
        slider(a, v.value, 2, 1, r, y + 352, "Release window")
        checkbox(a, v, 4, x, y + 413, "Ignore repeated input")
        checkbox(a, v, 5, r, y + 413, "Show input state")
    else
        local display = card.kind == "Display"
        local timing = card.kind == "Timing"
        local name1 = "Fade speed"
        if display then name1 = "Opacity" elseif timing then name1 = "Delay" end
        local name2 = "Overlay quality"
        if display then name2 = "Scale" elseif timing then name2 = "Duration" end
        slider(a, v.value, 1, 0, x, y + 140, name1)
        slider(a, v.value, 2, 1, x, y + 195, name2)
        a:text("Overlay tint", r, y + 143, 18, body)
        if u:button(698, r + 287, y + 122, 45, 43) then
            u:show("colorpicker", 799, 289, 216, 342)
        end
        a:disc(r + 312.5, y + 143.5, 11, white, .25)
        a:disc(r + 312.5, y + 143.5, 11, tint(v), v.alpha)
        a:disc(r + 312.5, y + 143.5, 12, white, .16 + u:light(698) * .6, 1.3)
        if display then
            checkbox(a, v, 4, r, y + 195, "Only for this profile")
        end
        a:text("Response", 300, y + 250, 18, soft)
        slider(a, v.value, 3, 2, x, y + 285, "Ramp-in time")
        slider(a, v.value, 4, 3, r, y + 285, "Ramp-out time")
        slider(a, v.value, 5, 4, x, y + 341, "Minimum response")
        slider(a, v.value, 6, 5, r, y + 341, "Maximum response")
        checkbox(a, v, 0, x, y + 400, "Smooth transitions")
        checkbox(a, v, 1, r, y + 400, "Keep last stable value")
        slider(a, v.value, 7, 6, x, y + 431, "Acceleration")
        slider(a, v.value, 8, 7, r, y + 431, "Deceleration")
    end
end

-- ตัดคำพรรณนาเป็นสองบรรทัดเมื่อยาวเกิน (เทียบ rfind(' ', i-1) ของ C++)
local function splitLine(a, text)
    if a:width(text, 17) <= 320 then return nil end
    local i = #text
    while true do
        local pos = nil
        for k = math.min(i - 1, #text), 1, -1 do
            if string.sub(text, k, k) == " " then pos = k; break end
        end
        if pos == nil or pos <= 0 then return nil end
        i = pos
        if a:width(string.sub(text, 1, i - 1), 17) <= 320 then
            return i
        end
        if i <= 1 then return nil end
    end
end

local function drawCard(a, view, i, pos, expand, canClick)
    local card = Catalog.Cards[view.page + 1][i + 1]
    local v = u.data[view.page][i]
    local id = 100 + view.page * 60 + 4 * i
    local x = lerp(pos.x, 280, expand)
    local y = lerp(pos.y, 145, expand)
    local w = lerp(362, 736, expand)
    local h = lerp(pos.h, 499, expand)
    if y >= 647 or y + h <= 139 or a.alpha < .005 then return end
    local oldLocked = u.locked
    u.locked = u.locked or (not canClick) or u.y < 141 or u.y >= 646
    local open = u:button(id, x, y, w - 61, expand > .5 and 115 or h)
    if expand < .04 and u:button(id + 2, x + w - 61, y + 56, 61, h - 56) then
        open = true
    end
    local over = u:light(id)
    a:box(x, y, w, h, {7, 6, 11}, .295 + .033 * over, CARD_RADIUS)
    a:edge(x, y, w, h, white, .038 + .075 * over, CARD_RADIUS)
    a:hatch(x + w, y, .43 + .41 * v.knob + over * .15)
    a:glow(x + 20, y + 26, 15, 13, 6, a.accent, .19, 13)
    a:icon(card.icon, x + 30, y + 33, 18, a.accent, 1, CARD_HOLE)
    a:text(card.title, x + 52, y + 33, 19.5, white, 1, 0, false, w - 148)
    a:icon("Gear", x + w - 74, y + 33, 14, colmix(body, a.accent, over), 1, CARD_HOLE)
    toggle(a, id + 1, x + w - 36, y + 33, v, card.title, view.page, i)
    local tag = a:width(card.tag, 15) + 31
    a:box(x + 20, y + 58, tag, 23, a.accent, .113, 11.5)
    a:icon(card.icon, x + 31, y + 69.5, 13, a.accent, 1, CARD_HOLE)
    a:text(card.tag, x + 42, y + 69, 15, colmix(a.accent, white, .15))
    local cut = nil
    if expand <= .26 then cut = splitLine(a, card.description) end
    if cut == nil then
        a:text(card.description, x + 20, y + 101, 17, soft, .97, 0, false, w - 35)
    else
        a:text(string.sub(card.description, 1, cut - 1), x + 20, y + 101, 17, soft)
        a:text(string.sub(card.description, cut + 1), x + 20, y + 117, 17, soft)
    end
    if expand > .52 then
        a:clip(x + 3, y + 115, w - 6, h - 117)
        a.alpha = a.alpha * smooth((expand - .52) / .48)
        details(a, card, v, y + 26 * (1 - expand))
        a:endclip()
    end
    u.locked = oldLocked
    if open then u:expandCard(i) end
end

local function grid(a, v, t, previous)
    local top = {145, 145}
    local layout = {}
    for i = 0, 11 do
        layout[i] = {x = 0, y = 0, h = 0, show = false}
        if v.tab == 0 or math.floor(i / 4) == v.tab then
            local h = (splitLine(a, Catalog.Cards[v.page + 1][i + 1].description) == nil) and 130 or 146
            layout[i] = {x = 280 + 374 * (i % 2), y = top[i % 2 + 1] - v.scroll, h = h, show = true}
            top[i % 2 + 1] = top[i % 2 + 1] + h + 12
        end
    end
    local maxScroll = math.max(0, math.max(top[1], top[2]) - 647)
    if not previous then
        if not v.expanded and u:over(267, 140, 764, 508) then
            v.scrollTo = v.scrollTo - (u.wheel or 0) * 84
        end
        v.scrollTo = clamp(v.scrollTo, 0, maxScroll)
        v.scroll = u:appr(v.scroll, v.scrollTo, 17)
    end
    local e = smooth(v.expand)
    local function item(i, focus)
        if not layout[i].show then return end
        local show
        if previous then
            show = 1 - smooth(t / .48)
        else
            show = outCubic((t - math.min(.34, .08 + i * .041)) / .66)
        end
        if not focus then show = show * (1 - smooth(e * 1.8)) end
        local b = a:fork(show)
        local pos = {x = layout[i].x, y = layout[i].y + (previous and -24 or 38) * (1 - show), h = layout[i].h}
        local canClick = false
        if not previous and t > .48 then
            if (e < .04 and not v.expanded) or (focus and e > .94 and v.expanded) then
                canClick = true
            end
        end
        drawCard(b, v, i, pos, focus and e or 0, canClick)
    end
    local elevated = -1
    if v.expand > 0 then elevated = v.focus end
    for i = 0, 11 do
        if i ~= elevated then item(i, false) end
    end
    if elevated >= 0 then item(elevated, true) end
    if maxScroll > 0 and e < 1 and not previous then
        fadeFrost(a, true, (1 - e) * unit(v.scroll / 20))
        fadeFrost(a, false, (1 - e) * unit((maxScroll - v.scroll) / 24))
        local hh = 490 * 490 / (490 + maxScroll)
        local opacity = (1 - e) * unit((u.x - 945) / 70 + .02)
        a:box(1025, 148 + (489 - hh) * v.scroll / maxScroll, 3, hh, white, .24 * opacity, 3)
    end
end

local function drawContent(a)
    a:clip(270, 140, 760, 506)
    if u.transition < .48 then
        grid(a, u.prev, u.transition, true)
    end
    grid(a, u.now, u.transition, false)
    a:endclip()
end
-- ============================== popups ==============================

local function item(a, id, x, y, w, text, chosen, icon)
    if icon == nil then icon = "Check" end
    local hit = u:button(id, x, y, w, 34)
    a:box(x, y, w, 34, a.accent, .13 * u:light(id) + (chosen and .12 or 0), INPUT_RADIUS)
    if chosen or icon ~= "Check" then
        a:icon(icon, x + 18, y + 17, 16, chosen and a.accent or soft, 1, POPUP_HOLE)
    end
    a:text(text, x + 36, y + 17, 18, chosen and white or body, 1, 0, false, w - 46)
    return hit
end

local function searchPopup(a)
    local first = math.max(0, u.result - 6)
    local x, y = u.px, u.py
    a:text("Search results", x + 17, y + 20, 17, soft)
    a:text(tostring(u.count), x + u.pw - 18, y + 20, 17, soft, 1, 1)
    if u.count == 0 then
        a:text("No matching cards", x + 17, y + 56, 18, body)
    end
    local last = math.min(first + 6, u.count - 1)
    for j = first, last do
        local id = u.matching[j + 1]
        local p = math.floor(id / 12)
        local i = id % 12
        local top = y + 37 + (j - first) * 43
        if u:button(800 + j, x + 8, top, u.pw - 16, 42) then
            u:select(u.target + wrap(p - u.now.page + 3) - 3, 0, i)
            return
        end
        a:box(x + 8, top, u.pw - 16, 41, a.accent,
            (j == u.result and .16 or 0) + u:light(800 + j) * .10, INPUT_RADIUS)
        a:icon(Catalog.Cards[p + 1][i + 1].icon, x + 26, top + 20, 17, a.accent, 1, POPUP_HOLE)
        a:text(Catalog.Cards[p + 1][i + 1].title, x + 47, top + 20, 18, body, 1, 0, false, 201)
        a:text(Catalog.Pages[p + 1].name, x + u.pw - 20, top + 20, 16, soft, .9, 1)
    end
end

local function picker(a, v)
    local x, y = u.px + 16, u.py + 15
    local s = 184
    local function huec(h) return hsvColor(h, 1, 1) end
    local function bar(id, y1, height)
        if u:over(x, y1, s, height) then
            u.hot[id] = true
            if u.press then u.slider = id end
        end
        return u.slider == id
    end
    if bar(911, y, s) then
        v.saturation = unit((u.x - x) / s)
        v.light = 1 - unit((u.y - y) / s)
    end
    if bar(912, y + 191, 20) then
        v.hue = unit((u.x - x) / s)
    end
    if bar(913, y + 218, 20) then
        v.alpha = unit((u.x - x) / s)
    end
    a:ramp(x, y, s, s, INPUT_RADIUS, white, huec(v.hue), false, false)
    a:ramp(x, y, s, s, INPUT_RADIUS, black, black, true, true)
    local sx = x + s * v.saturation
    local sy = y + s * (1 - v.light)
    a:disc(sx, sy, 6, black, .7, 3)
    a:disc(sx, sy, 5, white, 1, 1.8)
    for i = 0, 5 do
        a:ramp(x + i * s / 6, y + 196, s / 6, 11, 5.5, huec(i / 6), huec((i + 1) / 6), false, false)
    end
    for i = 0, 29 do
        for j = 0, 1 do
            local col
            if (i + j) % 2 == 1 then col = grey else col = soft end
            a:box(x + i * s / 30, y + 222 + j * 6, s / 30, 6, col, 1, 0)
        end
    end
    a:ramp(x, y + 222, s, 12, 6, tint(v), tint(v), false, true)
    for i = 0, 1 do
        local tx = x + s * (i == 1 and v.alpha or v.hue)
        local ty = y + (i == 1 and 228 or 201.5)
        a:disc(tx, ty, 7.8, black, .70)
        a:disc(tx, ty, 6.6, white, 1)
        a:disc(tx, ty, 4.6, i == 1 and tint(v) or huec(v.hue))
    end
    local presets = {
        {245, 70, 83}, {249, 148, 133}, {243, 171, 157}, {219, 116, 155}, {162, 71, 172},
        {115, 76, 165}, {228, 40, 207}, {144, 132, 253}, {83, 175, 240}, {78, 207, 180},
    }
    for i = 1, 10 do
        local bx = x + 15 + (i - 1) % 5 * 38
        local by = y + 262 + math.floor((i - 1) / 5) * 38
        if u:button(920 + i - 1, bx - 16, by - 16, 32, 32) then
            local col = presets[i]
            local h, sa, li = rgbToHsv(col[1] / 255, col[2] / 255, col[3] / 255)
            v.hue, v.saturation, v.light = h, sa, li
            v.alpha = 1
        end
        a:disc(bx, by, 13.2 + 1.6 * u:light(920 + i - 1), presets[i])
    end
end

local function settingsPopup(a)
    local x, y = u.px, u.py
    a:hatch(x + u.pw, y, .48)
    a:icon("Sliders", x + 30, y + 27, 18, a.accent, 1, POPUP_HOLE)
    a:text("Settings", x + 49, y + 27, 21, white, 1, 0, true)
    local box = {t = u.transparency / .34}
    slider(a, box, "t", 20, x + 22, y + 65, "Glass intensity", 248)
    if u.slider == 660 then
        u.transparency = box.t * .34
    end
    if u:button(970, x + 10, y + 102, 272, 36) then
        u.motion = not u.motion
    end
    a:box(x + 10, y + 102, 272, 36, a.accent, .09 * u:light(970), INPUT_RADIUS)
    a:text("Animations", x + 22, y + 120, 18, body)
    switchTrack(a, x + 253, y + 120, u.motion and 1 or 0, u:light(970))
    a:line(x + 22, y + 144, x + 270, y + 144, white, .085)
    if item(a, 971, x + 11, y + 152, 270, "Reset interface", false, "Reset") then
        local record = u.record
        local m = Model.new()
        m.record = record
        m:note("Interface reset")
        u = m
        if activeWindow then activeWindow.model = u end
        return
    end
    if item(a, 972, x + 11, y + 187, 270, "Minimize", false, "Minus") then
        u:close()
        u.request = "Minimize"
    end
    if item(a, 973, x + 11, y + 222, 270, "Close Reze Glass", false, "Close") then
        u:close()
        u.request = "Close"
    end
end

local function drawPopup(a)
    if u.popup == "none" then return end
    u.popupLayer = true
    local x, y, w, h = u.px, u.py, u.pw, u.ph
    local t = outCubic(u.appear)
    a.alpha = a.alpha * t
    a.ty = (1 - t) * 7
    a:pop(x, y, w, h)
    local idx = math.max(0, u.now.focus)
    local v = u.data[u.now.page][idx]
    local pop = u.popup
    if pop == "mode" then
        for i = 0, 3 do
            if item(a, 730 + i, x + 8, y + 8 + 35 * i, w - 16, modesList[i + 1], v.mode == i) then
                v.mode = i
                u:close()
                break
            end
        end
    elseif pop == "modules" then
        for i = 0, 4 do
            local bitSet = math.floor(v.modules / 2 ^ i) % 2 == 1
            if item(a, 740 + i, x + 8, y + 8 + 35 * i, w - 16, modulesList[i + 1], bitSet) then
                if bitSet then
                    v.modules = v.modules - 2 ^ i
                else
                    v.modules = v.modules + 2 ^ i
                end
            end
        end
    elseif pop == "search" then
        searchPopup(a)
    elseif pop == "settings" then
        settingsPopup(a)
    elseif pop == "colorpicker" then
        picker(a, v)
    elseif pop == "history" then
        a:text("Recent changes", x + 19, y + 26, 20, white, 1, 0, true)
        if #u.log == 0 then
            a:text("No switches changed yet", x + 19, y + 68, 18, soft)
        end
        for i = 0, #u.log - 1 do
            a:icon("Check", x + 28, y + 65 + i * 38, 15, a.accent, 1, POPUP_HOLE)
            a:text(u.log[i + 1], x + 49, y + 65 + i * 38, 18, body, 1, 0, false, 275)
        end
    elseif pop == "help" then
        a:text("Reze Glass", x + 22, y + 29, 22, white, 1, 0, true)
        a:text("Offline interface preview", x + 22, y + 56, 17, soft)
        local keys = {"Mouse wheel", "Card title", "Ctrl + F", "Esc", "Top bar"}
        local hints = {"Browse sections and cards", "Expand or collapse", "Search all cards",
                       "Back or close", "Drag the window"}
        for i = 0, 4 do
            a:text(keys[i + 1], x + 22, y + 92 + i * 32, 18, a.accent)
            a:text(hints[i + 1], x + 151, y + 92 + i * 32, 18, body)
        end
    elseif pop == "info" then
        a:text(u.info, x + 22, y + 30, 22, white, 1, 0, true)
        a:text("Reze Glass is an offline preview.", x + 22, y + 64, 18, body)
        a:text("No external account is connected.", x + 22, y + 92, 17, soft)
    end
    a.ty = 0
    u.popupLayer = false
end
-- ============================== frost ==============================
-- พื้นหลังกระจก: วงแสงสี 30 จุด (พอร์ตจาก frost.cpp light()) แสดงผลเป็น
-- วงรีซ้อน 3 ชั้นต่อจุด (ใกล้เคียงผลลัพธ์ blur ของต้นฉบับ)

local WASHES = {
    -- cool reflected light
    {534, 48, 560, 193, .2, {53, 69, 86}, 1},
    {602, 33, 161, 130, .4, {64, 61, 58}, 1},
    {436, 56, 160, 98, .5, {51, 56, 61}, 1},
    {328, 358, 136, 371, .04, {57, 57, 63}, 1},
    {261, 322, 85, 263, -.08, {70, 76, 83}, 1},
    {566, 589, 144, 274, -.34, {61, 65, 68}, 1},
    {344, 658, 75, 141, -.05, {56, 68, 76}, 1},
    {397, 257, 46, 320, .54, {12, 14, 17}, 1},
    {404, 14, 21, 143, -.1, {18, 19, 19}, 1},
    -- low overlapping silhouettes
    {916, 375, 302, 296, -.24, {21, 23, 24}, 1},
    {828, 121, 272, 62, .60, {42, 57, 73}, .74},
    {668, 85, 145, 82, .33, {65, 66, 72}, .86},
    {648, 329, 163, 194, .24, {24, 25, 28}, 1},
    {721, 275, 175, 118, -.2, {20, 23, 24}, 1},
    {916, 558, 304, 316, .03, {24, 22, 21}, 1},
    {814, 631, 173, 97, .44, {44, 41, 31}, .63},
    {1061, 567, 164, 87, .92, {37, 46, 52}, .62},
    {956, 679, 211, 64, .5, {45, 37, 32}, 1},
    {436, 553, 98, 109, -.38, {17, 18, 19}, 1},
    {396, 499, 98, 72, -.05, {17, 17, 18}, 1},
    {525, 647, 51, 87, .33, {16, 20, 22}, 1},
    -- warm side reflection and rim of sky
    {31, 339, 210, 744, -.1, {22, 16, 15}, 1},
    {113, 24, 87, 100, -.15, {52, 33, 26}, 1},
    {104, 431, 82, 185, -.34, {45, 32, 24}, 1},
    {28, 430, 67, 335, -.05, {16, 15, 15}, 1},
    {151, 145, 55, 203, .15, {19, 17, 19}, 1},
    {75, 644, 164, 128, -.25, {16, 15, 17}, 1},
    {148, 55, 145, 50, -.2, {57, 82, 97}, .43},
    {251, 476, 38, 202, -.26, {60, 65, 69}, 1},
    {253, 663, 84, 48, .26, {67, 53, 43}, .51},
}

local FROST_BASE = {42, 44, 49}

local SEG = 10
local cosA, sinA = {}, {}
for i = 0, SEG - 1 do
    local th = 2 * math.pi * i / SEG
    cosA[i + 1] = math.cos(th)
    sinA[i + 1] = math.sin(th)
end

-- วาดวงรี (แบนเป็นแถบสามเหลี่ยมพัด) โดย clamp จุดให้อยู่ในกรอบหน้าต่าง
local function washLayer(a, cx, cy, rx, ry, lean, tintCol, alpha)
    if alpha <= .004 then return end
    local s, ox, oy = a.s, a.ox, a.oy
    local canvas = a.canvas
    -- จุดศูนย์กลาง (ถ้าอยู่นอกหน้าต่างมาก ข้าม)
    if cx + rx < 0 or cx - rx > 1040 or cy + ry < 0 or cy - ry > 696 then return end
    local cxs = ox + cx * s
    local cys = oy + cy * s
    local px, py = {}, {}
    for i = 1, SEG do
        local x = cx + rx * cosA[i] - lean * ry * sinA[i]
        local y = cy + ry * sinA[i]
        if x < 0 then x = 0 elseif x > 1040 then x = 1040 end
        if y < 0 then y = 0 elseif y > 696 then y = 696 end
        px[i], py[i] = ox + x * s, oy + y * s
    end
    for i = 1, SEG do
        local j = i % SEG + 1
        -- ข้ามสามเหลี่ยมที่อยู่นอกกรอบทั้งหมด
        if not (px[i] < 0 and px[j] < 0 and cxs < 0)
            and not (px[i] > ox + 1040 * s and px[j] > ox + 1040 * s and cxs > ox + 1040 * s) then
            canvas:triangle(cxs, cys, px[i], py[i], px[j], py[j], tintCol, alpha)
        end
    end
end

drawFrost = function(a, opacity)
    if opacity <= 0 then return end
    opacity = clamp(opacity, 0, 1)
    a:box(0, 0, 1040, 696, FROST_BASE, opacity, CORNER_RADIUS)
    local fracs
    if frostRings >= 3 then
        fracs = {1, .62, .30}
    else
        fracs = {1, .45}
    end
    for k = 1, #WASHES do
        local w = WASHES[k]
        local cx, cy, rx, ry, lean, tintCol = w[1], w[2], w[3] * 1.2, w[4] * 1.2, w[5], w[6]
        local strength = w[7] or 1
        local ringA = 1 - (1 - strength) ^ (1 / #fracs)
        for r = 1, #fracs do
            washLayer(a, cx, cy, rx * fracs[r], ry * fracs[r], lean, tintCol, ringA * opacity)
        end
    end
end

fadeFrost = function(a, top, opacity)
    if opacity <= 0 then return end
    local y = top and 140 or 615
    local h = top and 21 or 31
    local n = 8
    for i = 0, n - 1 do
        local strength = (i + .5) / n
        local kk = top and (1 - strength) or strength
        a:box(276, y + h * i / n, 743, h / n + 1, FROST_BASE, kk * opacity, 0)
    end
end
-- ============================== window ==============================

local RezeGlass = {}
RezeGlass.Version = VERSION
RezeGlass.Catalog = Catalog
RezeGlass.Model = Model
RezeGlass.Pages = Catalog.Pages
RezeGlass.Cards = Catalog.Cards
RezeGlass.Internal = { searchResults = searchResults, switchTrack = switchTrack }

local KEY_CHARS = {}
for i = 1, 26 do
    KEY_CHARS[string.char(64 + i)] = string.char(96 + i)
end
KEY_CHARS.Zero, KEY_CHARS.One, KEY_CHARS.Two = "0", "1", "2"
KEY_CHARS.Three, KEY_CHARS.Four, KEY_CHARS.Five = "3", "4", "5"
KEY_CHARS.Six, KEY_CHARS.Seven, KEY_CHARS.Eight, KEY_CHARS.Nine = "6", "7", "8", "9"
KEY_CHARS.Space = " "
KEY_CHARS.Minus, KEY_CHARS.Equals = "-", "="
KEY_CHARS.LeftBracket, KEY_CHARS.RightBracket = "[", "]"
KEY_CHARS.Semicolon, KEY_CHARS.Quote = ";", "'"
KEY_CHARS.Comma, KEY_CHARS.Period, KEY_CHARS.Slash = ",", ".", "/"
KEY_CHARS.Backquote, KEY_CHARS.Backslash = "`", "\\"

local function logWarn(msg)
    if warn ~= nil then warn(msg) else print(msg) end
end

local function getService(name)
    local ok, s = pcall(function() return game:GetService(name) end)
    if ok then return s end
    return nil
end

local function getViewportSize()
    local ok, cam = pcall(function() return workspace.CurrentCamera end)
    if ok and cam then
        local ok2, vp = pcall(function() return cam.ViewportSize end)
        if ok2 and vp then return vp.X, vp.Y end
    end
    return 1920, 1080
end

local UIS_REF = nil
local function getMouse()
    if UIS_REF == nil then UIS_REF = getService("UserInputService") end
    if UIS_REF then
        local ok, pos = pcall(function() return UIS_REF:GetMouseLocation() end)
        if ok and pos then return pos.X, pos.Y end
    end
    return 0, 0
end

local function normalizeColor(v)
    if v == nil then return nil end
    if type(v) == "table" then
        if v[1] ~= nil then return {v[1], v[2], v[3]} end
        if v.R ~= nil then return {v.R * 255, v.G * 255, v.B * 255} end
        if v.r ~= nil and v.r <= 1 then return {v.r * 255, v.g * 255, v.b * 255} end
        return nil
    end
    local okR, r = pcall(function() return v.R end)
    local okG, g = pcall(function() return v.G end)
    local okB, b = pcall(function() return v.B end)
    if okR and okG and okB and r and g and b then
        return {r * 255, g * 255, b * 255}
    end
    return nil
end

local Window = {}
Window.__index = Window

function Window:onInputBegan(io)
    local st = self.st
    local t = io.UserInputType
    if t == Enum.UserInputType.MouseButton1 then
        st.mouseDown = true
        st.press = true
    elseif t == Enum.UserInputType.MouseButton2 then
        st.rightClick = true
        st.rightDown = true
    elseif t == Enum.UserInputType.Keyboard then
        local name
        pcall(function() name = io.KeyCode.Name end)
        if name then
            table.insert(st.pressedKeys, name)
            st.keysDown[name] = true
            local ch = KEY_CHARS[name]
            if ch then table.insert(st.chars, ch) end
        end
    end
end

function Window:onInputEnded(io)
    local st = self.st
    local t = io.UserInputType
    if t == Enum.UserInputType.MouseButton1 then
        st.mouseDown = false
        st.release = true
    elseif t == Enum.UserInputType.MouseButton2 then
        st.rightDown = false
    elseif t == Enum.UserInputType.Keyboard then
        local name
        pcall(function() name = io.KeyCode.Name end)
        if name then st.keysDown[name] = nil end
    end
end

function Window:bindInput()
    local UIS = getService("UserInputService")
    if not UIS then return end
    self.connections = self.connections or {}
    table.insert(self.connections, UIS.InputBegan:Connect(function(io, gp)
        pcall(function() self:onInputBegan(io) end)
    end))
    table.insert(self.connections, UIS.InputEnded:Connect(function(io)
        pcall(function() self:onInputEnded(io) end)
    end))
    table.insert(self.connections, UIS.InputChanged:Connect(function(io)
        pcall(function()
            if io.UserInputType == Enum.UserInputType.MouseWheel then
                self.st.wheel = self.st.wheel + (io.Position.Z or 0)
            end
        end)
    end))
end

function Window:clearFrameInput()
    local st = self.st
    st.press = false
    st.release = false
    st.rightClick = false
    st.wheel = 0
    for i = #st.pressedKeys, 1, -1 do table.remove(st.pressedKeys, i) end
    for i = #st.chars, 1, -1 do table.remove(st.chars, i) end
end

function Window:clampOrigin()
    local vw, vh = getViewportSize()
    local w, h = 1040 * self.scale, 696 * self.scale
    if self.ox + w < 60 then self.ox = 60 - w end
    if self.ox > vw - 60 then self.ox = vw - 60 end
    if self.oy + h < 60 then self.oy = 60 - h end
    if self.oy > vh - 60 then self.oy = vh - 60 end
end

function Window:handleRequest(req)
    if self.OnRequest then
        local ok, err = pcall(self.OnRequest, self, req)
        if not ok then logWarn("RezeGlass OnRequest error: " .. tostring(err)) end
        return
    end
    if req == "Minimize" then
        self:Hide()
    elseif req == "Close" then
        self:Hide()
    end
end

function Window:step(dt)
    local st = self.st
    st.dt = dt or 1 / 60
    local mx, my = getMouse()
    st.lastMX, st.lastMY = mx, my
    st.mouseX = mx - self.ox
    st.mouseY = my - self.oy
    st.ctrl = (st.keysDown["LeftControl"] or st.keysDown["RightControl"]) and true or false
    if not self.visible then
        self:clearFrameInput()
        return
    end
    -- ลากหน้าต่างที่แถบหัว (โซนเดียวกับ HTCAPTION ของต้นฉบับ: y<52, x<646)
    if st.press and st.mouseY < 52 * self.scale and st.mouseX < 646 * self.scale then
        self.dragging = true
        self.grabX = mx - self.ox
        self.grabY = my - self.oy
        st.press = false
        st.mouseDown = false
    end
    if self.dragging then
        if st.mouseDown then
            self.ox = mx - self.grabX
            self.oy = my - self.grabY
            self:clampOrigin()
        else
            self.dragging = false
        end
    end
    st.scale = self.scale
    u = self.model
    activeWindow = self
    u:update(st)
    -- วาดทั้งหน้า (ลำดับเดียวกับ ui::draw ของต้นฉบับ)
    local canvas = self.canvas
    canvas:begin()
    local a = Pen.new(canvas, self.scale, self.accent)
    a.ox, a.oy = self.ox, self.oy
    drawFrost(a, 1 - self.model.transparency)
    drawChrome(a)
    drawContent(a)
    drawPopup(a)
    a:edge(.5, .5, 1039, 695, white, .117, CORNER_RADIUS - .5)
    if self.model.record then a:pointer(self.model.x, self.model.y) end
    if not self.model.mouseDown then
        self.model.slider = 0
        self.model.held = 0
    end
    canvas:finish()
    local req = self.model.request
    if req ~= "none" then
        self:handleRequest(req)
    end
    self:clearFrameInput()
end

function Window:Update(dt)
    self:step(dt)
end

-- สำหรับทดสอบ / ขับเคลื่อนอินพุตเอง
function Window:Inject(inputTable)
    local st = self.st
    if inputTable then
        for k, v in pairs(inputTable) do st[k] = v end
        if inputTable.pressedKeys then
            for _, name in ipairs(inputTable.pressedKeys) do
                st.keysDown[name] = true
                local ch = KEY_CHARS[name]
                if ch then table.insert(st.chars, ch) end
            end
        end
    end
    self:step(st.dt or 1 / 60)
end

function Window:Bind()
    if self.connection then return self.connection end
    local RunService = getService("RunService")
    if not RunService then return nil end
    self.connection = RunService.RenderStepped:Connect(function(dt)
        local ok, err = pcall(self.step, self, dt)
        if not ok then
            self.errors = (self.errors or 0) + 1
            logWarn("RezeGlass step error: " .. tostring(err))
            if self.errors >= 5 then
                pcall(function() self.connection:Disconnect() end)
                logWarn("RezeGlass: หยุดวาดหลัง error ติดต่อกัน 5 ครั้ง")
            end
        else
            self.errors = 0
        end
    end)
    return self.connection
end

function Window:Show()
    self.visible = true
end

function Window:Hide()
    self.visible = false
    self.canvas:begin()
    self.canvas:finish()
    local st = self.st
    st.press = false
    st.release = false
    st.mouseDown = false
    st.rightClick = false
end

function Window:Toggle()
    if self.visible then self:Hide() else self:Show() end
end

function Window:Destroy()
    self.closed = true
    if self.connection then pcall(function() self.connection:Disconnect() end) end
    if self.connections then
        for _, c in ipairs(self.connections) do pcall(function() c:Disconnect() end) end
    end
    self.canvas:destroy()
    if activeWindow == self then activeWindow = nil end
end

local function resolvePage(page)
    if type(page) == "string" then
        for i = 1, 6 do
            if string.lower(Catalog.Pages[i].name) == string.lower(page) then return i - 1 end
        end
        return nil
    end
    return page
end

function Window:SelectPage(page, tab, focus)
    local p = resolvePage(page)
    if p == nil then return end
    u = self.model
    activeWindow = self
    u:select(p, tab, focus)
end

function Window:IsEnabled(page, idx)
    local p = resolvePage(page)
    if p == nil or idx == nil then return nil end
    return self.model.data[p][idx].enabled
end

function Window:SetEnabled(page, idx, enabled)
    local p = resolvePage(page)
    if p == nil or idx == nil then return end
    local v = self.model.data[p][idx]
    if v then v.enabled = enabled and true or false end
end

-- คืนค่า values ของการ์ด (แก้ค่าตรง ๆ ได้เลย)
function Window:GetCardValues(page, idx)
    local p = resolvePage(page)
    if p == nil or idx == nil then return nil end
    return self.model.data[p][idx]
end

function RezeGlass.Create(options)
    options = options or {}
    if Drawing == nil then
        error("RezeGlass: ต้องรันในสภาพแวดล้อมที่มี Drawing API (Roblox executor)")
    end
    local win = setmetatable({}, Window)
    win.options = options
    win.accent = normalizeColor(options.Accent) or lilac
    frostRings = options.FrostRings or 3
    win.model = Model.new()
    win.canvas = Canvas.new()
    win.st = {
        press = false, release = false, rightClick = false, rightDown = false,
        mouseDown = false, wheel = 0, pressedKeys = {}, chars = {}, keysDown = {},
        ctrl = false, dt = 1 / 60, mouseX = 0, mouseY = 0, scale = 1,
        lastMX = 0, lastMY = 0,
    }
    win.visible = true
    win.closed = false
    win.dragging = false
    win.errors = 0
    win.OnRequest = options.OnRequest
    win.OnToggle = options.OnToggle
    win.OnValue = options.OnValue
    local vw, vh = getViewportSize()
    local scale = options.Scale
    if scale == nil then
        scale = math.min(vw / 1040, vh / 696, options.MaxScale or 1)
    end
    win.scale = clamp(scale, .3, 3)
    if options.Position then
        local pos = options.Position
        if pos.X then win.ox, win.oy = pos.X, pos.Y else win.ox, win.oy = pos[1], pos[2] end
    else
        win.ox = (vw - 1040 * win.scale) / 2
        win.oy = (vh - 696 * win.scale) / 2
    end
    win:clampOrigin()
    win:bindInput()
    if options.AutoBind ~= false then
        win:Bind()
    end
    return win
end

return RezeGlass

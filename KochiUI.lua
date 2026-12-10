--[[
    KochiUI - local UI library (dark sidebar hub style)
    local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kochidevv/KochiUI/main/KochiUI.lua"))()
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Library = { Flags = {}, Windows = {}, AutoLoadIcons = false }
local C = Color3.fromRGB

local Theme = {
	Background = C(11, 11, 13), Sidebar = C(15, 15, 17), Element = C(24, 24, 27), Field = C(19, 19, 22),
	Hover = C(40, 40, 45), Stroke = C(62, 62, 70),
	Text = C(245, 245, 248), SubText = C(150, 150, 160),
	Accent = C(150, 150, 160), Green = C(34, 197, 94), Gold = C(250, 204, 21), -- tema monokrom abu/silver
	WindowAlpha = 0.08, ElementAlpha = 0.3,
}
Library.Theme = Theme

-- font: ganti lewat Library.FontFamily sebelum CreateWindow kalau mau yang lain
local FAM = Library.FontFamily or "rbxasset://fonts/families/BuilderSans.json"
local REG = Font.new(FAM, Enum.FontWeight.Regular)
local SEMI = Font.new(FAM, Enum.FontWeight.SemiBold)
local BOLD = Font.new(FAM, Enum.FontWeight.Bold)

-- helpers -------------------------------------------------------------
local function New(class, props, children)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	for _, c in ipairs(children or {}) do c.Parent = o end
	return o
end
local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(c, t) return New("UIStroke", { Color = c or Theme.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function Pad(l, t, r, b)
	return New("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) })
end
local function Tween(o, props, t)
	TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function Label(props)
	local o = New("TextLabel", { BackgroundTransparency = 1, FontFace = SEMI, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 })
	for k, v in pairs(props) do o[k] = v end
	return o
end
local function GetParent()
	if gethui then local ok, h = pcall(gethui); if ok and h then return h end end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then return cg end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function MakeDraggable(handle, target)
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local startMouse, startPos = i.Position, target.Position
			local moveConn, endConn
			moveConn = UserInputService.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					local d = m.Position - startMouse
					target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end
			end)
			endConn = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then moveConn:Disconnect(); endConn:Disconnect() end
			end)
		end
	end)
end

-- icon gambar (tanpa glyph font, jadi gak jadi kotak) ----------------------
local function Line(p, x, y, len, rot, color, th)
	return New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(len, th or 1.6), Rotation = rot, BackgroundColor3 = color, BorderSizePixel = 0, Parent = p })
end
local function Ring(p, x, y, w, h, color, th)
	return New("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Parent = p },
		{ New("UICorner", { CornerRadius = UDim.new(0.5, 0) }), New("UIStroke", { Color = color, Thickness = th or 1.5 }) })
end
local Draw = {}
function Draw.chevron(p, color, up, cy, len)
	cy, len = cy or 8, len or 6
	local s = up and -1 or 1
	Line(p, 5.9, cy, len, 45 * s, color); Line(p, 10.1, cy, len, -45 * s, color)
end
function Draw.down(p, color) Draw.chevron(p, color, false) end
function Draw.up(p, color) Draw.chevron(p, color, true) end
function Draw.updown(p, color) Draw.chevron(p, color, true, 5, 5); Draw.chevron(p, color, false, 11, 5) end
function Draw.right(p, color) Line(p, 7.75, 5.75, 6.3, 45, color); Line(p, 7.75, 10.25, 6.3, -45, color) end
function Draw.check(p, color) Line(p, 5.2, 9.2, 4.5, 45, color, 1.8); Line(p, 9.7, 7.6, 9, -48, color, 1.8) end
function Draw.x(p, color) Line(p, 8, 8, 12, 45, color); Line(p, 8, 8, 12, -45, color) end
function Draw.minus(p, color) Line(p, 8, 8, 11, 0, color) end
function Draw.menu(p, color) Line(p, 8, 4, 11, 0, color, 1.5); Line(p, 8, 8, 11, 0, color, 1.5); Line(p, 8, 12, 11, 0, color, 1.5) end
function Draw.search(p, color) Ring(p, 1.5, 1.5, 10, 10, color); Line(p, 12.2, 12.2, 5, 45, color) end
function Draw.globe(p, color) Ring(p, 1, 1, 14, 14, color); Ring(p, 5, 1, 6, 14, color, 1.2); Line(p, 8, 8, 14, 0, color, 1.2) end
function Draw.bell(p, color)
	Ring(p, 3.5, 2, 9, 9, color)
	Line(p, 8, 12.2, 12, 0, color)
	New("Frame", { Position = UDim2.fromOffset(6.5, 13.5), Size = UDim2.fromOffset(3, 2), BackgroundColor3 = color, BorderSizePixel = 0, Parent = p }, { Corner(1) })
end
local function Seg(p, x1, y1, x2, y2, color, th)
	local dx, dy = x2 - x1, y2 - y1
	return Line(p, (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy), math.deg(math.atan2(dy, dx)), color, th)
end
function Draw.pulse(p, color)
	local pts = { { 1, 8 }, { 4.5, 8 }, { 6.5, 3 }, { 9.5, 13 }, { 11.5, 8 }, { 15, 8 } }
	for i = 1, #pts - 1 do Seg(p, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], color, 1.5) end
end
function Draw.house(p, c)
	Seg(p, 1.5, 8, 8, 2.5, c, 1.5); Seg(p, 8, 2.5, 14.5, 8, c, 1.5)
	Seg(p, 3.5, 7, 3.5, 13.5, c, 1.5); Seg(p, 12.5, 7, 12.5, 13.5, c, 1.5); Seg(p, 3.5, 13.5, 12.5, 13.5, c, 1.5)
	Seg(p, 6.5, 13.5, 6.5, 9.5, c, 1.4); Seg(p, 9.5, 13.5, 9.5, 9.5, c, 1.4); Seg(p, 6.5, 9.5, 9.5, 9.5, c, 1.4)
end
function Draw.coins(p, c)
	Ring(p, 1, 6, 9, 9, c, 1.5); Ring(p, 6, 1.5, 9, 9, c, 1.5)
	Line(p, 5.5, 10.5, 3, 0, c, 1.4)
end
function Draw.trend(p, c)
	Seg(p, 1.5, 12, 6, 7.5, c, 1.6); Seg(p, 6, 7.5, 9, 10.5, c, 1.6); Seg(p, 9, 10.5, 14.5, 4.5, c, 1.6)
	Seg(p, 14.5, 4.5, 10.8, 4.5, c, 1.5); Seg(p, 14.5, 4.5, 14.5, 8.2, c, 1.5)
end
function Draw.message(p, c)
	Ring(p, 1.5, 1.5, 13, 11.5, c, 1.5)
	Seg(p, 3.2, 11.2, 2, 14.5, c, 1.5); Seg(p, 2, 14.5, 6, 12.6, c, 1.5)
end
function Draw.gear(p, c)
	Ring(p, 4.5, 4.5, 7, 7, c, 1.5)
	for k = 0, 7 do
		local a = math.rad(k * 45)
		Seg(p, 8 + math.cos(a) * 5.2, 8 + math.sin(a) * 5.2, 8 + math.cos(a) * 7.4, 8 + math.sin(a) * 7.4, c, 2)
	end
end
function Draw.crown(p, c)
	Seg(p, 2, 12, 2, 5, c, 1.5); Seg(p, 2, 5, 5.5, 8.5, c, 1.5); Seg(p, 5.5, 8.5, 8, 3, c, 1.5)
	Seg(p, 8, 3, 10.5, 8.5, c, 1.5); Seg(p, 10.5, 8.5, 14, 5, c, 1.5); Seg(p, 14, 5, 14, 12, c, 1.5)
	Seg(p, 2, 12, 14, 12, c, 1.5); Seg(p, 2.8, 14.2, 13.2, 14.2, c, 1.4)
end
function Draw.list(p, c)
	for k = 0, 2 do
		local y = 3.5 + k * 4.5
		Line(p, 2.5, y, 2, 0, c, 2); Line(p, 9.5, y, 8, 0, c, 1.6)
	end
end
local function Fill(p, x, y, w, h, color, round)
	return New("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0, Parent = p },
		round and { New("UICorner", { CornerRadius = UDim.new(0.5, 0) }) } or nil)
end
function Draw.hand(p, c)
	Seg(p, 5.3, 8, 5.3, 3.5, c, 1.5)
	Seg(p, 7.7, 7.5, 7.7, 2.2, c, 1.5)
	Seg(p, 10.1, 7.5, 10.1, 2.8, c, 1.5)
	Seg(p, 12.5, 8.5, 12.5, 5, c, 1.5)
	Seg(p, 5.3, 8, 5.3, 9, c, 1.5)
	Seg(p, 3.2, 8.2, 3.2, 10, c, 1.5)
	Seg(p, 3.2, 10, 6, 14, c, 1.5)
	Seg(p, 6, 14, 11, 14, c, 1.5)
	Seg(p, 11, 14, 13.8, 10.5, c, 1.5)
	Seg(p, 13.8, 10.5, 13.8, 7.5, c, 1.5)
	Seg(p, 3.2, 8.2, 2, 6.8, c, 1.5)
end
function Draw.user(p, c)
	Ring(p, 5, 1.5, 6, 6, c, 1.5)
	Seg(p, 2.5, 14.5, 2.5, 12.5, c, 1.5)
	Seg(p, 2.5, 12.5, 5, 10.5, c, 1.5)
	Seg(p, 5, 10.5, 11, 10.5, c, 1.5)
	Seg(p, 11, 10.5, 13.5, 12.5, c, 1.5)
	Seg(p, 13.5, 12.5, 13.5, 14.5, c, 1.5)
end
function Draw.users(p, c)
	Ring(p, 3, 2, 4, 4, c, 1.3)
	Seg(p, 0.8, 13, 0.8, 11.5, c, 1.3)
	Seg(p, 0.8, 11.5, 2.5, 9.5, c, 1.3)
	Seg(p, 2.5, 9.5, 7, 9.5, c, 1.3)
	Seg(p, 7, 9.5, 8.7, 11.5, c, 1.3)
	Seg(p, 8.7, 11.5, 8.7, 13, c, 1.3)
	Ring(p, 9.5, 3, 3, 3, c, 1.2)
	Seg(p, 10.5, 9.8, 13, 9.8, c, 1.2)
	Seg(p, 13, 9.8, 14.8, 11.5, c, 1.2)
	Seg(p, 14.8, 11.5, 14.8, 13, c, 1.2)
end
function Draw.gift(p, c)
	Seg(p, 2, 6.5, 14, 6.5, c, 1.5)
	Seg(p, 14, 6.5, 14, 14, c, 1.5)
	Seg(p, 14, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 2, 6.5, c, 1.5)
	Seg(p, 1, 6.5, 15, 6.5, c, 1.5)
	Seg(p, 8, 6.5, 8, 14, c, 1.5)
	Seg(p, 8, 6.5, 5.2, 6.5, c, 1.3)
	Seg(p, 5.2, 6.5, 4.2, 5.2, c, 1.3)
	Seg(p, 4.2, 5.2, 5, 3.5, c, 1.3)
	Seg(p, 5, 3.5, 6.8, 4, c, 1.3)
	Seg(p, 6.8, 4, 8, 6.5, c, 1.3)
	Seg(p, 8, 6.5, 10.8, 6.5, c, 1.3)
	Seg(p, 10.8, 6.5, 11.8, 5.2, c, 1.3)
	Seg(p, 11.8, 5.2, 11, 3.5, c, 1.3)
	Seg(p, 11, 3.5, 9.2, 4, c, 1.3)
	Seg(p, 9.2, 4, 8, 6.5, c, 1.3)
end
function Draw.chart(p, c)
	Seg(p, 2, 14, 14, 14, c, 1.4)
	Fill(p, 3, 8, 2.6, 5, c)
	Fill(p, 6.7, 4, 2.6, 9, c)
	Fill(p, 10.4, 6.5, 2.6, 6.5, c)
end
function Draw.bolt(p, c)
	Seg(p, 9.5, 1.5, 3.5, 9, c, 1.5)
	Seg(p, 3.5, 9, 8, 9, c, 1.5)
	Seg(p, 8, 9, 6.5, 14.5, c, 1.5)
	Seg(p, 6.5, 14.5, 12.5, 7, c, 1.5)
	Seg(p, 12.5, 7, 8, 7, c, 1.5)
	Seg(p, 8, 7, 9.5, 1.5, c, 1.5)
end
function Draw.bot(p, c)
	Seg(p, 2.5, 5.5, 13.5, 5.5, c, 1.5)
	Seg(p, 13.5, 5.5, 13.5, 13.5, c, 1.5)
	Seg(p, 13.5, 13.5, 2.5, 13.5, c, 1.5)
	Seg(p, 2.5, 13.5, 2.5, 5.5, c, 1.5)
	Seg(p, 8, 5.5, 8, 3, c, 1.5)
	Fill(p, 7, 1, 2, 2, c, true)
	Fill(p, 5, 8.2, 2, 2, c, true)
	Fill(p, 9, 8.2, 2, 2, c, true)
	Seg(p, 5.5, 12, 10.5, 12, c, 1.2)
	Seg(p, 1, 8.5, 1, 11, c, 1.4)
	Seg(p, 15, 8.5, 15, 11, c, 1.4)
end
function Draw.shield(p, c)
	Seg(p, 8, 1.5, 13.5, 3.5, c, 1.5)
	Seg(p, 13.5, 3.5, 13.5, 8, c, 1.5)
	Seg(p, 13.5, 8, 11.5, 11.5, c, 1.5)
	Seg(p, 11.5, 11.5, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 4.5, 11.5, c, 1.5)
	Seg(p, 4.5, 11.5, 2.5, 8, c, 1.5)
	Seg(p, 2.5, 8, 2.5, 3.5, c, 1.5)
	Seg(p, 2.5, 3.5, 8, 1.5, c, 1.5)
	Seg(p, 5.5, 8, 7.5, 10, c, 1.5)
	Seg(p, 7.5, 10, 10.8, 6, c, 1.5)
end
function Draw.sword(p, c)
	Seg(p, 3, 13, 13, 3, c, 1.6)
	Seg(p, 13, 3, 13.3, 1.7, c, 1.6)
	Seg(p, 13, 3, 14.3, 2.7, c, 1.6)
	Seg(p, 4.5, 8.5, 7.5, 11.5, c, 1.5)
	Seg(p, 2, 14, 4, 12, c, 1.8)
end
function Draw.pin(p, c)
	Ring(p, 5, 2, 6, 6, c, 1.5)
	Seg(p, 3.5, 7.5, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 12.5, 7.5, c, 1.5)
	Fill(p, 7, 4, 2, 2, c, true)
end
function Draw.star(p, c)
	Seg(p, 8, 1.5, 9.9, 5.9, c, 1.4)
	Seg(p, 9.9, 5.9, 14.5, 6.3, c, 1.4)
	Seg(p, 14.5, 6.3, 11, 9.4, c, 1.4)
	Seg(p, 11, 9.4, 12.1, 14, c, 1.4)
	Seg(p, 12.1, 14, 8, 11.5, c, 1.4)
	Seg(p, 8, 11.5, 3.9, 14, c, 1.4)
	Seg(p, 3.9, 14, 5, 9.4, c, 1.4)
	Seg(p, 5, 9.4, 1.5, 6.3, c, 1.4)
	Seg(p, 1.5, 6.3, 6.1, 5.9, c, 1.4)
	Seg(p, 6.1, 5.9, 8, 1.5, c, 1.4)
end
function Draw.sparkle(p, c)
	Seg(p, 8, 1, 9.4, 6.6, c, 1.4)
	Seg(p, 9.4, 6.6, 15, 8, c, 1.4)
	Seg(p, 15, 8, 9.4, 9.4, c, 1.4)
	Seg(p, 9.4, 9.4, 8, 15, c, 1.4)
	Seg(p, 8, 15, 6.6, 9.4, c, 1.4)
	Seg(p, 6.6, 9.4, 1, 8, c, 1.4)
	Seg(p, 1, 8, 6.6, 6.6, c, 1.4)
	Seg(p, 6.6, 6.6, 8, 1, c, 1.4)
end
function Draw.heart(p, c)
	Seg(p, 8, 14, 2.6, 8.6, c, 1.5)
	Seg(p, 2.6, 8.6, 2.2, 5.4, c, 1.5)
	Seg(p, 2.2, 5.4, 4.4, 3, c, 1.5)
	Seg(p, 4.4, 3, 6.6, 3.3, c, 1.5)
	Seg(p, 6.6, 3.3, 8, 5.2, c, 1.5)
	Seg(p, 8, 5.2, 9.4, 3.3, c, 1.5)
	Seg(p, 9.4, 3.3, 11.6, 3, c, 1.5)
	Seg(p, 11.6, 3, 13.8, 5.4, c, 1.5)
	Seg(p, 13.8, 5.4, 13.4, 8.6, c, 1.5)
	Seg(p, 13.4, 8.6, 8, 14, c, 1.5)
end
function Draw.lock(p, c)
	Seg(p, 3, 7, 13, 7, c, 1.5)
	Seg(p, 13, 7, 13, 14.5, c, 1.5)
	Seg(p, 13, 14.5, 3, 14.5, c, 1.5)
	Seg(p, 3, 14.5, 3, 7, c, 1.5)
	Seg(p, 5, 7, 5, 4.5, c, 1.5)
	Seg(p, 5, 4.5, 6.5, 2.5, c, 1.5)
	Seg(p, 6.5, 2.5, 9.5, 2.5, c, 1.5)
	Seg(p, 9.5, 2.5, 11, 4.5, c, 1.5)
	Seg(p, 11, 4.5, 11, 7, c, 1.5)
	Fill(p, 7, 9.7, 2, 2.4, c, true)
end
function Draw.key(p, c)
	Ring(p, 1.5, 3.5, 6, 6, c, 1.5)
	Seg(p, 8.8, 8.5, 14, 13.7, c, 1.5)
	Seg(p, 11.5, 11.2, 13.2, 9.5, c, 1.5)
	Seg(p, 13, 13.2, 14.5, 11.7, c, 1.4)
end
function Draw.eye(p, c)
	Seg(p, 1, 8, 4, 4.5, c, 1.4)
	Seg(p, 4, 4.5, 8, 3.2, c, 1.4)
	Seg(p, 8, 3.2, 12, 4.5, c, 1.4)
	Seg(p, 12, 4.5, 15, 8, c, 1.4)
	Seg(p, 15, 8, 12, 11.5, c, 1.4)
	Seg(p, 12, 11.5, 8, 12.8, c, 1.4)
	Seg(p, 8, 12.8, 4, 11.5, c, 1.4)
	Seg(p, 4, 11.5, 1, 8, c, 1.4)
	Ring(p, 6.3, 6.3, 3.4, 3.4, c, 1.4)
end
function Draw.clock(p, c)
	Ring(p, 2, 2, 12, 12, c, 1.5)
	Seg(p, 8, 4.2, 8, 8.2, c, 1.5)
	Seg(p, 8, 8.2, 10.8, 9.8, c, 1.5)
end
function Draw.folder(p, c)
	Seg(p, 1.8, 13, 1.8, 3.5, c, 1.5)
	Seg(p, 1.8, 3.5, 6, 3.5, c, 1.5)
	Seg(p, 6, 3.5, 7.5, 5.2, c, 1.5)
	Seg(p, 7.5, 5.2, 14.2, 5.2, c, 1.5)
	Seg(p, 14.2, 5.2, 14.2, 13, c, 1.5)
	Seg(p, 14.2, 13, 1.8, 13, c, 1.5)
end
function Draw.file(p, c)
	Seg(p, 3.5, 1.8, 9.5, 1.8, c, 1.5)
	Seg(p, 9.5, 1.8, 12.8, 5.2, c, 1.5)
	Seg(p, 12.8, 5.2, 12.8, 14.2, c, 1.5)
	Seg(p, 12.8, 14.2, 3.5, 14.2, c, 1.5)
	Seg(p, 3.5, 14.2, 3.5, 1.8, c, 1.5)
	Seg(p, 9.5, 1.8, 9.5, 5.2, c, 1.4)
	Seg(p, 9.5, 5.2, 12.8, 5.2, c, 1.4)
	Seg(p, 5.5, 9, 10.8, 9, c, 1.3)
	Seg(p, 5.5, 11.6, 10.8, 11.6, c, 1.3)
end
function Draw.download(p, c)
	Seg(p, 8, 2, 8, 10.5, c, 1.5)
	Seg(p, 4.5, 7.5, 8, 11, c, 1.5)
	Seg(p, 8, 11, 11.5, 7.5, c, 1.5)
	Seg(p, 2.5, 14, 13.5, 14, c, 1.5)
end
function Draw.upload(p, c)
	Seg(p, 8, 11.5, 8, 3, c, 1.5)
	Seg(p, 4.5, 6, 8, 2.5, c, 1.5)
	Seg(p, 8, 2.5, 11.5, 6, c, 1.5)
	Seg(p, 2.5, 14, 13.5, 14, c, 1.5)
end
function Draw.play(p, c)
	Seg(p, 4.5, 2.5, 13, 8, c, 1.6)
	Seg(p, 13, 8, 4.5, 13.5, c, 1.6)
	Seg(p, 4.5, 13.5, 4.5, 2.5, c, 1.6)
end
function Draw.pause(p, c)
	Fill(p, 3.5, 2.5, 3.2, 11, c)
	Fill(p, 9.3, 2.5, 3.2, 11, c)
end
function Draw.refresh(p, c)
	Seg(p, 13.5, 8, 12.5, 4.8, c, 1.5)
	Seg(p, 12.5, 4.8, 9.5, 2.7, c, 1.5)
	Seg(p, 9.5, 2.7, 6, 2.9, c, 1.5)
	Seg(p, 6, 2.9, 3.2, 5, c, 1.5)
	Seg(p, 2.5, 8, 3.5, 11.2, c, 1.5)
	Seg(p, 3.5, 11.2, 6.5, 13.3, c, 1.5)
	Seg(p, 6.5, 13.3, 10, 13.1, c, 1.5)
	Seg(p, 10, 13.1, 12.8, 11, c, 1.5)
	Seg(p, 3.2, 2.2, 3.2, 5.2, c, 1.4)
	Seg(p, 3.2, 5.2, 6.2, 5.2, c, 1.4)
	Seg(p, 12.8, 13.8, 12.8, 10.8, c, 1.4)
	Seg(p, 12.8, 10.8, 9.8, 10.8, c, 1.4)
end
function Draw.trash(p, c)
	Seg(p, 2.5, 4.2, 13.5, 4.2, c, 1.5)
	Seg(p, 6, 4.2, 6, 2.4, c, 1.4)
	Seg(p, 6, 2.4, 10, 2.4, c, 1.4)
	Seg(p, 10, 2.4, 10, 4.2, c, 1.4)
	Seg(p, 3.8, 4.2, 4.5, 14, c, 1.5)
	Seg(p, 4.5, 14, 11.5, 14, c, 1.5)
	Seg(p, 11.5, 14, 12.2, 4.2, c, 1.5)
	Seg(p, 6.6, 6.8, 6.8, 11.8, c, 1.3)
	Seg(p, 9.4, 6.8, 9.2, 11.8, c, 1.3)
end
function Draw.pencil(p, c)
	Seg(p, 3, 13, 3.8, 10, c, 1.5)
	Seg(p, 3, 13, 6, 12.2, c, 1.5)
	Seg(p, 3.8, 10, 10.8, 3, c, 1.5)
	Seg(p, 10.8, 3, 13, 5.2, c, 1.5)
	Seg(p, 13, 5.2, 6, 12.2, c, 1.5)
end
function Draw.bag(p, c)
	Seg(p, 3, 5, 13, 5, c, 1.5)
	Seg(p, 13, 5, 14, 14, c, 1.5)
	Seg(p, 14, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 3, 5, c, 1.5)
	Seg(p, 5.5, 5, 5.5, 3.5, c, 1.5)
	Seg(p, 5.5, 3.5, 6.8, 2, c, 1.5)
	Seg(p, 6.8, 2, 9.2, 2, c, 1.5)
	Seg(p, 9.2, 2, 10.5, 3.5, c, 1.5)
	Seg(p, 10.5, 3.5, 10.5, 5, c, 1.5)
end
function Draw.cart(p, c)
	Seg(p, 1, 2.5, 3, 2.5, c, 1.5)
	Seg(p, 3, 2.5, 4.5, 10.5, c, 1.5)
	Seg(p, 4.5, 10.5, 12.5, 10.5, c, 1.5)
	Seg(p, 12.5, 10.5, 13.8, 5, c, 1.5)
	Seg(p, 13.8, 5, 3.6, 5, c, 1.5)
	Fill(p, 5, 12.3, 2.4, 2.4, c, true)
	Fill(p, 10, 12.3, 2.4, 2.4, c, true)
end
function Draw.trophy(p, c)
	Seg(p, 4, 2, 12, 2, c, 1.5)
	Seg(p, 12, 2, 12, 6, c, 1.5)
	Seg(p, 12, 6, 10.5, 9, c, 1.5)
	Seg(p, 10.5, 9, 8, 10, c, 1.5)
	Seg(p, 8, 10, 5.5, 9, c, 1.5)
	Seg(p, 5.5, 9, 4, 6, c, 1.5)
	Seg(p, 4, 6, 4, 2, c, 1.5)
	Seg(p, 4, 3.5, 1.8, 3.5, c, 1.3)
	Seg(p, 1.8, 3.5, 2, 6, c, 1.3)
	Seg(p, 2, 6, 4.6, 7, c, 1.3)
	Seg(p, 12, 3.5, 14.2, 3.5, c, 1.3)
	Seg(p, 14.2, 3.5, 14, 6, c, 1.3)
	Seg(p, 14, 6, 11.4, 7, c, 1.3)
	Seg(p, 8, 10, 8, 12.8, c, 1.5)
	Seg(p, 5, 14.2, 11, 14.2, c, 1.5)
end
function Draw.flag(p, c)
	Seg(p, 3.2, 1.5, 3.2, 15, c, 1.5)
	Seg(p, 3.2, 2.5, 12.5, 2.5, c, 1.5)
	Seg(p, 12.5, 2.5, 10.3, 5.5, c, 1.5)
	Seg(p, 10.3, 5.5, 12.5, 8.5, c, 1.5)
	Seg(p, 12.5, 8.5, 3.2, 8.5, c, 1.5)
end
function Draw.flame(p, c)
	Seg(p, 8, 1.2, 11.8, 5.5, c, 1.5)
	Seg(p, 11.8, 5.5, 13, 9, c, 1.5)
	Seg(p, 13, 9, 11.5, 12.8, c, 1.5)
	Seg(p, 11.5, 12.8, 8, 14.8, c, 1.5)
	Seg(p, 8, 14.8, 4.5, 12.8, c, 1.5)
	Seg(p, 4.5, 12.8, 3, 9.5, c, 1.5)
	Seg(p, 3, 9.5, 4.5, 6.5, c, 1.5)
	Seg(p, 4.5, 6.5, 6.2, 8, c, 1.5)
	Seg(p, 6.2, 8, 8, 1.2, c, 1.5)
end
function Draw.diamond(p, c)
	Seg(p, 4, 2.5, 12, 2.5, c, 1.5)
	Seg(p, 12, 2.5, 14.8, 6, c, 1.5)
	Seg(p, 14.8, 6, 8, 14, c, 1.5)
	Seg(p, 8, 14, 1.2, 6, c, 1.5)
	Seg(p, 1.2, 6, 4, 2.5, c, 1.5)
	Seg(p, 1.5, 6, 14.5, 6, c, 1.3)
end
function Draw.grid(p, c)
	Seg(p, 2, 2, 7, 2, c, 1.5)
	Seg(p, 7, 2, 7, 7, c, 1.5)
	Seg(p, 7, 7, 2, 7, c, 1.5)
	Seg(p, 2, 7, 2, 2, c, 1.5)
	Seg(p, 9, 2, 14, 2, c, 1.5)
	Seg(p, 14, 2, 14, 7, c, 1.5)
	Seg(p, 14, 7, 9, 7, c, 1.5)
	Seg(p, 9, 7, 9, 2, c, 1.5)
	Seg(p, 2, 9, 7, 9, c, 1.5)
	Seg(p, 7, 9, 7, 14, c, 1.5)
	Seg(p, 7, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 2, 9, c, 1.5)
	Seg(p, 9, 9, 14, 9, c, 1.5)
	Seg(p, 14, 9, 14, 14, c, 1.5)
	Seg(p, 14, 14, 9, 14, c, 1.5)
	Seg(p, 9, 14, 9, 9, c, 1.5)
end
function Draw.sliders(p, c)
	Seg(p, 2, 4.5, 14, 4.5, c, 1.4)
	Seg(p, 2, 11.5, 14, 11.5, c, 1.4)
	Ring(p, 5.2, 3, 3, 3, c, 1.3)
	Ring(p, 9.2, 10, 3, 3, c, 1.3)
end
function Draw.wifi(p, c)
	Seg(p, 1.5, 6, 4, 4, c, 1.5)
	Seg(p, 4, 4, 8, 2.8, c, 1.5)
	Seg(p, 8, 2.8, 12, 4, c, 1.5)
	Seg(p, 12, 4, 14.5, 6, c, 1.5)
	Seg(p, 3.8, 8.8, 5.5, 7.5, c, 1.5)
	Seg(p, 5.5, 7.5, 8, 6.8, c, 1.5)
	Seg(p, 8, 6.8, 10.5, 7.5, c, 1.5)
	Seg(p, 10.5, 7.5, 12.2, 8.8, c, 1.5)
	Seg(p, 6, 11, 8, 10, c, 1.5)
	Seg(p, 8, 10, 10, 11, c, 1.5)
	Fill(p, 7, 12.8, 2, 2, c, true)
end
function Draw.code(p, c)
	Seg(p, 5.5, 3.5, 1.5, 8, c, 1.6)
	Seg(p, 1.5, 8, 5.5, 12.5, c, 1.6)
	Seg(p, 10.5, 3.5, 14.5, 8, c, 1.6)
	Seg(p, 14.5, 8, 10.5, 12.5, c, 1.6)
	Seg(p, 9, 2.5, 7, 13.5, c, 1.4)
end
function Draw.bug(p, c)
	Ring(p, 5, 4, 6, 8, c, 1.5)
	Seg(p, 8, 4, 8, 12, c, 1.2)
	Seg(p, 3, 6, 5.2, 7, c, 1.3)
	Seg(p, 3, 10, 5.2, 9.2, c, 1.3)
	Seg(p, 13, 6, 10.8, 7, c, 1.3)
	Seg(p, 13, 10, 10.8, 9.2, c, 1.3)
	Seg(p, 6, 3.4, 5, 1.8, c, 1.3)
	Seg(p, 10, 3.4, 11, 1.8, c, 1.3)
end
function Draw.link(p, c)
	Seg(p, 6.8, 9.2, 5.2, 10.8, c, 1.5)
	Seg(p, 5.2, 10.8, 3.5, 10.8, c, 1.5)
	Seg(p, 3.5, 10.8, 2, 9.2, c, 1.5)
	Seg(p, 2, 9.2, 2, 7.6, c, 1.5)
	Seg(p, 2, 7.6, 3.6, 6, c, 1.5)
	Seg(p, 3.6, 6, 5.2, 6, c, 1.5)
	Seg(p, 9.2, 6.8, 10.8, 5.2, c, 1.5)
	Seg(p, 10.8, 5.2, 12.5, 5.2, c, 1.5)
	Seg(p, 12.5, 5.2, 14, 6.8, c, 1.5)
	Seg(p, 14, 6.8, 14, 8.4, c, 1.5)
	Seg(p, 14, 8.4, 12.4, 10, c, 1.5)
	Seg(p, 12.4, 10, 10.8, 10, c, 1.5)
	Seg(p, 5.8, 8, 10.2, 8, c, 1.5)
end
function Draw.mail(p, c)
	Seg(p, 1.8, 3.5, 14.2, 3.5, c, 1.5)
	Seg(p, 14.2, 3.5, 14.2, 13, c, 1.5)
	Seg(p, 14.2, 13, 1.8, 13, c, 1.5)
	Seg(p, 1.8, 13, 1.8, 3.5, c, 1.5)
	Seg(p, 1.8, 4, 8, 9, c, 1.4)
	Seg(p, 8, 9, 14.2, 4, c, 1.4)
end
function Draw.camera(p, c)
	Seg(p, 1.8, 5, 4.8, 5, c, 1.5)
	Seg(p, 4.8, 5, 6, 3, c, 1.5)
	Seg(p, 6, 3, 10, 3, c, 1.5)
	Seg(p, 10, 3, 11.2, 5, c, 1.5)
	Seg(p, 11.2, 5, 14.2, 5, c, 1.5)
	Seg(p, 14.2, 5, 14.2, 13, c, 1.5)
	Seg(p, 14.2, 13, 1.8, 13, c, 1.5)
	Seg(p, 1.8, 13, 1.8, 5, c, 1.5)
	Ring(p, 6, 6.5, 4, 4, c, 1.4)
end
function Draw.target(p, c)
	Ring(p, 2, 2, 12, 12, c, 1.4)
	Ring(p, 5, 5, 6, 6, c, 1.3)
	Fill(p, 7, 7, 2, 2, c, true)
end
function Draw.rocket(p, c)
	Seg(p, 8, 1.2, 11.2, 4.5, c, 1.4)
	Seg(p, 11.2, 4.5, 11.2, 9.5, c, 1.4)
	Seg(p, 11.2, 9.5, 8, 12.5, c, 1.4)
	Seg(p, 8, 12.5, 4.8, 9.5, c, 1.4)
	Seg(p, 4.8, 9.5, 4.8, 4.5, c, 1.4)
	Seg(p, 4.8, 4.5, 8, 1.2, c, 1.4)
	Ring(p, 6.7, 5.2, 2.6, 2.6, c, 1.2)
	Seg(p, 4.8, 8, 2.5, 10.5, c, 1.3)
	Seg(p, 2.5, 10.5, 2.5, 12.5, c, 1.3)
	Seg(p, 2.5, 12.5, 5.2, 11, c, 1.3)
	Seg(p, 11.2, 8, 13.5, 10.5, c, 1.3)
	Seg(p, 13.5, 10.5, 13.5, 12.5, c, 1.3)
	Seg(p, 13.5, 12.5, 10.8, 11, c, 1.3)
	Seg(p, 8, 13.2, 8, 15, c, 1.5)
end
function Draw.egg(p, c)
	Seg(p, 8, 1.5, 10.8, 4.5, c, 1.5)
	Seg(p, 10.8, 4.5, 12.3, 8.2, c, 1.5)
	Seg(p, 12.3, 8.2, 11.8, 11.5, c, 1.5)
	Seg(p, 11.8, 11.5, 9.8, 13.8, c, 1.5)
	Seg(p, 9.8, 13.8, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 6.2, 13.8, c, 1.5)
	Seg(p, 6.2, 13.8, 4.2, 11.5, c, 1.5)
	Seg(p, 4.2, 11.5, 3.7, 8.2, c, 1.5)
	Seg(p, 3.7, 8.2, 5.2, 4.5, c, 1.5)
	Seg(p, 5.2, 4.5, 8, 1.5, c, 1.5)
end
function Draw.paw(p, c)
	Seg(p, 4.5, 12.5, 4.5, 10.5, c, 1.5)
	Seg(p, 4.5, 10.5, 6.5, 8.2, c, 1.5)
	Seg(p, 6.5, 8.2, 9.5, 8.2, c, 1.5)
	Seg(p, 9.5, 8.2, 11.5, 10.5, c, 1.5)
	Seg(p, 11.5, 10.5, 11.5, 12.5, c, 1.5)
	Seg(p, 11.5, 12.5, 9.5, 13.5, c, 1.5)
	Seg(p, 9.5, 13.5, 6.5, 13.5, c, 1.5)
	Seg(p, 6.5, 13.5, 4.5, 12.5, c, 1.5)
	Fill(p, 1.8, 5.5, 2.6, 3.2, c, true)
	Fill(p, 5.2, 2.2, 2.6, 3.6, c, true)
	Fill(p, 8.2, 2.2, 2.6, 3.6, c, true)
	Fill(p, 11.6, 5.5, 2.6, 3.2, c, true)
end
function Draw.tag(p, c)
	Seg(p, 1.8, 2.5, 8.5, 2.5, c, 1.5)
	Seg(p, 8.5, 2.5, 14.2, 8.2, c, 1.5)
	Seg(p, 14.2, 8.2, 8.4, 14, c, 1.5)
	Seg(p, 8.4, 14, 1.8, 7.5, c, 1.5)
	Seg(p, 1.8, 7.5, 1.8, 2.5, c, 1.5)
	Fill(p, 4.2, 4.5, 2.2, 2.2, c, true)
end
function Draw.map(p, c)
	Seg(p, 1.5, 3.5, 5.5, 2, c, 1.4)
	Seg(p, 5.5, 2, 10.5, 3.8, c, 1.4)
	Seg(p, 10.5, 3.8, 14.5, 2.2, c, 1.4)
	Seg(p, 14.5, 2.2, 14.5, 12.5, c, 1.4)
	Seg(p, 14.5, 12.5, 10.5, 14, c, 1.4)
	Seg(p, 10.5, 14, 5.5, 12.2, c, 1.4)
	Seg(p, 5.5, 12.2, 1.5, 13.8, c, 1.4)
	Seg(p, 1.5, 13.8, 1.5, 3.5, c, 1.4)
	Seg(p, 5.5, 2, 5.5, 12.2, c, 1.3)
	Seg(p, 10.5, 3.8, 10.5, 14, c, 1.3)
end
function Draw.drop(p, c)
	Seg(p, 8, 1.5, 12.2, 7, c, 1.5)
	Seg(p, 12.2, 7, 12.5, 10, c, 1.5)
	Seg(p, 12.5, 10, 10.5, 13, c, 1.5)
	Seg(p, 10.5, 13, 8, 14.2, c, 1.5)
	Seg(p, 8, 14.2, 5.5, 13, c, 1.5)
	Seg(p, 5.5, 13, 3.5, 10, c, 1.5)
	Seg(p, 3.5, 10, 3.8, 7, c, 1.5)
	Seg(p, 3.8, 7, 8, 1.5, c, 1.5)
end
function Draw.info(p, c)
	Ring(p, 2, 2, 12, 12, c, 1.5)
	Seg(p, 8, 7.2, 8, 11.2, c, 1.6)
	Fill(p, 7, 4.4, 2, 2, c, true)
end
function Draw.wallet(p, c)
	Seg(p, 2, 4.5, 13.5, 4.5, c, 1.5)
	Seg(p, 13.5, 4.5, 13.5, 13.5, c, 1.5)
	Seg(p, 13.5, 13.5, 2, 13.5, c, 1.5)
	Seg(p, 2, 13.5, 2, 4.5, c, 1.5)
	Seg(p, 2, 4.5, 3, 2.5, c, 1.4)
	Seg(p, 3, 2.5, 11.5, 2.5, c, 1.4)
	Seg(p, 11.5, 2.5, 11.5, 4.5, c, 1.4)
	Fill(p, 9.5, 8, 3, 2.4, c)
end
function Draw.sun(p, c)
	Ring(p, 4.5, 4.5, 7, 7, c, 1.5)
	Seg(p, 13.8, 8, 15.5, 8, c, 1.4)
	Seg(p, 12.1, 12.1, 13.3, 13.3, c, 1.4)
	Seg(p, 8, 13.8, 8, 15.5, c, 1.4)
	Seg(p, 3.9, 12.1, 2.7, 13.3, c, 1.4)
	Seg(p, 2.2, 8, 0.5, 8, c, 1.4)
	Seg(p, 3.9, 3.9, 2.7, 2.7, c, 1.4)
	Seg(p, 8, 2.2, 8, 0.5, c, 1.4)
	Seg(p, 12.1, 3.9, 13.3, 2.7, c, 1.4)
end
function Draw.moon(p, c)
	Seg(p, 11.5, 2, 7, 3.5, c, 1.5)
	Seg(p, 7, 3.5, 4, 7, c, 1.5)
	Seg(p, 4, 7, 3.5, 11, c, 1.5)
	Seg(p, 3.5, 11, 6, 14, c, 1.5)
	Seg(p, 6, 14, 10, 14.5, c, 1.5)
	Seg(p, 10, 14.5, 13.8, 11.5, c, 1.5)
	Seg(p, 13.8, 11.5, 9.5, 11, c, 1.5)
	Seg(p, 9.5, 11, 7.5, 8, c, 1.5)
	Seg(p, 7.5, 8, 8, 4.5, c, 1.5)
	Seg(p, 8, 4.5, 11.5, 2, c, 1.5)
end
function Draw.music(p, c)
	Seg(p, 5.5, 12, 5.5, 3, c, 1.5)
	Seg(p, 5.5, 3, 13, 1.5, c, 1.5)
	Seg(p, 13, 1.5, 13, 10.5, c, 1.5)
	Ring(p, 2.5, 10.5, 3, 3, c, 1.3)
	Ring(p, 10, 9, 3, 3, c, 1.3)
end
function Draw.inbox(p, c)
	Seg(p, 1.8, 9, 4, 3, c, 1.5)
	Seg(p, 4, 3, 12, 3, c, 1.5)
	Seg(p, 12, 3, 14.2, 9, c, 1.5)
	Seg(p, 14.2, 9, 14.2, 13.5, c, 1.5)
	Seg(p, 14.2, 13.5, 1.8, 13.5, c, 1.5)
	Seg(p, 1.8, 13.5, 1.8, 9, c, 1.5)
	Seg(p, 1.8, 9, 5.5, 9, c, 1.4)
	Seg(p, 5.5, 9, 6.5, 11, c, 1.4)
	Seg(p, 6.5, 11, 9.5, 11, c, 1.4)
	Seg(p, 9.5, 11, 10.5, 9, c, 1.4)
	Seg(p, 10.5, 9, 14.2, 9, c, 1.4)
end

-- icon tambahan (otomatis dipakai buat tab baru lewat kata kunci) -------------
local function RingR(p, x, y, w, h, rot, color, th)
	local r = Ring(p, x, y, w, h, color, th); r.Rotation = rot; return r
end
function Draw.arrowup(p, c)
	Seg(p, 8, 14, 8, 2.5, c, 1.5)
	Seg(p, 3.5, 7, 8, 2.5, c, 1.5)
	Seg(p, 8, 2.5, 12.5, 7, c, 1.5)
end
function Draw.arrowdown(p, c)
	Seg(p, 8, 2, 8, 13.5, c, 1.5)
	Seg(p, 3.5, 9, 8, 13.5, c, 1.5)
	Seg(p, 8, 13.5, 12.5, 9, c, 1.5)
end
function Draw.arrowleft(p, c)
	Seg(p, 14, 8, 2.5, 8, c, 1.5)
	Seg(p, 7, 3.5, 2.5, 8, c, 1.5)
	Seg(p, 2.5, 8, 7, 12.5, c, 1.5)
end
function Draw.arrowright(p, c)
	Seg(p, 2, 8, 13.5, 8, c, 1.5)
	Seg(p, 9, 3.5, 13.5, 8, c, 1.5)
	Seg(p, 13.5, 8, 9, 12.5, c, 1.5)
end
function Draw.plus(p, c)
	Seg(p, 8, 3, 8, 13, c, 1.5)
	Seg(p, 3, 8, 13, 8, c, 1.5)
end
function Draw.power(p, c)
	Seg(p, 10.5, 4.67, 11.7, 5.63, c, 1.5)
	Seg(p, 11.7, 5.63, 12.54, 6.91, c, 1.5)
	Seg(p, 12.54, 6.91, 12.96, 8.39, c, 1.5)
	Seg(p, 12.96, 8.39, 12.91, 9.92, c, 1.5)
	Seg(p, 12.91, 9.92, 12.41, 11.37, c, 1.5)
	Seg(p, 12.41, 11.37, 11.48, 12.59, c, 1.5)
	Seg(p, 11.48, 12.59, 10.23, 13.48, c, 1.5)
	Seg(p, 10.23, 13.48, 8.77, 13.94, c, 1.5)
	Seg(p, 8.77, 13.94, 7.23, 13.94, c, 1.5)
	Seg(p, 7.23, 13.94, 5.77, 13.48, c, 1.5)
	Seg(p, 5.77, 13.48, 4.52, 12.59, c, 1.5)
	Seg(p, 4.52, 12.59, 3.59, 11.37, c, 1.5)
	Seg(p, 3.59, 11.37, 3.09, 9.92, c, 1.5)
	Seg(p, 3.09, 9.92, 3.04, 8.39, c, 1.5)
	Seg(p, 3.04, 8.39, 3.46, 6.91, c, 1.5)
	Seg(p, 3.46, 6.91, 4.3, 5.63, c, 1.5)
	Seg(p, 4.3, 5.63, 5.5, 4.67, c, 1.5)
	Seg(p, 8, 1.8, 8, 8, c, 1.5)
end
function Draw.volume(p, c)
	Seg(p, 1.8, 6, 4.8, 6, c, 1.5)
	Seg(p, 4.8, 6, 8.2, 3, c, 1.5)
	Seg(p, 8.2, 3, 8.2, 13, c, 1.5)
	Seg(p, 8.2, 13, 4.8, 10, c, 1.5)
	Seg(p, 4.8, 10, 1.8, 10, c, 1.5)
	Seg(p, 1.8, 10, 1.8, 6, c, 1.5)
	Seg(p, 11.08, 5.47, 11.68, 6.2, c, 1.5)
	Seg(p, 11.68, 6.2, 12.07, 7.06, c, 1.5)
	Seg(p, 12.07, 7.06, 12.2, 8, c, 1.5)
	Seg(p, 12.2, 8, 12.07, 8.94, c, 1.5)
	Seg(p, 12.07, 8.94, 11.68, 9.8, c, 1.5)
	Seg(p, 11.68, 9.8, 11.08, 10.53, c, 1.5)
	Seg(p, 12.81, 3.54, 13.89, 4.82, c, 1.5)
	Seg(p, 13.89, 4.82, 14.57, 6.35, c, 1.5)
	Seg(p, 14.57, 6.35, 14.8, 8, c, 1.5)
	Seg(p, 14.8, 8, 14.57, 9.65, c, 1.5)
	Seg(p, 14.57, 9.65, 13.89, 11.18, c, 1.5)
	Seg(p, 13.89, 11.18, 12.81, 12.46, c, 1.5)
end
function Draw.mic(p, c)
	Seg(p, 5.5, 4.5, 5.5, 8, c, 1.5)
	Seg(p, 10.5, 4.5, 10.5, 8, c, 1.5)
	Seg(p, 5.5, 4.5, 5.6, 3.8, c, 1.5)
	Seg(p, 5.6, 3.8, 5.9, 3.15, c, 1.5)
	Seg(p, 5.9, 3.15, 6.36, 2.61, c, 1.5)
	Seg(p, 6.36, 2.61, 6.96, 2.23, c, 1.5)
	Seg(p, 6.96, 2.23, 7.64, 2.03, c, 1.5)
	Seg(p, 7.64, 2.03, 8.36, 2.03, c, 1.5)
	Seg(p, 8.36, 2.03, 9.04, 2.23, c, 1.5)
	Seg(p, 9.04, 2.23, 9.64, 2.61, c, 1.5)
	Seg(p, 9.64, 2.61, 10.1, 3.15, c, 1.5)
	Seg(p, 10.1, 3.15, 10.4, 3.8, c, 1.5)
	Seg(p, 10.4, 3.8, 10.5, 4.5, c, 1.5)
	Seg(p, 10.5, 8, 10.4, 8.7, c, 1.5)
	Seg(p, 10.4, 8.7, 10.1, 9.35, c, 1.5)
	Seg(p, 10.1, 9.35, 9.64, 9.89, c, 1.5)
	Seg(p, 9.64, 9.89, 9.04, 10.27, c, 1.5)
	Seg(p, 9.04, 10.27, 8.36, 10.47, c, 1.5)
	Seg(p, 8.36, 10.47, 7.64, 10.47, c, 1.5)
	Seg(p, 7.64, 10.47, 6.96, 10.27, c, 1.5)
	Seg(p, 6.96, 10.27, 6.36, 9.89, c, 1.5)
	Seg(p, 6.36, 9.89, 5.9, 9.35, c, 1.5)
	Seg(p, 5.9, 9.35, 5.6, 8.7, c, 1.5)
	Seg(p, 5.6, 8.7, 5.5, 8, c, 1.5)
	Seg(p, 12.98, 8.44, 12.64, 9.87, c, 1.5)
	Seg(p, 12.64, 9.87, 11.89, 11.15, c, 1.5)
	Seg(p, 11.89, 11.15, 10.8, 12.15, c, 1.5)
	Seg(p, 10.8, 12.15, 9.46, 12.78, c, 1.5)
	Seg(p, 9.46, 12.78, 8, 13, c, 1.5)
	Seg(p, 8, 13, 6.54, 12.78, c, 1.5)
	Seg(p, 6.54, 12.78, 5.2, 12.15, c, 1.5)
	Seg(p, 5.2, 12.15, 4.11, 11.15, c, 1.5)
	Seg(p, 4.11, 11.15, 3.36, 9.87, c, 1.5)
	Seg(p, 3.36, 9.87, 3.02, 8.44, c, 1.5)
	Seg(p, 8, 13, 8, 14.5, c, 1.5)
	Seg(p, 5.5, 14.5, 10.5, 14.5, c, 1.5)
end
function Draw.headphones(p, c)
	Seg(p, 2.4, 8.5, 2.63, 6.92, c, 1.5)
	Seg(p, 2.63, 6.92, 3.29, 5.47, c, 1.5)
	Seg(p, 3.29, 5.47, 4.33, 4.27, c, 1.5)
	Seg(p, 4.33, 4.27, 5.67, 3.41, c, 1.5)
	Seg(p, 5.67, 3.41, 7.2, 2.96, c, 1.5)
	Seg(p, 7.2, 2.96, 8.8, 2.96, c, 1.5)
	Seg(p, 8.8, 2.96, 10.33, 3.41, c, 1.5)
	Seg(p, 10.33, 3.41, 11.67, 4.27, c, 1.5)
	Seg(p, 11.67, 4.27, 12.71, 5.47, c, 1.5)
	Seg(p, 12.71, 5.47, 13.37, 6.92, c, 1.5)
	Seg(p, 13.37, 6.92, 13.6, 8.5, c, 1.5)
	Fill(p, 2, 8.5, 3, 5.2, c)
	Fill(p, 11, 8.5, 3, 5.2, c)
end
function Draw.image(p, c)
	Seg(p, 1.8, 2.5, 14.2, 2.5, c, 1.5)
	Seg(p, 14.2, 2.5, 14.2, 13.5, c, 1.5)
	Seg(p, 14.2, 13.5, 1.8, 13.5, c, 1.5)
	Seg(p, 1.8, 13.5, 1.8, 2.5, c, 1.5)
	Fill(p, 4.1, 5, 2.4, 2.4, c, true)
	Seg(p, 2, 12.5, 6, 8.5, c, 1.5)
	Seg(p, 6, 8.5, 9, 11.5, c, 1.5)
	Seg(p, 9, 11.5, 11, 9.5, c, 1.5)
	Seg(p, 11, 9.5, 14, 12.5, c, 1.5)
end
function Draw.video(p, c)
	Seg(p, 1.5, 4, 10, 4, c, 1.5)
	Seg(p, 10, 4, 10, 12, c, 1.5)
	Seg(p, 10, 12, 1.5, 12, c, 1.5)
	Seg(p, 1.5, 12, 1.5, 4, c, 1.5)
	Seg(p, 10, 7.2, 14.5, 4.8, c, 1.5)
	Seg(p, 14.5, 4.8, 14.5, 11.2, c, 1.5)
	Seg(p, 14.5, 11.2, 10, 8.8, c, 1.5)
end
function Draw.monitor(p, c)
	Seg(p, 1.5, 2.5, 14.5, 2.5, c, 1.5)
	Seg(p, 14.5, 2.5, 14.5, 10.5, c, 1.5)
	Seg(p, 14.5, 10.5, 1.5, 10.5, c, 1.5)
	Seg(p, 1.5, 10.5, 1.5, 2.5, c, 1.5)
	Seg(p, 8, 10.5, 8, 13.5, c, 1.5)
	Seg(p, 5, 13.5, 11, 13.5, c, 1.5)
end
function Draw.phone(p, c)
	Seg(p, 4.5, 1.5, 11.5, 1.5, c, 1.5)
	Seg(p, 11.5, 1.5, 11.5, 14.5, c, 1.5)
	Seg(p, 11.5, 14.5, 4.5, 14.5, c, 1.5)
	Seg(p, 4.5, 14.5, 4.5, 1.5, c, 1.5)
	Seg(p, 7, 12.6, 9, 12.6, c, 1.5)
end
function Draw.cloud(p, c)
	Seg(p, 4.2, 12.5, 11.8, 12.5, c, 1.5)
	Seg(p, 4.2, 12.5, 3.41, 12.39, c, 1.5)
	Seg(p, 3.41, 12.39, 2.69, 12.06, c, 1.5)
	Seg(p, 2.69, 12.06, 2.08, 11.53, c, 1.5)
	Seg(p, 2.08, 11.53, 1.65, 10.86, c, 1.5)
	Seg(p, 1.65, 10.86, 1.43, 10.1, c, 1.5)
	Seg(p, 1.43, 10.1, 1.43, 9.3, c, 1.5)
	Seg(p, 1.43, 9.3, 1.65, 8.54, c, 1.5)
	Seg(p, 1.65, 8.54, 2.08, 7.87, c, 1.5)
	Seg(p, 2.08, 7.87, 2.69, 7.34, c, 1.5)
	Seg(p, 2.69, 7.34, 3.41, 7.01, c, 1.5)
	Seg(p, 3.41, 7.01, 4.2, 6.9, c, 1.5)
	Seg(p, 4.61, 7.1, 4.85, 6.11, c, 1.5)
	Seg(p, 4.85, 6.11, 5.37, 5.24, c, 1.5)
	Seg(p, 5.37, 5.24, 6.13, 4.56, c, 1.5)
	Seg(p, 6.13, 4.56, 7.06, 4.13, c, 1.5)
	Seg(p, 7.06, 4.13, 8.07, 4, c, 1.5)
	Seg(p, 8.07, 4, 9.07, 4.17, c, 1.5)
	Seg(p, 9.07, 4.17, 9.98, 4.63, c, 1.5)
	Seg(p, 9.98, 4.63, 10.71, 5.34, c, 1.5)
	Seg(p, 10.71, 5.34, 11.19, 6.24, c, 1.5)
	Seg(p, 11.8, 7.1, 12.56, 7.21, c, 1.5)
	Seg(p, 12.56, 7.21, 13.26, 7.53, c, 1.5)
	Seg(p, 13.26, 7.53, 13.84, 8.03, c, 1.5)
	Seg(p, 13.84, 8.03, 14.26, 8.68, c, 1.5)
	Seg(p, 14.26, 8.68, 14.47, 9.42, c, 1.5)
	Seg(p, 14.47, 9.42, 14.47, 10.18, c, 1.5)
	Seg(p, 14.47, 10.18, 14.26, 10.92, c, 1.5)
	Seg(p, 14.26, 10.92, 13.84, 11.57, c, 1.5)
	Seg(p, 13.84, 11.57, 13.26, 12.07, c, 1.5)
	Seg(p, 13.26, 12.07, 12.56, 12.39, c, 1.5)
	Seg(p, 12.56, 12.39, 11.8, 12.5, c, 1.5)
end
function Draw.database(p, c)
	Ring(p, 3, 2, 10, 4, c, 1.5)
	Seg(p, 3, 4, 3, 12, c, 1.5)
	Seg(p, 13, 4, 13, 12, c, 1.5)
	Seg(p, 13, 8, 12.8, 8.56, c, 1.5)
	Seg(p, 12.8, 8.56, 12.21, 9.08, c, 1.5)
	Seg(p, 12.21, 9.08, 11.27, 9.51, c, 1.5)
	Seg(p, 11.27, 9.51, 10.08, 9.82, c, 1.5)
	Seg(p, 10.08, 9.82, 8.71, 9.98, c, 1.5)
	Seg(p, 8.71, 9.98, 7.29, 9.98, c, 1.5)
	Seg(p, 7.29, 9.98, 5.92, 9.82, c, 1.5)
	Seg(p, 5.92, 9.82, 4.73, 9.51, c, 1.5)
	Seg(p, 4.73, 9.51, 3.79, 9.08, c, 1.5)
	Seg(p, 3.79, 9.08, 3.2, 8.56, c, 1.5)
	Seg(p, 3.2, 8.56, 3, 8, c, 1.5)
	Seg(p, 13, 12, 12.8, 12.56, c, 1.5)
	Seg(p, 12.8, 12.56, 12.21, 13.08, c, 1.5)
	Seg(p, 12.21, 13.08, 11.27, 13.51, c, 1.5)
	Seg(p, 11.27, 13.51, 10.08, 13.82, c, 1.5)
	Seg(p, 10.08, 13.82, 8.71, 13.98, c, 1.5)
	Seg(p, 8.71, 13.98, 7.29, 13.98, c, 1.5)
	Seg(p, 7.29, 13.98, 5.92, 13.82, c, 1.5)
	Seg(p, 5.92, 13.82, 4.73, 13.51, c, 1.5)
	Seg(p, 4.73, 13.51, 3.79, 13.08, c, 1.5)
	Seg(p, 3.79, 13.08, 3.2, 12.56, c, 1.5)
	Seg(p, 3.2, 12.56, 3, 12, c, 1.5)
end
function Draw.server(p, c)
	Seg(p, 2, 2.5, 14, 2.5, c, 1.5)
	Seg(p, 14, 2.5, 14, 7, c, 1.5)
	Seg(p, 14, 7, 2, 7, c, 1.5)
	Seg(p, 2, 7, 2, 2.5, c, 1.5)
	Seg(p, 2, 9, 14, 9, c, 1.5)
	Seg(p, 14, 9, 14, 13.5, c, 1.5)
	Seg(p, 14, 13.5, 2, 13.5, c, 1.5)
	Seg(p, 2, 13.5, 2, 9, c, 1.5)
	Fill(p, 3.8, 4, 1.6, 1.6, c, true)
	Fill(p, 3.8, 10.4, 1.6, 1.6, c, true)
	Seg(p, 8, 4.8, 11.5, 4.8, c, 1.2)
	Seg(p, 8, 11.2, 11.5, 11.2, c, 1.2)
end
function Draw.layers(p, c)
	Seg(p, 8, 1.5, 14.5, 5, c, 1.5)
	Seg(p, 14.5, 5, 8, 8.5, c, 1.5)
	Seg(p, 8, 8.5, 1.5, 5, c, 1.5)
	Seg(p, 1.5, 5, 8, 1.5, c, 1.5)
	Seg(p, 1.5, 8, 8, 11.5, c, 1.5)
	Seg(p, 8, 11.5, 14.5, 8, c, 1.5)
	Seg(p, 1.5, 11, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 14.5, 11, c, 1.5)
end
function Draw.box(p, c)
	Seg(p, 8, 1.5, 14, 4.8, c, 1.5)
	Seg(p, 14, 4.8, 14, 11.2, c, 1.5)
	Seg(p, 14, 11.2, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 2, 11.2, c, 1.5)
	Seg(p, 2, 11.2, 2, 4.8, c, 1.5)
	Seg(p, 2, 4.8, 8, 1.5, c, 1.5)
	Seg(p, 2, 4.8, 8, 8.2, c, 1.5)
	Seg(p, 8, 8.2, 14, 4.8, c, 1.5)
	Seg(p, 8, 8.2, 8, 14.5, c, 1.5)
end
function Draw.calendar(p, c)
	Seg(p, 2, 3.5, 14, 3.5, c, 1.5)
	Seg(p, 14, 3.5, 14, 14, c, 1.5)
	Seg(p, 14, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 2, 3.5, c, 1.5)
	Seg(p, 2, 7, 14, 7, c, 1.5)
	Seg(p, 5.5, 1.8, 5.5, 4.8, c, 1.5)
	Seg(p, 10.5, 1.8, 10.5, 4.8, c, 1.5)
	Fill(p, 4.7, 9.2, 1.6, 1.6, c, true)
	Fill(p, 7.2, 9.2, 1.6, 1.6, c, true)
	Fill(p, 9.7, 9.2, 1.6, 1.6, c, true)
	Fill(p, 4.7, 11.3, 1.6, 1.6, c, true)
	Fill(p, 7.2, 11.3, 1.6, 1.6, c, true)
end
function Draw.bookmark(p, c)
	Seg(p, 4, 1.8, 12, 1.8, c, 1.5)
	Seg(p, 12, 1.8, 12, 14.2, c, 1.5)
	Seg(p, 12, 14.2, 8, 10.8, c, 1.5)
	Seg(p, 8, 10.8, 4, 14.2, c, 1.5)
	Seg(p, 4, 14.2, 4, 1.8, c, 1.5)
end
function Draw.book(p, c)
	Seg(p, 8, 4, 8, 13.5, c, 1.5)
	Seg(p, 8, 4, 5, 2.5, c, 1.5)
	Seg(p, 5, 2.5, 1.8, 3.2, c, 1.5)
	Seg(p, 1.8, 3.2, 1.8, 12.2, c, 1.5)
	Seg(p, 1.8, 12.2, 5, 11.5, c, 1.5)
	Seg(p, 5, 11.5, 8, 13.5, c, 1.5)
	Seg(p, 8, 4, 11, 2.5, c, 1.5)
	Seg(p, 11, 2.5, 14.2, 3.2, c, 1.5)
	Seg(p, 14.2, 3.2, 14.2, 12.2, c, 1.5)
	Seg(p, 14.2, 12.2, 11, 11.5, c, 1.5)
	Seg(p, 11, 11.5, 8, 13.5, c, 1.5)
end
function Draw.compass(p, c)
	Ring(p, 1.7, 1.7, 12.6, 12.6, c, 1.5)
	Seg(p, 10.8, 5.2, 9.2, 9.2, c, 1.3)
	Seg(p, 9.2, 9.2, 5.2, 10.8, c, 1.3)
	Seg(p, 5.2, 10.8, 6.8, 6.8, c, 1.3)
	Seg(p, 6.8, 6.8, 10.8, 5.2, c, 1.3)
	Fill(p, 7.1, 7.1, 1.8, 1.8, c, true)
end
function Draw.anchor(p, c)
	Ring(p, 6.4, 1.8, 3.2, 3.2, c, 1.5)
	Seg(p, 8, 5, 8, 14, c, 1.5)
	Seg(p, 5, 7.2, 11, 7.2, c, 1.5)
	Seg(p, 13.6, 9.5, 12.94, 11.04, c, 1.5)
	Seg(p, 12.94, 11.04, 11.86, 12.33, c, 1.5)
	Seg(p, 11.86, 12.33, 10.45, 13.26, c, 1.5)
	Seg(p, 10.45, 13.26, 8.84, 13.74, c, 1.5)
	Seg(p, 8.84, 13.74, 7.16, 13.74, c, 1.5)
	Seg(p, 7.16, 13.74, 5.55, 13.26, c, 1.5)
	Seg(p, 5.55, 13.26, 4.14, 12.33, c, 1.5)
	Seg(p, 4.14, 12.33, 3.06, 11.04, c, 1.5)
	Seg(p, 3.06, 11.04, 2.4, 9.5, c, 1.5)
	Seg(p, 2.4, 9.5, 2.2, 7.6, c, 1.3)
	Seg(p, 13.6, 9.5, 13.8, 7.6, c, 1.3)
end
function Draw.skull(p, c)
	Ring(p, 2.5, 1.5, 11, 9.5, c, 1.5)
	Seg(p, 5.2, 10.5, 5.2, 14, c, 1.5)
	Seg(p, 5.2, 14, 10.8, 14, c, 1.5)
	Seg(p, 10.8, 14, 10.8, 10.5, c, 1.5)
	Fill(p, 4.6, 5.7, 2.6, 2.6, c, true)
	Fill(p, 8.8, 5.7, 2.6, 2.6, c, true)
	Seg(p, 8, 11.5, 8, 14, c, 1.2)
end
function Draw.ghost(p, c)
	Seg(p, 3, 14, 3, 7.5, c, 1.5)
	Seg(p, 3, 7.5, 3.2, 6.09, c, 1.5)
	Seg(p, 3.2, 6.09, 3.79, 4.8, c, 1.5)
	Seg(p, 3.79, 4.8, 4.73, 3.72, c, 1.5)
	Seg(p, 4.73, 3.72, 5.92, 2.95, c, 1.5)
	Seg(p, 5.92, 2.95, 7.29, 2.55, c, 1.5)
	Seg(p, 7.29, 2.55, 8.71, 2.55, c, 1.5)
	Seg(p, 8.71, 2.55, 10.08, 2.95, c, 1.5)
	Seg(p, 10.08, 2.95, 11.27, 3.72, c, 1.5)
	Seg(p, 11.27, 3.72, 12.21, 4.8, c, 1.5)
	Seg(p, 12.21, 4.8, 12.8, 6.09, c, 1.5)
	Seg(p, 12.8, 6.09, 13, 7.5, c, 1.5)
	Seg(p, 13, 7.5, 13, 14, c, 1.5)
	Seg(p, 3, 14, 5.5, 12, c, 1.5)
	Seg(p, 5.5, 12, 8, 14, c, 1.5)
	Seg(p, 8, 14, 10.5, 12, c, 1.5)
	Seg(p, 10.5, 12, 13, 14, c, 1.5)
	Fill(p, 5.1, 6.3, 1.8, 1.8, c, true)
	Fill(p, 9.1, 6.3, 1.8, 1.8, c, true)
end
function Draw.axe(p, c)
	Seg(p, 3, 14, 10.5, 6, c, 1.5)
	Seg(p, 7.5, 3, 11.5, 2, c, 1.5)
	Seg(p, 11.5, 2, 14.2, 5.6, c, 1.5)
	Seg(p, 14.2, 5.6, 12.2, 9.5, c, 1.5)
	Seg(p, 12.2, 9.5, 10, 8, c, 1.5)
	Seg(p, 7.5, 3, 9.2, 5.2, c, 1.4)
end
function Draw.pickaxe(p, c)
	Seg(p, 2.8, 13.2, 12.6, 3.4, c, 1.7)
	Seg(p, 5.21, 2.02, 7.14, 1.46, c, 1.5)
	Seg(p, 7.14, 1.46, 9.15, 1.5, c, 1.5)
	Seg(p, 9.15, 1.5, 11.05, 2.15, c, 1.5)
	Seg(p, 11.05, 2.15, 12.67, 3.33, c, 1.5)
	Seg(p, 12.67, 3.33, 13.85, 4.95, c, 1.5)
	Seg(p, 13.85, 4.95, 14.5, 6.85, c, 1.5)
	Seg(p, 14.5, 6.85, 14.54, 8.86, c, 1.5)
	Seg(p, 14.54, 8.86, 13.98, 10.79, c, 1.5)
end
function Draw.hammer(p, c)
	Seg(p, 2.2, 4.8, 6.8, 1.8, c, 1.5)
	Seg(p, 6.8, 1.8, 10.6, 6.4, c, 1.5)
	Seg(p, 10.6, 6.4, 6, 9.6, c, 1.5)
	Seg(p, 6, 9.6, 2.2, 4.8, c, 1.5)
	Seg(p, 8.3, 8, 13, 14, c, 2)
end
function Draw.wrench(p, c)
	Seg(p, 13.68, 4.72, 13.8, 5.76, c, 1.5)
	Seg(p, 13.8, 5.76, 13.59, 6.78, c, 1.5)
	Seg(p, 13.59, 6.78, 13.08, 7.69, c, 1.5)
	Seg(p, 13.08, 7.69, 12.32, 8.4, c, 1.5)
	Seg(p, 12.32, 8.4, 11.38, 8.86, c, 1.5)
	Seg(p, 11.38, 8.86, 10.35, 9, c, 1.5)
	Seg(p, 10.35, 9, 9.32, 8.82, c, 1.5)
	Seg(p, 9.32, 8.82, 8.39, 8.34, c, 1.5)
	Seg(p, 8.39, 8.34, 7.66, 7.61, c, 1.5)
	Seg(p, 7.66, 7.61, 7.18, 6.68, c, 1.5)
	Seg(p, 7.18, 6.68, 7, 5.65, c, 1.5)
	Seg(p, 7, 5.65, 7.14, 4.62, c, 1.5)
	Seg(p, 7.14, 4.62, 7.6, 3.68, c, 1.5)
	Seg(p, 7.6, 3.68, 8.31, 2.92, c, 1.5)
	Seg(p, 8.31, 2.92, 9.22, 2.41, c, 1.5)
	Seg(p, 9.22, 2.41, 10.24, 2.2, c, 1.5)
	Seg(p, 10.24, 2.2, 11.28, 2.32, c, 1.5)
	Seg(p, 8.2, 7.8, 2.8, 13.2, c, 2.2)
end
function Draw.magnet(p, c)
	Seg(p, 2.5, 7.5, 2.72, 5.95, c, 1.5)
	Seg(p, 2.72, 5.95, 3.37, 4.53, c, 1.5)
	Seg(p, 3.37, 4.53, 4.4, 3.34, c, 1.5)
	Seg(p, 4.4, 3.34, 5.72, 2.5, c, 1.5)
	Seg(p, 5.72, 2.5, 7.22, 2.06, c, 1.5)
	Seg(p, 7.22, 2.06, 8.78, 2.06, c, 1.5)
	Seg(p, 8.78, 2.06, 10.28, 2.5, c, 1.5)
	Seg(p, 10.28, 2.5, 11.6, 3.34, c, 1.5)
	Seg(p, 11.6, 3.34, 12.63, 4.53, c, 1.5)
	Seg(p, 12.63, 4.53, 13.28, 5.95, c, 1.5)
	Seg(p, 13.28, 5.95, 13.5, 7.5, c, 1.5)
	Seg(p, 5.5, 7.5, 5.6, 6.8, c, 1.5)
	Seg(p, 5.6, 6.8, 5.9, 6.15, c, 1.5)
	Seg(p, 5.9, 6.15, 6.36, 5.61, c, 1.5)
	Seg(p, 6.36, 5.61, 6.96, 5.23, c, 1.5)
	Seg(p, 6.96, 5.23, 7.64, 5.03, c, 1.5)
	Seg(p, 7.64, 5.03, 8.36, 5.03, c, 1.5)
	Seg(p, 8.36, 5.03, 9.04, 5.23, c, 1.5)
	Seg(p, 9.04, 5.23, 9.64, 5.61, c, 1.5)
	Seg(p, 9.64, 5.61, 10.1, 6.15, c, 1.5)
	Seg(p, 10.1, 6.15, 10.4, 6.8, c, 1.5)
	Seg(p, 10.4, 6.8, 10.5, 7.5, c, 1.5)
	Seg(p, 2.5, 7.5, 2.5, 13.5, c, 1.5)
	Seg(p, 2.5, 13.5, 5.5, 13.5, c, 1.5)
	Seg(p, 5.5, 13.5, 5.5, 7.5, c, 1.5)
	Seg(p, 10.5, 7.5, 10.5, 13.5, c, 1.5)
	Seg(p, 10.5, 13.5, 13.5, 13.5, c, 1.5)
	Seg(p, 13.5, 13.5, 13.5, 7.5, c, 1.5)
end
function Draw.scissors(p, c)
	Ring(p, 2.3, 9.8, 4.4, 4.4, c, 1.5)
	Ring(p, 9.3, 9.8, 4.4, 4.4, c, 1.5)
	Seg(p, 5.9, 10.3, 12.2, 2, c, 1.5)
	Seg(p, 10.1, 10.3, 3.8, 2, c, 1.5)
end
function Draw.brush(p, c)
	Seg(p, 14, 2, 8, 8, c, 2)
	Seg(p, 7, 8, 9, 10, c, 1.4)
	Seg(p, 9, 10, 6.5, 13, c, 1.4)
	Seg(p, 6.5, 13, 2.5, 13.8, c, 1.4)
	Seg(p, 2.5, 13.8, 3.8, 10.2, c, 1.4)
	Seg(p, 3.8, 10.2, 7, 8, c, 1.4)
end
function Draw.palette(p, c)
	Ring(p, 1.5, 2, 13, 12, c, 1.5)
	Fill(p, 4, 5.8, 2, 2, c, true)
	Fill(p, 7.2, 3.8, 2, 2, c, true)
	Fill(p, 10.4, 6, 2, 2, c, true)
	Ring(p, 8.5, 9.8, 3, 3, c, 1.3)
end
function Draw.leaf(p, c)
	Seg(p, 3, 13, 3, 7.5, c, 1.5)
	Seg(p, 3, 7.5, 8, 2.5, c, 1.5)
	Seg(p, 8, 2.5, 13.5, 2.5, c, 1.5)
	Seg(p, 13.5, 2.5, 13.5, 8, c, 1.5)
	Seg(p, 13.5, 8, 8.5, 13, c, 1.5)
	Seg(p, 8.5, 13, 3, 13, c, 1.5)
	Seg(p, 3, 13, 10, 6, c, 1.3)
end
function Draw.tree(p, c)
	Seg(p, 8, 1.5, 12.5, 7.5, c, 1.5)
	Seg(p, 12.5, 7.5, 10, 7.5, c, 1.5)
	Seg(p, 10, 7.5, 13, 11.5, c, 1.5)
	Seg(p, 13, 11.5, 3, 11.5, c, 1.5)
	Seg(p, 3, 11.5, 6, 7.5, c, 1.5)
	Seg(p, 6, 7.5, 3.5, 7.5, c, 1.5)
	Seg(p, 3.5, 7.5, 8, 1.5, c, 1.5)
	Seg(p, 8, 11.5, 8, 14.5, c, 1.5)
end
function Draw.flower(p, c)
	Fill(p, 6.5, 6.5, 3, 3, c, true)
	Ring(p, 5.7, 1.7, 4.6, 4.6, c, 1.3)
	Ring(p, 5.7, 9.7, 4.6, 4.6, c, 1.3)
	Ring(p, 1.7, 5.7, 4.6, 4.6, c, 1.3)
	Ring(p, 9.7, 5.7, 4.6, 4.6, c, 1.3)
end
function Draw.fish(p, c)
	Ring(p, 1.8, 4.5, 9.5, 7, c, 1.5)
	Seg(p, 11, 8, 14.5, 5, c, 1.5)
	Seg(p, 14.5, 5, 14.5, 11, c, 1.5)
	Seg(p, 14.5, 11, 11, 8, c, 1.5)
	Fill(p, 4.2, 6.4, 1.6, 1.6, c, true)
end
function Draw.cake(p, c)
	Seg(p, 2.5, 8, 13.5, 8, c, 1.5)
	Seg(p, 13.5, 8, 13.5, 14, c, 1.5)
	Seg(p, 13.5, 14, 2.5, 14, c, 1.5)
	Seg(p, 2.5, 14, 2.5, 8, c, 1.5)
	Seg(p, 2.5, 11, 5, 10, c, 1.3)
	Seg(p, 5, 10, 8, 11, c, 1.3)
	Seg(p, 8, 11, 11, 10, c, 1.3)
	Seg(p, 11, 10, 13.5, 11, c, 1.3)
	Seg(p, 8, 4.8, 8, 8, c, 1.5)
	Fill(p, 7, 2.5, 2, 2, c, true)
end
function Draw.coffee(p, c)
	Seg(p, 2.5, 6, 10.5, 6, c, 1.5)
	Seg(p, 10.5, 6, 10.5, 13.5, c, 1.5)
	Seg(p, 10.5, 13.5, 2.5, 13.5, c, 1.5)
	Seg(p, 2.5, 13.5, 2.5, 6, c, 1.5)
	Seg(p, 10.5, 7.1, 11.18, 7.2, c, 1.5)
	Seg(p, 11.18, 7.2, 11.8, 7.48, c, 1.5)
	Seg(p, 11.8, 7.48, 12.31, 7.93, c, 1.5)
	Seg(p, 12.31, 7.93, 12.68, 8.5, c, 1.5)
	Seg(p, 12.68, 8.5, 12.88, 9.16, c, 1.5)
	Seg(p, 12.88, 9.16, 12.88, 9.84, c, 1.5)
	Seg(p, 12.88, 9.84, 12.68, 10.5, c, 1.5)
	Seg(p, 12.68, 10.5, 12.31, 11.07, c, 1.5)
	Seg(p, 12.31, 11.07, 11.8, 11.52, c, 1.5)
	Seg(p, 11.8, 11.52, 11.18, 11.8, c, 1.5)
	Seg(p, 11.18, 11.8, 10.5, 11.9, c, 1.5)
	Seg(p, 5, 2.2, 5, 4.5, c, 1.3)
	Seg(p, 8, 2.2, 8, 4.5, c, 1.3)
end
function Draw.pizza(p, c)
	Seg(p, 1.8, 3.5, 14.2, 3.5, c, 1.5)
	Seg(p, 14.2, 3.5, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 1.8, 3.5, c, 1.5)
	Fill(p, 5.1, 5.6, 1.8, 1.8, c, true)
	Fill(p, 9.1, 5.6, 1.8, 1.8, c, true)
	Fill(p, 7.1, 9.1, 1.8, 1.8, c, true)
end
function Draw.apple(p, c)
	Ring(p, 2.5, 4.5, 11, 10, c, 1.5)
	Seg(p, 8, 4.8, 8.6, 2, c, 1.3)
	Seg(p, 9, 3, 11.5, 2.2, c, 1.3)
end
function Draw.car(p, c)
	Seg(p, 1.5, 10.5, 1.5, 7.5, c, 1.5)
	Seg(p, 1.5, 7.5, 4, 7, c, 1.5)
	Seg(p, 4, 7, 5.5, 4, c, 1.5)
	Seg(p, 5.5, 4, 10.5, 4, c, 1.5)
	Seg(p, 10.5, 4, 12, 7, c, 1.5)
	Seg(p, 12, 7, 14.5, 7.5, c, 1.5)
	Seg(p, 14.5, 7.5, 14.5, 10.5, c, 1.5)
	Seg(p, 14.5, 10.5, 1.5, 10.5, c, 1.5)
	Ring(p, 3, 9.4, 3.6, 3.6, c, 1.5)
	Ring(p, 9.4, 9.4, 3.6, 3.6, c, 1.5)
end
function Draw.plane(p, c)
	Seg(p, 8, 1.5, 9.5, 6, c, 1.3)
	Seg(p, 9.5, 6, 14.5, 9, c, 1.3)
	Seg(p, 14.5, 9, 14.5, 10.3, c, 1.3)
	Seg(p, 14.5, 10.3, 9.5, 9, c, 1.3)
	Seg(p, 9.5, 9, 9, 12.5, c, 1.3)
	Seg(p, 9, 12.5, 11, 13.8, c, 1.3)
	Seg(p, 11, 13.8, 11, 14.8, c, 1.3)
	Seg(p, 11, 14.8, 8, 14, c, 1.3)
	Seg(p, 8, 14, 5, 14.8, c, 1.3)
	Seg(p, 5, 14.8, 5, 13.8, c, 1.3)
	Seg(p, 5, 13.8, 7, 12.5, c, 1.3)
	Seg(p, 7, 12.5, 6.5, 9, c, 1.3)
	Seg(p, 6.5, 9, 1.5, 10.3, c, 1.3)
	Seg(p, 1.5, 10.3, 1.5, 9, c, 1.3)
	Seg(p, 1.5, 9, 6.5, 6, c, 1.3)
	Seg(p, 6.5, 6, 8, 1.5, c, 1.3)
end
function Draw.ship(p, c)
	Seg(p, 2, 10, 14, 10, c, 1.5)
	Seg(p, 14, 10, 12, 13.5, c, 1.5)
	Seg(p, 12, 13.5, 4, 13.5, c, 1.5)
	Seg(p, 4, 13.5, 2, 10, c, 1.5)
	Seg(p, 8, 2, 8, 10, c, 1.5)
	Seg(p, 8, 2.8, 12.8, 8.5, c, 1.3)
	Seg(p, 12.8, 8.5, 8, 8.5, c, 1.3)
	Seg(p, 8, 8.5, 8, 2.8, c, 1.3)
end
function Draw.dice(p, c)
	Seg(p, 2.5, 2.5, 13.5, 2.5, c, 1.5)
	Seg(p, 13.5, 2.5, 13.5, 13.5, c, 1.5)
	Seg(p, 13.5, 13.5, 2.5, 13.5, c, 1.5)
	Seg(p, 2.5, 13.5, 2.5, 2.5, c, 1.5)
	Fill(p, 4.7, 4.7, 1.8, 1.8, c, true)
	Fill(p, 9.5, 4.7, 1.8, 1.8, c, true)
	Fill(p, 7.1, 7.1, 1.8, 1.8, c, true)
	Fill(p, 4.7, 9.5, 1.8, 1.8, c, true)
	Fill(p, 9.5, 9.5, 1.8, 1.8, c, true)
end
function Draw.gamepad(p, c)
	Seg(p, 3.5, 5, 12.5, 5, c, 1.5)
	Seg(p, 12.5, 5, 14.8, 11, c, 1.5)
	Seg(p, 14.8, 11, 13, 12.5, c, 1.5)
	Seg(p, 13, 12.5, 10.5, 10.5, c, 1.5)
	Seg(p, 10.5, 10.5, 5.5, 10.5, c, 1.5)
	Seg(p, 5.5, 10.5, 3, 12.5, c, 1.5)
	Seg(p, 3, 12.5, 1.2, 11, c, 1.5)
	Seg(p, 1.2, 11, 3.5, 5, c, 1.5)
	Seg(p, 5, 6.8, 5, 9.2, c, 1.3)
	Seg(p, 3.8, 8, 6.2, 8, c, 1.3)
	Fill(p, 9.7, 6.2, 1.6, 1.6, c, true)
	Fill(p, 11.4, 8, 1.6, 1.6, c, true)
end
function Draw.hash(p, c)
	Seg(p, 6, 2.5, 5, 13.5, c, 1.5)
	Seg(p, 11, 2.5, 10, 13.5, c, 1.5)
	Seg(p, 2.5, 6, 13.5, 6, c, 1.5)
	Seg(p, 2.5, 10, 13.5, 10, c, 1.5)
end
function Draw.percent(p, c)
	Seg(p, 12.5, 3, 3.5, 13, c, 1.5)
	Ring(p, 2.8, 2.8, 4, 4, c, 1.4)
	Ring(p, 9.2, 9.2, 4, 4, c, 1.4)
end
function Draw.dollar(p, c)
	Seg(p, 11, 5, 10, 3.8, c, 1.4)
	Seg(p, 10, 3.8, 6, 3.8, c, 1.4)
	Seg(p, 6, 3.8, 5, 5, c, 1.4)
	Seg(p, 5, 5, 5, 6.5, c, 1.4)
	Seg(p, 5, 6.5, 6.5, 7.8, c, 1.4)
	Seg(p, 6.5, 7.8, 9.5, 8.3, c, 1.4)
	Seg(p, 9.5, 8.3, 11, 9.6, c, 1.4)
	Seg(p, 11, 9.6, 11, 11, c, 1.4)
	Seg(p, 11, 11, 10, 12.2, c, 1.4)
	Seg(p, 10, 12.2, 6, 12.2, c, 1.4)
	Seg(p, 6, 12.2, 5, 11, c, 1.4)
	Seg(p, 8, 1.5, 8, 14.5, c, 1.3)
end
function Draw.ticket(p, c)
	Seg(p, 1.8, 4.5, 14.2, 4.5, c, 1.5)
	Seg(p, 14.2, 4.5, 14.2, 7, c, 1.5)
	Seg(p, 14.2, 7, 13, 8, c, 1.5)
	Seg(p, 13, 8, 14.2, 9, c, 1.5)
	Seg(p, 14.2, 9, 14.2, 11.5, c, 1.5)
	Seg(p, 14.2, 11.5, 1.8, 11.5, c, 1.5)
	Seg(p, 1.8, 11.5, 1.8, 9, c, 1.5)
	Seg(p, 1.8, 9, 3, 8, c, 1.5)
	Seg(p, 3, 8, 1.8, 7, c, 1.5)
	Seg(p, 1.8, 7, 1.8, 4.5, c, 1.5)
	Seg(p, 9.5, 5.6, 9.5, 10.4, c, 1.2)
end
function Draw.medal(p, c)
	Ring(p, 4, 5.5, 8, 8, c, 1.5)
	Seg(p, 5, 1.8, 6.8, 6, c, 1.5)
	Seg(p, 11, 1.8, 9.2, 6, c, 1.5)
	Fill(p, 7, 8.5, 2, 2, c, true)
end
function Draw.thumbsup(p, c)
	Seg(p, 2, 7, 5, 7, c, 1.5)
	Seg(p, 5, 7, 5, 14, c, 1.5)
	Seg(p, 5, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 2, 7, c, 1.5)
	Seg(p, 5, 7.5, 7.8, 2, c, 1.5)
	Seg(p, 7.8, 2, 9.5, 2.8, c, 1.5)
	Seg(p, 9.5, 2.8, 9, 6.5, c, 1.5)
	Seg(p, 9, 6.5, 13.8, 6.8, c, 1.5)
	Seg(p, 13.8, 6.8, 13, 13.5, c, 1.5)
	Seg(p, 13, 13.5, 5, 13.5, c, 1.5)
end
function Draw.smile(p, c)
	Ring(p, 1.7, 1.7, 12.6, 12.6, c, 1.5)
	Fill(p, 4.9, 5.6, 1.8, 1.8, c, true)
	Fill(p, 9.3, 5.6, 1.8, 1.8, c, true)
	Seg(p, 11.44, 9.61, 10.86, 10.51, c, 1.5)
	Seg(p, 10.86, 10.51, 10.04, 11.2, c, 1.5)
	Seg(p, 10.04, 11.2, 9.06, 11.65, c, 1.5)
	Seg(p, 9.06, 11.65, 8, 11.8, c, 1.5)
	Seg(p, 8, 11.8, 6.94, 11.65, c, 1.5)
	Seg(p, 6.94, 11.65, 5.96, 11.2, c, 1.5)
	Seg(p, 5.96, 11.2, 5.14, 10.51, c, 1.5)
	Seg(p, 5.14, 10.51, 4.56, 9.61, c, 1.5)
end
function Draw.navigation(p, c)
	Seg(p, 14, 2, 2, 7.5, c, 1.5)
	Seg(p, 2, 7.5, 7.5, 8.5, c, 1.5)
	Seg(p, 7.5, 8.5, 8.5, 14, c, 1.5)
	Seg(p, 8.5, 14, 14, 2, c, 1.5)
end
function Draw.cursor(p, c)
	Seg(p, 3, 2, 3, 13, c, 1.5)
	Seg(p, 3, 13, 6, 10, c, 1.5)
	Seg(p, 6, 10, 8.2, 14.5, c, 1.5)
	Seg(p, 8.2, 14.5, 10.2, 13.5, c, 1.5)
	Seg(p, 10.2, 13.5, 8, 9, c, 1.5)
	Seg(p, 8, 9, 12, 9, c, 1.5)
	Seg(p, 12, 9, 3, 2, c, 1.5)
end
function Draw.move(p, c)
	Seg(p, 8, 1.5, 8, 14.5, c, 1.5)
	Seg(p, 1.5, 8, 14.5, 8, c, 1.5)
	Seg(p, 6, 3.5, 8, 1.5, c, 1.5)
	Seg(p, 8, 1.5, 10, 3.5, c, 1.5)
	Seg(p, 6, 12.5, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 10, 12.5, c, 1.5)
	Seg(p, 3.5, 6, 1.5, 8, c, 1.5)
	Seg(p, 1.5, 8, 3.5, 10, c, 1.5)
	Seg(p, 12.5, 6, 14.5, 8, c, 1.5)
	Seg(p, 14.5, 8, 12.5, 10, c, 1.5)
end
function Draw.maximize(p, c)
	Seg(p, 2, 6, 2, 2, c, 1.5)
	Seg(p, 2, 2, 6, 2, c, 1.5)
	Seg(p, 10, 2, 14, 2, c, 1.5)
	Seg(p, 14, 2, 14, 6, c, 1.5)
	Seg(p, 14, 10, 14, 14, c, 1.5)
	Seg(p, 14, 14, 10, 14, c, 1.5)
	Seg(p, 6, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 2, 10, c, 1.5)
end
function Draw.shuffle(p, c)
	Seg(p, 1.8, 4.5, 5, 4.5, c, 1.5)
	Seg(p, 5, 4.5, 10, 11.5, c, 1.5)
	Seg(p, 10, 11.5, 13.5, 11.5, c, 1.5)
	Seg(p, 1.8, 11.5, 5, 11.5, c, 1.5)
	Seg(p, 5, 11.5, 7, 8.8, c, 1.5)
	Seg(p, 9, 7.2, 10, 4.5, c, 1.5)
	Seg(p, 10, 4.5, 13.5, 4.5, c, 1.5)
	Seg(p, 11.5, 2.5, 13.8, 4.5, c, 1.3)
	Seg(p, 13.8, 4.5, 11.5, 6.5, c, 1.3)
	Seg(p, 11.5, 9.5, 13.8, 11.5, c, 1.3)
	Seg(p, 13.8, 11.5, 11.5, 13.5, c, 1.3)
end
function Draw.filter(p, c)
	Seg(p, 1.8, 2.8, 14.2, 2.8, c, 1.5)
	Seg(p, 14.2, 2.8, 9.5, 8.5, c, 1.5)
	Seg(p, 9.5, 8.5, 9.5, 13.5, c, 1.5)
	Seg(p, 9.5, 13.5, 6.5, 12, c, 1.5)
	Seg(p, 6.5, 12, 6.5, 8.5, c, 1.5)
	Seg(p, 6.5, 8.5, 1.8, 2.8, c, 1.5)
end
function Draw.unlock(p, c)
	Seg(p, 3, 7, 13, 7, c, 1.5)
	Seg(p, 13, 7, 13, 14.2, c, 1.5)
	Seg(p, 13, 14.2, 3, 14.2, c, 1.5)
	Seg(p, 3, 14.2, 3, 7, c, 1.5)
	Seg(p, 5, 5.5, 5.12, 4.65, c, 1.5)
	Seg(p, 5.12, 4.65, 5.48, 3.88, c, 1.5)
	Seg(p, 5.48, 3.88, 6.04, 3.23, c, 1.5)
	Seg(p, 6.04, 3.23, 6.75, 2.77, c, 1.5)
	Seg(p, 6.75, 2.77, 7.57, 2.53, c, 1.5)
	Seg(p, 7.57, 2.53, 8.43, 2.53, c, 1.5)
	Seg(p, 8.43, 2.53, 9.25, 2.77, c, 1.5)
	Seg(p, 9.25, 2.77, 9.96, 3.23, c, 1.5)
	Seg(p, 9.96, 3.23, 10.52, 3.88, c, 1.5)
	Seg(p, 10.52, 3.88, 10.88, 4.65, c, 1.5)
	Seg(p, 10.88, 4.65, 11, 5.5, c, 1.5)
	Seg(p, 5, 5.5, 5, 7, c, 1.5)
end
function Draw.battery(p, c)
	Seg(p, 1.5, 4.5, 13, 4.5, c, 1.5)
	Seg(p, 13, 4.5, 13, 11.5, c, 1.5)
	Seg(p, 13, 11.5, 1.5, 11.5, c, 1.5)
	Seg(p, 1.5, 11.5, 1.5, 4.5, c, 1.5)
	Seg(p, 13, 7, 14.8, 7, c, 1.3)
	Seg(p, 14.8, 7, 14.8, 9, c, 1.3)
	Seg(p, 14.8, 9, 13, 9, c, 1.3)
	Fill(p, 3.4, 6.4, 5.2, 3.2, c)
end
function Draw.signal(p, c)
	Fill(p, 2.2, 10.5, 2.2, 3.7, c)
	Fill(p, 5.8, 7.5, 2.2, 6.7, c)
	Fill(p, 9.4, 4.5, 2.2, 9.7, c)
	Fill(p, 13, 1.8, 2.2, 12.4, c)
end
function Draw.flask(p, c)
	Seg(p, 6.8, 1.8, 6.8, 6.5, c, 1.5)
	Seg(p, 6.8, 6.5, 2.5, 13.2, c, 1.5)
	Seg(p, 2.5, 13.2, 3.3, 14.3, c, 1.5)
	Seg(p, 3.3, 14.3, 12.7, 14.3, c, 1.5)
	Seg(p, 12.7, 14.3, 13.5, 13.2, c, 1.5)
	Seg(p, 13.5, 13.2, 9.2, 6.5, c, 1.5)
	Seg(p, 9.2, 6.5, 9.2, 1.8, c, 1.5)
	Seg(p, 5.8, 1.8, 10.2, 1.8, c, 1.3)
	Seg(p, 4.7, 10.5, 11.3, 10.5, c, 1.2)
end
function Draw.atom(p, c)
	Ring(p, 1, 5.5, 14, 5, c, 1.3)
	RingR(p, 1, 5.5, 14, 5, 60, c, 1.3)
	RingR(p, 1, 5.5, 14, 5, 120, c, 1.3)
	Fill(p, 6.8, 6.8, 2.4, 2.4, c, true)
end
function Draw.bomb(p, c)
	Ring(p, 2, 4.3, 10, 10, c, 1.5)
	Seg(p, 10.5, 5.5, 12.5, 3.5, c, 1.5)
	Seg(p, 13, 1.5, 14.5, 3, c, 1.4)
	Fill(p, 13, 1.4, 1.6, 1.6, c, true)
end
function Draw.radar(p, c)
	Ring(p, 1.7, 1.7, 12.6, 12.6, c, 1.5)
	Ring(p, 4.8, 4.8, 6.4, 6.4, c, 1.3)
	Seg(p, 8, 8, 12.5, 3.5, c, 1.4)
	Fill(p, 7.1, 7.1, 1.8, 1.8, c, true)
end
function Draw.ruler(p, c)
	Seg(p, 2, 10, 10, 2, c, 1.5)
	Seg(p, 10, 2, 14, 6, c, 1.5)
	Seg(p, 14, 6, 6, 14, c, 1.5)
	Seg(p, 6, 14, 2, 10, c, 1.5)
	Seg(p, 4, 8, 5.4, 9.4, c, 1.2)
	Seg(p, 6, 6, 7.4, 7.4, c, 1.2)
	Seg(p, 8, 4, 9.4, 5.4, c, 1.2)
end
function Draw.mountain(p, c)
	Seg(p, 1.5, 13.5, 6, 5, c, 1.5)
	Seg(p, 6, 5, 8.5, 9, c, 1.5)
	Seg(p, 8.5, 9, 10.5, 6, c, 1.5)
	Seg(p, 10.5, 6, 14.5, 13.5, c, 1.5)
	Seg(p, 14.5, 13.5, 1.5, 13.5, c, 1.5)
end
function Draw.wave(p, c)
	Seg(p, 1.5, 4.8, 2.58, 6.36, c, 1.5)
	Seg(p, 2.58, 6.36, 3.67, 7, c, 1.5)
	Seg(p, 3.67, 7, 4.75, 6.36, c, 1.5)
	Seg(p, 4.75, 6.36, 5.83, 4.8, c, 1.5)
	Seg(p, 5.83, 4.8, 6.92, 3.24, c, 1.5)
	Seg(p, 6.92, 3.24, 8, 2.6, c, 1.5)
	Seg(p, 8, 2.6, 9.08, 3.24, c, 1.5)
	Seg(p, 9.08, 3.24, 10.17, 4.8, c, 1.5)
	Seg(p, 10.17, 4.8, 11.25, 6.36, c, 1.5)
	Seg(p, 11.25, 6.36, 12.33, 7, c, 1.5)
	Seg(p, 12.33, 7, 13.42, 6.36, c, 1.5)
	Seg(p, 13.42, 6.36, 14.5, 4.8, c, 1.5)
	Seg(p, 1.5, 10.2, 2.58, 11.76, c, 1.5)
	Seg(p, 2.58, 11.76, 3.67, 12.4, c, 1.5)
	Seg(p, 3.67, 12.4, 4.75, 11.76, c, 1.5)
	Seg(p, 4.75, 11.76, 5.83, 10.2, c, 1.5)
	Seg(p, 5.83, 10.2, 6.92, 8.64, c, 1.5)
	Seg(p, 6.92, 8.64, 8, 8, c, 1.5)
	Seg(p, 8, 8, 9.08, 8.64, c, 1.5)
	Seg(p, 9.08, 8.64, 10.17, 10.2, c, 1.5)
	Seg(p, 10.17, 10.2, 11.25, 11.76, c, 1.5)
	Seg(p, 11.25, 11.76, 12.33, 12.4, c, 1.5)
	Seg(p, 12.33, 12.4, 13.42, 11.76, c, 1.5)
	Seg(p, 13.42, 11.76, 14.5, 10.2, c, 1.5)
end
function Draw.snowflake(p, c)
	Seg(p, 8, 14.6, 8, 1.4, c, 1.4)
	Seg(p, 2.28, 11.3, 13.72, 4.7, c, 1.4)
	Seg(p, 2.28, 4.7, 13.72, 11.3, c, 1.4)
	Seg(p, 8, 12.4, 6.44, 13.3, c, 1.2)
	Seg(p, 8, 12.4, 9.56, 13.3, c, 1.2)
	Seg(p, 4.19, 10.2, 2.63, 9.3, c, 1.2)
	Seg(p, 4.19, 10.2, 4.19, 12, c, 1.2)
	Seg(p, 4.19, 5.8, 4.19, 4, c, 1.2)
	Seg(p, 4.19, 5.8, 2.63, 6.7, c, 1.2)
	Seg(p, 8, 3.6, 9.56, 2.7, c, 1.2)
	Seg(p, 8, 3.6, 6.44, 2.7, c, 1.2)
	Seg(p, 11.81, 5.8, 13.37, 6.7, c, 1.2)
	Seg(p, 11.81, 5.8, 11.81, 4, c, 1.2)
	Seg(p, 11.81, 10.2, 11.81, 12, c, 1.2)
	Seg(p, 11.81, 10.2, 13.37, 9.3, c, 1.2)
end
function Draw.circle(p, c)
	Ring(p, 2, 2, 12, 12, c, 1.5)
end
function Draw.square(p, c)
	Seg(p, 2.5, 2.5, 13.5, 2.5, c, 1.5)
	Seg(p, 13.5, 2.5, 13.5, 13.5, c, 1.5)
	Seg(p, 13.5, 13.5, 2.5, 13.5, c, 1.5)
	Seg(p, 2.5, 13.5, 2.5, 2.5, c, 1.5)
end
function Draw.triangle(p, c)
	Seg(p, 8, 2, 14.5, 13.5, c, 1.5)
	Seg(p, 14.5, 13.5, 1.5, 13.5, c, 1.5)
	Seg(p, 1.5, 13.5, 8, 2, c, 1.5)
end
function Draw.hexagon(p, c)
	Seg(p, 8, 1.5, 13.6, 4.8, c, 1.5)
	Seg(p, 13.6, 4.8, 13.6, 11.2, c, 1.5)
	Seg(p, 13.6, 11.2, 8, 14.5, c, 1.5)
	Seg(p, 8, 14.5, 2.4, 11.2, c, 1.5)
	Seg(p, 2.4, 11.2, 2.4, 4.8, c, 1.5)
	Seg(p, 2.4, 4.8, 8, 1.5, c, 1.5)
end
function Draw.bulb(p, c)
	Ring(p, 3.5, 1.5, 9, 9, c, 1.5)
	Seg(p, 6, 10.2, 6, 12.3, c, 1.5)
	Seg(p, 6, 12.3, 10, 12.3, c, 1.5)
	Seg(p, 10, 12.3, 10, 10.2, c, 1.5)
	Seg(p, 6.6, 14.2, 9.4, 14.2, c, 1.3)
end
function Draw.megaphone(p, c)
	Seg(p, 2, 6, 5.5, 6, c, 1.5)
	Seg(p, 5.5, 6, 12, 2.5, c, 1.5)
	Seg(p, 12, 2.5, 12, 12.5, c, 1.5)
	Seg(p, 12, 12.5, 5.5, 10, c, 1.5)
	Seg(p, 5.5, 10, 2, 10, c, 1.5)
	Seg(p, 2, 10, 2, 6, c, 1.5)
	Seg(p, 4.2, 10, 5, 13.8, c, 1.4)
	Seg(p, 5, 13.8, 7, 13.8, c, 1.4)
	Seg(p, 7, 13.8, 6.4, 10.3, c, 1.4)
	Seg(p, 14.3, 5.5, 14.3, 9.5, c, 1.4)
end
function Draw.hourglass(p, c)
	Seg(p, 3.5, 2, 12.5, 2, c, 1.5)
	Seg(p, 12.5, 2, 12.5, 4, c, 1.5)
	Seg(p, 12.5, 4, 8, 8, c, 1.5)
	Seg(p, 8, 8, 12.5, 12, c, 1.5)
	Seg(p, 12.5, 12, 12.5, 14, c, 1.5)
	Seg(p, 12.5, 14, 3.5, 14, c, 1.5)
	Seg(p, 3.5, 14, 3.5, 12, c, 1.5)
	Seg(p, 3.5, 12, 8, 8, c, 1.5)
	Seg(p, 8, 8, 3.5, 4, c, 1.5)
	Seg(p, 3.5, 4, 3.5, 2, c, 1.5)
end
function Draw.calculator(p, c)
	Seg(p, 3, 1.8, 13, 1.8, c, 1.5)
	Seg(p, 13, 1.8, 13, 14.2, c, 1.5)
	Seg(p, 13, 14.2, 3, 14.2, c, 1.5)
	Seg(p, 3, 14.2, 3, 1.8, c, 1.5)
	Seg(p, 5, 3.6, 11, 3.6, c, 1.3)
	Seg(p, 11, 3.6, 11, 6.2, c, 1.3)
	Seg(p, 11, 6.2, 5, 6.2, c, 1.3)
	Seg(p, 5, 6.2, 5, 3.6, c, 1.3)
	Fill(p, 5.2, 8.5, 1.4, 1.4, c, true)
	Fill(p, 7.3, 8.5, 1.4, 1.4, c, true)
	Fill(p, 9.4, 8.5, 1.4, 1.4, c, true)
	Fill(p, 5.2, 10.9, 1.4, 1.4, c, true)
	Fill(p, 7.3, 10.9, 1.4, 1.4, c, true)
	Fill(p, 9.4, 10.9, 1.4, 1.4, c, true)
end
function Draw.creditcard(p, c)
	Seg(p, 1.5, 3.5, 14.5, 3.5, c, 1.5)
	Seg(p, 14.5, 3.5, 14.5, 12.5, c, 1.5)
	Seg(p, 14.5, 12.5, 1.5, 12.5, c, 1.5)
	Seg(p, 1.5, 12.5, 1.5, 3.5, c, 1.5)
	Seg(p, 1.5, 6.8, 14.5, 6.8, c, 1.5)
	Seg(p, 3.5, 10, 7, 10, c, 1.5)
end
function Draw.receipt(p, c)
	Seg(p, 3.5, 1.8, 12.5, 1.8, c, 1.5)
	Seg(p, 12.5, 1.8, 12.5, 14.2, c, 1.5)
	Seg(p, 12.5, 14.2, 10.3, 12.8, c, 1.5)
	Seg(p, 10.3, 12.8, 8, 14.2, c, 1.5)
	Seg(p, 8, 14.2, 5.7, 12.8, c, 1.5)
	Seg(p, 5.7, 12.8, 3.5, 14.2, c, 1.5)
	Seg(p, 3.5, 14.2, 3.5, 1.8, c, 1.5)
	Seg(p, 5.8, 5, 10.2, 5, c, 1.3)
	Seg(p, 5.8, 8, 10.2, 8, c, 1.3)
end
function Draw.shirt(p, c)
	Seg(p, 5.5, 2, 6.8, 3.5, c, 1.5)
	Seg(p, 6.8, 3.5, 9.2, 3.5, c, 1.5)
	Seg(p, 9.2, 3.5, 10.5, 2, c, 1.5)
	Seg(p, 10.5, 2, 14.5, 4.8, c, 1.5)
	Seg(p, 14.5, 4.8, 12.5, 7.5, c, 1.5)
	Seg(p, 12.5, 7.5, 11, 6.5, c, 1.5)
	Seg(p, 11, 6.5, 11, 14, c, 1.5)
	Seg(p, 11, 14, 5, 14, c, 1.5)
	Seg(p, 5, 14, 5, 6.5, c, 1.5)
	Seg(p, 5, 6.5, 3.5, 7.5, c, 1.5)
	Seg(p, 3.5, 7.5, 1.5, 4.8, c, 1.5)
	Seg(p, 1.5, 4.8, 5.5, 2, c, 1.5)
end
function Draw.glasses(p, c)
	Ring(p, 1.5, 6, 6, 6, c, 1.5)
	Ring(p, 8.5, 6, 6, 6, c, 1.5)
	Seg(p, 7.5, 8.4, 8.5, 8.4, c, 1.5)
	Seg(p, 1.5, 9, 2.2, 5, c, 1.3)
	Seg(p, 14.5, 9, 13.8, 5, c, 1.3)
end
function Draw.umbrella(p, c)
	Seg(p, 1.5, 8, 1.76, 6.17, c, 1.5)
	Seg(p, 1.76, 6.17, 2.53, 4.49, c, 1.5)
	Seg(p, 2.53, 4.49, 3.74, 3.09, c, 1.5)
	Seg(p, 3.74, 3.09, 5.3, 2.09, c, 1.5)
	Seg(p, 5.3, 2.09, 7.07, 1.57, c, 1.5)
	Seg(p, 7.07, 1.57, 8.93, 1.57, c, 1.5)
	Seg(p, 8.93, 1.57, 10.7, 2.09, c, 1.5)
	Seg(p, 10.7, 2.09, 12.26, 3.09, c, 1.5)
	Seg(p, 12.26, 3.09, 13.47, 4.49, c, 1.5)
	Seg(p, 13.47, 4.49, 14.24, 6.17, c, 1.5)
	Seg(p, 14.24, 6.17, 14.5, 8, c, 1.5)
	Seg(p, 1.5, 8, 14.5, 8, c, 1.5)
	Seg(p, 8, 8, 8, 13, c, 1.5)
	Seg(p, 8, 13, 7.93, 13.51, c, 1.5)
	Seg(p, 7.93, 13.51, 7.71, 13.97, c, 1.5)
	Seg(p, 7.71, 13.97, 7.38, 14.36, c, 1.5)
	Seg(p, 7.38, 14.36, 6.95, 14.64, c, 1.5)
	Seg(p, 6.95, 14.64, 6.46, 14.78, c, 1.5)
	Seg(p, 6.46, 14.78, 5.94, 14.78, c, 1.5)
	Seg(p, 5.94, 14.78, 5.45, 14.64, c, 1.5)
	Seg(p, 5.45, 14.64, 5.02, 14.36, c, 1.5)
	Seg(p, 5.02, 14.36, 4.69, 13.97, c, 1.5)
	Seg(p, 4.69, 13.97, 4.47, 13.51, c, 1.5)
	Seg(p, 4.47, 13.51, 4.4, 13, c, 1.5)
end
function Draw.spider(p, c)
	Ring(p, 5.4, 6.4, 5.2, 5.2, c, 1.5)
	Fill(p, 6.4, 4, 3.2, 3.2, c, true)
	Seg(p, 5.6, 7, 3, 3.6, c, 1.3)
	Seg(p, 3, 3.6, 1.6, 4, c, 1.3)
	Seg(p, 10.4, 7, 13, 3.6, c, 1.3)
	Seg(p, 13, 3.6, 14.4, 4, c, 1.3)
	Seg(p, 5.4, 8.3, 2, 7.4, c, 1.3)
	Seg(p, 2, 7.4, 1.2, 8.8, c, 1.3)
	Seg(p, 10.6, 8.3, 14, 7.4, c, 1.3)
	Seg(p, 14, 7.4, 14.8, 8.8, c, 1.3)
	Seg(p, 5.4, 9.7, 2, 10.8, c, 1.3)
	Seg(p, 2, 10.8, 1.6, 13.4, c, 1.3)
	Seg(p, 10.6, 9.7, 14, 10.8, c, 1.3)
	Seg(p, 14, 10.8, 14.4, 13.4, c, 1.3)
	Seg(p, 6.2, 11, 4.2, 13.4, c, 1.3)
	Seg(p, 4.2, 13.4, 3.8, 15, c, 1.3)
	Seg(p, 9.8, 11, 11.8, 13.4, c, 1.3)
	Seg(p, 11.8, 13.4, 12.2, 15, c, 1.3)
end
function Draw.dumbbell(p, c)
	Seg(p, 4.5, 8, 11.5, 8, c, 1.8)
	Fill(p, 3, 4, 2, 8, c)
	Fill(p, 11, 4, 2, 8, c)
	Fill(p, 1.3, 6, 1.5, 4, c)
	Fill(p, 13.2, 6, 1.5, 4, c)
end
function Draw.castle(p, c)
	Seg(p, 2, 14, 2, 3.5, c, 1.5)
	Seg(p, 2, 3.5, 4.5, 3.5, c, 1.5)
	Seg(p, 4.5, 3.5, 4.5, 5.5, c, 1.5)
	Seg(p, 4.5, 5.5, 6.7, 5.5, c, 1.5)
	Seg(p, 6.7, 5.5, 6.7, 3.5, c, 1.5)
	Seg(p, 6.7, 3.5, 9.3, 3.5, c, 1.5)
	Seg(p, 9.3, 3.5, 9.3, 5.5, c, 1.5)
	Seg(p, 9.3, 5.5, 11.5, 5.5, c, 1.5)
	Seg(p, 11.5, 5.5, 11.5, 3.5, c, 1.5)
	Seg(p, 11.5, 3.5, 14, 3.5, c, 1.5)
	Seg(p, 14, 3.5, 14, 14, c, 1.5)
	Seg(p, 2, 14, 14, 14, c, 1.5)
	Seg(p, 6.5, 14, 6.5, 10.5, c, 1.3)
	Seg(p, 6.5, 10.5, 9.5, 10.5, c, 1.3)
	Seg(p, 9.5, 10.5, 9.5, 14, c, 1.3)
end
function Draw.tent(p, c)
	Seg(p, 1.5, 14, 8, 2.5, c, 1.5)
	Seg(p, 8, 2.5, 14.5, 14, c, 1.5)
	Seg(p, 8, 2.5, 8, 14, c, 1.3)
	Seg(p, 1.5, 14, 14.5, 14, c, 1.3)
end
function Draw.checkcircle(p, c)
	Ring(p, 1.7, 1.7, 12.6, 12.6, c, 1.5)
	Seg(p, 5, 8.3, 7.2, 10.5, c, 1.7)
	Seg(p, 7.2, 10.5, 11, 5.8, c, 1.7)
end
function Draw.xcircle(p, c)
	Ring(p, 1.7, 1.7, 12.6, 12.6, c, 1.5)
	Seg(p, 5.8, 5.8, 10.2, 10.2, c, 1.6)
	Seg(p, 10.2, 5.8, 5.8, 10.2, c, 1.6)
end
function Draw.alert(p, c)
	Seg(p, 8, 2, 14.5, 13.5, c, 1.5)
	Seg(p, 14.5, 13.5, 1.5, 13.5, c, 1.5)
	Seg(p, 1.5, 13.5, 8, 2, c, 1.5)
	Seg(p, 8, 6, 8, 9.6, c, 1.6)
	Fill(p, 7.2, 10.7, 1.6, 1.6, c, true)
end
function Draw.share(p, c)
	Fill(p, 2.2, 6.2, 3.6, 3.6, c, true)
	Fill(p, 10.2, 2.2, 3.6, 3.6, c, true)
	Fill(p, 10.2, 10.2, 3.6, 3.6, c, true)
	Seg(p, 5.6, 7.2, 10.4, 4.8, c, 1.3)
	Seg(p, 5.6, 8.8, 10.4, 11.2, c, 1.3)
end
function Draw.save(p, c)
	Seg(p, 2, 2, 14, 2, c, 1.5)
	Seg(p, 14, 2, 14, 14, c, 1.5)
	Seg(p, 14, 14, 2, 14, c, 1.5)
	Seg(p, 2, 14, 2, 2, c, 1.5)
	Seg(p, 5, 2, 5, 6, c, 1.3)
	Seg(p, 5, 6, 11, 6, c, 1.3)
	Seg(p, 11, 6, 11, 2, c, 1.3)
	Seg(p, 5, 9.5, 11, 9.5, c, 1.3)
	Seg(p, 11, 9.5, 11, 14, c, 1.3)
	Seg(p, 11, 14, 5, 14, c, 1.3)
	Seg(p, 5, 14, 5, 9.5, c, 1.3)
end
function Draw.cpu(p, c)
	Seg(p, 4, 4, 12, 4, c, 1.5)
	Seg(p, 12, 4, 12, 12, c, 1.5)
	Seg(p, 12, 12, 4, 12, c, 1.5)
	Seg(p, 4, 12, 4, 4, c, 1.5)
	Seg(p, 6.5, 6.5, 9.5, 6.5, c, 1.2)
	Seg(p, 9.5, 6.5, 9.5, 9.5, c, 1.2)
	Seg(p, 9.5, 9.5, 6.5, 9.5, c, 1.2)
	Seg(p, 6.5, 9.5, 6.5, 6.5, c, 1.2)
	Seg(p, 6.5, 1.8, 6.5, 4, c, 1.3)
	Seg(p, 9.5, 1.8, 9.5, 4, c, 1.3)
	Seg(p, 6.5, 12, 6.5, 14.2, c, 1.3)
	Seg(p, 9.5, 12, 9.5, 14.2, c, 1.3)
	Seg(p, 1.8, 6.5, 4, 6.5, c, 1.3)
	Seg(p, 1.8, 9.5, 4, 9.5, c, 1.3)
	Seg(p, 12, 6.5, 14.2, 6.5, c, 1.3)
	Seg(p, 12, 9.5, 14.2, 9.5, c, 1.3)
end
function Draw.terminal(p, c)
	Seg(p, 1.5, 2.5, 14.5, 2.5, c, 1.5)
	Seg(p, 14.5, 2.5, 14.5, 13.5, c, 1.5)
	Seg(p, 14.5, 13.5, 1.5, 13.5, c, 1.5)
	Seg(p, 1.5, 13.5, 1.5, 2.5, c, 1.5)
	Seg(p, 4.5, 6, 7, 8.2, c, 1.4)
	Seg(p, 7, 8.2, 4.5, 10.4, c, 1.4)
	Seg(p, 8.5, 10.8, 11.5, 10.8, c, 1.4)
end
function Draw.wand(p, c)
	Seg(p, 3, 13.2, 10, 6.2, c, 2)
	Seg(p, 12.2, 1.8, 12.2, 6.2, c, 1.3)
	Seg(p, 10, 4, 14.4, 4, c, 1.3)
	Fill(p, 3.5, 3.5, 1.6, 1.6, c, true)
end
function Draw.timer(p, c)
	Ring(p, 2.7, 3.7, 10.6, 10.6, c, 1.5)
	Seg(p, 8, 9, 10.5, 6.5, c, 1.5)
	Seg(p, 6.3, 1.8, 9.7, 1.8, c, 1.5)
	Seg(p, 8, 1.8, 8, 3.7, c, 1.5)
end
function Draw.gauge(p, c)
	Seg(p, 2, 10.5, 2.24, 8.81, c, 1.5)
	Seg(p, 2.24, 8.81, 2.95, 7.26, c, 1.5)
	Seg(p, 2.95, 7.26, 4.07, 5.97, c, 1.5)
	Seg(p, 4.07, 5.97, 5.51, 5.04, c, 1.5)
	Seg(p, 5.51, 5.04, 7.15, 4.56, c, 1.5)
	Seg(p, 7.15, 4.56, 8.85, 4.56, c, 1.5)
	Seg(p, 8.85, 4.56, 10.49, 5.04, c, 1.5)
	Seg(p, 10.49, 5.04, 11.93, 5.97, c, 1.5)
	Seg(p, 11.93, 5.97, 13.05, 7.26, c, 1.5)
	Seg(p, 13.05, 7.26, 13.76, 8.81, c, 1.5)
	Seg(p, 13.76, 8.81, 14, 10.5, c, 1.5)
	Seg(p, 2, 10.5, 14, 10.5, c, 1.5)
	Seg(p, 8, 10.5, 11.2, 6.5, c, 1.6)
	Fill(p, 7, 9.5, 2, 2, c, true)
end
function Draw.mouse(p, c)
	Ring(p, 4, 1.8, 8, 12.4, c, 1.5)
	Seg(p, 8, 1.8, 8, 6.2, c, 1.3)
end
function Draw.keyboard(p, c)
	Seg(p, 1.5, 4, 14.5, 4, c, 1.5)
	Seg(p, 14.5, 4, 14.5, 12, c, 1.5)
	Seg(p, 14.5, 12, 1.5, 12, c, 1.5)
	Seg(p, 1.5, 12, 1.5, 4, c, 1.5)
	Fill(p, 3.6, 6.2, 1.2, 1.2, c, true)
	Fill(p, 5.8, 6.2, 1.2, 1.2, c, true)
	Fill(p, 8, 6.2, 1.2, 1.2, c, true)
	Fill(p, 10.2, 6.2, 1.2, 1.2, c, true)
	Fill(p, 12.4, 6.2, 1.2, 1.2, c, true)
	Fill(p, 3.6, 8.6, 1.2, 1.2, c, true)
	Fill(p, 5.8, 8.6, 1.2, 1.2, c, true)
	Fill(p, 8, 8.6, 1.2, 1.2, c, true)
	Fill(p, 10.2, 8.6, 1.2, 1.2, c, true)
	Fill(p, 12.4, 8.6, 1.2, 1.2, c, true)
	Seg(p, 5, 10.8, 11, 10.8, c, 1.2)
end
function Draw.bank(p, c)
	Seg(p, 1.8, 6, 8, 2, c, 1.5)
	Seg(p, 8, 2, 14.2, 6, c, 1.5)
	Seg(p, 14.2, 6, 1.8, 6, c, 1.5)
	Seg(p, 1.8, 14, 14.2, 14, c, 1.5)
	Seg(p, 4, 7.8, 4, 12.2, c, 1.4)
	Seg(p, 6.7, 7.8, 6.7, 12.2, c, 1.4)
	Seg(p, 9.3, 7.8, 9.3, 12.2, c, 1.4)
	Seg(p, 12, 7.8, 12, 12.2, c, 1.4)
end

-- pemilih icon otomatis: nama icon -> alias -> kata kunci (nama icon / nama tab) -> fallback ---
local IconSkip = { chevron = true, down = true, up = true, updown = true, right = true, x = true, minus = true, check = true, menu = true }
local IconNames = {}
for k, v in pairs(Draw) do if type(v) == "function" and not IconSkip[k] then IconNames[k] = true end end
local IconAlias = {
	["trending-up"] = "trend", trending = "trend", ["message-circle"] = "message", messages = "message", chat = "message", ["messages-square"] = "message",
	cog = "gear", settings = "gear", ["settings-2"] = "gear", ["list-ordered"] = "list", ["list-checks"] = "list", ["user-round"] = "user", ["circle-user"] = "user",
	home = "house", ["map-pin"] = "pin", zap = "bolt", lightning = "bolt", cpu = "bot", robot = "bot", ["bar-chart"] = "chart", ["bar-chart-2"] = "chart",
	["chart-bar"] = "chart", ["line-chart"] = "chart", ["chart-line"] = "chart", swords = "sword", crosshair = "target", ["shopping-cart"] = "cart",
	["shopping-bag"] = "bag", package = "bag", backpack = "bag", sparkles = "sparkle", gem = "diamond", droplet = "drop", droplets = "drop",
	["alert-circle"] = "info", ["circle-help"] = "info", ["help-circle"] = "info", ["layout-grid"] = "grid", ["grid-2x2"] = "grid", ["sliders-horizontal"] = "sliders",
	["file-text"] = "file", terminal = "code", ["code-2"] = "code", ["link-2"] = "link", fire = "flame", ["rotate-cw"] = "refresh", ["refresh-cw"] = "refresh",
	["trash-2"] = "trash", edit = "pencil", pen = "pencil", ["hand-grab"] = "hand", grab = "hand", ["hand-coins"] = "coins", ["badge-dollar-sign"] = "coins",
	["dollar-sign"] = "coins", banknote = "coins", ["circle-dollar-sign"] = "coins", ["scan-search"] = "search", ["user-plus"] = "users", ["users-round"] = "users",
	mouse = "pin", ["eye-off"] = "eye", ["shield-check"] = "shield", ["lock-keyhole"] = "lock", ["key-round"] = "key", ["gamepad-2"] = "grid", gamepad = "grid",
	puzzle = "grid", blocks = "grid", boxes = "grid", ["more-horizontal"] = "grid", ["layout-dashboard"] = "grid", lightbulb = "sparkle", wand = "sparkle",
	["wand-2"] = "sparkle", flask = "sparkle", crown = "crown", award = "trophy", medal = "trophy", ["gift"] = "gift", ["package-open"] = "gift",
}
for _, e in ipairs({
	{ "arrowup", { "arrow-up", "move-up", "arrow-big-up", "arrow-up-circle" } },
	{ "arrowdown", { "arrow-down", "move-down", "arrow-big-down", "arrow-down-circle" } },
	{ "arrowleft", { "arrow-left", "move-left", "arrow-big-left" } },
	{ "arrowright", { "arrow-right", "move-right", "arrow-big-right" } },
	{ "plus", { "plus-circle", "circle-plus", "square-plus", "badge-plus" } },
	{ "power", { "power-off" } },
	{ "volume", { "volume-1", "volume-2", "volume-x" } },
	{ "mic", { "mic-2", "mic-off", "mic-vocal" } },
	{ "headphones", { "headset", "audio-lines" } },
	{ "image", { "images", "image-plus", "gallery-horizontal", "picture" } },
	{ "video", { "film", "clapperboard", "youtube", "tv-minimal-play" } },
	{ "monitor", { "tv", "display", "laptop", "screen", "monitor-smartphone", "monitor-play", "computer", "laptop-minimal" } },
	{ "phone", { "smartphone", "tablet", "smartphone-nfc", "tablet-smartphone" } },
	{ "cloud", { "cloud-download", "cloud-upload", "cloud-sun", "cloud-cog" } },
	{ "database", { "hard-drive", "database-zap", "hard-drive-download" } },
	{ "server", { "server-cog", "server-crash", "hard-drive-upload" } },
	{ "layers", { "layers-2", "layers-3", "stack", "blocks-stack" } },
	{ "box", { "package-2", "cuboid", "cube", "container", "archive", "chest", "package-check", "package-search" } },
	{ "calendar", { "calendar-days", "calendar-check", "calendar-clock", "calendar-range" } },
	{ "bookmark", { "bookmark-plus", "bookmark-check" } },
	{ "book", { "book-open", "book-marked", "library-big", "notebook", "scroll", "scroll-text", "book-text" } },
	{ "compass", { "compass", "telescope" } },
	{ "anchor", { "ship-wheel" } },
	{ "skull", { "skull", "biohazard", "radiation" } },
	{ "ghost", { "ghost" } },
	{ "axe", { "axe" } },
	{ "pickaxe", { "pickaxe", "shovel" } },
	{ "hammer", { "gavel", "hammer" } },
	{ "wrench", { "tool", "toolbox", "wrench", "screwdriver" } },
	{ "magnet", { "magnet" } },
	{ "scissors", { "scissors", "cut" } },
	{ "brush", { "paintbrush", "paintbrush-vertical", "paint-bucket", "paint-roller", "pen-tool", "brush" } },
	{ "palette", { "palette", "swatch-book" } },
	{ "leaf", { "sprout", "clover", "trees", "leaf", "vegan" } },
	{ "tree", { "tree-pine", "tree-deciduous", "tree-palm" } },
	{ "flower", { "flower-2", "flower" } },
	{ "fish", { "fish-symbol", "fish" } },
	{ "cake", { "cake-slice", "cookie", "candy", "ice-cream-cone", "cake", "popcorn" } },
	{ "coffee", { "cup-soda", "wine", "beer", "milk", "coffee" } },
	{ "pizza", { "utensils", "utensils-crossed", "sandwich", "drumstick", "beef", "carrot", "pizza", "soup" } },
	{ "apple", { "cherry", "citrus", "banana", "grape", "apple" } },
	{ "car", { "truck", "bus", "bike", "car", "tractor" } },
	{ "plane", { "plane-takeoff", "plane-landing", "plane" } },
	{ "ship", { "sailboat", "ship" } },
	{ "dice", { "dice-1", "dice-2", "dice-3", "dice-4", "dice-5", "dice-6", "dices" } },
	{ "gamepad", { "gamepad-2", "gamepad", "joystick" } },
	{ "hash", { "hash" } },
	{ "percent", { "percent", "badge-percent" } },
	{ "ticket", { "ticket-check", "ticket-percent", "ticket-plus", "ticket" } },
	{ "medal", { "medal", "badge", "badge-check" } },
	{ "thumbsup", { "thumbs-up", "thumbs-down" } },
	{ "smile", { "laugh", "meh", "frown", "smile-plus", "angry", "annoyed", "smile" } },
	{ "navigation", { "navigation-2", "locate", "locate-fixed", "send", "compass-navigation" } },
	{ "cursor", { "mouse-pointer", "mouse-pointer-2", "mouse-pointer-click", "pointer" } },
	{ "move", { "move-3d", "move-diagonal", "move" } },
	{ "maximize", { "maximize-2", "fullscreen", "expand", "scaling", "zoom-in", "zoom-out" } },
	{ "shuffle", { "repeat", "repeat-2", "arrow-left-right", "arrow-right-left", "arrow-up-down", "shuffle" } },
	{ "filter", { "funnel", "list-filter", "filter" } },
	{ "unlock", { "lock-open", "unlock-keyhole", "unlock" } },
	{ "battery", { "battery-full", "battery-charging", "battery-low", "battery-medium" } },
	{ "signal", { "signal-high", "signal-medium", "signal-low" } },
	{ "flask", { "flask-conical", "flask-round", "test-tube", "test-tubes", "beaker", "microscope" } },
	{ "atom", { "orbit", "dna", "atom" } },
	{ "bomb", { "bomb" } },
	{ "radar", { "radar", "scan-line" } },
	{ "ruler", { "ruler-dimension-line", "tape-measure", "ruler" } },
	{ "mountain", { "mountain-snow", "mountain" } },
	{ "wave", { "waves", "wave-sine" } },
	{ "snowflake", { "cloud-snow", "snowflake" } },
	{ "circle", { "dot", "disc", "circle" } },
	{ "square", { "square" } },
	{ "triangle", { "triangle" } },
	{ "hexagon", { "octagon", "pentagon", "hexagon" } },
	{ "bulb", { "lightbulb", "lamp", "lamp-desk", "lightbulb-off" } },
	{ "megaphone", { "speaker", "radio", "megaphone" } },
	{ "hourglass", { "loader", "loader-circle", "hourglass" } },
	{ "calculator", { "calculator" } },
	{ "creditcard", { "credit-card" } },
	{ "receipt", { "receipt-text", "receipt" } },
	{ "shirt", { "shirt" } },
	{ "glasses", { "glasses" } },
	{ "umbrella", { "umbrella" } },
	{ "spider", { "spider" } },
	{ "dumbbell", { "biceps-flexed", "muscle", "dumbbell" } },
	{ "castle", { "fortress", "castle" } },
	{ "bank", { "landmark", "building", "building-2", "warehouse", "bank" } },
	{ "tent", { "tent-tree", "campfire", "tent" } },
	{ "checkcircle", { "circle-check", "check-circle", "circle-check-big", "badge-check-circle" } },
	{ "xcircle", { "circle-x", "x-circle", "circle-slash" } },
	{ "alert", { "triangle-alert", "alert-triangle", "octagon-alert", "siren" } },
	{ "share", { "share-2", "forward", "share" } },
	{ "save", { "floppy-disk", "save" } },
	{ "cpu", { "microchip", "memory-stick", "cpu" } },
	{ "terminal", { "terminal-square", "square-terminal", "terminal" } },
	{ "wand", { "wand", "wand-2", "wand-sparkles" } },
	{ "timer", { "timer-reset", "stopwatch", "alarm-clock", "timer" } },
	{ "gauge", { "gauge-circle", "gauge" } },
	{ "keyboard", { "keyboard", "keyboard-music" } },
	{ "mouse", { "mouse" } },
	{ "pulse", { "heart-pulse", "activity" } },
	{ "map", { "map", "map-pinned" } },
	{ "inbox", { "inbox" } },
	{ "upload", { "upload" } },
	{ "drop", { "droplet", "droplets", "drop" } },
}) do
	for _, a in ipairs(e[2]) do IconAlias[a] = e[1] end
end
local IconRules = {
	{ "hand", { "steal", "grab", "snatch", "rob", "take", "pickpocket" } },
	{ "gift", { "drop", "gift", "trade", "reward", "claim", "give", "present" } },
	{ "users", { "friend", "friends", "social", "party", "team", "player", "players", "people", "squad", "group" } },
	{ "user", { "account", "profile", "avatar", "user" } },
	{ "chart", { "stat", "stats", "analytic", "analytics", "chart", "graph", "data", "rank", "level", "leaderboard" } },
	{ "bot", { "kaitun", "auto", "farm", "bot", "macro", "afk", "grind", "automation", "autofarm" } },
	{ "coins", { "economy", "money", "coin", "coins", "cash", "income", "gold", "currency", "earn", "profit", "sell" } },
	{ "wallet", { "wallet", "balance", "deposit", "payment" } },
	{ "bank", { "bank", "landmark", "vault" } },
	{ "cart", { "shop", "store", "buy", "market", "merchant" } },
	{ "house", { "base", "home", "house", "plot", "land", "lobby" } },
	{ "egg", { "egg", "eggs", "hatch", "incubator", "incubate", "mutation" } },
	{ "paw", { "pet", "pets", "animal", "animals", "creature", "mob", "monster", "enemy", "boss", "npc" } },
	{ "dumbbell", { "dumbbell", "gym", "muscle", "strength", "arm", "arms", "lift", "workout", "fitness", "train", "training", "strong" } },
	{ "spider", { "spider", "web", "arachnid", "tarantula", "crawl" } },
	{ "rocket", { "speed", "fly", "jump", "dash", "turbo", "rocket", "teleport", "boost" } },
	{ "move", { "move", "movement", "walk", "run", "sprint", "drag", "reposition" } },
	{ "search", { "search", "find", "checker", "finder", "scan", "lookup" } },
	{ "filter", { "filter", "sort", "whitelist", "blacklist", "ignore", "exclude", "condition" } },
	{ "gear", { "setting", "settings", "config", "pengaturan", "option", "options", "prefer", "preference", "custom" } },
	{ "palette", { "palette", "color", "colour", "theme", "appearance", "ui", "style", "interface" } },
	{ "brush", { "brush", "paint", "draw", "art", "cosmetic", "skin", "decor", "decorate" } },
	{ "sword", { "combat", "fight", "pvp", "aim", "kill", "attack", "battle", "weapon", "sword" } },
	{ "eye", { "esp", "visual", "visuals", "vision", "render", "wallhack" } },
	{ "camera", { "camera", "screenshot", "photo" } },
	{ "image", { "image", "picture", "gallery", "wallpaper", "texture" } },
	{ "video", { "video", "movie", "cinema", "stream", "media", "clip" } },
	{ "monitor", { "monitor", "screen", "display", "desktop", "fps", "graphics", "resolution", "pc" } },
	{ "cpu", { "cpu", "chip", "processor", "hardware", "ram", "memory", "engine", "core", "optimize", "optimization", "performance" } },
	{ "terminal", { "terminal", "console", "cmd", "command", "commands", "shell", "exec", "repl", "output" } },
	{ "map", { "map", "minimap", "atlas", "area", "areas" } },
	{ "pin", { "location", "world", "travel", "island", "zone", "place", "position", "tele" } },
	{ "compass", { "compass", "explore", "adventure", "navigate", "direction", "discover" } },
	{ "navigation", { "navigation", "gps", "route", "waypoint", "follow", "goto", "path", "pathfind" } },
	{ "message", { "discord", "chat", "message", "messages", "live", "community", "comment", "talk" } },
	{ "megaphone", { "megaphone", "announce", "broadcast", "promo", "promotion", "advert", "shout", "spam" } },
	{ "info", { "info", "about", "credit", "credits", "help", "faq", "changelog", "news" } },
	{ "book", { "book", "docs", "documentation", "wiki", "manual", "lore", "story", "codex", "tutorial", "guide" } },
	{ "shield", { "security", "protect", "anti", "safe", "defense", "guard", "kick" } },
	{ "key", { "key", "license", "auth", "login" } },
	{ "keyboard", { "keyboard", "hotkey", "keybind", "typing", "shortcut", "bind" } },
	{ "mouse", { "mouse", "input", "control", "controls" } },
	{ "cursor", { "cursor", "click", "autoclick", "clicker", "pointer", "tap", "select" } },
	{ "crown", { "premium", "vip", "donate", "support", "patreon" } },
	{ "code", { "script", "code", "dev", "executor", "lua", "api" } },
	{ "bug", { "debug", "bug", "log", "error" } },
	{ "link", { "webhook", "link", "url", "hook", "connect", "integration" } },
	{ "wifi", { "server", "hop", "region", "network", "ping", "lag" } },
	{ "server", { "host", "vps", "backend", "cluster" } },
	{ "signal", { "signal", "strength", "connection", "bars", "reception" } },
	{ "timer", { "timer", "stopwatch", "cooldown", "delay", "interval", "tick", "duration", "uptime", "session" } },
	{ "clock", { "time", "clock", "hour" } },
	{ "hourglass", { "hourglass", "wait", "loading", "countdown", "pending", "sand", "timeout", "expire" } },
	{ "calendar", { "calendar", "date", "daily", "weekly", "monthly", "season" } },
	{ "bag", { "inventory", "bag", "backpack", "item", "items", "storage" } },
	{ "box", { "box", "crate", "chest", "container", "cube", "block", "loot", "mystery", "unbox" } },
	{ "layers", { "layer", "layers", "stack", "queue", "overlay" } },
	{ "list", { "task", "tasks", "quest", "quests", "mission", "missions", "todo", "goal", "objective", "order" } },
	{ "trophy", { "event", "events", "trophy", "achievement", "achievements", "tournament", "winner" } },
	{ "medal", { "medal", "badge", "prize", "award", "honor", "title" } },
	{ "music", { "sound", "music", "audio", "song" } },
	{ "volume", { "volume", "speaker", "mute", "sfx" } },
	{ "mic", { "mic", "voice", "microphone", "record", "speak" } },
	{ "headphones", { "headphone", "headphones", "headset", "listen", "podcast" } },
	{ "target", { "target", "focus", "crosshair" } },
	{ "flame", { "fire", "hot", "burn", "flame" } },
	{ "moon", { "moon", "dark", "night", "sleep" } },
	{ "sun", { "light", "sun", "bright", "brightness", "daylight" } },
	{ "cloud", { "cloud", "weather", "online", "sky", "backup" } },
	{ "snowflake", { "snow", "ice", "winter", "frost", "freeze", "cold", "christmas", "blizzard" } },
	{ "tag", { "tag", "price", "label", "sale" } },
	{ "download", { "download", "update", "install", "version", "patch" } },
	{ "upload", { "upload", "push", "outgoing", "send" } },
	{ "refresh", { "refresh", "reload", "reset", "restart", "sync", "rejoin", "rebirth", "prestige" } },
	{ "shuffle", { "shuffle", "mix", "swap", "randomize", "cycle", "rotation" } },
	{ "heart", { "heart", "health", "heal", "life", "regen" } },
	{ "pulse", { "pulse", "heartbeat", "activity", "status", "vital" } },
	{ "star", { "star", "favorite", "favorites", "best", "featured" } },
	{ "sparkle", { "magic", "effect", "effects", "fx", "special", "skill", "skills", "ability", "abilities" } },
	{ "wand", { "wand", "wizard", "spell", "enchant", "mage", "witch", "conjure", "summon" } },
	{ "bolt", { "energy", "stamina", "zap", "bolt", "lightning" } },
	{ "diamond", { "diamond", "gem", "crystal", "rare", "legendary" } },
	{ "folder", { "folder", "category", "collection", "library", "pack" } },
	{ "mail", { "mail", "email", "contact" } },
	{ "inbox", { "inbox", "mailbox", "received", "incoming" } },
	{ "bell", { "notification", "notifications", "notify", "alert", "remind", "reminder" } },
	{ "lock", { "lock", "password", "private", "hidden", "stealth" } },
	{ "unlock", { "unlock", "unlocked", "free", "bypass", "crack" } },
	{ "sliders", { "adjust", "slider", "sliders", "tune", "tweak", "modifier" } },
	{ "flag", { "flag", "checkpoint", "finish" } },
	{ "pencil", { "edit", "write", "rename", "editor" } },
	{ "trash", { "delete", "clear", "remove", "clean", "trash", "wipe" } },
	{ "play", { "play", "start", "execute", "launch" } },
	{ "pause", { "pause", "stop" } },
	{ "file", { "file", "load", "backup", "export", "import" } },
	{ "save", { "save", "saves", "autosave", "savedata" } },
	{ "grid", { "misc", "other", "extra", "more", "various", "general" } },
	{ "arrowup", { "increase", "raise" } },
	{ "arrowdown", { "decrease", "lower" } },
	{ "plus", { "add", "create", "new" } },
	{ "power", { "power", "shutdown", "toggle", "master" } },
	{ "phone", { "phone", "mobile", "android", "ios", "sms", "call" } },
	{ "database", { "database", "db", "sql", "datastore" } },
	{ "bookmark", { "bookmark", "saved", "bookmarks" } },
	{ "anchor", { "anchor", "dock", "port", "harbor" } },
	{ "skull", { "skull", "death", "dead", "die", "poison", "toxic", "hardcore", "nightmare" } },
	{ "ghost", { "ghost", "spirit", "phantom", "halloween", "noclip", "invis", "invisible" } },
	{ "axe", { "axe", "chop", "lumber", "woodcut" } },
	{ "pickaxe", { "pickaxe", "mine", "mining", "ore", "dig", "quarry", "excavate" } },
	{ "hammer", { "hammer", "smith", "forge", "craft", "crafting", "anvil", "repair" } },
	{ "wrench", { "wrench", "tool", "utility", "utilities", "maintenance", "mechanic", "spanner" } },
	{ "magnet", { "magnet", "attract", "pull", "vacuum", "collect", "pickup" } },
	{ "scissors", { "cut", "scissor", "trim", "shear", "crop" } },
	{ "leaf", { "leaf", "nature", "plant", "forest", "garden", "grass", "herb", "eco", "jungle", "meadow", "desert" } },
	{ "tree", { "tree", "biome", "woods" } },
	{ "flower", { "flower", "bloom", "petal", "seed", "seeds", "grow" } },
	{ "fish", { "fish", "fishing", "ocean", "sea", "aquatic", "pond" } },
	{ "drop", { "water", "liquid", "rain", "oil", "juice" } },
	{ "cake", { "cake", "birthday", "dessert", "bake", "cookie", "candy", "sweet" } },
	{ "coffee", { "coffee", "tea", "cafe", "drink", "rest", "idle" } },
	{ "pizza", { "pizza", "food", "eat", "hunger", "meal", "burger", "feed", "cook", "kitchen" } },
	{ "apple", { "apple", "fruit", "orchard", "harvest", "crop", "berry" } },
	{ "car", { "car", "vehicle", "drive", "race", "racing", "truck", "garage", "taxi" } },
	{ "plane", { "plane", "flight", "airport", "aircraft", "jet", "airplane" } },
	{ "ship", { "ship", "boat", "sail", "pirate", "navy", "cruise" } },
	{ "dice", { "dice", "luck", "lucky", "gamble", "casino", "random", "roll", "spin", "gacha", "wheel", "slot" } },
	{ "gamepad", { "game", "games", "gaming", "controller", "arcade", "console", "minigame" } },
	{ "hash", { "hash", "number", "count", "counter", "uid" } },
	{ "percent", { "percent", "rate", "chance", "discount", "ratio", "multiplier", "buff" } },
	{ "dollar", { "dollar", "usd", "robux", "gamepass", "purchase", "cost" } },
	{ "ticket", { "ticket", "coupon", "voucher", "redeem", "invite", "entry" } },
	{ "thumbsup", { "like", "thumb", "vote", "approve", "rating", "review", "feedback" } },
	{ "smile", { "smile", "emoji", "emote", "face", "happy", "mood", "fun", "joke", "troll", "funny" } },
	{ "maximize", { "maximize", "fullscreen", "expand", "resize", "size", "zoom", "scale", "fov" } },
	{ "battery", { "battery", "charge", "fuel", "saver", "lowend", "potato" } },
	{ "flask", { "flask", "potion", "lab", "experiment", "chemistry", "research", "alchemy", "brew" } },
	{ "atom", { "atom", "science", "physics", "quantum", "nuclear", "reactor", "element", "particle" } },
	{ "bomb", { "bomb", "explode", "explosion", "tnt", "nuke", "blast", "grenade", "boom" } },
	{ "radar", { "radar", "detect", "detector", "sonar", "tracker", "locator", "proximity" } },
	{ "ruler", { "ruler", "measure", "distance", "range", "length", "height", "width" } },
	{ "mountain", { "mountain", "hill", "climb", "cliff", "summit", "peak", "terrain" } },
	{ "wave", { "wave", "tide", "surf", "swim", "flood", "tsunami", "ripple" } },
	{ "circle", { "circle", "ring", "orb" } },
	{ "square", { "square", "rect" } },
	{ "triangle", { "triangle" } },
	{ "hexagon", { "hexagon", "hex", "honey" } },
	{ "bulb", { "bulb", "idea", "tip", "tips", "hint", "suggestion", "lamp" } },
	{ "calculator", { "calculator", "calc", "math", "formula", "compute" } },
	{ "creditcard", { "card", "credit", "debit", "billing", "subscription", "checkout" } },
	{ "receipt", { "receipt", "invoice", "history", "transaction", "bill" } },
	{ "shirt", { "shirt", "outfit", "cloth", "clothes", "wear", "fashion", "costume", "accessory" } },
	{ "glasses", { "glasses", "nerd", "spectate", "spectator", "observer", "watch" } },
	{ "umbrella", { "umbrella", "shelter", "cover", "insurance" } },
	{ "castle", { "castle", "fort", "kingdom", "tower", "raid", "siege", "guild", "clan", "fortress", "dungeon" } },
	{ "tent", { "tent", "camp", "camping", "outdoor", "survival", "spawn" } },
	{ "checkcircle", { "complete", "completed", "done", "success", "verified", "verify", "check", "valid", "accept", "confirm", "approved", "ready" } },
	{ "xcircle", { "cancel", "fail", "failed", "invalid", "deny", "reject", "close", "disable", "disabled" } },
	{ "alert", { "warning", "caution", "attention", "risk", "risky", "unsafe" } },
	{ "share", { "share", "referral", "refer" } },
	{ "gauge", { "gauge", "meter", "speedometer", "limit", "threshold", "progress", "capacity" } },
	{ "trend", { "trend", "trending", "growth" } },
	{ "globe", { "globe", "language", "translate", "country", "international" } },
	{ "arrowleft", { "back", "previous" } },
	{ "arrowright", { "next" } },
}
local IconFallback = { "star", "sparkle", "diamond", "hexagon", "atom", "compass", "layers", "box", "bulb", "flag", "tag", "rocket", "target", "grid", "bolt", "folder", "triangle", "circle", "square", "mountain", "leaf", "flame", "gauge", "castle" }

local function splitWords(s)
	s = string.gsub(tostring(s), "(%l)(%u)", "%1 %2")
	local words = {}
	for w in string.gmatch(string.lower(s), "%a+") do words[#words + 1] = w end
	return words
end
-- skor: sama persis 4 > diawali kata kunci 3 > nama kependekan 2
-- seri -> kata paling depan di nama tab menang, lalu urutan IconRules
local function matchIconKeyword(s)
	local best, bestScore = nil, 0
	for _, w in ipairs(splitWords(s)) do
		for _, rule in ipairs(IconRules) do
			for _, kw in ipairs(rule[2]) do
				local sc = 0
				if w == kw then sc = 4
				elseif #kw >= 3 and string.sub(w, 1, #kw) == kw then sc = 3
				elseif #w >= 4 and string.sub(kw, 1, #w) == w then sc = 2 end
				if sc > bestScore then best, bestScore = rule[1], sc end
			end
		end
		if bestScore == 4 then return best end
	end
	return best
end
-- balikin nama icon bawaan (atau nil kalau gak ketemu)
function Library._nativeIcon(want, tname)
	if type(want) == "string" and want ~= "" then
		local k = string.lower(want)
		local nm = IconAlias[k] or k
		if IconNames[nm] then return nm end
		local kw = matchIconKeyword(k)
		if kw and IconNames[kw] then return kw end
	end
	if type(tname) == "string" and tname ~= "" then
		local kw = matchIconKeyword(tname)
		if kw and IconNames[kw] then return kw end
	end
end
-- tab yang gak dikenal tetap dapat icon: konsisten per nama & usahakan beda dari tab lain di window yang sama
function Library._fallbackIcon(tname, used)
	local sum = 0
	for i = 1, #(tname or "") do sum += string.byte(tname, i) * i end
	local start = sum % #IconFallback
	for k = 0, #IconFallback - 1 do
		local nm = IconFallback[(start + k) % #IconFallback + 1]
		if IconNames[nm] and not (used and used[nm]) then return nm end
	end
	return IconFallback[start + 1]
end
Library.IconNames = IconNames
function Library:ListIcons()
	local t = {}
	for k in pairs(IconNames) do t[#t + 1] = k end
	table.sort(t)
	return t
end
-- daftarin icon sendiri: Library:RegisterIcon("name", function(p, color) ... end, { "kata", "kunci" }, { "alias" })
Library.IconKit = { Line = Line, Ring = Ring, Seg = Seg, Fill = Fill }
function Library:RegisterIcon(name, drawFn, keywords, aliases)
	if type(name) ~= "string" or type(drawFn) ~= "function" then return end
	Draw[name] = drawFn; IconNames[name] = true
	if keywords then table.insert(IconRules, 1, { name, keywords }) end
	for _, a in ipairs(aliases or {}) do IconAlias[string.lower(a)] = name end
end

local function DrawIcon(name, color)
	local f = New("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 })
	;(Draw[name] or Draw.star)(f, color)
	return f
end
local function Recolor(f, c)
	for _, d in ipairs(f:GetDescendants()) do
		if d:IsA("UIStroke") then Tween(d, { Color = c })
		elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then Tween(d, { BackgroundColor3 = c }) end
	end
end
local function Dot(p, color)
	return New("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = color, BorderSizePixel = 0, Parent = p }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
end

-- icon sidebar: rbxassetid / nama lucide (opsional) -------------------------
local iconProvider, lucideTried
function Library:SetIconProvider(fn) iconProvider = fn end
local function ResolveIcon(name)
	if type(name) == "table" then return name end
	if type(name) ~= "string" or name == "" then return nil end
	if string.find(name, "^%d+$") then return { Image = "rbxassetid://" .. name } end
	if string.find(name, "rbxasset") or string.find(name, "^https?://") then return { Image = name } end
	if not iconProvider and Library.AutoLoadIcons and not lucideTried then
		lucideTried = true
		pcall(function()
			local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua"))()
			pcall(function() lib.SetIconsType("lucide") end)
			iconProvider = function(n)
				local d = lib.Icon(n)
				if d then return { Image = d[1], RectOffset = d[2].ImageRectPosition, RectSize = d[2].ImageRectSize } end
			end
		end)
	end
	if iconProvider then
		local ok, r = pcall(iconProvider, name)
		if ok and type(r) == "table" then return r end
	end
end

-- notify --------------------------------------------------------------
local notifyHolder
function Library:Notify(o)
	o = o or {}
	if not notifyHolder or not notifyHolder.Parent then return end
	local card = New("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Theme.Element, BackgroundTransparency = 1, Parent = notifyHolder }, { Corner(10), Stroke(), Pad(12, 9, 12, 8) })
	Label({ Text = o.Title or "Notice", FontFace = BOLD, Size = UDim2.new(1, 0, 0, 16), Parent = card })
	Label({ Text = o.Content or "", FontFace = REG, TextColor3 = Theme.SubText, TextSize = 12, Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 16), Parent = card })
	Tween(card, { BackgroundTransparency = 0 }, 0.2)
	task.delay(o.Duration or 3, function()
		Tween(card, { BackgroundTransparency = 1 }, 0.2)
		task.wait(0.2)
		card:Destroy()
	end)
end

-- window --------------------------------------------------------------
-- logo default (gambar K, di-embed base64 -> writefile -> getcustomasset) ----
local LOGO_B64 = [=[iVBORw0KGgoAAAANSUhEUgAAAKAAAACgCAIAAAAErfB6AABKDElEQVR42u19eZhcZZX3+753v7VX9d6d9BYIIYSsJEiULSxDWEQQEFBnBtzAge9DcMHvQcdlxnHUcZTZZAR3URQElUUwBCMgkbAFOkt3et9rr1t3X973++N03xSdCElkabTfJ0+eLNVVde+5Z/ud3zkHoYWzcBbOwlk4C2fhLJyFs3AWzsJZOAtn4SychbNwFs7CWTgLZ+EsnIWzcBbOwlk4C2fhLJyFM78O/mu/fowxxvAHxhhDCDEW/lf4AlZzFh6at4ZcOY4jhBzuD3Icx/M8yH5Bg+eLLMM/MMYIIRzHeZ4HupiMJ1paWxYvWrxkyZKWlhZVVRVFUVVVEATGmO/7VUMfGhravXv3wMBAX1+f67rwbjzPI4SCIEAIzWe1/isSMEjF8zyEUENDw/r16zecsL67uzuVSgmCUF9f39DQAEaY53lCiKIooigKkogQcl23Wq2Oj48///zzW7du/e1vfzs2NgYKTQiB91wQ8JspYPidUtre3n7ZZZedffbZS5cuTcTiPM9jgj3XGxsfI5i0tLQEQQBqynEcYwxhFFDqeZ4kSYlEQhAEhFA2m33kkUe+973vPfLII/DKIAjAQiy4v4OHObXnFf7rwNccyvsLgkAIwRhfc801zz33XLVaDYIgCALqByygoLWFXH5gX79tWr7rea7nOa7ner7rOY6jG3qpVCqVSpqmFQqFqampYrFYrVYNw7j//vvXr18PtoHjuCP4en91AgZJHPjnIxYwIUQUxUgk8v3vf1/TNNd1HcehQQBypX7gWHa5WBoaGJwYGy8Vip7jUj+gfsAoY5RRSn3f9zyPUsoYcxxncmpybGysXC5rmkYprVQqN910E8g4/MLz5/Zyf34gCld1uD8LP8hxHLxJbTYSviyMicLXHMkVchyl9Pbbb7/00kuHh4cjkQhGyPU8x7ZNw6hUKqVSqVqtchwHNpxSWiukgFK4UoSQbdt6VSeEJBNJVVUlUXRc1/O8Cy64IJ1OP/DAAzNWfT6dwxYwCEYQBLgXtdkhx3GiKIbCgDizVpw8z8NjHoQKVHMQQpIkiaIoiiL8Ad4Kotnw4yC+PcT7CN7xIx/5yM0335zP5SKK+vxzz+dzec/1wkAaMh9JkgRBgK83mw8zjDHPcb7nObZtmZbruDzPR1SV5ziMMGKIYEIwrlarp556KqX0scceg+dp/thqfAQCxhgHQdDY2LhkyRJJkjzPKxaLuVyuVCodYjyZTCZTqVRjY2NXV1dbW1s6nc5kMslkMpPJSJKEEPI8z/M827Yty7IsK5vNjo+P9/b27tixI5vNgj30ff9VvypjrKmp6cknn0wkEq7j1jfUD+zrn5iYaGpqAokKghAEQfjwQY4LTyTH8xzPmbpRqVR4no9GozzPw6MZJtCEEEEUXc+1LCsSiVxwwQUPPvggvCw0Qm+ugPnDNa2MMVVVP/WpT733ve9tbm4G/2Tbtm3bk5OTfX19PT09g4OD4+Pj2WzWNE3P8zDGsVisq6urq6vrmGOOWbJkSVtbW1NTUyQSkSSJ5/lQm+FTfN+Hv4aqD3pWqVSmp6d//etff+Mb35iYmHhlGcPP+r7/4Q9/uK6uLp/PNzc1Y4Q6OjocxwnNQxAEc4wziJkxRniuWtE0TZNlOZFI8ILgOg7oPViUIAgIJrIiKxFVURTG2C233PLYY4/Ztv2WTJPA4CiK8tOf/vS8886rVquKogRBoOs6KIEgCBzHKYrCcZzv+5ZlGYZRrVZ5no/H45lMJnwr27Z934fHHCxkrZethSbg1sM9NQzD931CSD6f/4d/+IctW7YcKOPwZwkhlNJYLPbYY48pimLb9rJjjnFtNxKL5nK57PR0JpMBgw82f0ZrQy/DcZZpVioVWZZjsRghxHEcy7J83/d933GcarXq+z7P8w0NDYlU0nVduJAzzjjjiSeegE+fDwLmD8s4B0Hwnve85+STTx4YGMhkMhMTE8lkMp1OI4QsyzJMU8vnHcfhBSGiqoqiJBKJhoYGMJWO4/i+D6KVZVkURVmWIbU40I6BToduzPM9gkkymczn87Ztd3R03H333RdeeOFjjz32CnrMGFu9enU6nc7n84ZhGIaplcvlSrmltTWfy/m+D0ktYwy+BhhqSinP857rVioVRVEikQhCyDRNy7I8z9M0DX4vl8uAjRBCcrkciLOjo2Pp0qVPPPHE/Amk+cP9gXPOOScSidi27bmuIAgDAwMY42XLlgHIl06mTMs0DMN1Xa2imaYZjUYlSfJ9H9ADSZJisRjcWThhSDJHzGCZKWMYIYHjKWN6tUowTqfTQRDE4/E77rhj48aN09PTB1UXuMXHHXccpTQSiSiKUqlUmluaJyYmgiBIplKu68ocx0J7zhFCCMdzPMcjhHRdVyMRVVVpELiuC7oL8XapVDJNs6WlJR6Pu65bqVR8GiCEpqemeC582thbT8BwE8EOx2IxDpNKpdLU0Khp2osv7OxesiSZSnKExCKxWDTme57v+wzPyEkURTDdYS5UG2RSSmv/C35kxitjzBFiu56u677vx2Ixz3a9wHccp7Oz87rrrvv0pz8devHaoAb+UFdX5/t+NBp1Xdf1XNtxFi1e7LpuIpXIZXOYI4xShhHDiCFEOI4hxDByHAdxJBqLBkFg27bjOEEQaJqWz+fHx8djsdjy5cuDIKhWq4wxUG7DMPbs2cMC9tKLLyKE5od5PkwBgwBKpZJlWYSQwA9isVg2m21paaGU7tu3L5VKdXR0IMQYZYQQQRQ4jkM1xgq86at+EIgWwh+O41zHqVQquq5nMhmO4/p6eylCiURcVdVNmzaJovgKobskSYSQaDRqGAZCCOIGMMWQQc2Bn+D3IAjisRjGGMJ4iCfy+Xxvb29ra+uyZcssyyqVSo7jGIZRLBYLhUJ/f/8LL7xw11137du3DyPMGH1LChgh1N/fXyqVeJ5Pp1J6Vc9kMoVCIZ1Or1ix4tlnnzUMY9mxx3KEBJQiNmNgQV9f9Z1rlS/MRhzHKZfK5XI5Ho/zPP/iiy9GIpGOzk7Ckenp6WQy2dzcPDw8HCavc47rutFotFwuNzc3FwoFXdcNw4hEIrXudg6ORikFK2Xbtuu6nuc5jqNpWl9fX0NDQ2dnZ6VSMU1T1/VyuTw+Pj4wMLB3797du3dPZ6cppQInzCtQ+rALoo8//rjneeVyGTKKIAiampogA165cmXg+7t37dINA3KPMDo9KCo5xzaEfwWNhOC2Wq1qmiaKYiwWGxgYaGxsbG9vN01jYmJiz549jLFoNPoKD01fX58oiqOjo1NTU9VqVRAE0zTBMEiSFGarIYADPwX1RBAwKHFvb28qlVq0aJFlWRAwFovFwcHBp5566sGHHnz8iccnpiYppRzhAhrgmit9KwkYfPDTTz89MjIiCEKpWIpEIkEQcDyfTqcBfzj2uOXRaHSgv39yYgJEW5vgHoqFcF03LNiBolAaxOPxyanJpqYmy7KeeeaZXbt2DwwMwFeqVquv8G23b9/u+74oiuPj47quy7KsKAp4ClVVQ72vtc9hzA95ked5w8PD6XQaPFEkEkmlUs3NzaVSactvf7tly5bhoWHXdeHRCKG9+ZMHH4aAwWYahvHwww+nUikwd/FEQq9WI9GoKIq5XE4QxEWLFjc0NExOTu7evbuqVWs1+KDvWZsXgUkE6XqeV61WPc+LRmMAp4B3UBSlvr6+tbW1u7t7cnJyYmLioO8P37a/v3/Lli0rVqyIRCKu6+q6rigKWIgQQgnlGnoKELBlWY7jjI6OyrLc3NxMCIGsb9HixRVNu/Mnd/7u99uq1SohBGOCEGYIMcTg11sViwZbOj09fckll3CEgIeDSDIej+dyOY4QNRoReSGgtFwul4pFx7Z5jiOYIxhjvP8mwluBnsGNtm3bNE3AtuBJAnuYTqez09nh4eGmpqaG+nqO5wNKHcfhef6ee+7Ztm3bn0qTABZ2HOftb397Q0OD4zjJZDJ0wGCBAX/mZk+Iw5imaZrm1NSUXtVbWlsIIbFYrL6+PpVOT01PfexjH9u6dStE3ZTRAyHJA43zm2W0D0/AgAnkcrnly5evPP74UqnEcVwilSwVi4BaaJoWj8d5QcAYU8ZoEIATNU0zCAKe5wlH5rhhQKkcx9F1neM4VVXBDWua5jhOKpXyPX/3rl3HHXdcY2PjTCZaLtmOU6lU/vmf/7lSqbxCEMcY03W9u7t7+fLllNJkMhmSqqrVaghMhpU+eOYMw7BtW9O0ycnJxoYGgRfS6XQikeB5fnJi4vNf+MJdd90VApwH/fRD+Zd5Wk0Ctcjlche9610AukYjEUEQCoVCU1OTbdtBECgRlec4SHVEUcQYg411HMcwTcdxIE4OgsDzPCjQGoaBMY5EInCvIS/yfb+xsbG3r7e5samjs6NQKExPT9uWjTDieP7WW2/9wx/+8MoVOoyxYRjxeHzNmjWqqiYSibBQYds2fFYIlMLrTdM0DMNxnOHh4Xg8LgpiJpMBdKWnp+euu+664zt3gJEP3e18FvBhR9GgiH/84x8f3fpoIpFgjJXLZVBfXdfT6bSu667tAP4ciUQA3ZVlGeAIqCVUKpVisZjP5/P5PCTWgHCFahEimrqum4bZ0tKi6zpjTJZl8Kb//u//fs8994TlnYPKGHSLUjo4OAiQsuM4cK8ppaCytWVpqJLp1appmuPj48AUiMVimUwGY7x79+7f/OY3d/3sLlD92pz+VaOqWnM136HKEIj47//67zPPODNUzVQqVS6XY7GYoiilYjFTVwdFGEqpY9uIIUVRCEcCRjmekzgptG9Qi4X7CyplWRbodyKRGBoaUlSlWq3ajp1IJDjC3fH9O+5/4P59/f21Vbk/FZPD76tXr25ra9M0DR6asFRVW60K1de0rEKhoGlaLBajlLa0tHAc19PT8+ijj/7oRz8aGBo8rEJC+BHw9Bwi1PNmanCILP5h+1OPP/54JpPxPM8wDEmSZEWxbDueSBimaVoWQ0hWFFVVCcdRRL3A5zhO4AUWMGDMCDyvKqqqqqGRpJQyhDzXhTy4Wq1OjE8oijKVnTZMc+tjW99zxXu+ces3X1W6tXpDCDnnnHMopcViUVEUUD6oStVyRcAMWKZlGub42Hg0GrUtq6GhQY2og0ODDz/yyLdvv31gaBBcz6FqD8+DMwJPFFY13khzzR+B+oZ//va3v33uuedCTOQ4TjQWq1TK6XQ6Go9VtIoaUXmej8ZjlmP7ZuB6LsdzIi9AHsFhghiivu8yCn56Bkym1LEdzJAsSrZpxaJRRZKLxeJLL730mc98JpfLQeniVaUL7wY4zLJly6amplKpFFRtXdd1Xbe2wg8Wu1qtmoYxMT7e3dXFGDM4vqWpuVQub9m69fY7bh8dG+V53n+1zw0fLEBL4vH4qlWr2tvbdV1//PHHc7kcIGhvmB7zR/ZjUOt+dOujTzzxxJo1awC9S6sKx3HVajWTyYyPjem6nkwmRVGMRqPA0HAchycvrw8SHJYZ4L54rgumDFxgS0sLz/ODQ0P//d//DXcn9KOHYhuDIDjxxBNVVbVtO5VKQQTgeV6t6w1ZBpVKZXhkWFXV44477sUXXwQ6w7Zt2/73ttuGh4dnbMYhCGbmQjzv4osv/uAHP9jc3AyU24mJiZtvvvnhhx8+LNbRm2Ciw3Da8/3/+Z9vAXHCcRzHtqPRKNRYkqkUpEYIIVVVJUmCWNpxHLi5s08xri3vE0JczwMfCdX4WCzmuO72p57q6ekBHsFhmThCyOmnn65pWjqdhnsKQRkwv0IkixCiadrY+FipWDr++OOz2SzP85FIZNeuXbfddtuuXbsg8GaHLF3G2Mc//vHbbrttzZo18Xgcsqw1a9b85Cc/Oe200wDMmb8+eFaJfY6QBx64/5lnngEdNUyT4zhBEHRdj8fjGGMIfUOaBzzXofEEns6cTCMIArDA4Lowxlql0tPTU8tyOpRWMFDfFStWrFmzRpIkVVXh0x3HCWGN0HJA2Dw4MLh23VrbtqenpyORSLlc/sEPfrB161ZgGB7i8wQkr+uvv/7jH/+453mKojQ3NwMnpFqtplKpf/u3f0ulUsCBeQP88ZELmDFGMLYc+4c//KGqqhC5ALZlWRZCKBaLAckGIQQld9CYsL2nVkL7L5Xtp3OAvo5PjA8NDYXw8mHhbpdccklTU1NdXR0YYcdxIEIMwyswP0NDQz09PSeccEI6lR4bG8MYy5L0m4ce+tGPf4QOp6mQ4zjXdc8///yrrrpqeno6kUhAKRpSf9u2Pc9btWrV+eefDz5oXmswQyhgDGP8y1/9cnhkWI1EoPYiy7IgCI7jhGQXiDgUReFmbyhkKbUCw2gmTaSMUsYwwZIkUcYoYwMDA9lc7tBvR+h9Tz755HPPPTeZTEqSxBiDym6t64XHaGpy6tlnnj36qKM72ttHRkf9IGhsaty7r+8bt35TNwxMyKvSN0PpBkHQ3t7+5S9/GSgfsiwjhCA9E0URggDG2JlnnvmG5cR/1kMEj2GxVPrBD38YT8RBg6FQY1kWxliWZdM0QQMkSZJkGQQc/iO09ICE95tfxBDGROAxwQENxsbHLdM8jEsihDEWiUSuueaajo6ORCKBMQZGGARuoXEmmFQr2o6nn25fvHjZMceMDI9omlbXUJcvFL7whS8Mj4yAzA4RyoDA4stf/nJ7e3tHR0cqlYKrKRaLoRuCs3btWijEvQH50p9rJUDG3/3ud/v6+iRJgiqbLMthSQ5yEvDNsixzhKOUQtUIcn90QIcnaIMwS7rIZrOH9bCDgK+44op169YBxGaaJhQngOwHnwvlyK1btyaTyfXr109NTZVKpXQmbVv2P/7jP/7ud7+DfOYwQk7Pu+CCCy699FKO4zKZDPgX13WBHxE+BAihtra29vb2Nwa//HMFDFBUPp+//fbbgYTmui4AvEA/FkXRtm0o3imKwos8XCS4JcCrMcZQYQt5VWBIQRLlcjmU/avWZOBGr1+//v3vf399fb0sy4ZhANANPI2wOKjr+m8feUQQhA0bNmSz2UqlAonyv/7rv957772HJd2QLv65z30u7HWD/6pWq6Zphj3jcEWxWGzFihVhGW1eCxiCF4zxXXfdNTY2BjEFsF5M0ySExONxx3EAnZdEEaqBcJ0hwb3WRNdmyaDrh8gjB08fBEFDQ8ONN964fPnyWCxmWValUgH+BggYbqtt24888gghZMOGDRMTE/l8PplMJpPJb37zmz/84Q+hoHLoZgNS5KuvvnrVqlXgsMOnMJ/PQ9od/gtc7/HHH//GuOHXQMCQCE1OTj7wwAOpVAqkAq3WlFJoRQGniwlRFRVKsOAXw36Cg1wqRkDwgKj7Ve8F3ERRFD/60Y9u3LgxlUp5ngfIFyRpHMchxOBzH330UVlR1p2wLpvNFgoFWZbrMplvfetb3/zmN2s5mofoESiljY2Nn/jEJ0B4tco6OTkZvldtQrh27Vqog83fNOlAXPCee+4Bl+x5HhjD0FxDBEspFUURuDIQRR9YkyGEEIQJwhwmHOHAiNd+0EHvPph03/evvvrqSy65pKGhgVJaLpcVRVEUBXSXUooxsUzrySeebGpsWrNqVaFQyBcKkiylM+lvfft//+lL/3wEnBuI2D/2sY+1tbWBa4cwkWDsOk65VEKM0dk4PDT7xx57bCaTATDgrSFgQsjTTz+9Y8cOKOeFciWEAHps2zbINR6PA+h/4I2caUnFhDHGKEOMCZygKMohJqAXX3zx9ddf39nZSQgpFouSJMXjcTAY8A1N3Xj2mWeam5q6u7pKxVK5UlEjalNz8x3f/e4tt9wCKNshGuew1cX3/Q0bNlx33XUgXTA9LKAYE13T9aqOGWKUzYkBW1palixZ8gbEWa+lgB3H+fnPfy6KIkBR0ABBKVUURZblSqXiOA5DiPBcPB6f9XMv0+DZyhoC2AQKwKlk6pVvtCAInuedcsopn/zkJ7u6uoAdhjGGfsBwvkIhX+jt7e3s7EylUrlcDjh4LS0td9111xc+/3kI9Q89sIJvyxhTFOXzn/982OAEX4ohhjCqaBXP8yhjcC1hSzs4NXDDr3ec9dr44DBWuvfeeycnJ6G+BPgz9FbHYjE/CIrFIsEYMSSIojBTVEHhz4ZXzvE8RNdBECCMGhob/9STDnbC87y1a9f+0z/90/Lly0VRrFQq0M8I9gDubKlUymWzzc3NGONyuQylw67Ozl/ce+8tt9wC0FsIo9YOxjpo3B7+I6X0wgsvzGQyAJDBf/mBjxBClOm6Dg+x4zqh+EOEBwJp9DrTtV6zxweucGhoaOvWrZIkQeirqmqxWIRQK5VM6rpe1atwSZIsY4wR29/9DegYRwjcKXDkhmEsX34sRGpzbkE4EGnDhg1f+tKXVq9erapqtVqllAISHj4xkAcnU6lqtapVq9VqVRTFjo6Ohx566NM33wwPxOHW8CF9OPPMMy+66KLGxkZRFEN1BOX2fB/SM4yJ7/m0xuyHNIQ53Ox5LeDwe993333gcYGVLghCPp8Hg5lJZ0rFkud5GCNAlChltaETmXVs8G6KqjDGli5dunjx4jngLbhVz/Pe9a533XrrrevXr1dVFZreotEoVIrgTXRdn5iYQAiVy2W9qmenpzlC2tvbH3rwoRtu+BgkUYcV6QAAJ8vymWeeee2115544olNTU214RLBBBNSKZdDkr3v++zlATaldPny5W9ANvxaFq1ACX73u98NDg62traCCtbV1U1NTVUqlXg8nkgmAt8vl0r1DQ0hGhASaGbyYELAt2GMCSapdFrX9Y0nbezr6+MIYZQSwmGMPN9XZOVDH/zg9f/n+sWLFnM8V6lUPM+DR2rG0iLse/5LL74Uiag84SzLyuWzkiQ1t7b+/vHfX/d/r5/OTguC8DKomTGMMCaYMoTxy4q/oYdOJpPt7e2nn376Oeecs2LFikwmEz5MIHvCEUZpuVwGvBZjHNAgoIGAhNAFQIPku9/97h07dsD1vk7h9Gv87PA8XywWt27dGgRBqVSCymtLSwuQZyGiDoLAc91w/kYtQwpC0JC+QwiJx2KVcvnEDRuS8YQLAUvge77/thNP/N/bbrvxxhsXtS3iRUHTNGjnBccP5p4GwfPPPccRUl9X77levpBHGC9avPiPT//x0//v/01OTkI8uF/zZg+HOW5GZojneFEUeZ4XBCGVSp122mk33njjF7/4xY9+9KNr1qwBGmgt/xcMOHSIAzIPOT3kX3Ni6csvv7ylpeUQixlvvgaHF3DPPfecd955sixD9CGKYmNj49TUFFQAIVGG6qHne6GMZy0VDkFKjLEkSelMRpLlO+6441M332zoemdX1xmbNl166aUdHR2iJBGMtXJF1w2wzKGPxBj3vPiSpmknvu1t5VKpWCrSIDh+5coXnn/+61//+u7du+dIF/wCeESCKEOMI5yqqqlMuqWlZfHixYsXL+7q6urs7GxoaIDediAywDevbZgDILZarXph8IwIejnHFqz04sWLr7rqqi9+8YvhCL75LmB4hHfs2LFjx453vOMdpmlGIhFALhsbGycnJ1lAgWyLCSGY0IC+rBiMEMIzsTHcGsMwotEoNKl+4qabUun00qVL6+rqUqmUKEu2aZVKJYxxKpXiBT60+RjjSrnS39+/bt06RmmlUpmamupe0j0xOfHbLVu2bdsGuVOY6gBYgRBqamjs6upavHhxOp1OJVN19XVNzc2NTY3pdBoY87IsJ5PJeDwe/shMo3pNiwZCyDAM0zT92YIKjBOCDwrVHRT9sssuu/POO/v7+8PK1fwVcC2y84tf/OKUU07RdR3AZ4QQGDrTNvZPvMIHASABtI1EIhAPY4wtyxocHNy7d+/SpUuPP/74+vp6URSDICgXS9B4GI1GRVFANU8JNDQsWrQIITQ6OprNZuPxOMfxe3t7H3744VDnUE1D8IknnnjZZZedsHZdKpXieZ7jeYjnJUUGIAzYGiE/ECQEKUA4omSGmmlZMOkBXun7vuf7AT0IaMXzfHNz86c//elrrrkGCOevubl+7QUMUtm6detLL7107LHHUko9z4MWB0oZUOFBCH+KR4AQkmUZHhRZlmVZXrduXVtbW1NzMyEEYeRY9uTkJKU0lUqFw19QTc3R8z1BEJLJ5ODgIPiCJUuWBIz29/fv2rUrJDaHdOUPf/jDN910U0dHRy6bpQGNRCKSLAtQ4+MIhNmgXqEhDcMisE9A6yGE+IFfqVS0SgUETCkNfD/wAzo7M7HWRGOMVVU977zzpqamPvOZz0Cq+drq8WsvYEg9K5XKfffd193VXS6VmhqbHMcJsI8YlSNRQRQ9z2MYzRT2a0bYzQALHKGUcgIviIISUbuXLGGUAtcJmv6qmkYISSaTcMs4jqsdFxQEged6CCEwHpFIJJPJRNTI+OT4888/HwKKIGDf9z/0oQ999atfBcZWKpUis1SeUAyu6wI2F/4jefkJS5kIIddx9aoOk4dmgimEHMdxHZcqlOf42tZDQAigEiVJ0mc/+1nDMGoD+z8/tH5dMjD4Wo8++ujgwEClXJmenga0wbZsmN8KDZaUMYbmllMg8Ian2/N9y7LAuRYKhUKhkMtmc9ksQgjAzoNWY8BsCgIPwd3ExISu6wENqlV9cHCwNszxfT+RSHzgAx8A6cqyLIgiJvvbHWCKsGmalFLoLY5EIqqqAi0J4ufaDAceQdux/SAIC2WUUZhZ43seYgxRhiBxmP0IVVXj8fiHPvSh733ve8uWLYP08ohHN75BAsYYDw4OPvTQQ/l8HrrrOULCwvAr1IXAt0WjUUVW8vm84zi13EeoMQuC8Aoj28N5ZmFUDH2rMBFnTtmus7NTlmXf9wEsg+wZZjZAuROamhRFCcUZViMOql6UUogcQ39BA+o4DhS2Pc8DUiHGMwkhkPHA2GzatOlHP/rR3//934NHCCfY/jmy4NDrc8DP5bK59vb2TCYjimI8Hi+Xy7wgxGIx4IGUy2XomYcsszaWJoS4nuv7fjKZZJS5jgNxKVw2BDtgtIMggEkreLYvNQgC1/UEXuA4Anqm6/r09PQvf/0rmCVcu6Shubn5nHPOgdYSePH09PTQ0ND4+HipVIIRO2FMUDvuqdZ41MrA8zzLtAxdBywPSPzhUDD48oghDBKenVRRqVQg4Ein05s2bVqxYsWePXsgsfxT40feZAGjWTa5LMlLliyJx+OJRMIwDMKReDwOjvNAAdfeLAjNZFnmOQ4oA0CcCznx0Ebm+z7P8YLIo5r2PdMyEaNga6Gxf3p6+qntTw0MDtIgCEkXCCHbtq+88kpoDwfvAJMp6+vrwzGc2Wy2WCzCC8L24tr7XitgKG0Zug5JdkghrR2mx/M8x3O1IQt0hPi+D9XrZcuWXXjhhRzHPfPMM57nhdjcPBJwSKAxDfPoo49ubW1Np9OO4zBGQcCEkHK5DEOsagWMaoZ1VKvVeDyOMeE4DiMEfdlhyAOzt2bmqyly7YOFEDN0U+AFsIEAizY2NjqOMzExAbUjeKVpmqVSaePGjaIoggxkWZYkqampKZVK1dXVNTQ0JJNJGPxQKpWmp6dzudwMQWVWYLXdoUDcRAyBdXFdF4wKVE7hHzmOEwWRzELuIONoNAotuJBSxuPxU045ZfXq1Xv27IHBnEc2G5F7naQ742Ux1nW9tbVl9eo1yXQKkJ1Qg0ulEkIoEomEbKnZshmmQYARnpqcVFVVkiXMZljH4MWhmAENIJIkeb7Hkf1dRowxjuyXK6ipKIoNDQ0bNpw4PTXVu3cvpQFBmDLG83xPT8/evXvj8fi2bduO6l6STqUMw9DKFVGUeIHHCEuCGIvHkslkfX19Ip4gHDEMAzqbdV03dN11XIIxRMgYYUEQgNQAHVmA3AGnGIb3QELF8zxHCGJodqoHBo4iWHXQkM7OzvPOO88wjB07doQXOF8EDMAypTSeTG7cuLGxsRG6UWKxGLwmFHDtHF+MMQ0C0zAxwpqmlUuldCqFCeE4DnJiAExc1zVNE2waOGyAIMKPFgUBjCRMVEEIxWKxVCrV1dU1MjLS17+P40hI0d23b9/OnTtN0ywWCq2trfX19ZVKJZfL8Ry337QwhhjjeT4Wj9fV1SWTSVmWgyDQDaNULJVKJejAI4RIskw4EolGoeED7Db0QFNKdV0HOwSUNIgd9lO1CYGAKwwLYrHYueeeK8vy1q1bj2QP0OsrYIwZYzzHnX766d3d3Y7j2LYdjUbBgQHKeKCAAz/I5XKDg4PJZDKbzebz+anJSd/zIKlNJpOJZBKQZFAI0FRoWKghThCB5yFKClvLn3/+ed/3zznnnN69vYNDQ2GBCEZQlMtlRtnExITv+01NTTzPj46OapoWjUaheh34PsaYzfpaSG9SqVQiHgeasK7rpVLJ9TxRFDlM1Ihal8lAfgWWP4z8YQ4vjL2cidcwqg3iwt44mOt5yimnwMDxw425XscgC9WQmc8666wVK1bATEeo6EG5CTh4M7HlbKuh67rZbLavrw8ijhdffLG/vx/mzIZhTiKRSCQSMELSNC01EsEEhwk0xhghhgkB9q6u65DqQNjS2Nh41lln/X7btlw+D/FLyIPvHxiolMuFQmF0dDQWi3V2dlqWNTE+jhAK++dAEqimD1gSRVVRQNiSJJmGUdU0Pwgg31UUpa6uLhx6DlOyoSBhmqZt27qum6ZpOzb0f4S0Ynguw8HXJ5xwwh/+8IehoaHDkvEbIeAgCDZv3rx69WqYjAS9ftCPC4ESaHCo+qZhgD6Zptne3r53797R0dF8Pp/NZqenp23blkSRI0SW5UQyaVtWuVQKaCDLCsJovyVAM9ogy7I7W50Em7lz587W1tZ169ZtefRRwzBCoh0mmOf4qez0yPBIuVweGBiwbXvp0qUw9iuXywmCICtKbV9TiK+CdZUVJRqLplMpgrFWrQIuXa1WoTDMC3w0Gs1kMjDVJZ1Og50HVkKpVAb4PWyPqy3DBEEAAMvdd999WKMSX18Bh3XyzZs3r127FnJZGI8fChjms+wXMEO2bcPU0Gw2CwPae3p6EEKWZU1OTg4ODgZBkEql4NGORaOU0nKlDDdDkRVQMkIIGFPQeMdxAAKEaHnniy+esG7d8SuPf/DBB0PgAiOMEeY4Yjv22MR4NpstFAvTU9PJZPKoo44yDGNycpIhJCsynoOwUhaCX4wyhLESUXmOhxwdBi1jjG3LtiwLpuPDMxeLxerq6jKZTDQaVSORIAjy+XylUpkZJ6LIAi+EoBCMs7n99tsB5Z5HAg6C4Pzzz1+7di0MxxMEIZFIzNHg/bEMRqZhwJyskZGR+vr6+vr6ffv25XI5aO31PG9iYsJxnHg8zihVVTWeSFS1qqEbiqwwShVZBt4MmmmIwZzAm5YJvchAFQqCYHp6+oxNZ2CEt/1+Gz/rvClidNaL64YxOjpq6IZpmtVqta2tDYrzxUKBYKwqymynQoAJQRghjDDBmMzcekmWLcsWZSkai/ECr8hKNBqNRqNhnAi5A6TpgAcsalskimKpUCyXylqlAjga+AUYmel53m233QZRxXwRMBjAd77znatWrQJcV5KkZDLped6BJhqCVcuygLYuiqLruk1NTYwxaDDheT6VSnEcBzKGAcPJZBL6ozDGAs/7QaAqKqsBugkhCGHLNMPagCiKEBNt2rRpV09PX/8+geMP3OjDGJucmsrncoSQ6enpaDTa1dUVDoGYXe1EwkrHnPsO1NKZKWuzQFhtlQIetXBEC3RMlUqlfC5XrlRgxnU0GnUcZ2RkRNO0vXv3fv/733+Tq0kHjahrOQ+vUm1kDLC9ZDI5MjICT/Gpp566Z88eXdcbGxuBFTU2Nvb000/zPH/qqadWKhWYIgmTLCG7VSMRhFGYfsiKXK1UwNbF43FAG/bs2ROLxb74xS/u7d07MjLCES6omfMMX1Xg+IGhwfJ95XdfdHFvb28ikejq6rIsC/aNRCIRURQxRw6MPCAAhralwPc9z4fxI+EwJRgBGSJ0MCOyUChA5BWNRuOJOKBA2WwWLNnnPvc5yKEPY9LPGxBkodldnaimc/BlbNmXqw4Ek6VSqVgsEkKgHEQIaW9vBykWCoVcLpdKpXp6eurq6latWgWVc8g96uvrLcvieF5W97dEcITEYjFoZgHWtK7rdXV1L7744hlnnPG1r37tiiuvoJRhhOcUEoIgEDi+WCr95K67Vq9ZA5hiiKTC4ws4Wu0sU7hw8Dvj4+OGYciiBJ2SM2QP34fiByxjg6AaMuNoNNrW1tbd3d3Z1RmNxWzbbm5uFkXx1ltvvfvuuw933ccbNAqkdkdayH4KZsmUc6oxwNsCIo5pmgMDA+l0+tRTT33uuedc1y2Xy319+xzHXrp06fr164eGhqLR6LHHHltXX19fXz8+Pg48IcM0RElEsyRcxlgkGnEcB82CCeEm2WefffbMM8/86DUf/fo3//2g47eCIBAIp1W1r3zlK52dnYsWLQL1BaCbEMKLwpyhKmE5aHR0tFKpCDw/NDg0PjFeKBSgwwMqzaC7qqrW1dW1tLSAHWpqamppaYnGY4xS23W4gJuYmPjqV7/6n//5n0ewzOWNmvVSI9r9bNmDtbhDkQVM2ejoaCQSWbly5aJFi1zXHR0d7enp2b1799DQ0DHHHNPZ2ZlIJDZu3Lhnz57W1tZoNFpfXw9dC4Ig8ILgOI6qqvvzGYxhJC5DiBCSyWTK5XJra+vIyEhvb+8NH7vhqe1P/WH7UweXMaUcIQNDg7/4xS8AsREEAcBIQJhDElmtTSoUCoEfSKL09I6nJ8cnIGICNQWsOxaP19fVNTQ01NfXq6oK2LVhmuMT49nnsr37+np7e1966aVnnnlmevoAhu98EHBY8YVpFTzP84QTOB4hxAKKKCOzE9ZrKDszaq1pWiqdMnTDsqyyVtF1nXCkUtVGxkY93+N5fufOnX19fatXr+7u7oYFP7Is19fXw5rQdCbtui587gx+xBAvCpFY1DRNgQgcx7W0tIyPj9fX1/f19S1atOhrX/vaOeduhhHQtc0WtU/eo1u3nv/OC1RVra+vVyKqUy57gT/H12CEMUK24xq6znPck088USwV1WjE9zxBEE/YsL67u7uhoSGZSHI8xxgzDGNyYnJwaHDfvn1DQ0MjIyMTExPDw8OFQgFAVgC2ws6a+aXB8J1g8H4tlDrDisJzwVVGZ2h7giCkU+lcNvfCzp3L6fJqtTowOCjLcmNj40D/wHPPPS/L0qJFi8Cew6RhKEoCYS8Wj/NCAMuR9jMLGIKgFMK9WCwG864FQdizZ88JJ5xwyy233HTTTQeF9SmjGON9/fu2b99+8cUXw1ymP2UzKaWapiGGXtj5gm3biXgiXyy0trW97cQTYe90MpnM5XKPP/74Cy+8sHfv3r1798IMCWifn3mkaqbEHZl03yABE0Jg4g4hZGYaOkNzNuvU2mgQcDwe9zwvnU6PjIxIsrR48eLm5ubp6emJyQlRFDvb2xubmmACkq7rZ599tizLmqYlEonGxsa+vj7D0CVFsiwrZNiDMKCJplwu8zzveX4mkzEMo6urq7+/f2Ji4uqrr962bdsvf/nLgxpq+GJPPPHEWWedBa3u0JYSRsUzECbBgRsEQTA8PDw5OZlMJiuVynHHHbdixQpCSDqdtizr3nvv/dKXvrR7924YJVYbrNTu+gtQgP68FtM3QsAwA5hSCht5wyDrwHnLYV8XFM4URVl69FLHdTzfK5VKIyMj4+Pj6VS6qmmYkLq6us7OTozx9u3bt23btmnTJqBKJZPJRCJhmlbM9TDCYawbCgCwM0opTzie55PJpGPbdXV1vb29iVTyk5/85Pantmdz2bmDnmYzgr6+vkKh0N3djWb7kmuH6MCLfd/XdX1gYEAURUM3uru7160/Qdf1QqFw66233nfffYDNHUjYgE+co6zzlNGBZjlHmUzmhhtumMEWqtV0Oi1JkqZphmHEYjFBFGvrwZRSx3bAB0PjmlbVMCbT09NbtmzZsmXLwMBALpsdGx8rFAuIoebm5vXr1w8MDJRKpXQ6rapqLBYTRbFYKkH5IVywUrsbEUrrkBRFIpGqrsfj8aGhIZ4Xli5dShk9sDYX/qxpmhs2bDj22GOhQGLbtqqqYVMFvNh13F27dgHnJhaLvm3jSYyxbdu2XXnllQ888EAulwvLSm+NDv9XRjkaGhpgeB+Ug2qd4sGiaAR0DogvTNNctmwZQujBBx/csmWLYRgQtRqG8cLOnb/81a8eeuihqenpv/mbv8nlcrC1A3YzKIqiV6uu67qOQwNKXr5oDfYTg9SBget5XkdHx9TUVLlcfuc737np9NODIOAPcMZQve/p6QFn+ad6xnXDmJyaAmO7Zu1ajPEjjzzyd3/3dxMTE8AgC+lab3EBI4QQqs/UKYrCAuo5Lqqhm2OMyexWyP19/jXUV9M06+rqli1b9txzzz3xxBOA+c28BmOO43L53ONPPP7o1kcrWuX444/v7e0tFAqWZRGOSyYSnuPZpuV7vu95EM3VPliQQcFnqarKcVw6neY5Lp/NJWLxaz5yTUtzs1+zGq32uvr7+3VdD6HHObtjGGPjE+Ou5zKMlq84Lp5MvLBz58c+9jHDMMCM1YI86IDpm6+tyMnr7YCBmgpON2T8znhEhMnB8uBwQJpt2w0NDc/seOaun/1sDgM5HLBVKBZ/u+W39957XzKRiMfjY2Nj5XLZtqxkKsXzPGBGcE9DoDTckwueGO51KpVyXbe5qQlC2XXr1v3t+//2T13X5OQkrAYL2bu1br5arU5NTTHGWltbu7q6isXi1772NdDd16nD7E0TMOjN0qVL4eKBRQWkCGDAz2W9I4YwImFLj+dVq9Vf/upXsHf0oMaQ47h8Lv+b3/zmD089deyxx+bzebj7EVVNpVLAIQE4gtKAzkLN8FYQ+sFfYSeqJMuRSATo0xdccMGm006v7YQIH1lN06DEC7DrHG+ay+WKxaKqqqtXr/Y87xe/+MX999//+vUPvskajDFevny573qQTsyUBWd7gukcZ8wQwRhhDO4NchutUoEixIFGLJx2WSwV77vvPpjXOzw8DJ64rr4eCm2wH5YxFDYIwSdCsT2UcSKRsG07k8kADySTyVx22WWLFy+eI+OQwws8S+CChd/H930g+i9dujQajfb39996661v1sKG11fAGGM/COrSmaVLl8LtCCezwJg7mOg7NyWoGbeDEIKFcq/6GHGEDAwO3Hnnnel0ulgsjo6OwoYQUGJoLGB0fxVhhtPDkUgkAi2vwN8DvBCGL7muu3jx4ksuuaQWZ4Yfh6KebdtTU1MvG0+AsaZpQ0ND6XS6o6PDsqzvfOc7k5OTfyZ5ff4KmCG29Jhj2tvb/SAIewwBLgAECuGXl1ExQowFs6RRjucYQpNTU6+aTlDGCCa/2/a7xx9/vKm5aXBwsFAoBL7f2NjIKDUt07Ztz3PRy4ZUY8aYoiqCKIRDFdPpdJgrgw0/Yd26zeee+7LOM4xd152cnIxGox3tHS+bzkHIxMTE+Pj4kiVLBEHYvn37T3/60yOmNL8FBIwQetuJJ/KiwCgFhj7ki2CuAR8Oq8Uz+osxZZRhRBETRNFxnVK5dEigN0aO6979i3tMy/KoPzo2allWLB5XFKWqaY7juJ7HEKtFEqADTI1EfBpQzBhGHM9HIhHorAHCdiqdvviii8BQz5DUCYcQGhsZxQwpsiJwPDAj4Qno7e2FpbelUukrX/nKIc5hfEsKGOLkU087DdXMcOY4DhHs+z6gxH8KhMOzbtj3fU3TXvUehe22Q0NDd999dzKRHB0ZrVarBONMXZ1tO4Zh2JYd+AGq2REK4CVMYoD/YpTComLP86B6EVHV9vb297///ftDZcQgUzIMo1wuUcbA5cMErqGhoWXLlsmy/J3vfOfJJ5+EbBu9eYe8fupLKW1ublq1ciX1AwivAKAHDQZOxStZXUpDytIh5mOQtzz66KPDI8OY4InxCcd1k8mkIAiapnm+Z9s2zEkMx2TC9wGtBR/BcRxM64bWNEmWZVk+6aSTTjrppP2jKBHatWsXANqObQO8hRB64YUXGhsbjz766H379v3Hf/zHzAClN3Xb7OslYLBXq1auamhssCwLKncz4xzorIkGjjHBcyCtMPeABQ+HXgQFs2/b9q9//etkMjU9PV0qFhlj9fX14TLggM5McA/1GFhBoigGNMAIhx37rusmk0lojVRV9ZJLLoGWc4wwh8no2OiTTz4JW5Pr6+tjsdj09HRPT8+qVatSqdRXvvKVQqFwWPPV3koCDrtaN23aBG0mruuqigpsQsYowJC8IMwmwy/bBh5uzAB2x2F9NMj46ad3DAz0+74/Pj4OtD1RFLVKBZp0DwoYRaPRIAjC1b+CIAD3r6mpSZIkSZKOOeaYd114IaWUAySO0m9/+9ulYmnv3r2QFv/4xz+ur69fvnz5/fff//Of//x1GqoyLwQMsFE6nT5n82bHcUzLpIyJkhjOoQQBC4KADmjRBzMLvc+18NPhuX9Kf/7zuwMajI6OAo8znU5rWjUIAt/z2WxdC9XgYqIoypI805wyS0KG9QTpdBr4GxddfPGyZcsc30MYCTz/1B+33//A/Yqqbtu27Qc/+EF7e/u73/3u3t7e66677o2ZBf1majBj7Oyzz156zFLLti3bFiXRpwEn8AgjYInCFodaFkCoWOB9YeQM3OhDn9UZRk/PPf/czp07dV0vFooY44aGBoKxUdUD33dtBzGGKA1qMGFAp4OAhjtLw6II7G+TJKmxsfHDH/4wz/MIz3Qm/utXv/Jf//Nfra2tZ511Vnd395133nneeeeNj4+HcPpfrAZjjC+77DKgpcE+gyAIBEFEs0PcISGmB+PdhcxL8NwwEeCwondItX95332u646MjliWBevHYOm0YZoQYtGatVwze2EkMWz0hgtxbBuUGBqlNm3atHnzZsBGKKU8z//4Rz9+5zvf+b73ve/yyy9///vf39fX9+Ymvq+7gEFsK1euPP300y3LghYEaLciBCOGgEoIpaEwfTxwRTqYaJ7nod30cJ8wgeNf3NWzd+/eUqkEe1taWls9z9N1PQzcDsQOI5FouPQW5qc4ruv7fiaTCdsDP/KRj8RiMfAd8A3L5fL27dt3796NZvc3oHlzXmMBh5SMD3zgA7FYDMZVJhKJcMg/NC6EXZFhwyR++QELCS9oaGhAhzySdX8HJkaMsW2/3+Y4ztDQkGVZiURClmVgstm2DX1QtUOhEUKCJEKzGkJIFEUghED/OPAUOI5bsWLFe9/73jCNBm2G5gwIGt5cZOP1FTDYxmOOOebyyy+HBnjgx4Tgn+M6MNUAmnphpuGcOwL/DmQMnueBHHO4B/ajPvfccxMTE0BF5jmurq5O0zRo/zqonjHKwGCA+weZgcbDBjXoT7z22ms7OjogVqit3qP5d15rAWPCGPs/11+fTqfLs/3dsIQFTK5pmEAqDgeLkJcXemfQIkoFXojH4gTjo5YchY6IeEYIdj3vyT/8AWNcKBQ8z0skErBJwvM8ACjQ3IFOjBP4SDTiQ8o0y5u0LQsjFItGaRAEvt/U2HTD/70BBlzXBnd/4QLmOc4P/OOOXX7llVdahslhLpFIAJoD4vRcF3oCIISGnPXAjVcEYUYZwTgWjXqOd+yyZSED5BCjaLjZ0Cf4x6f/WCgVy1qlqlcVRclkMrquO45jOw4hGIx0CHpALUuNRAjPub6HOcITTuR4RpnnerFoDFpMTcN490UXv23DiZ7vz5HxfJP0azzxnTF2zbXXxOJxXdfViBqLxaDID0Gp7TiapkHXbNiNjw4QWxhdq6rquE5Xd3dzc/MRrOsEN1koFJ5//nnHcbSK5nleW1ub53mGaXie5wcBYohRWpuhYYQJIbFI1Pd8SNPxbEjPGIsn4rP1K3rVVVfxhzkt/i0sYNgXvWL5cZe/53KtXAGAN0w/4N7Zlg2YLWCWs2Pd8YFvBe5NURTfD9Kp1KpVq44MNICP2LFjh6ZpVV03DQNWvupVHaw0nc2G94+9xIgxJslSCGaFwbZt27IkQ02sWq1GIpGuzq7gjVoU+2YKOOw7+tSnPpVKparVKnhZGBEIjEboxw0XvBJCwjUGc4QXIp2iKIqiwPHcxo0b5yzwPERbDbIZGBjI5XKObftBgDBqbm6GXBwS4lqCYxhUw2YPSqkfBLWsD4gQoT/RMIzGxkYyD+Cq113AYMHeftLGiy66qFgsEkygdxtwKISx67qGYcDKFSC1cxwXUHpQ68YRjpvd8huLxTRNe/s73g6LL45AjzmOKxaLY2NjtmMHQaDrRlNTk6IopmHAZDXYqeAH/pzKD7SWB74XijxswwEu9Lp1644++uh0Mn1QuOYvR8BhlPTxT3xCVpWABpFYxA8Cb3bCJ2PMMk2tUnEdB0YQwqAMiGkO8p14wgk8vLWsyJWKdtSSo84+++zaMPuQvhhCGCHQML1aDYLAdRxApjKZjG4YgedrmkaDAFHGAhqmxWGqJklSKp0BVCSEZcB3FAqFo446avPmzZ1dnXgeKzH5c+QaFgaCIDjttNPOPe9c0zSjsRjH867nyooMk1B817MMq1Ku+J4PDiych18LNexfrsNxoiRRxBBGiJCABpIkbd68OZPJzFlP+orShfht5sWu4yKGbFhex1h9fb3neY7juLZT1ao8x3OEIwjT2dpG+BGiIECVMOxBwhgrigLk+01nbDr55JNf1qT6l6fBUIr57Gc/i2Y7kcLNwYghSqllWRWtAgOLamfqvMIBGITjOMSYJEmVSmXjxo0nn3xy7dqDQ9bjcEwHgqHQvu8nUylYLUwpBSI0NMbRAyALeOBi8Th859BVJ5PJcrkcj8UvvPBCIH7/BQoYws4gCN773veefPLJhUIB1kHDM04pRYz5vg+zoiA7mvHKc+ZMHfC2PM+HdNRIJFIqlRKJxKWXXgog8OFaGoQQbLoDqixiTOD5ZDIJ3wpGsgVBMFNGrEmLZ358drs1fHNo94beuKnJqbVr15555pmQKfylCRhCj1QqdfPNNwMr1jRN13Ujqgp8K0opTHKzLAvi6nCkM4D1vu8HNKi1z6ELBEseNhbrun766aefdNJJh5wQM4YYQwwoHK2trbDlHSQUQmyO40iSBNPwCOHCPdVsziY6xmDlCgCu8B0kSTJMgzF28cUXd3V1zU8r/WcJGBCJD37wg0uWLMnlclA7EgRBmB3N63ke7OAGwixUkACR94PA930/8Glw8Ioh8ChAVyKRSLFUSiQSV1555eEOT6aURiORjo4Oz/Ng8iU8TzDFFASMECqXy7Bv8RUa4wghoiCGXWsQaefz+VWrVm3evPlNJD+/LgIGUbW0tNxwww2WZVmWBVPYoQoEeL1hGOVyGVhz4YAO2MPiex6l1HU9exYTxgfgujDGMhKJ0IBS38/n8mds2nTaqaeGGOerel+OcAzj4447DmYBwJxI0GAI96AWJAiC4zi6oYN+1zZ0M4xmfsHUXzITH4SrdDzfFwThXe96F2zxObKhv/NUwIyx6667rqmpyTTNWCwG0FUYQDmOo1U1WH4QhicwHxbaSTzP832vVCpB/FVbbwhDZUVRREEUeJ4jXLFQUBTlo9d+VJWVWjzkFSTMEQ4xdsm7LwE3DJMhKKUIY3gcZzd4CDArw/f2r+qeWx3CGGEMA1xAxjCtWhJFwzCOO+64jRs3/uX4YOj16O7uvuqqqzRNkyQpkUjABDkQD6ivoRuGYYDHhbTENE2YIgYlHYA6dF2vVqu1UxBCheZ5XpJEoAzwPD89NX3KKadsPnfzodTmCCGO7554woazzz4b2paAQitJEkMMMDXwF9CBbtu267kcz4crjf+UyQUsneM4aP2GwU1nn332foD9rS5gULjrr7++vr4+nK0Ojg3uC/R7GboBfUFAZ5wz2A2WfUNxCbz1gbwOxpiiqjCZWVVV27Y1Tbvxxhuho/wVbuXMz8ryp27+VNhQBPQ5SZYD1ysWi+HuKlBHjLHrutxsfbrWVh8IAAiiCImcJEmCINi2fdJJJy1dujTkqLyFBQweqKOj44orroCoClbmwAT0cMi6ZVm2Y4fT7GFYNPw1HH+nyArcHSBOwF4V9PIaLUwcVSMRUJfp6enjVxx/7bXXvvKtJIQElF56yaUrV66Egb6KosRiMY7jCEdczwMWQDgmB3wnELKA7AHIxkFkDKOfZidNziCaQdDe3v72t799viXERyhghNCll15aV1cHo+c83w+7MeHZnxGn74MeeJ4HAVcul5uamsrn8/l8PpfLwfZtqCQ6rus4jmEaUMPZLzyMw71UsGJ0cmrq2muvbW9v/1NKDLzlZCLxvve9b2JiAmbjNzc3S6LE8zwLmKZp5XIZHjKI10CDLctyXAeqgRAnvsKKpHCYONS+BEFYvXr1W17AkMUSQs7YtIkx5thOOpniMBE4foawjonACzQIbMuCxAlSZNADSIvL5XKhUBgbGxsYGBgcGKyUK4HnB54f+IFtWJZpurbjOi6isx1pCBGMVVWNRCKJRKJcLqXT6b/9278N6Y9zYA3CEcbY+eedDyWKeDze0NAQjUZFWcQYG4aey+V0XYeZvrUbr2zLNqoGoozV/goodLVihjDCDDEGGDchmCOIYLhAyLbR7DaueXKOZIwSjBBrX9yOEUYMyapiG+bo6Cgvik2NjYZhOI6ja7pjOxwhkUgEEiFCSH19PSTHaJYc77quoeuWaYqimEqm0pk0FBkZZZIkUUGAfuKwaRhsbEWrjI2NXXzxxV/+8pehfjdXwxhCCG3atMkwjHQ6DQBFJBrFmNiWNTU1BYsZoH8QuL0Q9Nm2PTE+zhGiyDLhOMwQDQKEMUGIodmxwaF+khkcPrTzkCLOq2z4COdkYYIJRxBGruvs7tlVrVaz2Ww4Xhck0dzcDEumoEQIW5LCewqOORaLwTh2wzCmpqcqVS2dSqmqCvELaIaiKJjMjNnmBUFV1UWLFg+PDDc3Ny9btuz555+fgzCAjVFVta21rVqtApkSMmDPdWHdRy6Xgxl3vu/DIH14Ll3X1TSNMRadPYIgIELYrFIS0NoZ+WKe56EXxrIsuKL5liYdiYB5ntereu/e3s6urvr6el3Xc7lcJpPRNC2fzwMQn0qlGhsbGxoaKpUKALnpdLpcLkNbA2ALoDHS7AmCwDTNyclJjuNgKVW4X5vjeQK7Z2ZwEtdzPU3TMpnMgT5vtouXCKIQi8UkSVIUJRqLObZdLpfHx8enpqZs21YUxXGccrkMLCLwJiH6nUgkNE2D/AeCu/0DdWabJ8LKB0QYjuMUi8UwCH2rChh0JQiC2/73f0877TRN0xobG0E/JEmamJjo7++fnp4GULq5ubmhocEwDIQQLCUxZ0kUMAoWdhiADqmqmslkfN+HibHVahUWgCUSCY4QjudjsZgsy319fYqqRmPRbDYL20QPsmWaEMM0q9Xq8uXL4Z15gTcNY2BgYGRkBHa/ViqVcFMH0GPDeWy6ruu6DjBIyBIEzqwgCBjt51EDxwOgbErprl275luQxR2ZDyaE7Nmzh2ByzjnnAFsDoPxMJtPc1NTY1BSJRDRNGx4eHhsbq1ar5XIZ8ihFURKJRDyRiEaj0E4C4+mgEwncM6wmgSIrVBjVSARmnxeLxVKxKMmyIAq/eeg3P/vZz+aMIsOz42uDIIhFY5e+5zLHtl3XHRoa8n1/7969+XzeNIHNYUBnfrgPRJIk0F3gClqWBVkQAHBh/ub5M+NlA0pd192zZw8sGnAc5+tf//rIyMhhbUV5vc+RP2sc4QIaXHH55TfedNPixYsD32cMeZ6r64bne4qiRCPRwPc1TatUKtVqFUItVVXrGxri8biqKKD3PM8zhHzPg811Fa1iWdZMeCsIoiBCz4jruoVCHqYNKqpSKBSuvvrqsbExNDsTaU4PKmJMVSMP/+Y3y5cvHxkZefrppz3PO/roo3fv3m0YBsRuhmHAtCzYRgbL1SBdjkajsM0K1miEpW54dGRFSadSwPaanJo8ZtmyWCz2+9///pJLLplvDPgjFzAMwvF9HzainnHmmRvWr29ra4O4A2rpLKAwowpSzGq16s7uLYD7BbcvEo3GolHYXUUICRCjQTDTFUJI4PuwJMwwDFVVEUL9/f233HJLT09PbQ/uXOYeIX4QHL/i+HvuvhtWdoyNjWGMm5ubYd0HvFUulwsrmBAfANwG3xPm5EIkCPOlYaldJBqFavfU1FQQBKlM2nXdK664Ytu2bfOkLfg1EHBIfAQRIoQaGhq6u7uXLVvW1dXV1tbW0dGRSaWhShhW+MNNjeB9w+0WnufNrGakVJIlCLZh059hGBDWJpPJfD7/2GOPffe7381ms8Drm/N9XlZK4ojn+6tWrvyPW/+ju7s7XFWdSqXa2toAQbNtO5vNBkEAxjnk8/q+H+6jhpJlNBpNp9PgJgJK6zIZWEqeyWTUaOSrX/3q1772tSMYuT/fBYxmG87CBLc22I5HY5lMJhaLJRKJlpaWdCYTjUTC1V+wojNEd0HqlmUhgmFiJwzlhQ1Lw8PDO3fufPbZZ6H79lUVBQj1HMd7gVeXqfv85z73nve8xzTNnp6eqampSCTS1taWTCYBgQLvEAJSIe8TbA9ExYDNwXQRRVEgsGhubq6vq//3W7/xL//yL/NNd18zAb/MMM4ObpxBcQNK0cHDDVmSJFECcCoajUI+M4ODEgwDJsM9YdlsForKYVvpq3aIgIDZbEMNQ2jTaadfc+21G9avxxiPjI7279tXLBbj8XhLSwtsUIBcCCI7sDphrzDhOBoEpXK5Ui6XSiXLsuAxzefz//Ot/7nzJz8BYHUe9p+9lgIO2TZhyQwzFC7VnNF1TEJmpOd77HD8/f7ukppl368s4BCWEXjBdh2E0OqVq6644orTTz+9vr4+XyhMTkxks1nI08CiAKIOjykE9r7n6aZR1aqe57W2tra1tWUymWKx+PAjj3z3u9+dmJzZ3jw/+8/ezIxtBjee2SOJawv+cwb0/pn4H4zT43gOI+T5PkIoGomuXLXyHe94x4YNG7q6uiRJch0XFhkVCgWtqmGERVHkBR4hpMhyPJFQZMX3PcM09/X1Pfa73/1+2++ns9PgiY5gGcpfhYDnWII5HaSvOahbO+69NlyA1QDd3d3d3d3pdDoM5sPqCKxCHR0d3bt37569e/SqHlaT5m1b8DwS8Jv1VIU7Uw5XQuH4jnneV/hXLeADhR0SwQ7kzOIDOoAXbtrCWTgLZ+EsnIWzcBbOwlk4C2fhLJyFs3AWzsJZOAtn4SychbNwFs7CWTgLZ+EsnIWzcBbOwjni8/8BQTXrHTsblLQAAAAASUVORK5CYII=]=]
local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64LUT = {}
for i = 1, #B64CHARS do B64LUT[string.byte(B64CHARS, i)] = i - 1 end
local function b64decode(s)
	local out, n, buf, bits = {}, 0, 0, 0
	for i = 1, #s do
		local v = B64LUT[string.byte(s, i)]
		if v then
			buf = buf * 64 + v; bits += 6
			if bits >= 8 then
				bits -= 8
				local p = 2 ^ bits
				local byte = math.floor(buf / p)
				buf = buf % p
				n += 1; out[n] = string.char(byte)
			end
		end
	end
	return table.concat(out)
end
function Library._loadDefaultLogo()
	local gca = getcustomasset or getsynasset
	if not (writefile and gca) then return nil end
	local ok, res = pcall(function()
		writefile("KochiUI_logo_v3.png", b64decode(LOGO_B64))
		return gca("KochiUI_logo_v3.png")
	end)
	if ok and res and res ~= "" then return res end
	return nil -- fallback: huruf pertama Title
end

function Library:CreateWindow(opt)
	opt = opt or {}
	local Window = { Tabs = {}, Active = nil }
	local lp = Players.LocalPlayer

	local gui = New("ScreenGui", { Name = opt.Name or "KochiUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	gui.Parent = GetParent()
	Window.Gui = gui

	-- deteksi layar HP / Android otomatis (auto-fit tanpa kepotong)
	local function getViewport()
		local cam = workspace.CurrentCamera
		if cam and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then return cam.ViewportSize end
		if gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then return gui.AbsoluteSize end
		return Vector2.new(1280, 720)
	end
	local vp0 = getViewport()
	local isMobile = (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) or vp0.X <= 860 or vp0.Y <= 500
	Window.IsMobile = isMobile

	local notifW = isMobile and 210 or 260
	notifyHolder = New("Frame", { Size = UDim2.new(0, notifW, 1, -20), Position = UDim2.new(1, -(notifW + 10), 0, 10), BackgroundTransparency = 1, Parent = gui }, {
		New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local reqSize = opt.Size or UDim2.fromOffset(800, 520)
	local function calcWinSize(vp)
		local w, h = reqSize.X.Offset, reqSize.Y.Offset
		if isMobile or vp.X < w + 24 or vp.Y < h + 24 then
			w = math.clamp(math.floor(vp.X * 0.88), 320, math.min(w, math.max(320, vp.X - 20)))
			h = math.clamp(math.floor(vp.Y * 0.84), 240, math.min(h, math.max(240, vp.Y - 20)))
		end
		return UDim2.fromOffset(w, h)
	end
	local size = calcWinSize(vp0)
	local main = New("Frame", {
		Size = size, Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
		BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = opt.Transparency or Theme.WindowAlpha, ClipsDescendants = true, Parent = gui,
	}, { Corner(12), Stroke() })
	Window.Main = main
	-- jaga ukuran tetap pas kalau layar HP dirotasi / di-resize
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		local vp = getViewport()
		if vp.X <= 0 or vp.Y <= 0 then return end
		local mw, mh = main.AbsoluteSize.X, main.AbsoluteSize.Y
		if mw > vp.X - 12 or mh > vp.Y - 12 then
			local ns = calcWinSize(vp)
			main.Size = ns
			main.Position = UDim2.new(0.5, -ns.X.Offset / 2, 0.5, -ns.Y.Offset / 2)
		end
	end)
	-- background glossy: grafit gelap -> hitam, ada highlight perak di pojok kiri atas
	New("UIGradient", { Rotation = 32, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C(108, 110, 124)), ColorSequenceKeypoint.new(0.16, C(54, 55, 63)), ColorSequenceKeypoint.new(0.38, C(20, 20, 24)),
		ColorSequenceKeypoint.new(0.58, C(36, 36, 42)), ColorSequenceKeypoint.new(0.8, C(11, 11, 13)), ColorSequenceKeypoint.new(1, C(3, 3, 4)),
	}), Parent = main })
	-- 1 layer efek (glow pojok kiri atas + pita cahaya halus). Lite = true -> efek dimatiin biar paling ringan
	local lite = opt.Lite == true
	if not lite then
		local fx = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = 0, BorderSizePixel = 0, Parent = main }, { Corner(12) })
		New("UIGradient", { Rotation = 45, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.2, 0.94), NumberSequenceKeypoint.new(0.38, 1), NumberSequenceKeypoint.new(0.5, 0.96),
			NumberSequenceKeypoint.new(0.56, 0.92), NumberSequenceKeypoint.new(0.62, 0.96), NumberSequenceKeypoint.new(0.72, 1), NumberSequenceKeypoint.new(0.8, 0.985), NumberSequenceKeypoint.new(0.86, 1), NumberSequenceKeypoint.new(1, 1),
		}), Parent = fx })
		-- garis highlight tipis di tepi atas
		New("Frame", { Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 0), BackgroundColor3 = C(255, 255, 255), BorderSizePixel = 0, ZIndex = 5, Parent = main }, {
			New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0.7), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(0.75, 0.8), NumberSequenceKeypoint.new(1, 1) }) }),
		})
	end
	-- border kaca: terang di kiri atas, gelap di kanan bawah (Lite: border polos)
	local mainStroke = main:FindFirstChildOfClass("UIStroke")
	if mainStroke and not lite then
		mainStroke.Color = C(255, 255, 255); mainStroke.Thickness = 1.2
		New("UIGradient", { Rotation = 45, Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C(190, 192, 205)), ColorSequenceKeypoint.new(0.3, C(70, 71, 80)), ColorSequenceKeypoint.new(0.6, C(8, 8, 10)), ColorSequenceKeypoint.new(1, C(60, 60, 68)),
		}), Parent = mainStroke })
	end
	if opt.Background then
		New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = opt.Background, ImageTransparency = opt.BackgroundImageTransparency or 0.75, ScaleType = Enum.ScaleType.Crop, Parent = main }, { Corner(12) })
	end

	-- sidebar (lebih ramping di HP & bisa di-hide lewat tombol menu)
	local sbW = isMobile and 126 or 158
	local sbAlpha = opt.SidebarTransparency or 0
	local sidebar = New("Frame", { Size = UDim2.new(0, sbW, 1, 0), BackgroundColor3 = Theme.Sidebar, BackgroundTransparency = sbAlpha, BorderSizePixel = 0, ClipsDescendants = true, Parent = main }, { Corner(12) })
	New("Frame", { Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -20, 0, 0), BackgroundColor3 = Theme.Sidebar, BackgroundTransparency = sbAlpha, BorderSizePixel = 0, Parent = sidebar })
	New("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = sidebar })

	local head = New("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Parent = sidebar })
	local logoSrc = opt.Logo
	if logoSrc == nil then logoSrc = Library._loadDefaultLogo() end -- opt.Logo = false -> pakai huruf
	local logo = New(logoSrc and "ImageLabel" or "Frame", { Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12, 14), BackgroundColor3 = Theme.Hover, Parent = head }, { Corner(8) })
	if logoSrc then logo.Image = logoSrc; logo.ScaleType = Enum.ScaleType.Fit else
		Label({ Text = string.upper(string.sub(opt.Title or "M", 1, 1)), FontFace = BOLD, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = logo })
	end
	Label({ Text = opt.Title or "KochiUI", FontFace = BOLD, TextSize = 13, Position = UDim2.fromOffset(48, 10), Size = UDim2.new(1, -56, 0, 18), Parent = head })
	Label({ Text = opt.Subtitle or "", FontFace = REG, TextColor3 = Theme.SubText, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(48, 28), Size = UDim2.new(1, -56, 0, 14), Parent = head })

	local nav = New("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -116), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = sidebar,
	}, { New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }), Pad(8, 0, 8, 0) })

	-- footer (headshot + nama + role + fps)
	local foot = New("Frame", { Size = UDim2.new(1, 0, 0, 56), Position = UDim2.new(0, 0, 1, -56), BackgroundTransparency = 1, Parent = sidebar })
	New("Frame", { Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 0), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = foot })
	local fav = New("ImageLabel", { Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12, 14), BackgroundColor3 = Theme.Hover, Parent = foot }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	if lp then
		task.spawn(function()
			local ok, img = pcall(function() return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
			if ok and img then fav.Image = img end
		end)
	end
	Label({ Text = opt.FooterName or (lp and lp.Name) or "Player", TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(48, 14), Size = UDim2.new(1, -56, 0, 15), Parent = foot })
	local fps = Label({ RichText = true, FontFace = REG, TextColor3 = Theme.SubText, TextSize = 11, Position = UDim2.fromOffset(48, 30), Size = UDim2.new(1, -56, 0, 14), Parent = foot })
	local function setFps(n)
		local role = opt.Footer or "Member"
		local col = (opt.RoleColor or Theme.Gold):ToHex()
		fps.Text = string.format('<font color="#%s"><b>%s</b></font>  ·  %d FPS', col, role, n)
	end
	setFps(60)
	do
		local frames, acc = 0, 0
		local conn = RunService.Heartbeat:Connect(function(dt)
			frames += 1; acc += dt
			if acc >= 1 then
				local n = math.floor(frames / acc + 0.5)
				frames, acc = 0, 0
				Window._fps = n
				if main.Visible then setFps(n) end -- teks cuma diupdate kalau kelihatan
				if Window._hud and Window._hud.Visible and Window._overlayUpdate then Window._overlayUpdate(n) end
			end
		end)
		gui.Destroying:Connect(function() conn:Disconnect() end)
	end

	-- content / topbar
	local topH = isMobile and 42 or 50
	local content = New("Frame", { Position = UDim2.fromOffset(sbW, 0), Size = UDim2.new(1, -sbW, 1, 0), BackgroundTransparency = 1, Parent = main })
	local top = New("Frame", { Size = UDim2.new(1, 0, 0, topH), BackgroundTransparency = 1, Parent = content })
	New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = top })
	MakeDraggable(top, main)

	local sbOpen = true
	local function setSidebarOpen(v)
		sbOpen = v
		local w = v and sbW or 0
		Tween(sidebar, { Size = UDim2.new(0, w, 1, 0) }, 0.18)
		Tween(content, { Position = UDim2.fromOffset(w, 0), Size = UDim2.new(1, -w, 1, 0) }, 0.18)
	end
	function Window:ToggleSidebar() setSidebarOpen(not sbOpen) end

	-- resize manual: tarik pojok kanan-bawah (atau pinggir kanan / bawah) -----
	local minSize = opt.MinSize or (isMobile and Vector2.new(300, 220) or Vector2.new(520, 320))
	local maxSize = opt.MaxSize or Vector2.new(1200, 800)
	local function MakeResizer(handle, fx, fy)
		handle.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				local startMouse, startSize = i.Position, main.AbsoluteSize
				local moveConn, endConn
				moveConn = UserInputService.InputChanged:Connect(function(m)
					if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
						local d = m.Position - startMouse
						local screen = gui.AbsoluteSize
						local w = math.clamp(startSize.X + d.X * fx, minSize.X, math.min(maxSize.X, screen.X))
						local h = math.clamp(startSize.Y + d.Y * fy, minSize.Y, math.min(maxSize.Y, screen.Y))
						main.Size = UDim2.fromOffset(w, h)
					end
				end)
				endConn = i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End then moveConn:Disconnect(); endConn:Disconnect() end
				end)
			end
		end)
	end
	local gripCorner = New("Frame", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, ZIndex = 50, Parent = main })
	Line(gripCorner, 13, 13, 9, -45, Theme.SubText, 1.4)
	Line(gripCorner, 13, 9, 5, -45, Theme.SubText, 1.4)
	MakeResizer(gripCorner, 1, 1)
	local edgeR = New("Frame", { Size = UDim2.new(0, 6, 1, -28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Active = true, ZIndex = 49, Parent = main })
	MakeResizer(edgeR, 1, 0)
	local edgeB = New("Frame", { Size = UDim2.new(1, -28, 0, 6), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, 0), BackgroundTransparency = 1, Active = true, ZIndex = 49, Parent = main })
	MakeResizer(edgeB, 0, 1)

	local showMenuBtn = isMobile or opt.SidebarToggle == true
	if showMenuBtn then
		local mb = New("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Parent = top })
		local mic = DrawIcon("menu", Theme.SubText); mic.AnchorPoint = Vector2.new(0.5, 0.5); mic.Position = UDim2.fromScale(0.5, 0.5); mic.Parent = mb
		mb.MouseEnter:Connect(function() Recolor(mic, Theme.Text) end)
		mb.MouseLeave:Connect(function() Recolor(mic, Theme.SubText) end)
		mb.MouseButton1Click:Connect(function() setSidebarOpen(not sbOpen) end)
	end
	local pageTitle = Label({ Text = "Home", FontFace = BOLD, TextSize = isMobile and 14 or 15, Position = UDim2.fromOffset(showMenuBtn and 42 or 16, 0), Size = UDim2.new(0, isMobile and 110 or 140, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })

	local function iconBtn(name, xOff, cb)
		local hitSz = isMobile and 32 or 24
		local b = New("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(hitSz, hitSz), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Parent = top })
		local ic = DrawIcon(name, Theme.SubText); ic.AnchorPoint = Vector2.new(0.5, 0.5); ic.Position = UDim2.fromScale(0.5, 0.5); ic.Parent = b
		b.MouseEnter:Connect(function() Recolor(ic, Theme.Text) end)
		b.MouseLeave:Connect(function() Recolor(ic, Theme.SubText) end)
		b.MouseButton1Click:Connect(cb)
	end
	iconBtn("x", -23, function() gui:Destroy() end)
	iconBtn("minus", -56, function() Window._setMain(false) end)
	iconBtn("bell", -91, function() Library:Notify({ Title = "Notifications", Content = "Tidak ada notifikasi baru." }) end)

	local sbox = New("Frame", { Size = UDim2.fromOffset(152, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -110, 0.5, 0), BackgroundColor3 = Theme.Element, BackgroundTransparency = 0.2, Parent = top }, { Corner(8), Stroke() })
	sbox.Visible = false -- kolom search disembunyiin
	local sic = DrawIcon("search", Theme.SubText); sic.Position = UDim2.fromOffset(10, 7); sic.Parent = sbox
	local searchBox = New("TextBox", {
		PlaceholderText = opt.SearchText or "Search", PlaceholderColor3 = Theme.SubText, Text = "", ClearTextOnFocus = false, FontFace = SEMI, TextSize = 12,
		TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0), Parent = sbox,
	})

	local cluster = New("Frame", { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -110, 0.5, 0), BackgroundTransparency = 1, Parent = top },
		{ New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local function pill(order, bg, stroke)
		local f = New("Frame", { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = bg, BackgroundTransparency = stroke and 0.2 or 0, LayoutOrder = order, Parent = cluster },
			{ Corner(8), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }), Pad(10, 0, 10, 0) })
		if stroke then Stroke().Parent = f end
		return f
	end
	local statusPill = pill(1, Theme.Element, true)
	local sd = Dot(statusPill, Theme.Green); sd.LayoutOrder = 1
	local statusLbl = Label({ Text = opt.Status or "online", TextColor3 = Theme.Green, TextSize = 12, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = statusPill })
	local lang = pill(2, Theme.Accent); lang.Visible = false -- tombol bahasa (EN) disembunyiin
	local gl = DrawIcon("globe", C(255, 255, 255)); gl.LayoutOrder = 1; gl.Parent = lang
	Label({ Text = opt.Lang or "EN", FontFace = BOLD, TextSize = 12, TextColor3 = C(255, 255, 255), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = lang })

	local pages = New("Frame", { Position = UDim2.fromOffset(0, topH + 1), Size = UDim2.new(1, 0, 1, -(topH + 1)), BackgroundTransparency = 1, Parent = content })

	function Window:SetStatus(t) statusLbl.Text = t end
	function Window:SetFooter(t) opt.Footer = t end
	function Window:Toggle() Window._setMain(not main.Visible) end
	function Window:Destroy() gui:Destroy() end

	-- overlay HUD (FPS / ping / teks) : tetap tampil walau menu di-hide
	local Stats = game:GetService("Stats")
	local hud = New("Frame", { Size = UDim2.new(0, 0, 0, isMobile and 32 or 36), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.1, Visible = false, Parent = gui },
		{ Corner(12), Stroke(), Pad(isMobile and 12 or 16, 0, isMobile and 14 or 18, 0), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local hudLogo = New(logoSrc and "ImageLabel" or "Frame", { Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Theme.Hover, BackgroundTransparency = logoSrc and 1 or 0, LayoutOrder = 1, Parent = hud }, { Corner(6) })
	if logoSrc then hudLogo.Image = logoSrc; hudLogo.ScaleType = Enum.ScaleType.Fit else
		Label({ Text = string.upper(string.sub(opt.Title or "M", 1, 1)), FontFace = BOLD, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = hudLogo })
	end
	local hcol = New("Frame", { Size = UDim2.new(0, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 2, Parent = hud },
		{ New("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local hudStat = Label({ RichText = true, TextSize = 15, Size = UDim2.new(0, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Parent = hcol })
	local hudText = Label({ RichText = true, Text = "", FontFace = REG, TextSize = 10, TextColor3 = Theme.SubText, Size = UDim2.new(0, 0, 0, 12), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Visible = false, Parent = hcol })
	MakeDraggable(hud, hud)
	-- klik HUD (tanpa geser) -> buka menu lagi
	hud.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local startPos = UserInputService:GetMouseLocation()
			local moved = false
			local mv = UserInputService.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					if (UserInputService:GetMouseLocation() - startPos).Magnitude > 6 then moved = true end
				end
			end)
			local conn
			conn = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					conn:Disconnect(); mv:Disconnect()
					if not moved and Window._setMain then Window._setMain(true) end
				end
			end)
		end
	end)
	local function getPing()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		if ok and v then return math.floor(v + 0.5) end
		if lp then
			local ok2, pg = pcall(function() return lp:GetNetworkPing() * 1000 end)
			if ok2 and pg then return math.floor(pg + 0.5) end
		end
		return 0
	end
	local function hex(c) return "#" .. c:ToHex() end
	Window._overlayUpdate = function(fpsN)
		local fc = fpsN >= 55 and Theme.Green or (fpsN >= 30 and Theme.Gold or C(239, 68, 68))
		local gray = hex(Theme.SubText)
		local pc = getPing(); local pcol = pc <= 80 and Theme.Green or (pc <= 150 and Theme.Gold or C(239, 68, 68))
		hudStat.Text = string.format('<b><font color="%s">%d</font></b> <font color="%s">FPS</font>  <font color="%s">·</font>  <b><font color="%s">%d</font></b> <font color="%s">ms</font>', hex(fc), fpsN, gray, gray, hex(pcol), pc, gray)
	end
	Window._overlayUpdate(60)
	Window._hud = hud
	local overlayEnabled = opt.Overlay ~= false
	Window._setMain = function(v)
		main.Visible = v
		hud.Visible = overlayEnabled and not v -- HUD cuma muncul pas menu di-minimize
		if v then setFps(Window._fps or 60) elseif hud.Visible then Window._overlayUpdate(Window._fps or 60) end
	end
	function Window:SetOverlay(v) overlayEnabled = v; hud.Visible = v and not main.Visible; if hud.Visible then Window._overlayUpdate(Window._fps or 60) end end
	if opt.ShowOnStart ~= true then Window._setMain(false) end -- default: menu ketutup pas awal execute (HUD kecil muncul), buka pakai klik HUD / RightShift. Mau langsung kebuka: ShowOnStart = true
	local function fmtOverlay(t)
		local a, b = string.match(t or "", "^(.*/)([^/]+)$")
		if a then return string.format('%s<font color="%s">%s</font>', a, hex(Theme.Text), b) end
		return t or ""
	end
	function Window:SetOverlayText(t) hudText.Text = fmtOverlay(t); hudText.Visible = false end -- HUD cuma FPS + ms, teks tambahan disembunyiin
	Window:SetOverlayText(opt.OverlayText or "")

	local toggleKey = opt.ToggleKey or Enum.KeyCode.RightShift
	UserInputService.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == toggleKey then Window:Toggle() end
	end)

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not Window.Active then return end
		local q = string.lower(searchBox.Text)
		for _, d in ipairs(Window.Active.Page:GetDescendants()) do
			local s = d:GetAttribute("Search")
			if s then d.Visible = (q == "" or string.find(s, q, 1, true) ~= nil) end
		end
	end)

	-- tabs ------------------------------------------------------------
	local lastSection, order = nil, 0
	local usedIcons = {}
	function Window:AddTab(t)
		t = type(t) == "string" and { Name = t } or t
		if t.Section and t.Section ~= lastSection then
			lastSection = t.Section; order += 1
			if opt.ShowSections then
				Label({ Text = string.upper(t.Section), TextColor3 = Theme.SubText, FontFace = BOLD, TextSize = 10, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = order, Parent = nav }, { Pad(10, 8, 0, 0) })
			end
		end
		order += 1

		local Tab = { Count = 0, Name = t.Name }
		local btn = New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Hover, BackgroundTransparency = 1, LayoutOrder = order, Parent = nav }, { Corner(8) })
		local bar = New("Frame", { Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, -5, 0.5, -9), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn }, { Corner(2) })
		local icon
		local iconIsImage = type(t.Icon) == "table" or (type(t.Icon) == "string" and (string.find(t.Icon, "^%d+$") or string.find(t.Icon, "rbxasset") or string.find(t.Icon, "^https?://")))
		if iconIsImage then
			local ico = ResolveIcon(t.Icon)
			if ico then
				icon = New("ImageLabel", { BackgroundTransparency = 1, Image = ico.Image or "", ImageRectOffset = ico.RectOffset or Vector2.zero, ImageRectSize = ico.RectSize or Vector2.zero, ImageColor3 = Theme.SubText, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(12, 8), Parent = btn })
			end
		end
		if not icon then
			-- icon bawaan (gambar sendiri, gak butuh internet). Selalu ada: nama icon -> kata kunci -> fallback
			local nativeName = Library._nativeIcon(t.Icon, t.Name) or Library._fallbackIcon(t.Name, usedIcons)
			usedIcons[nativeName] = true
			icon = DrawIcon(nativeName, Theme.SubText); icon.Position = UDim2.fromOffset(12, 9); icon.Parent = btn
		end
		local function tint(ic, col)
			if not ic then return end
			if ic:IsA("ImageLabel") then Tween(ic, { ImageColor3 = col }) else Recolor(ic, col) end
		end
		local name = Label({ Text = t.Name, FontFace = BOLD, TextColor3 = Theme.SubText, Position = UDim2.fromOffset(icon and 40 or 14, 0), Size = UDim2.new(1, icon and -68 or -44, 1, 0), Parent = btn })
		local badge = Label({ Visible = opt.ShowBadges == true, Text = "", TextColor3 = Theme.SubText, FontFace = REG, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -30, 0, 0), Size = UDim2.new(0, 22, 1, 0), Parent = btn })

		local page = New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke,
			AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = pages,
		}, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }), Pad(14, 12, 14, 12) })
		Tab.Page, Tab.Button = page, btn

		local function bump() Tab.Count += 1; badge.Text = tostring(Tab.Count) end

		local function select()
			for _, o in ipairs(Window.Tabs) do
				o.Page.Visible = false
				Tween(o.Button, { BackgroundTransparency = 1 })
				Tween(o._name, { TextColor3 = Theme.SubText })
				tint(o._icon, Theme.SubText)
				o._bar.BackgroundTransparency = 1
			end
			page.Visible = true
			Window.Active = Tab
			pageTitle.Text = t.Name
			Tween(btn, { BackgroundTransparency = 0.25 })
			Tween(name, { TextColor3 = Theme.Text })
			tint(icon, Theme.Text)
			bar.BackgroundTransparency = 0
			searchBox.Text = ""
		end
		Tab._name, Tab._icon, Tab._bar, Tab.Select = name, icon, bar, select
		btn.MouseButton1Click:Connect(select)
		btn.MouseEnter:Connect(function() if Window.Active ~= Tab then Tween(btn, { BackgroundTransparency = 0.7 }) end end)
		btn.MouseLeave:Connect(function() if Window.Active ~= Tab then Tween(btn, { BackgroundTransparency = 1 }) end end)

		-- elemen (dipakai Tab dan Group) --------------------------------
		local function attach(T, parent, bumpFn, onChange)
			local n = 0
			T._toggles = {}
			local function nextOrder() n += 1; return n end
			local function Row(h, label)
				local r = New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.Element, BackgroundTransparency = Theme.ElementAlpha, LayoutOrder = nextOrder(), Parent = parent }, { Corner(10), Stroke() })
				r:SetAttribute("Search", string.lower(label or ""))
				bumpFn()
				return r
			end
			local function HeadH(o) return o.Description and 58 or 44 end
			local function Titles(r, o, h, rightW)
				Label({ Text = o.Name, Position = UDim2.fromOffset(14, o.Description and 10 or 0), Size = UDim2.new(1, -(rightW + 28), 0, o.Description and 18 or h), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				if o.Description then
					Label({ Text = o.Description, FontFace = REG, TextColor3 = Theme.SubText, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -(rightW + 28), 0, 16), Parent = r })
				end
			end

			-- AddSection di Tab = group yang bisa dibuka/tutup (default ketutup).
			-- Elemen yang di-add setelahnya masuk ke section itu sampai AddSection berikutnya.
			-- Matikan dengan CollapsibleSections = false di CreateWindow.
			local baseMethods = {}
			local fwd = { "AddLabel", "AddButton", "AddToggle", "AddSlider", "AddInput", "AddDropdown" }
			function T:AddSection(text, openFlag)
				if onChange ~= nil or opt.CollapsibleSections == false then
					Label({ Text = string.upper(text), TextColor3 = Theme.SubText, FontFace = BOLD, TextSize = 10, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = nextOrder(), Parent = parent })
					return
				end
				for _, m in ipairs(fwd) do if baseMethods[m] then T[m] = baseMethods[m] end end
				for _, m in ipairs(fwd) do baseMethods[m] = T[m] end
				local G = T:AddGroup({ Name = text, Open = openFlag == true })
				for _, m in ipairs(fwd) do T[m] = function(_, o) return G[m](G, o) end end
				return G
			end

			function T:AddLabel(text)
				local r = Row(38, text)
				local l = Label({ Text = text, TextColor3 = Theme.SubText, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), TextWrapped = true, Parent = r })
				return { Set = function(_, v) l.Text = v end }
			end

			function T:AddButton(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				Titles(r, o, h, 20)
				local b = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = r })
				local ic = DrawIcon("right", Theme.SubText); ic.Position = UDim2.new(1, -28, 0.5, -8); ic.Parent = r
				b.MouseEnter:Connect(function() Tween(r, { BackgroundColor3 = Theme.Hover }) end)
				b.MouseLeave:Connect(function() Tween(r, { BackgroundColor3 = Theme.Element }) end)
				b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
			end

			function T:AddToggle(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				local box = (o.Style or "Checkbox") ~= "Switch"
				Titles(r, o, h, 46)
				local state = o.Default or false
				local OFF = C(72, 72, 82)
				local hit = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = r })
				local sw, knob, ck, st
				if box then
					sw = New("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -36, 0.5, -11), BackgroundColor3 = Theme.Text, BackgroundTransparency = 1, Parent = r }, { Corner(6) })
					st = Stroke(OFF, 1.5); st.Parent = sw
					ck = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundTransparency = 1, Visible = false, Parent = sw })
					Draw.check(ck, Theme.Background)
				else
					sw = New("Frame", { Size = UDim2.fromOffset(38, 22), Position = UDim2.new(1, -52, 0.5, -11), BackgroundColor3 = Theme.Hover, Parent = r }, { Corner(11) })
					knob = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Theme.Text, Parent = sw }, { Corner(8) })
				end
				local Tg = {}
				local function apply(fire)
					if box then
						Tween(sw, { BackgroundTransparency = state and 0 or 1 })
						Tween(st, { Color = state and Theme.Text or OFF })
						ck.Visible = state
					else
						Tween(sw, { BackgroundColor3 = state and Theme.Accent or Theme.Hover })
						Tween(knob, { Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3) })
					end
					if o.Flag then Library.Flags[o.Flag] = state end
					if onChange then onChange() end
					if fire and o.Callback then task.spawn(o.Callback, state) end
				end
				function Tg:Set(v) state = v; apply(true) end
				function Tg:Get() return state end
				function Tg:IsOn() return state end
				hit.MouseEnter:Connect(function() Tween(r, { BackgroundColor3 = Theme.Hover }) end)
				hit.MouseLeave:Connect(function() Tween(r, { BackgroundColor3 = Theme.Element }) end)
				hit.MouseButton1Click:Connect(function() state = not state; apply(true) end)
				table.insert(T._toggles, Tg)
				apply(false)
				if o.Default and o.Callback then task.spawn(o.Callback, state) end
				return Tg
			end

			function T:AddSlider(o)
				local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
				local val = o.Default or min
				local h = o.Description and 74 or 56
				local r = Row(h, o.Name)
				Titles(r, o, h, 70)
				local vl = Label({ Text = tostring(val), TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -74, 0, o.Description and 10 or 8), Size = UDim2.new(0, 60, 0, 18), Parent = r })
				if not o.Description then
					for _, c in ipairs(r:GetChildren()) do
						if c:IsA("TextLabel") and c ~= vl then c.Size = UDim2.new(1, -98, 0, 18); c.Position = UDim2.fromOffset(14, 8) end
					end
				end
				local track = New("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.new(0, 14, 1, -18), Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = Theme.Hover, Parent = r }, { Corner(3) })
				local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, Parent = track }, { Corner(3) })
				local S = {}
				local function set(v, fire)
					v = math.clamp(math.round(v / step) * step, min, max)
					val = v
					fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
					vl.Text = tostring(v)
					if o.Flag then Library.Flags[o.Flag] = v end
					if fire and o.Callback then task.spawn(o.Callback, v) end
				end
				function S:Set(v) set(v, true) end
				function S:Get() return val end
				local dragging = false
				local function upd(x) set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1), true) end
				track.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(i.Position.X) end
				end)
				UserInputService.InputEnded:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
				end)
				UserInputService.InputChanged:Connect(function(i)
					if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
				end)
				set(val, false)
				return S
			end

			local fieldW = isMobile and 142 or 220
			function T:AddInput(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				Titles(r, o, h, fieldW + 10)
				local tb = New("TextBox", {
					Text = o.Default or "", PlaceholderText = o.Placeholder or "...", PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false,
					FontFace = SEMI, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.Field,
					Size = UDim2.fromOffset(fieldW, 34), Position = UDim2.new(1, -(fieldW + 14), 0.5, -17), Parent = r,
				}, { Corner(8), Stroke(), Pad(12, 0, 12, 0) })
				tb.FocusLost:Connect(function()
					if o.Flag then Library.Flags[o.Flag] = tb.Text end
					if o.Callback then task.spawn(o.Callback, tb.Text) end
				end)
				return { Set = function(_, v) tb.Text = v end, Get = function() return tb.Text end }
			end

			function T:AddDropdown(o)
				local items = o.Options or {}
				local multi = o.Multi or false
				local headH = HeadH(o)
				local r = Row(headH, o.Name); r.ClipsDescendants = true
				Titles(r, o, headH, fieldW + 10)

				local btn = New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(fieldW, 34), Position = UDim2.new(1, -(fieldW + 14), 0, (headH - 34) / 2), BackgroundColor3 = Theme.Field, Parent = r }, { Corner(8), Stroke() })
				local btnText = Label({ Text = "None", TextSize = 12, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -38, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn })
				local iconBox = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -26, 0.5, -8), BackgroundTransparency = 1, Parent = btn })
				Draw.updown(iconBox, Theme.SubText)

				local panel = New("Frame", { Position = UDim2.fromOffset(10, headH + 2), Size = UDim2.new(1, -20, 0, 100), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.1, Parent = r }, { Corner(8), Stroke() })
				local search = New("TextBox", {
					PlaceholderText = "Search", PlaceholderColor3 = Theme.SubText, Text = "", ClearTextOnFocus = false, FontFace = SEMI, TextSize = 12,
					TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.Element,
					Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 30), Parent = panel,
				}, { Corner(6), Pad(10, 0, 8, 0) })
				local list = New("ScrollingFrame", {
					Position = UDim2.fromOffset(8, 44), Size = UDim2.new(1, -16, 1, -52), BackgroundTransparency = 1, BorderSizePixel = 0,
					ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = panel,
				}, { New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

				local selected, entries, open = {}, {}, false
				if multi then for _, v in ipairs(o.Default or {}) do selected[v] = true end
				elseif o.Default ~= nil then selected[o.Default] = true end

				local function value()
					if multi then
						local out = {}
						for _, it in ipairs(items) do if selected[it] then table.insert(out, it) end end
						return out
					end
					for _, it in ipairs(items) do if selected[it] then return it end end
				end
				local function summary()
					local names = {}
					for _, it in ipairs(items) do if selected[it] then table.insert(names, tostring(it)) end end
					if #names == 0 then return "None" end
					if #names <= 2 then return table.concat(names, ", ") end
					return #names .. " selected"
				end
				local function height()
					local vis = 0
					for _, e in ipairs(entries) do if e.Btn.Visible then vis += 1 end end
					local panelH = 52 + math.clamp(vis, 1, 5) * 32
					panel.Size = UDim2.new(1, -20, 0, panelH)
					return headH + panelH + 12
				end
				local function refreshUI()
					btnText.Text = summary()
					for _, e in ipairs(entries) do
						local on = selected[e.Item] == true
						e.Check.Visible = on
						e.Text.TextColor3 = on and Theme.Text or Theme.SubText
						e.Btn.BackgroundTransparency = on and 0.15 or 1
					end
					if o.Flag then Library.Flags[o.Flag] = value() end
				end
				local function fire()
					refreshUI()
					if o.Callback then task.spawn(o.Callback, value()) end
				end
				local function setOpen(s)
					open = s
					iconBox:ClearAllChildren()
					if s then Draw.up(iconBox, Theme.Text) else Draw.updown(iconBox, Theme.SubText) end
					if s then search.Text = "" end
					Tween(r, { Size = UDim2.new(1, 0, 0, s and height() or headH) })
				end
				local function build()
					for _, e in ipairs(entries) do e.Btn:Destroy() end
					entries = {}
					for i, it in ipairs(items) do
						local b = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BackgroundColor3 = Theme.Hover, Size = UDim2.new(1, -6, 0, 32), LayoutOrder = i, Parent = list }, { Corner(6) })
						local tx = Label({ Text = tostring(it), TextColor3 = Theme.SubText, TextSize = 12, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0), Parent = b })
						local ck = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -28, 0.5, -8), BackgroundTransparency = 1, Visible = false, Parent = b })
						Draw.check(ck, Theme.Text)
						local e = { Item = it, Btn = b, Text = tx, Check = ck, Key = string.lower(tostring(it)) }
						b.MouseEnter:Connect(function() if not selected[it] then Tween(b, { BackgroundTransparency = 0.5 }) end end)
						b.MouseLeave:Connect(function() if not selected[it] then Tween(b, { BackgroundTransparency = 1 }) end end)
						b.MouseButton1Click:Connect(function()
							if multi then selected[it] = not selected[it] or nil else selected = { [it] = true } end
							fire()
							if not multi then setOpen(false) end
						end)
						entries[#entries + 1] = e
					end
					refreshUI()
				end

				search:GetPropertyChangedSignal("Text"):Connect(function()
					local q = string.lower(search.Text)
					for _, e in ipairs(entries) do e.Btn.Visible = (q == "" or string.find(e.Key, q, 1, true) ~= nil) end
					if open then Tween(r, { Size = UDim2.new(1, 0, 0, height()) }, 0.1) end
				end)
				btn.MouseButton1Click:Connect(function() setOpen(not open) end)

				build()
				if o.Callback and next(selected) then task.spawn(o.Callback, value()) end

				local D = {}
				function D:Get() return value() end
				function D:Set(v)
					selected = {}
					if multi then for _, x in ipairs(v or {}) do selected[x] = true end elseif v ~= nil then selected[v] = true end
					fire()
				end
				function D:Refresh(newItems)
					items = newItems or {}
					local keep = {}
					for _, it in ipairs(items) do if selected[it] then keep[it] = true end end
					selected = keep
					build()
					if open then Tween(r, { Size = UDim2.new(1, 0, 0, height()) }, 0.1) end
				end
				return D
			end

			-- group collapsible: "Auto Steal  ● 1 on  v"
			function T:AddGroup(o)
				o = type(o) == "string" and { Name = o } or o
				bumpFn()
				local G = {}
				local holder = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = parent },
					{ New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
				local gh = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 0, Parent = holder })
				local gi = ResolveIcon(o.Icon)
				if gi then
					New("ImageLabel", { BackgroundTransparency = 1, Image = gi.Image or "", ImageRectOffset = gi.RectOffset or Vector2.zero, ImageRectSize = gi.RectSize or Vector2.zero, ImageColor3 = Theme.Text, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(4, 11), Parent = gh })
				end
				Label({ Text = o.Name, TextSize = 13, Position = UDim2.fromOffset(gi and 34 or 4, 0), Size = UDim2.new(1, -120, 1, 0), Parent = gh })
				local chev = New("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0.5, 0), BackgroundTransparency = 1, Parent = gh })
				Draw.down(chev, Theme.SubText)
				local cnt = Label({ Text = "0 on", TextSize = 11, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(60, 40), Position = UDim2.new(1, -92, 0, 0), Parent = gh })
				local dot = Dot(gh, Theme.SubText)
				local body = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = holder },
					{ New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })

				local function update()
					local on = 0
					for _, tg in ipairs(G._toggles) do if tg:IsOn() then on += 1 end end
					cnt.Text = on .. " on"
					local col = on > 0 and Theme.Green or Theme.SubText
					cnt.TextColor3 = col; dot.BackgroundColor3 = col
					if onChange then onChange() end
				end
				local function placeDot() dot.Position = UDim2.new(1, -44 - cnt.TextBounds.X, 0.5, -3) end
				cnt:GetPropertyChangedSignal("TextBounds"):Connect(placeDot)
				placeDot()
				attach(G, body, function() end, update)

				local open = (o.Open == true) and (opt.KeepGroupOpen == true) -- default: SEMUA group ketutup pas awal (nyalain KeepGroupOpen = true di CreateWindow kalau mau Open = true dipakai)
				body.Visible = open
				chev.Rotation = open and 0 or -90
				gh.MouseButton1Click:Connect(function()
					open = not open
					body.Visible = open
					Tween(chev, { Rotation = open and 0 or -90 })
				end)
				task.defer(update)
				return G
			end
		end

		attach(Tab, page, bump)

		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then select() end
		return Tab
	end

	table.insert(Library.Windows, Window)
	return Window
end

return Library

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
local IconSkip = { chevron = true, down = true, up = true, updown = true, right = true, x = true, minus = true, check = true }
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
local LOGO_B64 = [=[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]=]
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
		writefile("KochiUI_logo_v2.png", b64decode(LOGO_B64))
		return gca("KochiUI_logo_v2.png")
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

	notifyHolder = New("Frame", { Size = UDim2.new(0, 260, 1, -20), Position = UDim2.new(1, -270, 0, 10), BackgroundTransparency = 1, Parent = gui }, {
		New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local size = opt.Size or UDim2.fromOffset(800, 520)
	local main = New("Frame", {
		Size = size, Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
		BackgroundColor3 = C(255, 255, 255), BackgroundTransparency = opt.Transparency or Theme.WindowAlpha, ClipsDescendants = true, Parent = gui,
	}, { Corner(12), Stroke() })
	Window.Main = main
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

	-- sidebar
	local sbAlpha = opt.SidebarTransparency or 0
	local sidebar = New("Frame", { Size = UDim2.new(0, 158, 1, 0), BackgroundColor3 = Theme.Sidebar, BackgroundTransparency = sbAlpha, BorderSizePixel = 0, Parent = main }, { Corner(12) })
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
	local content = New("Frame", { Position = UDim2.fromOffset(158, 0), Size = UDim2.new(1, -158, 1, 0), BackgroundTransparency = 1, Parent = main })
	local top = New("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Parent = content })
	New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = top })
	MakeDraggable(top, main)

	-- resize manual: tarik pojok kanan-bawah (atau pinggir kanan / bawah) -----
	local minSize = opt.MinSize or Vector2.new(520, 320)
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

	local pageTitle = Label({ Text = "Home", FontFace = BOLD, TextSize = 15, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0, 140, 1, 0), Parent = top })

	local function iconBtn(name, xOff, cb)
		local b = New("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Parent = top })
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

	local pages = New("Frame", { Position = UDim2.fromOffset(0, 51), Size = UDim2.new(1, 0, 1, -51), BackgroundTransparency = 1, Parent = content })

	function Window:SetStatus(t) statusLbl.Text = t end
	function Window:SetFooter(t) opt.Footer = t end
	function Window:Toggle() Window._setMain(not main.Visible) end
	function Window:Destroy() gui:Destroy() end

	-- overlay HUD (FPS / ping / teks) : tetap tampil walau menu di-hide
	local Stats = game:GetService("Stats")
	local hud = New("Frame", { Size = UDim2.new(0, 0, 0, 36), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.1, Visible = false, Parent = gui },
		{ Corner(12), Stroke(), Pad(16, 0, 18, 0), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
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

			function T:AddInput(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				Titles(r, o, h, 230)
				local tb = New("TextBox", {
					Text = o.Default or "", PlaceholderText = o.Placeholder or "...", PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false,
					FontFace = SEMI, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.Field,
					Size = UDim2.fromOffset(220, 34), Position = UDim2.new(1, -234, 0.5, -17), Parent = r,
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
				Titles(r, o, headH, 230)

				local btn = New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(220, 34), Position = UDim2.new(1, -234, 0, (headH - 34) / 2), BackgroundColor3 = Theme.Field, Parent = r }, { Corner(8), Stroke() })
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

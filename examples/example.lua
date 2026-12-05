-- Contoh pemakaian KochiUI.
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kochidevv/KochiUI/main/KochiUI.lua"))()

local Window = Library:CreateWindow({
    Title = "Kochi",
    Subtitle = "Test HUD",
    OverlayText = "idle · carry 0 of 8 · stolen 0", -- sengaja diisi buat ngetes, gak bakal muncul
    StartMinimized = true,
    CollapsibleSections = false, -- AddSection jadi label biasa
})

-- ================= HOME =================
local Home = Window:AddTab({ Name = "Home" })
Home:AddSection("Info")
Home:AddLabel("Selamat datang di Kochi Hub, klik HUD buat buka menu")
Home:AddButton({ Name = "Tes Notifikasi", Description = "Munculin notifikasi", Callback = function()
    Library:Notify({ Title = "Kochi", Content = "Notifikasi jalan!", Duration = 3 })
end })

-- ================= FARM =================
local Farm = Window:AddTab({ Name = "Farm" })

local auto = Farm:AddGroup({ Name = "Auto Farm", Open = true })
auto:AddToggle({ Name = "Enable", Description = "Nyalain auto farm", Default = false, Flag = "autofarm",
    Callback = function(v) Library:Notify({ Title = "Auto Farm", Content = v and "ON" or "OFF", Duration = 2 }) end })
auto:AddToggle({ Name = "Auto Collect", Style = "Checkbox", Flag = "autocollect", Callback = function(v) print(v) end })
auto:AddSlider({ Name = "Delay", Min = 0, Max = 10, Step = 0.5, Default = 2, Flag = "delay", Callback = function(v) print("Delay:", v) end })

local setting = Farm:AddGroup({ Name = "Pengaturan", Open = false })
setting:AddDropdown({ Name = "Mode", Options = { "Fast", "Safe", "Balanced" }, Default = "Fast", Flag = "mode",
    Callback = function(v) Library:Notify({ Title = "Dropdown", Content = "Mode: " .. tostring(v), Duration = 2 }) end })
setting:AddDropdown({ Name = "Target", Options = { "Common", "Rare", "Epic", "Legendary" }, Default = { "Rare" }, Multi = true, Flag = "target",
    Callback = function(v) print("Target:", typeof(v) == "table" and table.concat(v, ", ") or tostring(v)) end })
setting:AddInput({ Name = "Nama Target", Placeholder = "ketik nama...", Flag = "targetname", Callback = function(t) print("Input:", t) end })

-- ================= STATS =================
local Stats = Window:AddTab({ Name = "Stats" })
Stats:AddSection("Statistik")
Stats:AddLabel("Total farm: 0")
Stats:AddButton({ Name = "Reset Statistik", Description = "Balikin semua angka ke 0", Callback = function()
    Library:Notify({ Title = "Stats", Content = "Statistik direset", Duration = 2 })
end })

-- ================= SETTINGS =================
local Settings = Window:AddTab({ Name = "Settings" })
Settings:AddSection("Tampilan")
Settings:AddToggle({ Name = "Tampilkan HUD", Description = "FPS dan ping saat menu di-minimize", Default = true,
    Callback = function(v) Window:SetOverlay(v) end })
Settings:AddButton({ Name = "Tutup Menu", Description = "Minimize ke HUD", Callback = function() Window:Toggle() end })

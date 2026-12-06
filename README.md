# KochiUI

UI library Roblox bergaya dark sidebar hub: tab di samping, tampilan kaca gelap, notifikasi, dan HUD FPS saat di-minimize.

## Cara pakai

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/kochidevv/KochiUI/main/KochiUI.lua"))()

local Window = Library:CreateWindow({
    Title = "Nama Hub",
    Subtitle = "v1.0",
})

local Home = Window:AddTab({ Name = "Home" })
Home:AddSection("Info")
Home:AddLabel("Halo!")
Home:AddButton({ Name = "Tes Notifikasi", Description = "Munculin notifikasi", Callback = function()
    Library:Notify({ Title = "Kochi", Content = "Notifikasi jalan!", Duration = 3 })
end })
```

Contoh lengkap ada di [`examples/example.lua`](examples/example.lua).

## Fitur

| Elemen | Fungsi |
| --- | --- |
| `AddSection(text)` | Judul bagian |
| `AddLabel(text)` | Teks biasa |
| `AddButton({...})` | Tombol dengan `Name`, `Description`, `Callback` |
| `AddToggle({...})` | Switch atau checkbox (`Style = "Checkbox"`), pakai `Default`, `Flag`, `Callback` |
| `AddSlider({...})` | Slider dengan `Min`, `Max`, `Step`, `Default` |
| `AddInput({...})` | Kolom ketik dengan `Placeholder` |
| `AddDropdown({...})` | Pilihan tunggal atau `Multi = true` |
| `AddGroup({...})` | Grup yang bisa dilipat (`Open`) |
| `Library:Notify({...})` | Notifikasi pojok layar |

Nilai elemen yang punya `Flag` disimpan di `Library.Flags`.

### Window

```lua
Window:Toggle()            -- buka atau minimize menu
Window:SetOverlay(true)    -- tampilkan atau sembunyikan HUD
Window:SetOverlayText("teks")
Window:SetStatus("online")
Window:SetFooter("Member")
```

Opsi `CreateWindow`: `Title`, `Subtitle`, `Size`, `Logo`, `Background`, `FooterName`, `Footer`, `RoleColor`, `ShowOnStart`, `KeepGroupOpen`, `Lite`, `OverlayText`, `CollapsibleSections`.

## Lisensi

MIT, bebas dipakai dan dimodifikasi.

## Performa

KochiUI dibuat ringan buat dipakai sambil main:

- Teks FPS/ping cuma diupdate kalau kelihatan, dan hitungan FPS berhenti pas UI di-destroy.
- Drag dan resize cuma "dengerin" mouse saat lagi ditarik, bukan terus-terusan.
- Icon digambar dengan lebih sedikit instance, dan efek kaca cuma 1 layer.
- Group dan window ketutup dari awal, jadi yang dirender cuma yang kelihatan.
- Library icon dari internet nggak di-load otomatis (`Library.AutoLoadIcons = false`).

Mau paling ringan, pakai `Lite = true` di `CreateWindow`. Efek glow, highlight, dan border gradasi dimatiin:

```lua
Library:CreateWindow({ Title = "Hub", Lite = true })
```


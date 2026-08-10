<p align="center">
  <img src="https://img.shields.io/badge/Language-Luau-00A2FF?style=for-the-badge&logo=roblox&logoColor=white" alt="Luau">
  <img src="https://img.shields.io/badge/Platform-Roblox-Red?style=for-the-badge&logo=roblox&logoColor=white" alt="Roblox">
  <img src="https://img.shields.io/badge/Rojo-v7.7-19A569?style=for-the-badge" alt="Rojo">
  <img src="https://img.shields.io/badge/Tooling-Aftman-8B8B8B?style=for-the-badge" alt="Aftman">
</p>

<h1 align="center">🗺️ map-voice</h1>
<p align="center">
  <b>Social hangout & voice chat map untuk Roblox. Ada sistem wardrobe, emotes, poses, dan siklus hari/malam.</b>
</p>

---

## Deskripsi

map-voice adalah map Roblox Luau untuk ruang sosial interaktif. Fitur-fitur yang sudah jalan:

| Fitur | Isi |
|-------|-----|
| Wardrobe | Ganti outfit per kategori (Topi, Pakaian, Aksesori, Full Set), preview sebelum apply, restore otomatis |
| Emote Wheel | Roda emotes dibuka dengan tombol `.`. Emotes: Wave, Point, Dance, Laugh |
| Pose Toggle | Panel toggle untuk pose Sit dan Lay. Sit pakai `Humanoid.Sit`, Lay pakai animasi loop plus freeze movement |
| Day/Night Cycle | Siklus otomatis 300 detik (mulai jam 6 pagi) atau lock di jam tertentu. Atmosphere update per-frame |

---

## Kontrol

| Input | Aksi |
|-------|------|
| `.` (titik) | Buka atau tutup emote wheel |
| `1` `2` `3` `4` | Putar emotes langsung (saat wheel aktif) |
| Klik tombol emote | Putar emotes |
| Klik tombol Pose (kanan layar) | Expand atau collapse panel Sit & Lay |
| Klik Sit / Lay | Toggle pose aktif |
| Klik tombol Wardrobe (kiri layar) | Buka panel wardrobe |
| Klik di luar panel | Tutup panel (Wardrobe, Pose, Time) |

---

## Sistem

### Wardrobe

```
WardrobeCatalog     config (kategori, asset IDs, metadata)
        ↓
WardrobeUIClient    UI: tab bar, grid items, preview panel, status messages
        ↓
WardrobeRequest     RemoteEvent: apply_preview / apply / restore
        ↓
WardrobeService     server: validate, cooldown 0.35s, simpan original description, apply & restore
```

- Kategori: Hats, Clothing, Accessories, Full Sets, dengan tab switching.
- Server-authoritative. Server simpan `HumanoidDescription` original saat join, lalu apply dan restore berdasarkan request.
- Cooldown 0.35 detik antar request untuk membatasi spam.

### Emote

```
EmoteConfig         module: name, emoji, animId, keybind (dari katalog Roblox)
        ↓
EmoteWheelClient    UI: radial wheel, tween in/out, number keys & click handlers
        ↓
PlayEmote           RemoteEvent: animId
        ↓
EmoteHandler        server: validate animId, stop emote yang jalan, load & play animasi baru
```

- Config-driven. Tambah emote baru cukup dengan entry baru di `EmoteConfig.luau`.
- Server menvalidasi animasi ID sebelum diputar.

### Pose

```
PoseToggleClient    UI: expand/collapse panel, tombol Sit & Lay
        ↓
SetPose             RemoteEvent: "sit" | "lay" | "none"
        ↓
PoseHandler         server: Sit = Humanoid.Sit, Lay = animasi loop + freeze movement
```

- Sit memakai `Humanoid.Sit = true`. Player bisa jump untuk unsit.
- Lay memutar animasi looping dan freeze `WalkSpeed`, `JumpPower`, `JumpHeight`.
- Posisi di-reset saat character respawn atau player leave.

### Day/Night

```
DayNightCycle       server: set ClockTime tiap detik, replicate attributes ke client
        ↓
TimeController      module: mode "auto" (cycle) atau "lock" (freeze jam)
        ↓
DayNightClient      client: RenderStepped, update ClockTime & Atmosphere per-frame
        ↓
TimeControlClient   UI: panel untuk switch auto/lock + slider jam (6-22)
```

- Mode auto: siklus jam 0 sampai 24 dalam 300 detik, mulai dari jam 6 pagi.
- Mode lock: freeze jam di jam tertentu via slider.
- Client update `ClockTime` dan `Atmosphere` setiap frame supaya transisinya mulus.
- State direplikasi lewat attribute `Lighting` (`TimeControlMode`, `TimeControlLockedHour`).

---

## Struktur project

```
map-voice/
├── aftman.toml              # toolchain (Rojo 7.7.0)
├── src/                     # mount source Rojo
│   ├── ReplicatedStorage/
│   │   ├── EmoteConfig.luau
│   │   ├── WardrobeCatalog.luau
│   │   ├── Shared/Hello.luau
│   │   ├── PlayEmote.model.json
│   │   ├── SetPose.model.json
│   │   └── WardrobeRequest.model.json
│   └── StarterPlayer/StarterPlayerScripts/
├── places/
│   └── voice_128447933448074/  # export dari place Roblox live (syncback)
│       └── explorer/
│           ├── ServerScriptService/
│           │   ├── Server/              # entry point
│           │   ├── WardrobeService/     # logika server wardrobe
│           │   ├── EmoteHandler/        # validasi & playback emote
│           │   ├── PoseHandler/         # apply & cleanup pose
│           │   └── DayNightCycle/       # otoritas clock + TimeController
│           ├── ReplicatedStorage/
│           │   ├── EmoteConfig/         # definisi emote
│           │   ├── WardrobeCatalog/     # kategori & asset wardrobe
│           │   ├── TimeController/      # state machine hari/malam
│           │   └── PlayEmote / SetPose / WardrobeRequest / CurrentPose
│           ├── StarterGui/
│           │   ├── WardrobeGui/         # UI wardrobe (tabs, grid, preview)
│           │   ├── EmoteGui/            # emote wheel
│           │   ├── PoseGui/             # panel toggle pose
│           │   ├── TimeControlGui/      # UI panel hari/malam
│           │   └── AuroraGui/           # efek visual aurora
│           └── StarterPlayer/
│               └── StarterPlayerScripts/
│                   ├── Client/          # entry point
│                   ├── WardrobeUIClient/
│                   ├── EmoteWheelClient/
│                   ├── PoseToggleClient/
│                   ├── DayNightClient/
│                   ├── TimeControlClient/
│                   └── AuroraController/
├── syncback.project.json
└── README.md
```

---

## Development setup

### Prasyarat

- [Aftman](https://github.com/LPGhatguy/aftman) (toolchain manager)
- [Roblox Studio](https://www.roblox.com/create) terinstall di Windows

### Install & run

```bash
# Install Rojo via aftman (sudah di-configure di aftman.toml)
aftman install

# Serve project ke Roblox Studio (dari folder places/)
rojo serve places/voice_128447933448074/default.project.json
```

Di Roblox Studio:

1. Install plugin **Rojo** dari Marketplace.
2. Plugin → Rojo → Connect ke `localhost:3456`.
3. Place akan otomatis dimount.

### Syncback dari Studio

Untuk export perubahan dari Studio ke source control:

```bash
rojo build places/voice_128447933448074/syncback.project.json -o place.rbxl
# atau pakai plugin syncback dari Rojo
```

---

## Menambah emote baru

Tambah entry di `src/ReplicatedStorage/EmoteConfig.luau`:

```lua
{
    name = "Clap",
    emoji = "👏",
    animId = "rbxassetid://123456789",
    key = Enum.KeyCode.Five,  -- optional: shortcut numerik
}
```

Server otomatis menvalidasi animasi baru, jadi tidak perlu edit script lain.

---

## Tech stack

| Komponen          | Teknologi                                                           |
| ----------------- | ------------------------------------------------------------------- |
| Bahasa            | Luau (Roblox)                                                       |
| Development       | Rojo 7.7 + Aftman                                                   |
| Server logic      | Server Scripts                                                      |
| Client UI         | LocalScripts + ScreenGui                                            |
| Networking        | RemoteEvent (PlayEmote, SetPose, WardrobeRequest, TimeControlEvent) |
| Animation         | Animator API (server-authorized)                                    |
| State replication | Lighting attributes                                                 |

---

## Lisensi

Belum ditentukan. Hubungi owner untuk informasi lebih lanjut.
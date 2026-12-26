# Phase 6.5 — World Design & Greybox Map

**Project:** Relic Hunters: Nightfall  
**Goal:** Menetapkan layout dunia yang dapat dimainkan sebelum Release Candidate.  
**Status:** GREEN — Greybox and gameplay integration verified

**Evidence:**

```text
Phase 6.5 self-check: true
Phase 6.5 gameplay self-check: true
```

## 1. Tujuan

- Mengubah placeholder menjadi layout dunia yang dapat diuji.
- Memastikan semua sistem Phase 1–6 memiliki ruang fisik yang valid.
- Menguji navigasi PC/mobile sebelum visual final dibuat.
- Mengunci naming contract dan spatial contract sebelum asset polish.

## 2. Prinsip scope

Greybox hanya memakai Part, Model, SpawnLocation, folder, dan atribut dasar.

Jangan menambahkan dulu:

- terrain detail;
- dekorasi final;
- asset Creator Store;
- particle berat;
- audio final;
- cutscene;
- prop yang tidak dibutuhkan gameplay.

## 3. World layout minimum

```text
Workspace
├── Map
│   ├── SafeHub
│   ├── DigZone
│   ├── Shop
│   ├── PlayerBases
│   │   ├── Base_1
│   │   ├── Base_2
│   │   ├── Base_3
│   │   └── Base_4
│   ├── Pedestals
│   │   ├── Pedestal_1
│   │   │   └── DisplayPoint
│   │   ├── Pedestal_2
│   │   │   └── DisplayPoint
│   │   ├── Pedestal_3
│   │   │   └── DisplayPoint
│   │   └── Pedestal_4
│   │       └── DisplayPoint
│   └── Boundaries
└── SpawnLocation
```

Folder names yang sudah dipakai kode harus tetap kompatibel. Jika `Pedestals` saat ini berada langsung di `Workspace`, jangan memindahkannya ke `Workspace.Map` tanpa memperbarui service dan self-check secara bersamaan.

## 4. Spatial contract

Tetapkan dan catat nilai final sebelum greybox dianggap selesai:

```text
World bounds:
SafeHub bounds:
DigZone bounds:
Shop position:
Base positions:
Pedestal positions:
Spawn position:
Steal interaction distance: < 10 studs
Dig interaction distance: <= 15 studs
```

Aturan layout:

- Spawn berada di area aman.
- `DigZone` mudah terlihat dari SafeHub.
- Shop tidak menghalangi jalur utama.
- Setiap base memiliki pedestal yang dapat dicapai tanpa parkour wajib.
- `DisplayPoint` berada di posisi yang dapat dicapai karakter.
- Pedestal tidak overlap dengan base, spawn, atau batas map.
- Jalur utama cukup lebar untuk avatar dan kamera mobile.
- Tidak ada area gameplay penting di luar world boundary.

## 5. Naming and attributes

- [ ] Setiap Model gameplay memiliki nama unik.
- [ ] Setiap pedestal memiliki atribut `OwnerId` saat runtime assignment.
- [ ] Setiap pedestal memiliki BasePart `DisplayPoint`.
- [ ] `DigZone` berupa BasePart atau Model yang dapat ditemukan server.
- [ ] Spawn memiliki nama stabil.
- [ ] Tidak ada script yang bergantung pada nama dekorasi.
- [ ] Semua instance sementara dibuat/dihapus oleh service yang memilikinya.

## 6. Greybox implementation

- [ ] Buat `Workspace.Map` jika belum ada.
- [ ] Buat SafeHub.
- [ ] Buat `DigZone` berbentuk area jelas.
- [ ] Buat Shop placeholder.
- [ ] Buat empat base placeholder.
- [ ] Buat empat pedestal dengan `DisplayPoint`.
- [ ] Buat batas map sederhana.
- [ ] Pastikan spawn tidak jatuh dan tidak terjebak.
- [ ] Pastikan semua Part gameplay memiliki collision yang sesuai.
- [ ] Gunakan warna/material berbeda untuk membedakan fungsi area.

## 7. Gameplay integration test

Jalankan Playtest Server:

- [ ] Player spawn di SafeHub.
- [ ] Dig dari dalam `DigZone` berhasil.
- [ ] Dig dari luar `DigZone` ditolak.
- [ ] Dig dari jarak lebih dari 15 studs ditolak.
- [ ] Artifact masuk inventory atau auto-sell sesuai aturan.
- [ ] Relic dapat ditempatkan pada pedestal milik player.
- [ ] Player lain tidak dapat menempatkan relic pada pedestal tersebut.
- [ ] Pedestal menghasilkan income siang dan malam.
- [ ] Stealing siang ditolak.
- [ ] Stealing malam dalam jarak valid dapat diproses.
- [ ] Stealing di luar 10 studs ditolak.
- [ ] Shield Lock memblokir stealing.
- [ ] Empat player dapat bergerak tanpa spawn overlap.

## 8. PC dan mobile validation

- [ ] Jalur utama dapat dilalui keyboard/mouse.
- [ ] Jalur utama dapat dilalui touch control.
- [ ] Tombol UI tidak menutupi target penting.
- [ ] Kamera tidak terjebak di sudut map.
- [ ] Pedestal terlihat dari jarak interaksi.
- [ ] DigZone memiliki landmark visual.
- [ ] Tidak ada lompatan presisi yang wajib untuk core loop.
- [ ] Greybox tetap terbaca pada layar kecil.

## 9. Performance baseline

- [ ] Greybox tidak memakai particle emitter permanen.
- [ ] Jumlah BasePart tetap sederhana.
- [ ] Tidak ada loop per-frame baru untuk map.
- [ ] Tidak ada event connection yang dibuat berulang setiap respawn tanpa cleanup.
- [ ] Local Server 4 player tidak menghasilkan error baru.
- [ ] Memory/frame performance dicatat sebagai baseline sebelum visual polish.

## 10. Exit criteria

Phase 6.5 selesai jika:

- [ ] Spatial contract disetujui.
- [ ] Greybox dapat dimainkan dari spawn sampai digging, shop, pedestal, dan stealing.
- [ ] Phase 6 self-check lulus saat Playtest.
- [ ] Local Server 4 player lulus core interaction test.
- [ ] PC dan mobile navigation lulus.
- [ ] Tidak ada error baru di Roblox Studio Output.
- [ ] Layout siap menerima visual polish.

## 11. Handoff ke Phase 7

Handoff wajib berisi:

```text
Map layout version:
World bounds:
DigZone position/size:
Shop position:
Spawn position:
Pedestal positions:
Known collision issues:
Mobile issues:
Performance baseline:
Approved by:
Approved at:
```

Phase 7 boleh memulai visual polish hanya setelah exit criteria terpenuhi. Jangan membuat map final sebelum greybox ini lulus playtest.

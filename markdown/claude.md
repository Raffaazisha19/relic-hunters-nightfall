# CLAUDE.md — Relic Hunters: Nightfall

Panduan arsitektur, konvensi kode, dan aturan kerja untuk proyek game Roblox **Relic Hunters: Nightfall**. Baca file ini bersama `rencana_pengembangan_analisis_perancangan_sistem_relic_hunters_nightfall.md` sebelum menulis atau memodifikasi kode. Dokumen ini berada di `markdown/`; struktur implementasi tetap berada di root project.

## 1. Gambaran Proyek
* Judul Game: Relic Hunters: Nightfall
* Platform: Roblox (PC, Mobile, Tablet)
* Genre: Cozy Grinding, Koleksi RNG, Social Steal (Hybrid)
* Sync Tool: Rojo 7.8.1 (`default.project.json`)
* Bahasa: Luau (`--!strict` wajib di semua file)
* Arsitektur: Object-Oriented Programming (OOP) berbasis Metatable dan Client-Server Authority

## 2. Struktur Folder (Rojo)
* `src/shared/` -> `ReplicatedStorage.Shared` (Modul data, konfigurasi, class dasar yang dipakai server dan client)
* `src/server/` -> `ServerScriptService.Server` (Logika inti server, RNG, DataStore, siklus waktu, validasi pencurian)
* `src/client/` -> `StarterPlayerScripts.Client` (Kontroler input, efek visual, UI `Relic Index`, notifikasi)
* `default.project.json` -> Pemetaan sinkronisasi ke Roblox Studio
* `markdown/claude.md` -> Aturan arsitektur dan kerja
* `markdown/rencana_pengembangan_analisis_perancangan_sistem_relic_hunters_nightfall.md` -> Blueprint SDLC dan tahapan pengembangan

## 3. Aturan Teknis Luau & OOP
* Selalu awali setiap file `.luau` dengan `--!strict`.
* Gunakan pola OOP berbasis metatable (`Class.__index = Class`) lengkap dengan type annotation (`export type`).
* Pisahkan data statis (di `RelicDatabase.luau` dan `MutationConfig.luau`) dari logika instansiasi objek (`Relic.luau`, `Pedestal.luau`, `PlayerProfile.luau`).
* `PlayerProfile` menangani data domain pemain; lifecycle koneksi player/session ditangani service terpisah.
* Gunakan `task.wait()`, `task.spawn()`, dan `task.delay()`. Hindari `wait()`, `spawn()`, atau `delay()`.
* Gunakan `game:GetService(...)` untuk memanggil layanan Roblox.
* Bersihkan koneksi `RBXScriptConnection` dengan `:Disconnect()` dan objek `Instance` sementara dengan `:Destroy()`.
* Semua konfigurasi rarity/mutation wajib divalidasi saat server startup: bobot total 100%, ID unik, multiplier positif, dan `BaseValue` tidak negatif.

## 4. Aturan Keamanan Server (Anti-Exploit)
* Semua kalkulasi RNG kelangkaan, mutasi, nilai jual, dan penambahan koin wajib dijalankan di server (`src/server/`).
* Client hanya mengirim permintaan aksi lewat `RemoteEvent` atau `RemoteFunction` di `ReplicatedStorage.Events`.
* Validasi setiap input dari client di sisi server:
  * Periksa tipe data argumen.
  * Terapkan cooldown (debounce) pada `DigRequest` dan `StealRequest`.
  * Periksa jarak pemain (magnitude) terhadap zona gali atau pedestal sebelum memproses aksi.
  * Jangan pernah mempercayai harga, rarity, atau status mutasi yang dikirim dari client.
* Server membuat dan memiliki RemoteEvent/RemoteFunction; handler memvalidasi payload sebelum menjalankan service.
* Transaksi inventory, coin, pedestal, dan stealing harus atomik di sisi server agar request paralel tidak menggandakan reward.

## 5. Aturan Core Loop & RNG
* Siang hari (10 menit): Pemain menggali artefak di zona aman dan menjual di toko.
* Malam hari (4 menit / Nightfall): Artefak yang dipajang di pedestal menghasilkan koin pasif 3x lipat, tetapi bisa dicuri pemain lain jika tidak dilindungi `Shield Lock`.
* Formula harga akhir: `Harga Dasar * Pengali Berat * Pengali Mutasi`.
* Kelangkaan: Common (60%), Uncommon (25%), Rare (10%), Legendary (4%), Mythic (1%).
* Mutasi: Normal (80%, 1x), Shiny (12%, 1.5x), Giant (5%, 2.5x), Corrupted (2%, 4x), Solar (0.8%, 8x), Eclipse (0.2%, 20x).
* Rentang/distribusi `Weight`, interval income pedestal, pembulatan harga, dan batas ekonomi wajib ditetapkan di konfigurasi sebelum fitur ekonomi diimplementasikan; jangan membuat nilai balance tersebar di service.
* State fase authoritative memakai `Phase`, `PhaseStartedAt`, dan `PhaseEndsAt` dari server. Client hanya menampilkan timer berdasarkan timestamp server.

## 6. Perintah Verifikasi & Alur Kerja ECC
* Jalankan `rojo serve` untuk sinkronisasi real-time ke Roblox Studio.
* Ikuti alur ECC: `/project-init` -> `/plan` -> eksekusi bertahap -> `/build-fix` (bila ada error) -> `/code-review` -> `/security-scan` -> `/pr`.
* Jangan mengubah struktur `default.project.json` tanpa persetujuan.
* Pertahankan kompatibilitas DataStore; selalu bungkus panggilan `DataStoreService` dengan `pcall`.
* Saat diminta memperbaiki bug, jelaskan akar masalah secara singkat lalu langsung perbaiki file terkait tanpa merusak modul lain.
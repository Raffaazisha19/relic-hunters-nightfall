# Blueprint Pengembangan & Analisis Perancangan Sistem: Relic Hunters: Nightfall

**Platform:** Roblox (Luau)

**Arsitektur:** Client-Server Authoritative + Object-Oriented Programming (OOP)

**Workflow:** Rojo 7.8.1 + Visual Studio Code / Cursor + 9Router + Everything Claude Code (ECC)

**Versi Dokumen:** 2.0 (Terintegrasi dengan ECC Slash Commands)

## 1. Analisis Kebutuhan Sistem (System Requirements Analysis)

### 1.1 Kebutuhan Fungsional (Functional Requirements)

1. **Sistem Penggalian (Excavation):** Pemain dapat menggali artefak pada zona siang hari secara aktif (klik/tap cepat) atau pasif (AFK auto-dig).
2. **Sistem RNG & Mutasi:** Server menghitung tingkat kelangkaan (*Common* hingga *Mythic*), pengali ukuran (*Weight*), dan status mutasi (*Normal, Shiny, Giant, Corrupted, Solar, Eclipse*).
3. **Siklus Siang-Malam & Risiko PvP:** Fase Siang (10 menit) aman untuk menggali; Fase Malam (4 menit) mengaktifkan penggandaan koin pasif 3x pada artefak di *Pedestal* sekaligus membuka mekanisme pencurian oleh pemain lain.
4. **Sistem Pertahanan Markas:** Pemain dapat mengunci markas menggunakan *Shield Lock* atau menaruh artefak di *VIP Altar*.
5. **Persistensi Data (DataStore):** Seluruh koin, inventaris artefak, progres *Relic Index*, dan status *Gamepass* tersimpan otomatis secara aman saat pemain keluar atau server *shutdown*.
6. **Monetisasi:** Mendukung pembelian *Gamepass* (permanen) dan *Developer Products* (berulang/server-wide boost).

### 1.2 Kebutuhan Non-Fungsional (Non-Functional Requirements)

* **Keamanan (Anti-Exploit):** Seluruh kalkulasi RNG, penambahan koin, dan validasi jarak pencurian **wajib** dilakukan di Server. Client hanya mengirim permintaan (`RemoteEvent`) dan merender visual.
* **Performa:** Mendukung perangkat Mobile (low-end) dengan membatasi jumlah partikel aktif dan menggunakan *Object Pooling* untuk efek penggalian.
* **Skalabilitas Kode:** Menggunakan paradigma OOP (Class & Metatable di Luau) agar penambahan pulau, artefak, atau mutasi baru cukup dilakukan lewat tabel konfigurasi tanpa mengubah logika inti.

## 2. Perancangan Sistem & Arsitektur OOP (System Design)

### 2.1 Struktur Folder Proyek (Rojo Mapping + ECC)

```text
relic-hunters-nightfall/
├── default.project.json
├── markdown/
│   ├── claude.md
│   └── rencana_pengembangan_analisis_perancangan_sistem_relic_hunters_nightfall.md
└── src/
    ├── shared/               # ReplicatedStorage.Shared
    │   ├── Config/
    │   │   ├── RelicDatabase.luau
    │   │   └── MutationConfig.luau
    │   ├── Classes/
    │   │   └── Relic.luau    # Base Class Artefak (OOP)
    │   └── Utils/
    │       └── Signal.luau   # Custom Event Dispatcher
    ├── server/               # ServerScriptService.Server
    │   ├── Classes/
    │   │   ├── PlayerProfile.luau  # Class pengelola data & sesi pemain
    │   │   └── Pedestal.luau       # Class pengelola altar & pencurian
    │   ├── Services/
    │   │   ├── DiggingService.server.luau
    │   │   ├── DayNightService.server.luau
    │   │   ├── StealingService.server.luau
    │   │   ├── DataStoreService.server.luau
    │   │   └── MonetizationService.server.luau
    │   └── RNGCalculator.luau      # Modul kalkulasi probabilitas
    └── client/               # StarterPlayerScripts.Client
        ├── Controllers/
        │   ├── ExcavationController.client.luau
        │   ├── NightfallController.client.luau
        │   └── UIController.client.luau
        └── Components/
            └── RelicIndexView.luau
```

### 2.2 Diagram Relasi Kelas OOP (Class Blueprint)

* **`Relic` (Base Class):**
  * **Properties:** `Id: string`, `Name: string`, `Rarity: string`, `BaseValue: number`, `Weight: number`, `Mutation: string`, `OwnerId: number`
  * **Methods:** `Relic.new(data)`, `:CalculateFinalValue(): number`, `:GetVisualConfig(): table`, `:Serialize(): table`
* **`PlayerProfile` (Server Class):**
  * **Properties:** `Player: Player`, `Coins: number`, `Inventory: {Relic}`, `RelicIndex: {[string]: boolean}`, `MaxCapacity: number`, `HasVIP: boolean`
  * **Methods:** `PlayerProfile.new(player, savedData)`, `:AddRelic(relic)`, `:RemoveRelic(relicId)`, `:SellRelic(relicId)`, `:UnlockIndex(relicId)`, `:Serialize(): table`
* **`Pedestal` (Server Class):**
  * **Properties:** `Instance: Model`, `OwnerId: number`, `DisplayedRelic: Relic?`, `IsLocked: boolean`, `LockEndTime: number`
  * **Methods:** `Pedestal.new(model, ownerId)`, `:PlaceRelic(relic)`, `:StealRelic(thiefProfile)`, `:Lock(durationSeconds)`, `:CollectPassiveIncome(isNight: boolean)`

### 2.3 Kontrak Ekonomi dan State Fase

* Formula nilai: `BaseValue * WeightMultiplier * MutationMultiplier`.
* `WeightMultiplier`, rentang weight, interval income, pembulatan, batas harga, dan kapasitas inventory harus berada di konfigurasi terpusat. Nilai balance yang belum diputuskan diberi status `TBD`, bukan di-hardcode di service.
* Sumber waktu authoritative adalah server. State fase minimum:
  * `Phase`: `DAY` atau `NIGHT`.
  * `PhaseStartedAt`: timestamp server.
  * `PhaseEndsAt`: timestamp server.
* Transisi resmi hanya `DAY -> NIGHT -> DAY`. Player yang baru join menerima state aktif dari server.
* Client menghitung tampilan countdown dari timestamp server; client tidak boleh mengubah fase atau menentukan multiplier.
* Income pedestal harus memiliki interval/tick yang eksplisit dan hanya diberikan sekali per tick. Stealing yang bersamaan dengan income harus diserialisasi di server.

### 2.4 Kontrak Komunikasi Client-Server (`ReplicatedStorage.Events`)

1. `DigRequest` (`RemoteEvent`) — Client -> Server: Meminta aksi penggalian.
2. `ArtifactFound` (`RemoteEvent`) — Server -> Client: Mengirim data artefak hasil RNG untuk animasi/UI.
3. `PlaceRelicRequest` (`RemoteEvent`) — Client -> Server: Menaruh artefak dari tas ke *Pedestal*.
4. `StealRequest` (`RemoteEvent`) — Client -> Server: Mencoba mencuri artefak dari *Pedestal* lawan saat malam.
5. `PhaseChanged` (`RemoteEvent`) — Server -> All Clients: Memberitahu pergantian Siang/Malam & sisa waktu.
6. `RequestInventory` (`RemoteFunction`) — Client -> Server: Mengambil data tas & *Relic Index* terbaru.

### 2.5 Aturan Kontrak Remote

* Server membuat folder `ReplicatedStorage.Events` dan seluruh Remote di dalamnya saat inisialisasi; client tidak boleh membuat atau mengganti Remote.
* Payload wajib memiliki schema terdokumentasi dan divalidasi berdasarkan tipe sebelum diproses.
* `ProximityPrompt` hanya menjadi pemicu input; seluruh keputusan stealing tetap masuk ke `StealRequest` dan diproses oleh `StealingService`.
* Client tidak mengirim atau menentukan `rarity`, `mutation`, `weight`, `price`, `ownerId`, atau reward. Field tersebut selalu berasal dari server.
* Handler wajib menerapkan cooldown/rate limit dan mengembalikan kegagalan tanpa mengubah state.
* Operasi inventory, pedestal, coin, dan stealing harus atomik terhadap request paralel.

Contoh payload minimum:

```text
DigRequest: { zoneId: string }
PlaceRelicRequest: { relicId: string, pedestalId: string }
StealRequest: { pedestalId: string }
ArtifactFound: { relicId: string, rarity: string, mutation: string, weight: number, finalValue: number }
PhaseChanged: { phase: "DAY" | "NIGHT", startedAt: number, endsAt: number }
```

### 2.6 Kontrak Persistensi DataStore

Schema minimum `RelicHunters_v1`:

```lua
{
    SchemaVersion = 1,
    Coins = 0,
    Inventory = {},
    RelicIndex = {},
    MaxCapacity = 20,
    ShieldLock = {
        IsLocked = false,
        ExpiresAt = 0,
    },
}
```

* Gunakan `UpdateAsync` untuk perubahan data yang dapat bersamaan; bungkus setiap operasi DataStore dengan `pcall` dan retry backoff terbatas.
* Load gagal atau data corrupt tidak boleh menimpa data valid dengan data kosong. Tandai player sebagai read-only atau keluarkan dengan aman.
* Simpan `SchemaVersion` dan sediakan migration function untuk setiap perubahan schema.
* `ProcessReceipt` wajib idempotent; receipt yang sudah diproses tidak boleh memberi reward dua kali.
* Autosave dan `BindToClose` harus menunggu operasi save yang sedang berjalan selesai, dengan batas waktu yang aman.

### 2.7 Strategi Testing dan Acceptance Criteria

Unit test minimum:

* weighted rarity/mutation menghasilkan total bobot 100% dan menolak konfigurasi invalid;
* `Relic:CalculateFinalValue()` mengikuti formula dan pembulatan;
* serialization/deserialization mempertahankan field penting;
* transisi fase tidak melewati state yang tidak valid.

Integration dan multiplayer test minimum:

* request dari luar zona atau di luar jarak ditolak;
* spam `DigRequest` dan `StealRequest` dibatasi cooldown;
* stealing siang hari atau terhadap pedestal terkunci ditolak;
* dua pemain mencuri pedestal yang sama hanya menghasilkan satu transfer;
* client mengirim harga/rarity/mutation palsu tanpa memengaruhi hasil server;
* disconnect, shutdown, dan receipt duplikat tidak menggandakan atau menghilangkan progress.

Playtest wajib mencakup Local Server 4 pemain, PC, mobile, dan perangkat low-end. Setiap fase dianggap selesai hanya jika kriteria terkait lulus dan tidak ada error baru di Output Roblox Studio.

## 3. Alur Kerja Everything Claude Code (ECC Command Pipeline)

Setiap fase pengembangan di bawah dijalankan menggunakan urutan perintah ECC berikut agar kode tetap konsisten, aman, dan terstruktur:

1. **Inisialisasi Proyek:** Jalankan `/project-init` di root folder `relic-hunters-nightfall` untuk mendeteksi stack teknologi (Rojo + Luau), memeriksa `markdown/claude.md`, dan menyiapkan konfigurasi ECC.
2. **Simpan Identitas Sesi (Opsional):** Jalankan `/sessions alias [id] relic-hunters-nightfall` agar sesi pengembangan dapat dilanjutkan keesokan harinya menggunakan `/sessions load relic-hunters-nightfall`.
3. **Buat Dokumen Perencanaan:** Jalankan `/plan markdown/rencana_pengembangan_analisis_perancangan_sistem_relic_hunters_nightfall.md` untuk menyusun rencana implementasi bertahap. Gunakan `/plan-prd` jika ingin menyimpan dokumen PRD formal, atau `/plan-canvas` untuk meninjau arsitektur OOP secara visual di browser. Beri persetujuan sebelum kode ditulis.
4. **Eksekusi Penulisan Kode:** Setelah rencana disetujui, biarkan Claude Code mengeksekusi implementasi tiap fase. Pada tahap ini, *Skills*, *Rules*, dan *Hooks* dari ECC aktif otomatis di latar belakang tanpa perlu memanggil slash command tambahan.
5. **Perbaiki Error Build/Runtime:** Jika muncul error saat kompilasi Rojo atau pengujian *Playtest* di Roblox Studio, jalankan `/build-fix` dengan menyertakan log error.
6. **Tinjau Kualitas Kode:** Setelah satu fase atau fitur selesai dibangun, jalankan `/code-review` untuk memeriksa logika, konsistensi pola OOP, dan potensi *bug*.
7. **Pindai Celah Keamanan:** Jalankan `/security-scan` untuk memastikan tidak ada celah umum, validasi server yang terlewat, atau kredensial rahasia yang tertulis langsung di dalam kode.
8. **Pull Request & Deploy:** Setelah lolos review dan pemindaian keamanan, jalankan `/pr` untuk merangkum perubahan dan menyiapkan *pull request* ke branch utama sebelum *publish* ke Roblox.

## 4. Fase Pengembangan Lengkap (Phase-by-Phase Roadmap)

### Phase 0: Persiapan Lingkungan & Inisialisasi ECC (Hari 1)

**Tujuan:** Memastikan seluruh *toolchain* lokal, Roblox Studio, dan ECC siap digunakan.

* **Langkah Manual & Studio:**
  1. Pastikan `rojo serve` aktif di folder `relic-hunters-nightfall` dan `9router` berjalan di `http://localhost:20128`.
  2. Buat placeholder di Roblox Studio: `DigZone` di `Workspace` dan folder `Pedestals` (`Pedestal_1`–`Pedestal_4` dengan `DisplayPoint`). Folder `Events` dan seluruh Remote dibuat oleh server saat inisialisasi.
  3. Jalankan `git init`, buat `.gitignore`, dan lakukan *commit* awal.
* **ECC Command:**
  * Jalankan `/project-init` untuk menyiapkan konfigurasi ECC dan membaca `markdown/claude.md`.
  * Jalankan `/sessions alias [id] relic-hunters-nightfall` untuk menyimpan identitas sesi.
* **Kriteria Lulus:** Plugin Rojo di Roblox Studio berstatus **Connected** dan konfigurasi ECC aktif.

### Phase 1: Perencanaan & Implementasi Base Class OOP (Hari 2–3)

**Tujuan:** Membangun fondasi data dan objek artefak (`Relic`) yang dapat dipakai ulang oleh server maupun client.

* **ECC Command (Perencanaan):**
  * Jalankan `/plan markdown/rencana_pengembangan_analisis_perancangan_sistem_relic_hunters_nightfall.md` (opsional: `/plan-prd` dan `/plan-canvas`). Tinjau hasil rencana dan setujui sebelum eksekusi.
* **Eksekusi Kode (Otomatis dengan ECC Skills/Rules/Hooks):**
  1. Buat `RelicDatabase.luau` & `MutationConfig.luau` (Common 60%–Mythic 1%, serta mutasi *Normal, Shiny, Giant, Corrupted, Solar, Eclipse*).
  2. Implementasi Class `Relic.luau` dengan `:CalculateFinalValue()` dan `:Serialize()`.
  3. Implementasi `RNGCalculator.luau` menggunakan *weighted random selection*.
* **ECC Command (Verifikasi):**
  * Jalankan `/build-fix` jika ada error sintaks Luau saat disinkronkan Rojo.
  * Jalankan `/code-review` setelah modul selesai dibuat.
* **Kriteria Lulus:** Pengujian di *Command Bar* Studio berhasil mencetak objek `Relic` lengkap dengan harga akhir yang akurat.

### Phase 2: Core Loop Penggalian & Profil Pemain (Hari 4–6)

**Tujuan:** Pemain dapat menggali artefak, menyimpannya di memori server, menjualnya, dan melihat hasilnya di tas.

* **Eksekusi Kode (Otomatis dengan ECC Skills/Rules/Hooks):**
  1. Implementasi Class `PlayerProfile.luau` (koin, kapasitas tas 20/60, auto-sell item Common).
  2. Implementasi `DiggingService.server.luau` (validasi *cooldown* dan jarak ke `DigZone` di server).
  3. Implementasi `ExcavationController.client.luau` (input klik/tap, *Auto-Dig*, notifikasi `ArtifactFound`).
* **ECC Command (Verifikasi):**
  * Jalankan `/build-fix` untuk memperbaiki error *Playtest* jika muncul di Output Roblox Studio.
  * Jalankan `/code-review` untuk memastikan tidak ada *memory leak* pada event listener.
* **Kriteria Lulus:** Pemain dapat menggali, menerima artefak acak dengan mutasi, dan kapasitas tas bertambah hingga batas maksimal.

### Phase 3: Siklus Siang-Malam, Pedestal OOP, & Pencurian (Hari 7–10)

**Tujuan:** Menghidupkan *hook* utama game (risiko sosial fase malam).

* **Eksekusi Kode (Otomatis dengan ECC Skills/Rules/Hooks):**
  1. Implementasi `DayNightService.server.luau` (`DAY` 10 menit, `NIGHT` 4 menit, transisi `Lighting.ClockTime` dengan `TweenService`, broadcast `PhaseChanged`).
  2. Implementasi Class `Pedestal.luau` (klon model artefak, skala *Giant*/partikel, koin pasif 1x siang / 3x malam, `ProximityPrompt` pencurian).
  3. Implementasi `StealingService.server.luau` (validasi fase `NIGHT`, `ShieldLock.IsLocked == false`, jarak < 10 stud, ownership dan inventory tersedia, transfer `Relic` atomik). `ProximityPrompt` hanya memicu `StealRequest`; service ini menjadi satu-satunya executor stealing.
* **ECC Command (Verifikasi):**
  * Jalankan `/build-fix` saat menguji *Local Server (2 Players)* jika terjadi error replikasi.
  * Jalankan `/code-review` dan `/security-scan` untuk memverifikasi validasi anti-exploit pencurian di sisi server.
* **Kriteria Lulus:** Pemain A berhasil menaruh artefak dan pemain B berhasil mencurinya saat malam tiba.

### Phase 4: Persistensi DataStore & Monetisasi (Hari 11–13)

**Tujuan:** Menjamin keamanan progres pemain dan kesiapan pendapatan game.

* **Eksekusi Kode (Otomatis dengan ECC Skills/Rules/Hooks):**
  1. Implementasi `DataStoreService.server.luau` (`RelicHunters_v1`, `UpdateAsync`, `pcall()` + bounded retry backoff, *auto-save* 3 menit, schema migration, dan `BindToClose`).
  2. Implementasi `MonetizationService.server.luau` (`UserOwnsGamePassAsync` dan idempotent `ProcessReceipt` dengan receipt deduplication).
* **ECC Command (Verifikasi):**
  * Jalankan `/code-review` untuk memastikan penanganan *idempotency* pada `ProcessReceipt`.
  * Jalankan `/security-scan` untuk memastikan tidak ada *hardcoded secret* atau celah manipulasi saldo.
* **Kriteria Lulus:** Koin dan daftar artefak tetap tersimpan setelah keluar dan masuk kembali ke server pengujian.

### Phase 5: Antarmuka Pengguna (UI), Efek Visual & Polish (Hari 14–17)

**Tujuan:** Meningkatkan retensi dan daya tarik visual sesuai standar game viral Roblox.

* **Eksekusi Kode:**
  1. Implementasi HUD Utama (timer Siang/Malam, Koin, Tas, tombol *Shield Lock*).
  2. Implementasi `RelicIndexView.luau` (grid kartu, siluet `???`, badge mutasi).
  3. Integrasi `ParticleEmitter`, `Highlight`, dan efek suara khusus mutasi *Eclipse*.
* **ECC Command (Verifikasi):**
  * Jalankan `/build-fix` jika ditemukan error pada referensi objek UI.
* **Kriteria Lulus:** Seluruh UI responsif pada resolusi layar HP maupun PC menggunakan `Scale`.

### Phase 6: QA Testing, Audit Keamanan & Pull Request (Hari 18–20)

**Tujuan:** Memastikan game bebas *bug* kritis dan siap dirilis ke publik.

1. **Stress Test Multi-Pemain:** Uji di *Local Server* dengan 4 pemain bersamaan untuk mengecek potensi *race condition* saat pencurian.
2. **Final Quality & Security Check:**
   * Jalankan `/code-review` menyeluruh pada branch fitur.
   * Jalankan `/security-scan` untuk audit akhir seluruh endpoint `RemoteEvent` dan `RemoteFunction`.
3. **Pull Request & Deploy:**
   * Jalankan `/pr` untuk merangkum seluruh perubahan dan menyiapkan *pull request* ke branch utama.
   * Gabungkan kode (*merge*), pasang thumbnail & ikon *key art* di Roblox Studio, lalu lakukan *Publish* dan *Soft Launch*.
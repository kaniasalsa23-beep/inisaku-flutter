<div align="center">

# Ini Saku

**Aplikasi pencatatan keuangan pribadi lintas platform berbasis Flutter (Material 3) untuk Mobile dan Desktop/Web.**

Dilengkapi dukungan Tema Malam (Dark Mode) dan Tema Siang (Light Mode) kontras tinggi, visualisasi grafik interaktif (`fl_chart`), referensi kurs mata uang (`open.er-api.com`) dengan *cache* lokal, serta persistensi data lokal (`shared_preferences`) yang terisolasi per pengguna.

![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.5-0175C2?style=flat-square&logo=dart&logoColor=white)
![State Management](https://img.shields.io/badge/State%20Management-Provider%20%5E6.1.2-A3E635?style=flat-square&labelColor=111315)
![Tests](https://img.shields.io/badge/Tests-4%20Passed%20(widget__test.dart)-4D7C0F?style=flat-square&labelColor=111315)
![Version](https://img.shields.io/badge/Version-1.0.0%2B1-FACC15?style=flat-square&labelColor=111315)

</div>

---

## Daftar Isi

- [Fitur Utama](#fitur-utama)
- [Akun Awal & Kebijakan Data](#akun-awal--kebijakan-data)
- [Pola Pikir & Perancangan Arsitektur](#pola-pikir--perancangan-arsitektur)
- [Alur Utama Aplikasi](#alur-utama-aplikasi)
- [Desain & Sistem Visual](#desain--sistem-visual)
- [Struktur Proyek](#struktur-proyek)
- [Menjalankan, Pengujian & Troubleshooting](#menjalankan-pengujian--troubleshooting)

---

## Fitur Utama

- **Autentikasi Lokal & Isolasi Data** — Halaman Login dan Register dengan validasi form, penyimpanan sesi aktif (`inisaku_active_email`), serta pemisahan data transaksi, target, dan riwayat tabungan berdasarkan email pengguna.
- **Dashboard Keuangan Responsif** — Kartu Total Saldo (`HeroBalanceCard`), ringkasan Total Pemasukan & Total Pengeluaran, **Grafik Arus Kas 6 Bulan** (`BarChart` dari `fl_chart`), widget **Kurs Mata Uang** (`USD`, `SGD`, `EUR` ke `IDR`), ringkasan Target Utama, dan daftar transaksi terakhir.
- **Riwayat Transaksi (CRUD)** — Pencarian *real-time* berdasarkan judul/kategori/catatan, filter (`Semua`, `Pemasukan`, `Pengeluaran`), serta aksi tambah, ubah, dan hapus transaksi (tampilan kartu di Mobile, tabel terstruktur di Desktop).
- **Form Transaksi** — Pilihan tipe `Pengeluaran` / `Pemasukan`, input nominal numerik, chip kategori dinamis, pemilih tanggal, catatan opsional, dan validasi input.
- **Target Tabungan** — **Grafik Pertumbuhan Tabungan 6 Bulan** (`LineChart` dengan area gradasi dari `fl_chart`), KPI progres keseluruhan (Desktop), CRUD target tabungan, dan aksi **`+ Nabung`** yang terintegrasi langsung ke saldo utama dan riwayat transaksi.
- **Profil & Preferensi** — Kartu identitas pembuat aplikasi, indikator sesi aktif, tombol *switch* Mode Malam/Siang yang persisten, serta tombol Logout dengan dialog konfirmasi.

---

## Akun Awal & Kebijakan Data

Aplikasi menyiapkan satu akun awal di `StorageService` agar alur pencatatan keuangan dengan riwayat 6 bulan dan target tabungan dapat langsung digunakan tanpa konfigurasi server:

| Atribut | Konstanta di `StorageService` | Nilai |
| :--- | :--- | :--- |
| **Nama** | `defaultUserName` | `Kania Salsabila` |
| **Email** | `defaultUserEmail` | `kania@inisaku.id` |
| **Password** | `defaultUserPassword` | `password123` |

### Seeding Idempoten (`!prefs.containsKey(...)`)

- `StorageService.seedInitialDataIfNeeded()` hanya mendaftarkan akun awal ke key `inisaku_users` apabila key tersebut belum ada atau kosong.
- `StorageService.seedInitialFinanceDataIfMissing(email)` memeriksa keberadaan tiga key `SharedPreferences` per pengguna secara terpisah:
  - `inisaku_tx_<email>` — riwayat transaksi awal (**17 transaksi** dalam rentang 6 bulan dengan saldo bersih awal **`Rp 24.500.000`**; pemasukan `Rp 46.850.000` dan pengeluaran `Rp 22.350.000`).
  - `inisaku_goals_<email>` — target tabungan awal (total terkumpul **`Rp 17.200.000`** dari target **`Rp 33.000.000`**, atau **52%**).
  - `inisaku_savings_hist_<email>` — 6 titik `SavingsHistoryPoint` bulanan untuk grafik pertumbuhan tabungan.
- Data dari `DummyDataFixture.build()` **hanya** ditulis jika `!prefs.containsKey(...)` bernilai `true`. Jika pengguna menghapus seluruh data hingga tersimpan sebagai array kosong (`[]`), key tetap ada sehingga aplikasi **tidak** akan menimpa ulang data tersebut saat dijalankan kembali.

**Daftar Target Tabungan Awal (`DummyDataFixture.build()`):**

| ID Target | Nama Target | Ikon (`iconKey`) | Terkumpul | Target | Progres |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `goal_iphone_burgundy` | **iPhone Burgundy** | `phone` | `Rp 6.500.000` | `Rp 18.000.000` | `36%` |
| `goal_dana_darurat` | **Dana Darurat** | `shield` | `Rp 7.500.000` | `Rp 10.000.000` | `75%` |
| `goal_liburan` | **Liburan Akhir Tahun** | `plane` | `Rp 3.200.000` | `Rp 5.000.000` | `64%` |

### Kebijakan Registrasi Akun Baru

- Halaman `RegisterScreen` tidak menampilkan nominal uang maupun saldo fiktif (terverifikasi pada `test/widget_test.dart`).
- Validasi registrasi: nama minimal **3 karakter**, email wajib valid (mengandung `@` dan `.`) dan belum terdaftar, password minimal **8 karakter** (saat login: minimal **6 karakter**).
- Setiap akun baru hasil registrasi dimulai dalam kondisi ***empty state*** bersih: saldo `Rp 0`, belum ada transaksi (`[]`), dan belum ada target tabungan (`[]`).

---

## Pola Pikir & Perancangan Arsitektur

### 1. Single Source of Truth di `FinanceProvider`

Seluruh metrik finansial utama diturunkan langsung dari satu sumber data `_transactions` di dalam `FinanceProvider` untuk mencegah inkonsistensi state dan *double-counting*:

| Getter | Perhitungan dari `_transactions` |
| :--- | :--- |
| `totalIncome` | Jumlah `amount` seluruh transaksi bertipe `TransactionType.income`. |
| `totalExpense` | Jumlah `amount` seluruh transaksi bertipe `TransactionType.expense`. |
| `totalBalance` | `totalIncome - totalExpense`. |
| `currentMonthIncome` | Total pemasukan dengan `date.year` & `date.month` sama dengan bulan berjalan. |
| `currentMonthExpense` | Total pengeluaran dengan `date.year` & `date.month` sama dengan bulan berjalan. |
| `sixMonthCashFlow` | Agregasi `MonthlyCashFlow` (pemasukan vs pengeluaran) untuk 6 bulan terakhir. |
| `filteredTransactions` | Hasil filter `TransactionFilter` (`all`, `income`, `expense`) dan pencarian (`title`, `category`, `note`) dari `recentTransactions` yang terurut terbaru. |

Sementara itu, agregasi tabungan (`totalSavedAmount`, `totalTargetAmount`, `overallSavingsPercentage`, `primaryGoal`) diturunkan dari `_goals`, dan `sixMonthSavingsGrowth` menggabungkan titik historis `_savingsHistory` dengan `totalSavedAmount` untuk bulan berjalan.

### 2. Integrasi Aksi `+ Nabung` (`depositToGoal`)

Saat pengguna menekan **`+ Nabung`** pada kartu target tabungan di `SavingsScreen` (dengan opsi nominal cepat `Rp 50.000`, `Rp 100.000`, `Rp 250.000`, `Rp 500.000` atau input manual), `FinanceProvider.depositToGoal(goalId, amount)` menjalankan langkah atomik berikut:

1. **Validasi input & sesi**: menolak jika sesi tidak aktif (`_userEmail == null`), `amount <= 0`, atau target tidak ditemukan.
2. **Validasi kecukupan saldo**: jika `amount > totalBalance`, proses dibatalkan dan mengembalikan pesan error `"Saldo tidak mencukupi. Saldo tersedia: <saldo>."`.
3. **Pembaruan target**: menambah `savedAmount` pada target yang dipilih menggunakan `copyWith`.
4. **Pencatatan 1 transaksi tunggal**: menyisipkan tepat **1** `TransactionModel` baru ke `_transactions`:
   - `id`: `tx_save_<microsecondsSinceEpoch>`
   - `title`: `Setoran Nabung - <Nama Target>`
   - `type`: `TransactionType.expense`
   - `category`: `Tabungan`
   - `date`: waktu setoran (`DateTime.now()`)
   - `note`: `Setoran ke target tabungan <Nama Target>`
5. **Pengurangan saldo utama tepat 1×**: karena `totalBalance` dihitung dari `_transactions`, satu transaksi `expense` ini otomatis mengurangi saldo utama tepat satu kali tanpa pengurangan manual ganda.
6. **Sinkronisasi riwayat tabungan**: memanggil `_syncCurrentMonthSavingsHistory()` untuk memperbarui/menambahkan `SavingsHistoryPoint` bulan berjalan (`YYYY-MM`).
7. **Persistensi & notifikasi UI**: menyimpan `_transactions`, `_goals`, dan `_savingsHistory` melalui `StorageService`, lalu memanggil `notifyListeners()`.

### 3. Pembersihan UI (`ProfileScreen`)

Tombol debug `Muat Data Dummy` pada halaman Profil dan helper `loadDummyFixture()` di `FinanceProvider` telah dihapus secara permanen. Halaman Profil kini fokus pada identitas pembuat, indikator sesi aktif, pengaturan `Mode Malam`, dan tombol `Logout dari Akun`.

### 4. Responsivitas Mobile vs Desktop (`>= 768px`) & Pencegahan `RenderFlex` Overflow

`ResponsiveShell` menggunakan breakpoint `desktopBreakpoint = 768.0`:

| Dimensi Viewport | Navigasi Utama | Tata Letak Layar |
| :--- | :--- | :--- |
| **Mobile (`< 768px`)** | `_MobileBottomNav` 5 tab (`Beranda`, `Riwayat`, `Target`, `Tambah`, `Profil`) | Auth vertikal; Dashboard satu kolom; Riwayat berbasis `TransactionItemCard`; Target satu kolom vertikal. |
| **Desktop / Web (`>= 768px`)** | `_DesktopSidebarRail` selebar `230px` + panel status sinkronisasi / jumlah transaksi | `AuthSplitLayout` dua kolom (`flex: 52 / 48`, adaptasi padat `< 1024px`); Dashboard grid 2 kolom (`flex: 132 / 100`); Riwayat berbasis tabel (`_DesktopTableRow`); Form Transaksi 2 kolom (`maxWidth: 780`); Target menggunakan `GridView.builder` (`3` kolom pada `>= 1100px`, `2` kolom pada `768–1099px`, `mainAxisExtent: 175`). |

**Teknik pencegahan `RenderFlex` overflow yang diterapkan di kode:**
- Membungkus teks fleksibel dalam `Row` dengan `Expanded` dan menerapkan `maxLines: 1` + `overflow: TextOverflow.ellipsis` pada judul, label, dan nominal.
- Menggunakan `Wrap` (bukan `Row` statis) untuk tautan Auth, filter pills, chip kategori, preset setoran `+ Nabung`, dan pilihan ikon target.
- Membungkus konten layar & dialog dengan `SingleChildScrollView` serta `ConstrainedBox` agar tetap rapi di layar sempit maupun lebar.
- Menetapkan `errorMaxLines: 2` pada input nominal dialog `+ Nabung` agar pesan validasi saldo terpotong rapi ke baris kedua.

### 5. Diagram Arsitektur & Alur Data

```mermaid
flowchart TD
    subgraph UI["Presentation Layer (lib/screens & lib/widgets)"]
        AuthUI["LoginScreen / RegisterScreen<br/>(AuthSplitLayout >= 768px)"]
        Shell["ResponsiveShell<br/>(BottomNav < 768px | SidebarRail >= 768px)"]
        Dash["DashboardScreen<br/>(HeroCard, CashFlowChart, CurrencyRatesCard)"]
        Hist["HistoryScreen<br/>(Search, Filter, CRUD)"]
        Save["SavingsScreen<br/>(SavingsGrowthChart, + Nabung Dialog)"]
        Form["TransactionFormScreen<br/>(Tambah / Edit Transaksi)"]
        Prof["ProfileScreen<br/>(Identitas, Switch Tema, Logout)"]
    end

    subgraph State["State Management (Provider)"]
        AuthP["AuthProvider"]
        FinP["FinanceProvider<br/>(Single Source of Truth: _transactions & _goals)"]
        CurP["CurrencyProvider"]
        ThemeP["ThemeProvider"]
    end

    subgraph Services["Services & External Sources"]
        Storage["StorageService<br/>(SharedPreferences + Seeding Idempoten)"]
        CurSvc["CurrencyService<br/>(GET open.er-api.com/v6/latest/IDR, timeout 8s)"]
        Fixture["DummyDataFixture<br/>(Data Awal Akun Kania)"]
    end

    AuthUI --> AuthP
    Shell --> Dash & Hist & Save & Form & Prof
    Dash & Hist & Save & Form --> FinP
    Dash & Shell --> CurP
    Prof & Dash & AuthUI --> ThemeP

    AuthP -->|"addListener(_syncUserFinanceData)"| FinP
    AuthP --> Storage
    FinP --> Storage
    ThemeP --> Storage
    CurP --> CurSvc
    CurSvc -->|"Simpan / Baca Cache"| Storage
    Storage -.->|"Hanya jika !prefs.containsKey(...)"| Fixture
```

---

## Alur Utama Aplikasi

```text
Auth (Login / Register)
  └─► Dashboard (Beranda)
        ├──► Tambah Transaksi ──► Simpan ──► Riwayat Transaksi
        ├──► Target Tabungan (Savings)
        │      ├──► Tambah / Edit / Hapus Target
        │      └──► + Nabung (validasi saldo)
        │             ├──► Tambah savedAmount target
        │             ├──► Catat 1 transaksi expense ("Tabungan")
        │             └──► Perbarui saldo utama, grafik & StorageService
        ├──► Riwayat (History)
        │      └──► Pencarian, Filter (Semua/Pemasukan/Pengeluaran), Edit & Hapus
        └──► Profil (Profile)
               ├──► Identitas pembuat & sesi aktif
               ├──► Toggle Mode Malam / Siang
               └──► Logout (dialog konfirmasi) ──► Auth (Login)
```

1. **Auth** — `_RootGate` memeriksa sesi melalui `AuthProvider.loadSession()`. Pengguna dapat masuk menggunakan akun awal (`kania@inisaku.id` / `password123`) atau mendaftar akun baru yang mulai dari *empty state*.
2. **Dashboard** — Setelah login, `_syncUserFinanceData()` di `main.dart` memanggil `FinanceProvider.loadForUser(email)`. Pengguna langsung melihat Total Saldo, Pemasukan/Pengeluaran, Grafik Arus Kas 6 Bulan, Kurs Mata Uang (`USD`/`SGD`/`EUR`), Target Utama, dan transaksi terakhir.
3. **Savings (`+ Nabung`)** — Pengguna memantau Grafik Pertumbuhan Tabungan 6 Bulan, mengelola target, dan menyetor dana ke target lewat dialog **`+ Nabung`** dengan validasi kecukupan saldo.
4. **History** — Transaksi biasa maupun transaksi hasil `+ Nabung` (`Setoran Nabung - <Nama Target>`) tampil di Riwayat lengkap dengan pencarian, filter, ubah, dan hapus.
5. **Profile** — Pengguna melihat informasi pembuat aplikasi (`Kania Salsabila`, NIM `231011400001`, Kelas `05TPLP001`, Teknik Informatika) dan sesi aktif, beralih Tema Malam/Siang, atau Logout kembali ke halaman Login.

---

## Desain & Sistem Visual

Spesifikasi lengkap blueprint 17 frame (Mobile & Desktop) tersedia di [DESIGN.md](DESIGN.md) dan pratinjau HTML/CSS di [ui_mockup/index.html](ui_mockup/index.html).

- **Konsep**: High-Contrast Neo-Fintech (Flat UI berbasis border `1px` tanpa bayangan berat).
- **Tipografi**: `Plus Jakarta Sans` via `google_fonts` (`^6.2.1`) dengan `FontFeature.tabularFigures()` (`AppTheme.tabular`) pada seluruh nominal mata uang dan angka sumbu grafik.
- **Visualisasi Grafik**: `fl_chart` (`^0.70.2`) — `BarChart` untuk arus kas 6 bulan (`CashFlowChart`) dan `LineChart` berkurva dengan area gradasi untuk pertumbuhan tabungan (`SavingsGrowthChart`), lengkap dengan tooltip interaktif.
- **Radius Sudut (`AppRadius`)**: Hero Card `20px`, Card Reguler/Chart `16px`, Input/Button `12px`, Pill/Chip/Progress Bar `999px`.

| Token | Hex | Peran |
| :--- | :--- | :--- |
| **Dollar Lime** | `#A3E635` | CTA utama, tab/pill aktif, bar pemasukan, garis grafik tabungan (teks di atasnya `#111315`) |
| **Dollar Deep** | `#4D7C0F` | Warna positif (pemasukan & persentase) pada Light Mode |
| **Bullion Gold** | `#FACC15` | Aksen Hero Saldo, kartu kurs, dan border profil pada Dark Mode |
| **Rich Gold** | `#CA8A04` | Aksen Hero Saldo, kartu kurs, dan border profil pada Light Mode |
| **Expense Red** | `#EF4444` | Nominal pengeluaran, bar pengeluaran, aksi hapus, dan Logout |
| **Dark Surface** *(Default)* | `#111315` / `#1C1F24` / `#2A2E37` | Background / Card / Border (`Text`: `#F8FAFC`, `Sub`: `#94A3B8`) |
| **Light Surface** | `#F3F5F7` / `#FFFFFF` / `#E2E8F0` | Background / Card / Border (`Text`: `#0F172A`, `Sub`: `#64748B`) |

**Integrasi Kurs Mata Uang (`CurrencyService`):**
- Endpoint: `https://open.er-api.com/v6/latest/IDR` (timeout **8 detik**).
- Jika berhasil, kurs `USD`, `SGD`, dan `EUR` (`1 / rate`) disimpan ke key `inisaku_currency_cache`.
- Jika gagal atau *offline*, aplikasi membaca *cache* lokal terlebih dahulu, dan jatuh ke nilai cadangan `CurrencyRatesModel.fallback()` (`USD: Rp 16.250`, `SGD: Rp 12.100`, `EUR: Rp 17.600`) dengan indikator `Offline Cache`.

---

## Struktur Proyek

```text
lib/
├── main.dart                                # Entry point, MultiProvider, _RootGate & _MainShell
├── models/
│   ├── currency_rate_model.dart             # Model kurs USD/SGD/EUR ke IDR & fallback offline
│   ├── savings_goal_model.dart              # Model target tabungan & SavingsHistoryPoint
│   ├── transaction_model.dart               # Model transaksi & enum TransactionType
│   └── user_model.dart                      # Model pengguna lokal
├── providers/
│   ├── auth_provider.dart                   # Autentikasi, sesi aktif & validasi registrasi
│   ├── currency_provider.dart               # State loading & data kurs mata uang
│   ├── finance_provider.dart                # Single source of truth transaksi, target & + Nabung
│   └── theme_provider.dart                  # State Tema Malam (Dark) / Tema Siang (Light)
├── screens/
│   ├── auth/
│   │   ├── auth_split_layout.dart           # Layout split-screen 2 kolom khusus Desktop (>= 768px)
│   │   ├── login_screen.dart                # Form Login responsif
│   │   └── register_screen.dart             # Form Registrasi tanpa saldo fiktif
│   ├── dashboard/
│   │   └── dashboard_screen.dart            # Ringkasan saldo, grafik arus kas, kurs & target utama
│   ├── history/
│   │   └── history_screen.dart              # Pencarian, filter & CRUD transaksi (list/tabel)
│   ├── profile/
│   │   └── profile_screen.dart              # Identitas pembuat, sesi aktif, tema & Logout
│   ├── savings/
│   │   └── savings_screen.dart              # Grafik pertumbuhan tabungan, CRUD target & + Nabung
│   └── transaction_form/
│       └── transaction_form_screen.dart     # Form tambah/edit pemasukan & pengeluaran
├── services/
│   ├── currency_service.dart                # Client HTTP open.er-api.com + fallback cache lokal
│   └── storage_service.dart                 # Persistensi SharedPreferences & seeding idempoten
├── theme/
│   └── app_theme.dart                       # AppColors, AppRadius, IniSakuColors & ThemeData
├── utils/
│   ├── dummy_data_fixture.dart              # Data awal akun Kania (17 transaksi, 3 target, 6 bulan)
│   └── formatters.dart                      # Formatter Rupiah, ribuan, ringkas jutaan & tanggal
└── widgets/
    ├── cash_flow_chart.dart                 # BarChart fl_chart arus kas 6 bulan
    ├── currency_rates_card.dart             # Kartu kurs USD/SGD/EUR + tombol refresh
    ├── hero_balance_card.dart               # Kartu gradasi Total Saldo
    ├── responsive_shell.dart                # Switcher BottomNav (< 768px) & SidebarRail (>= 768px)
    ├── savings_goal_card.dart               # Kartu target dengan progress bar & tombol + Nabung
    ├── savings_growth_chart.dart            # LineChart fl_chart pertumbuhan tabungan + KPI Desktop
    ├── transaction_item_card.dart           # Kartu item transaksi & ikon kategori
    └── wallet_badge.dart                    # Logo dompet berbingkai emas & SakuIconButton

test/
└── widget_test.dart                         # 4 pengujian otomatis (Mobile, Desktop/+ Nabung, seeding & idempotensi)
```

---

## Menjalankan, Pengujian & Troubleshooting

### Prasyarat

- **Flutter SDK** dengan dukungan **Dart `^3.13.5`** (sesuai `pubspec.yaml`).
- **Google Chrome** untuk target Web/Desktop, atau emulator/perangkat Android/iOS/Windows.

### Perintah Utama

Jalankan perintah berikut dari direktori root repositori:

```powershell
# 1. Unduh seluruh dependensi
flutter pub get

# 2. Analisis kode statis (linting)
flutter analyze

# 3. Jalankan seluruh unit & widget test
flutter test

# 4. Jalankan aplikasi di browser Chrome (Web/Desktop)
flutter run -d chrome
```

### Cakupan Pengujian (`test/widget_test.dart`)

| Kasus Uji | Cakupan Verifikasi |
| :--- | :--- |
| `Mobile (390x844): Auth, Register without Rp, CRUD & Logout` | Layout mobile, halaman Register tanpa nominal `Rp `, *empty state* akun baru, tambah transaksi, navigasi Profil, dan Logout. |
| `Desktop (1280x800): Split-screen Auth & NavigationRail Dashboard` | Auth *split-screen*, `NavigationRail`, tambah target, validasi gagal `+ Nabung` saat saldo `Rp 0`, setor `+ Nabung` setelah ada saldo, pencatatan transaksi `Setoran Nabung - Dana Darurat`, serta pemotongan saldo tepat 1×. |
| `Initial seeded account loads iPhone Burgundy & history` | Login akun awal (`kania@inisaku.id`), verifikasi saldo awal `Rp 24.500.000`, total tabungan `Rp 17.200.000`, dan target `iPhone Burgundy`, `Dana Darurat`, serta `Liburan Akhir Tahun`. |
| `Seeded data is not overwritten once explicitly cleared` | Memastikan seeding idempoten tidak menimpa data kosong (`[]`) yang sudah tersimpan. |

### Catatan Windows PowerShell

Pada **Windows PowerShell 5.1**, operator chaining `&&` tidak didukung dan akan menghasilkan error sintaks. Gunakan `;` atau jalankan perintah pada baris terpisah:

```powershell
# Benar di PowerShell 5.1 (baris terpisah atau titik koma)
flutter pub get; flutter analyze; flutter test
```

### Troubleshooting Umum

- **Kurs menampilkan `Offline Cache` / nilai cadangan**: Perangkat tidak terhubung ke internet, firewall memblokir `open.er-api.com`, atau request melewati batas timeout `8` detik. Klik ikon *refresh* pada kartu Kurs Mata Uang saat koneksi kembali tersedia.
- **Data lokal di browser Chrome ingin di-reset ke kondisi awal**: Hapus *Site Data / Local Storage* untuk alamat `localhost` aplikasi di Chrome DevTools (`Application` → `Storage` → `Clear site data`), lalu muat ulang aplikasi agar `seedInitialDataIfNeeded()` berjalan ulang.
- **Dependensi atau *build cache* bermasalah**: Jalankan `flutter clean; flutter pub get`.

### Panduan Commit & Push ke `origin/main`

```powershell
# Periksa perubahan file
git status

# Staging dan commit perubahan
git add README.md
git commit -m "Docs: perbarui README dengan arsitektur, alur, dan panduan lengkap Ini Saku"

# Push ke branch utama
git push origin main
```

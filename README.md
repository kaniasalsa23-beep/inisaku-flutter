# Ini Saku

**Ini Saku** adalah aplikasi pencatatan keuangan pribadi berbasis **Flutter (Material 3)** dengan tata letak responsif untuk **Mobile** dan **Desktop/Web**, dilengkapi dukungan **Tema Malam (Dark Mode)** dan **Tema Siang (Light Mode)**, visualisasi grafik keuangan interaktif (`fl_chart`), penyimpanan lokal persisten (`shared_preferences`), serta referensi kurs mata uang (`open.er-api.com`).

---

## Fitur Utama

- **Autentikasi Lokal**: Halaman Login & Register dengan validasi form, sesi aktif tersimpan di perangkat, serta pemisahan data antar pengguna berdasarkan email.
- **Dashboard Keuangan**: Kartu Total Saldo, ringkasan Total Pemasukan & Total Pengeluaran, **Grafik Arus Kas 6 Bulan** (Bar Chart), widget **Kurs Mata Uang** (`USD`, `SGD`, `EUR` ke `IDR` dengan cache lokal), ringkasan **Target Utama**, dan daftar transaksi terakhir.
- **Riwayat Transaksi (CRUD)**: Pencarian real-time berdasarkan judul/kategori/catatan, filter (`Semua`, `Pemasukan`, `Pengeluaran`), serta aksi tambah, ubah, dan hapus transaksi.
- **Form Transaksi**: Pilihan tipe `Pengeluaran` / `Pemasukan`, chip kategori, pemilihan tanggal, catatan opsional, dan validasi nominal.
- **Target Tabungan**: **Grafik Pertumbuhan Tabungan 6 Bulan** (Line/Area Chart), ringkasan progres keseluruhan, CRUD target tabungan, serta aksi **+ Nabung** yang terintegrasi langsung ke saldo utama dan riwayat transaksi.
- **Profil & Preferensi**: Identitas pembuat aplikasi, informasi sesi aktif, switch Mode Malam/Siang, dan tombol Logout dengan dialog konfirmasi.

---

## Akun Awal & Kebijakan Data

Aplikasi menyiapkan satu akun awal untuk langsung mencoba alur pencatatan keuangan yang sudah terisi riwayat dan target tabungan:

| Atribut | Nilai |
| :--- | :--- |
| **Nama** | Kania Salsabila |
| **Email** | `kania@inisaku.id` |
| **Password** | `password123` |

### Seeding Idempoten & Registrasi Akun Baru
- **Seeding Idempoten**: `StorageService.seedInitialDataIfNeeded()` hanya membuat akun awal jika daftar pengguna (`inisaku_users`) belum pernah tersimpan. Data keuangan awal akun tersebut (riwayat transaksi 6 bulan, target tabungan termasuk **iPhone Burgundy**, **Dana Darurat**, dan **Liburan Akhir Tahun**, serta riwayat pertumbuhan tabungan) hanya di-seed oleh `seedInitialFinanceDataIfMissing()` apabila key `SharedPreferences` terkait belum ada (`!prefs.containsKey(...)`). Jika pengguna sengaja menghapus seluruh data hingga kosong (`[]`), data tidak akan ditimpa ulang saat aplikasi dimuat kembali.
- **Register Tanpa Saldo Fiktif**: Halaman Registrasi tidak menampilkan nominal uang/saldo fiktif, dan setiap akun baru hasil registrasi dimulai dalam kondisi bersih (`Rp 0`, belum ada transaksi, belum ada target tabungan).

---

## Pola Pikir & Perancangan

1. **Single Source of Truth untuk Saldo & Arus Kas**  
   Seluruh angka finansial utama (`totalIncome`, `totalExpense`, `totalBalance`, `currentMonthIncome`, `currentMonthExpense`, dan `sixMonthCashFlow`) dihitung langsung dari daftar `_transactions` pada `FinanceProvider`. Dengan satu sumber kebenaran ini, perubahan dari halaman Form Transaksi, Riwayat (edit/hapus), maupun setoran tabungan selalu sinkron secara otomatis.

2. **Integrasi Aksi `+ Nabung` ke Riwayat, Pemotongan Saldo, & Validasi**  
   Saat pengguna menyetor melalui dialog **+ Nabung** (`depositToGoal` pada `FinanceProvider`):
   - Memvalidasi sesi aktif, nominal `> 0`, keberadaan target, dan kecukupan saldo (`amount > totalBalance` menampilkan pesan error jelas: `"Saldo tidak mencukupi. Saldo tersedia: <saldo>."`).
   - Menambah `savedAmount` pada target terkait dan menyinkronkan titik pertumbuhan tabungan bulan berjalan.
   - Mencatat tepat **satu** transaksi baru bertipe `TransactionType.expense`, berkategori `Tabungan`, dengan judul `"Setoran Nabung - <nama target>"` dan tanggal saat ini.
   - Karena saldo dan arus kas hanya diturunkan dari `_transactions`, nominal setoran otomatis memotong saldo utama tepat satu kali (menghindari *double-counting*).

3. **Antarmuka Bersih Tanpa Tombol `Muat Data Dummy`**  
   Tombol debug `Muat Data Dummy` pada halaman Profil beserta handler `loadDummyFixture()` di `FinanceProvider` telah dihapus agar antarmuka tetap ringkas, konsisten, dan tidak memicu penimpaan data pengguna.

4. **Adaptasi Responsif Mobile & Desktop/Web (`>= 768px`)**  
   - **Mobile (`< 768px`)**: Layout satu kolom dengan `BottomNavigationBar` 5 tab (`Beranda`, `Riwayat`, `Target`, `Tambah`, `Profil`), serta halaman Login/Register vertikal.
   - **Desktop / Web (`>= 768px`)**: Auth menggunakan tata letak *split-screen* dua kolom; halaman utama menggunakan `NavigationRail` sidebar kiri selebar `230px` dengan status kurs API, grid dashboard dua kolom, tampilan riwayat lebar, dan grid kartu target tabungan multi-kolom.

---

## Alur Utama Aplikasi

1. **Login / Register** → Masuk menggunakan akun awal (`kania@inisaku.id` / `password123`) atau daftar akun baru melalui `Daftar Sekarang`.
2. **Beranda (Dashboard)** → Memantau Total Saldo, perbandingan Pemasukan & Pengeluaran, Grafik Arus Kas 6 Bulan, Kurs Mata Uang (`USD`/`SGD`/`EUR`), dan progres Target Utama.
3. **Tambah Transaksi** → Mencatat pemasukan atau pengeluaran baru yang langsung tersimpan secara lokal dan memperbarui Dashboard & Riwayat.
4. **Riwayat Transaksi** → Mencari, memfilter, mengedit, atau menghapus catatan transaksi.
5. **Target Tabungan** → Membuat target baru, mengubah/menghapus target, memantau Grafik Pertumbuhan Tabungan, dan menekan **+ Nabung** untuk memindahkan dana dari saldo utama ke target.
6. **Profil** → Mengganti Mode Malam/Siang, melihat informasi pembuat & sesi aktif, atau melakukan Logout.

---

## Desain & Sistem Visual

Acuan lengkap blueprint desain tersedia di [DESIGN.md](DESIGN.md) dan mockup interaktif di [ui_mockup/index.html](ui_mockup/index.html).

- **Konsep**: High-Contrast Neo-Fintech (Flat UI dengan border `1px`).
- **Tipografi**: `Plus Jakarta Sans` (`google_fonts`) dengan `tabularFigures` untuk seluruh nominal mata uang dan angka grafik agar kolom angka sejajar rapi.
- **Palet Warna Utama**:
  - **Dollar Lime** `#A3E635` — CTA utama, tab/pill aktif, bar pemasukan, grafik tabungan (teks di atasnya `#111315`).
  - **Dollar Deep** `#4D7C0F` — Aksen positif pada Light Mode.
  - **Bullion Gold** `#FACC15` / **Rich Gold** `#CA8A04` — Aksen Hero Saldo, kartu kurs, dan border profil.
  - **Expense Red** `#EF4444` — Pengeluaran, bar pengeluaran, aksi hapus, dan Logout.
  - **Dark Mode (Default)**: Background `#111315`, Card `#1C1F24`, Border `#2A2E37`, Text `#F8FAFC`, Sub `#94A3B8`.
  - **Light Mode**: Background `#F3F5F7`, Card `#FFFFFF`, Border `#E2E8F0`, Text `#0F172A`, Sub `#64748B`.
- **Border Radius**: Hero Card `20px`, Card Reguler/Chart `16px`, Input/Button `12px`, Pill/Chip/Progress Bar `999px`.

---

## Struktur Folder

```text
lib/
├── main.dart                     # Entry point, MultiProvider, RootGate & MainShell
├── models/                       # Model data: User, Transaction, SavingsGoal, CurrencyRate
├── providers/                    # State management: Auth, Finance, Currency, Theme
├── screens/
│   ├── auth/                     # Login, Register & AuthSplitLayout (Desktop)
│   ├── dashboard/                # Dashboard Keuangan responsif
│   ├── history/                  # Riwayat Transaksi dengan pencarian, filter & CRUD
│   ├── profile/                  # Profil pembuat, switch tema & Logout
│   ├── savings/                  # Target Tabungan, grafik pertumbuhan & dialog + Nabung
│   └── transaction_form/         # Form tambah/edit transaksi
├── services/
│   ├── currency_service.dart     # Fetch kurs IDR dari open.er-api.com + cache lokal
│   └── storage_service.dart      # Persistensi SharedPreferences & seeding idempoten
├── theme/                        # Token warna, radius & ThemeData Dark/Light
├── utils/                        # Formatter Rupiah/tanggal & fixture data awal
└── widgets/                      # Komponen UI & grafik (HeroCard, CashFlowChart, dll.)
test/
└── widget_test.dart              # Widget & unit test Mobile, Desktop, seeding & tabungan
ui_mockup/
└── index.html                    # Mockup HTML/CSS acuan desain
DESIGN.md                         # Spesifikasi blueprint UI/UX
```

---

## Cara Menjalankan

Pastikan Flutter SDK (`Dart ^3.13.5`) sudah terpasang, lalu jalankan perintah berikut dari root repositori:

```bash
# 1. Unduh dependensi
flutter pub get

# 2. Analisis kode statis
flutter analyze

# 3. Jalankan pengujian otomatis
flutter test

# 4. Jalankan aplikasi di browser Chrome (Web/Desktop)
flutter run -d chrome
```

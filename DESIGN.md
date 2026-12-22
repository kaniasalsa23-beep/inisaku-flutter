# DESIGN.md — Ini Saku

Blueprint desain UI/UX aplikasi catatan keuangan pribadi **Ini Saku** sebagai acuan implementasi Flutter (Material 3, Dark & Light Mode, Mobile & Tablet Responsive).

---

## 1. Identitas & Konsep
- **Nama Aplikasi:** Ini Saku
- **Konsep Visual:** High-Contrast Neo-Fintech (Tema Malam & Tema Siang)
- **Target Platform:** Mobile (`390×844`) & Tablet (`1024×768` responsive breakpoint `>= 768px`)
- **Prinsip UI:** Kontras tinggi untuk keterbacaan angka finansial, hirarki saldo berbasis aksen emas (*bullion*), serta aksi utama berenergi tinggi dengan aksen *Dollar Lime*.

---

## 2. Tipografi (`Plus Jakarta Sans`)
Gunakan package `google_fonts` (`GoogleFonts.plusJakartaSans`) dengan `tabularFigures` (`font-variant-numeric: tabular-nums`) untuk seluruh nominal mata uang.

| Token | Ukuran | Bobot | Line Height | Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| **Saldo (Display)** | `28px` | Bold (`700`) | `1.2` | Nominal total saldo pada Hero Card |
| **Judul (Heading)** | `18px` | Bold (`700`) | `1.3` | Judul halaman, judul section, nama brand |
| **Isi (Body)** | `14px` | Medium/Regular (`500`/`400`) | `1.45` | Label transaksi, input form, teks tombol |
| **Caption** | `12px` | Medium (`500`) | `1.35` | Subjudul, tanggal, label kurs, badge, nav label |

---

## 3. Border Radius & Elevasi
- **Hero Card:** `20px`
- **Card Reguler:** `16px`
- **Input & Button:** `12px`
- **Pill / Chip / Badge:** `999px`
- **Elevasi:** Flat UI berbasis `1px` border (`Border`), tanpa drop shadow berat (gunakan subtle tint/gradient pada Hero Card).

---

## 4. Sistem Warna (Color Tokens)

### A. Warna Accent & Semantik
| Token | Hex | Fungsi |
| :--- | :--- | :--- |
| **Dollar Lime** | `#A3E635` | Tombol utama (CTA), tab/pill aktif, switch aktif. **Teks di atasnya wajib `#111315`** |
| **Dollar Deep** | `#4D7C0F` | Teks nominal pemasukan (`+`) pada **Light Mode** |
| **Bullion Gold** | `#FACC15` | Aksen kartu saldo, widget kurs, dan border profil pada **Dark Mode** |
| **Rich Gold** | `#CA8A04` | Aksen kartu saldo dan widget kurs pada **Light Mode** |
| **Expense Red** | `#EF4444` | Nominal pengeluaran (`-`), ikon/tombol hapus, dan tombol Logout |

### B. Tema Malam (Dark Mode — Default)
| Token | Hex | Fungsi |
| :--- | :--- | :--- |
| **Bg** | `#111315` | Background utama halaman |
| **Card** | `#1C1F24` | Permukaan kartu, input field, bottom nav, rail |
| **Border** | `#2A2E37` | Garis tepi kartu, input, dan divider |
| **Text** | `#F8FAFC` | Teks utama dan nominal default |
| **Sub** | `#94A3B8` | Teks sekunder, placeholder, label pasif |

### C. Tema Siang (Light Mode)
| Token | Hex | Fungsi |
| :--- | :--- | :--- |
| **Bg** | `#F3F5F7` | Background utama halaman |
| **Card** | `#FFFFFF` | Permukaan kartu, input field, bottom nav, rail |
| **Border** | `#E2E8F0` | Garis tepi kartu, input, dan divider |
| **Text** | `#0F172A` | Teks utama dan nominal default |
| **Sub** | `#64748B` | Teks sekunder, placeholder, label pasif |

---

## 5. Komponen Standar
1. **Primary Button:** Tinggi `48px`, radius `12px`, fill `#A3E635`, teks `#111315` (`14px` Bold).
2. **Danger Button / Outline:** Tinggi `44–48px`, radius `12px`, background `#EF4444` tint `12%`, border `#EF4444` `35%`, teks `#EF4444`.
3. **Text Field:** Tinggi `48px`, radius `12px`, fill `Card`, border `1px` `Border`, fokus border `#A3E635` atau `#FACC15`.
4. **Filter Pill / Chip:** Radius `999px`, padding `8px 16px`; aktif fill `#A3E635` teks `#111315`; pasif fill `Card` border `Border` teks `Sub`.
5. **Hero Saldo Card:** Radius `20px`, gradasi emas gelap (Dark Mode: `#292312` -> `#1C1F24` dengan border `#FACC15` `40%`) atau emas terang (Light Mode: `#FEF9C3` -> `#FFFBEB` dengan border `#CA8A04` `35%`).
6. **Bottom Navigation (Mobile):** 4 item (`Beranda`, `Riwayat`, `Tambah`, `Profil`), tab aktif berwarna `#A3E635` (Dark) / `#4D7C0F` (Light) dengan indikator pill/ikon jelas.
7. **NavigationRail (Tablet `>= 768px`):** Sidebar kiri lebar `220px` (atau `88px` compact) menggantikan Bottom Navigation.

---

## 6. Spesifikasi 7 Halaman Wajib

| No | Halaman | Tema Mockup | Komponen & Elemen Wajib |
| :--- | :--- | :--- | :--- |
| **1** | **Login** | Dark | Logo dompet berbingkai emas (`#FACC15`) + judul `"Ini Saku"`, input `Email`, input `Password`, tombol `Masuk` (`#A3E635`), link menuju `Register`. |
| **2** | **Register** | Dark | Header registrasi akun, input `Nama Lengkap`, `Email`, `Password`, tombol `Daftar` (`#A3E635`), link kembali ke `Login`. |
| **3** | **Dashboard (Dark)** | Dark | Header `"Ini Saku"` + tombol toggle tema, Hero Card Total Saldo (`Rp 12.450.000`, gradasi emas gelap), dua box ringkasan `Pemasukan` (`+Rp 4.500.000`, `#A3E635`) & `Pengeluaran` (`-Rp 1.850.000`, `#EF4444`), Widget Kurs API (`USD Rp 16.250`, `SGD Rp 12.100`, `EUR Rp 17.600`), daftar `2 transaksi terakhir`, dan `Bottom Nav`. |
| **4** | **Dashboard (Light)** | Light | Konten identik dengan Dashboard Dark dalam palet Tema Siang (`Bg #F3F5F7`, `Card #FFFFFF`, gradasi emas terang dengan aksen Rich Gold `#CA8A04`, pemasukan Dollar Deep `#4D7C0F`). |
| **5** | **Riwayat** | Dark | Search bar pencarian transaksi, filter pills (`Semua`, `Pemasukan`, `Pengeluaran`), daftar `5 transaksi` lengkap dengan ikon kategori, nominal semantik, serta tombol aksi `Edit` dan `Hapus` (`#EF4444`), dan `Bottom Nav`. |
| **6** | **Form Transaksi** | Dark | Header form + tombol kembali, segmented toggle `Pengeluaran` / `Pemasukan`, input nominal besar (`Rp 150.000`), input `Judul`, chips kategori (`Makanan`, `Transport`, `Tagihan`, `Gaji`), input `Tanggal`, input `Catatan`, dan tombol `Simpan` (`#A3E635`). |
| **7** | **Profile & Tablet Responsive** | Dark | Layout 2-kolom (`NavigationRail` di kiri + konten utama di kanan pada lebar `1024×768`), Kartu Profile Pembuat (`Nama`, `NIM`, `Kelas`, `Prodi`) dengan border emas `#FACC15`, toggle switch `Mode Malam`, dan tombol `Logout` merah (`#EF4444`). |

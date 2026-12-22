# DESIGN.md — Ini Saku

Blueprint desain UI/UX aplikasi catatan keuangan pribadi **Ini Saku** versi lengkap (**Mobile & Desktop**, 17 frame termasuk Design System) sebagai acuan implementasi Flutter (Material 3, Dark & Light Mode, Responsive Breakpoint).

---

## 1. Identitas & Konsep
- **Nama Aplikasi:** Ini Saku
- **Konsep Visual:** High-Contrast Neo-Fintech (Tema Malam & Tema Siang)
- **Viewport Standar:**
  - **Mobile:** `390×844` (Bottom Navigation Bar 5 tab)
  - **Desktop / Tablet Lebar:** `1280×800` (Split-Screen Auth & Sidebar NavigationRail `>= 768px`)
- **Prinsip UI:** Kontras tinggi untuk keterbacaan angka finansial, hirarki saldo berbasis aksen emas (*bullion*), aksen *Dollar Lime* untuk CTA & pertumbuhan positif, serta visualisasi grafik keuangan yang ringan.

---

## 2. Tipografi (`Plus Jakarta Sans`)
Gunakan package `google_fonts` (`GoogleFonts.plusJakartaSans`) dengan `tabularFigures` (`font-variant-numeric: tabular-nums`) untuk seluruh nominal mata uang dan angka grafik.

| Token | Ukuran | Bobot | Line Height | Penggunaan |
| :--- | :--- | :--- | :--- | :--- |
| **Saldo (Display)** | `28px` | Bold (`700`) | `1.2` | Nominal total saldo pada Hero Card |
| **Judul (Heading)** | `18px` | Bold (`700`) | `1.3` | Judul halaman, judul section, nama brand |
| **Isi (Body)** | `14px` | Medium/Regular (`500`/`400`) | `1.45` | Label transaksi, input form, teks tombol |
| **Caption** | `12px` | Medium (`500`) | `1.35` | Subjudul, tanggal, label kurs, legend grafik, nav label |

---

## 3. Border Radius & Elevasi
- **Hero Card:** `20px`
- **Card Reguler & Chart Card:** `16px`
- **Input & Button:** `12px`
- **Pill / Chip / Progress Bar / Badge:** `999px`
- **Elevasi:** Flat UI berbasis `1px` border (`Border`), tanpa drop shadow berat.

---

## 4. Sistem Warna (Color Tokens)

### A. Warna Accent & Semantik
| Token | Hex | Fungsi |
| :--- | :--- | :--- |
| **Dollar Lime** | `#A3E635` | Tombol utama (CTA), tab/pill aktif, bar Pemasukan, grafik tabungan, switch aktif. **Teks di atasnya wajib `#111315`** |
| **Dollar Deep** | `#4D7C0F` | Teks nominal pemasukan (`+`) dan persentase target pada **Light Mode** |
| **Bullion Gold** | `#FACC15` | Aksen kartu saldo, widget kurs, dan border profil pada **Dark Mode** |
| **Rich Gold** | `#CA8A04` | Aksen kartu saldo dan widget kurs pada **Light Mode** |
| **Expense Red** | `#EF4444` | Nominal pengeluaran (`-`), bar Pengeluaran pada grafik, ikon/tombol hapus, dan tombol Logout |

### B. Tema Malam (Dark Mode — Default)
| Token | Hex | Fungsi |
| :--- | :--- | :--- |
| **Bg** | `#111315` | Background utama halaman |
| **Card** | `#1C1F24` | Permukaan kartu, input field, bottom nav, sidebar rail |
| **Border** | `#2A2E37` | Garis tepi kartu, input, divider, dan gridline grafik |
| **Text** | `#F8FAFC` | Teks utama dan nominal default |
| **Sub** | `#94A3B8` | Teks sekunder, placeholder, label sumbu grafik |

### C. Tema Siang (Light Mode)
| Token | Hex | Fungsi |
| :--- | :--- | :--- |
| **Bg** | `#F3F5F7` | Background utama halaman |
| **Card** | `#FFFFFF` | Permukaan kartu, input field, bottom nav, sidebar rail |
| **Border** | `#E2E8F0` | Garis tepi kartu, input, divider, dan gridline grafik |
| **Text** | `#0F172A` | Teks utama dan nominal default |
| **Sub** | `#64748B` | Teks sekunder, placeholder, label sumbu grafik |

---

## 5. Komponen Standar & Grafik Keuangan
1. **Primary Button:** Tinggi `48px`, radius `12px`, fill `#A3E635`, teks `#111315` (`14px` Bold).
2. **Danger Button / Outline:** Tinggi `44–48px`, radius `12px`, background `#EF4444` tint `12%`, border `#EF4444` `35%`, teks `#EF4444`.
3. **Text Field:** Tinggi `46–48px`, radius `12px`, fill `Card`, border `1px` `Border`, fokus border `#A3E635` atau `#FACC15`.
4. **Filter Pill / Chip:** Radius `999px`, padding `8px 16px`; aktif fill `#A3E635` teks `#111315`; pasif fill `Card` border `Border` teks `Sub`.
5. **Hero Saldo Card:** Radius `20px`, gradasi emas gelap (Dark Mode: `#2D2510` -> `#1C1F24` dengan border `#FACC15` `42%`) atau emas terang (Light Mode: `#FEF08A` -> `#FFFBEB` dengan border `#CA8A04` `35%`).
6. **Bottom Navigation (Mobile `390×844`):** 5 tab (`Beranda`, `Riwayat`, `Target`, `Tambah`, `Profil`), tab aktif berwarna `#A3E635` dengan teks `#111315`.
7. **Sidebar NavigationRail (Desktop `1280×800`):** Sidebar kiri lebar `230px` berisi logo brand, 5 menu navigasi sejajar horizontal ikon+teks, dan status sinkronisasi di bagian bawah.
8. **Grafik Arus Kas (Bar Chart 6 Bulan):** Komponen SVG bar chart membandingkan Pemasukan (`#A3E635`) dan Pengeluaran (`#EF4444`) untuk 6 bulan terakhir (`Jul–Des`), lengkap dengan gridline horizontal `Border` dan legend warna.
9. **Grafik Pertumbuhan Tabungan (Area/Line Chart):** Komponen SVG line chart `#A3E635` (`stroke-width: 2.5px`) dengan area gradasi `#A3E635` (`35%` -> `0%`), node titik, label bulan, serta ringkasan total tabungan terkumpul.
10. **Progress Bar Target Tabungan:** Track `Bg`/`Border`, fill `#A3E635` radius `999px` tinggi `7px`.

---

## 6. Spesifikasi 17 Frame (Mobile & Desktop)

### A. Baris 1 — Mobile Version (`390×844`, plus `00-Design-System` `420×844`)
| Frame | Halaman | Komponen & Elemen Wajib |
| :--- | :--- | :--- |
| **00** | **Design System** | Color Palette swatches, skala Typography `Plus Jakarta Sans`, tombol, input, pills, dan contoh mini Chart Legend. |
| **01** | **Login Mobile** | Logo dompet berbingkai gold (`#FACC15`), judul `"Ini Saku"`, input `Email` & `Password`, tombol `Masuk` (`#A3E635`), link `Register`. |
| **02** | **Register Mobile** | Header registrasi, input `Nama Lengkap`, `Email`, `Password`, tombol `Daftar` (`#A3E635`), link `Masuk`. |
| **03** | **Dashboard Dark Mobile** | Header + toggle tema, Hero Saldo `Rp 12.450.000`, ringkasan Pemasukan & Pengeluaran, **Grafik Arus Kas 6 Bulan (Bar Chart + Legend)**, Kurs API (`USD`, `SGD`, `EUR`), widget `Target Utama`, 2 transaksi terakhir, Bottom Nav (5 tab). |
| **04** | **Dashboard Light Mobile** | Konten & **Grafik Arus Kas** identik dalam tema siang (`#F3F5F7`, `#FFFFFF`, aksen `#CA8A04` & `#4D7C0F`). |
| **05** | **Riwayat Mobile** | Search bar, filter pills (`Semua`, `Pemasukan`, `Pengeluaran`), daftar 5 transaksi dengan ikon edit & hapus (`#EF4444`), Bottom Nav. |
| **06** | **Form Transaksi Mobile** | Toggle `Pengeluaran`/`Pemasukan`, input nominal `Rp 150.000`, judul, chips kategori, tanggal, catatan, tombol `Simpan` (`#A3E635`). |
| **07** | **Target Tabungan Mobile** | Header + tombol `+ Target`, **Kartu Grafik Pertumbuhan Tabungan (Area/Line Chart SVG `#A3E635`)**, 3 kartu target tabungan lengkap dengan progress bar `#A3E635` & tombol `+ Nabung`, Bottom Nav. |
| **08** | **Profile Mobile** | Kartu identitas pembuat vertikal (`Nama`, `NIM`, `Kelas`, `Prodi`) border emas `#FACC15`, switch `Mode Malam`, tombol `Logout` merah (`#EF4444`), Bottom Nav. |

### B. Baris 2 — Desktop Version (`1280×800`)
| Frame | Halaman | Komponen & Elemen Wajib |
| :--- | :--- | :--- |
| **09** | **Login Desktop** | Split-screen 2 kolom: kiri branding `Ini Saku`, headline, deskripsi singkat & 3 poin keunggulan (tanpa nominal uang); kanan kartu form `Login`. |
| **10** | **Register Desktop** | Split-screen 2 kolom: kiri branding `Ini Saku`, headline, deskripsi singkat & 3 poin keunggulan (tanpa nominal uang); kanan kartu form `Register`. |
| **11** | **Dashboard Dark Desktop** | Sidebar `NavigationRail` kiri + grid 2 kolom: kiri Hero Saldo + Pemasukan/Pengeluaran + **Grafik Arus Kas lebar**; kanan Kurs API + Target Utama + Transaksi Terakhir. |
| **12** | **Dashboard Light Desktop** | Tata letak desktop & **Grafik Arus Kas lebar** dalam tema siang (`#F3F5F7`, kartu `#FFFFFF`). |
| **13** | **Riwayat Desktop** | Sidebar `NavigationRail` + header search & filter pills sejajar + tabel/daftar transaksi lebar (kolom kategori, tanggal, nominal, aksi edit/hapus). |
| **14** | **Form Transaksi Desktop** | Sidebar `NavigationRail` + kartu form transaksi 2 kolom terpusat + tombol `Simpan` (`#A3E635`). |
| **15** | **Target Tabungan Desktop** | Sidebar `NavigationRail` + atas **Kartu Grafik Pertumbuhan Tabungan lebar + ringkasan progres keseluruhan** + bawah grid 3 kolom kartu Target Tabungan dengan progress bar & tombol `+ Nabung`. |
| **16** | **Profile Desktop** | Sidebar `NavigationRail` + kartu Profil Pembuat 2 kolom (`Nama`, `NIM`, `Kelas`, `Prodi`) border emas `#FACC15`, switch `Mode Malam`, tombol `Logout` merah (`#EF4444`). |

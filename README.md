<div align="center">

# 👛 Dompet Pintar

**Aplikasi manajemen keuangan pribadi dengan antarmuka _Neo-Brutalist_ yang tegas, berani, dan anti-membosankan.**

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![iOS](https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=ios&logoColor=white)
![Version](https://img.shields.io/badge/version-1.0.0-FFD166?style=for-the-badge)

[Fitur](#-fitur-utama) • [Desain](#-desain-antarmuka) • [Memulai](#-memulai-proyek) • [Arsitektur](#-arsitektur-aplikasi) • [Struktur](#-struktur-direktori) • [Roadmap](#-rencana-pengembangan)

</div>

---

## 📖 Tentang Proyek

**Dompet Pintar** membantu pengguna mencatat transaksi harian, memantau batas anggaran per kategori, dan melihat tren pengeluaran. Aplikasi Flutter berkomunikasi dengan API Python yang menyimpan data di SQLite. Lihat [panduan menjalankan aplikasi](cara_menjalankan.md) untuk konfigurasi lokal dan demo HTTPS dari HP.

Tampilannya memakai gaya **Neo-Brutalism**: border hitam tebal, bayangan keras tanpa blur, dan warna pastel kontras.

## ✨ Fitur Utama

### 📊 Dashboard
* **Kartu Total Saldo:** Saldo disembunyikan secara bawaan demi privasi. Ketuk ikon mata atau tekan lama pada saldo untuk menampilkannya.
* **Atur Saldo Awal:** Ketuk ikon roda gigi, masukkan saldo awal, lalu pilih **Simpan**. Pengguna bisa mengisi Rp0. Dashboard menghitung saldo akhir dari saldo awal ditambah pemasukan dan dikurangi pengeluaran. Pengaturan tetap tersimpan saat aplikasi dibuka kembali.
* **Ringkasan Arus Kas:** Kartu terpisah untuk total pemasukan (hijau) dan total pengeluaran (merah muda).
* **Transaksi Terbaru:** Daftar transaksi dengan ikon dan warna sesuai tipenya.
* **Pencarian Cepat:** Cari transaksi berdasarkan judul, tipe, atau kategori. Search bar langsung fokus saat ikon pencarian diketuk.

### 💸 Transaksi
* **Tambah Transaksi:** Tombol `+` membuka dialog berisi judul, nominal (dengan prefix `Rp.`), tipe, dan pemilih tanggal.
* **Filter Riwayat:** Tampilkan `Semua`, `Pemasukan`, atau `Pengeluaran` dengan satu ketukan.
* **Detail, Edit, dan Hapus:** Ketuk dua kali kartu transaksi untuk melihat detail atau membuka tindakan **Edit** dan **Hapus**. Penghapusan meminta konfirmasi. Setelah transaksi berubah, angka di Dashboard, Budget, dan Laporan ikut diperbarui.
* **Kategori Otomatis:** Kategori ditentukan dari kata kunci pada judul, misalnya "Kopi" menjadi *Makanan*, "Grab" menjadi *Transportasi*, dan "Netflix" menjadi *Hiburan*. Judul yang tidak cocok masuk ke *Lainnya*.

### 🎯 Budget
* **Batas Anggaran per Kategori:** Makanan, Transportasi, Hiburan, dan Lainnya. Ketuk ikon pensil untuk mengubah batas.
* **Progress Bar:** Menampilkan pengeluaran pada bulan berjalan terhadap batas per kategori.
* **Asisten Anggaran Bulanan:** Statusnya **Aman** jika pemakaian di bawah 80%, **Hampir Habis** mulai 80%, **Habis** jika tepat mencapai batas, dan **Terlampaui** jika pengeluaran melebihi batas. Saran belanja harian membagi sisa anggaran dengan jumlah hari sampai akhir bulan, termasuk hari ini, lalu membulatkannya ke bawah ke rupiah utuh. Saat anggaran terlampaui, kartu menunjukkan besar kelebihannya.

### 📈 Laporan
* **Grafik Batang 6 Bulan Terakhir:** Total pengeluaran per bulan, diskalakan otomatis terhadap bulan dengan pengeluaran tertinggi.
* **Ringkasan Bulanan:** Pilih bulan untuk melihat pemasukan, pengeluaran, arus kas bersih, dan jumlah transaksi. Arus kas bersih dihitung dari pemasukan dikurangi pengeluaran dalam bulan tersebut.
* **Bagikan Laporan:** Pada Android, tombol **Bagikan laporan** membuka menu berbagi sistem dengan ringkasan dalam bentuk teks. Versi web dan desktop menyediakan tombol **Salin laporan**.

### 🛡️ Keandalan Data
* **Penyimpanan SQLite:** API menyimpan transaksi, batas anggaran, dan saldo awal sehingga data tetap ada setelah aplikasi atau server dibuka ulang.
* **Validasi Input dan Penanganan Gangguan API:** Form memeriksa nominal sebelum mengirim perubahan. Layar menampilkan tombol **Coba lagi** jika pemuatan data gagal.
* **Format Rupiah Otomatis:** Semua nilai uang ditampilkan dengan format lokal Indonesia (`id_ID`).

## 🎨 Desain Antarmuka

Semua kartu memakai komponen kustom `BrutalistCard`: border hitam 3 px, sudut membulat 12 px, dan bayangan keras 4×4 tanpa blur.

| Elemen | Warna | Kode |
| :--- | :---: | :---: |
| Latar Belakang | 🟫 Off-white | `#FAF9F6` |
| Aksen Kuning | 🟨 Kuning | `#FFD166` |
| Pemasukan / Positif | 🟩 Hijau pastel | `#B5E48C` |
| Pengeluaran / Peringatan | 🟥 Merah muda | `#FF9E9E` |
| Border & Teks | ⬛ Hitam | `#000000` |

## 🧰 Teknologi yang Digunakan

| Kategori | Teknologi |
| :--- | :--- |
| Framework | Flutter (Material Design) |
| Bahasa | Dart `^3.13.0` |
| Komunikasi API | HTTP/JSON, pustaka `http` di Flutter, server Python |
| Penyimpanan | SQLite di backend |
| Menu berbagi Android | Flutter MethodChannel dan Android `Intent.ACTION_SEND` |
| Format Mata Uang & Tanggal | [`intl`](https://pub.dev/packages/intl) `^0.20.2` |
| Ikon | Material Icons & [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) |
| Analisis Kode | `flutter_lints` `^6.0.0` |
| Pengujian | `flutter_test` (widget test) |

## 🚀 Memulai Proyek

### Prasyarat

Pastikan lingkungan pengembangan Anda telah terpasang dan dikonfigurasi dengan benar:
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (dengan Dart SDK versi `^3.13.0`)
* [Android Studio](https://developer.android.com/studio) atau [VS Code](https://code.visualstudio.com/) dengan ekstensi Flutter & Dart
* Emulator Android / simulator iOS, atau perangkat fisik
* Python 3.10 atau yang lebih baru

### Instalasi dan Eksekusi

1. Kloning repositori ini.
```bash
   git clone https://github.com/darrenevann/DompetPintar.git
```
2. Masuk ke direktori root proyek.
```bash
   cd DompetPintar
```
3. Unduh semua dependensi yang dideklarasikan.
```bash
   flutter pub get
```
4. Jalankan `python server_dompet.py` di terminal pertama, lalu jalankan Flutter di terminal kedua.
```bash
   flutter run
```

### Menjalankan Pengujian

```bash
flutter test
```

### Membuat Build Rilis

Untuk APK Android yang terhubung lewat internet, ikuti [langkah demo HTTPS](cara_menjalankan.md#demo-dari-hp-lewat-internet).

## 🏗️ Arsitektur Aplikasi

Aplikasi memisahkan **model**, **penyimpanan**, dan **tampilan** supaya mudah dirawat.

```mermaid
flowchart TD
    A[📱 main.dart<br/>DompetPintarApp] --> B[🧭 MainScreen<br/>Navigasi & State Utama]
    B --> C[📊 DashboardScreen]
    B --> D[💸 TransaksiScreen]
    B --> E[🎯 BudgetScreen]
    B --> F[📈 LaporanScreen]
    B <--> G[(💾 FinanceRepository)]
    G <--> H[API Python]
    H <--> DB[(SQLite)]
    G --> I[📦 Model<br/>Transaksi · Budget]
    C & D & E & F --> J[🧱 Widget Bersama<br/>BrutalistCard · AppHeader]
    C & D & E --> K[🇮🇩 formatRupiah]
```

**Alur data.** `MainScreen` memegang transaksi, anggaran, dan saldo awal yang dimuat oleh `FinanceRepository`. Repository mengirim permintaan HTTP ke API, lalu API membaca atau menulis ke SQLite. Keempat layar memakai data yang sama untuk menghitung tampilan.

### Model Data

| Model | Field |
| :--- | :--- |
| `Transaksi` | `id`, `judul`, `nominal`, `tipe` (`Pemasukan` / `Pengeluaran`), `tanggal`, `kategori` |
| `Budget` | `kategori`, `batas` |

### Anggaran Bawaan

| Kategori | Batas |
| :--- | ---: |
| Makanan | Rp 2.000.000 |
| Transportasi | Rp 750.000 |
| Hiburan | Rp 1.000.000 |
| Lainnya | Rp 1.000.000 |

## 📁 Struktur Direktori

```text
DompetPintar/
├── android/                        # Konfigurasi native Android
├── ios/                            # Konfigurasi native iOS
├── web/ · linux/ · macos/          # Konfigurasi platform tambahan
├── lib/
│   ├── main.dart                   # Entry point & tema aplikasi
│   ├── models/
│   │   ├── transaksi.dart          # Model transaksi + deteksi kategori otomatis
│   │   └── budget.dart             # Model anggaran
│   ├── screens/
│   │   ├── main_screen.dart        # Navigasi bawah, dialog tambah transaksi, state utama
│   │   ├── dashboard_screen.dart   # Saldo, ringkasan, pencarian, transaksi terbaru
│   │   ├── transaksi_screen.dart   # Riwayat transaksi dengan filter
│   │   ├── budget_screen.dart      # Progress anggaran per kategori
│   │   └── laporan_screen.dart     # Grafik pengeluaran 6 bulan
│   ├── services/
│   │   └── finance_repository.dart # Baca/tulis data lewat API
│   ├── utils/
│   │   └── format_rupiah.dart      # Formatter mata uang Rupiah
│   └── widgets/
│       ├── brutalist_card.dart     # Kartu bergaya Neo-Brutalist
│       └── app_header.dart         # Header judul halaman
├── test/
│   └── widget_test.dart            # Pengujian widget
├── server_dompet.py                # API HTTP dengan database SQLite
├── analysis_options.yaml           # Aturan lint
└── pubspec.yaml                    # Dependensi dan konfigurasi proyek
```

## 💾 Penyimpanan Data

| Tabel SQLite | Isi |
| :--- | :--- |
| `transaksi` | Riwayat transaksi |
| `anggaran` | Batas kategori |
| `pengaturan` | Saldo awal |

Server mengisi transaksi contoh dan anggaran bawaan saat database baru dibuat. Database versi sebelumnya mendapat tabel pengaturan secara otomatis dan memakai saldo awal bawaan Rp10.150.000 sampai pengguna mengubahnya.

## 🗺️ Rencana Pengembangan

- [ ] Tambah kategori kustom dan ikon per kategori
- [ ] Grafik lingkaran untuk komposisi pengeluaran
- [ ] Ekspor laporan ke PDF / CSV
- [ ] Mode gelap bergaya Neo-Brutalist
- [ ] Notifikasi saat anggaran hampir habis
- [ ] Ganti `applicationId` bawaan (`com.example.dompetpintar`) sebelum rilis ke Play Store

## 👨‍💻 Pengembang

**Darren Evan Nathanael**

[![GitHub](https://img.shields.io/badge/GitHub-darrenevann-181717?style=for-the-badge&logo=github)](https://github.com/darrenevann)

---

<div align="center">

💛 Dibuat dengan Flutter. Jika proyek ini bermanfaat, jangan lupa beri **star** ⭐

</div>

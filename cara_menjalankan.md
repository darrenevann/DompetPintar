# Menjalankan DompetPintar

Jalankan perintah dari folder `DompetPintar`. Siapkan Python 3.10 atau yang lebih baru dan Flutter.

## Menjalankan dari VS Code

1. Jalankan **Python: Select Interpreter** dari Command Palette, lalu pilih Python yang sudah terpasang.
2. Pilih **Terminal > Run Task > DompetPintar: Jalankan semua**. Task ini menyalakan API terlebih dahulu, lalu membuka aplikasi di Chrome.
3. Biarkan kedua terminal tetap berjalan. Hentikan server API lama dengan `Ctrl+C` sebelum menjalankan task agar port 8000 tidak dipakai dua server.

Jika perintah `python` tidak dikenali, gunakan interpreter yang dipilih VS Code. Jika lingkungan `.venv` sudah dibuat di proyek, server juga dapat dijalankan dari PowerShell dengan `& ./.venv/Scripts/python.exe server_dompet.py`; aktivasi lingkungan tidak diperlukan. Server ini hanya memakai pustaka bawaan Python, jadi tidak perlu `pip install`.

## Menjalankan secara manual

1. Buka terminal pertama dan jalankan `python server_dompet.py`. Server membuat `dompet_pintar.db` berisi data contoh saat pertama kali dijalankan. Saat membuka database versi lama, server menambahkan pengaturan saldo awal secara otomatis.
2. Buka terminal kedua, jalankan `flutter pub get`, lalu `flutter run`. Emulator Android memakai `10.0.2.2:8000`. Windows dan Chrome di komputer yang sama memakai `127.0.0.1:8000`.
3. Untuk HP Android di jaringan lokal, jalankan server dengan `python server_dompet.py --host 0.0.0.0`. Hubungkan HP ke Wi-Fi yang sama dan jalankan `flutter run --dart-define=API_URL=http://192.168.1.10:8000` dengan IP komputer. Konfigurasi HTTP lokal tersedia pada build debug dan profile. Gunakan HTTPS untuk APK release.

## Demo dari HP lewat internet

1. Pasang [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/downloads/) atau unduh `cloudflared.exe` dari rilis resmi. Perintah berikut mengasumsikan `cloudflared` tersedia di PATH.
2. Jalankan server menggunakan database contoh terpisah di terminal pertama. Biarkan terminal tetap terbuka.

   ```powershell
   $demoDb = Join-Path ([IO.Path]::GetTempPath()) ('dompetpintar-demo-' + [guid]::NewGuid().ToString('N') + '.db')
   python server_dompet.py --port 8001 --database $demoDb
   ```

3. Buka terminal kedua dan jalankan `cloudflared tunnel --edge-ip-version 4 --protocol http2 --url http://127.0.0.1:8001`. Salin alamat HTTPS `trycloudflare.com` yang tercetak. Cek alamat itu dengan membuka `https://ALAMAT-TUNNEL.trycloudflare.com/pengaturan`.
4. Build APK dengan alamat yang sama, lalu instal pada HP Android. APK tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

   ```powershell
   flutter build apk --release --dart-define=API_URL=https://ALAMAT-TUNNEL.trycloudflare.com
   ```

5. Di HP, matikan Wi-Fi dan buka aplikasi dengan data seluler. Tambahkan pengeluaran kategori Makanan, buka Budget untuk melihat perubahan saran, lalu buka ulang aplikasi untuk mengecek bahwa transaksi tetap ada. Di Laporan, pilih bulan dan ketuk **Bagikan laporan** untuk membuka menu berbagi Android.

Alamat Quick Tunnel berlaku selama prosesnya berjalan dan bisa berubah saat tunnel dimulai ulang. APK menyimpan alamat saat build, jadi build ulang jika URL berubah. Pakai data contoh karena Quick Tunnel dapat diakses lewat internet. Setelah demo, hentikan kedua proses dengan `Ctrl+C`.

Jika build meminta versi NDK yang belum terpasang, kamu bisa memilih versi yang sudah lengkap di folder `Android\sdk\ndk`. Tambahkan `--android-project-arg=dompetpintarNdkVersion=30.0.16138531` ke perintah build jika versi tersebut tersedia. Build biasa memakai NDK bawaan Flutter.

| Metode | Alamat | Kegunaan |
| --- | --- | --- |
| GET | `/transaksi` | Menampilkan daftar transaksi |
| POST | `/transaksi` | Menambah transaksi |
| PUT | `/transaksi/{id}` | Mengubah transaksi |
| DELETE | `/transaksi/{id}` | Menghapus transaksi |
| GET | `/anggaran` | Menampilkan daftar kategori dan batas anggaran |
| PUT | `/anggaran/{kategori}` | Mengubah batas pada kategori yang tersedia |
| GET | `/pengaturan` | Membaca saldo awal |
| PUT | `/pengaturan` | Menyimpan saldo awal |

Dashboard, Budget, dan Laporan menghitung ringkasan dari data API. Transaksi, batas anggaran, dan saldo awal disimpan di SQLite. Riwayat dari versi UTS yang memakai SharedPreferences tersimpan di perangkat asal. Lihat [penjelasan seluruh fitur](README.md#-fitur-utama).

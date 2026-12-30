# Panduan Ngojek 0.2.0

## Uji di satu HP

Pasang APK dari [rilis](https://github.com/hairift/Ngojek/releases/tag/v0.2.0). Buka **Simulasi 3 akun di satu HP** di bawah formulir masuk. Aplikasi membuka server sementara pada loopback dan tiga sambungan WebSocket. Tombol Pelanggan, Pengemudi, dan Mitra hanya ada dalam simulasi. Data tidak dikirim ke operator. GPS contoh berada di Gedung Sate. Peta, pencarian internet dan rute tetap memakai layanan pihak ketiga.

1. **Pelanggan** memilih Motor, titik jemput Gedung Sate dan tujuan Stasiun Bandung. Tekan Pesan.
2. **Pengemudi** memilih Motor dan menyalakan sakelar. Gulir di luar peta untuk melihat tombol Ambil pesanan. Peta dapat digeser sendiri.
3. Kembali ke **Pelanggan**. Lihat nama Raka, status menuju jemput, dan coba kirim pesan lewat tombol kirim papan ketik.
4. **Pengemudi** menekan Saya sudah tiba, Mulai perjalanan dan Sudah dibayar • Selesai. Dalam simulasi, jangan mengirim uang.
5. **Pelanggan** membuka Pesanan dan menekan Saya sudah sampai.
6. Ulangi dengan **Kuliner**. Sebelum kurir mendapat tawaran, buka **Mitra**, tekan Terima dan siapkan, kemudian Makanan siap diambil. Pengemudi motor dapat mengambilnya. Akhiri dengan Makanan sudah diterima di sisi pelanggan.
7. Buka **Mitra → Dapur** untuk menambah foto, harga, nama toko dan lokasi. Kembali ke Pelanggan untuk memeriksa katalog. Tombol tutup di bagian atas menghapus sesi simulasi.

[Demo interaktif](https://github.com/hairift/Ngojek/releases/download/v0.2.0/simulasi.html) memutar hasil pengujian dua transaksi tanpa perlu aplikasi. Ini rekaman data, bukan sambungan ke armada.

## Tiga perangkat dengan akun sungguhan

Sediakan satu komputer server dengan direktori data privat, domain dan HTTPS. Gunakan lingkungan terbatas dengan data uji sampai pengamanan operasional selesai. APK tidak terikat ke domain tertentu. Gunakan satu alamat server yang sama untuk seluruh akun. Koneksi tidak akan bekerja dengan alamat localhost milik HP lain.

### 1. Menjalankan server

Di Windows x64, unduh Ngojek-Server.exe. Di PowerShell 7.2 atau lebih baru, jalankan perintah di bawah dari direktori berkas tersebut. Untuk pemasangan yang persisten, siapkan dua kode undangan berbeda di pengelola rahasia. Contoh ini membuat kode baru setiap kali dijalankan. Penggantian kode tidak menghapus akun.

```powershell
$env:KODE_MITRA = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
$env:KODE_PENGEMUDI = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(24))
$env:DIREKTORI = Join-Path $HOME 'NgojekData'
./Ngojek-Server.exe
```

Operator menyampaikan nilai KODE_MITRA dan KODE_PENGEMUDI secara privat hanya kepada calon mitra atau pengemudi yang sudah diperiksa. Kode berlaku untuk pendaftaran berulang sampai diputar. Ketiadaan kode atau panjang di bawah 16 karakter menutup pendaftaran peran itu. Jangan menyimpan kode, sesi, data akun atau kunci APK di Git.

Dari sumber, pasang Flutter 3.47.1 dan jalankan **flutter pub get**. Pertahankan konfigurasi lingkungan di atas dan ganti perintah terakhir dengan **dart run bin/server.dart**. Gunakan **./tool/server.ps1** untuk membuat executable Windows. Setelan HOST dan PORT bawaan adalah 127.0.0.1 dan 8080. Jalankan satu proses per direktori. Tekan Ctrl+C untuk menghentikan.

### 2. TLS dan koneksi

Contoh Caddyfile berikut memakai domain contoh. Ganti nama host dengan domain yang dikendalikan pengelola. Arahkan DNS ke host reverse proxy dan sediakan TLS yang dipercaya perangkat. Biarkan server Dart mendengarkan hanya pada loopback jika proxy berada di mesin yang sama.

```caddyfile
uji.example.org {
    reverse_proxy 127.0.0.1:8080
}
```

Izinkan HTTPS POST pada /akun dan /keluar serta peningkatan koneksi WebSocket pada /. Jangan log isi permintaan, kata sandi, header Authorization atau foto. Terapkan batas permintaan di proxy. Pembatasan bawaan menghitung 18 percobaan per alamat koneksi dalam lima menit. Jika semua permintaan datang dari satu proxy, kuotanya dibagi semua pengguna. Jangan membuka layanan ini untuk publik tanpa pengujian kapasitas dan pengamanan tambahan.

### 3. Pendaftaran dan uji

- Masukkan alamat seperti https://uji.example.org pada setiap perangkat. Untuk menentukan alamat awal saat kompilasi, gunakan flutter build apk --release --dart-define=SERVER=https://uji.example.org.
- Pilih **Buat akun baru**. Gunakan tiga email berbeda. Pelanggan mendaftar langsung. Mitra memasukkan undangan toko. Pengemudi memasukkan undangan pengemudi, kelas kendaraan dan pelat. Saat login berikutnya, server menentukan peran berdasarkan akun.
- Mitra menambahkan menu dengan lokasi yang benar. Katalog server baru kosong. Pengemudi memilih Motor untuk kuliner. Nyalakan GPS dan aktifkan ketersediaan. Gunakan titik jemput atau dapur dalam 15 km dari pengemudi.
- Pesan dari akun pelanggan. Uji penerimaan dan penyelesaian seperti pada simulasi. Posisi dibagikan saat aplikasi pengemudi aktif di latar depan. Setelah koneksi terputus, periksa posisi dan aktifkan kembali. Server menyaring kendaraan dan kepemilikan pesanan pada setiap aksi.
- **Akun → Keluar dari akun** menghapus sesi perangkat dan meminta pencabutan di server. Bila server tidak terjangkau, token lama dapat tetap valid hingga kedaluwarsa. Login kembali setelah server dimulai ulang atau setelah 12 jam.

## Data dan batas operasi

Kata sandi diproses dengan PBKDF2-HMAC-SHA256, 600.000 iterasi serta salt acak per akun. Token disimpan di penyimpanan aman perangkat bila tersedia. Server menyimpan akun di akun.json serta pesanan, percakapan, foto dan lokasi pesanan di pesanan.json. Berkas tidak dienkripsi oleh aplikasi. Batasi akses, buat cadangan terenkripsi, uji pemulihan, dan tetapkan waktu retensi. Lokasi aktif dan token ada di memori. Direktori kerja lama 0.1 dengan konfigurasi AKUN dan data.json tidak diimpor otomatis.

Tarif contoh memakai jarak lurus 50 m hingga 100 km. Motor dan kurir Rp5.000 ditambah Rp2.000/km, Mobil Rp10.000 ditambah Rp3.500/km, XL Rp14.000 ditambah Rp4.500/km. Tambahan dibulatkan ke atas per Rp1.000. Satu pesanan kuliner berisi 1–20 porsi satu menu. Pembayaran tunai dan QRIS dikonfirmasi manual. Merchant harus menyediakan QRIS resmi sendiri. Belum ada penyelesaian otomatis, pengembalian dana, atau perhitungan komisi.

Pengemudi yang memenuhi syarat dapat melihat detail penjemputan dan tujuan sebelum menerima. Pelanggan boleh membatalkan hingga sebelum berangkat. Bila pengemudi putus di tengah perjalanan, masuk kembali dengan akun yang sama. Belum ada pemindahan pesanan oleh operator, verifikasi email, pemulihan sandi mandiri, pemeriksaan identitas otomatis, push latar belakang, redundansi server atau SLA.

Pencarian memakai [Photon](https://photon.komoot.io/), rute memakai [OSRM](https://project-osrm.org/), dan peta memakai [OpenStreetMap](https://www.openstreetmap.org/copyright). Pihak ketiga menerima kata kunci atau koordinat. Garis abu-abu adalah garis lurus. Periksa [kebijakan ubin](https://operations.osmfoundation.org/policies/tiles/) dan gunakan infrastruktur sesuai kapasitas sebelum peluncuran.

Build Android lokal memakai ~/.ngojek/rilis.jks dan berkas pass privat dengan alias ngojek. Tanpa kunci, APK hasil build belum ditandatangani. Gunakan kunci yang sama untuk pembaruan, simpan cadangan terpisah. iOS perlu Xcode, provisioning, sertifikat dan pengujian iPhone.

# Menjalankan Ngojek

## Latihan tanpa server

1. Pasang APK dari [rilis](https://github.com/hairift/Ngojek/releases). Pastikan penerbitnya hairift dan cocokkan SHA-256 dengan berkas pendamping.
2. Ketuk **Motor**, biarkan Gedung Sate sebagai titik jemput, lalu pilih **Stasiun Bandung**. Aplikasi menampilkan tarif sebelum pemesanan. Tekan **Pesan**.
3. Di **Pesanan**, pilih **Pengemudi**, lalu **Motor**. Aktifkan sakelar. Tekan **Ambil pesanan**. Pindah ke **Pelanggan** untuk melihat status dan mengirim pesan.
4. Sebagai pengemudi, tekan **Mulai perjalanan**, kemudian **Sudah dibayar • Selesai** untuk menyimulasikan penyelesaian. Jangan lakukan pembayaran sungguhan.
5. Untuk kuliner, pesan salah satu menu dan pilih tujuan. Ganti peran ke **Mitra** untuk menandai makanan siap. Pengemudi motor dapat mengambilnya. Buka tab **Mitra** untuk memilih foto, harga dan lokasi toko. Matikan sakelar stok untuk menyembunyikan menu.

Mode latihan memakai data terpisah di penyimpanan aplikasi. Posisi pengemudi latihan berada di Gedung Sate. Gunakan titik jemput di sekitarnya. Peta memerlukan internet. Kamera peta pertama kali berpusat di Bandung.

## Uji bersama

Semua perangkat harus tersambung ke satu server. Gunakan lingkungan uji terisolasi dan data fiktif. Siapkan Flutter 3.47.1 dengan Dart 3.13.1. Jalankan dari akar repositori.

```powershell
flutter pub get
dart analyze
flutter test
dart test/alur.dart
```

Contoh penyediaan empat akun sementara menggunakan PowerShell 7 dan .NET 6+. Simpan token di pengelola rahasia. Setiap proses baru di bawah membuat token berbeda. Jangan menyimpan nilai AKUN di Git atau di log.

```powershell
$akun = @{}
foreach ($pasangan in 'Dina,Pelanggan','Raka,Pengemudi','Nia,Pengemudi','dapur,Mitra') {
  $token = [Convert]::ToHexString([Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
  $akun[$token] = $pasangan.Split(',')
}
$env:AKUN = ConvertTo-Json -InputObject $akun -Compress
dart run bin/server.dart
```

Gunakan entri `$akun` dari sesi operator untuk menyerahkan token secara privat kepada pemilik akun. Setiap nama akun harus unik, tanpa informasi pribadi. Mitra **dapur** menangani menu bawaan. Server mendengarkan di 127.0.0.1 port 8080. Variabel HOST dan PORT dapat mengganti nilai tersebut. Gunakan satu proses per direktori data.

Pasang reverse proxy TLS di depan server. Contoh konfigurasi Caddy jika domain dan sertifikat tersedia di mesin yang sama.

```caddyfile
uji.example.org {
    reverse_proxy 127.0.0.1:8080
}
```

Di **Akun**, masukkan alamat WSS milik pengelola, misalnya `wss://uji.example.org`, dan token masing-masing. Konfigurasi disimpan dengan flutter_secure_storage bila tersedia. Gunakan **Kembali ke latihan** untuk menghapus konfigurasi dari perangkat. Penyimpanan lokal dan server tidak disinkronkan satu sama lain.

## Alur dan batas operasi

- Aksi dikirim sebagai JSON melalui WebSocket dengan token pada header Authorization. Server mengirim keadaan yang boleh dilihat akun saat tersambung dan setelah aksi. Pembaruan GPS tidak mengirim ulang katalog. Bila terputus, aplikasi mencoba kembali setiap lima detik. Pengemudi harus mengaktifkan posisi lagi dan memeriksa status sebelum mengulang aksi.
- Pesanan kuliner menunggu dapur. Perjalanan langsung mencari pengemudi. Radius penawaran 15 km dari titik jemput. Motor menangani kuliner. Pengemudi memilih sendiri jenis kendaraan. Server memeriksa kecocokan dan hanya menerima satu klaim. Pembatalan pelanggan tersedia sampai sebelum berangkat. Jika koneksi hilang saat perjalanan, sambungkan lagi dengan akun pengemudi yang sama. Belum ada pengalihan lewat operator.
- Tarif contoh memakai jarak geodesik 50 m sampai 100 km. Motor dan kuliner mulai Rp5.000 ditambah Rp2.000/km, Mobil Rp10.000 ditambah Rp3.500/km, XL Rp14.000 ditambah Rp4.500/km. Tambahan dibulatkan ke atas per Rp1.000. Harga makanan dikali jumlah 1–20 per satu jenis menu. Estimasi jalan OSRM tidak mengubah tarif.
- Tunai dan QRIS dicatat sebagai pilihan. QRIS memerlukan kode merchant resmi di luar aplikasi dan pengecekan penerimaan secara manual. Sistem belum membuat QR, memeriksa dana, mengurus pengembalian atau menghitung komisi.
- Posisi GPS dikirim saat pengemudi aktif di latar depan. Pelanggan melihatnya hanya pada tahap menuju jemput dan dalam perjalanan. Pengemudi yang memenuhi syarat bisa melihat detail titik jemput, tujuan, catatan dan nama pemesan sebelum menerima. Hindari memasukkan data sensitif. Tidak ada push notification saat aplikasi ditutup.
- Server menyimpan pesanan, percakapan, koordinat pesanan dan foto menu di data.json tanpa enkripsi aplikasi atau penghapusan otomatis. Posisi langsung pengemudi ada di memori. Batasi akses direktori, cadangkan sebelum perubahan, dan hapus data uji setelah sesi. Satu berkas JSON dan siaran riwayat penuh ditujukan untuk kelompok kecil. Jangan jalankan beberapa replika.
- Pencarian mengirim kata kunci ke [Photon](https://photon.komoot.io/), peta meminta ubin [OpenStreetMap](https://www.openstreetmap.org/copyright), dan permintaan arah mengirim koordinat ke [OSRM](https://project-osrm.org/). Server publik dapat membatasi akses. Ganti dengan layanan sendiri atau kontrak yang sesuai sebelum penggunaan skala besar. Tinjau [kebijakan ubin](https://operations.osmfoundation.org/policies/tiles/). Garis abu-abu menunjukkan jarak lurus jika rute belum tersedia.
- Sebelum operasi komersial, siapkan identitas terverifikasi, audit privasi, moderasi foto, pembatasan permintaan, prosedur keselamatan, penanganan sengketa, basis data transaksional, pemantauan dan pengujian beban. Belum ada jaminan biaya infrastruktur nol.

## Build dan kompatibilitas

Gunakan `flutter run` untuk pengembangan. Build Android rilis memakai `flutter build apk --release`. Gradle mencari keystore pribadi di `~/.ngojek/rilis.jks` dengan alias ngojek serta berkas pass terpisah di folder yang sama. Tanpa keystore, hasil CI belum ditandatangani. Jangan bagikan atau memasukkan kunci ke repositori. Pembaruan harus ditandatangani dengan kunci yang sama dan memakai versionCode lebih besar.

Jika pemasangan gagal, periksa versi Android, ABI, penyimpanan, kebijakan perangkat dan konflik tanda tangan. Jangan menghapus instalasi lama sebelum menyelamatkan data. Periksa sebab melalui `adb install -r nama.apk`. APK ini bukan paket untuk iPhone. Gunakan macOS, Xcode dan `flutter build ios --release --no-codesign` untuk memeriksa kompilasi iOS. Pemasangan pada perangkat Apple memerlukan signing dan provisioning.

# Bukti uji 0.2.0

[Build Android dan iOS](https://github.com/hairift/Ngojek/actions/runs/52750168263) menggunakan commit 257d0eb. APK di rilis ditandatangani terpisah dari build CI. [Skenario lintas akun](../test/lintas_akun.dart) menghasilkan [14 langkah](jejak.json) yang dapat diputar melalui demo HTML.

| Pemeriksaan | Hasil dan cakupan |
|---|---|
| Analisis Dart | Tidak ada masalah yang dilaporkan. |
| Flutter | Lima tes lulus. Login dan beranda terpisah untuk tiga peran pada lebar 320, 390, 430. Uji radius, jenis kendaraan, stok, chat dan penyerahan ke kurir. |
| Tiga akun | Registrasi, penolakan kode undangan salah, login ulang tanpa perubahan peran, dua transaksi, nama dan pelat pengemudi, penyaringan chat, konfirmasi pelanggan, pencabutan sesi. Uji berjalan di loopback. |
| Dua pengemudi | Hanya satu klaim diterima. Pesanan selesai dan tarif yang disimpan tetap sama ketika dibaca ulang. |
| Windows x64 | Server mandiri berhasil mendaftarkan pelanggan dan mengenali akun setelah restart. |
| Android | Pemasangan berhasil pada emulator API 36 x86_64. Perintah awal am start sempat timeout. Layar masuk kemudian tampil. Belum diuji di HP ARM fisik. |
| iOS | Build tanpa codesign lulus. Belum diuji pada iPhone. |
| Paket | APK v2 dan v3, versionCode 2, API minimum 24, target 36. zipalign -c -P 16 4 lulus. Ini bukan jaminan kompatibilitas semua perangkat. |

Data pengujian dibuat khusus untuk simulasi. Menu uji server berharga Rp20.000. Menu lokal APK berharga Rp22.000. Kedua skenario menggunakan ongkos Rp10.000. Belum ada uji dua HP di jaringan publik, pengujian skala produksi, atau transaksi finansial nyata.

SHA-256 APK `6387e89c4325b61cd496978bd1631b12dab4bd12f6d623dd8a069a2f6dca9e0d`

SHA-256 sertifikat `8a148ee54c6d50e987207b8c5bdce4dcf53cfb8b488bb1ef607a24a2573826e1`

Direktori verify menyimpan bukti historis versi 0.1. Gunakan skrip pada direktori test untuk menguji kode saat ini.

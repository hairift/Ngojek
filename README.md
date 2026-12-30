<p align="center"><img src="assets/logo.png" width="104" alt="Logo Ngojek"></p>
<h1 align="center">Ngojek</h1>
<p align="center">Pesan kendaraan dan makanan, terima perjalanan, atau kelola menu dari satu aplikasi.</p>
<p align="center">
<a href="https://github.com/hairift/Ngojek/releases/tag/v0.1.0"><img alt="Versi 0.1.0" src="https://img.shields.io/badge/versi-0.1.0-1646ed"></a>
<img alt="Android 7+" src="https://img.shields.io/badge/Android-7.0%2B-18775a">
<img alt="Flutter 3.47.1" src="https://img.shields.io/badge/Flutter-3.47.1-075cad">
<a href="LICENSE"><img alt="Lisensi milik pribadi" src="https://img.shields.io/badge/lisensi-proprietari-102441"></a>
</p>
<p align="center"><a href="https://github.com/hairift/Ngojek/releases/download/v0.1.0/Ngojek-0.1.0.apk"><b>Unduh APK Android</b></a> · <a href="docs/OPERASI.md">Panduan aplikasi dan server</a> · <a href="docs/EN.md">English</a></p>

**Versi uji terbatas.** APK membuka mode latihan satu perangkat. Cobalah sebagai pelanggan, lalu ganti peran untuk menerima pesanan sendiri. Tidak ada armada publik atau pemrosesan pembayaran nyata. Uji antarperangkat memerlukan server pribadi.

<p align="center"><img src="docs/demo.gif" width="254" alt="Demo pemesanan Ngojek di Android"></p>

## Coba dalam satu menit

1. Pilih **Motor** di Beranda. Jemput di Gedung Sate dan antar ke Stasiun Bandung.
2. Periksa tarif dan tekan **Pesan**. Pilih peran **Pengemudi** di tab Pesanan.
3. Aktifkan Motor dan tekan **Ambil pesanan**. Kembali ke **Pelanggan** untuk melihat perubahan status.

## Tampilan aplikasi

| Beranda | Cari tujuan | Rute perjalanan |
|:---:|:---:|:---:|
| ![Beranda](docs/utama.png) | ![Cari tujuan](docs/cari.png) | ![Rute perjalanan](docs/rute.png) |

| Tarif dan kapasitas | Mencari pengemudi | Pengemudi aktif |
|:---:|:---:|:---:|
| ![Tarif dan kapasitas](docs/tarif.png) | ![Mencari pengemudi](docs/pesan.png) | ![Pengemudi aktif](docs/online.png) |

| Penjemputan | Perjalanan dan chat | Riwayat |
|:---:|:---:|:---:|
| ![Penjemputan](docs/klaim.png) | ![Perjalanan dan chat](docs/jalan.png) | ![Riwayat](docs/selesai.png) |

| Katalog | Jumlah makanan | Rute antar |
|:---:|:---:|:---:|
| ![Katalog](docs/kuliner.png) | ![Jumlah makanan](docs/makanan.png) | ![Rute antar](docs/antar.png) |

| QRIS manual | Buka dapur | Foto menu |
|:---:|:---:|:---:|
| ![QRIS manual](docs/bayar.png) | ![Buka dapur](docs/toko.png) | ![Foto menu](docs/mitra.png) |

| Ketersediaan | Pilihan kendaraan | Akun dan server |
|:---:|:---:|:---:|
| ![Ketersediaan](docs/stok.png) | ![Pilihan kendaraan](docs/driver.png) | ![Akun dan server](docs/akun.png) |

## Layanan

| Layanan | Penggunaan |
|---|---|
| Motor | Satu penumpang. Pengemudi motor juga menerima pesanan kuliner. |
| Mobil dan Mobil XL | Pilihan empat atau enam penumpang dengan rincian tarif. |
| Kuliner | Satu jenis menu per pesanan, jumlah sampai 20. Mitra menandai makanan siap sebelum kurir mengambil. |
| Mitra | Foto galeri, harga, lokasi dapur, nama toko dan ketersediaan menu. |
| Pesanan | Pencarian pengemudi dalam 15 km, klaim tunggal, lokasi aktif, chat, pembatalan sebelum berangkat dan riwayat. |
| Peta | GPS, pin manual, pencarian tempat dan estimasi rute bila tersedia. Tarif contoh memakai jarak lurus. |
| Pembayaran | Pilihan tunai atau QRIS eksternal, dengan pengecekan manual. |

[Hasil pengujian dan checksum APK](docs/UJI.md) · Peta © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)

## Pengembangan

```sh
flutter pub get
dart analyze
flutter test
dart test/alur.dart
flutter run
```

- [Aplikasi Flutter](lib/main.dart) memuat tampilan, pemilihan peran dan koneksi. [Layanan](lib/layanan.dart) memeriksa tarif dan perpindahan status di mode latihan maupun di [server Dart](bin/server.dart).
- [Panduan operasi](docs/OPERASI.md) menjelaskan akun WSS, lokasi, data yang disimpan, keterbatasan, dan penandatanganan APK. [Catatan desain](docs/DESAIN.md) membandingkan cakupan dengan Kemana.
- [Pengujian otomatis](https://github.com/hairift/Ngojek/actions) mencakup kompilasi Android dan iOS tanpa sertifikat distribusi. APK rilis ditandatangani terpisah. Pemasangan iPhone memerlukan provisioning Apple. Belum ada IPA.

## Identitas Ngojek

<p align="center"><img src="assets/singa.png" width="40%" alt="Singa berhelm"><img src="assets/jaket.png" width="40%" alt="Konsep bagian belakang jaket Ngojek"></p>

© 2026 **Muhammad Arif Triyana**. Hak cipta dilindungi. Penjualan kembali dan penggunaan komersial tanpa izin tertulis dilarang. Lihat [lisensi](LICENSE).


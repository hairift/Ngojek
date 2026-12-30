<p align="center"><img src="assets/logo.png" width="104" alt="Logo Ngojek"></p>
<h1 align="center">Ngojek</h1>
<p align="center">Pesan kendaraan dan makanan, terima perjalanan, atau kelola menu dari satu aplikasi.</p>
<p align="center">
<a href="https://github.com/hairift/Ngojek/releases/tag/v0.2.0"><img alt="Versi 0.2.0" src="https://img.shields.io/badge/versi-0.2.0-1646ed"></a>
<img alt="Android 7+" src="https://img.shields.io/badge/Android-7.0%2B-18775a">
<img alt="Flutter 3.47.1" src="https://img.shields.io/badge/Flutter-3.47.1-075cad">
<a href="LICENSE"><img alt="Lisensi milik pribadi" src="https://img.shields.io/badge/lisensi-proprietari-102441"></a>
</p>
<p align="center"><a href="https://github.com/hairift/Ngojek/releases/download/v0.2.0/Ngojek-0.2.0.apk"><b>Unduh APK Android</b></a> · <a href="docs/OPERASI.md">Panduan aplikasi dan server</a> · <a href="docs/EN.md">English</a></p>

**Versi 0.2.0** memisahkan akun pelanggan, pengemudi dan mitra. Aplikasi langsung membuka halaman masuk. Pengguna layanan bersama hanya mendapat beranda dan tindakan milik peran yang disahkan server.

## Lihat pesanan dari tiga sisi

![Pemutaran ulang data tiga akun](docs/lintas-akun.gif)

[Unduh demo interaktif](https://github.com/hairift/Ngojek/releases/download/v0.2.0/simulasi.html) · [Data transaksi](docs/jejak.json) · [Skenario pengujian](test/lintas_akun.dart)

Buka berkas HTML di browser. Pilih Motor atau Kuliner, lalu putar atau geser garis waktu. Rekaman di atas memperlihatkan data yang diterima tiga sambungan WebSocket selama pengujian. Gambar layar aplikasi ada di bawah.

## Coba sendiri

1. **Satu HP** — buka Simulasi 3 akun di satu HP. Pilih Motor dari Gedung Sate ke Stasiun Bandung. Ketuk Pesan. Tiga klien memakai server sementara di dalam perangkat.
2. **Pengemudi** — aktifkan Motor, ambil pesanan, lalu kembali ke Pelanggan. Lihat nama pengemudi, posisi dan chat. Pengemudi menandai kedatangan, memulai perjalanan, lalu menyelesaikannya. Pelanggan mengonfirmasi penerimaan.
3. **Kuliner** — setelah pelanggan memesan, mitra menerima dan menyiapkan menu. Tawaran untuk pengemudi motor muncul setelah makanan siap. Isi chat tidak dikirim ke dapur.

Untuk akun di perangkat berbeda, jalankan [server Windows x64](https://github.com/hairift/Ngojek/releases/download/v0.2.0/Ngojek-Server.exe) atau server Dart dan ikuti [panduan HTTPS, WSS serta undangan](docs/OPERASI.md). Server baru tidak berisi akun atau menu contoh.

## Tampilan aplikasi

| Masuk | Daftar | Profil kendaraan |
|:---:|:---:|:---:|
| ![Masuk](docs/v02/masuk.png) | ![Daftar](docs/v02/daftar.png) | ![Profil kendaraan](docs/v02/registrasi.png) |

| Pelanggan | Katalog | Pilih tujuan |
|:---:|:---:|:---:|
| ![Pelanggan](docs/v02/sim.png) | ![Katalog](docs/v02/kuliner.png) | ![Pilih tujuan](docs/v02/tujuan.png) |

| Rute dan total | Menunggu dapur | Pesanan mitra |
|:---:|:---:|:---:|
| ![Rute dan total](docs/v02/rute.png) | ![Menunggu dapur](docs/v02/menunggu.png) | ![Pesanan mitra](docs/v02/dapur.png) |

| Sedang disiapkan | Siap diambil | Pengemudi |
|:---:|:---:|:---:|
| ![Sedang disiapkan](docs/v02/masak.png) | ![Siap diambil](docs/v02/siap.png) | ![Pengemudi](docs/v02/ojol.png) |

| Tawaran masuk | Pengemudi menerima | Pelanggan memantau |
|:---:|:---:|:---:|
| ![Tawaran masuk](docs/v02/tawaran.png) | ![Pengemudi menerima](docs/v02/driver.png) | ![Pelanggan memantau](docs/v02/pantau.png) |

| Tiba di lokasi | Pengantaran | Konfirmasi |
|:---:|:---:|:---:|
| ![Tiba di lokasi](docs/v02/tiba.png) | ![Pengantaran](docs/v02/jalan.png) | ![Konfirmasi](docs/v02/konfirmasi.png) |

| Bukti pelanggan | Riwayat mitra | Tambah menu |
|:---:|:---:|:---:|
| ![Bukti pelanggan](docs/v02/diterima.png) | ![Riwayat mitra](docs/v02/rekap.png) | ![Tambah menu](docs/v02/mitra.png) |

## Fitur dan batas penggunaan

| Akun | Kemampuan |
|---|---|
| Pelanggan | Motor, Mobil, XL, kuliner, lokasi GPS, pencarian tempat, estimasi rute, biaya, pembatalan, chat dan konfirmasi. |
| Pengemudi | Profil kendaraan dan pelat, status aktif, penawaran dalam 15 km, klaim tunggal, pembaruan posisi serta riwayat. |
| Mitra | Katalog, foto, lokasi, harga dan stok, terima atau tolak pesanan, tandai makanan siap. |

Khusus evaluasi terbatas. Belum ada server publik, pembayaran QRIS otomatis, verifikasi identitas, pengalihan pesanan oleh operator atau pengujian beban produksi. Peta © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). Pengoperasian bersama membutuhkan pengelola server.

## Pengembangan

```sh
flutter pub get
dart analyze
flutter test
dart test/alur.dart
dart test/lintas_akun.dart
flutter run
```

[Hasil pengujian](docs/UJI.md) · [Perbandingan Kemana](docs/DESAIN.md) · [Panduan server](docs/OPERASI.md) · [Build otomatis](https://github.com/hairift/Ngojek/actions)

Kode aplikasi berada di [lib](lib). Server [bin/server.dart](bin/server.dart) menggunakan mesin pesanan yang sama. Untuk menghasilkan ulang demo, jalankan pengujian lintas akun dengan variabel lingkungan BUKTI bernilai 1, kemudian jalankan `node tool/demo.mjs`.

## Identitas Ngojek


<p align="center"><img src="assets/singa.png" width="40%" alt="Singa berhelm"><img src="assets/jaket.png" width="40%" alt="Konsep bagian belakang jaket Ngojek"></p>

© 2026 **Muhammad Arif Triyana**. Hak cipta dilindungi. Penjualan kembali dan penggunaan komersial tanpa izin tertulis dilarang. Lihat [lisensi](LICENSE).




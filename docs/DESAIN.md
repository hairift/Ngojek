# Identitas dan keputusan desain

| Lambang | Maskot | Konsep jaket |
|:---:|:---:|:---:|
| ![N](../assets/logo.png) | ![Singa](../assets/singa.png) | ![Jaket](../assets/jaket.png) |

Huruf N membentuk lintasan yang diakhiri titik. Biru kobalt menandai tindakan utama, jingga menandai tujuan, dan warna gelap dipakai untuk teks. Maskot singa membawa helm dan memakai lambang di dada kanan. Animasi ringan bergoyang di beranda mengikuti pengaturan pengurangan gerak. Jaket merupakan konsep visual awal, belum berupa pola produksi.

## Acuan interaksi

- Titik jemput dan tujuan bisa diperiksa sebelum memesan. [Panduan GoRide](https://www.gojek.com/id-id/goride)
- Kapasitas penumpang ditampilkan bersama kelas mobil. [Pilihan GrabCar](https://help.grab.com/passenger/id-id/360001800748/)
- Pelanggan melihat pilihan tarif sebelum konfirmasi. [Panduan Uber](https://help.uber.com/id-ID/riders/article/how-to-request-a-ride--get-a-price-estimate?nodeId=67f41961-e0aa-4670-af32-58be02c7c492)
- Pengemudi memilih tawaran dari daftar. [Taxsee Driver](https://play.google.com/store/apps/details/?hl=id&id=com.taxsee.driver)

## Perbandingan dengan Kemana

Pemetaan berdasarkan kode Kotlin klien dan controller di salinan lokal Kemana-develop-0.0.1. Alur utama diuji dari ujung ke ujung. Tabel ini mencatat perbedaan yang masih ada.

| Konsep Kemana | Ngojek 0.2 | Perbedaan dan batas |
|---|---|---|
| AuthActivity dan FormCompleteActivity | Pendaftaran email dan sandi, sesi per peran, nama, jenis kendaraan dan pelat | Belum memakai login Google, foto profil atau verifikasi email |
| DriverDbController | Profil pengemudi disimpan dan dicari saat login. Kelas kendaraan dikunci server | Belum ada panel CRUD operator, pencarian publik berdasarkan email atau penghapusan mandiri |
| DriverController dan LocationServices | Aktif/luring, koordinat GPS, arah marker, hitungan pengemudi tersedia dalam 15 km | Posisi tepat hanya terlihat oleh pelanggan terkait selama penjemputan dan perjalanan. Aplikasi harus aktif |
| PlaceController dan PlaceHereController | GPS, pin, pencarian Photon, peta OpenStreetMap, rute OSRM sebelum memesan | Belum ada opsi HERE dan filter kotak batas. Peta pesanan aktif menunjukkan garis lurus dan posisi, bukan navigasi belokan |
| MessagingPresenter, RabbitServices, OrderController | WebSocket untuk penawaran, pembatalan sebelum berangkat, status dan chat. Server memeriksa satu klaim per pesanan | Tanpa broker RabbitMQ. Belum ada antrean tahan gangguan atau push saat aplikasi ditutup |
| OrderPresenter dan pelacakan | Terima, tiba di penjemputan, berangkat, selesai dan konfirmasi pelanggan | Belum ada perpindahan pengemudi oleh operator saat perjalanan berlangsung |
| Mitra kuliner Ngojek | Katalog dan stok, foto, permintaan ke dapur, terima, siap diambil, antar, konfirmasi | Satu jenis menu per pesanan. QRIS manual |

Bukti pengujian ada di [jejak transaksi](jejak.json) dan [catatan uji](UJI.md). Kode dan aset Kemana tidak disalin.

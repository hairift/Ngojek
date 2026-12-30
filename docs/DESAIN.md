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

## Pemetaan terhadap Kemana

| Area acuan | Implementasi Ngojek | Batas saat ini |
|---|---|---|
| DriverController dan DriverDbController | Identitas ditentukan operator, posisi saat aktif, radius dan kelas kendaraan | Belum ada CRUD pengemudi berbasis email atau panel admin |
| OrderController | Buat pesanan, klaim, pembatalan, perjalanan, riwayat | Pembatalan disimpan sebagai status. Belum ada pemulihan oleh operator |
| PlaceController dan PlaceHereController | Pencarian Photon, GPS, titik peta, rute OSRM | Belum ada penyedia HERE atau pencarian dalam kotak batas khusus |
| Sinkronisasi | WebSocket, status terpusat dan pembacaan ulang setelah sambung | Server satu proses dan aplikasi latar depan |

Kode dan aset referensi tidak disertakan. Pemetaan ini mencatat cakupan yang diperiksa dan belum membuktikan kesetaraan seluruh fitur.

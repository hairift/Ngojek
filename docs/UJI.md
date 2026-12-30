# Catatan uji 0.1.0

APK dibuat dari [e5f4c16](https://github.com/hairift/Ngojek/actions/runs/52699701702) lalu ditandatangani di mesin pemilik. Perubahan 966199e menyaring payload server untuk mitra dan menambah pengujian. Kode klien APK tetap sama.

| Pemeriksaan | Hasil dan batas |
|---|---|
| Flutter | Lima tes lulus. Tiga ukuran beranda dan formulir mitra, satu skenario kendaraan dan radius, satu skenario makanan, stok dan percakapan. |
| WebSocket | Tiga koneksi lokal, dua pengemudi bersaing. Klaim tunggal, perubahan status pelanggan, penolakan akses, tarif dan pemulihan berkas lulus. Belum diuji di dua HP melalui WSS publik. |
| Android | Instalasi berhasil pada emulator API 36 x86_64. Paket juga berisi armeabi-v7a dan arm64-v8a. Belum diuji di perangkat ARM fisik atau semua versi Android. |
| Waktu buka | Perintah am start pada emulator sempat timeout dan layar gelap. Setelah aplikasi dibuka ulang dengan GPU host, beranda tampil. Durasi startup perangkat fisik belum diukur. |
| Perjalanan | Uji manual pada aplikasi Android dalam mode latihan, Gedung Sate ke Stasiun Bandung. Estimasi rute 3,4 km. Tarif contoh motor Rp10.000. Pengemudi mengambil dan menyelesaikan pesanan. |
| iOS | Build macOS tanpa codesign berhasil di GitHub Actions. Belum diuji di iPhone. |
| Tanda tangan | apksigner memverifikasi v2 dan v3. zipalign -c -P 16 4 lulus. Ini memeriksa struktur paket dan tidak membuktikan kompatibilitas setiap pustaka native di perangkat dengan halaman 16 KB. |

SHA-256 APK `1ad679709e598a21d1df1bb4a8905f27da20c496ccb08d6f61dc47f31df07179`

SHA-256 sertifikat `8a148ee54c6d50e987207b8c5bdce4dcf53cfb8b488bb1ef607a24a2573826e1`

Ulangi dengan perintah pada [panduan](OPERASI.md). Bukti kegagalan yang sengaja dipicu ada di [verify/red](../verify/red). Pengujian ini berupa sampel skenario, tanpa klaim pembuktian formal.

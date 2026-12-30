import '../bin/server.dart' show tampilan;

import 'package:flutter_test/flutter_test.dart';
import 'package:ngojek/layanan.dart';

void main() {
  late Layanan layanan;
  setUp(() => layanan = Layanan());
  void pesan(int tipe, {int menu = 0, int harga = 22000}) {
    layanan.proses('Dina', 'Pelanggan', {
      'aksi': 'pesan',
      'tipe': tipe,
      'menu': menu,
      'asal': tempat.first,
      'tujuan': tempat[2],
      'jumlah': 2,
      'catatan': 'Gerbang A',
      'bayar': 'QRIS',
      'total':
          tarif(tipe, jarak(tempat.first, tempat[2])) +
          (tipe == 3 ? 2 * harga : 0),
    });
  }

  void aktif(int tipe, {List? titik}) => layanan.proses('Raka', 'Pengemudi', {
    'aksi': 'posisi',
    'titik': titik ?? tempat.first,
    'kendaraan': tipe,
  });
  void ambil() => layanan.proses('Raka', 'Pengemudi', {
    'aksi': 'lanjut',
    'id': 1,
    'status': 1,
  });
  test(
    'Kendaraan dan radius membatasi siapa yang dapat melihat dan mengambil',
    () {
      pesan(2);
      aktif(0);
      expect(layanan.lihat('Raka', 'Pengemudi')['pesanan'], isEmpty);
      expect(ambil, throwsFormatException);
      aktif(2, titik: ['Jakarta', -6.2, 106.8]);
      expect(ambil, throwsFormatException);
      aktif(2);
      ambil();
      expect(layanan.lihat('Dina', 'Pelanggan')['posisi'], isNotEmpty);
      expect(layanan.lihat('Lain', 'Pelanggan')['posisi'], isEmpty);
      layanan.proses('Dina', 'Pelanggan', {'aksi': 'batal', 'id': 1});
      expect(layanan.lihat('Dina', 'Pelanggan')['posisi'], isEmpty);
      pesan(1);
    },
  );
  test(
    'Mitra menerbitkan menu, mengubah stok dan menyerahkan pesanan ke kurir',
    () {
      layanan.proses('Warung', 'Mitra', {
        'aksi': 'menu',
        'nama': 'Ayam',
        'toko': 'Warung',
        'asal': tempat.first,
        'harga': 15000,
        'foto': 'sate',
      });
      void stok() =>
          layanan.proses('Warung', 'Mitra', {'aksi': 'stok', 'id': 3});
      stok();
      expect(() => pesan(3, menu: 3, harga: 15000), throwsFormatException);
      stok();
      pesan(3, menu: 3, harga: 15000);
      aktif(0);
      expect(ambil, throwsFormatException);
      void siap(String id) =>
          layanan.proses(id, 'Mitra', {'aksi': 'lanjut', 'id': 1, 'status': 0});
      expect(() => siap('dapur'), throwsFormatException);
      layanan.proses('Warung', 'Mitra', {'aksi': 'siapkan', 'id': 1});
      siap('Warung');
      ambil();
      void chat(String id) => layanan.proses(id, 'Pelanggan', {
        'aksi': 'chat',
        'id': 1,
        'teks': 'Halo',
      });
      expect(() => chat('Lain'), throwsFormatException);
      chat('Dina');
      expect(
        tampilan(layanan, 'Warung', 'Mitra')['pesanan'].single['chat'],
        isEmpty,
      );
      expect(
        tampilan(layanan, 'Raka', 'Pengemudi')['pesanan'].single['chat'].length,
        1,
      );
      expect(
        tampilan(layanan, 'Dina', 'Pelanggan')['pesanan'].single['chat'].length,
        1,
      );
      expect(layanan.daftar.single['chat'].length, 1);
    },
  );
}

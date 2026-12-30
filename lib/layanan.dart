import 'dart:convert';
import 'dart:io';
import 'dart:math';

typedef Data = Map<String, dynamic>;
const jenis = ['Motor', 'Mobil', 'Mobil XL', 'Kuliner'];
const tahap = [
  'Menunggu dapur',
  'Mencari pengemudi',
  'Menuju jemput',
  'Dalam perjalanan',
  'Selesai',
  'Dibatalkan',
];
const tempat = [
  ['Gedung Sate', -6.9025, 107.6188],
  ['Stasiun Bandung', -6.9143, 107.6021],
  ['Braga Citywalk', -6.9173, 107.6094],
  ['Alun-Alun Bandung', -6.9219, 107.6071],
  ['Institut Teknologi Bandung', -6.8915, 107.6107],
  ['Trans Studio Bandung', -6.9251, 107.6366],
];
double jarak(List a, List b) {
  const k = pi / 180;
  final h =
      pow(sin((a[1] - b[1]) * k / 2), 2) +
      cos(a[1] * k) * cos(b[1] * k) * pow(sin((a[2] - b[2]) * k / 2), 2);
  return 12742 * asin(sqrt(h.clamp(0, 1)));
}

int tarif(int tipe, double km) =>
    [5000, 10000, 14000, 5000][tipe] +
    (km * [2, 3.5, 4.5, 2][tipe]).ceil() * 1000;
void wajib(bool syarat, [String pesan = 'Tindakan tidak diizinkan']) {
  if (!syarat) throw FormatException(pesan);
}

List titik(List t) {
  wajib(
    t.length == 3 &&
        t.first is String &&
        t.first.length <= 120 &&
        t[1].abs() <= 90 &&
        t[2].abs() <= 180,
  );
  return t;
}

class Layanan {
  final File? berkas;
  final Map<String, List> posisi = {};
  final kendaraan = <String, int>{};
  final arah = <String, double>{};
  bool cocok(String id, Data p) =>
      posisi[id] != null &&
      kendaraan[id] == (p['tipe'] == 3 ? 0 : p['tipe']) &&
      jarak(posisi[id]!, p['asal']) <= 15;
  Data data = {
    'pesanan': [],
    'menu': <Data>[
      for (int i = 0; i < 3; i++)
        {
          'id': i,
          'nama': ['Nasi goreng telur', 'Sate ayam', 'Es kopi susu'][i],
          'harga': [22000, 26000, 16000][i],
          'foto': ['nasi', 'sate', 'kopi'][i],
          'mitra': 'dapur',
          'toko': 'Dapur Dago',
          'asal': tempat[0],
          'aktif': true,
        },
    ],
  };
  Layanan([this.berkas]) {
    if (berkas?.existsSync() ?? false) {
      data = jsonDecode(berkas!.readAsStringSync());
    }
  }
  List get daftar => data['pesanan'];
  List get menu => data['menu'];
  Data lihat(String id, String peran) {
    final hasil = daftar
        .where(
          (p) =>
              p['user'] == id ||
              p['driver'] == id ||
              p['mitra'] == id ||
              peran == 'Pengemudi' &&
                  p['status'] == 1 &&
                  posisi[id] != null &&
                  cocok(id, p),
        )
        .toList();
    return {
      'menu': menu,
      'dekat': {
        for (final p in hasil)
          if (p['status'] == 1 && p['user'] == id)
            p['id'].toString(): posisi.keys
                .where(
                  (k) =>
                      cocok(k, p) &&
                      !daftar.any((q) => q['driver'] == k && q['status'] < 4),
                )
                .length,
      },
      'arah': {
        for (final p in hasil)
          if (p['user'] == id &&
              (p['status'] == 2 || p['status'] == 3) &&
              posisi.containsKey(p['driver']))
            p['driver']: arah[p['driver']] ?? 0.0,
      },
      'pesanan': hasil,
      'posisi': {
        for (final p in hasil)
          if (p['user'] == id &&
              (p['status'] == 2 || p['status'] == 3) &&
              posisi.containsKey(p['driver']))
            p['driver']: posisi[p['driver']],
      },
      'online': posisi.containsKey(id),
      'kendaraan': kendaraan[id],
      'peran': peran,
      'id': id,
    };
  }

  // Semua validasi dan mutasi berlangsung sinkron di satu isolate.
  void proses(String id, String peran, Data a) {
    final aksi = a['aksi'];
    final sebelum = aksi == 'posisi' ? null : jsonEncode(data);
    try {
      switch (aksi) {
        case 'posisi':
          wajib(peran == 'Pengemudi');
          if (a['titik'] == null) {
            posisi.remove(id);
          } else {
            final int tipe = a['kendaraan'] ?? 0;
            wajib(tipe >= 0 && tipe <= 2);
            final sudut = (a['arah'] as num?)?.toDouble() ?? 0.0;
            wajib(sudut.isFinite);
            posisi[id] = titik(a['titik']);
            arah[id] = sudut % 360;
            kendaraan[id] = tipe;
          }
          return;
        case 'menu':
          wajib(peran == 'Mitra');
          final int harga = a['harga'];
          final String foto = a['foto'];
          wajib(
            harga > 0 &&
                harga <= 10000000 &&
                foto.length < 650000 &&
                foto.isNotEmpty,
            'Periksa harga atau ukuran foto',
          );
          if (!['nasi', 'sate', 'kopi'].contains(foto)) {
            base64Decode(foto);
          }
          for (final k in ['nama', 'toko']) {
            wajib(
              (a[k] as String).trim().isNotEmpty && a[k].length <= 48,
              'Isi nama toko dan menu',
            );
          }
          menu.add({
            'id': menu.length,
            'mitra': id,
            'aktif': true,
            'asal': titik(a['asal']),
            'toko': a['toko'],
            'nama': a['nama'],
            'harga': harga,
            'foto': foto,
          });
        case 'stok':
          final m = menu[a['id']];
          wajib(peran == 'Mitra' && m['mitra'] == id);
          m['aktif'] = !m['aktif'];
        case 'pesan':
          wajib(
            peran == 'Pelanggan' &&
                !daftar.any((p) => p['user'] == id && p['status'] < 4),
            'Selesaikan pesanan sebelumnya',
          );
          final int tipe = a['tipe'];
          wajib(tipe >= 0 && tipe <= 3);
          final m = tipe == 3 ? menu[a['menu']] : null;
          final int jumlah = m == null ? 1 : a['jumlah'];
          wajib(
            jumlah > 0 && jumlah <= 20 && (m == null || m['aktif']),
            'Menu habis atau jumlah tidak sesuai',
          );
          final asal = titik(m?['asal'] ?? a['asal']),
              tujuan = titik(a['tujuan']);
          final km = jarak(asal, tujuan);
          wajib(km >= 0.05 && km <= 100, 'Pilih tujuan antara 50 m dan 100 km');
          final biaya = tarif(tipe, km) + jumlah * ((m?['harga'] ?? 0) as int);
          wajib(a['total'] == biaya, 'Harga berubah, periksa kembali');
          wajib(
            ['Tunai', 'QRIS'].contains(a['bayar']) &&
                (a['catatan'] as String).length <= 100,
          );
          daftar.insert(0, {
            'id': daftar.length + 1,
            'user': id,
            'tipe': tipe,
            'asal': asal,
            'tujuan': tujuan,
            'total': biaya,
            'bayar': a['bayar'],
            'catatan': a['catatan'],
            'status': m == null ? 1 : 0,
            'mitra': m?['mitra'],
            'isi': m == null ? jenis[tipe] : '$jumlah × ${m["nama"]}',
            'waktu': DateTime.now().toUtc().toIso8601String(),
            'chat': [],
          });
        default:
          final p = daftar.firstWhere((p) => p['id'] == a['id']);
          final int s = p['status'];
          wajib(s < 4 || (s == 4 && aksi == 'terima'), 'Pesanan sudah ditutup');
          switch (aksi) {
            case 'terima':
              wajib(
                peran == 'Pelanggan' &&
                    p['user'] == id &&
                    s == 4 &&
                    p['diterima'] == null,
              );
              p['diterima'] = DateTime.now().toUtc().toIso8601String();
            case 'siapkan':
              wajib(
                peran == 'Mitra' &&
                    p['mitra'] == id &&
                    s == 0 &&
                    p['disiapkan'] != true,
              );
              p['disiapkan'] = true;
            case 'tiba':
              wajib(
                peran == 'Pengemudi' &&
                    p['driver'] == id &&
                    s == 2 &&
                    p['tiba'] != true,
              );
              p['tiba'] = true;
            case 'batal':
              wajib(
                (p['user'] == id && s <= 2) || (p['mitra'] == id && s == 0),
              );
              p['status'] = 5;
            case 'chat':
              wajib(s >= 2 && (p['user'] == id || p['driver'] == id));
              final String teks = a['teks'];
              wajib(teks.trim().isNotEmpty && teks.length <= 200);
              p['chat'].add({'dari': id, 'teks': teks});
            case 'lanjut':
              wajib(s == a['status'], 'Status sudah berubah');
              if (s == 0) {
                wajib(
                  peran == 'Mitra' &&
                      p['mitra'] == id &&
                      p['disiapkan'] == true,
                );
              } else if (s == 1) {
                wajib(
                  peran == 'Pengemudi' &&
                      posisi[id] != null &&
                      cocok(id, p) &&
                      !daftar.any((q) => q['driver'] == id && q['status'] < 4),
                  'Tidak dapat mengambil pesanan',
                );
                p['driver'] = id;
              } else {
                wajib(
                  peran == 'Pengemudi' &&
                      p['driver'] == id &&
                      (s != 2 || p['tiba'] == true),
                );
              }
              p['status'] = s + 1;
            default:
              throw const FormatException('Aksi tidak dikenal');
          }
      }
      if (berkas != null) {
        File('${berkas!.path}.tmp')
          ..writeAsStringSync(jsonEncode(data), flush: true)
          ..renameSync(berkas!.path);
      }
    } catch (_) {
      if (sebelum != null) {
        data = jsonDecode(sebelum);
      }
      rethrow;
    }
  }
}

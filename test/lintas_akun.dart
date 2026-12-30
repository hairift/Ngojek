import 'dart:io';
import 'dart:convert';

import 'package:ngojek/layanan.dart';
import 'package:ngojek/identitas.dart';
import 'package:ngojek/saluran.dart';
import 'package:ngojek/jaringan.dart';

void cek(bool benar) {
  if (!benar) throw StateError('Uji lintas akun gagal');
}

Future<void> main() async {
  final folder = Directory.systemTemp.createTempSync();
  final file = File('${folder.path}/akun');
  final kode = acak();
  final akses = Identitas(file, {'Mitra': kode, 'Pengemudi': kode});
  final data = Layanan()..menu.clear();
  final server = await jalankan(data, akses.akun, 0, akses: akses);
  final url = 'http://127.0.0.1:${server.port}';
  final semua = <Saluran>[];
  final sandi = acak();
  try {
    for (final peran in ['Pelanggan', 'Pengemudi', 'Mitra']) {
      final a = {
        'aksi': 'daftar',
        'nama': {
          'Pelanggan': 'Dina',
          'Pengemudi': 'Raka',
          'Mitra': 'Dago',
        }[peran],
        'peran': peran,
        'email': '$peran@example.org',
        'sandi': sandi,
        'kode': kode,
        'plat': 'D 1234 NG',
        'kendaraan': 0,
      };
      if (peran == 'Pengemudi') {
        try {
          await permintaan(url, {...a, 'kode': 'salah'});
          throw StateError('Undangan salah diterima');
        } on FormatException catch (e) {
          cek(e.message.contains('undangan'));
        }
      }
      final d = await permintaan(url, a);
      final c = Saluran(url, d);
      semua.add(c);
      await c.sambung();
      await c.tunggu((d) => d['peran'] == peran);
      stdout.writeln('Masuk $peran • ${d["nama"]}');
    }
    cek(!file.readAsStringSync().contains(sandi));
    final u = semua[0], r = semua[1], m = semua[2];
    final gagal = u.perubahan
        .firstWhere((d) => d['galat'] != null)
        .timeout(const Duration(seconds: 4));
    u.kirim({'aksi': 'posisi', 'titik': tempat[0]});
    await gagal;
    r.kirim({'aksi': 'posisi', 'titik': tempat[0], 'kendaraan': 2});
    await r.tunggu((d) => d['online'] == true && d['kendaraan'] == 0);
    m.kirim({
      'aksi': 'menu',
      'nama': 'Nasi goreng',
      'toko': 'Dago',
      'harga': 20000,
      'foto': 'nasi',
      'asal': tempat[0],
    });
    await u.tunggu((d) => d['menu'].length == 1);
    final jejak = <Data>[];
    for (final tipe in [0, 3]) {
      final n = tipe == 0 ? 1 : 2;
      Future<void> status(Saluran c, int s, {String? tanda}) async {
        await c.tunggu(
          (d) =>
              d['pesanan'].isNotEmpty &&
              d['pesanan'][0]['id'] == n &&
              d['pesanan'][0]['status'] == s &&
              (tanda == null || d['pesanan'][0][tanda] == true),
        );
      }

      Future<void> catat(String aksi) async {
        final rekam = <String, dynamic>{'aksi': aksi};
        for (final c in semua) {
          final List ps = c.data['pesanan'];
          final Data? p = ps.isEmpty || ps.first['id'] != n ? null : ps.first;
          rekam[c.peran] = p == null
              ? null
              : {
                  'id': n,
                  'status': p['status'],
                  'layanan': p['isi'],
                  'total': p['total'],
                  'pengemudi': p['pengemudi'],
                  'tiba': p['tiba'],
                  'disiapkan': p['disiapkan'],
                  'diterima': p['diterima'] != null,
                  'chat': p['chat'].length,
                };
        }
        jejak.add(rekam);
        stdout.writeln('#$n $aksi • ${tahap[u.data["pesanan"][0]["status"]]}');
      }

      u.kirim({
        'aksi': 'pesan',
        'tipe': tipe,
        'asal': tempat[0],
        'tujuan': tempat[1],
        'jumlah': 1,
        'menu': 0,
        'bayar': 'Tunai',
        'catatan': 'Gerbang A',
        'total':
            tarif(tipe, jarak(tempat[0], tempat[1])) + (tipe == 3 ? 20000 : 0),
      });
      if (tipe == 3) {
        await status(m, 0);
        await status(u, 0);
        await catat('Pesanan masuk ke dapur');
        m.kirim({'aksi': 'siapkan', 'id': n});
        await status(u, 0, tanda: 'disiapkan');
        await status(m, 0, tanda: 'disiapkan');
        await catat('Dago mulai memasak');
        m.kirim({'aksi': 'lanjut', 'id': n, 'status': 0});
      }
      await status(r, 1);
      await status(u, 1);
      if (tipe == 3) await status(m, 1);
      await catat('Tawaran muncul di Raka');
      r.kirim({'aksi': 'lanjut', 'id': n, 'status': 1});
      await status(u, 2);
      await status(r, 2);
      if (tipe == 3) await status(m, 2);
      cek(
        u.data['pesanan'][0]['pengemudi'] == 'Raka' &&
            u.data['pesanan'][0]['plat'] == 'D 1234 NG',
      );
      await catat('Dina melihat pengemudi');
      r.kirim({'aksi': 'tiba', 'id': n});
      await status(u, 2, tanda: 'tiba');
      await status(r, 2, tanda: 'tiba');
      u.kirim({'aksi': 'chat', 'id': n, 'teks': 'Terima kasih'});
      await r.tunggu((d) => d['pesanan'][0]['chat'].length == 1);
      if (tipe == 3) cek(m.data['pesanan'][0]['chat'].isEmpty);
      await catat('Raka tiba dan menerima chat');
      for (final s in [2, 3]) {
        r.kirim({'aksi': 'lanjut', 'id': n, 'status': s});
        await status(u, s + 1);
        await status(r, s + 1);
        if (tipe == 3) await status(m, s + 1);
        await catat(
          s == 2 ? 'Raka berangkat' : 'Raka menyelesaikan perjalanan',
        );
      }
      u.kirim({'aksi': 'terima', 'id': n});
      for (final c in [u, r, if (tipe == 3) m]) {
        await c.tunggu((d) => d['pesanan'].first['diterima'] != null);
      }
      await catat('Dina mengonfirmasi penerimaan');
    }
    final alih = await permintaan(url, {
      'aksi': 'masuk',
      'email': 'pelanggan@example.org',
      'sandi': sandi,
      'peran': 'Mitra',
    });
    cek(alih['peran'] == 'Pelanggan' && alih['id'] == u.id);
    final putus = u.perubahan
        .firstWhere((d) => d['putus'] == true)
        .timeout(const Duration(seconds: 5));
    await permintaan(url, {}, token: u.akun['token']);
    await putus;
    cek(!akses.akun.containsKey(u.akun['token']));
    if (Platform.environment['BUKTI'] == '1') {
      File('docs/jejak.json')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(jejak));
    }
    stdout.writeln(
      'Lulus • dua pesanan, tiga akun, hak akses, chat privat, keluar',
    );
  } finally {
    for (final c in semua) {
      c.tutup();
    }
    await server.close(force: true);
    folder.deleteSync(recursive: true);
  }
}

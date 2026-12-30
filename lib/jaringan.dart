import 'dart:async';
import 'dart:io';

import 'identitas.dart';

import 'dart:convert';

import 'package:ngojek/layanan.dart';

// Saring di batas jaringan agar isi chat tidak pernah dikirim ke perangkat toko.
Data tampilan(Layanan layanan, String id, String peran) {
  final hasil = layanan.lihat(id, peran);
  if (peran == 'Mitra') {
    hasil['pesanan'] = [
      for (final p in hasil['pesanan']) {...p, 'chat': []},
    ];
  }
  return hasil;
}

Future<HttpServer> jalankan(
  Layanan layanan,
  Data akun,
  int port, {
  String host = '127.0.0.1',
  Identitas? akses,
}) async {
  final server = await HttpServer.bind(host, port);
  final klien = <WebSocket, List>{};
  void siarkan({bool gps = false}) {
    for (final e in klien.entries) {
      final hasil = tampilan(layanan, e.value[0], e.value[1]);
      if (akses != null) {
        final profil = akses.profil(e.value[0]);
        hasil['nama'] = profil?['nama'];
        hasil['pesanan'] = [
          for (final p in hasil['pesanan'])
            {
              ...p,
              'pelanggan': akses.profil(p['user'])?['nama'],
              if (p['driver'] != null) ...{
                'pengemudi': akses.profil(p['driver'])?['nama'],
                'plat': akses.profil(p['driver'])?['plat'],
              },
            },
        ];
      }
      if (gps) {
        hasil.remove('menu');
      }
      e.key.add(jsonEncode(hasil));
    }
  }

  final kunciKlien = <WebSocket, String>{};
  void periksa() {
    akses?.bersihkan();
    for (final e in kunciKlien.entries.toList()) {
      if (!akun.containsKey(e.value)) {
        klien.remove(e.key);
        e.key.close(4001, 'Sesi berakhir');
      }
    }
  }

  final pemeriksa = akses == null
      ? null
      : Timer.periodic(const Duration(seconds: 20), (_) => periksa());
  server.listen((r) async {
    try {
      if (akses != null && r.method == 'POST') {
        r.response.headers.contentType = ContentType.json;
        r.response.headers.set('cache-control', 'no-store');
        if (r.uri.path == '/keluar') {
          akses.cabut(r.headers.value('authorization') ?? '');
          periksa();
          r.response.write('{}');
        } else {
          wajib(
            r.uri.path == '/akun' &&
                r.contentLength > 0 &&
                r.contentLength < 4096,
          );
          final Data a = jsonDecode(
            await utf8.decoder
                .bind(r)
                .join()
                .timeout(const Duration(seconds: 8)),
          );
          final d = await akses.proses(
            a,
            r.connectionInfo!.remoteAddress.address,
          );
          r.response.write(jsonEncode(d));
        }
        await r.response.close();
        return;
      }
      periksa();
      final kunci = r.headers.value('authorization');
      final identitas = akun[kunci];
      if (identitas == null || !WebSocketTransformer.isUpgradeRequest(r)) {
        r.response.statusCode = 403;
        await r.response.close();
        return;
      }
      final ws = await WebSocketTransformer.upgrade(r);
      ws.pingInterval = const Duration(seconds: 20);
      klien[ws] = identitas;
      kunciKlien[ws] = kunci!;
      siarkan();
      try {
        await for (final pesan in ws) {
          try {
            wajib(pesan is String && pesan.length < 700000);
            final Data aksi = jsonDecode(pesan);
            periksa();
            if (!akun.containsKey(kunci)) break;
            if (akses != null && aksi['aksi'] == 'posisi') {
              aksi['kendaraan'] = akses.profil(identitas[0])?['kendaraan'];
            }
            layanan.proses(identitas[0], identitas[1], aksi);
            siarkan(gps: aksi['aksi'] == 'posisi');
          } catch (e) {
            ws.add(
              jsonEncode({
                'galat': e is FormatException
                    ? e.message
                    : 'Periksa data pesanan',
              }),
            );
          }
        }
      } on IOException {
        /* Putus jaringan. */
      } finally {
        klien.remove(ws);
        kunciKlien.remove(ws);
        if (!klien.values.any((v) => v[0] == identitas[0])) {
          layanan.posisi.remove(identitas[0]);
        }
        siarkan();
      }
    } catch (e) {
      try {
        r.response.statusCode = 400;
        r.response.write(
          jsonEncode({
            'galat': e is FormatException && e.source == null
                ? e.message
                : 'Permintaan tidak dapat diproses',
          }),
        );
        await r.response.close();
      } catch (_) {}
    }
  }, onDone: () => pemeriksa?.cancel());
  return server;
}

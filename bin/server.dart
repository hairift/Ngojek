import 'dart:io';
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
}) async {
  final server = await HttpServer.bind(host, port);
  final klien = <WebSocket, List>{};
  void siarkan({bool gps = false}) {
    for (final e in klien.entries) {
      final hasil = tampilan(layanan, e.value[0], e.value[1]);
      if (gps) {
        hasil.remove('menu');
      }
      e.key.add(jsonEncode(hasil));
    }
  }

  server.listen((r) async {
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
    siarkan();
    try {
      await for (final pesan in ws) {
        try {
          wajib(pesan is String && pesan.length < 700000);
          final Data aksi = jsonDecode(pesan);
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
      if (!klien.values.any((v) => v[0] == identitas[0])) {
        layanan.posisi.remove(identitas[0]);
      }
      siarkan();
    }
  });
  return server;
}

Future<void> main() async {
  final env = Platform.environment;
  final Data akun = jsonDecode(env['AKUN'] ?? '{}');
  wajib(
    akun.values.every(
          (a) =>
              a is List &&
              a.length == 2 &&
              a[0] is String &&
              ['Pelanggan', 'Mitra', 'Pengemudi'].contains(a[1]),
        ) &&
        akun.values.map((a) => a[0]).toSet().length == akun.length &&
        akun.values.any((a) => a[0] == 'dapur' && a[1] == 'Mitra') &&
        akun.keys.every((k) => k.length >= 24),
    'Atur AKUN sesuai README',
  );
  final s = await jalankan(
    Layanan(File('data.json')),
    akun,
    int.parse(env['PORT'] ?? '8080'),
    host: env['HOST'] ?? '127.0.0.1',
  );
  stdout.writeln('Ngojek aktif di ${s.address.address}:${s.port}');
}

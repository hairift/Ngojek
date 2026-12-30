import 'dart:io';
import 'dart:convert';

import 'package:ngojek/layanan.dart';

import '../bin/server.dart' as api;

void cek(bool ok) {
  if (!ok) throw StateError('Aturan pesanan gagal');
}

void tolak(void Function() f) {
  try {
    f();
  } on FormatException {
    return;
  }
  throw StateError('Aksi ilegal diterima');
}

Future<void> main() async {
  final dir = Directory.systemTemp.createTempSync();
  final file = File('${dir.path}/data');
  final l = Layanan(file);
  final a = {
    'aksi': 'pesan',
    'tipe': 0,
    'asal': tempat[0],
    'tujuan': tempat[1],
    'total': tarif(0, jarak(tempat[0], tempat[1])),
    'bayar': 'Tunai',
    'catatan': '',
  };
  tolak(() => l.proses('u', 'Pelanggan', {...a, 'total': 0}));
  l.proses('u', 'Pelanggan', a);
  tolak(() => l.proses('u', 'Pelanggan', a));
  final s = await api.jalankan(l, {
    'a': ['a', 'Pengemudi'],
    'b': ['b', 'Pengemudi'],
    'u': ['u', 'Pelanggan'],
  }, 0);
  final koneksi = <WebSocket>[];
  final ambil = {'aksi': 'lanjut', 'id': 1, 'status': 1};
  tolak(() => l.proses('a', 'Pengemudi', ambil));
  for (final k in ['a', 'b', 'u']) {
    final ws = await WebSocket.connect(
      'ws://127.0.0.1:${s.port}',
      headers: {'authorization': k},
    );
    koneksi.add(ws);
    if (k != 'u') {
      ws.add(jsonEncode({'aksi': 'posisi', 'titik': tempat[0]}));
    }
  }
  final tunggu = koneksi.last
      .map((m) => jsonDecode(m))
      .firstWhere((d) => d['pesanan'][0]['status'] == 2)
      .timeout(const Duration(seconds: 5));
  for (final ws in koneksi.take(2)) {
    ws.add(jsonEncode(ambil));
  }
  final p = (await tunggu)['pesanan'][0];
  final id = p['driver'];
  cek(['a', 'b'].contains(id));
  tolak(
    () => l.proses(id == 'a' ? 'b' : 'a', 'Pengemudi', {...ambil, 'status': 2}),
  );
  l.proses(id, 'Pengemudi', {'aksi': 'tiba', 'id': 1});
  for (final i in [2, 3]) {
    l.proses(id, 'Pengemudi', {...ambil, 'status': i});
  }
  tolak(() => l.proses(id, 'Pengemudi', {...ambil, 'status': 4}));
  cek(l.lihat('u', 'Pelanggan')['posisi'].isEmpty);
  final akhir = Layanan(file).daftar.single;
  cek(
    akhir['total'] == a['total'] &&
        akhir['status'] == 4 &&
        akhir['driver'] == id,
  );
  for (final ws in koneksi) {
    ws.close();
  }
  await s.close(force: true);
  dir.deleteSync(recursive: true);
  stdout.writeln(
    'OK • 3 socket, klaim tunggal, tarif, akses, status, pemulihan',
  );
  exit(0);
}

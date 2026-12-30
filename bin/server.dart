import 'dart:io';

import 'package:ngojek/layanan.dart';
import 'package:ngojek/identitas.dart';
import 'package:ngojek/jaringan.dart';
export 'package:ngojek/jaringan.dart' show jalankan, tampilan;

Future<void> main() async {
  final env = Platform.environment;
  final folder = Directory(env['DIREKTORI'] ?? 'var')
    ..createSync(recursive: true);
  final kunci = File(
    '${folder.path}/proses.lock',
  ).openSync(mode: FileMode.append)..lockSync();
  final akses = Identitas(File('${folder.path}/akun.json'), {
    'Mitra': env['KODE_MITRA'] ?? '',
    'Pengemudi': env['KODE_PENGEMUDI'] ?? '',
  });
  final data = Layanan(File('${folder.path}/pesanan.json'));
  data.menu.removeWhere((m) => m['mitra'] == 'dapur');
  final server = await jalankan(
    data,
    akses.akun,
    int.parse(env['PORT'] ?? '8080'),
    host: env['HOST'] ?? '127.0.0.1',
    akses: akses,
  );
  stdout.writeln('Ngojek aktif di ${server.address.address}:${server.port}');
  ProcessSignal.sigint.watch().first.then((_) async {
    await server.close(force: true);
    kunci.closeSync();
    exit(0);
  });
}

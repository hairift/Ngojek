import 'dart:io';
import 'dart:convert';

import 'package:ngojek/saluran.dart';
import 'package:ngojek/identitas.dart';

Future<void> main() async {
  final folder = await Directory.systemTemp.createTemp('ngojek-uji');
  final data = {
    'nama': 'Ayu',
    'email': 'ayu@example.org',
    'sandi': acak(),
    'peran': 'Pelanggan',
  };
  String? id;
  try {
    for (final aksi in ['daftar', 'masuk']) {
      final proses = await Process.start(
        'build/server/Ngojek-Server.exe',
        [],
        environment: {'DIREKTORI': folder.path, 'PORT': '0'},
      );
      try {
        final siap = await proses.stdout
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .first
            .timeout(const Duration(seconds: 10));
        final url = 'http://127.0.0.1:${siap.split(':').last}';
        final d = await permintaan(url, {...data, 'aksi': aksi});
        if (d['peran'] != 'Pelanggan' || (id != null && id != d['id'])) {
          throw StateError('Sesi akun berbeda');
        }
        id = d['id'];
        stdout.writeln('Lulus $aksi server Windows');
      } finally {
        proses.kill(ProcessSignal.sigint);
        await proses.exitCode.timeout(const Duration(seconds: 10));
      }
    }
  } finally {
    await folder.delete(recursive: true);
  }
}

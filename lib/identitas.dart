import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import 'layanan.dart';

String acak() {
  final sumber = Random.secure();
  return base64UrlEncode(List.generate(32, (_) => sumber.nextInt(256)));
}

class Identitas {
  final File berkas;
  final Map<String, String> undangan;
  final Data pengguna;
  final sesi = <String, DateTime>{};
  final Data akun = {};
  final batas = <String, List<DateTime>>{};
  int sibuk = 0;
  Identitas(this.berkas, this.undangan)
    : pengguna = berkas.existsSync()
          ? jsonDecode(berkas.readAsStringSync())
          : {};
  Data? profil(String id) =>
      pengguna.values.cast<Data>().where((p) => p['id'] == id).firstOrNull;
  void cabut(String token) {
    akun.remove(token);
    sesi.remove(token);
  }

  void bersihkan() {
    final sekarang = DateTime.now();
    for (final t in sesi.keys.toList()) {
      if (!sesi[t]!.isAfter(sekarang)) {
        cabut(t);
      }
    }
    batas.removeWhere((k, v) => sekarang.difference(v.last).inMinutes >= 5);
  }

  static Future<List<int>> turunkan(String sandi, String garam) async {
    final k = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 600000,
      bits: 256,
    ).deriveKeyFromPassword(password: sandi, nonce: base64Url.decode(garam));
    return k.extractBytes();
  }

  Future<Data> proses(Data a, String ip) async {
    bersihkan();
    final waktu = DateTime.now();
    final upaya = batas.putIfAbsent(ip, () => []);
    upaya.removeWhere((t) => waktu.difference(t).inMinutes >= 5);
    wajib(
      upaya.length < 18 && sibuk < 4,
      'Terlalu banyak permintaan. Coba lagi nanti.',
    );
    upaya.add(waktu);
    final email = (a['email'] as String).trim().toLowerCase();
    final String sandi = a['sandi'];
    wajib(
      email.length <= 160 &&
          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email),
      'Periksa email',
    );
    wajib(
      sandi.length >= 10 && sandi.length <= 128,
      'Gunakan 10–128 karakter untuk kata sandi',
    );
    final daftar = a['aksi'] == 'daftar';
    final Data? lama = pengguna[email];
    final String garam = lama?['garam'] ?? acak();
    sibuk++;
    late List<int> hasil;
    try {
      hasil = await Isolate.run(() => turunkan(sandi, garam));
    } finally {
      sibuk--;
    }
    if (daftar) {
      wajib(!pengguna.containsKey(email), 'Email sudah terdaftar');
      final String peran = a['peran'], nama = a['nama'].trim();
      wajib(
        ['Pelanggan', 'Mitra', 'Pengemudi'].contains(peran) &&
            nama.length >= 2 &&
            nama.length <= 40,
        'Periksa nama dan peran',
      );
      if (peran != 'Pelanggan') {
        wajib(
          undangan[peran] != null &&
              undangan[peran]!.length >= 16 &&
              a['kode'] == undangan[peran],
          'Kode undangan tidak sesuai',
        );
      }
      final sopir = peran == 'Pengemudi';
      if (sopir) {
        wajib(
          [0, 1, 2].contains(a['kendaraan']) &&
              RegExp(r'^[A-Z0-9 ]{3,14}$').hasMatch(a['plat']),
          'Periksa data kendaraan',
        );
      }
      pengguna[email] = {
        'id': acak().substring(0, 18),
        'nama': nama,
        'peran': peran,
        'garam': garam,
        'hash': base64Encode(hasil),
        if (sopir) ...{'kendaraan': a['kendaraan'], 'plat': a['plat']},
      };
      try {
        File('${berkas.path}.tmp')
          ..writeAsStringSync(jsonEncode(pengguna), flush: true)
          ..renameSync(berkas.path);
      } catch (_) {
        pengguna.remove(email);
        rethrow;
      }
    } else {
      wajib(
        lama != null && Mac(hasil) == Mac(base64Decode(lama['hash'])),
        'Email atau kata sandi tidak sesuai',
      );
    }
    final p = pengguna[email];
    final k = acak();
    sesi[k] = waktu.add(const Duration(hours: 12));
    akun[k] = [p['id'], p['peran']];
    return {
      'token': k,
      'id': p['id'],
      'peran': p['peran'],
      'nama': p['nama'],
      if (p['plat'] != null) ...{
        'plat': p['plat'],
        'kendaraan': p['kendaraan'],
      },
    };
  }
}

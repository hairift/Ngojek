import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'layanan.dart';
import 'jaringan.dart';
import 'identitas.dart';

Future<Data> permintaan(String alamat, Data isi, {String? token}) async {
  final uri = Uri.parse(alamat);
  wajib(
    uri.scheme == 'https' || uri.host == '127.0.0.1',
    'Server harus memakai HTTPS',
  );
  final klien = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final r = await klien.postUrl(
      uri.resolve(token == null ? '/akun' : '/keluar'),
    );
    r.followRedirects = false;
    r.headers.contentType = ContentType.json;
    if (token != null) r.headers.set('authorization', token);
    final b = utf8.encode(jsonEncode(isi));
    r.contentLength = b.length;
    r.add(b);
    final hasil = await r.close().timeout(const Duration(seconds: 35));
    final Data d = jsonDecode(
      await utf8.decoder
          .bind(hasil)
          .join()
          .timeout(const Duration(seconds: 10)),
    );
    if (d['galat'] != null) throw FormatException(d['galat']);
    wajib(hasil.statusCode == 200);
    return d;
  } finally {
    klien.close(force: true);
  }
}

class Saluran {
  final String alamat;
  final Data akun;
  Saluran(this.alamat, this.akun);
  String get peran => akun['peran'];
  String get id => akun['id'];
  final _perubahan = StreamController<Data>.broadcast();
  Stream<Data> get perubahan => _perubahan.stream;
  Data data = {'pesanan': [], 'menu': [], 'posisi': {}, 'online': false};
  WebSocket? koneksi;
  Timer? ulang;
  bool ditutup = false, kedaluwarsa = false;
  bool get aktif => koneksi != null && koneksi!.readyState == WebSocket.open;
  Future<void> sambung() async {
    if (ditutup || kedaluwarsa || aktif) return;
    ulang?.cancel();
    try {
      final tujuan = Uri.parse(alamat);
      final ws = await WebSocket.connect(
        tujuan
            .replace(scheme: tujuan.scheme == 'https' ? 'wss' : 'ws', path: '/')
            .toString(),
        headers: {'authorization': akun['token']},
      ).timeout(const Duration(seconds: 10));
      if (ditutup) {
        await ws.close();
        return;
      }
      koneksi = ws;
      ws.pingInterval = const Duration(seconds: 15);
      ws.listen(
        (pesan) {
          if (ditutup) return;
          final Data d = jsonDecode(pesan);
          if (d['galat'] == null) {
            d['menu'] ??= data['menu'];
            data = d;
          }
          _perubahan.add(d);
        },
        onError: (_) {},
        onDone: () {
          if (ws.closeCode == 4001) kedaluwarsa = true;
          putus();
        },
      );
    } catch (e) {
      if (e is WebSocketException && e.toString().contains('403')) {
        kedaluwarsa = true;
      }
      putus();
    }
  }

  void putus() {
    koneksi = null;
    if (ditutup) return;
    _perubahan.add({'putus': true});
    if (!kedaluwarsa) ulang = Timer(const Duration(seconds: 4), sambung);
  }

  void kirim(Data a) {
    wajib(aktif, 'Koneksi terputus');
    koneksi!.add(jsonEncode(a));
  }

  Future<void> tunggu(bool Function(Data) syarat) async {
    if (syarat(data)) return;
    await perubahan
        .firstWhere(
          (d) => d['galat'] == null && d['putus'] == null && syarat(d),
        )
        .timeout(const Duration(seconds: 10));
  }

  void tutup() {
    ditutup = true;
    ulang?.cancel();
    koneksi?.close();
    _perubahan.close();
  }
}

// Tiga sambungan independen memakai server yang sama dengan mode jaringan.
class Simulasi {
  final List<Saluran> klien;
  final HttpServer server;
  Simulasi(this.klien, this.server);
  static Future<Simulasi> mulai() async {
    final akun = {
      for (final e in [
        ['Dina', 'Pelanggan'],
        ['Raka', 'Pengemudi'],
        ['dapur', 'Mitra'],
      ])
        acak(): e,
    };
    final server = await jalankan(Layanan(), akun, 0);
    final klien = [
      for (final e in akun.entries)
        Saluran('http://127.0.0.1:${server.port}', {
          'token': e.key,
          'id': e.value.first,
          'nama': e.value.first,
          'peran': e.value.last,
        }),
    ];
    final simulasi = Simulasi(klien, server);
    try {
      await Future.wait(
        klien.map((c) async {
          await c.sambung();
          await c.tunggu((d) => d['id'] == c.id);
        }),
      );
      return simulasi;
    } catch (_) {
      simulasi.tutup();
      rethrow;
    }
  }

  void tutup() {
    for (final c in klien) {
      c.tutup();
    }
    server.close(force: true);
  }
}

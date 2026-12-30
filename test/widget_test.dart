import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngojek/main.dart';
import 'package:ngojek/layanan.dart';
import 'package:ngojek/saluran.dart';

void main() {
  for (final lebar in [320.0, 390.0, 430.0]) {
    testWidgets('Masuk dan tiga beranda terpisah $lebar', (uji) async {
      uji.view.physicalSize = Size(lebar, 850);
      uji.view.devicePixelRatio = 1;
      addTearDown(uji.view.reset);
      await uji.pumpWidget(const MaterialApp(home: Pintu()));
      await uji.pump(const Duration(seconds: 1));
      expect(find.text('Masuk'), findsOneWidget);
      for (final p in ['Pelanggan', 'Pengemudi', 'Mitra']) {
        final c = Saluran('https://example.org', {
          'id': 'dapur',
          'peran': p,
          'nama': 'Ayu',
          'kendaraan': 0,
        });
        c.data = Layanan().lihat(c.id, p);
        await uji.pumpWidget(
          MaterialApp(home: Rumah(c, () {}, key: ValueKey(p))),
        );
        await uji.pump(const Duration(seconds: 1));
        expect(
          find.text('Cari tujuanmu'),
          p == 'Pelanggan' ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Bursa perjalanan'),
          p == 'Pengemudi' ? findsOneWidget : findsNothing,
        );
        expect(
          find.text('Tambah menu'),
          p == 'Mitra' ? findsOneWidget : findsNothing,
        );
        c.tutup();
      }
    });
  }
}

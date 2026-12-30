import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngojek/main.dart';
import 'package:ngojek/layanan.dart';

void main() {
  for (final lebar in [320.0, 390.0, 430.0]) {
    testWidgets('Beranda dan mitra $lebar', (uji) async {
      uji.view.physicalSize = Size(lebar, 850);
      uji.view.devicePixelRatio = 1;
      addTearDown(uji.view.reset);
      await uji.pumpWidget(MaterialApp(home: Rumah(Layanan())));
      await uji.pump(const Duration(seconds: 1));
      expect(find.text('Mobil XL'), findsOneWidget);
      await uji.tap(find.text('Mitra'));
      await uji.pump(const Duration(seconds: 1));
      await uji.tap(find.text('Coba sebagai mitra'));
      await uji.pump(const Duration(seconds: 1));
      expect(find.text('Tambah menu'), findsOneWidget);
    });
  }
}

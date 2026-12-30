import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import 'saluran.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'layanan.dart';
part 'masuk.dart';

const biru = Color(0xff1646ed),
    tinta = Color(0xff102441),
    redup = Color(0xff576983),
    pucat = Color(0xffeff4ff);
final pesan = GlobalKey<ScaffoldMessengerState>();
void info(String s) {
  pesan.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(s)));
}

String rp(int n) =>
    'Rp${n.toString().replaceAllMapped(RegExp(r"(\d)(?=(\d{3})+$)"), (m) => "${m[1]}.")}';
Widget gambar(String nama, [double ukuran = 64]) => SizedBox.square(
  dimension: ukuran,
  child: nama.length < 12
      ? Image.asset('assets/$nama.png', fit: BoxFit.contain)
      : Image.memory(
          base64Decode(nama),
          fit: BoxFit.cover,
          errorBuilder: (_, a, b) => const Icon(Icons.broken_image),
        ),
);
Widget tebal(String s, [double ukuran = 18, Color warna = tinta]) => Text(
  s,
  style: TextStyle(
    fontSize: ukuran,
    color: warna,
    fontWeight: FontWeight.w800,
    letterSpacing: -.45,
    height: 1.2,
  ),
);
Widget ruang([double n = 16]) => SizedBox(width: n, height: n);
Widget kotak(Widget anak, {Color warna = Colors.white, double jarak = 16}) =>
    Container(
      padding: EdgeInsets.all(jarak),
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(type: MaterialType.transparency, child: anak),
    );
Widget tombol(String s, VoidCallback? aksi) => SizedBox(
  width: double.infinity,
  child: FilledButton(onPressed: aksi, child: Text(s)),
);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: pesan,
      title: 'Ngojek',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: biru,
          primary: biru,
          surface: Colors.white,
          onSurface: tinta,
        ),
        scaffoldBackgroundColor: const Color(0xfff5f7fb),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          centerTitle: false,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(48, 52),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: pucat,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const Pintu(),
    ),
  );
}

class Rumah extends StatefulWidget {
  final Saluran klien;
  final VoidCallback keluar;
  final bool latihan;
  const Rumah(this.klien, this.keluar, {super.key, this.latihan = false});
  @override
  State<Rumah> createState() => _RumahState();
}

class _RumahState extends State<Rumah> {
  Saluran get klien => widget.klien;
  String get peran => klien.peran;
  String get id => klien.id;
  String get panggilan => klien.akun['nama'];
  bool get latihan => widget.latihan;
  Data get data => klien.data;
  List get menu => data['menu'];
  List get daftar => data['pesanan'];
  int tab = 0, kendaraan = 0;
  late final StreamSubscription<Data> langganan;
  StreamSubscription<Position>? gps;
  final nama = TextEditingController(),
      harga = TextEditingController(),
      toko = TextEditingController(text: 'Dapur Dago');
  String foto = 'nasi';
  List lokasi = tempat[0];
  String? terakhir;
  int jumlahMenu = 0;
  @override
  void initState() {
    super.initState();
    kendaraan = klien.akun['kendaraan'] ?? data['kendaraan'] ?? 0;
    if (peran == 'Pelanggan' && daftar.any((p) => p['status'] < 4)) {
      tab = 1;
    }
    if (peran == 'Mitra' && daftar.any((p) => p['status'] == 0)) {
      tab = 1;
    }
    jumlahMenu = menu.length;
    langganan = klien.perubahan.listen((d) {
      if (!mounted) return;
      if (d['galat'] != null) {
        info(d['galat']);
        return;
      }
      if (d['putus'] == true) {
        gps?.cancel();
      }
      if (menu.length > jumlahMenu &&
          menu.last['mitra'] == id &&
          menu.last['nama'] == nama.text) {
        nama.clear();
        harga.clear();
        foto = 'nasi';
        info('Menu berhasil diterbitkan');
      }
      jumlahMenu = menu.length;
      if (daftar.isNotEmpty) {
        final p = daftar.first;
        final k = '${p["id"]}/${p["status"]}';
        if (k != terakhir) {
          terakhir = k;
          if (p['status'] < 4 && peran != 'Pengemudi') {
            tab = 1;
          }
          info('#${p["id"]} • ${tahap[p["status"]]}');
        }
      }
      setState(() {});
    });
  }

  bool kirim(Data a) {
    try {
      klien.kirim(a);
      return true;
    } on FormatException catch (e) {
      info(e.message);
      return false;
    }
  }

  @override
  void dispose() {
    gps?.cancel();
    langganan.cancel();
    for (final c in [nama, harga, toko]) {
      c.dispose();
    }
    super.dispose();
  }

  void buka(int i) => setState(() => tab = i);
  @override
  Widget build(BuildContext context) {
    final utama = switch (peran) {
      'Pengemudi' => 'Bursa',
      'Mitra' => 'Dapur',
      _ => 'Beranda',
    };
    final ikon = switch (peran) {
      'Pengemudi' => Icons.two_wheeler,
      'Mitra' => Icons.storefront_rounded,
      _ => Icons.home_rounded,
    };
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: ValueKey('$tab$id'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                gambar('logo', 40),
                Expanded(child: tebal('Ngojek', 23)),
                ActionChip(
                  avatar: Icon(
                    Icons.circle,
                    size: 11,
                    color: klien.aktif ? Colors.green : Colors.orange,
                  ),
                  label: Text(peran),
                  side: BorderSide.none,
                  backgroundColor: pucat,
                  onPressed: () => buka(2),
                ),
              ],
            ),
            ruang(),
            if (!klien.aktif && !latihan) ...[
              Text(
                klien.kedaluwarsa
                    ? 'Sesi berakhir. Keluar dan masuk kembali.'
                    : 'Menghubungkan ke server…',
              ),
              ruang(),
            ],
            ...switch (tab) {
              0 =>
                peran == 'Pengemudi'
                    ? aktivitas()
                    : peran == 'Mitra'
                    ? mitra()
                    : beranda(),
              1 => aktivitas(),
              _ => akun(),
            },
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: buka,
        backgroundColor: Colors.white,
        indicatorColor: pucat,
        height: 68,
        destinations: [
          NavigationDestination(icon: Icon(ikon), label: utama),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_rounded),
            label: peran == 'Pengemudi' ? 'Riwayat' : 'Pesanan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Akun',
          ),
        ],
      ),
    );
  }

  List<Widget> beranda() => [
    kotak(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    tebal('Halo, $panggilan!', 16, const Color(0xffd1e3ff)),
                    ruang(6),
                    tebal('Mau ke mana\nhari ini?', 27, Colors.white),
                  ],
                ),
              ),
              const Maskot(),
            ],
          ),
          ruang(14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            child: ListTile(
              shape: const StadiumBorder(),
              leading: const Icon(Icons.search_rounded, color: biru),
              title: tebal('Cari tujuanmu', 16),
              trailing: const Icon(Icons.arrow_forward_rounded, color: biru),
              onTap: () async {
                final t = await pilih(context, 'Cari tujuan');
                if (t != null) {
                  pesanBaru(0, tujuan: t);
                }
              },
            ),
          ),
        ],
      ),
      warna: biru,
      jarak: 18,
    ),
    ruang(),
    kotak(
      Row(
        children: [
          for (int i = 0; i < 4; i++)
            Expanded(
              child: InkWell(
                onTap: () => i == 3 ? katalog() : pesanBaru(i),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: Duration(milliseconds: 350 + i * 110),
                      curve: Curves.easeOutBack,
                      builder: (_, v, w) => Transform.scale(scale: v, child: w),
                      child: gambar(['motor', 'mobil', 'xl', 'nasi'][i], 62),
                    ),
                    ruang(6),
                    tebal(jenis[i], 14),
                  ],
                ),
              ),
            ),
        ],
      ),
      jarak: 12,
    ),
    ruang(22),
    Row(
      children: [
        Expanded(child: tebal('Pilihan kuliner', 21)),
        TextButton(onPressed: katalog, child: const Text('Lihat semua')),
      ],
    ),
    SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: menu.where((m) => m['aktif']).length,
        separatorBuilder: (_, i) => ruang(12),
        itemBuilder: (_, i) {
          final m = menu.where((m) => m['aktif']).elementAt(i);
          return SizedBox(
            width: 156,
            child: InkWell(
              onTap: () => pesanBaru(3, m: m),
              child: kotak(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: gambar(m['foto'], 105)),
                    Text(
                      m['nama'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      m['toko'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: redup),
                    ),
                    tebal(rp(m['harga']), 16, biru),
                  ],
                ),
                jarak: 12,
              ),
            ),
          );
        },
      ),
    ),
    ruang(22),
    tebal('Tujuan populer di Bandung', 20),
    ruang(12),
    kotak(
      Column(
        children: [
          for (final t in tempat.skip(1).take(3))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: pucat,
                child: Icon(Icons.place_outlined, color: biru),
              ),
              title: Text(t.first.toString()),
              trailing: const Icon(Icons.north_east),
              onTap: () => pesanBaru(0, tujuan: t),
            ),
        ],
      ),
    ),
  ];
  void katalog() async {
    final m = await showModalBottomSheet<Data>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          tebal('Kuliner', 24),
          for (final m in menu)
            if (m['aktif'])
              ListTile(
                leading: gambar(m['foto'], 54),
                title: Text(m['nama']),
                subtitle: Text(m['toko']),
                trailing: tebal(rp(m['harga']), 15, biru),
                onTap: () => Navigator.pop(ctx, m),
              ),
        ],
      ),
    );
    if (m != null) {
      pesanBaru(3, m: m);
    }
  }

  void pesanBaru(int i, {Data? m, List? tujuan}) async {
    if (peran != 'Pelanggan') return;
    final a = await Navigator.push<Data>(
      context,
      MaterialPageRoute(builder: (_) => Pesan(i, m, tujuan)),
    );
    if (a != null && kirim(a)) {
      buka(1);
    }
  }

  List get terlihat => peran == 'Pengemudi'
      ? daftar
            .where((p) => tab == 0 ? p['status'] < 4 : p['status'] >= 4)
            .toList()
      : daftar;
  List<Widget> aktivitas() => [
    tebal(
      peran == 'Pengemudi'
          ? (tab == 0 ? 'Bursa perjalanan' : 'Riwayat perjalanan')
          : peran == 'Mitra'
          ? 'Pesanan dapur'
          : 'Pesanan',
      24,
    ),
    ruang(),

    if (peran == 'Pengemudi' && tab == 0) ...[
      Wrap(
        spacing: 8,
        children: [
          for (int i = 0; i < 3; i++)
            ChoiceChip(
              label: Text(jenis[i]),
              selected: kendaraan == i,
              showCheckmark: false,
              onSelected: !latihan || data['online']
                  ? null
                  : (_) => setState(() => kendaraan = i),
            ),
        ],
      ),
      Text(
        data['online']
            ? latihan
                  ? 'Nonaktifkan untuk mengganti kendaraan.'
                  : 'Kendaraan sesuai profil pendaftaran.'
            : 'Motor juga menerima pesanan kuliner.',
      ),
      ruang(8),
      kotak(
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: tebal(data['online'] ? 'Siap menerima' : 'Sedang luring'),
          subtitle: Text(
            latihan
                ? 'Posisi latihan • Gedung Sate'
                : 'Bagikan GPS saat aplikasi dibuka',
          ),
          value: data['online'],
          onChanged: aktif,
        ),
      ),
      ruang(),
    ],
    if (terlihat.isEmpty)
      kotak(
        Column(
          children: [
            gambar('singa', 124),
            tebal('Belum ada pesanan'),
            ruang(8),
            Text(
              peran == 'Pelanggan'
                  ? 'Pilih kendaraan atau makanan di Beranda.'
                  : 'Pesanan yang tersedia akan muncul di sini.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    for (final p in terlihat) ...[kartu(p), ruang()],
  ];
  void aktif(bool nilai) async {
    await gps?.cancel();
    if (!nilai) {
      kirim({'aksi': 'posisi', 'kendaraan': kendaraan, 'titik': null});
      return;
    }
    final t = latihan ? tempat[0] : await koordinat();
    if (t == null || !mounted) return;
    kirim({'aksi': 'posisi', 'kendaraan': kendaraan, 'titik': t});
    if (!latihan) {
      gps =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(distanceFilter: 25),
          ).listen(
            (p) => kirim({
              'aksi': 'posisi',
              'kendaraan': kendaraan,
              'titik': ['Pengemudi', p.latitude, p.longitude],
              'arah': p.heading.isFinite ? p.heading : 0,
            }),
            onError: (_) => info('GPS terputus'),
          );
    }
  }

  Widget kartu(Data p) {
    final int s = p['status'];
    final boleh =
        (peran == 'Pengemudi' && s >= 1 && s <= 3) ||
        (peran == 'Mitra' && s == 0);
    final chat = s >= 2 && s <= 3 && peran != 'Mitra';
    return kotak(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: tebal(p['isi'])),
              tebal(rp(p['total']), 16, biru),
            ],
          ),
          ruang(6),
          Text(
            '#${p["id"]}   •   ${p["bayar"]}   •   ${p["waktu"].substring(0, 10)}',
          ),
          ruang(12),
          tebal(tahap[s], 16, s == 5 ? Colors.red : biru),
          if (s == 1 && peran == 'Pelanggan')
            Text(
              '${data["dekat"]?[p["id"].toString()] ?? 0} pengemudi tersedia dalam 15 km',
            ),
          ruang(12),
          if (s < 4) ...[
            Peta(
              p['asal'],
              p['tujuan'],
              pengemudi: data['posisi'][p['driver']],
              sudut: data['arah']?[p['driver']] ?? 0.0,
              tinggi: 185,
            ),
            ruang(12),
          ],
          Text('${p["asal"][0]}  →  ${p["tujuan"][0]}'),
          if (p['catatan'] != '') Text('Catatan • ${p["catatan"]}'),
          if (peran != 'Pelanggan')
            Text('Pelanggan • ${p["pelanggan"] ?? p["user"]}'),
          if (p['driver'] != null)
            Text(
              'Pengemudi • ${p["pengemudi"] ?? p["driver"]}   ${p["plat"] ?? ""}',
            ),
          if (s == 0 && peran == 'Mitra' && p['disiapkan'] != true) ...[
            ruang(),
            tombol(
              'Terima dan siapkan',
              () => kirim({'aksi': 'siapkan', 'id': p['id']}),
            ),
          ],
          if (p['disiapkan'] == true && s == 0)
            tebal('Sedang disiapkan', 16, biru),
          if (s == 2 && p['tiba'] != true && peran == 'Pengemudi') ...[
            ruang(),
            tombol(
              'Saya sudah tiba',
              () => kirim({'aksi': 'tiba', 'id': p['id']}),
            ),
          ],
          if (s == 2 && p['tiba'] == true)
            tebal('Pengemudi sudah tiba', 16, biru),
          if (s == 4 && p['diterima'] != null) ...[
            ruang(),
            tebal('Dikonfirmasi pelanggan', 16, Colors.teal),
          ],
          if (s == 4 && peran == 'Pelanggan' && p['diterima'] == null) ...[
            ruang(),
            tombol(
              p['tipe'] == 3 ? 'Makanan sudah diterima' : 'Saya sudah sampai',
              () => kirim({'aksi': 'terima', 'id': p['id']}),
            ),
          ],
          if (chat) ...[
            ruang(),
            for (final c in p['chat'])
              Text('${c["dari"] == id ? "Saya" : "Rekan"} • ${c["teks"]}'),
            TextField(
              key: ValueKey(p['chat'].length),
              decoration: const InputDecoration(
                hintText: 'Ketik pesan, lalu kirim',
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (t) =>
                  kirim({'aksi': 'chat', 'id': p['id'], 'teks': t}),
            ),
          ],
          if (boleh &&
              (s != 0 || p['disiapkan'] == true) &&
              (s != 2 || p['tiba'] == true)) ...[
            ruang(),
            tombol(
              [
                'Makanan siap diambil',
                'Ambil pesanan',
                'Mulai perjalanan',
                'Sudah dibayar • Selesai',
              ][s],
              () => kirim({'aksi': 'lanjut', 'id': p['id'], 'status': s}),
            ),
          ],
          if (peran == 'Pelanggan' && s <= 2 || peran == 'Mitra' && s == 0)
            TextButton(
              onPressed: () => kirim({'aksi': 'batal', 'id': p['id']}),
              child: const Text('Batalkan pesanan'),
            ),
        ],
      ),
    );
  }

  List<Widget> mitra() => [
    tebal('Dapur $panggilan', 24),
    ruang(),
    ...[
      tombol('Lihat pesanan masuk', () => buka(1)),
      ruang(),
      kotak(
        Column(
          children: [
            tebal('Tambah menu'),
            ruang(8),
            gambar(foto, 105),
            TextButton.icon(
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text('Pilih foto dari galeri'),
              onPressed: () async {
                try {
                  final f = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 720,
                    maxHeight: 720,
                    imageQuality: 78,
                    requestFullMetadata: false,
                  );
                  if (f != null) {
                    final b = await f.readAsBytes();
                    if (b.length > 480000) {
                      info('Gunakan foto lebih kecil');
                      return;
                    }
                    setState(() => foto = base64Encode(b));
                  }
                } catch (_) {
                  info('Foto tidak bisa dibuka');
                }
              },
            ),
            for (final e in [
              (toko, 'Nama toko'),
              (nama, 'Nama menu'),
              (harga, 'Harga dalam rupiah'),
            ]) ...[
              TextField(
                controller: e.$1,
                keyboardType: e.$1 == harga
                    ? TextInputType.number
                    : TextInputType.text,
                decoration: InputDecoration(labelText: e.$2),
              ),
              ruang(10),
            ],
            ListTile(
              leading: const Icon(Icons.pin_drop),
              title: Text(lokasi[0]),
              subtitle: const Text('Lokasi dapur'),
              onTap: () async {
                final t = await pilih(context, 'Lokasi dapur');
                if (t != null) setState(() => lokasi = t);
              },
            ),
            tombol('Terbitkan menu', () {
              kirim({
                'aksi': 'menu',
                'nama': nama.text,
                'toko': toko.text,
                'harga': int.tryParse(harga.text) ?? 0,
                'foto': foto,
                'asal': lokasi,
              });
            }),
          ],
        ),
      ),
      ruang(),
      tebal('Ketersediaan'),
      for (final m in menu.where((m) => m['mitra'] == id))
        SwitchListTile(
          secondary: gambar(m['foto'], 50),
          title: Text(m['nama']),
          subtitle: Text(rp(m['harga'])),
          value: m['aktif'],
          onChanged: (_) => kirim({'aksi': 'stok', 'id': m['id']}),
        ),
    ],
  ];
  List<Widget> akun() => [
    tebal('Akun saya', 26),
    ruang(),
    kotak(
      Column(
        children: [
          gambar(
            peran == 'Mitra'
                ? 'sate'
                : peran == 'Pengemudi'
                ? ['motor', 'mobil', 'xl'][kendaraan]
                : 'singa',
            120,
          ),
          tebal(panggilan, 23),
          ruang(8),
          Text(peran),
          if (klien.akun['plat'] != null)
            Text('${jenis[kendaraan]} • ${klien.akun["plat"]}'),
          ruang(),
          Text(
            latihan
                ? 'Simulasi lokal • 3 koneksi'
                : Uri.parse(klien.alamat).host,
          ),
          ruang(),
          tombol(
            latihan ? 'Akhiri simulasi' : 'Keluar dari akun',
            widget.keluar,
          ),
          TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'Ngojek',
              applicationVersion: '0.2.0',
              applicationLegalese: '© Muhammad Arif Triyana',
            ),
            child: const Text('Lisensi perangkat lunak'),
          ),
        ],
      ),
    ),
  ];
}

class Maskot extends StatefulWidget {
  const Maskot({super.key});
  @override
  State<Maskot> createState() => _MaskotState();
}

class _MaskotState extends State<Maskot> with SingleTickerProviderStateMixin {
  late final gerak = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1550),
  )..repeat(reverse: true);
  @override
  void dispose() {
    gerak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: gerak,
    builder: (_, anak) {
      final v = MediaQuery.disableAnimationsOf(context)
          ? 0.5
          : Curves.easeInOut.transform(gerak.value);
      return Transform.translate(
        offset: Offset(0, 4 - 8 * v),
        child: Transform.rotate(angle: (v - .5) * .1, child: anak),
      );
    },
    child: ClipOval(child: gambar('singa', 112)),
  );
}

Future<List?> koordinat() async {
  try {
    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.deniedForever ||
        izin == LocationPermission.denied) {
      info('Izinkan lokasi atau pilih titik di peta');
      return null;
    }
    final p = await Geolocator.getCurrentPosition().timeout(
      const Duration(seconds: 12),
    );
    return [
      'GPS • ${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
      p.latitude,
      p.longitude,
    ];
  } catch (_) {
    info('GPS belum tersedia. Pilih titik di peta.');
    return null;
  }
}

LatLng lat(List t) => LatLng(t[1].toDouble(), t[2].toDouble());
Future<Data> ambil(String url) async {
  final c = HttpClient()
    ..userAgent = 'Ngojek/0.1 (github.com/hairift/Ngojek)'
    ..connectionTimeout = const Duration(seconds: 6);
  try {
    final r = await (await c.getUrl(Uri.parse(url)))
        .close()
        .timeout(const Duration(seconds: 8));
    return jsonDecode(
      await utf8.decoder.bind(r).join().timeout(const Duration(seconds: 8)),
    );
  } finally {
    c.close(force: true);
  }
}

Future<List?> pilih(BuildContext context, String judul) => Navigator.push<List>(
  context,
  MaterialPageRoute(builder: (_) => Cari(judul)),
);

class Cari extends StatefulWidget {
  final String judul;
  const Cari(this.judul, {super.key});
  @override
  State<Cari> createState() => _CariState();
}

class _CariState extends State<Cari> {
  List hasil = tempat;
  bool sibuk = false;
  Future<void> cari(String q) async {
    if (q.trim().isEmpty || sibuk) return;
    setState(() => sibuk = true);
    try {
      final d = await ambil(
        'https://photon.komoot.io/api/?limit=8&lat=-6.91&lon=107.61&q=${Uri.encodeQueryComponent(q)}',
      );
      hasil = [
        for (final f in d['features'])
          if (f['properties']['name'] != null)
            [
              '${f["properties"]["name"]} ${f["properties"]["city"] ?? ""}'
                  .trim(),
              f['geometry']['coordinates'][1],
              f['geometry']['coordinates'][0],
            ],
      ];
    } catch (_) {
      info('Pencarian belum tersedia. Ketuk peta untuk memilih.');
    }
    if (mounted) setState(() => sibuk = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.judul)),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Nama tempat, lalu tekan cari',
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: cari,
        ),
        if (sibuk) const LinearProgressIndicator(),
        ListTile(
          leading: const Icon(Icons.my_location, color: biru),
          title: tebal('Gunakan GPS', 16, biru),
          onTap: () async {
            final t = await koordinat();
            if (context.mounted && t != null) Navigator.pop(context, t);
          },
        ),
        Peta(
          hasil.isEmpty ? tempat[0] : hasil.first,
          null,
          pilih: (p) => Navigator.pop(context, [
            'Pin • ${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
            p.latitude,
            p.longitude,
          ]),
        ),
        ruang(8),
        const Text('Ketuk peta atau pilih tempat di bawah.'),
        ruang(),
        if (hasil.isEmpty)
          const Text('Tempat tidak ditemukan. Coba nama lain.'),
        for (final t in hasil)
          ListTile(
            leading: const Icon(Icons.place_outlined, color: biru),
            title: Text(t[0]),
            onTap: () => Navigator.pop(context, t),
          ),
      ],
    ),
  );
}

class Peta extends StatelessWidget {
  final List asal;
  final List? tujuan, pengemudi;
  final double sudut;
  final List<LatLng> jalur;
  final double tinggi;
  final ValueChanged<LatLng>? pilih;
  const Peta(
    this.asal,
    this.tujuan, {
    super.key,
    this.pengemudi,
    this.sudut = 0.0,
    this.tinggi = 230,
    this.pilih,
    this.jalur = const [],
  });
  @override
  Widget build(BuildContext context) {
    final titik = [
      lat(asal),
      if (tujuan != null) lat(tujuan!),
      if (pengemudi != null) lat(pengemudi!),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: tinggi,
        child: FlutterMap(
          key: ValueKey(titik.join()),
          options: MapOptions(
            initialCenter: titik.first,
            initialZoom: 14,
            maxZoom: 18,
            initialCameraFit: titik.length < 2
                ? null
                : CameraFit.coordinates(
                    coordinates: titik,
                    padding: const EdgeInsets.all(38),
                    maxZoom: 16,
                  ),
            onTap: (_, p) => pilih?.call(p),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'id.ngojek.ngojek',
            ),
            if (tujuan != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: jalur.isNotEmpty ? jalur : titik.take(2).toList(),
                    strokeWidth: 5,
                    color: jalur.isEmpty ? redup : biru,
                    borderStrokeWidth: 2,
                    borderColor: Colors.white,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                for (int i = 0; i < titik.length; i++)
                  Marker(
                    point: titik[i],
                    width: 38,
                    height: 38,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: [
                          biru,
                          Colors.deepOrange,
                          Colors.teal,
                        ][i],
                        child: i == 2
                            ? Transform.rotate(
                                angle: sudut * 0.01745329252,
                                child: const Icon(
                                  Icons.navigation,
                                  color: Colors.white,
                                  size: 21,
                                ),
                              )
                            : Icon(
                                [
                                  Icons.trip_origin,
                                  Icons.place,
                                  Icons.two_wheeler,
                                ][i],
                                color: Colors.white,
                                size: 21,
                              ),
                      ),
                    ),
                  ),
              ],
            ),
            const Align(
              alignment: Alignment.bottomRight,
              child: ColoredBox(
                color: Colors.white,
                child: Text(
                  ' © OpenStreetMap contributors ',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Pesan extends StatefulWidget {
  final int tipe;
  final Data? menu;
  final List? tujuan;
  const Pesan(this.tipe, this.menu, this.tujuan, {super.key});
  @override
  State<Pesan> createState() => _PesanState();
}

class _PesanState extends State<Pesan> {
  late int tipe = widget.tipe;
  late List asal = widget.menu?['asal'] ?? tempat[0];
  late List? tujuan = widget.tujuan;
  int jumlah = 1;
  String bayar = 'Tunai', catatan = '', arah = '';
  List<LatLng> jalur = [];
  int revisi = 0;
  @override
  void initState() {
    super.initState();
    rute();
  }

  void rute() async {
    final nomor = ++revisi;
    jalur = [];
    arah = '';
    if (tujuan == null) return;
    final a = asal, b = tujuan!;
    try {
      final d = await ambil(
        'https://router.project-osrm.org/route/v1/driving/${a[2]},${a[1]};${b[2]},${b[1]}?overview=full&geometries=geojson',
      );
      final r = d['routes'][0];
      if (mounted && nomor == revisi) {
        setState(() {
          jalur = [
            for (final p in r['geometry']['coordinates'])
              LatLng(p[1].toDouble(), p[0].toDouble()),
          ];
          arah =
              'Rute ${(r["distance"] / 1000).toStringAsFixed(1)} km • ±${(r["duration"] / 60).ceil()} menit';
        });
      }
    } catch (_) {
      if (mounted && nomor == revisi) {
        setState(() => arah = 'Rute tidak tersedia • garis lurus');
      }
    }
  }

  Widget baris(bool jemput) {
    final t = jemput ? asal : tujuan;
    final terkunci = jemput && tipe == 3;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        jemput ? Icons.my_location : Icons.location_on,
        color: jemput ? biru : Colors.deepOrange,
      ),
      title: tebal(t?[0] ?? 'Pilih tujuan', 16),
      subtitle: Text(
        terkunci
            ? 'Lokasi dapur'
            : jemput
            ? 'Titik jemput'
            : 'Antar ke',
      ),
      trailing: terkunci ? null : const Icon(Icons.chevron_right),
      onTap: terkunci
          ? null
          : () async {
              final p = await pilih(
                context,
                jemput ? 'Titik jemput' : 'Mau ke mana?',
              );
              if (p != null && mounted) {
                setState(() {
                  if (jemput) {
                    asal = p;
                  } else {
                    tujuan = p;
                  }
                  rute();
                });
              }
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final km = tujuan == null ? 0.0 : jarak(asal, tujuan!);
    final m = widget.menu;
    final int total = tarif(tipe, km) + jumlah * ((m?['harga'] ?? 0) as int);
    return Scaffold(
      appBar: AppBar(
        title: tebal(m == null ? 'Atur perjalanan' : 'Antar makanan', 21),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Peta(asal, tujuan, jalur: jalur),
          ruang(8),
          if (tujuan != null)
            Text(arah.isEmpty ? 'Mencari rute • garis lurus' : arah),
          ruang(10),
          kotak(
            Column(
              children: [baris(true), const Divider(height: 1), baris(false)],
            ),
            jarak: 12,
          ),
          ruang(),
          if (m == null) ...[
            tebal('Pilih kendaraan'),
            ruang(10),
            for (int i = 0; i < 3; i++) ...[
              Material(
                color: i == tipe ? pucat : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: i == tipe ? biru : Colors.white,
                    width: 1.6,
                  ),
                ),
                child: ListTile(
                  leading: gambar(['motor', 'mobil', 'xl'][i], 54),
                  title: tebal(jenis[i], 16),
                  subtitle: Text('${[1, 4, 6][i]} penumpang'),
                  trailing: tebal(
                    tujuan == null
                        ? 'Mulai ${rp(tarif(i, 0))}'
                        : rp(tarif(i, km)),
                    14,
                    biru,
                  ),
                  onTap: () => setState(() => tipe = i),
                ),
              ),
              ruang(8),
            ],
          ] else
            kotak(
              Column(
                children: [
                  gambar(m['foto'], 96),
                  tebal(m['nama']),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: jumlah > 1
                            ? () => setState(() => jumlah--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$jumlah × ${rp(m["harga"])}'),
                      IconButton(
                        onPressed: jumlah < 20
                            ? () => setState(() => jumlah++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ruang(),
          TextField(
            maxLength: 100,
            decoration: const InputDecoration(
              hintText: 'Catatan untuk pengemudi',
            ),
            onChanged: (t) => catatan = t,
          ),
          tebal('Pembayaran'),
          ruang(8),
          Wrap(
            spacing: 10,
            children: [
              for (final b in ['Tunai', 'QRIS'])
                ChoiceChip(
                  label: Text(b),
                  selected: bayar == b,
                  onSelected: (_) => setState(() => bayar = b),
                ),
            ],
          ),
          if (bayar == 'QRIS')
            const Text(
              'Pindai QRIS resmi pengemudi dengan aplikasi pembayaran Anda. Konfirmasi manual.',
            ),
          if (tujuan != null)
            Text(
              'Tarif contoh berdasarkan jarak lurus ${km.toStringAsFixed(2)} km • ${rp(tarif(tipe, km))}',
            ),
          ruang(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: tombol(
            tujuan == null ? 'Pilih tujuan dahulu' : 'Pesan • ${rp(total)}',
            tujuan == null
                ? null
                : () => Navigator.pop(context, {
                    'aksi': 'pesan',
                    'tipe': tipe,
                    'asal': asal,
                    'tujuan': tujuan,
                    'bayar': bayar,
                    'total': total,
                    'catatan': catatan,
                    'menu': m?['id'],
                    'jumlah': jumlah,
                  }),
          ),
        ),
      ),
    );
  }
}

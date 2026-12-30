part of 'main.dart';

class Pintu extends StatefulWidget {
  const Pintu({super.key});
  @override
  State<Pintu> createState() => _PintuState();
}

class _PintuState extends State<Pintu> {
  final simpan = const FlutterSecureStorage();
  final url = TextEditingController(
    text: const String.fromEnvironment('SERVER'),
  );
  final email = TextEditingController(),
      sandi = TextEditingController(),
      nama = TextEditingController(),
      kode = TextEditingController(),
      plat = TextEditingController();
  bool daftar = false, sibuk = false, lihat = false;
  String peran = 'Pelanggan', galat = '';
  int tipe = 0;
  Saluran? sesi;
  Simulasi? simulasi;
  @override
  void initState() {
    super.initState();
    pulihkan();
  }

  void pulihkan() async {
    try {
      final mentah = await simpan.read(key: 'sesi2');
      if (mentah == null ||
          !mounted ||
          sibuk ||
          simulasi != null ||
          sesi != null) {
        return;
      }
      final Data d = jsonDecode(mentah);
      url.text = d['alamat'];
      final c = Saluran(url.text, d['akun']);
      setState(() => sesi = c);
      c.sambung();
    } catch (_) {
      if (mounted) setState(() => galat = 'Masuk kembali untuk melanjutkan.');
    }
  }

  void masuk({bool demo = false}) async {
    if (sibuk) return;
    setState(() {
      sibuk = true;
      galat = '';
    });
    try {
      if (demo) {
        final s = await Simulasi.mulai();
        if (!mounted) {
          s.tutup();
          return;
        }
        simulasi = s;
      } else {
        final alamat = url.text.trim();
        final u = Uri.tryParse(alamat);
        wajib(
          u != null &&
              u.scheme == 'https' &&
              u.host.isNotEmpty &&
              u.userInfo.isEmpty &&
              (u.path == '' || u.path == '/') &&
              !u.hasQuery &&
              !u.hasFragment,
          'Masukkan alamat HTTPS pengelola, tanpa path.',
        );
        wajib(
          email.text.contains('@') && sandi.text.length >= 10,
          'Isi email dan kata sandi minimal 10 karakter.',
        );
        final d = await permintaan(alamat, {
          'aksi': daftar ? 'daftar' : 'masuk',
          'email': email.text,
          'sandi': sandi.text,
          if (daftar) ...{
            'nama': nama.text,
            'peran': peran,
            'kode': kode.text.trim(),
            'kendaraan': tipe,
            'plat': plat.text.trim().toUpperCase(),
          },
        });
        if (!mounted) return;
        try {
          await simpan.write(
            key: 'sesi2',
            value: jsonEncode({'alamat': alamat, 'akun': d}),
          );
        } catch (_) {
          info('Sesi hanya berlaku selama aplikasi terbuka');
        }
        if (!mounted) return;
        sesi = Saluran(alamat, d)..sambung();
      }
      sandi.clear();
      kode.clear();
      daftar = false;
    } catch (e) {
      galat = e is FormatException && e.source == null
          ? e.message
          : 'Gagal tersambung. Periksa server dan internet.';
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  void keluar() async {
    final c = sesi;
    simulasi?.tutup();
    simulasi = null;
    c?.tutup();
    setState(() {
      sesi = null;
      galat = '';
      sibuk = c != null;
    });
    if (c != null) {
      try {
        await simpan.delete(key: 'sesi2');
      } catch (_) {
        galat = 'Sesi lokal gagal dihapus.';
      }
      try {
        await permintaan(
          c.alamat,
          {},
          token: c.akun['token'],
        ).timeout(const Duration(seconds: 5));
      } catch (_) {
        galat = 'Keluar lokal. Sesi server berakhir otomatis dalam 12 jam.';
      }
      if (mounted) setState(() => sibuk = false);
    }
  }

  @override
  void dispose() {
    sesi?.tutup();
    simulasi?.tutup();
    for (final c in [url, email, sandi, nama, kode, plat]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget isian(TextEditingController c, String label, IconData ikon) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      enabled: !sibuk,
      controller: c,
      autocorrect: false,
      keyboardType: c == email
          ? TextInputType.emailAddress
          : c == url
          ? TextInputType.url
          : TextInputType.text,
      obscureText: c == sandi && !lihat || c == kode,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(ikon),
        suffixIcon: c == sandi
            ? IconButton(
                onPressed: () => setState(() => lihat = !lihat),
                icon: Icon(lihat ? Icons.visibility_off : Icons.visibility),
              )
            : null,
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    if (simulasi != null) return Panggung(simulasi!, keluar);
    if (sesi != null) return Rumah(sesi!, keluar);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 510),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(20),
              children: [
                Row(children: [gambar('logo', 44), tebal('Ngojek', 25)]),
                ruang(),
                if (!daftar) ...[
                  kotak(
                    Row(
                      children: [
                        Expanded(
                          child: tebal(
                            'Satu kota,\nbanyak tujuan.',
                            24,
                            Colors.white,
                          ),
                        ),
                        const Maskot(),
                      ],
                    ),
                    warna: biru,
                  ),
                  ruang(),
                ],
                kotak(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      tebal(daftar ? 'Buat akun' : 'Masuk ke akun', 22),
                      ruang(6),
                      Text(
                        daftar
                            ? 'Pilih peran untuk akun baru.'
                            : 'Beranda disesuaikan dengan peran akunmu.',
                      ),
                      ruang(),
                      if (daftar) ...[
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final p in ['Pelanggan', 'Pengemudi', 'Mitra'])
                              ChoiceChip(
                                showCheckmark: false,
                                label: Text(p),
                                selected: p == peran,
                                onSelected: sibuk
                                    ? null
                                    : (_) => setState(() => peran = p),
                              ),
                          ],
                        ),
                        ruang(),
                        isian(nama, 'Nama lengkap', Icons.person_outline),
                      ],
                      isian(email, 'Email', Icons.mail_outline),
                      isian(
                        sandi,
                        'Kata sandi • min. 10 karakter',
                        Icons.lock_outline,
                      ),
                      if (daftar && peran != 'Pelanggan')
                        isian(kode, 'Kode undangan pengelola', Icons.key),
                      if (daftar && peran == 'Pengemudi') ...[
                        Wrap(
                          spacing: 6,
                          children: [
                            for (int i = 0; i < 3; i++)
                              ChoiceChip(
                                label: Text(jenis[i]),
                                selected: i == tipe,
                                onSelected: (_) => setState(() => tipe = i),
                              ),
                          ],
                        ),
                        ruang(),
                        isian(plat, 'Pelat kendaraan', Icons.directions_car),
                      ],
                      isian(url, 'Server • https://…', Icons.dns_outlined),
                      if (galat != '')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            galat,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      if (sibuk)
                        const LinearProgressIndicator()
                      else
                        tombol(
                          daftar ? 'Daftar dan masuk' : 'Masuk',
                          () => masuk(),
                        ),
                      Center(
                        child: TextButton(
                          onPressed: sibuk
                              ? null
                              : () => setState(() {
                                  daftar = !daftar;
                                  galat = '';
                                }),
                          child: Text(
                            daftar
                                ? 'Sudah punya akun? Masuk'
                                : 'Buat akun baru',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ruang(),
                OutlinedButton.icon(
                  onPressed: sibuk ? null : () => masuk(demo: true),
                  icon: const Icon(Icons.play_circle_outline),
                  label: const Text('Simulasi 3 akun di satu HP'),
                ),
                const Text(
                  'Tanpa server eksternal • Data simulasi terpisah',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: redup, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Panggung extends StatefulWidget {
  final Simulasi contoh;
  final VoidCallback keluar;
  const Panggung(this.contoh, this.keluar, {super.key});
  @override
  State<Panggung> createState() => _PanggungState();
}

class _PanggungState extends State<Panggung> {
  int i = 0;
  late final StreamSubscription<Data> pantau;
  List<Saluran> get klien => widget.contoh.klien;
  @override
  void initState() {
    super.initState();
    pantau = klien.first.perubahan.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    pantau.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = (klien.first.data['pesanan'] as List).firstOrNull;
    final int? s = p?['status'];
    final petunjuk = s == null
        ? 'Pesan Motor atau Kuliner di Beranda.'
        : [
            p['disiapkan'] == true
                ? 'Dapur → Makanan siap diambil'
                : 'Mitra → Terima dan siapkan',
            'Pengemudi → Aktifkan kendaraan → Ambil pesanan',
            p['tiba'] == true
                ? 'Pengemudi → Mulai perjalanan'
                : 'Pengemudi → Saya sudah tiba',
            'Pengemudi → Konfirmasi pembayaran',
            p['diterima'] == null
                ? 'Pelanggan → Pesanan → Konfirmasi penerimaan'
                : 'Penerimaan dikonfirmasi pelanggan',
            'Dibatalkan • Pilih tujuan lain',
          ][s];
    return Material(
      color: tinta,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'SIMULASI   /   ${p == null ? "3 akun" : "#${p["id"]} · ${tahap[s!]}"}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.keluar,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            Row(
              children: [
                for (int j = 0; j < 3; j++)
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: i == j ? biru : null,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => setState(() => i = j),
                      child: Text(klien[j].peran),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                petunjuk,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            Expanded(
              child: Rumah(
                klien[i],
                widget.keluar,
                key: ValueKey(i),
                latihan: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'helper.dart';

const _kategori = ['ATK', 'Minuman', 'Makanan Ringan'];

int _angka(Object? v) => (v as num?)?.toInt() ?? 0;

/// Stok ATK dan konsumsi ruang Kepala Dinas.
class HalamanStokOpname extends StatefulWidget {
  final String pengguna;
  final bool bolehKelola;
  const HalamanStokOpname(
      {super.key, required this.pengguna, this.bolehKelola = false});

  @override
  State<HalamanStokOpname> createState() => _HalamanStokOpnameState();
}

class _HalamanStokOpnameState extends State<HalamanStokOpname> {
  final _stream = db.collection('stok_barang').snapshots();
  String filter = 'Semua';

  bool _menipis(Map<String, dynamic> d) =>
      _angka(d['stok']) <= _angka(d['stok_minimum']);

  bool _hampirKedaluwarsa(Map<String, dynamic> d) {
    final t = DateTime.tryParse('${d['kedaluwarsa'] ?? ''}');
    return t != null &&
        _angka(d['stok']) > 0 &&
        t.difference(DateTime.now()).inDays <= 30;
  }

  Future<void> _salin(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    String sel(Object? v) {
      var s = '${v ?? ''}';
      // Cegah isi sel dibaca sebagai rumus oleh Excel.
      if (s.startsWith(RegExp(r'[=+\-@]'))) s = "'$s";
      return '"${s.replaceAll('"', '""')}"';
    }

    const kolom = [
      'nama', 'kategori', 'satuan', 'stok', 'stok_minimum',
      'kedaluwarsa', 'opname_terakhir', 'selisih_terakhir'
    ];
    final baris = [
      kolom.join(','),
      for (final d in docs) kolom.map((k) => sel(d.data()[k])).join(','),
    ];
    await Clipboard.setData(ClipboardData(text: baris.join('\n')));
    if (mounted) pesan(context, 'Rekap disalin.');
  }


  void _lihatRiwayat(String id, String nama) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Riwayat Opname: $nama'),
          content: SizedBox(
            width: 450,
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: db
                  .collection('stok_mutasi')
                  .where('barang_id', isEqualTo: id)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Text('Gagal memuat: ${snap.error}');
                }

                if (!snap.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final riwayat = snap.data!.docs
                    .where(
                      (d) => d.data()['jenis'] == 'Opname',
                    )
                    .toList()
                  ..sort((a, b) {
                    final wa = a.data()['waktu'];
                    final wb = b.data()['waktu'];

                    final ta = wa is Timestamp
                        ? wa.toDate()
                        : DateTime(2000);
                    final tb = wb is Timestamp
                        ? wb.toDate()
                        : DateTime(2000);

                    return tb.compareTo(ta);
                  });

                if (riwayat.isEmpty) {
                  return const Text(
                    'Belum ada riwayat opname.',
                  );
                }

                return ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 400,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: riwayat.length,
                    separatorBuilder: (_, _) =>
                        const Divider(),
                    itemBuilder: (context, index) {
                      final d = riwayat[index].data();

                      final waktu = d['waktu'];
                      final tanggal = waktu is Timestamp
                          ? waktu.toDate().toLocal()
                          : null;

                      final selisih = _angka(d['selisih']);

                      return Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            tanggal == null
                                ? 'Tanggal belum tersedia'
                                : '${tanggal.day.toString().padLeft(2, '0')}/'
                                  '${tanggal.month.toString().padLeft(2, '0')}/'
                                  '${tanggal.year}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Stok sebelum: ${_angka(d['stok_sebelum'])}',
                          ),
                          Text(
                            'Stok setelah: ${_angka(d['stok_sesudah'])}',
                          ),
                          Text(
                            'Selisih: ${selisih > 0 ? '+' : ''}$selisih',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: selisih < 0
                                  ? Colors.red
                                  : selisih > 0
                                      ? Colors.green
                                      : null,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Catatan:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${d['catatan'] ?? ''}'.trim().isEmpty
                                ? 'Tidak ada catatan.'
                                : '${d['catatan']}',
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Petugas: ${d['petugas'] ?? '-'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stok Opname')),
      floatingActionButton: widget.bolehKelola
          ? FloatingActionButton.extended(
              onPressed: () => showDialog(
                  context: context, builder: (_) => const _FormBarang()),
              icon: const Icon(Icons.add),
              label: const Text('Tambah barang'),
            )
          : null,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Gagal memuat: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final semua = snap.data!.docs.toList()
            ..sort((a, b) => '${a.data()['nama']}'
                .toLowerCase()
                .compareTo('${b.data()['nama']}'.toLowerCase()));
          final tampil = semua
              .where((d) => filter == 'Semua' || d.data()['kategori'] == filter)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
            children: [
              Wrap(spacing: 8, runSpacing: 4, children: [
                for (final k in ['Semua', ..._kategori])
                  ChoiceChip(
                    label: Text(k),
                    selected: filter == k,
                    onSelected: (_) => setState(() => filter = k),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(
                  '${semua.where((d) => _menipis(d.data())).length} barang menipis, '
                  '${semua.where((d) => _hampirKedaluwarsa(d.data())).length} hampir atau sudah kedaluwarsa'),
              TextButton.icon(
                onPressed: () => _salin(tampil),
                icon: const Icon(Icons.copy),
                label: const Text('Salin rekap (CSV)'),
              ),
              if (tampil.isEmpty) const Text('Belum ada barang.'),
              for (final d in tampil)
                Card(
                  child: ListTile(
                    title: Text('${d.data()['nama']}'),
                    
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text([
                            '${d.data()['kategori']}',
                            if (_menipis(d.data())) 'Stok menipis',
                            if (_hampirKedaluwarsa(d.data()))
                              'Kedaluwarsa ${d.data()['kedaluwarsa']}',
                            'Opname: ${d.data()['opname_terakhir'] ?? 'belum pernah'}',
                          ].join('\n')),
                          if (widget.bolehKelola)
                            TextButton.icon(
                              onPressed: () => _lihatRiwayat(
                                d.id,
                                '${d.data()['nama']}',
                              ),
                              icon: const Icon(
                                Icons.history,
                                size: 18,
                              ),
                              label: const Text('Riwayat Opname'),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                        ],
                      ),

                    trailing: Text(
                      '${_angka(d.data()['stok'])} ${d.data()['satuan']}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _menipis(d.data()) ? Colors.red : null,
                      ),
                    ),
                    onTap: () => showDialog(
                      context: context,
                      builder: (_) => _FormCatat(
                          id: d.id,
                          nama: '${d.data()['nama']}',
                          pengguna: widget.pengguna),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FormBarang extends StatefulWidget {
  const _FormBarang();

  @override
  State<_FormBarang> createState() => _FormBarangState();
}

class _FormBarangState extends State<_FormBarang> {
  final nama = TextEditingController();
  final satuan = TextEditingController();
  final minimum = TextEditingController();
  String kategori = _kategori.first;
  String? galat;

  @override
  void dispose() {
    nama.dispose();
    satuan.dispose();
    minimum.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    final min = int.tryParse(minimum.text.trim());
    if (nama.text.trim().isEmpty ||
        satuan.text.trim().isEmpty ||
        min == null ||
        min < 0) {
      setState(() => galat = 'Lengkapi nama, satuan, dan batas minimum.');
      return;
    }
    // Tidak menunggu server agar dialog tidak bisa disimpan dua kali.
    final messenger = ScaffoldMessenger.of(context);
    db.collection('stok_barang').add({
      'nama': nama.text.trim(),
      'kategori': kategori,
      'satuan': satuan.text.trim(),
      'stok': 0,
      'stok_minimum': min,
    }).then((_) {}, onError: (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah barang'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: nama,
              decoration: const InputDecoration(labelText: 'Nama barang')),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: kategori,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: [
              for (final k in _kategori)
                DropdownMenuItem(value: k, child: Text(k)),
            ],
            onChanged: (v) => kategori = v!,
          ),
          const SizedBox(height: 10),
          TextField(
              controller: satuan,
              decoration: const InputDecoration(
                  labelText: 'Satuan (pcs, botol, dus)')),
          const SizedBox(height: 10),
          TextField(
              controller: minimum,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: 'Batas stok minimum', errorText: galat)),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: simpan, child: const Text('Simpan')),
      ],
    );
  }
}

class _FormCatat extends StatefulWidget {
  final String id, nama, pengguna;
  const _FormCatat(
      {required this.id, required this.nama, required this.pengguna});

  @override
  State<_FormCatat> createState() => _FormCatatState();
}

class _FormCatatState extends State<_FormCatat> {
  final jumlah = TextEditingController();
  final catatan = TextEditingController();
  String jenis = 'Opname';
  DateTime? kedaluwarsa;
  String? galat;
  bool loading = false;

  @override
  void dispose() {
    jumlah.dispose();
    catatan.dispose();
    super.dispose();
  }

  Future<void> simpan() async {
    final n = int.tryParse(jumlah.text.trim());
    if (n == null || n < 0 || (jenis != 'Opname' && n == 0)) {
      setState(() => galat = 'Isi angka yang benar.');
      return;
    }
    setState(() {
      loading = true;
      galat = null;
    });
    try {
      final ref = db.collection('stok_barang').doc(widget.id);
      await db.runTransaction((trx) async {
        final lama = _angka((await trx.get(ref)).data()?['stok']);
        final baru = switch (jenis) {
          'Masuk' => lama + n,
          'Keluar' => lama - n,
          _ => n,
        };
        if (baru < 0) throw 'Stok hanya $lama.';
        final selisih = baru - lama;
        if (jenis == 'Opname' && selisih != 0 && catatan.text.trim().isEmpty) {
          throw 'Ada selisih $selisih dari catatan sistem ($lama). Isi alasannya.';
        }
        trx.update(ref, {
          'stok': baru,
          if (jenis == 'Opname') 'opname_terakhir': tanggalSekarang(),
          if (jenis == 'Opname') 'selisih_terakhir': selisih,
          if (kedaluwarsa != null)
            'kedaluwarsa': kedaluwarsa!.toIso8601String().substring(0, 10),
        });
        trx.set(db.collection('stok_mutasi').doc(), {
          'barang_id': widget.id,
          'nama': widget.nama,
          'jenis': jenis,
          'stok_sebelum': lama,
          'stok_sesudah': baru,
          'selisih': selisih,
          'catatan': catatan.text.trim(),
          'petugas': widget.pengguna,
          'waktu': FieldValue.serverTimestamp(),
        });
        trx.set(db.collection('audit_trail').doc(), {
          'aksi': 'STOK ${jenis.toUpperCase()}',
          'pengguna': widget.pengguna,
          'kode_aset': '-',
          'keterangan': '${widget.nama}: $lama menjadi $baru.',
          'waktu': FieldValue.serverTimestamp(),
        });
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        galat = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.nama),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SegmentedButton<String>(
            segments: [
              for (final j in ['Opname', 'Masuk', 'Keluar'])
                ButtonSegment(value: j, label: Text(j)),
            ],
            showSelectedIcon: false,
            selected: {jenis},
            onSelectionChanged: (s) => setState(() => jenis = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: jumlah,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
                labelText: jenis == 'Opname'
                    ? 'Jumlah fisik yang dihitung'
                    : 'Jumlah ${jenis.toLowerCase()}'),
          ),
          const SizedBox(height: 10),
          TextField(
              controller: catatan,
              decoration: const InputDecoration(labelText: 'Catatan')),
          if (jenis != 'Keluar')
            TextButton.icon(
              icon: const Icon(Icons.event),
              label: Text(kedaluwarsa == null
                  ? 'Kedaluwarsa terdekat (opsional)'
                  : kedaluwarsa!.toIso8601String().substring(0, 10)),
              onPressed: () async {
                final t = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2040),
                );
                if (t != null && mounted) setState(() => kedaluwarsa = t);
              },
            ),
          if (galat != null)
            Text(galat!, style: const TextStyle(color: Colors.red)),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: loading ? null : () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(
            onPressed: loading ? null : simpan,
            child: Text(loading ? 'Menyimpan...' : 'Simpan')),
      ],
    );
  }
}

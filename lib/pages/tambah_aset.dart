import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanTambahAset extends StatefulWidget {
  final String pengguna;

  const HalamanTambahAset({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanTambahAset> createState() =>
      _HalamanTambahAsetState();
}

class _HalamanTambahAsetState
    extends State<HalamanTambahAset> {
  final namaCtrl = TextEditingController();
  final kategoriCtrl = TextEditingController();
  final lokasiCtrl = TextEditingController();
  final merkCtrl = TextEditingController();
  final tipeCtrl = TextEditingController();
  final tahunCtrl = TextEditingController();
  final keteranganCtrl = TextEditingController();
  final jumlahCtrl = TextEditingController(text: '1');

  String kondisi = 'Baik';
  String kodeAset = '';
  bool loading = false;

  @override
  void initState() {
    super.initState();
    generateKodeAset();
  }

  bool _adaSesiTerbuka(List docs) {
    for (final doc in docs) {
      final raw = doc.data();
      if (raw is Map) {
        final status =
            (raw['status'] ?? '').toString().toLowerCase().trim();
        if (status == 'terbuka' || status == 'berlangsung') {
          return true;
        }
      }
    }
    return false;
  }

  Future<bool> _cekSesiAktifSekali() async {
    final snap = await db.collection('inventarisasi').get();
    return _adaSesiTerbuka(snap.docs);
  }

  Future<void> generateKodeAset() async {
    try {
      final snapshot =
          await db.collection('barang').get();

      int terbesar = 0;

      for (final doc in snapshot.docs) {
        final kode =
            doc.data()['kode_aset']?.toString() ?? '';

        final match =
            RegExp(r'AST-(\d+)').firstMatch(kode);

        if (match != null) {
          final nomor = int.tryParse(
                match.group(1) ?? '',
              ) ??
              0;

          if (nomor > terbesar) {
            terbesar = nomor;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        kodeAset =
            'AST-${(terbesar + 1).toString().padLeft(3, '0')}';
      });
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal membuat kode aset: $e',
        );
      }
    }
  }

  Future<void> simpanAset() async {
    final sesiAktif = await _cekSesiAktifSekali();
    if (!sesiAktif) {
      if (!mounted) return;
      pesan(
        context,
        'Sesi inventarisasi belum dibuka. Penambahan aset dikunci.',
      );
      return;
    }

    if (namaCtrl.text.trim().isEmpty ||
        kategoriCtrl.text.trim().isEmpty ||
        lokasiCtrl.text.trim().isEmpty) {
      pesan(
        context,
        'Nama, kategori, dan lokasi wajib diisi.',
      );
      return;
    }

    if (kodeAset.isEmpty) {
      pesan(context, 'Kode aset belum tersedia.');
      return;
    }

    final jumlah = int.tryParse(jumlahCtrl.text.trim()) ?? 0;
    if (jumlah < 1 || jumlah > 100) {
      pesan(context, 'Jumlah harus antara 1 dan 100.');
      return;
    }

    setState(() => loading = true);

    try {
      // Ambil nomor terbaru sebelum menyimpan.
      await generateKodeAset();
      final awal = int.parse(kodeAset.split('-').last);
      final daftarKode = [
        for (var i = 0; i < jumlah; i++)
          'AST-${(awal + i).toString().padLeft(3, '0')}',
      ];

      // Semua aset tersimpan sekaligus, dan kode lama tidak tertimpa.
      await db.runTransaction((trx) async {
        for (final kode in daftarKode) {
          final ada = await trx.get(db.collection('barang').doc(kode));
          if (ada.exists) throw 'Kode $kode sudah dipakai. Coba lagi.';
        }
        for (final kode in daftarKode) {
          trx.set(db.collection('barang').doc(kode), {
            'kode_aset': kode,
            'nama_barang': namaCtrl.text.trim(),
            'kategori': kategoriCtrl.text.trim(),
            'lokasi': lokasiCtrl.text.trim(),
            'merk': merkCtrl.text.trim(),
            'tipe': tipeCtrl.text.trim(),
            'tahun_perolehan': tahunCtrl.text.trim(),
            'kondisi': kondisi,
            'status_aset': 'aktif',
            'keterangan': keteranganCtrl.text.trim(),
            'created_by': widget.pengguna,
            'created_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          });
        }
      });

      final rentang = jumlah == 1
          ? daftarKode.first
          : '${daftarKode.first} s.d. ${daftarKode.last}';

      await catatAudit(
        aksi: 'MENAMBAH ASET',
        kodeAset: rentang,
        namaAset: namaCtrl.text.trim(),
        pengguna: widget.pengguna,
        keterangan: '$jumlah aset baru ditambahkan.',
      );

      if (!mounted) return;

      pesan(
        context,
        '$jumlah aset ($rentang) berhasil disimpan.',
      );

      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        pesan(context, 'Gagal menyimpan aset: $e');
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    namaCtrl.dispose();
    kategoriCtrl.dispose();
    lokasiCtrl.dispose();
    merkCtrl.dispose();
    tipeCtrl.dispose();
    tahunCtrl.dispose();
    keteranganCtrl.dispose();
    jumlahCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Aset'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('inventarisasi').snapshots(),
        builder: (context, snapshot) {
          final sesiTerbuka =
              _adaSesiTerbuka(snapshot.data?.docs ?? []);
          final bisaInput = sesiTerbuka && !loading;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: sesiTerbuka
                      ? Colors.green.withOpacity(0.1)
                      : Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  sesiTerbuka
                      ? 'Sesi inventarisasi sedang dibuka. Anda dapat menambahkan aset baru.'
                      : 'Sesi inventarisasi belum dibuka. Siapapun tidak dapat menambah aset.',
                ),
              ),

              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kode Aset Otomatis',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      kodeAset.isEmpty
                          ? 'Membuat kode...'
                          : kodeAset,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Kode ini menjadi identitas aset di dalam sistem.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: namaCtrl,
                enabled: bisaInput,
                decoration: const InputDecoration(
                  labelText: 'Nama Aset',
                  prefixIcon: Icon(Icons.inventory_2),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: jumlahCtrl,
                enabled: bisaInput,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: kategoriCtrl,
                enabled: bisaInput,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: lokasiCtrl,
                enabled: bisaInput,
                decoration: const InputDecoration(
                  labelText: 'Lokasi',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: merkCtrl,
                enabled: bisaInput,
                decoration: const InputDecoration(
                  labelText: 'Merek',
                  prefixIcon: Icon(Icons.branding_watermark),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: tipeCtrl,
                enabled: bisaInput,
                decoration: const InputDecoration(
                  labelText: 'Tipe / Model',
                  prefixIcon: Icon(Icons.devices),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: tahunCtrl,
                enabled: bisaInput,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tahun Perolehan',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: kondisi,
                decoration: const InputDecoration(
                  labelText: 'Kondisi',
                  prefixIcon: Icon(Icons.health_and_safety),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Baik',
                    child: Text('Baik'),
                  ),
                  DropdownMenuItem(
                    value: 'Rusak Ringan',
                    child: Text('Rusak Ringan'),
                  ),
                  DropdownMenuItem(
                    value: 'Rusak Berat',
                    child: Text('Rusak Berat'),
                  ),
                ],
                onChanged: !bisaInput
                    ? null
                    : (value) {
                        setState(() {
                          kondisi = value ?? 'Baik';
                        });
                      },
              ),

              const SizedBox(height: 15),

              TextField(
                controller: keteranganCtrl,
                enabled: bisaInput,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),

              const SizedBox(height: 25),

              tombolUtama(
                teks: loading
                    ? 'Menyimpan...'
                    : sesiTerbuka
                        ? 'Simpan Aset'
                        : 'Sesi Belum Dibuka',
                ikon: sesiTerbuka ? Icons.save : Icons.lock,
                aksi: !bisaInput ? null : simpanAset,
              ),
            ],
          );
        },
      ),
    );
  }
}
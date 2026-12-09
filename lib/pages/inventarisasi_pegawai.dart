import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'helper.dart';

class HalamanInventarisasiPegawai extends StatefulWidget {
  final String pengguna;

  const HalamanInventarisasiPegawai({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanInventarisasiPegawai> createState() =>
      _HalamanInventarisasiPegawaiState();
}

class _HalamanInventarisasiPegawaiState
    extends State<HalamanInventarisasiPegawai> {
  final kodeCtrl = TextEditingController();
  final lokasiAktualCtrl = TextEditingController();
  final catatanCtrl = TextEditingController();

  String kondisiAktual = 'Baik';
  String hasil = 'Sesuai';
  bool loading = false;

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

  Future<void> simpanTemuan() async {
    final sesiAktif = await _cekSesiAktifSekali();
    if (!sesiAktif) {
      if (!mounted) return;
      pesan(
        context,
        'Sesi inventarisasi 3 bulanan belum dibuka admin. Tidak bisa menyimpan/mengedit.',
      );
      return;
    }

    final kode = kodeCtrl.text.trim();
    if (kode.isEmpty || lokasiAktualCtrl.text.trim().isEmpty) {
      pesan(
        context,
        'Kode aset dan lokasi aktual wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      final aset = await db.collection('barang').doc(kode).get();
      if (!aset.exists) {
        if (!mounted) return;
        pesan(
          context,
          'Kode aset tidak ditemukan.',
        );
        return;
      }

      final data = aset.data() as Map<String, dynamic>;
      final namaAset = data['nama_barang']?.toString() ?? '-';

      await db.collection('temuan_inventarisasi').add({
        'kode_aset': kode,
        'nama_aset': namaAset,
        'lokasi_sistem': data['lokasi']?.toString() ?? '-',
        'lokasi_aktual': lokasiAktualCtrl.text.trim(),
        'kondisi_sistem': data['kondisi']?.toString() ?? '-',
        'kondisi_aktual': kondisiAktual,
        'hasil': hasil,
        'catatan': catatanCtrl.text.trim(),
        'petugas': widget.pengguna,
        'tanggal': tanggalSekarang(),
        'status_persetujuan': 'menunggu',
        'created_at': FieldValue.serverTimestamp(),
      });

      await db.collection('audit_trail').add({
        'aksi': 'CEK FISIK ASET',
        'pengguna': widget.pengguna,
        'kode_aset': kode,
        'keterangan': '$namaAset — Hasil pemeriksaan: $hasil.',
        'waktu': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      pesan(
        context,
        'Hasil pemeriksaan dikirim ke Persetujuan Inventarisasi.',
      );
      kodeCtrl.clear();
      lokasiAktualCtrl.clear();
      catatanCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      pesan(
        context,
        'Gagal menyimpan hasil: $e',
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    kodeCtrl.dispose();
    lokasiAktualCtrl.dispose();
    catatanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Fisik Aset'),
      ),
      body: StreamBuilder(
        stream: db.collection('inventarisasi').snapshots(),
        builder: (context, snapshot) {
          final docs = snapshot.data?.docs ?? [];
          final sesiTerbuka = _adaSesiTerbuka(docs);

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
                      ? 'Sesi inventarisasi 3 bulanan sedang DIBUKA admin. Silakan input hasil cek fisik.'
                      : 'Sesi inventarisasi 3 bulanan BELUM DIBUKA admin. Form/tombol simpan dikunci.',
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  'Masukkan kode aset secara manual. '
                  'Tidak menggunakan scanner barcode.',
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: kodeCtrl,
                enabled: sesiTerbuka && !loading,
                decoration: const InputDecoration(
                  labelText: 'Kode Aset',
                  hintText: 'Contoh AST-001',
                  prefixIcon: Icon(Icons.inventory),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: lokasiAktualCtrl,
                enabled: sesiTerbuka && !loading,
                decoration: const InputDecoration(
                  labelText: 'Lokasi Aktual',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: kondisiAktual,
                decoration: const InputDecoration(
                  labelText: 'Kondisi Fisik',
                  prefixIcon: Icon(Icons.health_and_safety),
                ),
                items: const [
                  DropdownMenuItem(value: 'Baik', child: Text('Baik')),
                  DropdownMenuItem(value: 'Cukup', child: Text('Cukup')),
                  DropdownMenuItem(
                    value: 'Rusak Ringan',
                    child: Text('Rusak Ringan'),
                  ),
                  DropdownMenuItem(
                    value: 'Rusak Berat',
                    child: Text('Rusak Berat'),
                  ),
                ],
                onChanged: (!sesiTerbuka || loading)
                    ? null
                    : (value) {
                        setState(() {
                          kondisiAktual = value ?? 'Baik';
                        });
                      },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: hasil,
                decoration: const InputDecoration(
                  labelText: 'Hasil Pemeriksaan',
                  prefixIcon: Icon(Icons.fact_check),
                ),
                items: const [
                  DropdownMenuItem(value: 'Sesuai', child: Text('Sesuai')),
                  DropdownMenuItem(value: 'Selisih', child: Text('Selisih')),
                  DropdownMenuItem(
                    value: 'Tidak Ditemukan',
                    child: Text('Tidak Ditemukan'),
                  ),
                ],
                onChanged: (!sesiTerbuka || loading)
                    ? null
                    : (value) {
                        setState(() {
                          hasil = value ?? 'Sesuai';
                        });
                      },
              ),
              const SizedBox(height: 15),
              TextField(
                controller: catatanCtrl,
                enabled: sesiTerbuka && !loading,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan Temuan',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 25),
              tombolUtama(
                teks: loading
                    ? 'Menyimpan...'
                    : sesiTerbuka
                        ? 'Simpan Hasil Pemeriksaan'
                        : 'Sesi Belum Dibuka Admin',
                ikon: sesiTerbuka ? Icons.save : Icons.lock,
                aksi: (!sesiTerbuka || loading) ? null : simpanTemuan,
              ),
            ],
          );
        },
      ),
    );
  }
}
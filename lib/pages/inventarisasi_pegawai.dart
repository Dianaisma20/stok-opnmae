import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanInventarisasiPegawai
    extends StatefulWidget {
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
  final lokasiAktualCtrl =
      TextEditingController();
  final catatanCtrl =
      TextEditingController();

  String kondisiAktual = 'Baik';
  String hasil = 'Sesuai';
  bool loading = false;

  Future<void> simpanTemuan() async {
    final kode = kodeCtrl.text.trim();

    if (kode.isEmpty ||
        lokasiAktualCtrl.text.trim().isEmpty) {
      pesan(
        context,
        'Kode aset dan lokasi aktual wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      final aset =
          await db.collection('barang').doc(kode).get();

      if (!aset.exists) {
        pesan(
          context,
          'Kode aset tidak ditemukan.',
        );
        return;
      }

      final data = aset.data()!;

      await db.collection('temuan_inventarisasi').add({
        'kode_aset': kode,
        'nama_aset':
            data['nama_barang']?.toString() ?? '-',
        'lokasi_sistem':
            data['lokasi']?.toString() ?? '-',
        'lokasi_aktual':
            lokasiAktualCtrl.text.trim(),
        'kondisi_sistem':
            data['kondisi']?.toString() ?? '-',
        'kondisi_aktual': kondisiAktual,
        'hasil': hasil,
        'catatan': catatanCtrl.text.trim(),
        'petugas': widget.pengguna,
        'tanggal': tanggalSekarang(),
        'created_at':
            FieldValue.serverTimestamp(),
      });

      await catatAudit(
        aksi: 'CEK FISIK ASET',
        kodeAset: kode,
        namaAset:
            data['nama_barang']?.toString() ?? '-',
        pengguna: widget.pengguna,
        keterangan:
            'Hasil pemeriksaan: $hasil.',
      );

      if (!mounted) return;

      pesan(
        context,
        'Hasil pemeriksaan berhasil disimpan.',
      );

      kodeCtrl.clear();
      lokasiAktualCtrl.clear();
      catatanCtrl.clear();
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal menyimpan hasil: $e',
        );
      }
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
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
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
            decoration: const InputDecoration(
              labelText: 'Kode Aset',
              hintText: 'Contoh AST-000001',
              prefixIcon: Icon(Icons.inventory),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: lokasiAktualCtrl,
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
              prefixIcon:
                  Icon(Icons.health_and_safety),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Baik',
                child: Text('Baik'),
              ),
              DropdownMenuItem(
                value: 'Cukup',
                child: Text('Cukup'),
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
            onChanged: (value) {
              setState(() {
                kondisiAktual =
                    value ?? 'Baik';
              });
            },
          ),

          const SizedBox(height: 15),

          DropdownButtonFormField<String>(
            value: hasil,
            decoration: const InputDecoration(
              labelText: 'Hasil Pemeriksaan',
              prefixIcon:
                  Icon(Icons.fact_check),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Sesuai',
                child: Text('Sesuai'),
              ),
              DropdownMenuItem(
                value: 'Selisih',
                child: Text('Selisih'),
              ),
              DropdownMenuItem(
                value: 'Tidak Ditemukan',
                child: Text('Tidak Ditemukan'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                hasil =
                    value ?? 'Sesuai';
              });
            },
          ),

          const SizedBox(height: 15),

          TextField(
            controller: catatanCtrl,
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
                : 'Simpan Hasil Pemeriksaan',
            ikon: Icons.save,
            aksi:
                loading ? null : simpanTemuan,
          ),
        ],
      ),
    );
  }
}

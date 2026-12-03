import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanMutasiAset extends StatefulWidget {
  final String pengguna;

  const HalamanMutasiAset({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanMutasiAset> createState() =>
      _HalamanMutasiAsetState();
}

class _HalamanMutasiAsetState
    extends State<HalamanMutasiAset> {
  final kodeCtrl = TextEditingController();
  final tujuanCtrl = TextEditingController();
  final alasanCtrl = TextEditingController();

  bool loading = false;

  Future<void> pindahkan() async {
    final kode = kodeCtrl.text.trim();
    final tujuan = tujuanCtrl.text.trim();
    final alasan = alasanCtrl.text.trim();

    if (kode.isEmpty || tujuan.isEmpty) {
      pesan(
        context,
        'Kode aset dan lokasi tujuan wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      final ref =
          db.collection('barang').doc(kode);

      final aset = await ref.get();

      if (!aset.exists) {
        pesan(context, 'Aset tidak ditemukan.');
        return;
      }

      final data = aset.data()!;
      final lokasiLama =
          data['lokasi']?.toString() ?? '-';

      await ref.update({
        'lokasi': tujuan,
        'updated_at': FieldValue.serverTimestamp(),
      });

      await db.collection('mutasi_aset').add({
        'kode_aset': kode,
        'nama_aset':
            data['nama_barang']?.toString() ?? '-',
        'lokasi_lama': lokasiLama,
        'lokasi_baru': tujuan,
        'alasan': alasan,
        'pengguna': widget.pengguna,
        'waktu': FieldValue.serverTimestamp(),
      });

      await catatAudit(
        aksi: 'MEMINDAHKAN ASET',
        kodeAset: kode,
        namaAset:
            data['nama_barang']?.toString() ?? '-',
        pengguna: widget.pengguna,
        keterangan:
            'Dari $lokasiLama ke $tujuan.',
      );

      if (!mounted) return;

      pesan(
        context,
        'Aset berhasil dipindahkan.',
      );

      kodeCtrl.clear();
      tujuanCtrl.clear();
      alasanCtrl.clear();
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal memindahkan aset: $e',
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
    tujuanCtrl.dispose();
    alasanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pindahkan Aset'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Masukkan kode aset dan lokasi tujuan.',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: kodeCtrl,
            decoration: const InputDecoration(
              labelText: 'Kode Aset',
              hintText: 'Contoh: AST-000001',
              prefixIcon: Icon(Icons.qr_code_2),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: tujuanCtrl,
            decoration: const InputDecoration(
              labelText: 'Lokasi Tujuan',
              prefixIcon: Icon(Icons.location_on),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: alasanCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Alasan Pemindahan',
              prefixIcon: Icon(Icons.notes),
            ),
          ),

          const SizedBox(height: 25),

          tombolUtama(
            teks: loading
                ? 'Menyimpan...'
                : 'Simpan Pemindahan',
            ikon: Icons.compare_arrows,
            aksi: loading ? null : pindahkan,
          ),
        ],
      ),
    );
  }
}
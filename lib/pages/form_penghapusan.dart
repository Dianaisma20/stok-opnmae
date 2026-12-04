import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanFormPenghapusan extends StatefulWidget {
  final String pengguna;

  const HalamanFormPenghapusan({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanFormPenghapusan> createState() =>
      _HalamanFormPenghapusanState();
}

class _HalamanFormPenghapusanState extends State<HalamanFormPenghapusan> {
  final kodeCtrl = TextEditingController();

  String alasanDipilih = 'Rusak Ringan';
  bool loading = false;

  Future<void> ajukan() async {
    final kode = kodeCtrl.text.trim();

    if (kode.isEmpty) {
      pesan(
        context,
        'Kode aset wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      final aset = await db.collection('barang').doc(kode).get();

      if (!aset.exists) {
        if (mounted) {
          pesan(
            context,
            'Aset tidak ditemukan.',
          );
        }
        return;
      }

      final data = aset.data()!;

      await db.collection('penghapusan_aset').add({
        'kode_aset': kode,
        'nama_aset': data['nama_barang'] ?? '-',
        'alasan': alasanDipilih,
        'pengusul': widget.pengguna,
        'status': 'diajukan',
        'created_at': FieldValue.serverTimestamp(),
      });

      await db.collection('barang').doc(kode).update({
        'status_aset': 'diusulkan dihapus',
        'kondisi': alasanDipilih,
        'updated_at': FieldValue.serverTimestamp(),
      });

      await catatAudit(
        aksi: 'MENGUSULKAN PENGHAPUSAN',
        kodeAset: kode,
        namaAset: data['nama_barang']?.toString() ?? '-',
        pengguna: widget.pengguna,
        keterangan: alasanDipilih,
      );

      if (!mounted) return;

      pesan(
        context,
        'Usulan penghapusan ($alasanDipilih) berhasil dikirim.',
      );

      kodeCtrl.clear();
      setState(() => alasanDipilih = 'Rusak Ringan');
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal mengajukan: $e',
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Usulan Penghapusan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          TextField(
            controller: kodeCtrl,
            decoration: const InputDecoration(
              labelText: 'Kode Aset',
              prefixIcon: Icon(Icons.inventory),
            ),
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            value: alasanDipilih,
            decoration: const InputDecoration(
              labelText: 'Alasan Penghapusan',
              prefixIcon: Icon(Icons.warning_amber),
            ),
            items: const [
              DropdownMenuItem(
                value: 'Rusak Ringan',
                child: Text('Rusak Ringan'),
              ),
              DropdownMenuItem(
                value: 'Rusak Berat',
                child: Text('Rusak Berat'),
              ),
              DropdownMenuItem(
                value: 'Cukup',
                child: Text('Cukup'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => alasanDipilih = value);
              }
            },
          ),
          const SizedBox(height: 25),
          tombolUtama(
            teks: loading ? 'Mengirim...' : 'Ajukan Penghapusan',
            ikon: Icons.send,
            aksi: loading ? null : ajukan,
          ),
        ],
      ),
    );
  }
}
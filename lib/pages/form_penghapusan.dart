import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:excel/excel.dart' as excel_pkg;
import '../pages/halaman_login.dart';
import '../pages/fitur_laporan.dart';
import '../pages/halaman_hasil_inventarisasi.dart';
import '../pages/helper.dart';
import '../pages/halaman_ekspor_data.dart';
import '../pages/halaman_audit_trail.dart';
import '../pages/halaman_berita_acara.dart';
import '../pages/halaman_persetujuan_penghapusan.dart';
import '../pages/list_penghapusan_admin.dart';

class HalamanFormPenghapusan
    extends StatefulWidget {
  final String pengguna;

  const HalamanFormPenghapusan({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanFormPenghapusan> createState() =>
      _HalamanFormPenghapusanState();
}

class _HalamanFormPenghapusanState
    extends State<HalamanFormPenghapusan> {
  final kodeCtrl =
      TextEditingController();
  final alasanCtrl =
      TextEditingController();

  bool loading = false;

  Future<void> ajukan() async {
    final kode =
        kodeCtrl.text.trim();

    final alasan =
        alasanCtrl.text.trim();

    if (kode.isEmpty ||
        alasan.isEmpty) {
      pesan(
        context,
        'Kode aset dan alasan wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      final aset = await db
          .collection('barang')
          .doc(kode)
          .get();

      if (!aset.exists) {
        pesan(
          context,
          'Aset tidak ditemukan.',
        );
        return;
      }

      final data =
          aset.data()!;

      await db
          .collection('penghapusan_aset')
          .add({
        'kode_aset': kode,
        'nama_aset':
            data['nama_barang'] ??
                '-',
        'alasan': alasan,
        'pengusul':
            widget.pengguna,
        'status':
            'diajukan',
        'created_at':
            FieldValue.serverTimestamp(),
      });

      await db
          .collection('barang')
          .doc(kode)
          .update({
        'status_aset':
            'diusulkan dihapus',
        'updated_at':
            FieldValue.serverTimestamp(),
      });

      await catatAudit(
        aksi:
            'MENGUSULKAN PENGHAPUSAN',
        kodeAset: kode,
        namaAset:
            data['nama_barang']
                    ?.toString() ??
                '-',
        pengguna:
            widget.pengguna,
        keterangan:
            alasan,
      );

      if (!mounted) return;

      pesan(
        context,
        'Usulan penghapusan berhasil dikirim.',
      );

      kodeCtrl.clear();
      alasanCtrl.clear();
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal mengajukan: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(
          () => loading = false,
        );
      }
    }
  }

  @override
  void dispose() {
    kodeCtrl.dispose();
    alasanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Usulan Penghapusan'),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(18),
        children: [
          TextField(
            controller: kodeCtrl,
            decoration:
                const InputDecoration(
              labelText:
                  'Kode Aset',
              prefixIcon:
                  Icon(Icons.inventory),
            ),
          ),

          const SizedBox(
            height: 15,
          ),

          TextField(
            controller:
                alasanCtrl,
            maxLines: 4,
            decoration:
                const InputDecoration(
              labelText:
                  'Alasan Penghapusan',
              prefixIcon:
                  Icon(Icons.notes),
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          tombolUtama(
            teks: loading
                ? 'Mengirim...'
                : 'Ajukan Penghapusan',
            ikon: Icons.send,
            aksi: loading
                ? null
                : ajukan,
          ),
        ],
      ),
    );
  }
}

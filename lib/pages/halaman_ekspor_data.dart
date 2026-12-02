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
import '../pages/helper.dart';
import '../pages/halaman_hasil_inventarisasi.dart';

class HalamanEksporData
    extends StatelessWidget {
  const HalamanEksporData({
    super.key,
  });

  Future<void> eksporAset(
      BuildContext context) async {
    try {
      final snapshot =
          await db.collection('barang').get();

      final buffer =
          StringBuffer();

      buffer.writeln(
        'kode_aset,nama_barang,kategori,lokasi,merk,tipe,tahun_perolehan,kondisi,status_aset,keterangan',
      );

      for (final doc
          in snapshot.docs) {
        final d = doc.data();

        buffer.writeln(
          [
            d['kode_aset'],
            d['nama_barang'],
            d['kategori'],
            d['lokasi'],
            d['merk'],
            d['tipe'],
            d['tahun_perolehan'],
            d['kondisi'],
            d['status_aset'],
            d['keterangan'],
          ]
              .map(
                (e) => '"${e ?? ''}"',
              )
              .join(','),
        );
      }

      final directory =
          await getTemporaryDirectory();

      final file = File(
        '${directory.path}/data_aset_${DateTime.now().millisecondsSinceEpoch}.csv',
      );

      await file.writeAsString(
        '\uFEFF${buffer.toString()}',
        encoding: utf8,
      );

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Data Aset Inventaris',
      );

      if (context.mounted) {
        pesan(
          context,
          'Data aset berhasil diekspor.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        pesan(
          context,
          'Gagal mengekspor: $e',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Ekspor Data'),
      ),
      body: ListView(
        padding:
            const EdgeInsets.all(18),
        children: [
          kartuMenu(
            judul:
                'Ekspor Daftar Aset',
            deskripsi:
                'Mengekspor seluruh data aset ke CSV yang dapat dibuka di Excel.',
            ikon:
                Icons.inventory_2,
            warna:
                Colors.blue,
            aksi: () =>
                eksporAset(context),
          ),

          kartuMenu(
            judul:
                'Hasil Inventarisasi',
            deskripsi:
                'Melihat hasil pemeriksaan aset dan selisih.',
            ikon:
                Icons.fact_check,
            warna:
                Colors.green,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const HalamanHasilInventarisasi(),
                ),
              );
            },
          ),

          kartuMenu(
            judul:
                'Laporan Resmi',
            deskripsi:
                'Melihat rekap aset berdasarkan lokasi, kategori, dan kondisi.',
            ikon:
                Icons.assessment,
            warna:
                Colors.purple,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const HalamanLaporan(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

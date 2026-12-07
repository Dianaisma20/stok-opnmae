import 'dart:convert';
import 'dart:io' show File;
import 'dart:js_interop';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:web/web.dart' as web;
import '../pages/fitur_laporan.dart';
import '../pages/helper.dart';
import '../pages/halaman_hasil_inventarisasi.dart';

class HalamanEksporData extends StatelessWidget {
  const HalamanEksporData({super.key});

  String _escapeCsv(dynamic value) {
    final text = (value ?? '').toString().replaceAll('"', '""');
    return '"$text"';
  }

  Future<void> _unduhCsvWeb(String csvWithBom, String fileName) async {
    final bytes = utf8.encode(csvWithBom);
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'text/csv;charset=utf-8;'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = fileName;
    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }

  Future<void> _bagikanCsvNative(String csvWithBom, String fileName) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(csvWithBom, encoding: utf8);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Data Aset Inventaris',
    );
  }

  Future<void> eksporAset(BuildContext context) async {
    try {
      final snapshot = await db.collection('barang').get();

      final buffer = StringBuffer();
      buffer.writeln(
        'kode_aset,nama_barang,kategori,lokasi,merk,tipe,tahun_perolehan,kondisi,status_aset,keterangan',
      );

      for (final doc in snapshot.docs) {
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
          ].map(_escapeCsv).join(','),
        );
      }

      final fileName =
          'data_aset_${DateTime.now().millisecondsSinceEpoch}.csv';
      final csvWithBom = '\uFEFF${buffer.toString()}';

      if (kIsWeb) {
        await _unduhCsvWeb(csvWithBom, fileName);
      } else {
        await _bagikanCsvNative(csvWithBom, fileName);
      }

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
        title: const Text('Ekspor Data'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          kartuMenu(
            judul: 'Ekspor Daftar Aset',
            deskripsi:
                'Mengekspor seluruh data aset ke CSV yang dapat dibuka di Excel.',
            ikon: Icons.inventory_2,
            warna: Colors.blue,
            aksi: () => eksporAset(context),
          ),
          kartuMenu(
            judul: 'Hasil Inventarisasi',
            deskripsi:
                'Melihat hasil pemeriksaan aset dan selisih.',
            ikon: Icons.fact_check,
            warna: Colors.green,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanHasilInventarisasi(),
                ),
              );
            },
          ),
          kartuMenu(
            judul: 'Laporan Resmi',
            deskripsi:
                'Melihat rekap aset berdasarkan lokasi, kategori, dan kondisi.',
            ikon: Icons.assessment,
            warna: Colors.purple,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanLaporan(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
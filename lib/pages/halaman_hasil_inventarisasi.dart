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

class HalamanHasilInventarisasi
    extends StatelessWidget {
  const HalamanHasilInventarisasi({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Hasil Inventarisasi',
        ),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('temuan_inventarisasi')
            .orderBy(
              'created_at',
              descending: true,
            )
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat hasil:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs =
              snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada hasil inventarisasi.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data =
                  docs[index].data();

              final hasil =
                  data['hasil']?.toString() ??
                      '-';

              Color warna = Colors.green;

              if (hasil == 'Selisih') {
                warna = Colors.orange;
              } else if (hasil ==
                  'Tidak Ditemukan') {
                warna = Colors.red;
              }

              return Card(
                margin: const EdgeInsets.only(
                  bottom: 10,
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        warna.withOpacity(0.12),
                    child: Icon(
                      hasil == 'Sesuai'
                          ? Icons.check
                          : Icons.warning,
                      color: warna,
                    ),
                  ),
                  title: Text(
                    data['nama_aset']
                            ?.toString() ??
                        '-',
                    style: const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${data['kode_aset'] ?? '-'}\n'
                    'Lokasi: ${data['lokasi_aktual'] ?? '-'}\n'
                    'Hasil: $hasil',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

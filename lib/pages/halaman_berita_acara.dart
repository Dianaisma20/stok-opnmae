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

class HalamanBeritaAcara
    extends StatelessWidget {
  const HalamanBeritaAcara({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Berita Acara'),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection(
              'berita_acara',
            )
            .orderBy(
              'created_at',
              descending: true,
            )
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final docs =
              snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada berita acara.',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder:
                (context, index) {
              final data =
                  docs[index].data();

              return Card(
                child: ListTile(
                  leading:
                      const CircleAvatar(
                    child: Icon(
                      Icons.description,
                    ),
                  ),
                  title: Text(
                    data['nomor']
                            ?.toString() ??
                        '-',
                  ),
                  subtitle:
                      Text(
                    'Tanggal: ${data['tanggal'] ?? '-'}\n'
                    'Status: ${data['status'] ?? '-'}',
                  ),
                  trailing:
                      const Icon(
                    Icons.visibility,
                  ),
                  onTap: () {
                    showDialog(
                      context:
                          context,
                      builder:
                          (context) {
                        return AlertDialog(
                          title:
                              const Text(
                            'Berita Acara',
                          ),
                          content:
                              Text(
                            'Nomor: ${data['nomor'] ?? '-'}\n\n'
                            'Tanggal: ${data['tanggal'] ?? '-'}\n\n'
                            'Berita acara dibuat otomatis setelah hasil inventarisasi disetujui.',
                          ),
                          actions: [
                            TextButton(
                              onPressed:
                                  () =>
                                      Navigator.pop(
                                context,
                              ),
                              child:
                                  const Text(
                                'Tutup',
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
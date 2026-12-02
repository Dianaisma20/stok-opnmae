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
import '../pages/form_penghapusan.dart';


class HalamanPersetujuanInventarisasi
    extends StatelessWidget {
  const HalamanPersetujuanInventarisasi({
    super.key,
  });

  Future<void> setujui(
    BuildContext context,
    String id,
  ) async {
    try {
      await db
          .collection('inventarisasi')
          .doc(id)
          .update({
        'status': 'disetujui',
        'disetujui_pada':
            FieldValue.serverTimestamp(),
      });

      await db.collection('berita_acara').add({
        'nomor':
            'BA-INV-${DateTime.now().millisecondsSinceEpoch}',
        'inventarisasi_id': id,
        'tanggal': tanggalSekarang(),
        'status': 'final',
        'dibuat_otomatis': true,
        'created_at':
            FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        pesan(
          context,
          'Inventarisasi disetujui dan berita acara dibuat.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        pesan(
          context,
          'Gagal menyetujui: $e',
        );
      }
    }
  }

  Future<void> tolak(
    BuildContext context,
    String id,
  ) async {
    final alasanCtrl =
        TextEditingController();

    final alasan =
        await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Alasan Penolakan',
          ),
          content: TextField(
            controller: alasanCtrl,
            maxLines: 4,
            decoration:
                const InputDecoration(
              hintText:
                  'Masukkan alasan penolakan',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child:
                  const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  alasanCtrl.text.trim(),
                );
              },
              child:
                  const Text('Tolak'),
            ),
          ],
        );
      },
    );

    alasanCtrl.dispose();

    if (alasan == null ||
        alasan.isEmpty) {
      return;
    }

    await db
        .collection('inventarisasi')
        .doc(id)
        .update({
      'status': 'ditolak',
      'alasan_penolakan': alasan,
      'ditolak_pada':
          FieldValue.serverTimestamp(),
    });

    if (context.mounted) {
      pesan(
        context,
        'Inventarisasi ditolak.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Persetujuan Inventarisasi'),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection('inventarisasi')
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
                'Belum ada inventarisasi.',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder:
                (context, index) {
              final doc = docs[index];
              final data =
                  doc.data();

              final status =
                  data['status']
                          ?.toString() ??
                      '-';

              return Card(
                margin:
                    const EdgeInsets.only(
                  bottom: 12,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [
                      Text(
                        data['nama_sesi']
                                ?.toString() ??
                            '-',
                        style:
                            const TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        'Lokasi: ${data['lokasi'] ?? '-'}',
                      ),
                      Text(
                        'Tanggal: ${data['tanggal'] ?? '-'}',
                      ),
                      Text(
                        'Status: $status',
                      ),

                      if (status ==
                          'berlangsung') ...[
                        const SizedBox(
                          height: 15,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child:
                                  ElevatedButton(
                                onPressed:
                                    () =>
                                        setujui(
                                  context,
                                  doc.id,
                                ),
                                child:
                                    const Text(
                                  'Setujui',
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child:
                                  OutlinedButton(
                                onPressed:
                                    () =>
                                        tolak(
                                  context,
                                  doc.id,
                                ),
                                child:
                                    const Text(
                                  'Tolak',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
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

class HalamanPersetujuanPenghapusan
    extends StatelessWidget {
  const HalamanPersetujuanPenghapusan({
    super.key,
  });

  Future<void> keputusan(
    BuildContext context,
    String id,
    String kode,
    String status,
    String alasan,
  ) async {
    try {
      await db
          .collection(
            'penghapusan_aset',
          )
          .doc(id)
          .update({
        'status': status,
        'alasan_penolakan':
            alasan,
        'diputuskan_pada':
            FieldValue.serverTimestamp(),
      });

      if (status == 'disetujui') {
        await db
            .collection('barang')
            .doc(kode)
            .update({
          'status_aset':
              'dihapus',
          'updated_at':
              FieldValue.serverTimestamp(),
        });
      } else {
        await db
            .collection('barang')
            .doc(kode)
            .update({
          'status_aset':
              'aktif',
          'updated_at':
              FieldValue.serverTimestamp(),
        });
      }

      if (context.mounted) {
        pesan(
          context,
          status == 'disetujui'
              ? 'Penghapusan disetujui.'
              : 'Penghapusan ditolak.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        pesan(
          context,
          'Gagal memproses: $e',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text(
          'Persetujuan Penghapusan',
        ),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection(
              'penghapusan_aset',
            )
            .where(
              'status',
              isEqualTo: 'diajukan',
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
                'Tidak ada usulan yang menunggu persetujuan.',
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder:
                (context, index) {
              final doc =
                  docs[index];

              final data =
                  doc.data();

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
                        data['nama_aset']
                                ?.toString() ??
                            '-',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Text(
                        'Kode: ${data['kode_aset'] ?? '-'}',
                      ),
                      Text(
                        'Alasan: ${data['alasan'] ?? '-'}',
                      ),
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
                                      keputusan(
                                context,
                                doc.id,
                                data['kode_aset']
                                        ?.toString() ??
                                    '',
                                'disetujui',
                                '',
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
                                  () async {
                                final ctrl =
                                    TextEditingController();

                                final alasan =
                                    await showDialog<
                                        String>(
                                  context:
                                      context,
                                  builder:
                                      (context) {
                                    return AlertDialog(
                                      title:
                                          const Text(
                                        'Alasan Penolakan',
                                      ),
                                      content:
                                          TextField(
                                        controller:
                                            ctrl,
                                        maxLines:
                                            3,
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
                                            'Batal',
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed:
                                              () =>
                                                  Navigator.pop(
                                            context,
                                            ctrl.text.trim(),
                                          ),
                                          child:
                                              const Text(
                                            'Tolak',
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                ctrl.dispose();

                                if (alasan !=
                                        null &&
                                    alasan
                                        .isNotEmpty) {
                                  await keputusan(
                                    context,
                                    doc.id,
                                    data['kode_aset']
                                            ?.toString() ??
                                        '',
                                    'ditolak',
                                    alasan,
                                  );
                                }
                              },
                              child:
                                  const Text(
                                'Tolak',
                              ),
                            ),
                          ),
                        ],
                      ),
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
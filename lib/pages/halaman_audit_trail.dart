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

class HalamanAuditTrail
    extends StatelessWidget {
  const HalamanAuditTrail({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Audit Trail'),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: db
            .collection(
              'audit_trail',
            )
            .orderBy(
              'waktu',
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
                'Belum ada aktivitas.',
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
                margin:
                    const EdgeInsets.only(
                  bottom: 10,
                ),
                child: ListTile(
                  leading:
                      const CircleAvatar(
                    child:
                        Icon(Icons.history),
                  ),
                  title: Text(
                    data['aksi']
                            ?.toString() ??
                        '-',
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  subtitle:
                      Text(
                    'Pengguna: ${data['pengguna'] ?? '-'}\n'
                    'Kode: ${data['kode_aset'] ?? '-'}\n'
                    '${data['keterangan'] ?? ''}',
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
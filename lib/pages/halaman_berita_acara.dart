import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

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
      body: StreamBuilder<QuerySnapshot>(
        stream: db
            .collection(
              'berita_acara',
            )
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat berita acara:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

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
                  docs[index].data() as Map<String, dynamic>;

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
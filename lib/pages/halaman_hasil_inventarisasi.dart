import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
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
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('temuan_inventarisasi').snapshots(),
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

          final docs = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final st = (data['status_persetujuan'] ?? 'disetujui')
                .toString()
                .toLowerCase()
                .trim();
            return st == 'disetujui';
          }).toList();

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada hasil inventarisasi yang disetujui.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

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
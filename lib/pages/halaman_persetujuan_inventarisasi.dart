import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanPersetujuanInventarisasi
    extends StatelessWidget {
  const HalamanPersetujuanInventarisasi({
    super.key,
  });

  Future<void> setujuiTemuan(
    BuildContext context,
    String idTemuan,
    Map<String, dynamic> dataTemuan,
  ) async {
    try {
      await db.collection('temuan_inventarisasi').doc(idTemuan).update({
        'status_persetujuan': 'disetujui',
        'disetujui_pada': FieldValue.serverTimestamp(),
      });

      final nomorBa = 'BA-INV-${DateTime.now().millisecondsSinceEpoch}';
      await db.collection('berita_acara').add({
        'nomor': nomorBa,
        'temuan_id': idTemuan,
        'kode_aset': dataTemuan['kode_aset']?.toString() ?? '-',
        'nama_aset': dataTemuan['nama_aset']?.toString() ?? '-',
        'lokasi_aktual': dataTemuan['lokasi_aktual']?.toString() ?? '-',
        'hasil': dataTemuan['hasil']?.toString() ?? '-',
        'tanggal': tanggalSekarang(),
        'status': 'final',
        'dibuat_otomatis': true,
        'created_at': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        pesan(
          context,
          'Temuan disetujui, masuk Berita Acara dan Hasil Inventarisasi.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        pesan(
          context,
          'Gagal menyetujui temuan: $e',
        );
      }
    }
  }

  Future<void> tolakTemuan(
    BuildContext context,
    String idTemuan,
  ) async {
    final alasanCtrl = TextEditingController();

    final alasan = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Alasan Penolakan'),
          content: TextField(
            controller: alasanCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Masukkan alasan penolakan',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  alasanCtrl.text.trim(),
                );
              },
              child: const Text('Tolak'),
            ),
          ],
        );
      },
    );

    alasanCtrl.dispose();

    if (alasan == null || alasan.isEmpty) {
      return;
    }

    try {
      await db.collection('temuan_inventarisasi').doc(idTemuan).update({
        'status_persetujuan': 'ditolak',
        'alasan_penolakan': alasan,
        'ditolak_pada': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        pesan(
          context,
          'Temuan inventarisasi ditolak.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        pesan(
          context,
          'Gagal menolak temuan: $e',
        );
      }
    }
  }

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
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('temuan_inventarisasi').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal memuat data: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final menunggu = snapshot.data!.docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final st = (data['status_persetujuan'] ?? 'menunggu')
                .toString()
                .toLowerCase()
                .trim();
            return st == 'menunggu';
          }).toList();

          if (menunggu.isEmpty) {
            return const Center(
              child: Text(
                'Tidak ada hasil pemeriksaan yang menunggu persetujuan.',
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: menunggu.length,
            itemBuilder: (context, index) {
              final doc = menunggu[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['nama_aset']?.toString() ?? '-',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text('Kode: ${data['kode_aset'] ?? '-'}'),
                      Text('Lokasi Aktual: ${data['lokasi_aktual'] ?? '-'}'),
                      Text('Kondisi Aktual: ${data['kondisi_aktual'] ?? '-'}'),
                      Text('Hasil: ${data['hasil'] ?? '-'}'),
                      Text('Petugas: ${data['petugas'] ?? '-'}'),
                      if ((data['catatan'] ?? '').toString().trim().isNotEmpty)
                        Text('Catatan: ${data['catatan']}'),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => setujuiTemuan(
                                context,
                                doc.id,
                                data,
                              ),
                              child: const Text('Setujui'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => tolakTemuan(
                                context,
                                doc.id,
                              ),
                              child: const Text('Tolak'),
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
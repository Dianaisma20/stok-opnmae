import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanInventarisasiAdmin extends StatefulWidget {
  final String pengguna;

  const HalamanInventarisasiAdmin({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanInventarisasiAdmin> createState() =>
      _HalamanInventarisasiAdminState();
}

class _HalamanInventarisasiAdminState
    extends State<HalamanInventarisasiAdmin> {
  final namaCtrl = TextEditingController();
  final lokasiCtrl = TextEditingController();

  bool loading = false;

  Future<void> buatSesi() async {
    if (namaCtrl.text.trim().isEmpty ||
        lokasiCtrl.text.trim().isEmpty) {
      pesan(
        context,
        'Nama sesi dan lokasi wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      await db.collection('inventarisasi').add({
        'nama_sesi': namaCtrl.text.trim(),
        'lokasi': lokasiCtrl.text.trim(),
        'tanggal': tanggalSekarang(),
        'dibuat_oleh': widget.pengguna,
        'status': 'berlangsung',
        'created_at': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      pesan(
        context,
        'Sesi inventarisasi berhasil dibuat.',
      );

      namaCtrl.clear();
      lokasiCtrl.clear();
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal membuat sesi: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    namaCtrl.dispose();
    lokasiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventarisasi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Buat Sesi Inventarisasi',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: namaCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Inventarisasi',
              prefixIcon: Icon(Icons.assignment),
            ),
          ),

          const SizedBox(height: 15),

          TextField(
            controller: lokasiCtrl,
            decoration: const InputDecoration(
              labelText: 'Lokasi',
              prefixIcon: Icon(Icons.location_on),
            ),
          ),

          const SizedBox(height: 20),

          tombolUtama(
            teks: loading
                ? 'Membuat...'
                : 'Buat Sesi',
            ikon: Icons.add,
            aksi: loading ? null : buatSesi,
          ),

          const SizedBox(height: 30),

          const Text(
            'Sesi Inventarisasi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          StreamBuilder<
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
                  child: CircularProgressIndicator(),
                );
              }

              final docs =
                  snapshot.data!.docs;

              if (docs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text(
                      'Belum ada sesi inventarisasi.',
                    ),
                  ),
                );
              }

              return Column(
                children: docs.map((doc) {
                  final data = doc.data();

                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(
                          Icons.fact_check,
                        ),
                      ),
                      title: Text(
                        data['nama_sesi']
                                ?.toString() ??
                            '-',
                      ),
                      subtitle: Text(
                        '${data['lokasi'] ?? '-'}\n'
                        '${data['tanggal'] ?? '-'}\n'
                        'Status: ${data['status'] ?? '-'}',
                      ),
                      isThreeLine: true,
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
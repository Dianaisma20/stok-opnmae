import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanDetailAset extends StatelessWidget {
  final String kodeAset;

  const HalamanDetailAset({
    super.key,
    required this.kodeAset,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Aset'),
      ),
      body: FutureBuilder<
          DocumentSnapshot<Map<String, dynamic>>>(
        future:
            db.collection('barang').doc(kodeAset).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.data!.exists) {
            return const Center(
              child: Text('Aset tidak ditemukan.'),
            );
          }

          final data = snapshot.data!.data()!;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.inventory_2,
                      size: 60,
                      color: Colors.blue,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      data['nama_barang']?.toString() ??
                          '-',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      kodeAset,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              detailItem(
                'Kategori',
                data['kategori'],
              ),

              detailItem(
                'Lokasi',
                data['lokasi'],
              ),

              detailItem(
                'Merek',
                data['merk'],
              ),

              detailItem(
                'Tipe / Model',
                data['tipe'],
              ),

              detailItem(
                'Tahun Perolehan',
                data['tahun_perolehan'],
              ),

              detailItem(
                'Kondisi',
                data['kondisi'],
              ),

              detailItem(
                'Status Aset',
                data['status_aset'],
              ),

              detailItem(
                'Keterangan',
                data['keterangan'],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget detailItem(String judul, dynamic nilai) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(
          judul,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            nilai?.toString().isEmpty == true
                ? '-'
                : nilai?.toString() ?? '-',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
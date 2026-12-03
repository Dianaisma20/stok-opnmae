import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class DashboardStatistik extends StatelessWidget {
  const DashboardStatistik({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db.collection('barang').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final data = snapshot.data!.docs;

        int baik = 0;
        int rusakRingan = 0;
        int rusakBerat = 0;

        for (final doc in data) {
          final kondisi =
              doc.data()['kondisi']?.toString();

          if (kondisi == 'Baik') {
            baik++;
          } else if (kondisi == 'Rusak Ringan') {
            rusakRingan++;
          } else if (kondisi == 'Rusak Berat') {
            rusakBerat++;
          }
        }

        return Column(
          children: [
            kartuStatistik(
              judul: 'Total Aset',
              nilai: data.length.toString(),
              ikon: Icons.inventory_2,
              warna: Colors.blue,
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: kartuStatistik(
                    judul: 'Baik',
                    nilai: baik.toString(),
                    ikon: Icons.check_circle,
                    warna: Colors.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: kartuStatistik(
                    judul: 'Rusak',
                    nilai:
                        (rusakRingan + rusakBerat).toString(),
                    ikon: Icons.warning,
                    warna: Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
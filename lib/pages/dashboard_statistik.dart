import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class DashboardStatistik extends StatelessWidget {
  const DashboardStatistik({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('barang').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final semuaDocs = snapshot.data!.docs;

        int totalAktif = 0;
        int baik = 0;
        int cukup = 0;
        int rusakRingan = 0;
        int rusakBerat = 0;

        for (final doc in semuaDocs) {
          final d = doc.data() as Map<String, dynamic>;
          final statusAset =
              d['status_aset']?.toString().toLowerCase().trim() ?? '';
          final kondisi =
              d['kondisi']?.toString().toLowerCase().trim() ?? '';

          if (statusAset != 'dihapus') {
            totalAktif++;
            if (kondisi == 'baik') {
              baik++;
            }
          }

          if (kondisi == 'cukup') {
            cukup++;
          } else if (kondisi.contains('berat')) {
            rusakBerat++;
          } else if (kondisi.contains('rusak') || kondisi.contains('ringan')) {
            rusakRingan++;
          }
        }

        return Column(
          children: [
            kartuStatistik(
              judul: 'Total Aset',
              nilai: totalAktif.toString(),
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
                    judul: 'Cukup',
                    nilai: cukup.toString(),
                    ikon: Icons.info,
                    warna: Colors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: kartuStatistik(
                    judul: 'Rusak Ringan',
                    nilai: rusakRingan.toString(),
                    ikon: Icons.warning,
                    warna: Colors.orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: kartuStatistik(
                    judul: 'Rusak Berat',
                    nilai: rusakBerat.toString(),
                    ikon: Icons.dangerous,
                    warna: Colors.red,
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
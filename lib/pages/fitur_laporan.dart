import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';

class HalamanLaporan extends StatelessWidget {
  const HalamanLaporan({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Resmi'),
      ),
      body: StreamBuilder<QuerySnapshot>(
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
          int ringan = 0;
          int berat = 0;

          final lokasi = <String, int>{};
          final kategori = <String, int>{};

          for (final doc in semuaDocs) {
            final d = doc.data() as Map<String, dynamic>;
            final statusAset =
                d['status_aset']?.toString().toLowerCase().trim() ?? '';
            final kondisi =
                d['kondisi']?.toString().toLowerCase().trim() ?? '';

            // Total Aset, Baik, Lokasi & Kategori hanya untuk aset aktif
            if (statusAset != 'dihapus') {
              totalAktif++;

              if (kondisi == 'baik') {
                baik++;
              }

              final lok = d['lokasi']?.toString() ?? '-';
              final kat = d['kategori']?.toString() ?? '-';

              lokasi[lok] = (lokasi[lok] ?? 0) + 1;
              kategori[kat] = (kategori[kat] ?? 0) + 1;
            }

            // Cukup, Rusak Ringan & Rusak Berat tetap dihitung
            if (kondisi == 'cukup') {
              cukup++;
            } else if (kondisi.contains('berat')) {
              berat++;
            } else if (kondisi.contains('rusak') || kondisi.contains('ringan')) {
              ringan++;
            }
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'Rekap Aset',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              kartuStatistik(
                judul: 'Total Aset',
                nilai: totalAktif.toString(),
                ikon: Icons.inventory_2,
                warna: Colors.blue,
              ),
              const SizedBox(height: 10),
              kartuStatistik(
                judul: 'Aset Kondisi Baik',
                nilai: baik.toString(),
                ikon: Icons.check_circle,
                warna: Colors.green,
              ),
              const SizedBox(height: 10),
              kartuStatistik(
                judul: 'Aset Kondisi Cukup',
                nilai: cukup.toString(),
                ikon: Icons.info,
                warna: Colors.teal,
              ),
              const SizedBox(height: 10),
              kartuStatistik(
                judul: 'Rusak Ringan',
                nilai: ringan.toString(),
                ikon: Icons.warning,
                warna: Colors.orange,
              ),
              const SizedBox(height: 10),
              kartuStatistik(
                judul: 'Rusak Berat',
                nilai: berat.toString(),
                ikon: Icons.dangerous,
                warna: Colors.red,
              ),
              const SizedBox(height: 25),
              const Text(
                'Aset Berdasarkan Lokasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...lokasi.entries.map(
                (entry) => Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.location_on,
                    ),
                    title: Text(
                      entry.key,
                    ),
                    trailing: Text(
                      entry.value.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Aset Berdasarkan Kategori',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ...kategori.entries.map(
                (entry) => Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.category,
                    ),
                    title: Text(
                      entry.key,
                    ),
                    trailing: Text(
                      entry.value.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
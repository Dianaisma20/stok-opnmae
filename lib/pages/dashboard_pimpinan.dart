import 'package:flutter/material.dart';
import '../pages/fitur_laporan.dart';
import '../pages/halaman_hasil_inventarisasi.dart';
import '../pages/helper.dart';
import '../pages/halaman_audit_trail.dart';
import '../pages/halaman_berita_acara.dart';
import '../pages/halaman_persetujuan_penghapusan.dart';
import '../pages/halaman_persetujuan_inventarisasi.dart';

class HalamanPimpinan extends StatelessWidget {
  final String nama;
  final String email;

  const HalamanPimpinan({
    super.key,
    required this.nama,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pimpinan'),
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'Selamat datang, $nama',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Persetujuan dan laporan inventarisasi',
          ),

          const SizedBox(height: 25),

          kartuMenu(
            judul: 'Persetujuan Inventarisasi',
            deskripsi:
                'Menyetujui atau menolak hasil inventarisasi.',
            ikon: Icons.fact_check,
            warna: Colors.orange,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const HalamanPersetujuanInventarisasi(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Persetujuan Penghapusan',
            deskripsi:
                'Menyetujui atau menolak usulan penghapusan aset.',
            ikon: Icons.delete_sweep,
            warna: Colors.red,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanPersetujuanPenghapusan(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Berita Acara',
            deskripsi:
                'Melihat berita acara yang dibuat otomatis sistem.',
            ikon: Icons.description,
            warna: Colors.blue,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanBeritaAcara(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Hasil dan Selisih',
            deskripsi:
                'Melihat hasil pemeriksaan dan selisih inventarisasi.',
            ikon: Icons.analytics,
            warna: Colors.green,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanHasilInventarisasi(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Laporan Resmi',
            deskripsi:
                'Rekap aset berdasarkan lokasi, kategori, dan kondisi.',
            ikon: Icons.assessment,
            warna: Colors.purple,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanLaporan(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Audit Trail',
            deskripsi:
                'Melihat jejak aktivitas pengguna.',
            ikon: Icons.history,
            warna: Colors.indigo,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanAuditTrail(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
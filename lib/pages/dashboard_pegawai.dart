import 'package:flutter/material.dart';
import '../pages/halaman_hasil_inventarisasi.dart';
import '../pages/helper.dart';
import '../pages/form_penghapusan.dart';
import '../pages/daftar_aset.dart';
import '../pages/tambah_aset.dart';
import '../pages/mutasi_aset.dart';
import '../pages/inventarisasi_pegawai.dart';

class HalamanPegawai extends StatelessWidget {
  final String nama;
  final String email;

  const HalamanPegawai({
    super.key,
    required this.nama,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Pegawai'),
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
            'Pengelolaan dan pemeriksaan aset',
          ),

          const SizedBox(height: 25),

          kartuMenu(
            judul: 'Lihat Data Aset',
            deskripsi:
                'Cari dan lihat informasi aset yang tersedia.',
            ikon: Icons.search,
            warna: Colors.blue,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanDaftarAset(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Tambah Aset',
            deskripsi:
                'Tambah aset baru menggunakan kode aset otomatis.',
            ikon: Icons.add_box,
            warna: Colors.green,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanTambahAset(
                    pengguna: nama,
                  ),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Inventarisasi',
            deskripsi:
                'Melakukan pemeriksaan fisik berdasarkan kode aset.',
            ikon: Icons.fact_check,
            warna: Colors.orange,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanInventarisasiPegawai(
                    pengguna: nama,
                  ),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Pindahkan Aset',
            deskripsi:
                'Memindahkan aset ke lokasi lain.',
            ikon: Icons.compare_arrows,
            warna: Colors.teal,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanMutasiAset(
                    pengguna: nama,
                  ),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Usulkan Penghapusan',
            deskripsi:
                'Mengusulkan aset yang rusak berat atau tidak layak.',
            ikon: Icons.delete_outline,
            warna: Colors.red,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanFormPenghapusan(
                    pengguna: nama,
                  ),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Riwayat Inventarisasi',
            deskripsi:
                'Melihat hasil pemeriksaan inventarisasi.',
            ikon: Icons.history,
            warna: Colors.purple,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanHasilInventarisasi(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
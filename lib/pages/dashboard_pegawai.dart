import 'stok_opname.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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

  bool _adaSesiTerbuka(List docs) {
    for (final doc in docs) {
      final raw = doc.data();
      if (raw is Map) {
        final status =
            (raw['status'] ?? '').toString().toLowerCase().trim();
        if (status == 'terbuka' || status == 'berlangsung') {
          return true;
        }
      }
    }
    return false;
  }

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

          StreamBuilder<QuerySnapshot>(
            stream: db.collection('inventarisasi').snapshots(),
            builder: (context, snapshot) {
              final sesiTerbuka =
                  _adaSesiTerbuka(snapshot.data?.docs ?? []);

              return kartuMenu(
                judul: sesiTerbuka
                    ? 'Tambah Aset'
                    : 'Tambah Aset (Sesi Belum Dibuka)',
                deskripsi: sesiTerbuka
                    ? 'Tambah aset baru menggunakan kode aset otomatis.'
                    : 'Terkunci karena sesi inventarisasi belum dibuka.',
                ikon: sesiTerbuka ? Icons.add_box : Icons.lock,
                warna: sesiTerbuka ? Colors.green : Colors.grey,
                aksi: () {
                  if (!sesiTerbuka) {
                    pesan(
                      context,
                      'Sesi inventarisasi belum dibuka. Pegawai belum bisa menambah aset.',
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HalamanTambahAset(
                        pengguna: nama,
                      ),
                    ),
                  );
                },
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
            judul: 'Stok ATK & Konsumsi',
            deskripsi: 'Stok opname ATK, minuman, dan makanan ringan.',
            ikon: Icons.local_cafe,
            warna: Colors.brown,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanStokOpname(pengguna: nama, bolehKelola: true),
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
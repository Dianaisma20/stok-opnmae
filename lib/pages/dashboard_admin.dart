import 'stok_opname.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';
import '../pages/halaman_ekspor_data.dart';
import '../pages/halaman_audit_trail.dart';
import '../pages/list_penghapusan_admin.dart';
import '../pages/dashboard_statistik.dart';
import '../pages/daftar_aset.dart';
import '../pages/tambah_aset.dart';
import '../pages/impor_data_excel.dart';
import '../pages/inventarisasi_admin.dart';
import '../pages/mutasi_aset.dart';
import '../pages/daftar_pengguna.dart';

class HalamanAdmin extends StatelessWidget {
  final String nama;
  final String email;
  final String role;

  const HalamanAdmin({
    super.key,
    required this.nama,
    required this.email,
    this.role = 'admin',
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
        title: const Text('Dashboard Admin'),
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
            'Administrator Sistem Inventaris',
          ),

          const SizedBox(height: 20),

          const DashboardStatistik(),

          const SizedBox(height: 20),

          kartuMenu(
            judul: 'Data Aset',
            deskripsi:
                'Melihat, mencari, menambah, dan mengoreksi aset.',
            ikon: Icons.inventory_2,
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

              return Column(
                children: [
                  kartuMenu(
                    judul: sesiTerbuka
                        ? 'Tambah Aset'
                        : 'Tambah Aset (Sesi Belum Dibuka)',
                    deskripsi: sesiTerbuka
                        ? 'Mendaftarkan aset baru dengan kode aset otomatis.'
                        : 'Terkunci karena sesi inventarisasi belum dibuka.',
                    ikon: sesiTerbuka ? Icons.add_box : Icons.lock,
                    warna: sesiTerbuka ? Colors.green : Colors.grey,
                    aksi: () {
                      if (!sesiTerbuka) {
                        pesan(
                          context,
                          'Sesi inventarisasi belum dibuka. Buka sesi terlebih dahulu di menu Inventarisasi.',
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
                  ),

                  kartuMenu(
                    judul: sesiTerbuka
                        ? 'Impor Data Excel'
                        : 'Impor Data Excel (Sesi Belum Dibuka)',
                    deskripsi: sesiTerbuka
                        ? 'Memasukkan banyak data aset dari file CSV/Excel.'
                        : 'Terkunci karena sesi inventarisasi belum dibuka.',
                    ikon: sesiTerbuka ? Icons.upload_file : Icons.lock,
                    warna: sesiTerbuka ? Colors.orange : Colors.grey,
                    aksi: () {
                      if (!sesiTerbuka) {
                        pesan(
                          context,
                          'Sesi inventarisasi belum dibuka. Buka sesi terlebih dahulu di menu Inventarisasi.',
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HalamanImporData(
                            pengguna: nama,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),

          kartuMenu(
            judul: 'Inventarisasi',
            deskripsi:
                'Membuat dan memantau sesi inventarisasi aset.',
            ikon: Icons.fact_check,
            warna: Colors.purple,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanInventarisasiAdmin(
                    pengguna: nama,
                  ),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Stok ATK & Konsumsi',
            deskripsi: 'Stok opname ATK, minuman, dan makanan ringan ruang Kepala Dinas.',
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
            judul: 'Mutasi Aset',
            deskripsi:
                'Memindahkan aset dan melihat riwayat perpindahan.',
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
            judul: 'Usulan Penghapusan',
            deskripsi:
                'Melihat aset yang diusulkan untuk dihapus.',
            ikon: Icons.delete_sweep,
            warna: Colors.red,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanPenghapusanAdmin(),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Daftar Pengguna',
            deskripsi: 'Melihat daftar pengguna dan menambah akun baru.',
            ikon: Icons.people,
            warna: Colors.cyan,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HalamanDaftarPengguna(
                    pengguna: nama,
                    peranSaatIni: role,
                  ),
                ),
              );
            },
          ),

          kartuMenu(
            judul: 'Audit Trail',
            deskripsi:
                'Melihat seluruh aktivitas perubahan data.',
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

          kartuMenu(
            judul: 'Ekspor Data',
            deskripsi:
                'Mengekspor daftar aset dan hasil inventarisasi.',
            ikon: Icons.download,
            warna: Colors.deepOrange,
            aksi: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HalamanEksporData(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
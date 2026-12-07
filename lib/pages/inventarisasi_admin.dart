import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'helper.dart';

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
  final periodeCtrl = TextEditingController(text: 'Triwulan (3 Bulan)');

  bool loading = false;

  Future<void> _tulisAudit({
    required String aksi,
    required String keterangan,
    String kodeAset = '-',
  }) async {
    try {
      await db.collection('audit_trail').add({
        'aksi': aksi,
        'pengguna': widget.pengguna,
        'kode_aset': kodeAset,
        'keterangan': keterangan,
        'waktu': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Future<void> buatSesi() async {
    final namaSesi = namaCtrl.text.trim();
    final lokasi = lokasiCtrl.text.trim();
    final periode = periodeCtrl.text.trim().isEmpty
        ? 'Triwulan (3 Bulan)'
        : periodeCtrl.text.trim();

    if (namaSesi.isEmpty || lokasi.isEmpty) {
      pesan(
        context,
        'Nama sesi dan lokasi wajib diisi.',
      );
      return;
    }

    setState(() => loading = true);

    try {
      await db.collection('inventarisasi').add({
        'nama_sesi': namaSesi,
        'lokasi': lokasi,
        'periode': periode,
        'tanggal': tanggalSekarang(),
        'dibuat_oleh': widget.pengguna,
        'status': 'terbuka',
        'created_at': FieldValue.serverTimestamp(),
      });

      await _tulisAudit(
        aksi: 'BUKA SESI INVENTARISASI',
        keterangan: 'Membuka sesi "$namaSesi" ($periode) di $lokasi.',
      );

      if (!mounted) return;
      pesan(
        context,
        'Sesi inventarisasi berhasil dibuka.',
      );
      namaCtrl.clear();
      lokasiCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      pesan(
        context,
        'Gagal membuat sesi: $e',
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> ubahStatusSesi({
    required String docId,
    required String namaSesi,
    required String statusBaru,
  }) async {
    try {
      final isBuka = statusBaru == 'terbuka';
      await db.collection('inventarisasi').doc(docId).update({
        'status': statusBaru,
      });

      await _tulisAudit(
        aksi: isBuka ? 'BUKA SESI INVENTARISASI' : 'TUTUP SESI INVENTARISASI',
        keterangan: isBuka
            ? 'Sesi "$namaSesi" dibuka untuk pegawai.'
            : 'Sesi "$namaSesi" ditutup.',
      );

      if (!mounted) return;
      pesan(
        context,
        isBuka ? 'Sesi dibuka untuk pegawai.' : 'Sesi ditutup.',
      );
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Gagal mengubah status: $e');
    }
  }

  @override
  void dispose() {
    namaCtrl.dispose();
    lokasiCtrl.dispose();
    periodeCtrl.dispose();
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
            'Buat Sesi Inventarisasi (3 Bulan Sekali)',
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
          const SizedBox(height: 15),
          TextField(
            controller: periodeCtrl,
            decoration: const InputDecoration(
              labelText: 'Periode (3 Bulan)',
              prefixIcon: Icon(Icons.date_range),
            ),
          ),
          const SizedBox(height: 20),
          tombolUtama(
            teks: loading ? 'Membuat...' : 'Buka Sesi Baru',
            ikon: Icons.lock_open,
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
          StreamBuilder(
            stream: db.collection('inventarisasi').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Error memuat sesi: ${snapshot.error}'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(18),
                    child: Text('Belum ada sesi inventarisasi.'),
                  ),
                );
              }

              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final status = (data['status'] ?? 'tertutup')
                      .toString()
                      .toLowerCase()
                      .trim();
                  final isTerbuka =
                      status == 'terbuka' || status == 'berlangsung';
                  final namaSesi = data['nama_sesi']?.toString() ?? '-';

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isTerbuka
                            ? Colors.green.withOpacity(0.15)
                            : Colors.grey.withOpacity(0.2),
                        child: Icon(
                          isTerbuka ? Icons.lock_open : Icons.lock,
                          color: isTerbuka ? Colors.green : Colors.grey,
                        ),
                      ),
                      title: Text(namaSesi),
                      subtitle: Text(
                        '${data['lokasi'] ?? '-'} • ${data['periode'] ?? '3 Bulan'}\n'
                        '${data['tanggal'] ?? '-'}\n'
                        'Status: ${isTerbuka ? 'TERBUKA' : 'TERTUTUP'}',
                      ),
                      isThreeLine: true,
                      trailing: TextButton(
                        onPressed: () => ubahStatusSesi(
                          docId: doc.id,
                          namaSesi: namaSesi,
                          statusBaru: isTerbuka ? 'ditutup' : 'terbuka',
                        ),
                        child: Text(isTerbuka ? 'Tutup Sesi' : 'Buka Sesi'),
                      ),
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
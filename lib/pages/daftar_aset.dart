import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../pages/helper.dart';
import '../pages/detail_aset.dart';

class HalamanDaftarAset extends StatefulWidget {
  const HalamanDaftarAset({super.key});

  @override
  State<HalamanDaftarAset> createState() => _HalamanDaftarAsetState();
}

class _HalamanDaftarAsetState extends State<HalamanDaftarAset> {
  String pencarian = '';

  int _ambilNomorKode(String kode) {
    final match = RegExp(r'(\d+)$').firstMatch(kode.trim());
    final digits =
        match?.group(1) ?? kode.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 999999999;
  }

  String _duaNomorBelakang(String kode) {
    final match = RegExp(r'(\d+)$').firstMatch(kode.trim());
    final digits =
        match?.group(1) ?? kode.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '00';
    final padded = digits.padLeft(2, '0');
    return padded.substring(padded.length - 2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Aset'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari kode, nama, kategori, atau lokasi...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  pencarian = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db.collection('barang').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Gagal memuat data aset:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final docs = snapshot.data!.docs;

                final hasil = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final statusAset =
                      data['status_aset']?.toString().toLowerCase().trim() ?? '';
                  if (statusAset == 'dihapus') {
                    return false;
                  }

                  final teks = [
                    data['kode_aset'],
                    data['nama_barang'],
                    data['kategori'],
                    data['lokasi'],
                    data['merk'],
                  ]
                      .map((e) => e?.toString() ?? '')
                      .join(' ')
                      .toLowerCase();

                  return teks.contains(pencarian);
                }).toList();

                hasil.sort((a, b) {
                  final dataA = a.data() as Map<String, dynamic>;
                  final dataB = b.data() as Map<String, dynamic>;
                  final kodeA = dataA['kode_aset']?.toString() ?? a.id;
                  final kodeB = dataB['kode_aset']?.toString() ?? b.id;
                  return _ambilNomorKode(kodeA).compareTo(_ambilNomorKode(kodeB));
                });

                if (hasil.isEmpty) {
                  return const Center(
                    child: Text(
                      'Data aset tidak ditemukan.',
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemCount: hasil.length,
                  itemBuilder: (context, index) {
                    final doc = hasil[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final kode = data['kode_aset']?.toString() ?? doc.id;
                    final nama = data['nama_barang']?.toString() ?? '-';
                    final lokasi = data['lokasi']?.toString() ?? '-';
                    final kondisi = data['kondisi']?.toString() ?? '-';

                    final duaDigitBelakang = _duaNomorBelakang(kode);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(duaDigitBelakang),
                        ),
                        title: Text(
                          nama,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '$kode\n$lokasi • $kondisi',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HalamanDetailAset(
                                kodeAset: kode,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
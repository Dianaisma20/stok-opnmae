import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'helper.dart';
import 'tambah_pengguna.dart';

class HalamanDaftarPengguna extends StatelessWidget {
  final String pengguna;
  final String peranSaatIni;

  const HalamanDaftarPengguna({
    super.key,
    required this.pengguna,
    required this.peranSaatIni,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HalamanTambahPengguna(
              pengguna: pengguna,
              peranSaatIni: peranSaatIni,
            ),
          ),
        ),
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah pengguna'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: db.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) => '${a.data()['nama'] ?? ''}'
                .toLowerCase()
                .compareTo('${b.data()['nama'] ?? ''}'.toLowerCase()));
          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada pengguna.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data();
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text('${d['nama'] ?? '-'}'),
                  subtitle: Text('${d['email'] ?? '-'}'),
                  trailing: Text('${d['role'] ?? '-'}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
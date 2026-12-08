import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../pages/halaman_login.dart';
final FirebaseFirestore db = FirebaseFirestore.instance;

void pesan(BuildContext context, String isi) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(isi),
      behavior: SnackBarBehavior.floating,
    ),
  );

}

Future<void> logout(BuildContext context) async {
  await FirebaseAuth.instance.signOut();
  await SesiPengguna.hapus();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const HalamanLogin()),
    (route) => false,
  );
}

String tanggalSekarang() {
  final now = DateTime.now();

  return '${now.day.toString().padLeft(2, '0')}/'
      '${now.month.toString().padLeft(2, '0')}/'
      '${now.year}';
}

String waktuSekarang() {
  final now = DateTime.now();

  return '${now.day.toString().padLeft(2, '0')}/'
      '${now.month.toString().padLeft(2, '0')}/'
      '${now.year} '
      '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}';
}

Widget tombolUtama({
  required String teks,
  required VoidCallback? aksi,
  IconData ikon = Icons.save,
}) {
  return SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton.icon(
      onPressed: aksi,
      icon: Icon(ikon),
      label: Text(teks),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xff1565c0),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}

Widget kartuMenu({
  required String judul,
  required String deskripsi,
  required IconData ikon,
  required Color warna,
  required VoidCallback aksi,
}) {
  return Card(
    elevation: 1,
    margin: const EdgeInsets.only(bottom: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.all(16),
      leading: CircleAvatar(
        radius: 25,
        backgroundColor: warna.withOpacity(0.12),
        child: Icon(
          ikon,
          color: warna,
          size: 27,
        ),
      ),
      title: Text(
        judul,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(deskripsi),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
      ),
      onTap: aksi,
    ),
  );
}

Widget kartuStatistik({
  required String judul,
  required String nilai,
  required IconData ikon,
  required Color warna,
}) {
  return Card(
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: warna.withOpacity(0.12),
            child: Icon(
              ikon,
              color: warna,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  nilai,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> catatAudit({
  required String aksi,
  required String kodeAset,
  required String namaAset,
  required String pengguna,
  String keterangan = '',
}) async {
  await db.collection('audit_trail').add({
    'aksi': aksi,
    'kode_aset': kodeAset,
    'nama_aset': namaAset,
    'pengguna': pengguna,
    'keterangan': keterangan,
    'waktu': FieldValue.serverTimestamp(),
  });
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../pages/helper.dart';

class LayananPengguna {
  static Future<void> tambah({
    required String nama,
    required String email,
    required String password,
    required String role,
    required String dibuatOleh,
  }) async {
    final emailBersih = email.trim().toLowerCase();

    // Cek apakah email sudah terdaftar di koleksi 'users'
    final cekEmail = await db
        .collection('users')
        .where('email', isEqualTo: emailBersih)
        .limit(1)
        .get();

    if (cekEmail.docs.isNotEmpty) {
      throw Exception('Email sudah terdaftar.');
    }

    // Buat username otomatis dari bagian depan email
    final usernameOtomatis = emailBersih.contains('@')
        ? emailBersih.split('@').first
        : nama.trim().toLowerCase().replaceAll(' ', '');

    // Simpan ke koleksi 'users' sesuai struktur dokumen Firestore
    final appKedua = await Firebase.initializeApp(
  name: 'akun-${DateTime.now().millisecondsSinceEpoch}',
  options: Firebase.app().options,
);
try {
  final auth = FirebaseAuth.instanceFor(app: appKedua);
  final cred = await auth.createUserWithEmailAndPassword(
    email: emailBersih, password: password.trim());
  await db.collection('users').doc(cred.user!.uid).set({
    'created_at': FieldValue.serverTimestamp(),
    'email': emailBersih,
    'nama': nama.trim(),
    'role': role,
    'status': 'aktif',
    'username': usernameOtomatis,
    'dibuat_oleh': dibuatOleh,
  });
  await auth.signOut();
} finally {
  await appKedua.delete();
}

    // Catat aktivitas penambahan pengguna ke audit_trail
    await catatAudit(
      aksi: 'MENAMBAH PENGGUNA',
      kodeAset: '-',
      namaAset: '${nama.trim()} ($role)',
      pengguna: dibuatOleh,
      keterangan: 'Menambahkan akun $emailBersih dengan peran $role',
    );
  }
}
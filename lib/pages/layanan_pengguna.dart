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

    // Aplikasi Firebase kedua, supaya admin tidak ikut ter-logout
    // saat akun baru dibuat.
    final app = await Firebase.initializeApp(
      name: 'akun-${DateTime.now().microsecondsSinceEpoch}',
      options: Firebase.app().options,
    );
    try {
      final auth = FirebaseAuth.instanceFor(app: app);
      final cred = await auth.createUserWithEmailAndPassword(
        email: emailBersih,
        password: password.trim(),
      );
      try {
        // ID dokumen = UID. Password tidak disimpan di Firestore.
        await db.collection('users').doc(cred.user!.uid).set({
          'created_at': FieldValue.serverTimestamp(),
          'email': emailBersih,
          'nama': nama.trim(),
          'role': role,
          'status': 'aktif',
          'username': usernameOtomatis,
          'dibuat_oleh': dibuatOleh,
        });
      } catch (_) {
        // Batalkan akun login jika data pengguna gagal disimpan.
        await cred.user!.delete();
        rethrow;
      }
      await auth.signOut();
    } finally {
      await app.delete();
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
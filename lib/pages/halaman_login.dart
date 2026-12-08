import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;
import 'dashboard_admin.dart';
import 'dashboard_pegawai.dart';
import 'dashboard_pimpinan.dart';
import 'helper.dart';

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  bool loading = false;
  bool sembunyikanPassword = true;

  void _simpanSesiWeb({
    required String email,
    required String nama,
    required String role,
  }) {
    if (!kIsWeb) return;

    web.window.localStorage.setItem('sesi_email', email);
    web.window.localStorage.setItem('sesi_nama', nama);
    web.window.localStorage.setItem('sesi_role', role);

    web.document.cookie =
        'sesi_email=${Uri.encodeComponent(email)}; path=/; max-age=86400; SameSite=Lax';
    web.document.cookie =
        'sesi_nama=${Uri.encodeComponent(nama)}; path=/; max-age=86400; SameSite=Lax';
    web.document.cookie =
        'sesi_role=${Uri.encodeComponent(role)}; path=/; max-age=86400; SameSite=Lax';
  }

  Widget _tujuanDashboard({
    required String nama,
    required String email,
    required String role,
  }) {
    if (role == 'admin' || role == 'owner') {
      return HalamanAdmin(nama: nama, email: email);
    }
    if (role == 'pegawai' || role == 'petugas') {
      return HalamanPegawai(nama: nama, email: email);
    }
    return HalamanPimpinan(nama: nama, email: email);
  }

  Future<void> login() async {
    final email = emailCtrl.text.trim().toLowerCase();
    final password = passwordCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      pesan(context, 'Email dan password harus diisi.');
      return;
    }

    setState(() => loading = true);

    try {
      final cred = await FirebaseAuth.instance
    .signInWithEmailAndPassword(email: email, password: password);
final doc = await db.collection('users').doc(cred.user!.uid).get();
if (!doc.exists) {
  await FirebaseAuth.instance.signOut();
  if (!mounted) return;
  pesan(context, 'Data pengguna tidak ditemukan.');
  return;
}
final data = doc.data()!;
      final nama = data['nama']?.toString() ?? 'Pengguna';
      final role = data['role']?.toString().toLowerCase().trim() ?? '';

      final roleValid = role == 'admin' ||
          role == 'owner' ||
          role == 'pegawai' ||
          role == 'petugas' ||
          role == 'pimpinan' ||
          role == 'kadin';

      if (!roleValid) {
        if (!mounted) return;
        pesan(context, 'Role akun tidak dikenali.');
        return;
      }

      _simpanSesiWeb(
        email: email,
        nama: nama,
        role: role,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => _tujuanDashboard(
            nama: nama,
            email: email,
            role: role,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      pesan(context, 'Login gagal: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 450,
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.inventory_2,
                  size: 85,
                  color: Color(0xff1565c0),
                ),
                const SizedBox(height: 15),
                const Text(
                  'DISKOMINFO INVENTARIS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Sistem Informasi Inventarisasi Aset',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordCtrl,
                  obscureText: sembunyikanPassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        sembunyikanPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          sembunyikanPassword = !sembunyikanPassword;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                tombolUtama(
                  teks: loading ? 'Memproses...' : 'LOGIN',
                  ikon: Icons.login,
                  aksi: loading ? null : login,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
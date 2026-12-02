
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../firebase_options.dart';
import '../pages/dashboard_admin.dart';
import 'dashboard_pegawai.dart';
import 'dashboard_pimpinan.dart';

import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:excel/excel.dart' as excel_pkg;

import '../pages/halaman_login.dart';
import '../pages/fitur_laporan.dart';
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

  Future<void> login() async {
    final email = emailCtrl.text.trim().toLowerCase();
    final password = passwordCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      pesan(context, 'Email dan password harus diisi.');
      return;
    }

    setState(() => loading = true);

    try {
      final hasil = await db
          .collection('users')
          .where('email', isEqualTo: email)
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (hasil.docs.isEmpty) {
        pesan(context, 'Email atau password salah.');
        return;
      }

      final data = hasil.docs.first.data();

      final nama =
          data['nama']?.toString() ?? 'Pengguna';

      final role =
          data['role']?.toString().toLowerCase() ?? '';

      if (!mounted) return;

      if (role == 'admin' || role == 'owner') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HalamanDashboardAdmin(
              nama: nama,
              email: email,
            ),
          ),
        );
      } else if (role == 'pegawai' || role == 'petugas') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HalamanDashboardPegawai(
              nama: nama,
              email: email,
            ),
          ),
        );
      } else if (role == 'pimpinan' || role == 'kadin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HalamanDashboardPimpinan(
              nama: nama,
              email: email,
            ),
          ),
        );
      } else {
        pesan(context, 'Role akun tidak dikenali.');
      }
    } catch (e) {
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
                          sembunyikanPassword =
                              !sembunyikanPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                tombolUtama(
                  teks: loading
                      ? 'Memproses...'
                      : 'LOGIN',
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
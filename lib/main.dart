import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'platform/web_helper.dart';
import 'firebase_options.dart';
import 'pages/dashboard_admin.dart';
import 'pages/dashboard_pegawai.dart';
import 'pages/dashboard_pimpinan.dart';
import 'pages/halaman_login.dart';

class SesiPengguna {
  static const String _kEmail = 'sesi_email';
  static const String _kNama = 'sesi_nama';
  static const String _kRole = 'sesi_role';

  static Map? _sesiMemori;

  static void _tulisCookie(String key, String value) {
    if (!kIsWeb) return;
    final encoded = Uri.encodeComponent(value);
    tulisCookieMentah('$key=$encoded; path=/; max-age=86400; SameSite=Lax');
  }

  static String? _bacaCookie(String key) {
    if (!kIsWeb) return null;
    final raw = semuaCookie();
    if (raw.isEmpty) return null;
    for (final part in raw.split(';')) {
      final trimmed = part.trim();
      final prefix = '$key=';
      if (trimmed.startsWith(prefix)) {
        return Uri.decodeComponent(trimmed.substring(prefix.length));
      }
    }
    return null;
  }

  static void _hapusCookie(String key) {
    if (!kIsWeb) return;
    tulisCookieMentah('$key=; path=/; max-age=0; SameSite=Lax');
  }

  static Future<void> simpan({
    required String email,
    required String nama,
    required String role,
  }) async {
    _sesiMemori = {
      'email': email,
      'nama': nama,
      'role': role,
    };
    if (kIsWeb) {
      simpanLokal(_kEmail, email);
      simpanLokal(_kNama, nama);
      simpanLokal(_kRole, role);

      _tulisCookie(_kEmail, email);
      _tulisCookie(_kNama, nama);
      _tulisCookie(_kRole, role);
    }
  }

  static Future ambil() async {
    if (kIsWeb) {
      var email = bacaLokal(_kEmail);
      var role = bacaLokal(_kRole);
      var nama = bacaLokal(_kNama);

      email ??= _bacaCookie(_kEmail);
      role ??= _bacaCookie(_kRole);
      nama ??= _bacaCookie(_kNama);

      if (email == null || email.isEmpty || role == null || role.isEmpty) {
        return null;
      }

      simpanLokal(_kEmail, email);
      simpanLokal(_kRole, role);
      if (nama != null && nama.isNotEmpty) {
        simpanLokal(_kNama, nama);
      }

      return {
        'email': email,
        'nama': (nama == null || nama.isEmpty) ? 'Pengguna' : nama,
        'role': role,
      };
    }
    return _sesiMemori;
  }

  static Future<void> hapus() async {
    _sesiMemori = null;
    if (kIsWeb) {
      hapusLokal(_kEmail);
      hapusLokal(_kNama);
      hapusLokal(_kRole);

      _hapusCookie(_kEmail);
      _hapusCookie(_kNama);
      _hapusCookie(_kRole);
    }
  }
}

Widget halamanSesuaiRole({
  required String nama,
  required String email,
  required String role,
}) {
  final r = role.toLowerCase().trim();
  if (r == 'admin' || r == 'owner') {
    return HalamanAdmin(nama: nama, email: email);
  }
  if (r == 'pegawai' || r == 'petugas') {
    return HalamanPegawai(nama: nama, email: email);
  }
  if (r == 'pimpinan' || r == 'kadin') {
    return HalamanPimpinan(nama: nama, email: email);
  }
  return const HalamanLogin();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseFirestore.instance;

  runApp(const AplikasiInventaris());
}

class AplikasiInventaris extends StatelessWidget {
  const AplikasiInventaris({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DISKOMINFO INVENTARIS',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff1565c0),
        ),
        scaffoldBackgroundColor: const Color(0xfff5f7fb),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xff1565c0),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xffdbe2ea)),
          ),
        ),
      ),
      home: const GerbangSesi(),
    );
  }
}

class GerbangSesi extends StatelessWidget {
  const GerbangSesi({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: SesiPengguna.ambil(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final sesi = snapshot.data;
        if (sesi == null) {
          return const HalamanLogin();
        }

        return halamanSesuaiRole(
          nama: sesi['nama'].toString(),
          email: sesi['email'].toString(),
          role: sesi['role'].toString(),
        );
      },
    );
  }
}
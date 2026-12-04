import 'dart:math';
import 'package:flutter/material.dart';
import 'layanan_pengguna.dart';

class HalamanTambahPengguna extends StatefulWidget {
  final String pengguna; // nama admin yang login
  final String peranSaatIni; // role akun yang sedang login

  const HalamanTambahPengguna({
    super.key,
    required this.pengguna,
    required this.peranSaatIni,
  });

  @override
  State<HalamanTambahPengguna> createState() => _HalamanTambahPenggunaState();
}

class _HalamanTambahPenggunaState extends State<HalamanTambahPengguna> {
  // ---------- field ----------
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();
  final _konfirmasiC = TextEditingController();

  String _role = 'petugas';
  bool _sembunyikanPassword = true;
  bool _loading = false;

  // Sesuaikan daftar role dengan sistem Anda
  final List<Map<String, String>> _daftarRole = const [
    {'nilai': 'admin', 'label': 'Admin'},
    {'nilai': 'petugas', 'label': 'Petugas'},
  ];

  bool get _isAdmin => widget.peranSaatIni == 'admin';

  // ---------- lifecycle ----------
  @override
  void dispose() {
    _namaC.dispose();
    _emailC.dispose();
    _passwordC.dispose();
    _konfirmasiC.dispose();
    super.dispose();
  }

  // ---------- logika ----------
  void _buatPasswordAcak() {
    const karakter =
        'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#\$%';
    final r = Random.secure();
    final pw =
        List.generate(12, (_) => karakter[r.nextInt(karakter.length)]).join();
    setState(() {
      _passwordC.text = pw;
      _konfirmasiC.text = pw;
      _sembunyikanPassword = false; // tampilkan agar admin bisa mencatat
    });
  }

  Future<void> _simpan() async {
    if (!_isAdmin) return; // pengaman tambahan
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await LayananPengguna.tambah(
        nama: _namaC.text.trim(),
        email: _emailC.text.trim(),
        password: _passwordC.text,
        role: _role,
        dibuatOleh: widget.pengguna,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengguna berhasil ditambahkan')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambah pengguna: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---------- tampilan ----------
  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tambah Pengguna')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Akses ditolak. Hanya admin yang dapat menambah pengguna.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pengguna')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'Email dan password ditentukan oleh admin, lalu diberikan kepada pengguna.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _namaC,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _emailC,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                final valid =
                    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                return valid ? null : 'Format email tidak valid';
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _passwordC,
              obscureText: _sembunyikanPassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_sembunyikanPassword
                      ? Icons.visibility_off
                      : Icons.visibility),
                  onPressed: () => setState(
                      () => _sembunyikanPassword = !_sembunyikanPassword),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password wajib diisi';
                if (v.length < 6) return 'Password minimal 6 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _konfirmasiC,
              obscureText: _sembunyikanPassword,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi Password',
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v != _passwordC.text
                  ? 'Konfirmasi password tidak sama'
                  : null,
            ),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _buatPasswordAcak,
                icon: const Icon(Icons.autorenew),
                label: const Text('Buat password acak'),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _role,
              decoration: const InputDecoration(
                labelText: 'Peran (Role)',
                prefixIcon: Icon(Icons.badge),
                border: OutlineInputBorder(),
              ),
              items: _daftarRole
                  .map((r) => DropdownMenuItem(
                        value: r['nilai'],
                        child: Text(r['label']!),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _role = v!),
            ),
            const SizedBox(height: 24),

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _simpan,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(_loading ? 'Menyimpan...' : 'Simpan Pengguna'),
              ),
            ),
          ],
        ),
      ),
    );
  } // <- menutup build
} // <- menutup class
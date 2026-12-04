class LayananPengguna {
  /// Dipanggil oleh halaman Tambah Pengguna.
  /// Saat ini masih simulasi (belum terhubung ke backend).
  /// Tim backend cukup mengganti isi fungsi ini dengan
  /// pemanggilan Cloud Function / API Firebase.
  /// Lempar Exception jika gagal, agar halaman menampilkan pesan error.
  static Future<void> tambah({
    required String nama,
    required String email,
    required String password,
    required String role,
    required String dibuatOleh,
  }) async {
    // TODO (backend): ganti dengan pemanggilan sungguhan.
    await Future.delayed(const Duration(seconds: 1));
  }
}
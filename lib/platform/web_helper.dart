// Memilih berkas sesuai platform: web memakai versi web,
// Android/iOS memakai versi kosong (stub).
export 'web_helper_stub.dart'
    if (dart.library.js_interop) 'web_helper_web.dart';

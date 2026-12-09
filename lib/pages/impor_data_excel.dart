import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart' as excel_pkg;
import '../pages/helper.dart';

class HalamanImporData extends StatefulWidget {
  final String pengguna;

  const HalamanImporData({
    super.key,
    required this.pengguna,
  });

  @override
  State<HalamanImporData> createState() =>
      _HalamanImporDataState();
}

class _HalamanImporDataState
    extends State<HalamanImporData> {
  bool loading = false;

  bool _adaSesiTerbuka(List docs) {
    for (final doc in docs) {
      final raw = doc.data();
      if (raw is Map) {
        final status =
            (raw['status'] ?? '').toString().toLowerCase().trim();
        if (status == 'terbuka' || status == 'berlangsung') {
          return true;
        }
      }
    }
    return false;
  }

  Future<bool> _cekSesiAktifSekali() async {
    final snap = await db.collection('inventarisasi').get();
    return _adaSesiTerbuka(snap.docs);
  }

  String _ambilTeksSpan(excel_pkg.TextSpan span) {
    final buffer = StringBuffer();

    if (span.text != null) {
      buffer.write(span.text);
    }

    if (span.children != null) {
      for (final child in span.children!) {
        buffer.write(_ambilTeksSpan(child));
      }
    }

    return buffer.toString();
  }

  String nilaiCell(dynamic cell) {
    if (cell == null || cell.value == null) {
      return '';
    }

    final value = cell.value;

    if (value is excel_pkg.TextCellValue) {
      return _ambilTeksSpan(value.value).trim();
    }

    if (value is excel_pkg.IntCellValue) {
      return value.value.toString();
    }

    if (value is excel_pkg.DoubleCellValue) {
      return value.value.toString();
    }

    if (value is excel_pkg.BoolCellValue) {
      return value.value.toString();
    }

    if (value is excel_pkg.DateCellValue) {
      return value.asDateTimeLocal().toString();
    }

    if (value is excel_pkg.DateTimeCellValue) {
      return value.asDateTimeLocal().toString();
    }

    if (value is excel_pkg.TimeCellValue) {
      return value.toString();
    }

    if (value is excel_pkg.FormulaCellValue) {
      return value.toString();
    }

    return value.toString().trim();
  }

  Future<void> pilihFile() async {
    final sesiAktif = await _cekSesiAktifSekali();
    if (!sesiAktif) {
      if (!mounted) return;
      pesan(
        context,
        'Sesi inventarisasi belum dibuka. Impor data aset dikunci.',
      );
      return;
    }

    try {
      final hasil = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
        allowMultiple: false,
      );

      if (hasil == null || hasil.files.isEmpty) {
        return;
      }

      final file = hasil.files.single;

      if (file.bytes == null) {
        if (mounted) {
          pesan(
            context,
            'File Excel tidak dapat dibaca oleh aplikasi.',
          );
        }
        return;
      }

      setState(() => loading = true);

      await prosesExcel(file.bytes!);

      if (mounted) {
        pesan(
          context,
          'Data Excel berhasil diimpor ke database.',
        );
      }
    } catch (e) {
      if (mounted) {
        pesan(
          context,
          'Gagal mengimpor Excel: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> prosesExcel(List<int> bytes) async {
    final sesiAktif = await _cekSesiAktifSekali();
    if (!sesiAktif) {
      throw Exception('Sesi inventarisasi belum dibuka.');
    }

    final excel = excel_pkg.Excel.decodeBytes(bytes);

    if (excel.tables.isEmpty) {
      throw Exception('File Excel tidak memiliki sheet.');
    }

    final namaSheet = excel.tables.keys.first;
    final sheet = excel.tables[namaSheet];

    if (sheet == null || sheet.rows.isEmpty) {
      throw Exception('Sheet Excel tidak memiliki data.');
    }

    final headerRow = sheet.rows.first;
    final header = headerRow.map(nilaiCell).toList();

    const headerWajib = [
      'No',
      'Kode Aset',
      'Register Aset',
      'Nama Aset',
      'Kategori',
      'Merek',
      'Model',
      'Serial Number',
      'Tahun Perolehan',
      'Kondisi',
      'Nomor BAST',
      'Tanggal BAST',
      'Lokasi',
      'Koordinat',
      'Status',
      'Keterangan',
    ];

    if (header.length < headerWajib.length) {
      throw Exception(
        'Format kolom Excel tidak sesuai. Gunakan file Master Aset.',
      );
    }

    for (int i = 0; i < headerWajib.length; i++) {
      if (header[i].trim() != headerWajib[i]) {
        throw Exception(
          'Kolom ke-${i + 1} harus "${headerWajib[i]}". '
          'Kolom yang ditemukan: "${header[i]}".',
        );
      }
    }

    int berhasil = 0;
    int dilewati = 0;

    for (int i = 1; i < sheet.rows.length; i++) {
      final row = sheet.rows[i];

      String ambil(int index) {
        if (index < 0 || index >= row.length) {
          return '';
        }
        return nilaiCell(row[index]);
      }

      final no = ambil(0);
      final kodeAset = ambil(1);
      final registerAset = ambil(2);
      final namaAset = ambil(3);
      final kategori = ambil(4);
      final merek = ambil(5);
      final model = ambil(6);
      final serialNumber = ambil(7);
      final tahunPerolehan = ambil(8);
      final kondisi = ambil(9);
      final nomorBast = ambil(10);
      final tanggalBast = ambil(11);
      final lokasi = ambil(12);
      final koordinat = ambil(13);
      final status = ambil(14);
      final keterangan = ambil(15);

      if (kodeAset.isEmpty && namaAset.isEmpty) {
        dilewati++;
        continue;
      }

      if (kodeAset.isEmpty) {
        dilewati++;
        continue;
      }

      await db.collection('barang').doc(kodeAset).set({
        'no': no,
        'kode_aset': kodeAset,
        'register_aset': registerAset,
        'nama_barang': namaAset,
        'kategori': kategori,
        'merk': merek,
        'tipe': model,
        'serial_number': serialNumber,
        'tahun_perolehan': tahunPerolehan,
        'kondisi': kondisi.isEmpty ? 'Baik' : kondisi,
        'nomor_bast': nomorBast,
        'tanggal_bast': tanggalBast,
        'lokasi': lokasi,
        'koordinat': koordinat,
        'status_aset': status.isEmpty ? 'Aktif' : status,
        'keterangan': keterangan,
        'updated_at': FieldValue.serverTimestamp(),
        'imported_by': widget.pengguna,
      });

      berhasil++;
    }

    await catatAudit(
      aksi: 'IMPOR DATA EXCEL',
      kodeAset: '-',
      namaAset: '-',
      pengguna: widget.pengguna,
      keterangan:
          '$berhasil data aset berhasil diimpor. $dilewati data dilewati.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impor Data Aset'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('inventarisasi').snapshots(),
        builder: (context, snapshot) {
          final sesiTerbuka =
              _adaSesiTerbuka(snapshot.data?.docs ?? []);

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: sesiTerbuka
                      ? Colors.green.withOpacity(0.1)
                      : Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  sesiTerbuka
                      ? 'Sesi inventarisasi sedang dibuka. Anda dapat mengimpor data aset.'
                      : 'Sesi inventarisasi belum dibuka. Siapapun tidak dapat mengimpor/menambah aset.',
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.table_view,
                      color: Colors.orange,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Format Excel yang digunakan:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'No | Kode Aset | Register Aset | Nama Aset | '
                      'Kategori | Merek | Model | Serial Number | '
                      'Tahun Perolehan | Kondisi | Nomor BAST | '
                      'Tanggal BAST | Lokasi | Koordinat | Status | Keterangan',
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Pilih file Master Aset (.xlsx). Semua baris data akan '
                      'dimasukkan ke collection barang di Firestore.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              tombolUtama(
                teks: loading
                    ? 'Mengimpor Excel...'
                    : sesiTerbuka
                        ? 'Pilih File Excel'
                        : 'Sesi Belum Dibuka',
                ikon: sesiTerbuka ? Icons.upload_file : Icons.lock,
                aksi: (!sesiTerbuka || loading) ? null : pilihFile,
              ),
              const SizedBox(height: 20),
              const Text(
                'Catatan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Jangan mengubah nama 16 kolom pada baris pertama Excel. '
                'Isi data pada baris di bawahnya, lalu impor file tersebut.',
              ),
            ],
          );
        },
      ),
    );
  }
}
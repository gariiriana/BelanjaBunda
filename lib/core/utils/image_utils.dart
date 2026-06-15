import 'dart:convert';
import 'dart:io';

class ImageUtils {
  /// Mengubah [File] gambar menjadi String Base64.
  /// Memiliki pengecekan ukuran file untuk mencegah error Firestore (limit 1MB per dokumen).
  ///
  /// Anda dapat membatasi ukuran maksimal (default 800 KB untuk menyisakan ruang data lain dalam dokumen).
  static Future<String> fileToBase64(File file, {int maxBytes = 800000}) async {
    final bytes = await file.readAsBytes();
    
    if (bytes.length > maxBytes) {
      final double mbSize = bytes.length / (1024 * 1024);
      throw Exception(
        'Ukuran file terlalu besar (${mbSize.toStringAsFixed(2)} MB). '
        'Batas penyimpanan Base64 langsung di Firestore adalah 1 MB (Disarankan < 800 KB) agar dokumen tidak ditolak oleh Firestore.'
      );
    }
    
    return base64Encode(bytes);
  }

  /// Menghitung estimasi ukuran file dari String Base64.
  static double getBase64SizeInMB(String base64String) {
    final int bytes = (base64String.length * 3 / 4).round();
    return bytes / (1024 * 1024);
  }
}

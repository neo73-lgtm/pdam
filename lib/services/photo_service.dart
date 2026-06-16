import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../config/app_config.dart';

class PhotoService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<String?> compressAndUpload(String photoPath) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'payment_$timestamp.webp';

      final Uint8List? compressedBytes = await FlutterImageCompress.compressWithFile(
        photoPath,
        format: CompressFormat.webp,
        quality: 80,
      );

      if (compressedBytes == null) return null;

      await _client.storage.from(AppConfig.storageBucket).uploadBinary(
        fileName,
        compressedBytes,
        fileOptions: const FileOptions(contentType: 'image/webp'),
      );

      final publicUrl = _client.storage.from(AppConfig.storageBucket).getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      return null;
    }
  }
}

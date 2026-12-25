import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants/app_constants.dart';

/// Servicio de compresión local de imágenes antes de subirlas a Supabase Storage.
/// Reduce el consumo de datos móviles y el espacio de almacenamiento.
class ImageCompressionService {
  ImageCompressionService._();

  static Future<File> compressImage(File sourceFile) async {
    if (kIsWeb) return sourceFile;

    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/mipromo_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
        sourceFile.absolute.path,
        targetPath,
        minWidth: AppConstants.maxImageDimension,
        minHeight: AppConstants.maxImageDimension,
        quality: AppConstants.imageCompressQuality,
        format: CompressFormat.jpeg,
      );

      if (compressed != null) {
        return File(compressed.path);
      }
      return sourceFile;
    } catch (_) {
      // Fallback seguro si el dispositivo/emulador no soporta compresión nativa
      return sourceFile;
    }
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/ports/gateways.dart';
import '../core/ports/stores.dart';

class GalGallerySink implements GallerySink {
  const GalGallerySink();

  @override
  Future<void> saveJpeg(Uint8List jpeg) async {
    try {
      if (!await Gal.requestPermission()) {
        throw const GalleryException(GalleryFailure.denied);
      }
      final time = DateTime.now().millisecondsSinceEpoch;
      await Gal.putImageBytes(jpeg, name: 'yapwheel_$time');
    } on GalException catch (error) {
      throw GalleryException(switch (error.type) {
        GalExceptionType.permissionDenied => GalleryFailure.denied,
        GalExceptionType.notEnoughSpace => GalleryFailure.full,
        _ => GalleryFailure.other,
      });
    }
  }
}

/// Offers all files: many Android file managers do not know the WAV type and
/// would grey the files out. The importer checks the content anyway.
class SystemFilePicker implements FilePickerGateway {
  const SystemFilePicker();

  @override
  Future<PickedFile?> pickSound() async {
    try {
      final file = await FilePicker.pickFile();
      if (file == null) return null;
      return PickedFile(
        name: file.name,
        // Unknown sizes are checked after reading.
        size: await file.length() ?? 0,
        read: file.readAsBytes,
      );
    } on PlatformException catch (error) {
      throw StorageException(detail: '$error');
    }
  }
}

class SystemShare implements ShareGateway {
  const SystemShare();

  @override
  Future<bool> shareText(String text, {required String subject}) async {
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: text, subject: subject),
      );
      return result.status != ShareResultStatus.unavailable;
    } on PlatformException {
      return false;
    }
  }
}

class BrowserUrlOpener implements UrlOpener {
  const BrowserUrlOpener();

  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}

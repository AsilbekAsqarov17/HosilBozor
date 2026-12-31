import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Takes or chooses photos. They are made smaller on the phone, so that they upload on a slow connection.
abstract final class PhotoPicker {
  static const _longest = 1600.0;
  static const _quality = 80;

  static final _picker = ImagePicker();

  /// Null if the person changed their mind. Throws a [PlatformException] if the phone has no camera to use.
  static Future<Uint8List?> take() async {
    final photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: _longest,
        maxHeight: _longest,
        imageQuality: _quality,
        requestFullMetadata: false);
    return photo?.readAsBytes();
  }

  static Future<List<Uint8List>> choose({required int most}) async {
    // The phone's own picker does not accept a limit of one.
    final photos = most == 1
        ? [
            ?await _picker.pickImage(
                source: ImageSource.gallery,
                maxWidth: _longest,
                maxHeight: _longest,
                imageQuality: _quality,
                requestFullMetadata: false),
          ]
        : await _picker.pickMultiImage(
            maxWidth: _longest,
            maxHeight: _longest,
            imageQuality: _quality,
            limit: most,
            requestFullMetadata: false);
    // Some older phones ignore the limit.
    return [for (final photo in photos.take(most)) await photo.readAsBytes()];
  }

  /// Android may close the app while the camera is open, and keeps the photo for the next start.
  static Future<List<Uint8List>> lost() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return const [];
    try {
      final answer = await _picker.retrieveLostData();
      return [for (final photo in answer.files ?? const <XFile>[]) await photo.readAsBytes()];
    } on Exception {
      return const [];
    }
  }
}

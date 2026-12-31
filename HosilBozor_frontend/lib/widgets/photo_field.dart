import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/photo_picker.dart';
import '../theme.dart';
import 'common.dart';

/// A photo in the form: one the listing already has, or a new one that is not sent yet.
class FormPhoto {
  FormPhoto.saved(String this.id) : bytes = null;
  FormPhoto.picked(Uint8List this.bytes) : id = null;

  final String? id;
  final Uint8List? bytes;

  /// Stays the same when a photo is sent again, so that the backend adds it once.
  final key = newKey();
}

/// Shows the photos of produce, and adds or removes them. Changes nothing on the backend by itself.
class PhotoField extends StatelessWidget {
  const PhotoField(this.photos, {super.key, required this.onChanged});

  static const most = 5;

  final List<FormPhoto> photos;
  final ValueChanged<List<FormPhoto>> onChanged;

  Future<void> _add(BuildContext context) async {
    final text = context.text;
    FocusManager.instance.primaryFocus?.unfocus();
    final camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(text.takePhoto),
              onTap: () => Navigator.of(context).pop(true)),
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(text.choosePhotos),
              onTap: () => Navigator.of(context).pop(false)),
          const SizedBox(height: 12),
        ]),
      ),
    );
    if (camera == null) return;
    try {
      final picked =
          camera ? [?await PhotoPicker.take()] : await PhotoPicker.choose(most: most - photos.length);
      if (picked.isNotEmpty) onChanged([...photos, for (final bytes in picked) FormPhoto.picked(bytes)]);
    } on PlatformException {
      if (context.mounted) context.say(text.photoProblem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
      Text(text.photos, style: Hosil.label),
      Text(text.photosHelp(most), style: Hosil.small),
      if (photos.isNotEmpty)
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final (index, photo) in photos.indexed)
            _Tile(photo,
                name: text.photoOf(index + 1, photos.length),
                onRemove: () => onChanged([...photos]..remove(photo))),
        ]),
      if (photos.length < most)
        OutlinedButton.icon(
          onPressed: () => _add(context),
          icon: const Icon(Icons.add_a_photo_outlined, size: 20),
          label: Text(text.addPhoto),
        ),
    ]);
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.photo, {required this.name, required this.onRemove});

  final FormPhoto photo;
  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 100,
        child: Stack(fit: StackFit.expand, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: Hosil.leafWash,
              child: photo.bytes == null
                  ? Image.network(context.api.photo(photo.id!, small: true),
                      fit: BoxFit.cover,
                      semanticLabel: name,
                      errorBuilder: (_, _, _) => const Icon(Icons.image_outlined, color: Hosil.quiet))
                  : Image.memory(photo.bytes!,
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      semanticLabel: name,
                      errorBuilder: (_, _, _) => const Icon(Icons.image_outlined, color: Hosil.quiet)),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: onRemove,
              tooltip: '${context.text.removePhoto}: $name',
              style: IconButton.styleFrom(minimumSize: const Size.square(48)),
              icon: const DecoratedBox(
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Padding(padding: EdgeInsets.all(4), child: Icon(Icons.close, size: 18, color: Hosil.ink)),
              ),
            ),
          ),
        ]),
      );
}

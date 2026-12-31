import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';
import 'common.dart';

/// A photo of the produce. Its drawing takes the place of a photo that is missing or does not load.
class ProducePicture extends StatelessWidget {
  const ProducePicture(this.listing, {super.key, required this.size, this.photo = 0, this.large = false});

  final Listing listing;

  /// How big the drawing is.
  final double size;
  final int photo;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final drawing = ProduceDrawing(listing.categoryId, size: size);
    if (photo >= listing.photos.length) return drawing;
    return Image.network(
      context.api.photo(listing.photos[photo], small: !large),
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      gaplessPlayback: true,
      frameBuilder: (_, image, frame, _) => frame == null ? const ColoredBox(color: Hosil.leafWash) : image,
      errorBuilder: (_, _, _) => drawing,
    );
  }
}

/// A drawing for each product.
class ProduceDrawing extends StatelessWidget {
  const ProduceDrawing(this.categoryId, {super.key, required this.size});

  static bool has(String categoryId) => _drawings.containsKey(categoryId);

  final String categoryId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final art = _drawings[categoryId];
    return ExcludeSemantics(
      child: ColoredBox(
        color: art == null ? Hosil.leafWash : Color(art.tint),
        child: Center(
          child: art == null
              ? Icon(Icons.eco_outlined, size: size * .7, color: Hosil.green)
              : SvgPicture.string(art.svg, width: size, height: size),
        ),
      ),
    );
  }
}

class _Drawing {
  const _Drawing(this.tint, this.color, this.dark, this.body, this.mark, [this.leaf = '']);

  final int tint;
  final String color;
  final String dark;
  final String body;
  final String mark;
  final String leaf;

  String get svg => '<svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg"><path d="$body" fill="$color"/>'
      '<path d="$mark" fill="none" stroke="$dark" stroke-width="2" stroke-linecap="round"/>'
      '${leaf.isEmpty ? '' : '<path d="$leaf" fill="#2f7d46"/>'}</svg>';
}

const _drawings = {
  'tomato': _Drawing(0xFFFBE3DC, '#d9432b', '#a82c18', 'M32 18c13-4 23 5 23 17S45 56 32 56 9 47 9 35s10-21 23-17z',
      'M17 34c0-5 3-8 7-9', 'M32 20l-10-5 8-1 2-7 3 7 8 1-10 5 4 6-6-4-6 4z'),
  'onion': _Drawing(0xFFFBECCB, '#d18a2c', '#8f5814', 'M32 8c1 10 23 14 23 30 0 11-10 17-23 17S9 49 9 38C9 22 31 18 32 8z',
      'M32 20c-8 9-10 22-4 33M32 20c8 9 10 22 4 33'),
  'potato': _Drawing(0xFFEFE6D8, '#b98a55', '#7d5930', 'M14 24c8-13 26-12 35-3 9 10 8 25-5 31-13 5-31 2-35-9-2-7 1-13 5-19z',
      'M23 28h3M38 26h3M29 40h3M43 40h3M18 42h2'),
  'carrot': _Drawing(0xFFFDE6D0, '#e8782a', '#a94d10', 'M20 22c6-7 18-7 24 0 3 5-7 36-12 36S17 27 20 22z',
      'M24 30h7M33 38h6M28 46h5', 'M32 20c-3-4-12-6-12-14 6 0 9 4 11 8 0-5 0-9 2-12 3 4 3 8 2 12 3-4 6-7 11-7-1 8-10 9-14 13z'),
  'apple': _Drawing(0xFFFADFE0, '#bf2f3c', '#7f1a25', 'M32 22c6-5 22-5 22 11 0 12-9 24-16 24-3 0-4-1-6-1s-3 1-6 1c-7 0-16-12-16-24 0-16 16-16 22-11z',
      'M32 22c0-5 1-9 4-12M18 34c0-4 2-7 5-8', 'M36 14c2-6 8-8 13-7-1 6-7 9-13 7z'),
  'cucumber': _Drawing(0xFFE3F1DC, '#4f9a45', '#2f6b2a', 'M13 43c-5 5-2 12 5 10C34 49 49 34 54 17c1-7-6-10-11-5C35 24 25 35 13 43z',
      'M22 44h1M30 38h1M37 30h1M43 22h1M28 45h1M37 38h1M44 30h1'),
  'pepper': _Drawing(0xFFFBE3DC, '#c9302c', '#8a1a18', 'M22 20c6-4 14-4 20 0 8 3 12 9 10 17-2 9-9 19-15 19-2 0-3-1-5-1s-3 1-5 1c-6 0-13-10-15-19-2-8 2-14 10-17z',
      'M20 32c0-3 1-5 4-6M32 24v14', 'M30 21c0-5-1-8-5-11l4-3c4 3 5 8 5 14z'),
  'grape': _Drawing(0xFFEFE3F3, '#7b4a94', '#542d69', 'M20 20a7 7 0 0 1 12-3 7 7 0 0 1 12 3 7 7 0 0 1 3 12 7 7 0 0 1-6 11 7 7 0 0 1-9 14 7 7 0 0 1-9-14 7 7 0 0 1-6-11 7 7 0 0 1 3-12z',
      'M25 26c1-2 2-3 4-3M37 26c1-2 2-3 4-3M31 38c1-2 2-3 4-3', 'M31 17c0-5 1-8 4-11l3 2c-3 2-4 5-4 9z'),
  'watermelon': _Drawing(0xFFE3F1DC, '#3b8a45', '#1f5a2a', 'M32 10c14 0 24 9 24 22S46 54 32 54 8 45 8 32s10-22 24-22z',
      'M32 11c-5 12-5 30 0 42M20 14c-7 11-7 25 0 36M44 14c7 11 7 25 0 36'),
  'lemon': _Drawing(0xFFFBF3C4, '#efc52a', '#a88405', 'M6 33c5-1 5-3 8-7 8-11 28-11 36 0 3 4 3 6 8 7-5 2-5 4-8 8-8 11-28 11-36 0-3-4-3-6-8-8z',
      'M19 32c1-4 4-7 8-8'),
};

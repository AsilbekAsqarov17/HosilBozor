import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';
import 'common.dart';
import 'produce_picture.dart';

/// The photos of produce to swipe through, or its drawing when there are none.
class PhotoGallery extends StatefulWidget {
  const PhotoGallery(this.listing, {super.key});

  final Listing listing;

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  int _shown = 0;

  void _open(String url, String name) => Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true, builder: (_) => _WholePhoto(url, name)));

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final listing = widget.listing;
    final photos = listing.photos;
    if (photos.isEmpty) return SizedBox(height: 230, child: ProducePicture(listing, size: 170));
    return SizedBox(
      height: 300,
      child: Stack(fit: StackFit.expand, children: [
        PageView(
          onPageChanged: (page) => setState(() => _shown = page),
          children: [
            for (final (index, id) in photos.indexed)
              Semantics(
                button: true,
                label: text.photoOf(index + 1, photos.length),
                child: GestureDetector(
                  onTap: () => _open(context.api.photo(id), text.photoOf(index + 1, photos.length)),
                  child: ProducePicture(listing, size: 170, photo: index, large: true),
                ),
              ),
          ],
        ),
        if (photos.length > 1)
          Positioned(
            right: 12,
            bottom: 12,
            child: ExcludeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Hosil.ink, borderRadius: BorderRadius.circular(8)),
                // A listing that loads again may have fewer photos.
                child: Text('${_shown.clamp(0, photos.length - 1) + 1} / ${photos.length}',
                    style: const TextStyle(fontSize: 13, color: Colors.white)),
              ),
            ),
          ),
      ]),
    );
  }
}

/// One photo on the whole screen, to look at closely.
class _WholePhoto extends StatelessWidget {
  const _WholePhoto(this.url, this.name);

  final String url;
  final String name;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: InteractiveViewer(
          maxScale: 5,
          child: SizedBox.expand(
            child: Image.network(url,
                semanticLabel: name,
                errorBuilder: (context, _, _) => Center(
                    child: Text(context.text.noConnection, style: const TextStyle(color: Colors.white)))),
          ),
        ),
      );
}

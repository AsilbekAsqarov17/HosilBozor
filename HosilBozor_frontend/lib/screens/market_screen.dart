import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/paged_list.dart';
import '../widgets/produce_picture.dart';
import 'filter_sheets.dart';
import 'listing_screen.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _list = GlobalKey<PagedListState<Listing>>();
  final _words = TextEditingController();
  Timer? _typing;
  Search _search = const Search();

  /// The products with a drawing, for quick choices. Empty until they load.
  List<Category> _shortcuts = const [];

  @override
  void dispose() {
    _typing?.cancel();
    _words.dispose();
    super.dispose();
  }

  Future<void> _loadShortcuts() async {
    try {
      final categories = await context.api.categories();
      if (!mounted) return;
      setState(() => _shortcuts = [
            for (final group in categories.where((category) => category.parentId == null))
              for (final product in categories)
                if (product.parentId == group.id && ProduceDrawing.has(product.id)) product,
          ]);
    } on ApiProblem {
      // The product filter still works, and says what is wrong.
    }
  }

  void _change(Search search) {
    setState(() => _search = search);
    _list.currentState!.reload(clear: true);
  }

  void _typed(String words) {
    setState(() {});
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 400), () {
      if (words.trim() != _search.text) _change(_search.withText(words.trim()));
    });
  }

  void _clear() {
    _typing?.cancel();
    _words.clear();
    _change(const Search());
  }

  Future<void> _pickProduct() async {
    final List<Category> categories;
    try {
      categories = await context.api.categories();
    } on ApiProblem catch (problem) {
      if (mounted) context.say(problemText(context.text, problem));
      return;
    }
    if (!mounted) return;
    final picked = await pickProduct(context, categories, _search.category);
    if (picked != null) _change(_search.withCategory(picked.value));
  }

  Future<void> _pickRegion() async {
    final picked = await pickRegion(context, _search.region);
    if (picked != null) _change(_search.withRegion(picked.value));
  }

  Future<void> _pickPrice() async {
    final picked = await pickPrice(context, _search);
    if (picked != null) _change(picked);
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final search = _search;
    return PagedList<Listing>(
      key: _list,
      load: (page) {
        // Tries again after a start without a connection.
        if (page == 0 && _shortcuts.isEmpty) _loadShortcuts();
        return context.api.listings(_search, page: page);
      },
      idOf: (listing) => listing.id,
      row: (listing) => _ListingRow(listing, onReturn: () => _list.currentState?.reload()),
      empty: search.isEmpty
          ? Notice(text.marketEmpty)
          : Notice(text.nothingFound, action: text.clearFilters, onAction: _clear),
      top: [
        _Header(words: _words, onChanged: _typed, onClear: () {
          _words.clear();
          _typed('');
        }),
        if (_shortcuts.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final product in _shortcuts)
                _Shortcut(
                  product.name(AppScope.of(context).language),
                  picture: ProduceDrawing(product.id, size: 44),
                  on: search.category?.id == product.id,
                  onTap: () => _change(search.withCategory(search.category?.id == product.id ? null : product)),
                ),
              _Shortcut(text.otherProducts,
                  picture: const ColoredBox(
                      color: Hosil.leafWash, child: Icon(Icons.apps, size: 28, color: Hosil.green)),
                  on: false,
                  onTap: _pickProduct),
            ]),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(spacing: 8, children: [
            _Filter(search.category?.name(AppScope.of(context).language) ?? text.filterProduct,
                on: search.category != null, onTap: _pickProduct),
            _Filter(search.region == null ? text.filterRegion : text.regionName(search.region!.code),
                on: search.region != null, onTap: _pickRegion),
            _Filter(text.filterPrice, on: search.hasPrice, onTap: _pickPrice),
          ]),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.words, required this.onChanged, required this.onClear});

  final TextEditingController words;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Container(
      color: Hosil.green,
      padding: const EdgeInsets.all(20),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            const Expanded(child: Text('Hosil Bozor', style: Hosil.price)),
            Text(text.marketSlogan, style: const TextStyle(fontSize: 13)),
          ]),
          const SizedBox(height: 16),
          Semantics(header: true, child: Text(text.marketTitle, style: Hosil.title)),
          const SizedBox(height: 16),
          TextField(
            controller: words,
            onChanged: onChanged,
            textInputAction: TextInputAction.search,
            maxLength: 100,
            decoration: InputDecoration(
              counterText: '',
              hintText: text.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: words.text.isEmpty
                  ? null
                  : IconButton(onPressed: onClear, tooltip: text.clearSearch, icon: const Icon(Icons.close)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white, width: 3)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// A round picture that shows only one product, and shows everything again when pressed twice.
class _Shortcut extends StatelessWidget {
  const _Shortcut(this.name, {required this.picture, required this.on, required this.onTap});

  final String name;
  final Widget picture;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 80),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Column(spacing: 6, children: [
              Container(
                width: 64,
                height: 64,
                padding: EdgeInsets.all(on ? 3 : 0),
                decoration: BoxDecoration(shape: BoxShape.circle, color: on ? Hosil.green : null),
                child: ClipOval(child: picture),
              ),
              Text(name,
                  style: TextStyle(fontSize: 13, fontWeight: on ? FontWeight.w700 : FontWeight.w400, color: Hosil.ink)),
            ]),
          ),
        ),
      );
}

class _Filter extends StatelessWidget {
  const _Filter(this.label, {required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: on,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.fromLTRB(16, 0, 10, 0),
            shape: const StadiumBorder(),
            backgroundColor: on ? Hosil.ink : Colors.white,
            foregroundColor: on ? Colors.white : Hosil.ink,
            textStyle: const TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w600),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Text(label), const Icon(Icons.expand_more, size: 20)]),
        ),
      );
}

class _ListingRow extends StatelessWidget {
  const _ListingRow(this.listing, {required this.onReturn});

  final Listing listing;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ListingScreen(listing)));
        // An order may have changed what is left.
        onReturn();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Hosil.line))),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(dimension: 108, child: ProducePicture(listing, size: 76)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
              Text(listing.title, style: Hosil.itemTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              PricePerKg(listing.pricePerKg.text, style: Hosil.price),
              Text.rich(
                TextSpan(children: [
                  WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(Icons.verified, size: 16, color: Hosil.green, semanticLabel: text.verifiedFarm)),
                  TextSpan(text: ' ${listing.farmName}, ${text.regionName(listing.region.code)}'),
                ]),
                style: Hosil.small.copyWith(color: Hosil.ink),
              ),
              Text('${text.inStock(listing.available.text)}, ${text.fromKg(listing.minimum.text)}', style: Hosil.small),
              Text(text.harvested(context.day(listing.harvestDate)), style: Hosil.small),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// `5 500 so‘m / kg`, with the number standing out.
class PricePerKg extends StatelessWidget {
  const PricePerKg(this.price, {super.key, required this.style});

  final String price;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text.rich(
      TextSpan(text: price, style: style, children: [TextSpan(text: ' ${context.text.perKg}', style: Hosil.small.copyWith(fontWeight: FontWeight.w400))]));
}

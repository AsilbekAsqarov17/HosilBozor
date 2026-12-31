import 'package:material_ui/material_ui.dart';

import '../data/amount.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Tells "all" (a null value) apart from closing the sheet without choosing.
class Picked<T> {
  const Picked(this.value);

  final T? value;
}

Future<Picked<Category>?> pickProduct(BuildContext context, List<Category> categories, Category? now) {
  final language = AppScope.read(context).language;
  return _pick(context, now?.id, [
    (id: null, name: context.text.allProducts, value: null, inside: false),
    for (final group in categories.where((category) => category.parentId == null)) ...[
      (id: group.id, name: group.name(language), value: group, inside: false),
      for (final product in categories.where((category) => category.parentId == group.id))
        (id: product.id, name: product.name(language), value: product, inside: true),
    ],
  ]);
}

Future<Picked<Region>?> pickRegion(BuildContext context, Region? now) => _pick(context, now?.code, [
      (id: null, name: context.text.allRegions, value: null, inside: false),
      for (final region in Region.values)
        (id: region.code, name: context.text.regionName(region.code), value: region, inside: false),
    ]);

typedef _Option<T> = ({String? id, String name, T? value, bool inside});

Future<Picked<T>?> _pick<T>(BuildContext context, String? now, List<_Option<T>> options) =>
    showModalBottomSheet<Picked<T>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .8),
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.only(bottom: 20), children: [
          for (final option in options)
            ListTile(
              selected: option.id == now,
              selectedColor: Hosil.ink,
              selectedTileColor: Hosil.selectedWash,
              contentPadding: EdgeInsets.only(left: option.inside ? 36 : 20, right: 20),
              title: Text(option.name, style: option.inside ? null : Hosil.label),
              trailing: option.id == now ? const Icon(Icons.check, color: Hosil.green) : null,
              onTap: () => Navigator.of(context).pop(Picked<T>(option.value)),
            ),
        ]),
      ),
    );

Future<Search?> pickPrice(BuildContext context, Search search) => showModalBottomSheet<Search>(
    context: context, isScrollControlled: true, useSafeArea: true, builder: (_) => _PriceSheet(search));

class _PriceSheet extends StatefulWidget {
  const _PriceSheet(this.search);

  final Search search;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  late final _from = TextEditingController(text: widget.search.minPrice?.text);
  late final _to = TextEditingController(text: widget.search.maxPrice?.text);
  late Sort _sort = widget.search.sort;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  void _show() {
    var from = Amount.parse(_from.text);
    var to = Amount.parse(_to.text);
    // Someone who swaps the two prices still means the range between them.
    if (from != null && to != null && from > to) (from, to) = (to, from);
    Navigator.of(context).pop(widget.search.withPrice(from, to, _sort));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    const number = TextInputType.numberWithOptions(decimal: true);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
        TextField(controller: _from, keyboardType: number, decoration: InputDecoration(labelText: text.priceFrom)),
        TextField(controller: _to, keyboardType: number, decoration: InputDecoration(labelText: text.priceTo)),
        for (final (sort, label) in [
          (Sort.newest, text.sortNewest),
          (Sort.cheapest, text.sortCheapest),
          (Sort.mostExpensive, text.sortExpensive),
        ])
          Choice(title: label, selected: _sort == sort, onTap: () => setState(() => _sort = sort)),
        MainButton(text.showResults, onPressed: _show),
      ]),
    );
  }
}

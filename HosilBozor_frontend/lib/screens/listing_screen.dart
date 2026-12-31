import 'package:material_ui/material_ui.dart';

import '../data/amount.dart';
import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/photo_gallery.dart';
import 'checkout_screen.dart';
import 'market_screen.dart';
import 'sign_in_screen.dart';

class ListingScreen extends StatefulWidget {
  const ListingScreen(this.listing, {super.key});

  final Listing listing;

  @override
  State<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends State<ListingScreen> {
  late Listing _listing = widget.listing;
  late Amount _quantity = _listing.minimum;
  DeliveryMethod _method = DeliveryMethod.pickup;
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  /// The market list can be old, so the newest price and stock are loaded behind it.
  Future<void> _reload() async {
    try {
      final listing = await context.api.listing(_listing.id);
      if (!mounted) return;
      setState(() {
        _listing = listing;
        _quantity = listing.nearestTo(_quantity);
        _gone = !listing.canOrder;
      });
    } on ApiProblem catch (problem) {
      if (!mounted) return;
      if (problem.status == 404) {
        setState(() => _gone = true);
      } else {
        context.say(problemText(context.text, problem));
      }
    }
  }

  Future<void> _continue() async {
    if (!AppScope.read(context).signedIn && !await SignInScreen.open(context)) return;
    if (!mounted) return;
    final problem = await Navigator.of(context).push(MaterialPageRoute<String>(
        builder: (_) => CheckoutScreen(listing: _listing, quantity: _quantity, method: _method)));
    if (!mounted) return;
    if (problem != null) context.say(problem);
    _reload();
  }

  Future<void> _type() async {
    final typed = await showDialog<Amount>(context: context, builder: (_) => _QuantityDialog(_listing, _quantity));
    if (typed != null && mounted) setState(() => _quantity = _listing.nearestTo(typed));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final listing = _listing;
    return Scaffold(
      // Nothing slides under the phone's clock.
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Stack(children: [
              PhotoGallery(listing),
              Positioned(
                left: 12,
                top: 12,
                child: IconButton.filled(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: text.back,
                  style: IconButton.styleFrom(
                      backgroundColor: Colors.white, foregroundColor: Hosil.ink, minimumSize: const Size.square(48)),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(header: true, child: Text(listing.title, style: Hosil.title.copyWith(fontSize: 25))),
                const SizedBox(height: 4),
                PricePerKg(listing.pricePerKg.text, style: Hosil.price.copyWith(fontSize: 20)),
                const SizedBox(height: 20),
                if (_gone)
                  Notice(text.soldOut, action: text.backToMarket, onAction: () => Navigator.of(context).pop())
                else ...[
                  Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 14, children: [
                    Expanded(child: _Fact(text.available, text.kg(listing.available.text))),
                    Expanded(child: _Fact(text.minimumOrder, text.kg(listing.minimum.text))),
                  ]),
                  const SizedBox(height: 14),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 14, children: [
                    Expanded(child: _Fact(text.harvest, context.day(listing.harvestDate))),
                    Expanded(
                      child: _Fact(text.farm,
                          '${listing.farmName}, ${text.regionName(listing.region.code)}, ${listing.district}',
                          verified: true),
                    ),
                  ]),
                  if (listing.description != null) ...[const SizedBox(height: 20), Text(listing.description!)],
                  const SizedBox(height: 20),
                  Text(text.howMuch, style: Hosil.label),
                  const SizedBox(height: 8),
                  _QuantityControl(
                    quantity: _quantity,
                    onLess: _quantity > listing.minimum ? () => setState(() => _quantity -= listing.step) : null,
                    onMore: _quantity < listing.maximum ? () => setState(() => _quantity += listing.step) : null,
                    onType: _type,
                  ),
                  const SizedBox(height: 6),
                  Text(text.quantityStep(listing.minimum.text, listing.step.text), style: Hosil.small),
                  const SizedBox(height: 20),
                  Text(text.howGet, style: Hosil.label),
                  const SizedBox(height: 8),
                  Choice(
                    title: text.pickup,
                    selected: _method == DeliveryMethod.pickup,
                    onTap: () => setState(() => _method = DeliveryMethod.pickup),
                  ),
                  const SizedBox(height: 8),
                  Choice(
                    title: text.farmerDelivers,
                    selected: _method == DeliveryMethod.farmerDelivery,
                    onTap: () => setState(() => _method = DeliveryMethod.farmerDelivery),
                  ),
                ],
              ]),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: _gone
          ? null
          : BottomBar(
              child: Column(mainAxisSize: MainAxisSize.min, spacing: 10, children: [
                TotalRow(text.payOnHandover, listing.pricePerKg.times(_quantity)),
                MainButton(text.continueOrder, onPressed: _continue),
              ]),
            ),
    );
  }
}

/// A short note on the left and the total on the right.
class TotalRow extends StatelessWidget {
  const TotalRow(this.note, this.total, {super.key});

  final String note;
  final Amount total;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        // Large text moves the total under the note.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [Text(note, style: Hosil.small), Text(context.text.sum(total.text), style: Hosil.price)],
        ),
      );
}

class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value, {this.verified = false});

  final String name;
  final String value;
  final bool verified;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: Hosil.small),
          Text(value, style: Hosil.label),
          if (verified)
            Text.rich(
                TextSpan(children: [
                  const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(Icons.verified, size: 16, color: Hosil.green)),
                  TextSpan(text: ' ${context.text.verifiedFarm}'),
                ]),
                style: Hosil.small),
        ]),
      );
}

class _QuantityControl extends StatelessWidget {
  const _QuantityControl({required this.quantity, this.onLess, this.onMore, required this.onType});

  final Amount quantity;
  final VoidCallback? onLess;
  final VoidCallback? onMore;
  final VoidCallback onType;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final style = IconButton.styleFrom(
      backgroundColor: Colors.white,
      minimumSize: const Size.square(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: Hosil.leafWash, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        IconButton.filledTonal(
            onPressed: onLess, tooltip: text.less, style: style, icon: const Icon(Icons.remove)),
        Expanded(
          child: Semantics(
            liveRegion: true,
            hint: text.typeQuantity,
            child: TextButton(
              onPressed: onType,
              style: TextButton.styleFrom(foregroundColor: Hosil.ink),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 8, children: [
                Flexible(child: Text(text.kg(quantity.text), style: Hosil.price.copyWith(fontSize: 20))),
                const Icon(Icons.edit_outlined, size: 18, color: Hosil.quiet),
              ]),
            ),
          ),
        ),
        IconButton.filledTonal(onPressed: onMore, tooltip: text.more, style: style, icon: const Icon(Icons.add)),
      ]),
    );
  }
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog(this.listing, this.quantity);

  final Listing listing;
  final Amount quantity;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  late final _field = TextEditingController(text: '${widget.quantity.toJson()}')
    ..selection = TextSelection(baseOffset: 0, extentOffset: '${widget.quantity.toJson()}'.length);
  bool _wrong = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _finish() {
    final typed = Amount.parse(_field.text);
    if (typed == null) {
      setState(() => _wrong = true);
    } else {
      Navigator.of(context).pop(typed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AlertDialog(
      title: Text(text.howMuch, style: Hosil.itemTitle),
      content: TextField(
        controller: _field,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: (_) => _finish(),
        decoration: InputDecoration(
          suffixText: text.kg('').trim(),
          helperText: text.quantityStep(widget.listing.minimum.text, widget.listing.step.text),
          errorText: _wrong ? text.quantityWrong : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(text.cancel)),
        TextButton(onPressed: _finish, child: Text(text.done)),
      ],
    );
  }
}

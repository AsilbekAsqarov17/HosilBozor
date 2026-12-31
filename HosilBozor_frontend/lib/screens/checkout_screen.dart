import 'package:material_ui/material_ui.dart';

import '../data/amount.dart';
import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'business_form.dart';
import 'listing_screen.dart';
import 'order_screen.dart';

/// Shows who is buying and the whole order before it is placed.
///
/// Closes with a message when the listing changed and the buyer has to look at it again.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.listing, required this.quantity, required this.method});

  final Listing listing;
  final Amount quantity;
  final DeliveryMethod method;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const _lookAgain = {'price_changed', 'not_enough_stock', 'quantity_not_allowed', 'listing_unavailable'};

  final _destination = TextEditingController();
  List<Business>? _businesses;
  Business? _buyer;
  bool _busy = false;
  String? _problem;
  bool _destinationMissing = false;

  bool get _delivered => widget.method == DeliveryMethod.farmerDelivery;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _problem = null);
    try {
      final businesses = await context.api.businesses();
      if (!mounted) return;
      setState(() => _businesses = businesses);
      if (businesses.isNotEmpty) _choose(businesses.first);
    } on ApiProblem catch (problem) {
      if (mounted) setState(() => _problem = problemText(context.text, problem));
    }
  }

  void _choose(Business business) => setState(() {
        // An address the buyer typed stays. The business's own address follows the choice.
        if (_destination.text.isEmpty || _destination.text == _buyer?.address) _destination.text = business.address;
        _buyer = business;
      });

  Future<void> _addBusiness() async {
    final added = await BusinessForm.open(context);
    if (added == null || !mounted) return;
    _businesses = [...?_businesses, added];
    _choose(added);
  }

  Future<void> _place() async {
    final destination = _destination.text.trim();
    setState(() => _destinationMissing = _delivered && destination.isEmpty);
    if (_destinationMissing) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    final state = AppScope.read(context);
    try {
      final order = await state.api.placeOrder(NewOrder(
        businessId: _buyer!.id,
        listingId: widget.listing.id,
        quantity: widget.quantity,
        pricePerKg: widget.listing.pricePerKg,
        method: widget.method,
        destination: _delivered ? destination : null,
      ));
      if (!mounted) return;
      state.open(HomeTab.orders);
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => OrderScreen(order)), (route) => route.isFirst);
    } on ApiProblem catch (problem) {
      if (!mounted) return;
      final message = problem.isFinal ? problemText(context.text, problem) : context.text.unsureOrder;
      if (_lookAgain.contains(problem.code)) {
        Navigator.of(context).pop(message);
      } else {
        setState(() {
          _busy = false;
          _problem = message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final businesses = _businesses;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(text.checkTitle)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Details(title: '${widget.listing.title}, ${text.kg(widget.quantity.text)}', rows: [
              (text.farm, widget.listing.farmName),
              (text.price, '${widget.listing.pricePerKg.text} ${text.perKg}'),
              (text.handover, _delivered ? text.farmerDelivers : text.pickup),
            ]),
            const SizedBox(height: 24),
            if (businesses == null)
              _problem == null ? const Waiting() : Notice(_problem!, action: text.tryAgain, onAction: _load)
            else ...[
              Text(text.whoBuys, style: Hosil.label),
              const SizedBox(height: 8),
              if (businesses.isEmpty) Notice(text.needBusiness, action: text.addBusiness, onAction: _addBusiness),
              for (final business in businesses)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Choice(
                    title: business.name,
                    subtitle: '${text.regionName(business.region.code)}, ${business.address}',
                    selected: business.id == _buyer?.id,
                    onTap: () {
                      if (!_busy) _choose(business);
                    },
                  ),
                ),
              if (businesses.isNotEmpty) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                      onPressed: _busy ? null : _addBusiness,
                      icon: const Icon(Icons.add),
                      label: Text(text.addBusiness)),
                ),
                if (_delivered) ...[
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('destination'),
                    controller: _destination,
                    enabled: !_busy,
                    maxLength: 200,
                    decoration: InputDecoration(
                        labelText: text.deliverTo,
                        counterText: '',
                        errorText: _destinationMissing ? text.fillIn : null),
                  ),
                ],
              ],
            ],
          ]),
        ),
        bottomNavigationBar: _buyer == null
            ? null
            : BottomBar(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  ProblemText(_problem),
                  TotalRow(text.payOnHandover, widget.listing.pricePerKg.times(widget.quantity)),
                  const SizedBox(height: 10),
                  MainButton(text.placeOrder, busy: _busy, onPressed: _place),
                ]),
              ),
      ),
    );
  }
}

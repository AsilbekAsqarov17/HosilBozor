import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'orders_screen.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen(this.order, {super.key});

  final Order order;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late Order _order = widget.order;
  late final AppLifecycleListener _phone;
  bool _busy = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _phone = AppLifecycleListener(onResume: _reload);
    // Orders in the list come without the other side's phone number.
    if (_order.contactPhone == null) _reload();
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _reload() => _update(() => context.api.order(_order.id), quietly: true);

  Future<void> _update(Future<Order> Function() work, {bool quietly = false}) async {
    if (_busy) return;
    setState(() {
      _busy = !quietly;
      _problem = null;
    });
    try {
      final order = await work();
      if (mounted) setState(() => _order = order);
    } on ApiProblem catch (problem) {
      if (!mounted) return;
      setState(() => _problem = problemText(context.text, problem));
      // The other side changed the order first, so show where it stands now.
      if (problem.code == 'order_step_not_allowed' || problem.code == 'order_expired') {
        try {
          final order = await context.api.order(_order.id);
          if (mounted) setState(() => _order = order);
        } on ApiProblem {
          // The message above already says what happened.
        }
      }
    } finally {
      if (mounted && !quietly) setState(() => _busy = false);
    }
  }

  Future<void> _receive() async {
    final text = context.text;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.receivedAsk, style: Hosil.itemTitle),
        content: Text(text.receivedText),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(text.notYet)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(text.received)),
        ],
      ),
    );
    if (sure == true && mounted) await _update(() => context.api.receiveOrder(_order.id));
  }

  Future<void> _cancel() async {
    final text = context.text;
    final reason = await showDialog<String>(
        context: context,
        builder: (_) => _ReasonDialog(
            title: _order.sold ? text.cancelReasonSeller : text.cancelReason,
            action: text.cancelOrder,
            goBack: text.keepOrder,
            needed: true));
    if (reason != null && mounted) await _update(() => context.api.cancelOrder(_order.id, reason));
  }

  Future<void> _decline() async {
    final text = context.text;
    final reason = await showDialog<String>(
        context: context,
        builder: (_) => _ReasonDialog(
            title: text.declineReason, action: text.declineOrder, goBack: text.cancel, needed: false));
    if (reason != null && mounted) await _update(() => context.api.declineOrder(_order.id, reason));
  }

  Future<void> _call(String phone) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'tel', path: phone));
    } on PlatformException {
      // Said below.
    }
    if (!opened && mounted) context.say(context.text.callFailed(phoneText(phone)));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final order = _order;
    final pickup = order.method == DeliveryMethod.pickup;
    final place = pickup ? order.pickupPlace : order.destination;
    return Scaffold(
      appBar: AppBar(),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), children: [
          Semantics(
              header: true,
              liveRegion: true,
              child: Text(order.canAnswer ? text.newOrder : statusName(text, order.status),
                  style: Hosil.title.copyWith(fontSize: 25))),
          const SizedBox(height: 6),
          Text(_help(context, order)),
          if (order.ended && order.endReason != null) ...[
            const SizedBox(height: 6),
            Text(text.reasonGiven(order.endReason!)),
          ],
          const SizedBox(height: 22),
          if (!order.ended) ...[_Steps(order), const SizedBox(height: 22)],
          Details(title: '${order.productName}, ${text.kg(order.quantity.text)}', rows: [
            (text.farm, order.farmName),
            if (!order.sold && order.contactName != null) (text.farmerName, order.contactName!),
            (text.buyer, order.businessName),
            if (order.sold && order.contactName != null) (text.buyerContact, order.contactName!),
            (
              text.handover,
              switch (order.method) {
                DeliveryMethod.pickup => order.sold ? text.buyerCollects : text.pickup,
                DeliveryMethod.farmerDelivery => order.sold ? text.youDeliver : text.farmerDelivers,
              }
            ),
            if (place != null) (text.place, place),
            (text.price, '${order.pricePerKg.text} ${text.perKg}'),
            (text.total, text.sum(order.total.text)),
          ]),
          const SizedBox(height: 22),
          ProblemText(_problem),
          if (order.canAnswer) ...[
            MainButton(text.acceptOrder, busy: _busy, onPressed: () => _update(() => context.api.acceptOrder(order.id))),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _busy ? null : _decline,
              style: OutlinedButton.styleFrom(foregroundColor: Hosil.red),
              child: Text(text.declineOrder),
            ),
            const SizedBox(height: 10),
          ],
          if (order.canHandOver) ...[
            MainButton(pickup ? text.markReady : text.markOnTheWay,
                busy: _busy,
                onPressed: () => _update(
                    () => pickup ? context.api.readyOrder(order.id) : context.api.dispatchOrder(order.id))),
            const SizedBox(height: 10),
          ],
          if (order.canReceive) ...[
            MainButton(text.received, busy: _busy, onPressed: _receive),
            const SizedBox(height: 10),
          ],
          if (order.contactPhone != null) ...[
            OutlinedButton.icon(
                onPressed: () => _call(order.contactPhone!),
                icon: const Icon(Icons.phone_outlined),
                label: Text(order.sold ? text.callBuyer : text.callFarmer)),
            const SizedBox(height: 10),
          ],
          if (order.canCancel)
            TextButton(
              onPressed: _busy ? null : _cancel,
              style: TextButton.styleFrom(foregroundColor: Hosil.red),
              child: Text(text.cancelOrder),
            ),
        ]),
      ),
    );
  }

  static String _help(BuildContext context, Order order) {
    final text = context.text;
    if (order.sold) {
      return switch (order.status) {
        OrderStatus.waiting => text.sellerWaiting(context.dayAndTime(order.answerBy)),
        OrderStatus.accepted => text.sellerAccepted,
        OrderStatus.readyForPickup => text.sellerReady,
        OrderStatus.onTheWay => text.sellerOnTheWay,
        OrderStatus.received => text.sellerReceived,
        OrderStatus.declined => text.sellerDeclined,
        OrderStatus.cancelled => text.helpCancelled,
        OrderStatus.expired => text.sellerExpired,
      };
    }
    return switch (order.status) {
      OrderStatus.waiting => text.helpWaiting(context.dayAndTime(order.answerBy)),
      OrderStatus.accepted => text.helpAccepted,
      OrderStatus.readyForPickup => text.helpReady,
      OrderStatus.onTheWay => text.helpOnTheWay,
      OrderStatus.received => text.helpReceived,
      OrderStatus.declined => text.helpDeclined,
      OrderStatus.cancelled => text.helpCancelled,
      OrderStatus.expired => text.helpExpired,
    };
  }
}

class _Steps extends StatelessWidget {
  const _Steps(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final steps = [
      OrderStatus.waiting,
      OrderStatus.accepted,
      order.method == DeliveryMethod.pickup ? OrderStatus.readyForPickup : OrderStatus.onTheWay,
      OrderStatus.received,
    ];
    final now = steps.indexOf(order.status);
    return ExcludeSemantics(
      child: Column(spacing: 14, children: [
        for (final (index, step) in steps.indexed)
          Row(spacing: 12, children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index <= now ? Hosil.green : Colors.white,
                border: Border.all(color: index <= now ? Hosil.green : Hosil.fieldBorder, width: 2),
              ),
              child: index <= now ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
            Expanded(
              child: Text(
                statusName(context.text, step),
                style: TextStyle(
                  fontWeight: index == now ? FontWeight.w700 : FontWeight.w400,
                  color: index <= now ? Hosil.ink : Hosil.quiet,
                ),
              ),
            ),
          ]),
      ]),
    );
  }
}

/// Asks why, before cancelling or declining. The other side reads the answer.
class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({required this.title, required this.action, required this.goBack, required this.needed});

  final String title;
  final String action;
  final String goBack;

  /// False if the reason can be left empty.
  final bool needed;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _finish() {
    final reason = _reason.text.trim();
    if (reason.isEmpty && widget.needed) {
      setState(() => _missing = true);
    } else {
      Navigator.of(context).pop(reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AlertDialog(
      title: Text(widget.title, style: Hosil.itemTitle),
      content: TextField(
        controller: _reason,
        autofocus: true,
        maxLength: 300,
        minLines: 2,
        maxLines: 4,
        decoration: InputDecoration(
            helperText: widget.needed ? null : text.optional, errorText: _missing ? text.fillIn : null),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(widget.goBack)),
        TextButton(
            onPressed: _finish,
            style: TextButton.styleFrom(foregroundColor: Hosil.red),
            child: Text(widget.action)),
      ],
    );
  }
}

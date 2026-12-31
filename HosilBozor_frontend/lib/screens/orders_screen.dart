import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/app_text.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/paged_list.dart';
import 'order_screen.dart';
import 'sign_in_screen.dart';

String statusName(AppText text, OrderStatus status) => switch (status) {
      OrderStatus.waiting => text.statusWaiting,
      OrderStatus.accepted => text.statusAccepted,
      OrderStatus.readyForPickup => text.statusReady,
      OrderStatus.onTheWay => text.statusOnTheWay,
      OrderStatus.received => text.statusReceived,
      OrderStatus.declined => text.statusDeclined,
      OrderStatus.cancelled => text.statusCancelled,
      OrderStatus.expired => text.statusExpired,
    };

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _list = GlobalKey<PagedListState<Order>>();
  late final AppLifecycleListener _phone;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _phone = AppLifecycleListener(onResume: () => _list.currentState?.reload());
  }

  /// A farmer may have answered since the tab was last open.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = AppScope.of(context).tab == HomeTab.orders;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _list.currentState?.reload());
    }
    _visible = visible;
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final state = AppScope.of(context);
    final title = Padding(
      padding: EdgeInsets.fromLTRB(20, 28 + MediaQuery.paddingOf(context).top, 20, 8),
      child: Semantics(header: true, child: Text(text.ordersTitle, style: Hosil.title)),
    );
    if (!state.signedIn) {
      return ListView(padding: EdgeInsets.zero, children: [
        title,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Notice(text.ordersSignIn, action: text.signIn, onAction: () => SignInScreen.open(context)),
        ),
      ]);
    }
    return PagedList<Order>(
      key: _list,
      load: (page) => state.api.orders(page: page),
      idOf: (order) => order.id,
      row: (order) => _OrderRow(order, onReturn: () => _list.currentState?.reload()),
      empty: Notice(text.ordersEmpty, action: text.browseMarket, onAction: () => state.open(HomeTab.market)),
      top: [title],
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow(this.order, {required this.onReturn});

  final Order order;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderScreen(order)));
        onReturn();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Hosil.line))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 6, children: [
          Text('${order.productName}, ${text.kg(order.quantity.text)}', style: Hosil.itemTitle),
          Text('${text.sum(order.total.text)}, ${context.day(order.createdAt)}', style: Hosil.small),
          _StatusLabel(order.status),
        ]),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel(this.status);

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, color) = switch (status) {
      OrderStatus.waiting => (const Color(0xFFFDECCF), const Color(0xFF744300)),
      OrderStatus.declined ||
      OrderStatus.cancelled ||
      OrderStatus.expired =>
        (const Color(0xFFFBE3DC), const Color(0xFF8F2A17)),
      _ => (Hosil.selectedWash, Hosil.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
      child: Text(statusName(context.text, status),
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

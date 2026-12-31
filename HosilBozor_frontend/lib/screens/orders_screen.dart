import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/app_text.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/paged_list.dart';
import '../widgets/refresh_on_return.dart';
import '../widgets/telegram_messages.dart';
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

/// Orders the person placed, or with [sold] the ones their farms got.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.sold = false});

  final bool sold;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with RefreshOnReturn {
  final _list = GlobalKey<PagedListState<Order>>();

  @override
  HomeTab get tab => widget.sold ? HomeTab.sales : HomeTab.orders;

  @override
  void refresh() => _list.currentState?.reload();

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final state = AppScope.of(context);
    final sold = widget.sold;
    final title = ScreenTitle(sold ? text.salesTitle : text.ordersTitle);
    if (!state.signedIn) {
      return ListView(padding: EdgeInsets.zero, children: [
        title,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Notice(sold ? text.salesSignIn : text.ordersSignIn,
              action: text.signIn, onAction: () => SignInScreen.open(context)),
        ),
      ]);
    }
    return PagedList<Order>(
      key: _list,
      load: (page) => state.api.orders(sold: sold, page: page),
      idOf: (order) => order.id,
      row: (order) => _OrderRow(order, onReturn: refresh),
      empty: sold
          ? Notice(text.salesEmpty, action: text.seeProduce, onAction: () => state.open(HomeTab.produce))
          : Notice(text.ordersEmpty, action: text.browseMarket, onAction: () => state.open(HomeTab.market)),
      // A farmer has a day to answer, so a missed order is worth a reminder.
      top: [title, if (sold) const TelegramMessages(reminder: true)],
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
          if (order.sold) Text(order.businessName),
          Text('${text.sum(order.total.text)}, ${context.day(order.createdAt)}', style: Hosil.small),
          StatusLabel(statusName(text, order.status), switch (order.status) {
            OrderStatus.waiting => Tone.waiting,
            OrderStatus.declined || OrderStatus.cancelled || OrderStatus.expired => Tone.bad,
            _ => Tone.good,
          }),
          if (order.canAnswer) Text(text.answerBy(context.dayAndTime(order.answerBy)), style: Hosil.small),
        ]),
      ),
    );
  }
}

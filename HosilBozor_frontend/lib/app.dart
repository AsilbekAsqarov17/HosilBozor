import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/app_state.dart';
import 'l10n/app_text.dart';
import 'screens/account_screen.dart';
import 'screens/market_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/produce_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

class HosilApp extends StatelessWidget {
  const HosilApp(this.state, {super.key});

  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
        state: state,
        child: Builder(
          builder: (context) => MaterialApp(
            title: 'Hosil Bozor',
            debugShowCheckedModeBanner: false,
            theme: hosilTheme(),
            locale: Locale(AppScope.of(context).language),
            supportedLocales: AppText.supportedLocales,
            localizationsDelegates: const [AppText.delegate, ...GlobalMaterialLocalizations.delegates],
            builder: (context, child) => _PhoneWidth(child: child!),
            home: const Home(),
          ),
        ),
      );
}

/// Keeps the app as wide as a phone when it runs in a browser window.
class _PhoneWidth extends StatelessWidget {
  const _PhoneWidth({required this.child});

  static const _widest = 480.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= _widest) return child;
    return ColoredBox(
      color: Hosil.line,
      child: Center(
        child: SizedBox(
          width: _widest,
          child: MediaQuery(data: media.copyWith(size: Size(_widest, media.size.height)), child: child),
        ),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  /// Tabs are built when first opened, then kept, so that a search is still there on the way back.
  final _opened = <HomeTab>{};

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = context.text;
    _opened.add(state.tab);
    return PopScope(
      canPop: state.tab == state.tabs.first,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) state.open(state.tabs.first);
      },
      child: Scaffold(
        body: _BelowClock(green: state.tab == HomeTab.market, child: IndexedStack(index: state.tab.index, children: [
          for (final tab in HomeTab.values)
            if (!_opened.contains(tab))
              const SizedBox.shrink()
            else
              switch (tab) {
                HomeTab.market => const MarketScreen(),
                HomeTab.orders => const OrdersScreen(),
                HomeTab.sales => const OrdersScreen(sold: true),
                HomeTab.produce => const ProduceScreen(),
                HomeTab.account => const AccountScreen(),
              },
        ])),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Hosil.line))),
          child: NavigationBar(
            selectedIndex: state.tabs.indexOf(state.tab),
            onDestinationSelected: (index) => state.open(state.tabs[index]),
            destinations: [
              for (final tab in state.tabs)
                switch (tab) {
                  HomeTab.market => NavigationDestination(
                      icon: const Icon(Icons.storefront_outlined),
                      selectedIcon: const Icon(Icons.storefront),
                      label: text.tabMarket),
                  HomeTab.orders || HomeTab.sales => NavigationDestination(
                      icon: const Icon(Icons.receipt_long_outlined),
                      selectedIcon: const Icon(Icons.receipt_long),
                      label: text.tabOrders),
                  HomeTab.produce => NavigationDestination(
                      icon: const Icon(Icons.eco_outlined), selectedIcon: const Icon(Icons.eco), label: text.tabProduce),
                  HomeTab.account => NavigationDestination(
                      icon: const Icon(Icons.person_outline),
                      selectedIcon: const Icon(Icons.person),
                      label: text.tabAccount),
                },
            ],
          ),
        ),
      ),
    );
  }
}

/// Keeps the phone's clock and icons on a plain strip, so that nothing slides under them.
class _BelowClock extends StatelessWidget {
  const _BelowClock({required this.green, required this.child});

  final bool green;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: green ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: ColoredBox(
          color: green ? Hosil.green : Colors.white,
          child: SafeArea(bottom: false, child: Material(color: Colors.white, child: child)),
        ),
      );
}

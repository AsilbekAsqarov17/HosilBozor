import 'package:flutter/widgets.dart';

import '../data/app_state.dart';

/// Refreshes a tab when it is opened again, or when the app comes back to the front.
mixin RefreshOnReturn<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _phone;
  bool _visible = true;

  HomeTab get tab;

  void refresh();

  @override
  void initState() {
    super.initState();
    _phone = AppLifecycleListener(onResume: refresh);
  }

  /// The other side may have done something since the tab was last open.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = AppScope.of(context).tab == tab;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) refresh();
      });
    }
    _visible = visible;
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }
}

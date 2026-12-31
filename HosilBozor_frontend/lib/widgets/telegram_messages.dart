import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import 'common.dart';

/// Offers to send news about orders in Telegram. Takes no space where the backend has no bot.
///
/// With [reminder] it is shown only until Telegram is connected.
class TelegramMessages extends StatefulWidget {
  const TelegramMessages({super.key, this.reminder = false});

  final bool reminder;

  @override
  State<TelegramMessages> createState() => _TelegramMessagesState();
}

class _TelegramMessagesState extends State<TelegramMessages> {
  late final AppLifecycleListener _phone;
  TelegramStatus? _status;
  bool _busy = false;

  /// True from opening Telegram until the person comes back.
  bool _away = false;

  @override
  void initState() {
    super.initState();
    _phone = AppLifecycleListener(onResume: _load);
    _load();
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final status = await AppScope.read(context).api.telegram();
      if (!mounted) return;
      if (_away && status.connected) context.say(context.text.telegramConnected);
      _away = false;
      setState(() => _status = status);
    } on ApiProblem {
      // An extra, so the screen works without it. It loads again when the person comes back.
    }
  }

  Future<void> _work(Future<void> Function(Api api) work) async {
    final api = AppScope.read(context).api;
    setState(() => _busy = true);
    try {
      await work(api);
    } on ApiProblem catch (problem) {
      if (mounted) context.say(problemText(context.text, problem));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _connect() => _work((api) async {
        final link = await api.inviteTelegram();
        var opened = false;
        try {
          opened = await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
        } on PlatformException {
          // Said below.
        }
        if (!mounted) return;
        _away = opened;
        if (!opened) context.say(context.text.telegramNotOpened);
      });

  Future<void> _disconnect() => _work((api) async {
        final status = await api.disconnectTelegram();
        if (mounted) setState(() => _status = status);
      });

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final status = _status;
    if (status == null || !status.available || (widget.reminder && status.connected)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(text.telegramTitle, style: Hosil.label),
        const SizedBox(height: 4),
        Text(status.connected ? text.telegramOn : text.telegramOff, style: Hosil.small),
        TextButton.icon(
          onPressed: _busy ? null : (status.connected ? _disconnect : _connect),
          icon: Icon(status.connected ? Icons.notifications_off_outlined : Icons.send_outlined),
          label: Text(status.connected ? text.telegramDisconnect : text.telegramConnect),
        ),
      ]),
    );
  }
}

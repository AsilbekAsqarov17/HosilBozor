import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../l10n/app_text.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/telegram_messages.dart';
import 'business_form.dart';
import 'farm_form.dart';
import 'sign_in_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final text = context.text;
    final state = AppScope.read(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.signOutAsk, style: Hosil.itemTitle),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(text.cancel)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(text.signOut)),
        ],
      ),
    );
    if (sure == true) await state.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final state = AppScope.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 28 + MediaQuery.paddingOf(context).top, 20, 20),
      children: [
        Semantics(header: true, child: Text(text.accountTitle, style: Hosil.title)),
        if (state.signedIn) ...[
          _SignedIn(key: ValueKey(state.selling), selling: state.selling),
          const TelegramMessages(),
        ] else
          Notice(state.selling ? text.accountSellSignIn : text.accountSignIn,
              action: text.signIn, onAction: () => SignInScreen.open(context)),
        Text(text.tradeAsk, style: Hosil.label),
        const SizedBox(height: 8),
        for (final (selling, title, subtitle) in [
          (false, text.buying, text.buyingFor),
          (true, text.selling, text.sellingFor),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Choice(
                title: title,
                subtitle: subtitle,
                selected: state.selling == selling,
                onTap: () => state.trade(selling: selling)),
          ),
        const SizedBox(height: 16),
        Text(text.language, style: Hosil.label),
        const SizedBox(height: 8),
        for (final (code, name) in const [('uz', 'O‘zbekcha'), ('ru', 'Русский')])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Choice(title: name, selected: state.language == code, onTap: () => state.speak(code)),
          ),
        if (state.signedIn) ...[
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => _signOut(context), child: Text(text.signOut)),
        ],
      ],
    );
  }
}

/// A business that buys or a farm that sells.
typedef _Place = ({String name, String Function(AppText text) about, Future<Object?> Function() edit});

/// The person's name and phone, with their farms if they are [selling], or else their businesses.
class _SignedIn extends StatefulWidget {
  const _SignedIn({super.key, required this.selling});

  final bool selling;

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  List<_Place>? _places;
  Object? _problem;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<List<_Place>> _loadPlaces(Api api) async => widget.selling
      ? [
          for (final farm in await api.farms())
            (
              name: farm.name,
              about: (text) => '${text.regionName(farm.region.code)}, ${farmStatusName(text, farm.status)}',
              edit: () => FarmForm.open(context, farm: farm),
            ),
        ]
      : [
          for (final business in await api.businesses())
            (
              name: business.name,
              about: (text) => '${businessTypeName(text, business.type)}, ${text.regionName(business.region.code)}',
              edit: () => BusinessForm.open(context, business: business),
            ),
        ];

  Future<void> _load() async {
    final state = AppScope.read(context);
    setState(() => _problem = null);
    try {
      final (places, _) = await (_loadPlaces(state.api), state.me == null ? state.loadMe() : Future<void>.value()).wait;
      if (mounted) setState(() => _places = places);
    } on ParallelWaitError catch (error) {
      final (places, me) = error.errors as (AsyncError?, AsyncError?);
      if (mounted) setState(() => _problem = (places ?? me)!.error);
    }
  }

  Future<void> _rename() async {
    final state = AppScope.read(context);
    final name = await showDialog<String>(context: context, builder: (_) => _NameDialog(state.me?.name ?? ''));
    if (name == null || !mounted) return;
    try {
      await state.rename(name);
    } on ApiProblem catch (problem) {
      if (mounted) context.say(problemText(context.text, problem));
    }
  }

  Future<void> _edit(Future<Object?> Function() open) async {
    if (await open() != null && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final me = AppScope.of(context).me;
    final places = _places;
    final selling = widget.selling;
    if (_problem != null) {
      return Notice(problemText(text, _problem!), action: text.tryAgain, onAction: _load);
    }
    if (me == null || places == null) return const Waiting();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 12),
      _Row(title: me.name ?? text.nameMissing, subtitle: phoneText(me.phone), onTap: _rename),
      const SizedBox(height: 20),
      Text(selling ? text.farms : text.businesses, style: Hosil.label),
      for (final place in places)
        _Row(title: place.name, subtitle: place.about(text), onTap: () => _edit(place.edit)),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
            onPressed: () => _edit(() => selling ? FarmForm.open(context) : BusinessForm.open(context)),
            icon: const Icon(Icons.add),
            label: Text(selling ? text.addFarm : text.addBusiness)),
      ),
      const SizedBox(height: 12),
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.subtitle, required this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        shape: const Border(bottom: BorderSide(color: Hosil.line)),
        title: Text(title, style: Hosil.itemTitle),
        subtitle: Text(subtitle, style: Hosil.small),
        trailing: const Icon(Icons.edit_outlined, size: 20, color: Hosil.quiet),
        onTap: onTap,
      );
}

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.name);

  final String name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return AlertDialog(
      title: Text(text.yourName, style: Hosil.itemTitle),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 100,
        textCapitalization: TextCapitalization.words,
        autofillHints: const [AutofillHints.name],
        decoration: InputDecoration(helperText: text.nameHint, counterText: ''),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(text.cancel)),
        TextButton(onPressed: () => Navigator.of(context).pop(_name.text.trim()), child: Text(text.save)),
      ],
    );
  }
}

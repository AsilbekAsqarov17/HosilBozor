import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'business_form.dart';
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
        if (state.signedIn)
          const _SignedIn()
        else
          Notice(text.accountSignIn, action: text.signIn, onAction: () => SignInScreen.open(context)),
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

class _SignedIn extends StatefulWidget {
  const _SignedIn();

  @override
  State<_SignedIn> createState() => _SignedInState();
}

class _SignedInState extends State<_SignedIn> {
  List<Business>? _businesses;
  Object? _problem;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final state = AppScope.read(context);
    setState(() => _problem = null);
    try {
      final (businesses, _) =
          await (state.api.businesses(), state.me == null ? state.loadMe() : Future<void>.value()).wait;
      if (mounted) setState(() => _businesses = businesses);
    } on ParallelWaitError catch (error) {
      final (businesses, me) = error.errors as (AsyncError?, AsyncError?);
      if (mounted) setState(() => _problem = (businesses ?? me)!.error);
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

  Future<void> _edit(Business? business) async {
    if (await BusinessForm.open(context, business: business) != null && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final me = AppScope.of(context).me;
    final businesses = _businesses;
    if (_problem != null) {
      return Notice(problemText(text, _problem!), action: text.tryAgain, onAction: _load);
    }
    if (me == null || businesses == null) return const Waiting();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 12),
      _Row(title: me.name ?? text.nameMissing, subtitle: phoneText(me.phone), onTap: _rename),
      const SizedBox(height: 20),
      Text(text.businesses, style: Hosil.label),
      for (final business in businesses)
        _Row(
          title: business.name,
          subtitle: '${businessTypeName(text, business.type)}, ${text.regionName(business.region.code)}',
          onTap: () => _edit(business),
        ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
            onPressed: () => _edit(null), icon: const Icon(Icons.add), label: Text(text.addBusiness)),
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

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Phone number first, then the code from Telegram.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  /// True once the person has signed in.
  static Future<bool> open(BuildContext context) async =>
      await Navigator.of(context)
          .push(MaterialPageRoute<bool>(fullscreenDialog: true, builder: (_) => const SignInScreen())) ??
      false;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  static const _resendAfter = 60;

  final _phone = TextEditingController();
  final _code = TextEditingController();
  Timer? _second;
  int _secondsLeft = 0;

  /// The number the last code went to.
  String? _sentTo;
  bool _enteringCode = false;
  bool _busy = false;
  String? _problem;

  String get _number => '+998${_phone.text.replaceAll(' ', '')}';

  @override
  void dispose() {
    _second?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await work();
    } on ApiProblem catch (problem) {
      if (mounted) setState(() => _problem = problemText(context.text, problem));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _sendCode() {
    if (_phone.text.replaceAll(' ', '').length != 9) {
      setState(() => _problem = context.text.phoneWrong);
      return;
    }
    final number = _number;
    // Going back and forth does not need another code while the last one is new.
    if (number == _sentTo && _secondsLeft > 0) {
      setState(() {
        _enteringCode = true;
        _problem = null;
      });
      return;
    }
    _run(() async {
      await context.api.requestCode(number);
      if (!mounted) return;
      _code.clear();
      setState(() {
        _sentTo = number;
        _enteringCode = true;
        _secondsLeft = _resendAfter;
      });
      _second?.cancel();
      _second = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _secondsLeft--);
        if (_secondsLeft <= 0) timer.cancel();
      });
    });
  }

  void _signIn() {
    if (_code.text.length != 6) {
      setState(() => _problem = context.text.codeWrong);
      return;
    }
    _run(() async {
      try {
        await AppScope.read(context).signIn(_sentTo!, _code.text);
        if (mounted) Navigator.of(context).pop(true);
      } on ApiProblem catch (problem) {
        if (problem.isFinal) _code.clear();
        rethrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _enteringCode ? _codeStep(context) : _phoneStep(context),
        ),
      ),
    );
  }

  List<Widget> _phoneStep(BuildContext context) {
    final text = context.text;
    return [
      Semantics(header: true, child: Text(text.signInTitle, style: Hosil.title)),
      const SizedBox(height: 8),
      Text(text.signInText),
      const SizedBox(height: 20),
      TextField(
        key: const ValueKey('phone'),
        controller: _phone,
        autofocus: true,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumberNational],
        inputFormatters: [_PhoneFormatter()],
        onSubmitted: (_) => _sendCode(),
        decoration: InputDecoration(labelText: text.phone, prefixText: '+998 ', hintText: '90 123 45 67'),
      ),
      const SizedBox(height: 16),
      ProblemText(_problem),
      MainButton(text.sendCode, busy: _busy, onPressed: _sendCode),
    ];
  }

  List<Widget> _codeStep(BuildContext context) {
    final text = context.text;
    return [
      Semantics(header: true, child: Text(text.codeTitle, style: Hosil.title)),
      const SizedBox(height: 8),
      Text(text.codeText(phoneText(_sentTo!))),
      const SizedBox(height: 20),
      TextField(
        key: const ValueKey('code'),
        controller: _code,
        autofocus: true,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 8),
        onChanged: (code) {
          if (code.length == 6) _signIn();
        },
        onSubmitted: (_) => _signIn(),
        decoration: InputDecoration(labelText: text.code),
      ),
      const SizedBox(height: 16),
      ProblemText(_problem),
      MainButton(text.signIn, busy: _busy, onPressed: _signIn),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _secondsLeft > 0 || _busy ? null : _sendCode,
        child: Text(_secondsLeft > 0 ? text.resendIn('$_secondsLeft') : text.resend, textAlign: TextAlign.center),
      ),
      TextButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                  _enteringCode = false;
                  _problem = null;
                }),
        child: Text(text.changePhone),
      ),
    ];
  }
}

/// Writes nine digits as `90 123 45 67`, and accepts a pasted number that starts with 998.
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue before, TextEditingValue after) {
    var digits = after.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 9 && digits.startsWith('998')) digits = digits.substring(3);
    if (digits.length > 9) digits = digits.substring(0, 9);
    final text = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 2 || i == 5 || i == 7) text.write(' ');
      text.write(digits[i]);
    }
    // Keeps the cursor after the same digit, so that a number can be corrected in the middle.
    final fromEnd = after.text.substring(after.selection.end.clamp(0, after.text.length)).replaceAll(RegExp(r'\D'), '');
    var cursor = text.length;
    for (var left = fromEnd.length; left > 0 && cursor > 0; cursor--) {
      if (text.toString()[cursor - 1] != ' ') left--;
    }
    return TextEditingValue(text: text.toString(), selection: TextSelection.collapsed(offset: cursor));
  }
}

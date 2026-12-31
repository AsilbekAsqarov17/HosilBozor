import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../l10n/app_text.dart';
import '../theme.dart';

extension AppContext on BuildContext {
  AppText get text => AppText.of(this);
  Api get api => AppScope.read(this).api;

  String day(DateTime date) =>
      (date.year == DateTime.now().year ? DateFormat.MMMMd(text.localeName) : DateFormat.yMMMMd(text.localeName))
          .format(date);

  String dayAndTime(DateTime date) => '${day(date)}, ${DateFormat.Hm().format(date)}';

  void say(String message) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// `+998 90 123 45 67`, with spaces that never break across lines.
String phoneText(String phone) => phone.replaceFirstMapped(RegExp(r'^\+998(\d{2})(\d{3})(\d{2})(\d{2})$'),
    (part) => '+998 ${part[1]} ${part[2]} ${part[3]} ${part[4]}'.replaceAll(' ', '\u00A0'));

/// What went wrong, in the person's language.
String problemText(AppText text, Object problem) => switch (problem) {
      ApiProblem(code: 'no_connection') => text.noConnection,
      ApiProblem(:final message?) => message,
      _ => text.unknownProblem,
    };

/// A main button that shows it is working and cannot be pressed twice.
class MainButton extends StatelessWidget {
  const MainButton(this.label, {super.key, required this.onPressed, this.busy = false});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          child: busy
              ? Semantics(
                  label: label,
                  child: const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5)))
              : Text(label, textAlign: TextAlign.center),
        ),
      );
}

/// An error beside what caused it. Screen readers announce it.
class ProblemText extends StatelessWidget {
  const ProblemText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(liveRegion: true, child: Text(message!, style: Hosil.error)));
}

/// The large title of a tab.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, 28 + MediaQuery.paddingOf(context).top, 20, 8),
        child: Semantics(header: true, child: Text(title, style: Hosil.title)),
      );
}

enum Tone {
  good(Hosil.selectedWash, Hosil.ink),
  waiting(Color(0xFFFDECCF), Color(0xFF744300)),
  bad(Color(0xFFFBE3DC), Color(0xFF8F2A17));

  const Tone(this.background, this.color);

  final Color background;
  final Color color;
}

/// Where an order, a farm or produce stands. The words carry the meaning, and the color only helps.
class StatusLabel extends StatelessWidget {
  const StatusLabel(this.words, this.tone, {super.key});

  final String words;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: tone.background, borderRadius: BorderRadius.circular(8)),
        child: Text(words, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: tone.color)),
      );
}

/// An empty or failed screen: what is missing, and one next step.
class Notice extends StatelessWidget {
  const Notice(this.message, {super.key, this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(message),
          if (action != null) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(action!)),
          ],
        ]),
      );
}

class Waiting extends StatelessWidget {
  const Waiting({super.key});

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
}

/// The bar at the bottom of a screen that holds its main button.
class BottomBar extends StatelessWidget {
  const BottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Hosil.line))),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            // With large text, the bar scrolls before it hides the screen above it.
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .6),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
              child: child,
            ),
          ),
        ),
      );
}

/// One of several choices. The tick means color is not the only sign.
class Choice extends StatelessWidget {
  const Choice({super.key, required this.title, this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: Material(
          color: selected ? Hosil.selectedWash : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: selected ? Hosil.green : Hosil.fieldBorder, width: selected ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(title, style: Hosil.label),
                      if (subtitle != null) Text(subtitle!, style: Hosil.small),
                    ],
                  ),
                ),
                if (selected) const Icon(Icons.check, size: 20, color: Hosil.green),
              ]),
            ),
          ),
        ),
      );
}

/// A title with names and values under it, such as an order's farm and total.
class Details extends StatelessWidget {
  const Details({super.key, required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    // Large text needs the whole width, so each value moves under its name.
    final large = MediaQuery.textScalerOf(context).scale(10) > 14;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Hosil.leafWash, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 10, children: [
        Text(title, style: Hosil.itemTitle),
        for (final (name, value) in rows)
          MergeSemantics(
            child: large
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: const TextStyle(color: Hosil.quiet)),
                    Text(value),
                  ])
                : Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 12, children: [
                    Text(name, style: const TextStyle(color: Hosil.quiet)),
                    Expanded(child: Text(value, textAlign: TextAlign.end)),
                  ]),
          ),
      ]),
    );
  }
}

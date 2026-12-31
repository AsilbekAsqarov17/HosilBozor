import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/models.dart';
import 'common.dart';

/// A form with one save button. Closes with what was saved, or null if the person went back.
class FormScreen<T> extends StatefulWidget {
  const FormScreen({super.key, required this.title, required this.save, required this.fields, this.onChanged});

  final String title;

  /// Throws an [ApiProblem] to stay open and say what went wrong.
  final Future<T> Function() save;

  /// Gets what the backend said about each field.
  final List<Widget> Function(Map<String, String> problems) fields;
  final VoidCallback? onChanged;

  @override
  State<FormScreen<T>> createState() => _FormScreenState<T>();
}

class _FormScreenState<T> extends State<FormScreen<T>> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _problem;
  Map<String, String> _fieldProblems = const {};

  Future<void> _save() async {
    setState(() => _fieldProblems = const {});
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final saved = await widget.save();
      if (mounted) Navigator.of(context).pop(saved);
    } on ApiProblem catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemText(context.text, problem);
        _fieldProblems = problem.fields;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Form(
          key: _form,
          onChanged: widget.onChanged,
          // What is being saved must stay what is on the screen.
          child: AbsorbPointer(
            absorbing: _busy,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: widget.fields(_fieldProblems)),
            ),
          ),
        ),
        bottomNavigationBar: BottomBar(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ProblemText(_problem),
            MainButton(context.text.save, busy: _busy, onPressed: _save),
          ]),
        ),
      );
}

/// A line of text that has to be filled in.
class NeededField extends StatelessWidget {
  const NeededField(this.name, this.controller,
      {super.key, required this.label, required this.maxLength, this.hint, this.problem});

  /// What the backend calls it, also used as its key.
  final String name;
  final TextEditingController controller;
  final String label;
  final int maxLength;
  final String? hint;
  final String? problem;

  @override
  Widget build(BuildContext context) => TextFormField(
        key: ValueKey(name),
        controller: controller,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.sentences,
        validator: (value) => value == null || value.trim().isEmpty ? context.text.fillIn : null,
        decoration: InputDecoration(labelText: label, hintText: hint, counterText: '', errorText: problem),
      );
}

/// One of a list that has to be chosen.
class NeededChoice<T> extends StatelessWidget {
  const NeededChoice(this.name, this.value,
      {super.key, required this.label, required this.options, required this.onChanged});

  final String name;
  final T? value;
  final String label;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
        key: ValueKey(name),
        initialValue: value,
        isExpanded: true,
        validator: (value) => value == null ? context.text.fillIn : null,
        onChanged: onChanged,
        decoration: InputDecoration(labelText: label),
        items: [for (final (option, words) in options) DropdownMenuItem(value: option, child: Text(words))],
      );
}

class RegionField extends StatelessWidget {
  const RegionField(this.value, {super.key, required this.onChanged});

  final Region? value;
  final ValueChanged<Region?> onChanged;

  @override
  Widget build(BuildContext context) => NeededChoice<Region>('region', value,
      label: context.text.region,
      onChanged: onChanged,
      options: [for (final region in Region.values) (region, context.text.regionName(region.code))]);
}

import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../l10n/app_text.dart';
import '../widgets/common.dart';

String businessTypeName(AppText text, BusinessType type) => switch (type) {
      BusinessType.shop => text.typeShop,
      BusinessType.restaurant => text.typeRestaurant,
      BusinessType.wholesaler => text.typeWholesaler,
      BusinessType.other => text.typeOther,
    };

/// Adds a business, or changes [business].
class BusinessForm extends StatefulWidget {
  const BusinessForm({super.key, this.business});

  final Business? business;

  /// The saved business, or null if the person went back.
  static Future<Business?> open(BuildContext context, {Business? business}) =>
      Navigator.of(context).push(MaterialPageRoute<Business>(builder: (_) => BusinessForm(business: business)));

  @override
  State<BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState extends State<BusinessForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.business?.name);
  late final _address = TextEditingController(text: widget.business?.address);
  late BusinessType? _type = widget.business?.type;
  late Region? _region = widget.business?.region;
  bool _busy = false;
  String? _problem;
  Map<String, String> _fieldProblems = const {};

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _fieldProblems = const {});
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final saved = await context.api.saveBusiness(
          id: widget.business?.id,
          name: _name.text.trim(),
          type: _type!,
          region: _region!,
          address: _address.text.trim());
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
  Widget build(BuildContext context) {
    final text = context.text;
    String? needed(String? value) => value == null || value.trim().isEmpty ? text.fillIn : null;
    return Scaffold(
      appBar: AppBar(title: Text(widget.business == null ? text.addBusiness : text.editBusiness)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: [
            TextFormField(
              key: const ValueKey('name'),
              controller: _name,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              validator: needed,
              decoration:
                  InputDecoration(labelText: text.businessName, counterText: '', errorText: _fieldProblems['name']),
            ),
            DropdownButtonFormField<BusinessType>(
              key: const ValueKey('type'),
              initialValue: _type,
              isExpanded: true,
              validator: (value) => value == null ? text.fillIn : null,
              onChanged: (value) => _type = value,
              decoration: InputDecoration(labelText: text.businessType),
              items: [
                for (final type in BusinessType.values)
                  DropdownMenuItem(value: type, child: Text(businessTypeName(text, type))),
              ],
            ),
            DropdownButtonFormField<Region>(
              key: const ValueKey('region'),
              initialValue: _region,
              isExpanded: true,
              validator: (value) => value == null ? text.fillIn : null,
              onChanged: (value) => _region = value,
              decoration: InputDecoration(labelText: text.region),
              items: [
                for (final region in Region.values)
                  DropdownMenuItem(value: region, child: Text(text.regionName(region.code))),
              ],
            ),
            TextFormField(
              key: const ValueKey('address'),
              controller: _address,
              maxLength: 200,
              validator: needed,
              decoration: InputDecoration(
                  labelText: text.address,
                  hintText: text.addressHint,
                  counterText: '',
                  errorText: _fieldProblems['address']),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ProblemText(_problem),
          MainButton(text.save, busy: _busy, onPressed: _save),
        ]),
      ),
    );
  }
}

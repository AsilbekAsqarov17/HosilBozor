import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/app_text.dart';
import '../widgets/common.dart';
import '../widgets/form_screen.dart';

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
  late final _name = TextEditingController(text: widget.business?.name);
  late final _address = TextEditingController(text: widget.business?.address);
  late BusinessType? _type = widget.business?.type;
  late Region? _region = widget.business?.region;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return FormScreen<Business>(
      title: widget.business == null ? text.addBusiness : text.editBusiness,
      save: () => context.api.saveBusiness(
          id: widget.business?.id,
          name: _name.text.trim(),
          type: _type!,
          region: _region!,
          address: _address.text.trim()),
      fields: (problems) => [
        NeededField('name', _name, label: text.businessName, maxLength: 120, problem: problems['name']),
        NeededChoice<BusinessType>('type', _type,
            label: text.businessType,
            onChanged: (value) => _type = value,
            options: [for (final type in BusinessType.values) (type, businessTypeName(text, type))]),
        RegionField(_region, onChanged: (value) => _region = value),
        NeededField('address', _address,
            label: text.address, hint: text.addressHint, maxLength: 200, problem: problems['address']),
      ],
    );
  }
}

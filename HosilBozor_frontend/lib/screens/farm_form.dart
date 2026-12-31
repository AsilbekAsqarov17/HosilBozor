import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/app_text.dart';
import '../widgets/common.dart';
import '../widgets/form_screen.dart';

String farmStatusName(AppText text, FarmStatus status) => switch (status) {
      FarmStatus.pending => text.farmPending,
      FarmStatus.verified => text.farmVerified,
      FarmStatus.rejected => text.farmRejected,
    };

/// Says why buyers cannot see the farm yet, and what to do. Shows nothing for a verified farm.
class FarmNotice extends StatelessWidget {
  const FarmNotice(this.farm, {super.key});

  final Farm farm;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return switch (farm.status) {
      FarmStatus.verified => const SizedBox.shrink(),
      FarmStatus.pending => Text(text.farmPendingHelp),
      FarmStatus.rejected => Text([
          text.farmRejectedHelp,
          if (farm.rejectionReason != null) text.reasonGiven(farm.rejectionReason!),
        ].join('\n')),
    };
  }
}

/// Adds a farm, or changes [farm]. Saving a rejected farm sends it back to staff.
class FarmForm extends StatefulWidget {
  const FarmForm({super.key, this.farm});

  final Farm? farm;

  /// The saved farm, or null if the person went back.
  static Future<Farm?> open(BuildContext context, {Farm? farm}) =>
      Navigator.of(context).push(MaterialPageRoute<Farm>(builder: (_) => FarmForm(farm: farm)));

  @override
  State<FarmForm> createState() => _FarmFormState();
}

class _FarmFormState extends State<FarmForm> {
  late final _name = TextEditingController(text: widget.farm?.name);
  late final _district = TextEditingController(text: widget.farm?.district);
  late final _pickupPoint = TextEditingController(text: widget.farm?.pickupPoint);
  late Region? _region = widget.farm?.region;

  @override
  void dispose() {
    _name.dispose();
    _district.dispose();
    _pickupPoint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final farm = widget.farm;
    return FormScreen<Farm>(
      title: farm == null ? text.addFarm : text.editFarm,
      save: () => context.api.saveFarm(
          id: farm?.id,
          name: _name.text.trim(),
          region: _region!,
          district: _district.text.trim(),
          pickupPoint: _pickupPoint.text.trim()),
      fields: (problems) => [
        if (farm != null && farm.status != FarmStatus.verified) FarmNotice(farm),
        NeededField('name', _name, label: text.farmName, maxLength: 120, problem: problems['name']),
        RegionField(_region, onChanged: (value) => _region = value),
        NeededField('district', _district, label: text.district, maxLength: 80, problem: problems['district']),
        NeededField('pickupPoint', _pickupPoint,
            label: text.pickupPoint, hint: text.pickupPointHint, maxLength: 200, problem: problems['pickupPoint']),
      ],
    );
  }
}

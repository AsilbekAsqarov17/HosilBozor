import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/amount.dart';
import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../data/photo_picker.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/form_screen.dart';
import '../widgets/photo_field.dart';

/// Adds produce to one of [farms], or changes [listing].
///
/// New produce is kept on the phone while it is typed, so a lost connection or a closed app loses nothing.
class ListingForm extends StatefulWidget {
  const ListingForm.add({super.key, required this.farms, required this.categories, this.draft}) : listing = null;
  const ListingForm.change(Listing this.listing, {super.key})
      : farms = const [],
        categories = const [],
        draft = null;

  final List<Farm> farms;
  final List<Category> categories;
  final Json? draft;
  final Listing? listing;

  /// The saved listing, or null if the person went back.
  Future<Listing?> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<Listing>(builder: (_) => this));

  @override
  State<ListingForm> createState() => _ListingFormState();
}

class _ListingFormState extends State<ListingForm> {
  static const _names = ['title', 'pricePerKg', 'availableKg', 'minimumKg', 'stepKg', 'description'];

  final _fields = {for (final name in _names) name: TextEditingController()};
  late final AppState _state = AppScope.read(context);

  /// The listing as the backend last sent it. Null for new produce.
  late Listing? _listing = widget.listing;
  String? _farmId;
  Category? _category;
  DateTime? _harvestDate;
  late bool _paused = widget.listing?.status == ListingStatus.paused;
  late List<FormPhoto> _photos = _saved(widget.listing);

  Timer? _typing;
  bool _changed = false;
  late bool _fromDraft = widget.draft != null;

  /// Rises when the form starts over, so that every field forgets what it showed.
  int _round = 0;

  /// True after a lost answer, when the produce may already be there.
  bool _unsure = false;

  TextEditingController _field(String name) => _fields[name]!;

  @override
  void initState() {
    super.initState();
    if (_listing case final listing?) {
      _write(_words(listing));
      _harvestDate = listing.harvestDate;
      return;
    }
    if (widget.draft case final draft?) {
      _write({for (final name in _names) name: draft[name] ?? ''});
      _farmId = draft['farmId'];
      _category = widget.categories.where((category) => category.id == draft['categoryId']).firstOrNull;
      _harvestDate = DateTime.tryParse(draft['harvestDate'] ?? '');
    }
    _findLostPhotos();
    if (!widget.farms.any((farm) => farm.id == _farmId)) {
      _farmId = widget.farms.length == 1 ? widget.farms.single.id : null;
    }
  }

  @override
  void dispose() {
    if (_typing?.isActive ?? false) {
      _typing!.cancel();
      _keep();
    }
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  /// The camera needs a lot of memory, so the phone may have closed the app while it was open.
  Future<void> _findLostPhotos() async {
    final lost = await PhotoPicker.lost();
    if (!mounted || lost.isEmpty) return;
    setState(() => _photos = [..._photos, ...lost.map(FormPhoto.picked)].take(PhotoField.most).toList());
  }

  static List<FormPhoto> _saved(Listing? listing) => [...?listing?.photos.map(FormPhoto.saved)];

  static Map<String, String> _words(Listing listing) => {
        'title': listing.title,
        'pricePerKg': listing.pricePerKg.text,
        'availableKg': listing.available.text,
        'minimumKg': listing.minimum.text,
        'stepKg': listing.step.text,
        'description': listing.description ?? '',
      };

  void _write(Map<String, String> words) => words.forEach((name, value) => _field(name).text = value);

  void _keepSoon() {
    if (_listing != null) return;
    _changed = true;
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 500), _keep);
  }

  void _keep() {
    if (!_changed) return;
    _state.keepDraft({
      for (final MapEntry(:key, :value) in _fields.entries) key: value.text,
      'farmId': _farmId,
      'categoryId': _category?.id,
      'harvestDate': _harvestDate?.toIso8601String(),
    });
  }

  void _forgetDraft() {
    _typing?.cancel();
    _changed = false;
    _state.keepDraft(null);
  }

  void _startOver() {
    setState(() {
      _round++;
      _fromDraft = false;
      _category = null;
      _harvestDate = null;
      _photos = [];
      _write({for (final name in _names) name: ''});
    });
    _forgetDraft();
  }

  /// The product's own name is a good title, until the farmer writes another.
  void _choose(Category? category) {
    final language = _state.language;
    final title = _field('title');
    if (title.text.isEmpty || title.text == _category?.name(language)) title.text = category?.name(language) ?? '';
    _category = category;
  }

  Produce get _typed => Produce(
        title: _field('title').text.trim(),
        description: _field('description').text.trim(),
        pricePerKg: Amount.parse(_field('pricePerKg').text)!,
        available: Amount.parse(_field('availableKg').text, zero: true)!,
        minimum: Amount.parse(_field('minimumKg').text)!,
        step: Amount.parse(_field('stepKg').text)!,
        harvestDate: _harvestDate!,
        paused: _paused,
      );

  Future<Listing> _save() async {
    final saved = _listing == null ? await _add() : await _change(_listing!);
    // From here on the produce exists. If a photo fails, saving again changes it instead of adding another.
    if (mounted) setState(() => _listing = saved);
    return _sendPhotos(saved);
  }

  Future<Listing> _sendPhotos(Listing listing) async {
    final text = context.text;
    final api = _state.api;
    final wanted = _photos;
    var now = listing;
    try {
      final kept = {for (final photo in wanted) ?photo.id};
      for (final id in listing.photos.where((id) => !kept.contains(id))) {
        now = await api.removePhoto(listing.id, id);
      }
      for (final photo in wanted) {
        if (photo.bytes case final bytes?) now = await api.addPhoto(listing.id, bytes, key: photo.key);
      }
      return now;
    } on ApiProblem catch (problem) {
      final why = problem.isFinal ? problem.message : null;
      throw ApiProblem('photos', message: [text.photosNotSent, ?why].join(' '));
    }
  }

  Future<Listing> _add() async {
    final text = context.text;
    final produce = _typed;
    try {
      Listing? added;
      if (_unsure) {
        final there = await _state.api.farmListings(_farmId!);
        added = there
            .where((listing) => listing.categoryId == _category!.id && produce.changesTo(listing).isEmpty)
            .firstOrNull;
      }
      added ??= await _state.api.addListing(_farmId!, _category!.id, produce);
      _forgetDraft();
      return added;
    } on ApiProblem catch (problem) {
      if (problem.isFinal) rethrow;
      _unsure = true;
      throw ApiProblem(problem.code == 'no_connection' ? 'unsure' : problem.code, message: text.unsureProduce);
    }
  }

  Future<Listing> _change(Listing listing) async {
    final text = context.text;
    try {
      return await _state.api.changeListing(listing, _typed);
    } on ApiProblem catch (problem) {
      if (problem.code != 'conflict') rethrow;
    }
    // An order took or returned stock. Show what is there now, and keep what the farmer typed elsewhere.
    final now = await _state.api.listing(listing.id);
    if (mounted) {
      final before = _words(listing);
      setState(() {
        _write({
          for (final MapEntry(:key, :value) in _words(now).entries)
            if (key == 'availableKg' || _field(key).text == before[key]) key: value,
        });
        _listing = now;
      });
    }
    throw ApiProblem('conflict', message: text.stockChanged(now.available.text));
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final listing = _listing;
    return FormScreen<Listing>(
      title: listing == null ? text.addProduce : text.editProduce,
      save: _save,
      onChanged: _keepSoon,
      fields: (problems) => [
        if (_fromDraft)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(text.draftKept),
            TextButton(onPressed: _startOver, child: Text(text.startOver)),
          ]),
        if (listing?.status == ListingStatus.hidden)
          Text([
            text.listingHidden,
            if (listing!.hiddenReason != null) text.reasonGiven(listing.hiddenReason!),
          ].join('. ')),
        PhotoField(_photos, onChanged: (photos) => setState(() => _photos = photos)),
        KeyedSubtree(
          key: ValueKey(_round),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: [
            if (listing == null) ...[
              if (widget.farms.length > 1)
                NeededChoice<String>('farmId', _farmId,
                    label: text.farm,
                    onChanged: (id) => _farmId = id,
                    options: [for (final farm in widget.farms) (farm.id, farm.name)]),
              NeededChoice<Category>('categoryId', _category,
                  label: text.filterProduct,
                  onChanged: _choose,
                  options: [
                    for (final category in widget.categories)
                      if (category.parentId != null) (category, category.name(_state.language)),
                  ]),
            ],
            NeededField('title', _field('title'),
                label: text.produceName, maxLength: 120, problem: problems['title']),
            _number('pricePerKg', text.priceField, problems),
            // Nothing left is a fair answer for produce that is already listed.
            _number('availableKg', text.availableField, problems, zero: listing != null),
            _number('minimumKg', text.minimumField, problems, check: _checkMinimum),
            _number('stepKg', text.stepField, problems, help: text.stepHelp),
            _HarvestField(_harvestDate, onChanged: (date) => _harvestDate = date),
            TextFormField(
              key: const ValueKey('description'),
              controller: _field('description'),
              maxLength: 1000,
              minLines: 2,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                  labelText: text.description, counterText: '', errorText: problems['description']),
            ),
          ]),
        ),
        if (listing != null && listing.status != ListingStatus.hidden)
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
            Text(text.onSaleAsk, style: Hosil.label),
            Choice(title: text.sellNow, selected: !_paused, onTap: () => setState(() => _paused = false)),
            Choice(title: text.pauseNow, selected: _paused, onTap: () => setState(() => _paused = true)),
          ]),
      ],
    );
  }

  /// Produce that is running out may fall below its minimum, so only a new minimum is checked.
  String? _checkMinimum(Amount minimum) {
    final available = Amount.parse(_field('availableKg').text, zero: true);
    if (available == null || minimum == _listing?.minimum) return null;
    return minimum > available ? context.text.minimumTooBig : null;
  }

  Widget _number(String name, String label, Map<String, String> problems,
          {bool zero = false, String? help, String? Function(Amount amount)? check}) =>
      TextFormField(
        key: ValueKey(name),
        controller: _field(name),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return context.text.fillIn;
          final amount = Amount.parse(value, zero: zero);
          return amount == null ? context.text.numberWrong : check?.call(amount);
        },
        decoration: InputDecoration(labelText: label, helperText: help, errorText: problems[name]),
      );
}

class _HarvestField extends StatelessWidget {
  const _HarvestField(this.date, {required this.onChanged});

  final DateTime? date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context, FormFieldState<DateTime> field) async {
    final now = DateTime.now();
    var first = DateTime(now.year - 1, now.month, now.day);
    final chosen = field.value;
    if (chosen != null && chosen.isBefore(first)) first = chosen;
    var last = DateTime(now.year + 1, now.month, now.day);
    if (chosen != null && chosen.isAfter(last)) last = chosen;
    final picked =
        await showDatePicker(context: context, initialDate: chosen ?? now, firstDate: first, lastDate: last);
    if (picked == null || !field.mounted) return;
    onChanged(picked);
    field.didChange(picked);
  }

  @override
  Widget build(BuildContext context) => FormField<DateTime>(
        key: const ValueKey('harvestDate'),
        initialValue: date,
        validator: (value) => value == null ? context.text.fillIn : null,
        builder: (field) => Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _pick(context, field),
            child: InputDecorator(
              isEmpty: field.value == null,
              decoration: InputDecoration(
                labelText: context.text.harvest,
                errorText: field.errorText,
                suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
              ),
              child: field.value == null ? null : Text(context.day(field.value!)),
            ),
          ),
        ),
      );
}

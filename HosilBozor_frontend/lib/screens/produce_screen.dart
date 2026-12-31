import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/produce_picture.dart';
import '../widgets/refresh_on_return.dart';
import 'farm_form.dart';
import 'listing_form.dart';
import 'market_screen.dart';
import 'sign_in_screen.dart';

/// The farmer's own farms and everything they sell.
class ProduceScreen extends StatelessWidget {
  const ProduceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    if (AppScope.of(context).signedIn) return const _Produce();
    return ListView(padding: EdgeInsets.zero, children: [
      ScreenTitle(text.tabProduce),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Notice(text.produceSignIn, action: text.signIn, onAction: () => SignInScreen.open(context)),
      ),
    ]);
  }
}

class _Produce extends StatefulWidget {
  const _Produce();

  @override
  State<_Produce> createState() => _ProduceState();
}

class _ProduceState extends State<_Produce> with RefreshOnReturn {
  List<(Farm, List<Listing>)>? _farms;
  String? _problem;
  bool _opening = false;

  /// Counts loads, so that a slow older answer is ignored.
  int _round = 0;

  @override
  HomeTab get tab => HomeTab.produce;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  Future<void> refresh() async {
    final round = ++_round;
    final api = context.api;
    try {
      final farms = await api.farms();
      final listings = await Future.wait([for (final farm in farms) api.farmListings(farm.id)]);
      if (!mounted || round != _round) return;
      setState(() {
        _farms = [for (final (index, farm) in farms.indexed) (farm, listings[index])];
        _problem = null;
      });
    } on ApiProblem catch (problem) {
      if (mounted && round == _round) setState(() => _problem = problemText(context.text, problem));
    }
  }

  Future<void> _editFarm([Farm? farm]) async {
    if (await FarmForm.open(context, farm: farm) != null && mounted) refresh();
  }

  Future<void> _add() async {
    final state = AppScope.read(context);
    setState(() => _opening = true);
    try {
      final categories = await state.api.categories();
      final draft = await state.readDraft();
      if (!mounted) return;
      final form = ListingForm.add(farms: [for (final (farm, _) in _farms!) farm], categories: categories, draft: draft);
      final added = await form.open(context);
      if (!mounted) return;
      if (added != null) context.say(context.text.produceAdded);
      // Without its photos, the produce may be there even if the farmer went back.
      refresh();
    } on ApiProblem catch (problem) {
      if (mounted) context.say(problemText(context.text, problem));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _change(Listing listing) async {
    await ListingForm.change(listing).open(context);
    // An order may have changed what is left.
    if (mounted) refresh();
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final farms = _farms;
    return Column(children: [
      Expanded(
        child: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              ScreenTitle(text.tabProduce),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (_problem != null)
                    Notice(_problem!, action: text.tryAgain, onAction: refresh)
                  else if (farms == null)
                    const Waiting(),
                  if (farms != null && farms.isEmpty)
                    Notice(text.needFarm, action: text.addFarm, onAction: _editFarm),
                  for (final (farm, listings) in farms ?? const <(Farm, List<Listing>)>[]) ...[
                    const SizedBox(height: 12),
                    Text('${farm.name}, ${text.regionName(farm.region.code)}', style: Hosil.label),
                    if (farm.status != FarmStatus.verified) ...[
                      const SizedBox(height: 8),
                      _FarmState(farm, onFix: () => _editFarm(farm)),
                    ],
                    if (listings.isEmpty)
                      Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(text.noProduce)),
                    for (final listing in listings) _ProduceRow(farm, listing, onTap: () => _change(listing)),
                    const SizedBox(height: 12),
                  ],
                ]),
              ),
            ],
          ),
        ),
      ),
      if (farms != null && farms.isNotEmpty)
        BottomBar(child: MainButton(text.addProduce, busy: _opening, onPressed: _add)),
    ]);
  }
}

class _FarmState extends StatelessWidget {
  const _FarmState(this.farm, {required this.onFix});

  final Farm farm;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Hosil.leafWash, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
          StatusLabel(farmStatusName(context.text, farm.status),
              farm.status == FarmStatus.rejected ? Tone.bad : Tone.waiting),
          FarmNotice(farm),
          if (farm.status == FarmStatus.rejected)
            OutlinedButton(onPressed: onFix, child: Text(context.text.editFarm)),
        ]),
      );
}

class _ProduceRow extends StatelessWidget {
  const _ProduceRow(this.farm, this.listing, {required this.onTap});

  final Farm farm;
  final Listing listing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final (words, tone) = switch (listing.status) {
      ListingStatus.hidden => (text.listingHidden, Tone.bad),
      ListingStatus.paused => (text.listingPaused, Tone.waiting),
      ListingStatus.active when farm.status != FarmStatus.verified => (text.listingNotYet, Tone.waiting),
      ListingStatus.active when !listing.canOrder => (text.listingSoldOut, Tone.waiting),
      ListingStatus.active => (text.listingOnSale, Tone.good),
    };
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Hosil.line))),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(dimension: 64, child: ProducePicture(listing, size: 48)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4, children: [
              Text(listing.title, style: Hosil.itemTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              PricePerKg(listing.pricePerKg.text, style: Hosil.price),
              Text('${text.available}: ${text.kg(listing.available.text)}', style: Hosil.small),
              StatusLabel(words, tone),
            ]),
          ),
        ]),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/models.dart';
import 'common.dart';

/// A list that loads more as the person scrolls, and reloads when pulled down.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.load,
    required this.idOf,
    required this.row,
    required this.empty,
    this.top = const [],
  });

  final Future<PageOf<T>> Function(int page) load;
  final String Function(T item) idOf;
  final Widget Function(T item) row;
  final Widget empty;

  /// Shown above the rows, and scrolls with them.
  final List<Widget> top;

  @override
  State<PagedList<T>> createState() => PagedListState<T>();
}

class PagedListState<T> extends State<PagedList<T>> {
  final _scroll = ScrollController();

  /// Keyed by id, because a new item can push an old one onto the next page.
  final _items = <String, T>{};
  int _nextPage = 0;
  bool _hasMore = true;
  bool _loading = false;
  Object? _problem;

  /// Counts reloads, so that a slow answer to an old search is ignored.
  int _round = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadNearEnd);
    _loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _loadNearEnd() {
    if (_scroll.position.extentAfter < 500 && _problem == null) _loadMore();
  }

  /// Starts again from the first page. [clear] hides the old items at once, for a different search.
  Future<void> reload({bool clear = false}) {
    setState(() {
      _round++;
      _loading = false;
      _nextPage = 0;
      _hasMore = true;
      _problem = null;
      if (clear) _items.clear();
    });
    return _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final round = _round;
    setState(() {
      _loading = true;
      _problem = null;
    });
    try {
      final page = await widget.load(_nextPage);
      if (!mounted || round != _round) return;
      setState(() {
        if (_nextPage == 0) _items.clear();
        for (final item in page.items) {
          _items[widget.idOf(item)] = item;
        }
        _nextPage++;
        _hasMore = page.items.isNotEmpty && _items.length < page.total;
        _loading = false;
      });
      // A tall screen can show the whole first page, and then nobody scrolls to ask for more.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && round == _round && _scroll.hasClients) _loadNearEnd();
      });
    } on ApiProblem catch (problem) {
      if (!mounted || round != _round) return;
      setState(() {
        _problem = problem;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items.values.toList();
    final Widget end;
    if (_problem != null) {
      end = Notice(problemText(context.text, _problem!), action: context.text.tryAgain, onAction: _loadMore);
    } else if (_loading) {
      end = const Waiting();
    } else {
      end = items.isEmpty ? widget.empty : const SizedBox(height: 20);
    }
    return RefreshIndicator(
      onRefresh: reload,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: widget.top.length + items.length + 1,
        itemBuilder: (context, index) {
          if (index < widget.top.length) return widget.top[index];
          final item = index - widget.top.length;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: item < items.length ? widget.row(items[item]) : end,
          );
        },
      ),
    );
  }
}

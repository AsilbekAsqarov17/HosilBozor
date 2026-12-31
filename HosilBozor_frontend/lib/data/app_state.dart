import 'dart:convert';

import 'package:flutter/widgets.dart';

import 'api.dart';
import 'models.dart';
import 'store.dart';

enum HomeTab {
  market,
  orders,
  sales,
  produce,
  account;

  static const buying = [market, orders, account];
  static const selling = [sales, produce, account];
}

/// Who is signed in, the chosen language, whether they buy or sell now, and the open tab.
class AppState extends ChangeNotifier {
  AppState(this.api, this._store) {
    api.onSessionEnded = _ended;
  }

  static const _languageKey = 'language';
  static const _sellingKey = 'selling';
  static const _draftKey = 'produce_draft';

  final Api api;
  final Store _store;

  Profile? _me;
  HomeTab _tab = HomeTab.market;
  bool _selling = false;

  /// Writes one draft at a time, so that an older one never lands last.
  Future<void> _draftKept = Future.value();

  bool get signedIn => api.signedIn;
  String get language => api.language;
  HomeTab get tab => _tab;
  bool get selling => _selling;
  List<HomeTab> get tabs => _selling ? HomeTab.selling : HomeTab.buying;

  /// Null until it has loaded.
  Profile? get me => _me;

  Future<void> restore(String phoneLanguage) async {
    api.language = await _store.read(_languageKey) ?? (phoneLanguage == 'ru' ? 'ru' : 'uz');
    _selling = await _store.read(_sellingKey) != null;
    _tab = tabs.first;
    await api.restore();
  }

  /// Changes between buying and selling, and opens the first tab of the new side.
  Future<void> trade({required bool selling}) async {
    if (selling == _selling) return;
    _selling = selling;
    open(tabs.first);
    await _store.write(_sellingKey, selling ? 'yes' : null);
  }

  /// Produce the farmer began to add but has not saved.
  Future<Json?> readDraft() async {
    await _draftKept;
    final draft = await _store.read(_draftKey);
    return draft == null ? null : jsonDecode(draft);
  }

  /// Null forgets the draft.
  Future<void> keepDraft(Json? draft) => _draftKept =
      _draftKept.then((_) => _store.write(_draftKey, draft == null ? null : jsonEncode(draft))).catchError((Object _) {
        // The form still works on a phone that cannot keep the draft.
      });

  void open(HomeTab tab) {
    _tab = tab;
    notifyListeners();
  }

  Future<void> signIn(String phone, String code) async {
    await api.signIn(phone, code);
    notifyListeners();
    try {
      await loadMe();
    } on ApiProblem {
      // Sign-in itself worked. Account loads the profile again when it is opened.
    }
  }

  Future<void> loadMe() async {
    var me = await api.me();
    // The language chosen in the app wins, so that later messages arrive in it.
    if (me.language != language) me = await api.changeMe(language: language);
    _me = me;
    notifyListeners();
  }

  Future<void> rename(String name) async {
    _me = await api.changeMe(name: name);
    notifyListeners();
  }

  Future<void> speak(String language) async {
    api.language = language;
    notifyListeners();
    await _store.write(_languageKey, language);
    if (!signedIn) return;
    try {
      _me = await api.changeMe(language: language);
    } on ApiProblem {
      // The app itself has changed. loadMe tells the backend next time.
    }
  }

  Future<void> signOut() async {
    final done = api.signOut();
    _ended();
    await (done, keepDraft(null)).wait;
  }

  void _ended() {
    _me = null;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Rebuilds the caller when the state changes.
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

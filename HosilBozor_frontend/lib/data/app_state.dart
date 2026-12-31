import 'package:flutter/widgets.dart';

import 'api.dart';
import 'models.dart';
import 'store.dart';

enum HomeTab { market, orders, account }

/// Who is signed in, the chosen language and the open tab.
class AppState extends ChangeNotifier {
  AppState(this.api, this._store) {
    api.onSessionEnded = _ended;
  }

  static const _languageKey = 'language';

  final Api api;
  final Store _store;

  Profile? _me;
  HomeTab _tab = HomeTab.market;

  bool get signedIn => api.signedIn;
  String get language => api.language;
  HomeTab get tab => _tab;

  /// Null until it has loaded.
  Profile? get me => _me;

  Future<void> restore(String phoneLanguage) async {
    api.language = await _store.read(_languageKey) ?? (phoneLanguage == 'ru' ? 'ru' : 'uz');
    await api.restore();
  }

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
    await done;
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

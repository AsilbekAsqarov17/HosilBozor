# Hosil Bozor mobile app

Flutter, in Uzbek and Russian. Buyers can search the market, place orders and follow them. Farmers can add farms and produce, and answer and hand over orders. Photos and notifications are next.

## Run it in Chrome

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer. You do not need Android Studio for this.

1. Start the backend with the `local` profile, and add the sample produce. See [its README](../HosilBozor_backend/README.md).
2. In this folder, run:

```
flutter run -d chrome --web-port 5000
```

Any nine digits work as a phone number. The sign-in code appears in the backend's log. Numbers that start with `+998 00` belong to nobody, so use those for trying things.

To see the farmer's side, sign in as `+998 00 000 00 01`, who owns the sample farms, and choose "Sotaman" ("Продаю") in the account tab. A farm you add yourself needs staff to verify it first. See the staff actions in the backend's README.

## Run it on an Android phone

You need the Android tools for this. Connect the phone by USB, then run:

```
adb reverse tcp:8080 tcp:8080
flutter run
```

The first command lets the phone reach the backend on your computer.

## Test it

```
flutter test
flutter analyze
```

The tests use a stand-in backend, in `test/fake_backend.dart`, so nothing else has to be running.

## Where things are

| Folder | Holds |
| --- | --- |
| `lib/data` | The connection to the backend, the session, and what the backend sends |
| `lib/screens` | One file for each screen |
| `lib/widgets` | Parts that several screens use |
| `lib/l10n` | All words, in `app_uz.arb` and `app_ru.arb`. The Dart files there are generated |
| `lib/theme.dart` | Colors and type from [the design system](../docs/design/design-system.md) |

To change a word, edit both `.arb` files and run `flutter gen-l10n`.

## Before a release

- Build with `--dart-define=HOSIL_API=https://your-server`. A release build refuses to start without a secure address.
- Set up your own signing key. The project still uses Flutter's test key.
- Replace Flutter's app icon with Hosil Bozor's.

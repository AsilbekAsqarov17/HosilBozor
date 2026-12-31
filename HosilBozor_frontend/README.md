# Hosil Bozor mobile app

Flutter, in Uzbek and Russian. Buyers can search the market, place orders and follow them. Farmers can add farms and produce with photos, and answer and hand over orders. Both can get news about their orders in Telegram.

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
flutter run --profile
```

The first command lets the phone reach the backend on your computer. Run it again each time you plug the phone in. Leave out `--profile` while changing code, to see changes at once. That app is larger and slower.

Test builds install as "Hosil Bozor (test)" with their own ID, so they never replace another Hosil Bozor on the phone.

### Without a cable

The phone and the computer must be on the same private Wi-Fi, or the computer on the phone's hotspot. Plug the phone in once, and use its address from Settings > About phone > Status:

```
adb tcpip 5555
adb connect 192.168.1.20:5555
```

Now unplug it. These send the newest app and link it to the backend:

```
adb -s 192.168.1.20:5555 reverse tcp:8080 tcp:8080
flutter run --profile -d 192.168.1.20:5555
```

Restarting the phone turns this off. So does `adb usb`, which is a good idea before joining a public network.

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

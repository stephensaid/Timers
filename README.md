# Timers

Kitchen timers for Android. Run several side by side, with an alarm that rings even when the phone is locked.

There is also a web version with the same design: [Kitchen-Timers](https://github.com/stephensaid/Kitchen-Timers).

## What it does
- Runs as many timers as you need, each with its own name and colour
- Sets hours and minutes with large plus and minus buttons
- Rings once and stops by itself, or keeps ringing until you stop it
- Adds a few more minutes when a timer runs out
- Resets or cancels a timer with one tap, with Undo
- Saves your usual timers, with an optional photo
- Has a dark mode and six theme colours
- Shows no adverts

It needs Android 8 or later.

## New in 2.0
- New design, without adverts
- Icons on the cards instead of swipes, and buttons instead of sliders
- The alarm is now set with Android itself, so it also rings with the phone locked or another app open
- Saved timers from version 1 are kept when the app is updated

## Build it
You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or later.

```
flutter build apk --release --target-platform android-arm64
```

The app is saved as `build/app/outputs/flutter-apk/app-release.apk`.

Without `android/key.properties` this makes "Timers preview", which installs next to the real app. With it, the build is signed as the real app (`com.ideasoft.timers`) and can update an installed copy. The file needs `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Keep it and the signing key out of the repository.

Run the tests with `flutter test`.

## Where things are
- `lib/store.dart`: everything the app remembers, and what each button does
- `lib/alarm.dart`: the alarm
- `lib/home.dart`, `expired.dart`, `presets.dart`, `settings.dart`: the screens
- `test/app_test.dart`: the tests
- `android/app/build.gradle.kts`: the build, which also makes the alarm sounds

Only Android has been updated. The `ios` and `windows` folders are left over from version 1.

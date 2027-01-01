# Timers

Kitchen timers that run side by side, for Android. The design matches the [Kitchen-Timers](https://github.com/stephensaid/Kitchen-Timers) web app.

- `lib/store.dart`: everything the app remembers, and what each button does
- `lib/alarm.dart`: the alarm. Android does the ringing, so it works with the phone locked or another app open.
- `lib/home.dart`, `expired.dart`, `presets.dart`, `settings.dart`: the screens
- `test/app_test.dart`: tests for all of it (`flutter test`)

The alarm sounds are drawn during the build by `android/app/build.gradle.kts`.

## Build it
```
flutter build apk --release --target-platform android-arm64
```
Without `android/key.properties` this makes "Timers preview", which installs next to the real app. With it, the build is signed as the real app (`com.ideasoft.timers`) and can update an installed copy. The file needs `storeFile`, `storePassword`, `keyAlias` and `keyPassword`.

Only Android has been updated. The `ios` and `windows` folders are left over from version 1.

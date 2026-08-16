# Smartwatch setup (GlucoSync)

GlucoSync reads heart rate on the **phone** from platform health APIs. Your watch syncs into those apps first.

## iOS (Apple Watch)

1. Pair Apple Watch with iPhone.
2. On iPhone: **Xcode** → Runner target → **Signing & Capabilities** → add **HealthKit**.
3. In the app: Dashboard watch chip → **Connect Apple Watch** (grants Health read access).
4. iPhone **Settings → Health → Data Access & Devices → GlucoSync** → enable **Heart Rate**.
5. Wear the watch during workouts so samples appear in Health.

## Android (Wear OS / Galaxy Watch / etc.)

1. Install **[Health Connect](https://play.google.com/store/apps/details?id=com.google.android.apps.healthdata)** from Google Play.
2. Connect your watch app (Wear OS, Samsung Health, etc.) to share heart rate with Health Connect.
3. In GlucoSync: **Connect Wear OS / Health Connect** and allow heart rate read.
4. `minSdk` is 28 for Health Connect support.

## In-app features

- **Dashboard**: live BPM ring and connection chip.
- **Health Metrics**: chart from recent watch samples.
- **Entrainment session**: live BPM vs target, optional HR alerts (Settings).
- **Settings → Apple Health / Health Connect**: re-request permissions.

## Note

There is no standalone GlucoSync watch app yet. The phone app is the hub; a native watch companion can be added later for on-wrist controls.

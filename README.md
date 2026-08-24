# FLOW - Modern Electric Ride-Hailing Application

A state-of-the-art, cross-platform Flutter application for zero-emission ride hailing, featuring a custom standalone vector map rendering engine (`MapCanvas`), Riverpod state management, 15 declarative routes (`go_router`), and OKLCH-calibrated design aesthetics with Plus Jakarta Sans typography.

---

## ⚡ Quick Commands

### 1. Run Automated Build & Export to Desktop
To run the automated test suite, compile the release APK, and copy the final output directly to your macOS Desktop:

```bash
chmod +x ./build.sh
./build.sh
```

The compiled APK will be placed at:
- `~/Desktop/flow_app_release.apk`
- `~/Desktop/flow_app.apk`

---

### 2. Testing & Code Quality

#### Run Unit & Smoke Tests
```bash
flutter test
```

#### Run Static Code Analysis
```bash
flutter analyze
```

---

### 3. Running the App Locally

#### Run on Web (Chrome)
```bash
flutter run -d chrome
```

#### Run on macOS Desktop
```bash
flutter run -d macos
```

#### Run on Android Device / Emulator
```bash
flutter run -d android
```

---

### 4. Manual APK / App Bundle Builds

#### Build Android Release APK
```bash
flutter build apk --release
```
*Output location:* `build/app/outputs/flutter-apk/app-release.apk`

#### Build Split APKs (Optimized per ABI: arm64-v8a, armeabi-v7a, x86_64)
```bash
flutter build apk --split-per-abi --release
```

#### Build Android App Bundle (AAB for Google Play Store)
```bash
flutter build appbundle --release
```
*Output location:* `build/app/outputs/bundle/release/app-release.aab`

#### Build Production Web Bundle
```bash
flutter build web --release
```
*Output location:* `build/web/`

---

## 📱 App Highlights & Architecture

- **Vector MapCanvas**: Custom vector rendering of streets, waterways, buildings, glowing polylines, sonar pickup beacon, and ambient city traffic without external Google Maps API key dependencies.
- **CarPin Vehicle Tracking**: Dynamic interpolation and heading angle rotation along curved routes.
- **15 Declarative Routes**:
  - **Auth**: `/login`, `/signup`, `/verify` (`1234` demo OTP bypass)
  - **Shell Tabs**: `/home`, `/trips` (Activity), `/payments` (Flow Wallet), `/profile` (Flow Platinum)
  - **Active Ride**: `/ride`, `/matching` (2.8s radar), `/tracking`, `/receipt`
  - **Sub-pages**: `/promos`, `/settings` (Light/Dark themes), `/help` (Safety Toolkit)
# flow_app

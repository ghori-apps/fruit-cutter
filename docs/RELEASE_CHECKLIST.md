# Release Checklist — Fruit Cutter: Dojo Slice (`com.bladeforge.fruitcutter`)

## 1. Automated Verification Gates
- [x] `flutter analyze` — 0 issues
- [x] `flutter test` — all unit & asset tests passing
- [x] Release Signing Keystore generated (`android/upload-keystore.jks` + `android/key.properties`, both gitignored)
- [x] ProGuard / R8 enabled (`android/app/proguard-rules.pro`)
- [x] Adaptive Icon (`mipmap-anydpi-v26`) + Legacy mipmaps + iOS AppIcon + Web icons exported
- [x] 512×512 Store Icon, 1024×500 Feature Graphic, and 16 Phone/Tablet screenshots generated
- [x] Legal & Landing Site (`docs/site/`) + ASO Store Listings (`docs/store/`) created
- [x] 16 KB page alignment verified (`zipalign -c -P 16 -v 4`)

## 2. Production Build Commands (Before Uploading to Play Console)
Replace the placeholder AdMob IDs in `config/prod.json` and pass your real AdMob App ID via `-PADMOB_APP_ID`:

```bash
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/symbols \
  --dart-define-from-file=config/prod.json \
  --android-project-arg ADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY
```

Output `.aab`: `build/app/outputs/bundle/release/app-release.aab`
Upload debug symbols (`build/symbols/`) in Play Console alongside the `.aab` for deobfuscated crash reports!

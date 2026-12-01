# Human Actions Required Before Pressing "Publish" in Play Console

Everything automated in code, branding, assets, signing, ProGuard, legal HTML, and ASO store listings is **100% done**. Only the following account/external actions require you personally:

1. **Host `docs/site/` on a Live HTTPS URL (GitHub Pages / Cloudflare Pages / Custom Domain):**
   - Upload all files inside `docs/site/` (`index.html`, `privacy.html`, `terms.html`, `support.html`, `app-ads.txt`).
   - If you use a different domain instead of `https://bladeforgestudio.com`, update `PRIVACY_URL` / `TERMS_URL` / `SUPPORT_URL` in `config/prod.json` and `docs/store/app_content.md`.

2. **Add Your Real Google AdMob IDs:**
   - Create an Android app entry in AdMob Console (`Fruit Cutter: Dojo Slice`), plus 1 Banner Ad Unit and 1 Interstitial Ad Unit.
   - Update `docs/site/app-ads.txt` with your `pub-XXXXXXXXXXXXXXXX` Publisher ID.
   - Update `config/prod.json` with your live Banner & Interstitial IDs.
   - Pass `-PADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY` (or `--android-project-arg ADMOB_APP_ID=...`) when building the final Play Store `.aab` (until you do, the default test App ID keeps local builds working without crashing).

3. **Back Up Your Release Upload Keystore Safely:**
   - Location: `D:\apps\fruit-cutter\android\upload-keystore.jks`
   - Credentials file: `D:\apps\fruit-cutter\android\key.properties`
   - **CRITICAL:** Never lose `upload-keystore.jks`! Keep a safe offline backup — Google Play Console requires the same upload key for all future app updates.

4. **Google Play Console 14-Day Closed Test (Personal Accounts Created After Nov 2023):**
   - Upload `build/app/outputs/bundle/release/app-release.aab` to **Testing > Closed testing**.
   - Opt in at least **12 testers** and keep the test active for **14 consecutive days**, then apply for Production access.

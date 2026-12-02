# Google Play Console — App Content Declarations Guide

Verified answers for **Policy and programs > App content** for **Fruit Cutter: Dojo Slice** (`com.bladeforge.fruitcutter`).

---

## 1. Privacy Policy
- **URL:** `https://ghori-apps.github.io/fruit-cutter/privacy.html` *(or your DigitalOcean/custom host URL where `docs/site/privacy.html` is uploaded)*

## 2. Ads
- **Does your app contain ads?** **Yes, my app contains ads.**
- *Notes:* Integrates Google Mobile Ads SDK (AdMob) with UMP GDPR/CCPA consent flow and `MaxAdContentRating.pg`.

## 3. App Access
- **Answer:** **All functionality is available without special access.**
- *Notes:* Zero login or account credentials required. All three modes and the Dojo & Blades Shop are accessible immediately.

## 4. Content Rating (IARC)
- **Email:** `appstudiodev25@gmail.com`
- **Category:** Game
- **Violence:** Mild/Cartoon Bombs only (no blood, gore, or realistic violence — slicing stylized fruits). Answer **No** to realistic/human violence.
- **Fear / Horror / Sexuality / Gambling / Profanity / Drugs:** **No** to all.
- **User Interaction / Location Sharing / Digital Purchases:** **No** to all (currently 100% ad-supported with virtual coin unlocks only; no IAP enabled yet).
- **Expected Rating:** Everyone / PEGI 3 / IARC 3+

## 5. Target Audience & Content
- **Target Age Groups:** Select **13–15**, **16–17**, and **18 and older**.
- **Unintentional appeal to children under 13:** **No** (keeps ad config aligned with `MaxAdContentRating.pg` and outside Families Policy restrictions).

## 6. News / COVID-19 / Government / Financial / Health
- Select **No / My app does not provide these features** for all.

## 7. Data Safety Section
- **Does your app collect or share required user data?** **Yes** (solely via Google Mobile Ads SDK for advertising/analytics/fraud prevention).
- **Encrypted in transit?** **Yes** (HTTPS/TLS via Google Mobile Ads).
- **Data deletion provided?** **Yes**
  - *Data deletion URL:* `https://ghori-apps.github.io/fruit-cutter/privacy.html#data-deletion`
- **Data Types Breakdown:**
  - **Device or other IDs:** Collected = Yes, Shared = Yes (AdMob Advertising ID), Purposes = Advertising or marketing, Fraud prevention.
  - **App Activity / Diagnostics:** Collected = Yes (AdMob SDK diagnostics), Shared = Yes, Purposes = Analytics & App functionality.

## 8. Advertising ID
- **Does your app use Advertising ID?** **Yes** (for Advertising/marketing & Analytics/frequency capping).

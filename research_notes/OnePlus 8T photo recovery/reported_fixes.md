# OnePlus 8T stuck after boot with spinner: reported causes and fixes that kept data

(Saved by coordinator from researcher's returned text. The researcher's page fetches were blocked for community.oneplus.com, xdaforums.com, gizmochina.com and android.googlesource.com, so findings come from search-result summaries. No Reddit threads came up. No source matched the whole symptom set, and every fix has only 1–2 reports.)

## 1. Causes
Takeaway: The closest match is a phone that booted but never unlocked its encrypted user data. On file-based encryption (FBE), credential-encrypted (CE) storage stays locked until the lockscreen PIN is entered. If the lockscreen (keyguard, part of SystemUI) never appears or fails, the phone sits on a bare "Phone is starting"/FallbackHome screen with a spinner, and Settings, launcher, Wi-Fi and USB handling fail. Plausible triggers: battery drained to zero (clock reset to 1 Jan), a half-applied OTA, or a storage/board fault. No source ties these to this exact symptom on the 8T.

- Android Direct Boot: CE storage only available after unlock; code reading it before unlock fails. https://developer.android.com/privacy-and-security/direct-boot
- Closest analogue (not OnePlus): SystemUI missed its 10s start timeout; no lockscreen, encrypted data stayed locked, black desktop. Starting SystemUI over adb brought the lockscreen up, PIN entered, data kept; "not reliable on reboot". https://github.com/noobexon1/XposedFakeLocation/issues/71
- Stuck at FallbackHome because a service read CE storage before unlock (Android 9 projector). https://github.com/pengchujin/aerial-tv/issues/1213
- Lockscreen crash at boot causing SystemUI crash loop (Android 8.1). https://github.com/immichFrame/ImmichFrame_Android/issues/68
- 8T on LineageOS 20 stuck on "Phone is starting", tied to lockscreen; factory reset. https://xdaforums.com/t/oneplus-8t-stuck-phone-is-starting-lineageos-20.4608379/
- OnePlus Community "Stuck in Phone is Starting": one user fixed by updating OnePlus Launcher; another's encrypted phone rejected the password. https://community.oneplus.com/threads/stuck-in-phone-is-starting.1411006/
- 8T Cyberpunk Edition stuck on boot animation after OTAs; recovered with MSM tool (wipes data). https://xdaforums.com/t/oneplus-8t-cyberpunk-edition.4197621/
- OxygenOS 13 F.15 "restart error" while updating 8/8T: workaround enable automatic system updates in Developer options and retry. Update error, not stuck boot. https://community.oneplus.com/thread/1232965770578231300
- OTA bootloops in 2026 only hit OnePlus 11–15 and Nord CE6 (OxygenOS 16.0.5/16.0.7). https://www.notebookcheck.net/OnePlus-says-OxygenOS-bootloop-issue-is-fixed-rollout-resumes-for-OnePlus-15-13-series-and-Nord-CE6.1299279.0.html
- Hardware causes in 8Ts that would not power on: PMIC failure, USB-C short. https://rewa.tech/one-plus-8t-cannot-boot-repair/ ; https://xdaforums.com/t/oneplus-8t-doesnt-turn-on.4677516/

Inferences: Safe mode not helping points away from third-party apps, toward SystemUI/lockscreen, OTA mismatch or storage. Degraded UFS or corrupted /data could look the same; unconfirmed for 8T.

## 2. Fixes that worked without data loss (none with more than two confirmations)
- Update OnePlus Launcher from Play Store reached via the notification shade (1 user; another couldn't). community.oneplus.com 1411006
- Wait, then exit recovery (8 Pro): after ~1 hour a password keyboard appeared; Language → Exit → Reboot fixed it. A reply suggested entering lockscreen PIN at that prompt. https://community.oneplus.com/threads/oneplus-8-pro-boot-up-error.1459179/
- Force restart Power + Vol-down "got me unstuck" (but user reset anyway). https://community.oneplus.com/threads/stuck-on-boot.1278950/
- 8T at 0% not starting: OnePlus support advised leaving it uncharged ~12 h, then charge on official charger and retry. https://community.oneplus.com/thread/111226
- Generic: charge, force reboot, remove accessories/SIM, wipe cache. https://www.guidingtech.com/top-6-ways-to-fix-android-phone-stuck-on-boot/
- Ensure only one default launcher (general XDA). https://xdaforums.com/t/phone-stuck-on-phone-is-starting-screen.3887450/
- Start SystemUI over adb (needs prior USB debugging authorization). GitHub #71
- OnePlus official: clear cache, back up, flash latest OS, else after-sales service. https://service.oneplus.com/ee/search/search-detail?id=op443

Inferences: Non-destructive order: charge for hours; leave on spinner 1–2 h in case a PIN prompt appears; force restart; look for PIN entry from shade; Wi-Fi/SIM for clock sync (unsupported). Launcher fix needs Play Store to open from shade — unlikely here since Settings won't open. Stock 8T recovery has no cache wipe. Never Format data: destroys encryption keys; photos unrecoverable.

## 3. "Plain AOSP UI with spinner" meaning
Mechanistically: Android shows bare FallbackHome until CE storage unlocks. Likely meaning: encrypted data never unlocked (genuine decryption failure, or no lockscreen appearing to take the PIN). If a PIN prompt appears and accepts the PIN, data is likely intact; if rejected, keystore/data corruption likely. No OnePlus statement confirms.

## 4. Recall / known defect
No recall or free repair for 8/8 Pro/8T/9R boot or motherboard failures. 2024 dead-motherboard reports centered on 9 Pro and 10 Pro (~₹42,000 paid repairs). 8T covered only by lifetime green-line screen warranty. ETV Bharat (Oct 2024) claimed OnePlus acknowledged motherboard failures in "8 and 9 series" — unverified.
Sources: phonearena.com/news/oneplus-10-pro-problems-reported_id161899 ; smartprix ; trak.in ; gizmochina.com/2024/08/29/oneplus-motherboard-crisis-company-breaks-silence/ ; etvbharat ; https://www.oneplus.in/rcc/lifetimedisplaywarranty ; androidauthority.com/oneplus-green-line-display-lifetime-warranty-3353701
Inference: a board fault more typically leaves the phone dead or looping; stable UI with working shade points toward software/storage state.

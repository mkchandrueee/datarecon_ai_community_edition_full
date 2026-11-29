# OnePlus 8T photo recovery: existing backups and OnePlus India service process

Scope: OnePlus 8T (KB2001), locked bootloader, stuck at boot spinner, Tamil Nadu user with a Windows laptop. Google account shows the device last active on April 25 (about 7 months before today, 2026-11-29).

Method note: direct page fetches failed because support.google.com, service.oneplus.com and cloud.oppo.com are not on this session's network allowlist. Every finding below comes from search-result summaries of those pages and of other sources. Wording should be re-checked on the live pages before final publication. Search results did not include any Reddit (r/oneplus, r/india) threads or Gadgets 360 coverage.

## Q1. Google Photos / Google One / Google Drive: is anything already backed up, and how to check from a laptop

### Takeaway
The most likely backup is Google Photos. If backup was on, photos up to about April 25 should be at photos.google.com, and Photos content is exempt from Google's 57-day inactive-device deletion. The Android/Google One device backup (app data, settings, SMS) has almost certainly been erased, since the device has been inactive for more than 57 days. You can only view that backup's metadata, never open files from it.

### Cited Findings
- Google's help documentation says backup data, except what goes to Google Photos, is erased if the device goes unused for 57 days or if backups are turned off. Older 2017 coverage cited 60 days. — [Google One Help: Back up your device](https://support.google.com/googleone/answer/9149304?hl=en); [Digital Trends](https://www.digitaltrends.com/phones/android-inactive-device-backups/); [BetaNews 2017](https://betanews.com/2017/09/16/google-deletes-android-backups/)
- Google starts a deletion countdown in Drive after about two weeks of device inactivity. Using the device or signing in on a new device resets it. — [Digital Trends](https://digitaltrends.com/mobile/android-inactive-device-backups); [9to5Google](https://9to5google.com/2016/12/08/google-drive-manage-android-device-backups/)
- Deleted device backups cannot be recovered. — [Android Police](https://www.androidpolice.com/2019/09/19/google-one-subscribers-will-have-their-inactive-android-backups-axed-just-like-everyone-else/?amp); [PhoneScoop](https://www.phonescoop.com/articles/article.php?a=19587)
- To view device backups on a computer: go to Google One (one.google.com), scroll to "Backup" and click View. You can check which data and apps a backup contains, but creating, managing or deleting backups needs a mobile device. — [Google One Help: Back up your device](https://support.google.com/googleone/answer/9149304?hl=en)
- Drive's web interface moved device and app backups under Storage in 2020. In the web view you can preview a backup's information and delete it, but you cannot open the files inside. — [9to5Google 2020](https://9to5google.com/2020/02/09/google-drive-backups/); [TechRepublic](https://www.techrepublic.com/de/article/how-to-easily-manage-your-device-backups-on-google-drive/)
- "Backup by Google One" on Android has a separate "Photos & videos" toggle, which runs through Google Photos. Turning off device backup deletes the backups, but photos and videos already backed up stay in Google Photos. — [Google Drive Help: Where your phone data is stored](https://support.google.com/drive/answer/7070690); [9to5Google 2021](https://9to5google.com/2021/07/21/backup-by-google-one-android/)
- Google One device backup was announced as covering original-quality photos and videos, plus MMS. — [Google blog](https://blog.google/products/google-one/new-phone-backup/); [VentureBeat](https://venturebeat.com/cloud/google-one-now-backs-up-texts-original-quality-photos-and-videos-on-android)
- Backed-up photos are private to the signed-in account, and a phone backs up to only one Google account at a time. — [Google Photos Help: Back up photos & videos](https://support.google.com/photos/answer/6193313?hl=en)
- To check whether a given photo is backed up from a computer: open it at photos.google.com, click Info, and look for a "Backed up" status. This comes from a third-party guide. Google's own status-check page describes the Android app. — [Android Authority](https://androidauthority.com/google-photos-backups-check-1133395); [Google Photos Help: Check your backup](https://support.google.com/photos/answer/9343402?hl=en)
- Google Takeout can export the Photos library. Large libraries are split into several archives, archives expire after about 7 days, and Takeout cannot return permanently deleted items. — [Make Tech Easier](https://maketecheasier.com/backup-google-photos-computer); [Google Photos Help: Find lost photos](https://support.google.com/photos/answer/6306652)
- Original-quality photos count toward the 15 GB free quota, and so do Storage saver photos uploaded after 1 June 2021. If storage is full, new backups stop. — [Google One Help: existing storage](https://support.google.com/googleone/answer/9004014?hl=en_na); [Google Photos Help: Manage storage](https://support.google.com/photos/answer/9284827)

### Inferences
- Laptop check, in order:
  1. photos.google.com: sort by date and look for photos from shortly before April 25.
  2. Also check photos.google.com/trash (trash is kept for about 60 days in Google's standard policy; not verified in this research) and the Archive and Locked Folder views. Locked Folder content may not back up.
  3. one.google.com/storage: if Google Photos usage is large, backup was probably on.
  4. one.google.com, then Backup, then View: confirm whether any OnePlus 8T backup still exists. It probably doesn't.
  5. Google Takeout (takeout.google.com) to download everything.
- If the account hit its 15 GB limit before April, backup may have stopped earlier. Look for the date of the latest photo in the library.
- Keeping the dead phone off does not threaten Google Photos content. It only matters for the device backup, which is likely already gone.

### Gaps
- Could not fetch Google's current support pages directly to confirm exact menu labels (e.g. whether Drive still shows a "Backups" view at drive.google.com/drive/backups).
- Could not confirm whether Google Photos on the web shows a per-device "last backup" timestamp. Search results suggest it doesn't.

## Q2. WhatsApp, OnePlus/HeyTap/O+ Cloud, Gallery sync, other apps, and chat partners

### Takeaway
A WhatsApp Google Drive backup includes photos, but it can't be browsed from a laptop. It can only be restored into WhatsApp on a phone with the same number, so a spare Android phone is the practical route. OnePlus/HeyTap cloud sync for photos was shut down "in certain regions" from 16 Oct 2023, and India's status is unconfirmed. Photos sent to friends over WhatsApp and photos posted to Instagram or similar apps are independent copies.

### Cited Findings
- WhatsApp Google Drive backups always include chat history, voice messages and photos. Videos are optional. — [EaseUS (vendor)](https://mobi.easeus.com/whatsapp-transfer/how-to-check-whatsapp-backup-on-google-drive.html); [TechCrunch 2015](https://techcrunch.com/2015/10/07/you-can-now-backup-whatsapp-messages-photos-and-videos-to-google-drive)
- WhatsApp backup files sit in a hidden, protected part of Drive. Drive settings let you manage them but not view their contents, and end-to-end encrypted backups need the user's password or key. — [EaseUS (vendor)](https://mobi.easeus.com/whatsapp-transfer/how-to-check-whatsapp-backup-on-google-drive.html); [Notebookcheck](https://www.notebookcheck.net/Android-backups-are-now-manageable-in-Google-Drive-sort-of.187308.0.html)
- Paid third-party tools (Elcomsoft, Dr.Fone, MobileTrans, etc.) claim to view or export WhatsApp Drive backups on a PC. Elcomsoft says that without full decryption only Media and Contacts are accessible. These tools carry privacy and security risk. — [Elcomsoft help](https://www.elcomsoft.com/help/en/emfb/working_with_data_from_google_.html); [Wondershare](https://mobiletrans.wondershare.com/whatsapp/access-whatsapp-backup-on-google-drive-or-icloud.html)
- HeyTap (OPPO) Cloud notice dated 15 Sep 2023: Cloud sync (Photos, Recorder, Private Safe), Cloud backup and Cloud drive to be discontinued "in certain regions" from 16 Oct 2023. Paid subscribers are refunded, and users are pointed to the HeyTap Cloud app and website to download data. The notice lists a OnePlus India support contact but doesn't clearly name India as affected. — [cloud.oppo.com service closure](https://cloud.oppo.com/serviceclosure.html) (search summary only; direct fetch blocked)
- HeyTap US account services closed on 28 Sep 2025. OnePlus said this would not affect OnePlus accounts. — [9to5Google](https://9to5google.com/2025/09/23/oneplus-is-making-account-changes-for-us-users-amid-heytap-shutdown/); [Android Authority](https://www.androidauthority.com/oneplus-statement-heytap-discontinuation-3600104)
- In July 2026 OnePlus confirmed it would stop new launches in the US and Europe, and said India is unaffected for now. Bloomberg reported a possible India exit in 2027, which OnePlus India denies. — [Free Press Journal](https://www.freepressjournal.in/tech/should-you-still-buy-a-oneplus-phone-in-india-here-is-what-is-actually-happening); [Outlook Business](https://www.outlookbusiness.com/corporate/oneplus-us-europe-exit-explained-will-it-impact-india-operations); [Storyboard18](https://www.storyboard18.com/brand-marketing/oneplus-denies-shutdown-rumours-as-india-ceo-breaks-silence-88002.htm)

### Inferences
- WhatsApp route: on a spare or borrowed Android phone, install WhatsApp, register the same number with the SIM from the 8T, sign into the same Google account, and choose "Restore". Received and sent media should come back up to the last backup date. This is general knowledge of how WhatsApp restore works; no WhatsApp help page was fetched.
- Before trying a restore, a quick check: in Drive on the web, Settings, then Manage apps, shows whether WhatsApp has hidden app data. This is general knowledge; not verified this session.
- Photos the user sent in WhatsApp chats exist on the recipients' phones, unless they deleted them or media auto-download was off. Recipients can forward or export them back. WhatsApp compresses images unless they were sent as "document" or HD.
- Other copies to check from the laptop: Instagram (Your activity, then Download your information), Facebook (Download your information), Telegram Desktop (cloud-stored chats are fully accessible), Gmail attachments, Google Drive uploads, any OneDrive/Dropbox camera upload, and photos shared to family albums.
- The OnePlus Gallery app on OxygenOS 11–13 had no separate Gallery cloud except via OnePlus/HeyTap Cloud. Given the 2023 regional shutdown, this is unlikely to hold recent photos. The user can try signing into the OnePlus/HeyTap cloud website with their OnePlus account to check. The exact current URL for India was not confirmed.

### Gaps
- No source confirmed whether OnePlus Cloud / HeyTap Cloud photo sync was ever active for Indian OnePlus 8T users, or whether it shut down in India in 2023. There is also no confirmed current India login URL.
- No WhatsApp official help page was retrieved. Restore steps above come from general knowledge.
- No Reddit or OnePlus Community India threads were found on this point.

## Q3. OnePlus India service centres: data-preserving reflash, charges, data-loss policy, booking, Tamil Nadu locations

### Takeaway
OnePlus India offers a free software upgrade as a service. Its official repair page explicitly says data may be lost, that it isn't responsible for lost data, and that staff will phone the customer for permission before erasing. That call is the user's chance to refuse a wipe and ask for an "upgrade/update flash without data erase". No source confirmed that Indian service centres reliably preserve userdata when reflashing a phone stuck at boot.

### Cited Findings
- OnePlus India's service terms list "free software upgrade" among free services, with free send-in repair and phone cleaning. Customers must back up data before repair, and the centre isn't responsible for data loss. — [OnePlus India service terms](https://service.oneplus.com/in/open-service/open/terms-conditions) (search summary; direct fetch blocked)
- OnePlus India's repair page says data may be lost during repair and OnePlus isn't responsible if you didn't back up. Before repair, OnePlus asks by phone for permission to erase data if needed, and won't proceed without your reply, which can lengthen the repair. — [OnePlus India Repair Service](https://www.oneplus.in/support/repair)
- The same page advises backing up, removing the security lock and resetting before sending a device in. That is impossible for a phone that won't boot. — [OnePlus India Repair Service](https://www.oneplus.in/support/repair)
- Booking: raise a service request on oneplus.in/support/repair or in the OnePlus Store app. Free pick-up and drop through authorised logistics. Walk-in repairs take about 1–2 hours, pick-up repairs 5–7 days. — [OnePlus India Repair Service](https://www.oneplus.in/support/repair); [NewsBytes (doorstep)](https://www.newsbytesapp.com/news/science/oneplus-expands-free-doorstep-smartphone-repair-service-in-india/story)
- Out-of-warranty spare-part and service charges are published at oneplus.in/support/repair-pricing. — [OnePlus India repair pricing](https://www.oneplus.in/support/repair-pricing/details)
- OnePlus India customer care: 1800 102 8411. WhatsApp: +91-9289606888. Email: OnePluscare@oneplus.com. — [oneplus.in product page](https://www.oneplus.in/product/oneplus-buds-pro?from=head); [oneplus.in product page](https://www.oneplus.in/product/oneplus-7t-3d-tempered-glass-screen-protector)
- Chennai: OnePlus Exclusive Service Centres in Srinivasa Nagar and T. Nagar are confirmed on OnePlus's own store pages. Third-party guides also list Adyar and Mount Road. — [OnePlus ESC Srinivasa Nagar](https://experiencestores.oneplus.in/oneplus-exclusive-service-centre-mobile-phone-shop-srinivasa-nagar-chennai-395649/Contact-Us); [OnePlus ESC T. Nagar](https://experiencestores.oneplus.in/oneplus-exclusive-service-center-mobile-phone-shop-t-nagar-chennai-412084/Contact-Us); [Bajaj Finserv guide](https://www.bajajfinserv.in/oneplus-service-center-in-chennai)
- Coimbatore: Gandhipuram / Sathy Road (phone 9944665925). Madurai: Krishnarayar Tank Street (phone 9003306225) per one guide, Munichalai per another. Both are third-party and conflict. — [TechnoSports](https://technosports.co.in/oneplus-service-center-near-me-in-india/?amp=1); [Techlomedia](https://gadgets.techlomedia.in/service-center/oneplus/2)
- OnePlus has been adding service capacity in India: a reported ~50% expansion, plus repairs at OPPO service centres reportedly from April 2026. — [Beebom](https://gadgets.beebom.com/news/oneplus-expands-india-service-network-amid-shutdown-rumours); [search summary of OnePlus support news]
- A June 2025 OnePlus India service camp offered free check-ups, free software updates and no service charge on select out-of-warranty repairs. It has ended. — search-result summary of OnePlus India support pages (no standalone URL retrieved)
- OnePlus's official troubleshooting guidance for a phone stuck at the logo is to clear the cache, back up data and flash the latest OS. That page is OnePlus Malta, but the guidance is global. — [OnePlus support (MT)](https://oneplus.com/mt/support/answer/detail/op352); [OnePlus India troubleshooting](https://www.oneplus.com/in/support/troubleshooting)
- An independent repair blog says a careful flash of only boot/system partitions, leaving userdata alone, often fixes a corrupt system. Another guide says the OnePlus MSM Download Tool (EDL) route wipes data. The two sources conflict on which methods are safe. Remote unbrick access reportedly sits only with authorised centres (anecdotal XDA thread). — [mdrepairs](https://mdrepairs.com/blog/oneplus-wont-turn-on-data-recovery/); [androidexperto](https://androidexperto.com/how-to-fix-oneplus-bootloop-soft-brick-5-methods-video/); [XDA OP15 thread](https://xdaforums.com/t/bricked-op-15.4776216/)
- An Indian user on OnePlus Community reported that an authorised centre reflashed firmware to revive a boot-looped phone. Data retention wasn't stated. — [OnePlus Community thread](https://community.oneplus.com/thread/113001)

### Inferences
- What to say at the centre (Tamil or English):
  - "I need my data. Please do NOT erase or factory reset. Only attempt a software update / OTA reflash that keeps user data. If a data erase is needed, call me first and I will refuse."
  - Ask them to write "No data wipe – customer does not consent to data erase" on the job sheet.
  - Ask for the job sheet / service request number.
  - Prefer a walk-in at an Exclusive Service Centre over pick-up, so you can discuss it in person and take the phone back if they insist on a wipe.
- A reflash that keeps data on a locked-bootloader phone is technically possible: an official full OTA package can be sideloaded via stock recovery (recovery mode, then "install from storage/ADB" if offered), or a service tool can flash system partitions without touching userdata. The MSM/EDL tool commonly used by centres does wipe userdata. Whether a given technician will try the data-safe path is not guaranteed.
- The 8T is long out of warranty (launched Oct 2020). Expect a diagnosis or service charge, but software service is listed as free. No 2025–26 rupee figure for software service on out-of-warranty phones was found.
- Before handing the phone over, the user should note the Google account and the phone's PIN. On first boot after any repair, the screen lock credential is needed to decrypt data.

### Gaps
- No primary source states whether Indian OnePlus centres offer a named "upgrade without format" option, or gives success rates for data-safe flashing.
- No confirmed 2025–26 charge for an out-of-warranty software flash on a OnePlus 8T.
- Coimbatore/Madurai addresses are from third-party directories and conflict. Verify via the 1800 102 8411 line or the oneplus.in service-centre locator.
- No Gadgets 360 or Reddit India reports were found.

## Q4. If the centre declares a motherboard/storage fault: options, costs, third-party data recovery in India

### Takeaway
A OnePlus motherboard replacement means the photos are gone, because the UFS storage on the old board is file-based-encrypted and tied to that board. For newer flagships, Indian centres have reportedly quoted roughly Rs 27,000–42,000. The 8T is covered by OnePlus's green-line programme, which is a display issue, not a boot issue. The only realistic data route after a board diagnosis is board-level repair of the original board (not chip-off) at a specialist lab, using the user's PIN. No Indian lab publishes success rates for encrypted Android.

### Cited Findings
- Indian users reported OnePlus service-centre quotes of about Rs 42,000 (OnePlus 10 Pro) and about Rs 27,000 (OnePlus 9 Pro) for dead-motherboard repair. OnePlus said in Sept 2024 the issue wasn't widespread. — [Digit](https://www.digit.in/news/mobile-phones/old-oneplus-flagships-facing-bricking-issues-service-center-asking-over-rs-40000-for-repair.html); [Smartprix](https://us.smartprix.com/bytes/motherboard-issues-back-to-haunt-oneplus-10-pro-and-9-pro-users-₹42000-to-repair-a-₹44499-phone); [Trak.in](https://trak.in/stories/oneplus-10-pro-user-asked-to-pay-rs-42000-for-motherboard-repair/); [The Tech Outlook](https://thetechoutlook.com/?p=198010)
- No published OnePlus 8T motherboard price was found. OnePlus India's repair-pricing page is the official source. — [OnePlus India repair pricing](https://www.oneplus.in/support/repair-pricing/details); [Smartprix motherboard cost list](https://www.smartprix.com/bytes/motherboard-replacement-cost-of-various-phones-in-india/)
- OnePlus's green-line programme covers the OnePlus 8 Pro, 8T, 9 and 9R. This concerns the display, not boot. — [Smartprix / search summary](https://www.smartprix.com/bytes/motherboard-replacement-cost-of-various-phones-in-india/); [PhoneArena](https://www.phonearena.com/news/oneplus-offers-free-screen-upgrade-for-select-models-in-india-but-may-expand-program-globally_id160905)
- A repair blog says that with OnePlus warranty repair the board is replaced and the data goes with the old board. — [mdrepairs](https://mdrepairs.com/blog/oneplus-wont-turn-on-data-recovery/)
- Chip-off from a modern Android phone usually won't decrypt, because file-based encryption keys sit in secure hardware on the SoC. The lab publishes no success rate. — [Desert Data Recovery](https://www.desertdatarecovery.com/android-ufs-chip-off-wont-decrypt-fbe/)
- A dead Android board usually still holds intact encrypted data. The viable route is repairing the original board until it boots, then entering the owner's credential to unlock the credential-encrypted storage. US pricing starts from about $500, "no data, no fee". — [Rossmann Group: Android data recovery](https://rossmanngroup.com/services/android-data-recovery); [Rossmann Group: dead Samsung](https://rossmanngroup.com/how-do-i-recover-data-from-a-dead-samsung-phone)
- An Indian guide says chip-off has roughly 60–80% success on unencrypted storage with controller failure only, "significantly lower" for hardware-encrypted NAND. It quotes Rs 15,000–40,000 for chip-off, for laptops, not phones. — [Laptop Repair World (Hyderabad)](https://www.laptoprepairworld.com/blog/nand-chip-off-data-recovery-india/)
- Stellar Data Recovery has a Chennai lab (Anna Salai, Nandanam) with a Class 100 clean room and lists cell-phone recovery. This is vendor marketing, with no mobile pricing or success rate. — [Stellar (Trichy/Chennai locations page)](https://stellarinfo.co.in/locations/data-recovery-trichy.php)
- Chennai independents listing mobile or board-level recovery include Raminfotech Data Recovery (Vadapalani), Laptech Solutions (SRM Nagar) and Circuit Blue (Nolambur). These are directory listings only, unverified. — [Raminfotech blog](https://datarecoverychennaicoin.blogspot.com/2019/10/professional-mobile-data-recovery-and.html); [IndiaMART Laptech](https://m.indiamart.com/laptechsolutions/data-recovery-services.html); [IndiaMART Circuit Blue](https://m.indiamart.com/circuit-blue/products-and-services.html)

### Inferences
- If the centre says "motherboard issue", the user should decline board replacement if photos matter more than the phone, and ask for the phone back unrepaired. Once the board is swapped, the old board is usually kept by the centre and the data is unrecoverable.
- Questions to ask any third-party lab:
  - Do you do board-level repair to boot the original board, as opposed to chip-off?
  - Have you recovered from Snapdragon 865 / OnePlus 8-series phones with file-based encryption?
  - Do you offer "no data, no fee"?
  - Will you need my PIN?
  Any lab promising chip-off recovery from an encrypted 8T should be treated sceptically.
- Rough realistic expectations: a pure software fault (failed OTA, corrupt system) has decent odds with a data-safe flash. A board fault has modest odds, and only with skilled board repair. A failed UFS chip is near-zero.

### Gaps
- No Indian lab publishes success rates or prices for encrypted Android board-level recovery. No Indian lab with documented OnePlus 8T recoveries was found.
- No official OnePlus 8T motherboard price (2025–26) was found.
- Whether OnePlus India returns the old board to the customer on request was not found.

# Technical no-wipe routes to extract photos from a OnePlus 8T (KB2001, kebab, SM8250) stuck at boot with a locked bootloader

Research method note: WebFetch was blocked in this session for xdaforums.com, droidwin.com, thecustomdroid.com and source.android.com (DNS refused by the sandbox network policy), so all findings below come from search-result extracts of those pages, not full-page reads. Quotes are as the search tool returned them; some fine detail (exact post dates, full reply chains) could not be verified. Allowing those hosts would let a follow-up pass confirm them.

## Q1. Does the OxygenOS 12/13/14 stock recovery on the 8T expose ADB (sideload/shell) or "Install from storage / local upgrade"? Did OxygenOS 11 recovery?

### Takeaway
No. The ColorOS-style "Ver 1.2" recovery used on the 8T from OxygenOS 12 onward offers only Format data / Reboot / Power off / Advanced (reboot to fastboot or recovery), and in some error states an "Online update (keep data)" prompt. It has no adb sideload, no adb shell and no install-from-storage. Even the older OxygenOS 11 recovery on OnePlus A/B devices had adb disabled. Every way to add adb to stock recovery requires flashing a modified image, which a locked bootloader refuses.

### Cited Findings
- A locked KB2003 (8T) owner with a bootloop after an OTA reported that recovery offered only "Format data, Reboot, and Power off". That matches the user's menu exactly — [XDA: OnePlus 8T (KB2003) bootloop after OTA — need data-preserving recovery options](https://xdaforums.com/t/help-oneplus-8t-kb2003-bootloop-after-ota-update-need-data-preserving-recovery-options.4765616/)
- The XDA guide "[Guide] Enable ADB on the stock OxygenOS recovery" says "OnePlus disabled adb sideload in their A/B devices". It also notes that from the OnePlus 8, OnePlus brought back a dedicated recovery partition while still using A/B — [XDA guide](https://xdaforums.com/t/guide-enable-adb-on-the-stock-oxygenos-recovery.4179839/)
- The 8T is a Virtual A/B device with a dedicated recovery partition — [TWRP: OnePlus 8T](https://twrp.me/oneplus/oneplus8t.html)
- To enable adb in stock recovery, the community method extracts recovery.img from firmware, repacks it with Android Image Kitchen, changes ro.debuggable from 0 to 1, then flashes or `fastboot boot`s it. A commenter with a never-unlocked 8T asked how to do this while locked, and the result showed no answer — [droidwin mirror: Enable and Use ADB Commands in OnePlus Stock Recovery](https://droidwinom.pages.dev/posts/enable-and-use-adb-commands-in-oneplus-stock-recovery)
- One general factory-image guide says OnePlus removed the option to sideload OTA updates manually from stock OxygenOS recovery on more recent phones. Without Local Upgrade or a custom recovery, it says, there is no route back to stock. The passage does not name the 8T — [The Custom Droid: Fastboot-flashable factory image guide](https://thecustomdroid.com/oneplus-factory-image-creation-guide)
- An older 8/8 Pro/8T Android 12 beta-era guide tells users to choose "Install from ADB" in stock recovery. This conflicts with the above. It appears to be outdated or beta-specific, since no 2022+ report on stable OxygenOS 12–14 shows such an entry — [droidwin](https://droidwin.com/?p=4006)
- Older-style OnePlus stock recovery (OxygenOS 10/11 era) had a wipe menu with "Erase everything (Music, pics etc.)" versus a lesser reset. It did not have an install-from-storage entry in the reports found — [community.e.foundation: /e/OS to stock on OnePlus](https://community.e.foundation/t/e-os-to-stock-rom-on-your-smartphone-using-gnu-linux-oneplus-edition/14358)
- A separate 8T thread reports a recovery screen reading: "Kindly reminder: sytem error, after selecting language, please select Online update (keep data) to reovery system". The poster could not find a way to keep data. A reply said a locked device that can't boot either slot needs the MSM Tool — [XDA: OnePlus 8T reboot loop into recovery mode](https://xdaforums.com/t/oneplus-8t-reboot-loop-into-recovery-mode.4666978/); also [XDA: Bricked OnePlus 8T (device state locked) data recovery](https://xdaforums.com/t/bricked-oneplus-8t-device-state-locked-data-recovery.4449445/)
- Custom recoveries (OrangeFox, LineageOS and /e/OS recovery) do offer adb sideload, adb ("Advanced » Enable adb") and data decryption on kebab, but they require an unlocked bootloader — [OrangeFox thread](https://xdaforums.com/t/recovery-unofficial-orangefox-recovery-project-oneplus-8t-9r-07-may-2026.4391139/page-15), [/e/OS kebab install](https://wiki.e.foundation/devices/kebab/install), [LineageOS kebab install](https://wiki.lineageos.org/devices/kebab/install/variant1/)

### Inferences
- Verdict: stock recovery is a dead end for adb or file access on this phone. Its only useful feature is "Online update (keep data)", which some OPlus recovery builds show (usually with Wi-Fi). It is worth checking whether the user's recovery offers it, for example after choosing a language or under the error prompt. On ColorOS-family recoveries it re-downloads and reinstalls the system while keeping /data. That is the only first-party, no-wipe reinstall route, but no source confirmed that it worked on an 8T.
- "Format data" must never be selected. It wipes /data and destroys the FBE keys, so it is irreversible.

### Gaps
- I found no source that confirms whether the 8T "Ver 1.2" recovery offers Online update / Wi-Fi reinstall in normal operation, or only when it detects a system error. I also found no success report for it on the 8T.
- No primary screenshot of the OxygenOS 11 stock recovery menu on the 8T was retrieved.

## Q2. In a partial boot, is adb available if USB debugging was previously authorized? Can MTP or adb be enabled without Settings?

### Takeaway
If USB debugging was on and this PC's RSA key was already authorized, `adb devices` could work in a partial boot, because adbd starts early in boot. That is the single most valuable no-wipe test. If debugging was never enabled, nothing found allows turning it or MTP on without Settings or Developer options. Quick-settings tiles for developer options exist only after Developer options have been enabled.

### Cited Findings
- Community guides say some devices still accept a previously trusted PC for ADB when Settings is unreachable, and that `adb pull /sdcard/DCIM` copies photos once ADB connects. This is general guidance, not 8T-specific — [summarised from bootloop data-recovery guides, e.g. Darwin's Data](https://darwinsdata.com/how-to-recover-data-from-android-stuck-in-boot-loop/), [XDA: recover photos from phone stuck at boot logo](https://xdaforums.com/t/q-how-to-recover-photos-from-phone-stuck-at-boot-logo-before-factory-reset.3080496/)
- Credential-encrypted (CE) storage, which holds the user's photos in /data/media, is "only available after the user has unlocked the device". Device-encrypted (DE) storage is available during Direct Boot — [AOSP: File-based encryption](https://source.android.com/docs/security/features/encryption/file-based)
- Claims that adb works from stock recovery "without USB debugging" do not apply to OnePlus A/B stock recovery, where adb is disabled — [XDA guide: Enable ADB on the stock OxygenOS recovery](https://xdaforums.com/t/guide-enable-adb-on-the-stock-oxygenos-recovery.4179839/)

### Inferences
- Test order: connect to a PC with platform-tools and run `adb devices`. A result of "device" means pull DCIM right away. "unauthorized" means the key was never accepted, and the prompt needs an interactive UI, which this phone lacks. An empty result means debugging is off.
- Whether photos are reachable depends on CE unlock. If the phone shows a lock screen and the PIN/pattern has been entered at least once since boot, CE is unlocked and `adb pull /sdcard/DCIM` or MTP could work. If the PIN was never accepted (an endless spinner before the keyguard), /sdcard is still encrypted even with adb.
- No USB notification appearing suggests that SystemUI and the USB/MTP stack (part of the system server and MediaProvider) are not fully up. MTP cannot be forced on from the shade without the "USB preferences" notification. With adb authorized, `adb shell svc usb setFunctions mtp` exists in AOSP, but that needs adb in the first place. (This comes from AOSP tooling knowledge. No source was fetched to confirm it.)
- Other partial-boot levers worth trying, which are no-wipe and low-risk:
  - If the shade has "Screen cast", "Hotspot" or a working network, check whether Google Photos or OnePlus Cloud backup already hold the photos.
  - A USB-C OTG keyboard plus a shortcut won't help, because there is no keyboard shortcut that enables debugging.

### Gaps
- No 8T-specific report was found confirming adb authorization persisting into a SystemUI-only partial boot.
- No source documents enabling MTP or USB debugging from quick settings without Developer options having been enabled first.

## Q3. Which fastboot commands work on a locked OnePlus 8T, and can anything be done without `flashing unlock`?

### Takeaway
On a locked 8T, fastboot is read-only for practical purposes. `getvar` and `reboot` (including `reboot fastboot`, `reboot recovery` and `reboot edl` on some builds) work. `flash`, `boot` (temporary boot), `--set-active` slot switching, `erase` and fastbootd flashing are refused with "... is not allowed in Lock State". `flashing unlock` needs OEM unlocking enabled in Developer options, which was likely never done, and it wipes userdata by design. Nothing in fastboot can extract data on a locked device.

### Cited Findings
- On a locked 8T (KB2003), slot switching was refused with "slot change is not allowed in lock state" — [XDA: OnePlus 8T (KB2003) bootloop after OTA](https://xdaforums.com/t/help-oneplus-8t-kb2003-bootloop-after-ota-update-need-data-preserving-recovery-options.4765616/)
- On a locked OnePlus 7 Pro, `fastboot --set-active=a` failed with "Slot Change is not allowed in Lock State". On a OnePlus 5, `fastboot boot recovery.img` failed with "boot is not allowed in Lock State" — [XDA: OnePlus 7 Pro stuck in boot loop](https://xdaforums.com/t/oneplus-7-pro-12-256-india-stuck-in-boot-loop.4763410/), [XDA: unlock bootloader on non-bootable phone](https://xdaforums.com/t/how-to-unlock-bootloader-on-a-non-bootable-phone-fastboot-and-edl-work-recovery-doesnt.4798845/)
- "Flashing is not allowed in Lock State" means the bootloader is locked. Advice to flash in fastbootd instead is unverified for locked devices — [DroidWin: Flashing is not allowed in Lock State](https://droidwin.com/flashing-is-not-allowed-in-lock-state-fix/)
- A locked bootloader keeps users from flashing the bootloader or device partitions. Devices should reject `fastboot flashing unlock` unless get_unlock_ability is 1, which the user sets with the OEM unlocking toggle in Developer options. Unlocking requires physical confirmation, and after the user approves, the device performs a factory data reset — [AOSP: Lock and unlock the bootloader](https://source.android.com/docs/core/architecture/bootloader/locking_unlocking)
- An older 8T thread describes a fastbootd sequence where the wipe command fails on a locked bootloader but a slot switch still happens. It is described as about 4 years old and not data-preserving — [XDA: OP8T Bootloop Recovery Options](https://xdaforums.com/t/op8t-bootloop-recovery-options.4387949/)
- A locked-8T owner was told the only route without unlocking is flashing .img files from the official full update.zip. If that fails, wiping or MSM means data loss — [XDA: OP8T Bootloop Recovery Options](https://xdaforums.com/t/op8t-bootloop-recovery-options.4387949/)

### Inferences
- Useful safe diagnostics:
  - `fastboot getvar all` shows current-slot, slot-successful/unbootable flags, unlocked:no and the build.
  - `fastboot getvar unlock_ability` (or `fastboot flashing get_unlock_ability`) shows 0 if OEM unlocking was never toggled.
- The fastbootd slot-switch quirk might be worth testing if the other slot holds a previous, bootable OS. It changes no user data, but it is unconfirmed on current builds and may be patched. The main fastboot rejects `--set-active` when locked.
- Flashing same-signed stock images: AOSP's lock-state rules forbid it in the bootloader. The claim that official update.zip images can be flashed while locked is unverified and contradicted by the "not allowed in Lock State" reports.
- Verdict: no data can be extracted via fastboot. `flashing unlock` is ruled out because it requires the OEM unlock toggle (likely off) and wipes /data. Even if it didn't wipe, the FBE CE keys would stay credential-bound.

### Gaps
- No source confirmed whether the 8T's fastbootd (userspace) on OxygenOS 13/14 accepts any `flash` of logical partitions while locked.

## Q4. Does the MSM Download Tool always wipe userdata? Are there keep-data/upgrade variants? What do OnePlus service centres do?

### Takeaway
Yes. Every source describes the MSM Download Tool as a full EDL (Qualcomm 9008) reflash that erases all data, including userdata. No public "keep data" or "upgrade mode" MSM build for the 8T was found. Service centres use the same EDL tooling (MSM requires an authorized account on newer builds) or swap the mainboard, and neither preserves data. EDL readback of partitions is possible with community tools, but the userdata image is FBE ciphertext.

### Cited Findings
- MSM guides say the tool "wipes ALL data completely" and "erases everything" — [search results summarising MSM guides, e.g. The Custom Droid OnePlus 8 Pro unbrick guide](https://thecustomdroid.com/oneplus-8-pro-unbrick-guide), [TheCustomROM MSM tool guide](https://thecustomrom.com/guides/oneplus-msm-tool)
- A locked-KB2003 user asked for a no-wipe MSM build and got no confirmed answer. Threads warn MSM wipes /data — [XDA: OnePlus 8T (KB2003) bootloop after OTA](https://xdaforums.com/t/help-oneplus-8t-kb2003-bootloop-after-ota-update-need-data-preserving-recovery-options.4765616/)
- A forum reply says a locked device that can't boot the system on either slot needs the MSM Tool, which is a full reflash — [XDA: OnePlus 8T reboot loop into recovery mode](https://xdaforums.com/t/oneplus-8t-reboot-loop-into-recovery-mode.4666978/)
- Official MSM access "requires authorized account, contact support" — [mdrepairs: OnePlus won't turn on — data recovery](https://mdrepairs.com/blog/oneplus-wont-turn-on-data-recovery/)
- A recovery-lab blog says OnePlus warranty service replaces the logic board, and "the original board with your data goes back to OnePlus". This is a vendor claim, not official policy — [mdrepairs](https://mdrepairs.com/blog/oneplus-wont-turn-on-data-recovery/)
- The opmsm project (OnePlus 8T, macOS/Linux) reads every UFS partition over EDL "except userdata (about 10 to 15 GB)" — [GitHub: k1n0b0n/opmsm](https://github.com/k1n0b0n/opmsm)
- bkerler/edl lists the OnePlus 8T as tested (read-only) and supports `edl rl ... --memory=ufs`, so raw partition reads over Firehose are possible — [GitHub: bkerler/edl](https://github.com/bkerler/edl)
- EDL gives raw storage access but "does not bypass disk encryption (FDE or FBE)". A userdata image read with edl.py is still encrypted — [androidmobiles.org: Mastering Qualcomm EDL mode](https://androidmobiles.org/mastering-qualcomm-edl-mode-a-step-by-step-guide-to-secure-data-extraction/)

### Inferences
- In theory, an MSM-like flash could skip userdata, the way a fastboot ROM can skip userdata.img. MSM packages are encrypted OPS files, and the stock tool also re-provisions partitions such as metadata and persist. No source shows a working "skip userdata" MSM flash on the 8T, and if the metadata partition or its keys get rewritten, the FBE keys become unrecoverable.
- An EDL dump of userdata is still worth taking before any destructive step, as a forensic preservation copy. Without the original SoC's TEE and the user's credential, it cannot be decrypted (see Q6).
- Verdict: MSM is not a no-wipe option. A service centre is unlikely to recover data. Ask explicitly for a "software reinstall keeping data", which maps to the recovery "Online update (keep data)" path, and refuse "flash/reset".

### Gaps
- No OnePlus-official documentation of service-centre procedures for data-preserving repair was found.
- No confirmed report of a modified MSM or OplusEdlTool flash that kept userdata intact on the 8T.

## Q5. Can an OxygenOS OTA or full ROM be re-applied over the existing install, keeping data, on a phone that won't fully boot?

### Takeaway
Only through paths this phone can't reach, with one exception. Local Upgrade lives in the Settings → System updates app, which won't open. Sideload is absent from stock recovery. Fastboot flashing is locked. The remaining candidates are the recovery's "Online update (keep data)" and an automatic A/B rollback to the other slot. Both are unconfirmed for the 8T.

### Cited Findings
- Local Upgrade requires a booted OxygenOS: Settings → System → System updates → Local Upgrade with a full OTA package. On some OnePlus models it is hidden and needs a Local Upgrade APK — [search summary of MSM/Local Upgrade guides, e.g. droidwin](https://droidwin.com/?p=18267)
- The 8T recovery has displayed "please select Online update (keep data) to reovery system" after a system error. No outcome was confirmed — [XDA: OnePlus 8T reboot loop into recovery mode](https://xdaforums.com/t/oneplus-8t-reboot-loop-into-recovery-mode.4666978/)
- OnePlus removed manual OTA sideload from stock recovery on recent phones — [The Custom Droid](https://thecustomdroid.com/oneplus-factory-image-creation-guide)
- Older OnePlus community guides show data-preserving bootloop fixes that flash "everything except userdata". These require an unlocked bootloader or custom recovery — [OnePlus Community: Recovery from boot loop without data loss](https://community.oneplus.com/threads/recovery-from-boot-loop-without-data-loss.841372/), [XDA OnePlus 5 guide](https://forum.xda-developers.com/oneplus-5/how-to/guide-restore-data-stuck-bootloop-n-o-t3724515)

### Inferences
- The phone partially boots and the shade works, so a clever route would need Settings. If any app can be launched from the shade (for example, long-pressing a tile opens its settings page), it may be possible to reach System updates. That is unverified.
- Verdict: re-applying firmware while keeping data is feasible only through recovery Online update if it is offered. Otherwise it is not feasible while locked.

### Gaps
- No source confirms that long-pressing tiles can open System Updates on OxygenOS 12–14.
- No confirmation of whether Online update needs Wi-Fi in recovery (this phone's Wi-Fi stack fails in Android, but recovery uses its own).

## Q6. Given Android FBE, is chip-off or professional recovery feasible?

### Takeaway
Chip-off is effectively impossible. The 8T's userdata is FBE-encrypted, and the CE keys are protected by the user credential plus hardware-bound keys in the SM8250's TEE (KeyMint/Gatekeeper, likely with hardware-wrapped keys). A desoldered UFS chip yields only ciphertext. Professional labs can only help on the original board, by repairing it so it boots and the user enters their PIN, or by exploiting it. For a locked, updated 8T, no public exploit decrypts user data.

### Cited Findings
- FBE CE storage is available only after user unlock. KeyMint and Gatekeeper must run in a TEE, and a hardware root of trust plus verified boot keep keys from an unauthorized OS. Keys can be hardware-wrapped ("wrappedkey") — [AOSP: File-based encryption](https://source.android.com/docs/security/features/encryption/file-based)
- Acquisition by ISP or chip-off on an encrypted, powered-off device "will not bring satisfactory results" — [MDPI Applied Sciences 2020: Forensics data reconstruction via ISP and combination firmware](https://www.mdpi.com/2076-3417/10/12/4231)
- With FBE and hardware-backed keys, chip-off or JTAG "often yields only encrypted data that cannot be decrypted without the user's passcode" — [androidmobiles.org: Data recovery from encrypted Android](https://androidmobiles.org/data-recovery-from-encrypted-android-secure-boot-bypass-for-forensic-imaging/)
- Commercial labs claim they can read NAND via EDL "without wiping". This is marketing and doesn't address decryption — [mdrepairs: Phone stuck in boot loop](https://mdrepairs.com/blog/phone-boot-loop-data-recovery/)

### Inferences
- Even with the PIN, chip-off cannot decrypt, because the key-encryption key is derived inside the original SoC's TEE. Data recovery has to happen on the original board.
- Professional value: a lab could fix a hardware fault (the Wi-Fi/BT failures plus a hung system server could point to a failing UFS or a PMIC/RF problem) so the phone boots enough to unlock CE and pull data over adb or MTP. That is micro-soldering repair, not decryption.
- Verdict: chip-off is not feasible. Lab work is feasible only as a board-level repair on the original device.

### Gaps
- No 8T-specific forensic vendor support data (e.g. Cellebrite or MSAB support matrices for SM8250 OnePlus on Android 12–14) was retrieved.
- Whether the 8T uses hardware-wrapped FBE keys or software keys protected by the TEE was not confirmed. Either way, the keys are bound to the device.

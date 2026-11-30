<div align="center">

<img src="docs/assets/icon.png" width="88" alt="Time Machine Scheduler icon" />

# Time Machine Scheduler

**Backups on your schedule.**

A macOS app to run Time Machine backups on specific days and times, instead of
relying on the interval anchored to the last completed backup.

[![Download DMG](https://img.shields.io/badge/download-DMG-blue?style=flat-square)](https://github.com/alv67/time-machine-scheduler/releases/latest)
[![Version](https://img.shields.io/badge/version-0.3.1-blue?style=flat-square)](https://github.com/alv67/time-machine-scheduler/releases)
[![License: MIT](https://img.shields.io/badge/license-MIT-green?style=flat-square)](LICENSE)

[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white&style=flat-square)](https://www.apple.com/macos/)
[![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-arm64-000000?style=flat-square)](https://support.apple.com/en-us/102861)
[![SwiftUI](https://img.shields.io/badge/Swift-SwiftUI-F05138?logo=swift&logoColor=white&style=flat-square)](https://developer.apple.com/xcode/swiftui/)

[**Download**](https://github.com/alv67/time-machine-scheduler/releases/latest) · [**Releases**](https://github.com/alv67/time-machine-scheduler/releases) · [**Issues**](https://github.com/alv67/time-machine-scheduler/issues) · [**Buy me a coffee**](https://buymeacoffee.com/alv67)

</div>

Time Machine decides when to back up based on the last completed backup. Time
Machine Scheduler adds a real schedule: hour, minute and weekdays. Built with
macOS 14+, SwiftUI, no external dependencies, non-sandboxed app, `launchd` daemon
installed with `osascript` and admin privileges (approach A).

<p align="center">
  <img src="docs/assets/screenshots/en/app.png" width="420" alt="Time Machine Scheduler — schedule, options and status">
  <br>
  <sub><i>Schedule, options, status and the last five backups in one window.</i></sub>
</p>

## Features

- **Time and days** — pick the exact time and weekdays; the backup runs when you decide.
- **No idle sleep** — optional: keeps the Mac awake so the scheduled time is not missed, while the display can still sleep.
- **Your destination** — reads the destination configured in Time Machine, local or network, and checks that it is reachable.
- **No surprises** — skips on battery, prevents sleep during the backup and notifies you when it ends.
- **Learned exclusions** — optional: after a failed run the paths Time Machine could not read are learned, grouped by folder and excluded only for the next run, then the original list is restored. The backup completes and is marked as limited.
- **Backup history** — the last five runs in the main window with date, file count, size and result; a separate window lists every night with duration, bytes and files, the skipped paths, and the copied files as a tree with aggregated sizes.
- **Status** — phase, percentage, last and next backup, destination and Time Machine state.
- **Back up now** — start a backup outside the schedule without waiting for the next run.
- **Clean restore** — removes daemon, script and logs and puts Time Machine back on the frequency you choose.
- **Italian and English** — UI, help and About panel follow the system language.

## Requirements

- macOS 14 or later
- Apple Silicon Mac (arm64 build)
- A configured Time Machine destination
- Administrator password to install the daemon
- Command Line Tools to build (`xcode-select --install`); no Xcode project required

## Install

1. Download the DMG and open it.
2. Drag **TimeMachineScheduler.app** into Applications.
3. Open the app and click **Save schedule**: it installs the daemon and asks for the administrator password.

### Gatekeeper

The app is ad-hoc signed, not with a Developer ID, and not notarized. On recent
macOS, double-clicking the DMG may show "Installation failed" because automatic
installation requires a verifiable signature.

If macOS blocks the app, use **System Settings → Privacy & Security → Open
Anyway**, or remove the quarantine flag:

```bash
xattr -dr com.apple.quarantine /Applications/TimeMachineScheduler.app
```

Local install without Gatekeeper:

```bash
make install
# or into a user folder:
make install PREFIX=~/Applications
```

## Usage

1. Set time, days and options.
2. **Save schedule**: asks for the admin password and installs/updates the daemon.
3. If the banner reports an automatic Time Machine frequency, use **Open Time
   Machine Settings** and choose "Manually" to avoid duplicate backups.
4. **Back up now** starts a backup outside the schedule.
5. **Restore…** removes daemon, script and logs and puts Time Machine back on the
   frequency you choose (Manually, hourly, daily, weekly).

The destination is not entered by hand: it is read from Time Machine
(`tmutil destinationinfo`) and works with any destination, local or network. With
reachability checks enabled, the daemon pings the network destination host (including
Bonjour names such as `*.local`) before starting the backup.

## Build from source

```bash
make test     # checks scheduling logic and plist generation
make app      # builds build/TimeMachineScheduler.app
make run      # opens the app
make dmg      # builds build/TimeMachineScheduler-0.2.0-rc1.dmg
make release  # builds DMG, ZIP and SHA256SUMS.txt
make install  # copies to /Applications and removes the quarantine flag
```

The default build is **arm64**. For a universal binary (Intel on macOS 14–26, not
tested on Intel hardware):

```bash
make release ARCHS="arm64 x86_64"
```

To sign with a Developer ID:

```bash
make release SIGN_ID="Developer ID Application: Name (TEAMID)"
```

If the Dock still shows the old icon after changing it, macOS is using the
LaunchServices cache:

```bash
make refresh-icon
```

## Stack

| Layer | Technology |
|-------|------------|
| App | SwiftUI, macOS 14+, arm64 |
| Daemon | `launchd` + a Swift binary that prevents idle sleep, arms a wake and starts the backup; installed by `osascript` with admin privileges |
| Build | `swiftc` + `Makefile`, no Xcode project |
| Tests | Swift, scheduling logic and plist generation |
| Distribution | DMG, ZIP, `SHA256SUMS.txt`, GitHub Actions |

## Project layout

```
App/        SwiftUI UI, model, tmutil controller, installer
Daemon/     scheduling daemon (Swift) and the single-backup script it runs
Resources/  icon, it/en localizations and DMG readme
docs/       project website (IT/EN) for GitHub Pages
Tools/      icon generator (Core Graphics)
Tests/      tests for pure logic (schedule + plist)
.github/    release, Pages and triage workflows
Info.plist  bundle metadata
Makefile    build, test, run, dmg, release
```

The icon is generated by `Tools/make-icon.swift` (no external binary to download);
`make icon` regenerates it. The app menu includes **About Time Machine Scheduler**
(version, copyright © 2026 Alessandro Varesi and project link). The **Help** menu
opens a local guide in a dedicated window; the GitHub page is reachable from both
Help and About.

## Known limitations

- Mac powered off: no schedule can wake it (Apple Silicon does not support
  `poweron`). The backup runs on the next boot.
- arm64 only: Intel Macs are not supported in this release.
- Mac asleep with the lid closed: `caffeinate` does not prevent that kind of sleep;
  the job may start late or be unreliable.
- The Mac must be **awake**, with a session at the console at the scheduled time.
  Time Machine cannot read file-protection class A data (some caches and
  preferences of every account) while the device is locked: without the
  **Learned exclusions** option a locked console session aborts the run with
  `BACKUP_FAILED_DEVICE_LOCKED` (RESULT 80), and after a logout it always does.
  Verified on macOS 27.2: an assertion taken by a third-party process has no
  effect, and SSH does not unlock the device.
- The account at the console does not have to be yours: an empty standard account
  left logged in and unlocked works, so your own session can stay locked. Verified:
  with that account at the console Time Machine logs `Device unlocked: true` and
  completes the backup.
- If nobody is logged in at the scheduled time the run is skipped
  (`skip: no user at the console`) and notified at the next login, instead of wasting
  minutes of copying on a backup that cannot be published.
- A wake is armed two minutes before the scheduled time (`pmset schedule wake`), so
  an idle sleep does not lose the run. While "Prevent the Mac from going to sleep"
  is off, the daemon holds a power assertion only from the armed wake to the end of
  the due window: a DarkWake goes back to sleep in under a minute without one,
  before the scheduled time arrives. A powered-off Mac, or a reboot with nobody
  logged in, still loses the run; a missed run is logged and notified when the Mac
  wakes — and a Mac that wakes still inside the due window runs its backup instead.
- A backup skipped because the Mac was off or asleep is not caught up later; the
  next one runs at the next scheduled time.
- A limited backup is missing the folders listed in the learned exclusions (the
  `Library` of every account plus `/private/var/folders`) for that run. The next
  complete run brings them back, but a restore from that snapshot does not have
  them.
- The per-night file list exists from the first run after updating to 0.3.0:
  earlier nights keep the date, result and duration only. Each night keeps the
  5,000 heaviest entries (the counted totals stay exact) and the last 30 nights.
- The Time Machine pane can show an old “latest backup” date: it reads a ledger
  inside Time Machine's preferences (`SnapshotDates`) that only Time Machine's own
  scheduler updates — backups started by this service publish fine but never touch
  it (verified over eight consecutive nights). The destination, the Time Machine
  restore UI and this app all show the real history.
- "Prevent the Mac from going to sleep" keeps the Mac awake for as long as the
  service is active: more power and heat, and the battery drains on battery
  power. The display can still sleep. A Mac with the lid closed and no external
  display sleeps anyway, and a powered-off Mac cannot be woken by a schedule
  (Apple Silicon).
- The UI only needs to be open to use it: the daemon works on its own.
- Menu bar icon/menu not included.
- `tmutil listbackups` is not used, and `tmutil compare` cannot compare two backups
  here (the destination mounts are transient). Per-night file counts and sizes come
  from Time Machine's own progress during the run.
- Full Disk Access is required by the learned-exclusions option only, to write
  Time Machine's `SkipPaths`: without it the run is aborted and the app shows a red
  banner. Everything else works without it.

## Release

`make release` produces the DMG (app, Applications link and IT/EN `Leggimi.txt`),
the ZIP and `SHA256SUMS.txt`. A public release is created with a tag:

```bash
git tag v0.3.1
git push origin v0.3.1
```

The `.github/workflows/release.yml` workflow runs the tests, builds the artifacts
and publishes the GitHub release. The tag must match `CFBundleShortVersionString`
in `Info.plist`.

Without notarization the release stays "unverified" by Gatekeeper: the DMG
includes instructions, but users must approve the app. A Homebrew tap can be added
later, pointing at the release DMG.

<details>
<summary><b>Release flow and website</b></summary>

Flow: development on `develop`, preparation on `release/X.Y.Z`, pull request to
`main` when the release is ready, merge to `main` → GitHub Pages deployment, tag
`vX.Y.Z` → GitHub release.

The project page lives in `docs/` (Italian in `docs/index.html`, English in
`docs/en/index.html`) and is published by `.github/workflows/pages.yml` when `main`
is updated.

- Expected URL: https://alv67.github.io/time-machine-scheduler/
- GitHub Pages on a private repository requires GitHub Pro/Team/Enterprise. On
  GitHub Free the repository must be public.

</details>

<details>
<summary><b>System paths touched</b></summary>

- `/Library/Application Support/TMScheduler/config.json`
- `/Library/Application Support/TMScheduler/last-run.json`
- `/Library/Application Support/TMScheduler/tmscheduler.log` (+ `.1`, `.2`, `.3`)
- `/Library/Application Support/TMScheduler/wake` (date of the armed wake)
- `/Library/Application Support/TMScheduler/exclusions-learned.txt` (paths to exclude)
- `/Library/Application Support/TMScheduler/temporary-exclusions.txt` (only during a run)
- `/Library/Application Support/TMScheduler/fda-state.json` (Full Disk Access probe)
- `/Library/LaunchDaemons/local.tmscheduler.plist`
- `/usr/local/bin/tmscheduler-daemon`
- `/usr/local/bin/tmscheduler-run`
- Time Machine `AutoBackup` / `AutoBackupInterval` preferences (only through
  "Open Time Machine Settings" and "Restore…")

</details>

<details>
<summary><b>Manual tests</b></summary>

- [ ] After **Save schedule**, `launchctl print system/local.tmscheduler` shows the
      daemon running, `active count = 1`, and the log records `daemon start`,
      `power: idle sleep prevented` and `wake: armed for …`.
- [ ] `sudo pmset -g sched | grep pmset` shows a wake two minutes before the
      scheduled time; after a reboot the daemon arms it again.
- [ ] With the session unlocked and the display off (`pmset displaysleepnow`), the
      scheduled run completes: `end: success` and a newer entry in `SnapshotDates`.
- [ ] With the session locked (Ctrl+Cmd+Q), the same run ends
      `failed device locked (RESULT 80)` — the limitation is macOS, not the app.
- [ ] At the login window (no session at the console, even with users left logged in in the background): the log records `skip: no user at the console`,
      no backup starts, and the notification arrives at the next login.
- [ ] Set the scheduled time a couple of minutes ahead with the app open: the log
      records `run: due, starting backup`, then `start` and `end: success`.
- [ ] With the Time Machine destination off or unreachable, the daemon writes
      `skip: destination … unreachable` and does not start Time Machine.
- [ ] With a backup already running, the daemon writes `skip: backup already running`.
- [ ] Changing time/days in the app only rewrites `config.json`: the daemon picks
      it up within 10 seconds without a restart.
- [ ] With the toggle OFF, the plist is removed and the daemon stops.
- [ ] **Restore…** removes plist, binaries and logs (including the 0.1.0 job) and
      restores `AutoBackup`/`AutoBackupInterval` to the selected values.
- [ ] `sudo kill -9` of the daemon: `launchd` restarts it and it re-arms the wake.
- [ ] After use, `tmutil listbackups` and manual backups from the system UI work.

</details>

<details>
<summary><b>Scheduled backups: awake, unlocked, and how the result is decided</b></summary>

Time Machine cannot read file-protection class A data (some caches and preferences
of every account) while the device is locked: the keys are evicted on lock and even
root cannot recover them. A backup that **starts** unlocked completes even if the
screen locks during the copy, because Time Machine takes its own assertion and logs
`Device locking is prevented`. So the requirement is: the device must be unlocked
when the backup starts.

macOS has no supported way for another process to unlock it:

- `MKBDeviceLockAssertion` (private, `MobileKeyBag`) is accepted by the keybag but
  has no effect without the entitlement `backupd` has: verified on macOS 27.2, the
  run still ends with `BACKUP_FAILED_DEVICE_LOCKED` (RESULT 80);
- an SSH session authenticates the user but does not unlock the device — tested,
  same failure;
- auto-login works only at boot and leaves the password on disk.

What works is having an **unlocked session at the console** at the scheduled time.
Two ways to get there:

- leave your own session unlocked, with "Require password after screen saver begins
  or display is turned off" set to a delay longer than the night (or Never — it is a
  per-user setting), so the display can sleep while the session stays unlocked;
- or keep your session locked and leave an **empty standard account** logged in and
  unlocked at the console: the device counts as unlocked, Time Machine reads
  everything, and whoever sits at the Mac finds an account with no data and no admin
  rights. Verified with `Device unlocked: true` and a published snapshot.

Then the daemon does one job:

1. while the option is on it holds an `IOPMAssertion`, so the Mac does not sleep;
2. two minutes before the scheduled time it arms a wake with
   `pmset schedule wake`, re-armed after every run and at every start (a scheduled
   wake does not survive a reboot);
3. every 10 seconds it compares the clock with `config.json` and, inside a 60 s
   window, runs `tmscheduler-run`;
4. if it notices it slept over the scheduled time, it logs
   `missed: Mac asleep at HH:MM` and notifies;
5. if no session is at the console at the scheduled time it logs `skip: no user at the console`,
   does not start the run, and notifies at the next login.

**Learned exclusions** (opt-in): a run that starts with the device locked copies what it
can and then refuses to publish, listing the paths it could not read
(`Failed to backup N paths which are inaccessible while device is locked`). On failure
the job reads that list from the unified log, groups the entries by folder — the deepest
level that keeps at most 2 entries per account, which ends up being the `Library` of
each account plus `/private/var/folders` — and saves it in `exclusions-learned.txt`.
On the next run it adds exactly those paths to Time Machine's exclusions
(`SkipPaths`), runs, and removes them again: only paths the job added are removed, the
user's own exclusions are untouched, and a leftover list from an interrupted run is
cleaned at the next start. The run is recorded with `"limited": true` and the number
of excluded paths. Verified end to end on macOS 27.2 with the device locked: the
snapshot publishes and the original exclusions are restored.

Writing `SkipPaths` is a protected operation: the kernel denies it to any process
without Full Disk Access (`sshd` is subject to the same protection). Grant it **once**
to `/usr/local/bin/tmscheduler-daemon` in System Settings → Privacy & Security →
Full Disk Access; the app shows a red banner linking there when it is missing. The
daemon probes at startup and every 10 minutes while the option is on, and every write
is verified by reading the preference back: a denied write is reported, never
assumed. A notarized, Developer-ID build will keep the grant stable across updates.

With `~/Library` excluded the backup no longer contains preferences, containers and
caches of any account: documents, photos and projects are still there.

`tmutil startbackup --block` exits 0 even when the backup fails, so the result is
decided by the **newest** entry in `SnapshotDates` for the active destination in
`/Library/Preferences/com.apple.TimeMachine.plist`. Comparing the date, not the
number of entries: Time Machine thins old backups, so the count can go down while a
new one appears. When no newer date appears the run is recorded as `failed`, with
the Time Machine `RESULT` when it can be read (`80` = `BACKUP_FAILED_DEVICE_LOCKED`,
which means the session was locked).

Verification of a night: the log says `end: success` and the newest
`SnapshotDates` entry is from that night. With learned exclusions on, a locked
session gives `end: success duration=… (attempt N, limited: 5 exclusions)`; with the
option off it gives `end: failed device locked (RESULT 80)`. A problem with the
destination gives a different or unreadable `RESULT` and shows up as `failed` anyway.

Reproduction of the locked-session failure: lock the screen (Ctrl+Cmd+Q) and run

```bash
sudo /usr/local/bin/tmscheduler-run

sudo plutil -extract Destinations.0.SnapshotDates xml1 -o - \
    /Library/Preferences/com.apple.TimeMachine.plist
tail -3 "/Library/Application Support/TMScheduler/tmscheduler.log"
```

With the session locked no new date appears and the log says
`end: failed device locked (RESULT 80)`. The same script with the session unlocked
completes and adds a date — that is the whole difference the app can make.

Upgrade from 0.1.0 removes the old job (`local.tmscheduler.nightly`) before
installing the new one; `config.json` and the log are preserved. Rollback:
`sudo launchctl bootout system/local.tmscheduler`, remove
`/Library/LaunchDaemons/local.tmscheduler.plist` and the two binaries in
`/usr/local/bin`, then reinstall the 0.1.0 app and press **Save schedule**.

</details>

## Support

If the app is useful to you, you can [buy me a coffee](https://buymeacoffee.com/alv67).
The project stays free and open source for everyone.

## License

MIT — see [LICENSE](LICENSE). © 2026 Alessandro Varesi.

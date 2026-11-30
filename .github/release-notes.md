# Time Machine Scheduler 0.3.1

## Fixes since 0.3.0

- **A night is listed once**: the archive records the start of a run and the log
  its end, so every recorded night appeared twice, a few minutes apart. A log
  end now belongs to an archived run when it falls inside that run's duration.
- **File count and size in the recent list**: the last five backups show, in
  this order, date, file count, size and result. The columns keep their width
  when a value is missing (nights recorded before 0.3.0), so the rows stay
  aligned.
- **Help updated**: the new "History" and "Status" sections, the log window
  introduced in 0.3.0, and the corrected note about a locked session (with the
  learned exclusions the run completes as limited, it does not fail).

## Notes

- the numbers come from Time Machine's own progress during the run; nights
  recorded before 0.3.0 keep the date, result and duration only;
- the file list is capped at the 5,000 heaviest entries of a night: the counted
  totals stay exact, the tree is truncated on very large nights.

## Install

1. Download `TimeMachineScheduler-0.3.1.dmg` and open it.
2. Drag **TimeMachineScheduler.app** into Applications.
3. Open the app and click **Save schedule** (admin password required).
4. If you enable "Exclude unreachable paths during the backup", grant Full Disk
   Access to `/usr/local/bin/tmscheduler-daemon` when the app asks for it.

Requirements: macOS 14+, Apple Silicon, a configured Time Machine destination.

### Gatekeeper

The app is ad-hoc signed and not notarized. If macOS blocks it, use **System
Settings → Privacy & Security → Open Anyway**, or clear the quarantine flag:

```bash
xattr -dr com.apple.quarantine /Applications/TimeMachineScheduler.app
```

Note for the daemon's Full Disk Access grant: with an ad-hoc signature the
grant is tied to the exact binary and must be re-granted after every update.
A notarized, Developer-ID build will keep it stable across releases.

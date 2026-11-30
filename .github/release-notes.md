# Time Machine Scheduler 0.3.0

## Highlights since 0.2.0

- **Backup history**: a new window lists the nights with the result, the
  duration, the bytes and files Time Machine itself reported copying, and the
  paths skipped by the learned exclusions.
- **The files of each night** (from this version on): the copied files with
  their sizes, in a collapsible tree — the root shows the total, every folder
  its aggregated size, sorted by weight. Captured from FSEvents during the run
  and kept for the last 30 nights.
- **Main window**: the raw log is replaced by the last five runs with just the
  result (complete, completed with excluded paths, not successful). The full
  log stays one click away.
- **History window**: non-modal and resizable, nights on the left, details and
  the file tree on the right.
- **Documentation**: the Time Machine pane can show a stale latest backup —
  explained in the README, with the reason (the ledger is updated only through
  Time Machine's own scheduler).

## Notes

- the file list exists from this version on: earlier nights keep date, result
  and duration only, because that data was never recorded;
- the list is capped at the 5,000 largest entries of a night, so a deep
  fallback run shows a truncated view (the counted totals stay exact);
- the captured files exclude the paths the run skipped and the system volume.

## Install

1. Download `TimeMachineScheduler-0.3.0.dmg` and open it.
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

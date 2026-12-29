# Bushel Development Log

## 2026-11-27 - Google sign-in and short check-in codes

Added separate Google actions to email sign-in and signup. First-time Google users enter the existing profile setup flow. Refreshed both native Firebase configurations and registered the iOS client ID and callback scheme in Runner. The downloaded Android configuration includes a web OAuth client. The Android signing certificate still needs to be registered for the build being tested.

Added a case-insensitive 10-character manual code to real and mock station check-in. Real station sheets include it alongside the existing full QR. The separate manual verifier is bound to the shift and real or mock mode, rotates with the QR, and follows the same attendance rules. Older issued camera QRs continue to work until their stored expiration or rotation.

Flutter analysis, four focused auth and QR smoke checks, the iOS callback/config match, and `git diff --check` passed. Firebase compiled and released the complete rules to `bushel-volunteer-20260925` including Slice 26. Live Google OAuth, sideloading, and ordinary-client permission checks were unperformed.

Manual checks (unperformed):

- On the rebuilt iPhone app and authorized Web domain, sign up with a new Google account and sign in again. The first visit should open profile setup and the second should return to the saved profile.
- Cancel the Google picker, then sign in with email. The cancellation should leave the app signed out and email login should remain available.
- Type the displayed code in lowercase. Expect the same check-in result as scanning. Rotate the QR and confirm both the old QR and its old manual code are rejected.

## 2026-11-27 - Slice 26 live shift dashboard

Added **Shift dashboard** under **Shifts you lead** and for booked adults through Groups and the member screen. Approved assigned coordinators see the adult roster, create station tasks, assign or reassign by dragging names or using the volunteer picker, and update progress. Booked adults see their own assignments and can post to the shared shift thread. The dashboard shows the latest 50 messages.

Firestore rules restrict task edits to the assigned approved coordinator and check current adult booking and group membership for new assignees and volunteer access. Task updates use transactions and a revision check to detect conflicting edits. The committed task assignment and revision are available for Slice 27 notification processing. The dashboard does not write attendance or rewards. No composite index is needed.

Flutter analysis, the existing My shifts group-navigation check, the new Kid Mode dashboard access smoke check, and `git diff --check` passed. Rules compilation and live signed-in dashboard checks were unperformed. Publish the complete rules before device testing. No commit, push, or deployment.

Manual checks (unperformed):

- As the assigned coordinator, create a task and assign a booked adult by dragging their name. Reassign using the picker. The old assignee should lose the task and the new assignee should see it immediately.
- Open the same dashboard on two devices as the assigned coordinator. Try conflicting updates to the same task. The stale update should prompt a retry after reviewing the latest version.
- Exchange messages as the coordinator and a booked adult. Verify the adult can see their own progress but cannot edit it. Remove or cancel the adult booking and confirm access is revoked.

## 2026-11-23 - Slice 25 printable QR sheets

Added separate US Letter signup and station check-in print actions for the assigned approved coordinator. The sheets use the Bushel onboarding mark and wordmark, shift and station details, instructions, and expiration. Signup QR links resolve through Firebase Hosting and preserve the target through sign-in and profile setup. Firestore authorizes issuance and expires signup-link reads at 24 hours. New real and mock check-in QR credentials last 24 hours, and real attendance keeps the original shift window. Printing an available check-in credential preserves it. Existing codes retain their stored expiration.

Verified clean Flutter analysis, two existing secure QR smoke checks with the new time-boundary assertions, the existing leader QR and profile isolation checks, and `git diff --check`. Generated and visually inspected both one-page Letter PDF previews. Production rules, Hosting, native printing, and device scanning remain unverified. Rollout steps are in the README. No commit, push, or deployment.

Manual checks (unperformed):

- Print both sheets as the assigned coordinator and scan the signup sheet with the iPhone Camera app. After sign-in, Bushel Web should open the exact shift and let an eligible adult book it. An expired sheet should offer **Browse shifts**.
- Print the current station QR twice, then scan from paper in Bushel. Both copies should work for eligible volunteers inside the attendance window. After rotation, the previous code should fail.
- Attempt check-in before the attendance window opens and after it closes using an otherwise valid credential. Both attempts should be rejected. An ordinary non-coordinator account should be unable to issue either type of QR.

## 2026-11-23 - Plan Slices 25–28

Recorded printable 24-hour shift QRs, a live coordinator dashboard, notifications, and profile editing in `plan.md`. The new QR work continues the existing Slice 25. Reviewed the documentation diff. Implementation, builds, and feature verification remain pending.

## 2026-11-23 - iPhone QR camera

The QR scanner's platform check excluded iOS. Enabled iOS on the existing scanner route, which uses Runner's existing camera usage description. The manual-entry fallback remains available.

Flutter analysis and the existing Kid Mode and unsupported-camera smoke test passed. An IPA build and physical iPhone camera checks remain unperformed.

## 2026-11-21 - Sync GitHub iOS workflow

Fast-forwarded main to `3628d20`, adopted the tracked workflow, and kept the prior local workflow in a temporary backup. Reconciled the overlapping setup guide, plan, and log. The iOS 15.0 deployment target remains a local edit. Git sync and diff checks passed. No CI build or device install was performed during the sync.

## 2026-11-21 — iOS unsigned IPA GitHub Actions workflow

Added `.github/workflows/ios-unsigned-build.yml` for `workflow_dispatch` and pushes to `main`: Flutter 3.50.0 on `macos-latest`, `flutter build ios --release --no-codesign`, package `Runner.app` into `Runner-unsigned.ipa`, upload artifact. Skips CocoaPods/`pod install` (SPM). Updated `docs/iphone.md` and `plan.md`. No local iOS build possible on Windows; Actions run and Sideloadly install unperformed.
## 2026-11-21 - Unsigned iPhone build workflow

Fast-forwarded main to `0b7ade8` and combined overlapping plan and log entries with local work. The incoming Firebase configuration and iOS usage descriptions already met the setup request. Added the manually triggered `macos-latest` workflow with Flutter 3.50.0, locked Dart dependencies, Swift Package Manager, and an unsigned `Runner-unsigned.ipa` artifact. Set the Xcode deployment target to iOS 15.0 for the locked Firebase Apple SDK. Updated the Windows installation guide.

Verified locally with static configuration and Git checks. The macOS CI build, IPA installation, iPhone permissions, Firebase sign-in, and signature refresh remain unperformed.

Manual checks (unperformed):

- Run the workflow on GitHub. Extract its artifact and inspect the IPA for `Payload/Runner.app` and the bundled `GoogleService-Info.plist`.
- Install with a free Apple ID via USB, trust the profile, and open Bushel. Sign in with an existing test account and check that the normal app loads.
- Open the QR scanner on a fresh install and deny camera access. The Bushel purpose text should appear and manual QR entry should remain available.
- Reinstall the IPA over the existing app with the same Apple ID and effective bundle ID before expiry. Bushel should still open after the old signature would have expired.

## 2026-11-21 — iOS IPA precursors (Firebase + Info.plist)

Registered the iOS app on existing Firebase project `bushel-volunteer-20260925` with bundle ID `com.bushel.bushel` (app id `1:375797641238:ios:a6c2225ffd10167cdb0537`) via FlutterFire, keeping Android and Web configs. FlutterFire on Windows wrote `lib/firebase_options.dart` but did not create `GoogleService-Info.plist`; downloaded it with `firebase apps:sdkconfig` into `ios/Runner/` and added it to the Runner target resources in `project.pbxproj`. Updated `firebase.json` with the iOS `fileOutput` path. Confirmed Flutter 3.50 iOS scaffolding uses Swift Package Manager (`FlutterGeneratedPluginSwiftPackage`); there is no CocoaPods `Podfile`, and one should not be reintroduced unless a plugin lacks SPM support. Added `NSCameraUsageDescription` and `NSLocationWhenInUseUsageDescription` to `ios/Runner/Info.plist`. Removed an accidental default `test/widget_test.dart` created by `flutter create --platforms=ios`. Did not add the GitHub Actions unsigned IPA workflow yet.

Verified: FlutterFire configure exit 0; plist download exit 0; `flutter analyze --no-pub` reported no issues. No smoke tests (config-only). No iOS build, Sideloadly install, rules publish, commit, or push.

Manual checks (unperformed):

- After the unsigned IPA workflow exists, build on `macos-latest` and confirm `Runner-unsigned.ipa` uploads.
- Sideload the IPA with a free Apple ID; expect Firebase sign-in to initialize using the new iOS options/plist.
- On device, open Scan → camera permission prompt should show the Bushel camera usage string; deny should still allow manual code entry.
- Confirm Android/Web Firebase startup is unchanged after regenerating `firebase_options.dart`.

## 2026-11-14 - Sync cloud main

User requested merging cloud main and pulling all new files. Fetched origin, inspected the incoming change, and fast-forwarded local main from 7c8b74d to 5ce17ac (`iphone ipa build workflow`). The only incoming file is `docs/iphone.md`, containing requirements for a future unsigned iOS workflow. No overlapping paths or conflicts; existing uncommitted expired-QR and leaderboard changes/new files remain in the workspace. No stash, local commit, push, deployment, or workflow implementation was needed.

Verified: HEAD/origin/main divergence is 0/0, incoming document exists and was read, working-tree status retains local work, and `git diff --check` passed. Documentation-only incoming change: Flutter analysis/tests were not rerun under the testing policy.

Optional manual checks (unperformed): open `docs/iphone.md` in the editor and confirm the iPhone workflow requirements are present; open the app's Home/Rewards Leaderboard link and confirm the preceding local feature remains accessible (live activation still requires documented backend setup).

## 2026-11-14 - Adult points leaderboard

Added Leaderboard links to adult Home and Rewards, opening a responsive top-50 all-time list with descending points, shared competition ranks for equal scores, and current-account highlighting. The public projection contains only each adult's first name and points; children and private attendance/contact/profile data are not published. Demo mode displays only the local parent's earned points, with no fabricated competitors or Firebase initialization. Live errors have Retry, initial setup has an explicit pending message, and no live failure falls back to demo results.

Added a Firebase Functions codebase in `functions/` (Node 22 target, locked firebase-admin/firebase-functions dependencies). Three retry-enabled triggers recompute adult totals when parent attendance, family revocation, or profile documents change. A transaction reads current canonical attendance/profile/revocations, deduplicates confirmed parent shifts, excludes revoked rewards, and writes the minimal projection or deletes a zero/missing-profile row. Recalculation avoids repeated-event increments and stale event payloads. Existing ownerUid collection-group indexes suffice; no new composite index. Added signed-in read-only leaderboard/status rules while preserving private source-data rules and existing validation. Guarded developer-run backfill includes historical points and stale-row cleanup, setting readiness only after success. Deployment and trusted-credential steps are documented in `functions/README.md`. Initial backfill is required; event triggers alone do not populate historical scores. Updates are eventually consistent.

Verified: final `flutter analyze --no-pub` passed after fixing two brace lints. Two selected existing Flutter smoke checks passed once: demo startup/reset and rewards excluding pending/duplicate completions. One new offline Node smoke check passed for production score calculation, including pending/child/other-owner/duplicate/revoked exclusions and missing-profile cleanup. JS syntax checks passed, and importing the functions module exposed all three triggers without Firestore access. npm install completed with a lockfile and zero reported vulnerabilities; local host is Node 24, so the target Node 22 runtime remains unverified. `git diff --check` passed. No emulator, release build, browser/camera QA, Firestore rules compilation/live permission exercise, backfill, backend data write, deployment, commit, or push performed. Preserved the preceding expired-QR changes.

Developer setup pending: manually publish the complete repository rules, verify existing ownerUid indexes are READY, deploy only the leaderboard functions codebase to the existing project, and run the guarded initial backfill using trusted credentials. See `functions/README.md`. Current production rules/functions have not been changed by this feature.

Manual checks (all unperformed; live checks require setup):

- Open Home or Rewards → Leaderboard on narrow and wide displays. Adults with 300/200/200/100 confirmed points should appear in ranks 1/2/2/4; the signed-in adult should be marked You. Only first names and adult totals should appear.
- Submit a parent/family check-in and leave it pending: ranking must not increase. Confirm it as the assigned approved coordinator: the adult should gain exactly 100 once after the server update, matching Rewards; kids must not get public rows. Repeated confirmation must not duplicate points.
- Complete normal adult removal voting for a family with confirmed attendance: that shift's adult 100 points should disappear after projection update. Voluntary leaving should retain already-confirmed rewards.
- Use ordinary signed-in and signed-out clients to check permissions: signed-in users can read the public board; signed-out reads and all direct client score/status writes must fail. Before initial setup or during a read failure, expect pending/error UI and no demo scores. Administrator/backfill writes do not establish client authorization.

## 2026-11-14 - Expired QR message

Changed expired QR validation (shared by real/mock codes) and the leader's expired QR display to exactly `This is an old qr code`. Split the existing expiry/window condition to retain a specific closed-window explanation without changing rejection behavior. Updated the existing expiry assertion; no new tests or permission/rules changes.

Verified: `flutter analyze --no-pub` passed; existing smoke `secure QR rejects expired rotated wrong-shift and public-hash codes` passed. Manual/browser/live checks unperformed. No commit, push, or deployment.

Manual checks (unperformed):

- Submit an expired QR as a booked parent: expect `This is an old qr code` and no attendance creation.
- Leave the leader QR display open until expiry: expect the same exact message in place of the QR.
- Submit a fresh valid QR within the check-in window: expect normal pending attendance; a wrong-shift QR should still be rejected with its existing explanation.


## 2026-11-14 - Flutter 3.50 and standalone Material UI

User request: upgrade Flutter to its newest version and replace deprecated Material UI APIs. Upgraded the existing C:\flutter stable installation from 3.44.8 to 3.50.0 (framework ab2912035e), with Dart 3.14.0 / DevTools 2.61.0. Updated project SDK minimums, added material_ui ^1.11.0, and refreshed the lockfile for its dependencies and new SDK pins. Official `dart fix --apply --code=migrate_design_widgets` migrated 37 app/test imports to package:material_ui/material_ui.dart. A subsequent fix scan found no other fixes. Existing Material 3 settings and DropdownButtonFormField.initialValue already use current APIs.

BushelApp now supplies the official MaterialUiCompatibilityBridge inside MaterialApp.builder so legacy flutter_map, qr_flutter, and mobile_scanner widgets retain SDK theme/localization access. Those packages still import SDK Material; their latest published releases do not depend on material_ui. The bridge itself carries a planned-removal deprecation: one documented, line-scoped ignore is retained for this official transition utility, pending upstream migration. No broad diagnostic suppression or third-party cache edits. README documents setup and the [official migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui). Preserved pre-existing README/plan/log edits.

Verified: stable upgrade completed; flutter analyze --no-pub passed after the explicit compatibility-bridge exception. flutter test --no-pub test/smoke_test.dart --reporter compact reported 23 passed, 2 existing mock-mode tests skipped by their existing configuration, no failures. No new tests. Upgrade's automatic doctor check reports Android SDK not found; Chrome and Windows tooling were detected. Initial sandboxed version inspection could not write user tool state; SDK upgrade/verification succeeded with scoped elevated tool access. No release build, emulator, browser/camera, signed-in Firebase QA, commit, push, or deployment performed.

Manual checks (unperformed):

- Run `flutter run -d chrome --dart-define=BUSHEL_DEMO=true`, finish onboarding, navigate tabs, open a date picker/dropdown, and reset demo: controls should render and respond, with reset returning to onboarding and clearing private state.
- Open the food bank map and attribution, then show a shift QR: map controls, attribution text, and QR should render without missing theme/localization errors.
- On a supported signed-in parent client, deny camera permission and use manual QR entry: fallback should remain usable and valid booked-family check-in should stay pending until leader confirmation. Switch to Kid Mode: independent check-in must remain unavailable. Use ordinary signed-in accounts; no admin writes.

## 2026-10-25 — Diagnose b@b.co signup permission denial

Read the current signup transaction and local rules, refreshed the existing Firebase CLI login after its token returned 401, then performed read-only Auth/Firestore/Rules API inspection. The demo account b@b.co is enabled and maps to the existing parent UID SE9btPBdtfUQxy6TqhX3yJ3RfnI2. Its family activeChildId is empty (adult/parent mode). Both MCFB groups have empty members/seats/childMembers/banned and version 0 after the presentation reset.

Confirmed root cause: the actual active Firestore release updateTime is 2026-10-24T16:39:56.808399Z, and its source differs from current firestore.rules. Its group update rule uses keys().hasOnly(['members', 'seats', 'version', 'banned']); both saved groups now also contain childMembers. Signup updates members/seats/version while retaining childMembers, so the resulting document violates the old deployed allowlist. This denies adult signup irrespective of refresh; the inspected account's disabled/Kid Mode state is not the cause. Current local rules already permit childMembers with the existing membership/seat/capacity checks.

Required fix: developer manually publishes the complete current firestore.rules to bushel-volunteer-20260925 / (default), then retries signup in the normal authenticated app. Include the full current family attendance/child roster/voting rules, not a permissive workaround or partial allowlist patch. No new indexes. Per plan.md, agents must not attempt rules publication. No rules/data/auth changes or administrative signup were performed; existing roster/capacity/permission checks were preserved.

Verified: active-source comparison, live account parent-mode/group-state inspection, and non-deploying Rules API compilation of the complete local source returned no issues. git diff --check passed. No Dart changes, so no Flutter analysis/smoke suite/build was run. No signed-in client signup attempt or permission verification; administrator reads and source compilation do not establish client authorization. Removed the temporary downloaded rules comparison file. No deployment, commit or push.

Manual checks (unperformed; after publishing rules):

- As b@b.co in parent mode, join the 3-place Evening Volunteer Shift: one parent registration and group membership should appear, with availability decreasing by one; retry should not duplicate seats. Cancel and expect the seat to return.
- Book the parent's two children into the remaining places: childMembers should list both names and the shift should be full. An additional participant must be rejected; Kid Mode must still be unable to book independently.

## 2026-10-25 — Clear MCFB signups and check-ins

Admin pass on both Montgomery County shifts (`mcfb-32fb545a-…`, `mcfb-26c13c3d-…`): reset groups to empty members/seats/childMembers/banned and version 0; set signupCount 0. Collection-group/list scans found zero registrations, attendanceEntries, votes, mockQrTokens, or revokedFamilies (already empty). Capacities remain 1 and 3. No app/rules changes. No commit or push. Hot-restart the mock client if the UI still shows old bookings.

## 2026-10-25 — Fix child vote-out registration read

Bugbot high finding: `finalizeRemoval` for a voted-out child called `tx.get` on `registrations/{parentUid}/shifts/{shiftId}`. Rules allow only the registration owner to read that path, while finalization runs as a non-parent voter after quorum, so the transaction always permission-denied and rolled back. Fix: derive remaining `childIds` from group `childMembers` (already loaded) and `tx.update` the registration without a prior get, same privacy pattern as adult removal using group seats. No rules change.

Verified: `flutter analyze --no-pub` on `catalog_repository.dart`; smoke “demo members can vote kids…” if present. No commit/push/deploy. Live signed-in child vote-out after published rules unperformed.

Manual checks:
- ≥3 adults on a shift with a booked child: two non-parent adults Vote out the child → child leaves Members, parent registration `childIds` drops that id, seats/signupCount decrement; no permission-denied.
- Parent of the child still sees You (cannot vote); Kid Mode cannot vote.
- Adult Vote out still removes the whole family as before.

## 2026-10-25 — Mock auto-sign-in, group kids, pre-check-in votes, attendance roster

Presentation/membership cleanup. Under `BUSHEL_MOCK` only: AuthGate auto-signs in as `a@a.co` when `BUSHEL_MOCK_PASSWORD` (or `_A`/`_B`) is provided; Profile replaces Sign out with **Switch account** between `a@a.co` (existing John C `tU7Za7rhdlcETyHVIxyLkyHAyft1`) and `b@b.co` (`SE9btPBdtfUQxy6TqhX3yJ3RfnI2`) without the full auth screen. Accounts are ensured via sign-in/register; passwords are dart-define only (`.env.example` documents the pattern). Without the mock flag, logout/auth UX is unchanged.

All modes: `setChildSignup` writes `groups/{shiftId}.childMembers`; Live group lists adults and kids immediately (not only after scan). Members can vote out volunteers and kids before check-in; quorum remains two-thirds of adults; no self-vote; parents cannot vote out their own kids; Kid Mode cannot vote. Kid removal cancels that child’s place only (no family ban/revocation). After a leader generates a QR, QR & attendance shows every group member as not scanned / scanned·pending / confirmed (leaders may read the group doc). Local demo CoordinatorStore also allows voting kids out and shows the same status rows after QR. Updated local `firestore.rules` (childMembers, child votes, leader group get); Rules API compiled with zero issues. **Developer must publish rules** before live child roster/votes work under client security.

Verified: `flutter analyze --no-pub` clean; smoke checks “group child members…”, “demo members can vote kids…”, and “My shifts exposes groups…” passed; Rules API `:test` returned `{}`. No commit/push/deploy. Signed-in mock switch / live childMembers write / vote / roster QA unperformed (needs published rules + password define).

Manual checks:
- `BUSHEL_MOCK` + password define: launches as a@a.co; Profile Switch account → b@b.co without auth screen; without mock flag, Sign out still appears.
- Book a child on Evening Volunteer Shift: Members shows the child immediately; other adults can Vote out the child only when ≥3 adults (own parent sees You).
- Leader generates mock QR: roster lists each adult/child with Not scanned yet → pending after scan → Confirmed after confirm.
- Without published rules: expect permission errors on childMembers writes / leader group read until publish.

## 2026-10-24 — Retarget MCFB shift leadership to John C

John C (`tU7Za7rhdlcETyHVIxyLkyHAyft1`) was already approved for `montgomery-county-food-bank` with preferredRole coordinator. Both imported MCFB shifts still had `creatorUid` pointing at demo account `john`. Updated both shifts’ `creatorUid` to John C. Read-back confirmed. Profile `john` bank approval left unchanged. No app/rules changes.

## 2026-10-24 — Clear MCFB signups again (demo slots)

Evening Volunteer Shift had signupCount 3; Produce Rescue Center (PM) was already 0. Deleted remaining MCFB registrations for those two shift IDs, reset both groups to empty, set signupCount 0, and confirmed capacities 3 and 1. Read-back: Evening open 3, Produce Rescue open 1. No attendance entries found for MCFB on this pass. No app changes.

## 2026-10-24 — Parent family check-in and child status/rewards

Implemented one parent scan for all children already booked for that shift, in Firebase real and mock QR modes. Check-in now reads the current registration and family names within the transaction, creates the parent and missing child attendance records atomically, and preserves pre-existing child attendance. Parent records snapshot checkedInChildIds; automatically included children carry familyCheckIn=true. No additional booking or capacity is created by scanning; unbooked children are excluded. UI lists the included children before the parent confirms check-in, instead of offering separate participant selection. Independent child submissions are denied in the repository/store as well as Kid Mode.

Confirming a parent's attendance now reads current child bookings and confirms pending included children atomically; cancelled children are skipped. Parent confirmation grants each confirmed participant the existing 100 points and each child one badge choice through the existing canonical attendance ledger. No separate writable balances, alternate mock reward store, new indexes or migrations. Existing historical parent-only attendance is not backfilled. Linked child attendance cannot be confirmed before the parent. Leader-owned real self-check-in still confirms the parent and included children together; mock leader redemption remains denied.

Removed the Kid Mode Check in navigation destination and home scan CTA, fixing the remaining navigation indexes. Kid Home now lists each booked shift as Not checked in until confirmed, then Checked in, with points and available badge choices. Pending/loading/failed attendance cannot present new confirmed rewards. Added the same family-confirmation behavior to the fully local demo and stored demo badges/features separately per child so two siblings can each claim their own choice.

Updated firestore.rules to validate linked child creation against the same-transaction parent proof, child-ID snapshot, status and server check-in timestamp; all existing ownership, booking, member, parent-mode, QR proof, mock-session, revocation and duplicate protections remain. Assigned approved leaders can get the specific shift registration to read current child bookings before confirmation; list access to others' registrations and private profile access remain denied. Current complete rules must be manually published before Firebase family check-in works. This task did not deploy rules or write live attendance/data; the October 24 earlier publication predates this change.

Verified: Flutter analysis is clean. The first analysis reported two brace-style findings and an unused local variable, all corrected before final analysis. Nine affected offline smoke checks passed (two new family/Kid Home checks plus retained camera restrictions/manual pending path, secure demo membership, pending/duplicate rewards, removal rewards, demo reset, and child-booking permission checks). One retained mock-mode catalog/child/coordinator permission check passed with BUSHEL_MOCK=true. The new local test confirms two booked children accrue rewards once and keep independent badge choices, while an unbooked sibling earns nothing. The new stream-driven widget check verifies both children's home status/points, pending-vs-confirmed badge eligibility and navigation. Fixtures supply stream inputs only; they do not simulate Firestore transactions/rules. The initial Rules API compile request returned 401 due to an expired CLI token; refreshed the existing login, then the non-deploying empty-suite compilation returned no issues. git diff --check passed.

Unperformed: signed-in client family submission/confirmation and permission QA, real or mock browser/camera rehearsal, emulator, full suite, release build and deployment. Offline checks and compilation do not establish runtime Firestore permissions or persistence. Existing pubspec.lock changes and earlier troubleshooting documentation were preserved. No commit or push. Four concrete manual checks with expected results are in docs/manual_testing.md under Parent check-in and child rewards.

## 2026-10-24 — Flutter terminal debugDumpApp crash diagnosis

Inspected the user-supplied `flutter_01.log` and installed SDK source at `C:/flutter/packages/flutter_tools/lib/src/resident_runner.dart`. The command was `flutter run -d chrome --dart-define=BUSHEL_MOCK=true`, with Flutter 3.44.8. The trace originates at debugDumpApp line 610, where the SDK uses `device!.vmService!` without checking availability. The terminal handler maps both `w` and `W` to this method. The report establishes that the widget-tree dump command was invoked; it does not establish how that key reached the terminal or why the service was unavailable, nor does it show an application QR exception.

Added README recovery guidance: return to a shell prompt, restart the same command, interact with the browser, avoid typing/pasting shell commands into Flutter's active terminal, and use supported reload/restart keys only once connected. Preserve preceding startup output if it recurs without terminal input. No application code or shared SDK modification, dependency change, Firebase operation, deployment, commit or push.

Verified: inspected crash report and matching installed source, checked Flutter's official hot-reload guidance, and `git diff --check`. Documentation-only change: no Flutter analysis/tests/builds or app launch performed. Preserved pre-existing pubspec.lock changes.

Manual checks (unperformed):

- At a fresh PowerShell prompt, launch the BUSHEL_MOCK command and interact only in Chrome: Firebase sign-in/app should open without invoking the terminal widget dump.
- Once connected, press `r` or `R` in the running terminal: Flutter should reload/restart rather than enter debugDumpApp. Capture preceding connection output if this fails.

## 2026-10-24 — Demo data cleanup: points, mock-bank shifts, MCFB slate

User requested a clean presentation dataset. Using the Firebase CLI admin token: deleted mock-bank (test) shifts `ImxyCfMPV5pux7t394Ps` and `ZkSpsN4flrXJLdqE1ngn` plus their groups/registrations; also removed extra non-imported MCFB shift `OuYjhB58U98e9KBBlNLJ` so only the two imported Montgomery County shifts remain. Cleared all registrations, attendance entries, mockQrTokens, and emptied groups for `mcfb-32fb545a-…` and `mcfb-26c13c3d-…`, resetting `signupCount` to 0. Deleted the only confirmed attendance entry (points are derived from attendance), so all accounts show zero reward points; rewardPreferences had no people docs. Banks, profiles, and coordinator approvals were not modified. `settings/mockQr` left enabled.

Verified read-back: exactly two shifts (both MCFB, signupCount 0), zero registrations, zero attendanceEntries, empty groups, zero mockQrTokens. No app/rules changes, smoke tests, or Flutter analysis. No commit or push. Signed-in UI confirmation unperformed (hot restart recommended).

Manual checks:
- Discovery/Shifts: only Produce Rescue Center (PM) and Evening Volunteer Shift under Montgomery County; mock-bank test shifts gone.
- Rewards for previous testers: 0 points until new confirmations.
- MCFB Manage check-ins: no pending/confirmed rows; Generate mock QR still available for john.

## 2026-10-24 — BUSHEL_MOCK fake camera scan for presentation

Under BUSHEL_MOCK only, Scan QR with camera opens MockCameraScanScreen instead of MobileScanner. Generating/rotating a mock QR remembers the raw code in MockQrPresentationStore for this app session (not Firestore). The fake viewfinder shows that QR in a mock frame; Scan this QR returns the code into the existing check-in confirm path. Missing/expired session codes show guidance and Enter code instead. Without BUSHEL_MOCK, CameraScanScreen and real camera behavior are unchanged.

Verified: flutter analyze --no-pub on the touched Dart files reported no issues; smoke check “mock camera shows session QR and scan returns the code” passed with BUSHEL_MOCK=true; existing “camera QR Kid Mode…” check rerun without the mock flag. No rules/index changes. No commit or push. Signed-in two-account presentation QA unperformed.

Manual checks:
- BUSHEL_MOCK: as john generate mock QR, switch to a booked Volunteer in the same browser session, Scan → see QR → Scan this QR → confirm check-in pending.
- Without BUSHEL_MOCK: Scan still opens the real camera path.
- Mock camera with no prior generate for that shift: empty guidance; manual code entry still works.

## 2026-10-24 — Fix mock QR permission-denied + food bank shift layout

Generate mock QR failed with a generic save error. Chrome logs showed `[cloud_firestore/permission-denied]`; live ruleset lacked `mockQrTokens` / `mockQrEnabled` even though local `firestore.rules` and `settings/mockQr` were present. Deployed the complete local rules to `bushel-volunteer-20260925`; read-back confirmed the new ruleset includes mock QR. Improved `catalogError` so Web `NativeError` permission failures surface the permission message instead of a connection error.

Food bank details: replaced the fixed-height horizontal shift carousel (overflow with long MCFB instructions) with a vertical list inside the page `ListView`, and added bottom padding between Manage check-ins buttons. Shift cards use a column layout so instructions wrap fully.

Verified: rules deploy succeeded; live ruleset contains mockQrTokens/mockQrEnabled; `flutter analyze --no-pub` on the two changed Dart files reported no issues. Signed-in Generate mock QR after deploy unperformed (needs hot restart). No smoke tests (UI/data/rules only). No commit or push.

Manual checks:
- Hot restart with BUSHEL_MOCK, sign in as john, Generate mock QR on Produce Rescue Center (PM): expect a BUSHELMOCK code, not a save/permission error.
- Food bank details: long instructions fully visible; page scrolls; Manage check-ins buttons are separated.
- Without mock allowlist or as a non-leader: generation still denied with a clear permission/session message.

## 2026-10-24 — Demo: approve john + transfer MCFB shift leadership for mock QR

User could not sign in as original John C (`tU7Za7rhdlcETyHVIxyLkyHAyft1`) and needed mock QR generation. Using the Firebase CLI admin token (client rules bypassed), created approved `coordinatorApplications/pw3Z0Mwp8JaXaeQ3Rvk2j5OC5AG2/banks/montgomery-county-food-bank` for profile `john`, set that profile's `preferredRole` to `coordinator`, and updated both imported shifts' `creatorUid` to `pw3Z0Mwp8JaXaeQ3Rvk2j5OC5AG2`. Original John C bank approval was left in place. Earlier the same day, `settings/mockQr` was created (`enabled=true`, `expiresAt=2026-11-01T05:00:00Z`, both MCFB shift IDs). Read-back verified approval, preferredRole, both creatorUid values, and mockQr settings. No app code, rules, or index changes. No smoke tests or Flutter analysis (data-only). No commit or push. Signed-in Generate mock QR / volunteer redeem / confirm remain unperformed.

Manual checks:
- Sign in as john with BUSHEL_MOCK=true, Coordinator preference: Groups → QR & attendance on either MCFB shift should offer Generate mock QR and show a BUSHELMOCK code.
- A different adult Volunteer booked on that shift should redeem pending attendance; john confirms → 100 points. john must not redeem their own mock code.
- After the demo, set settings/mockQr.enabled to false.

## 2026-10-23 — Correction: only QR credentials are mocked; Firebase remains live

User clarified that BUSHEL_MOCK must retain Firebase. This supersedes the earlier Firebase-free mock QR implementation below. BUSHEL_MOCK now starts FirebaseBootstrap and takes precedence over BUSHEL_DEMO; BUSHEL_DEMO alone retains its separate local sandbox. Added a persistent “Mock QR · Firebase data is live” banner. Removed the local mock QR generation cards and immediate local point awards.

Live assigned/approved coordinators use the existing QR & attendance screen to generate/rotate distinct BUSHELMOCK tokens. Firestore mockQrTokens/{shiftId} stores only the double-hash verifier and expiry; real shift token fields are untouched. Mock tokens expire in 15 minutes and bypass only the shift-time restriction during an enabled presentation session. Adult volunteers with real bookings redeem via the existing scan/manual path into pending canonical Firebase attendance marked mockQr=true. Kids, child participants, Coordinator-role users, and the assigned leader cannot redeem; server rules enforce parent mode, participant ID, profile preference, and creator exclusion. Existing membership/booking checks, revocation handling, one record per participant/shift, leader confirmation and derived rewards remain in effect. Confirmation awards 100 real persisted points; restarting or using other devices does not clear them. One shift cannot earn points again later via the real QR path.

Added backend enforcement separate from the build flag: administrator-owned settings/mockQr must contain enabled=true, an expiresAt Timestamp in the future, and a shiftIds array explicitly listing presentation shifts. Missing/disabled/expired settings deny mock writes; normal QR rules keep their current hash/expiry/shift-time checks. Clients cannot enable the setting. No application validation or real attendance rule was weakened to make tests pass.

Required developer action before the mock QR flow can run: manually publish the complete current firestore.rules and provision the expiring settings/mockQr allowlist in bushel-volunteer-20260925 / (default). Exact fields and the two imported shift IDs are in README. No new indexes. The project plan reserves rules publication for the developer, so no deployment was attempted. No settings, tokens, attendance, rewards or other live documents were written during this correction; only the non-deploying Rules API compilation request was sent.

Verified: Flutter analysis reports no issues after fixing two brace-style findings. Six affected offline checks passed without mock flags (two camera/fallback checks, two existing secure QR checks, mock/real proof separation check, and leader QR availability during attendance query failure). One additional offline check passed with BUSHEL_MOCK=true, confirming Firebase startup selection, a bound live catalog, kid/child/coordinator rejection before repository submission, real repository submission for adults, and points derived from the attendance stream after confirmation. Replaced the old local mock points test; the fixture records calls and supplies stream inputs, without simulating backend persistence or authorization. The Firebase Rules API compiled the complete rules with zero issues, using an empty test suite (no deployment or data tests). git diff --check passed.

Unperformed: signed-in client permission/persistence checks, actual browser/Android/camera rehearsal, emulator suite, full suite and release builds. Admin compilation and offline smoke checks do not establish runtime client security. Preserved the existing pubspec.lock changes and earlier real catalog import files. No commit or push.

Manual checks (unperformed; after developer backend setup):

- Launch with BUSHEL_MOCK=true, sign in as John C, and open Montgomery County Food Bank: real shifts should appear. Generate a mock code before its shift window; a different booked adult Volunteer should submit pending Firebase attendance. John C confirms, and the volunteer gains 100 points that remain after restart.
- Try child selection/Kid Mode, Coordinator role and an unapproved adult: mock redemption or generation should be unavailable/denied. A matching code must not bypass an absent booking, removal or duplicate attendance.
- Rotate a code, then try the old/expired/wrong-shift code: no attendance or points should be added. Disable or expire settings/mockQr: mock generation/redemption should fail even in a mock build.
- Launch without mock flags: normal real QR generation/check-in must retain its shift-time window and must reject BUSHELMOCK codes; Firebase accounts and catalog should be the same.

## 2026-10-23 — Montgomery County Food Bank real catalog import

User requested adding Montgomery County Food Bank, assigning existing user John C, and copying the timing/open slots from two linked real VolunteerHub events. Refreshed the existing Firebase CLI session and read the configured `bushel-volunteer-20260925` / `(default)` database. Found exactly one `John C` profile, already with coordinator presentation preference; no existing real bank or matching shifts. Preserved existing mock bank, shifts, registrations, profile data, and earlier mock QR work.

Created these six documents atomically with create-only preconditions:

- `banks/montgomery-county-food-bank`: official name/address and office hours from https://mcfoodbank.org/contact-us/. Approximate map pin at 30.2164421, -95.4440575 is the OpenStreetMap Food for Life Way street geocode (way 21893929), not a verified building entrance.
- `coordinatorApplications/tU7Za7rhdlcETyHVIxyLkyHAyft1/banks/montgomery-county-food-bank`: approved assignment for the existing John C profile, with administrator-assignment provenance rather than a fabricated user application. Existing profile preference and other approvals were unchanged.
- `shifts/mcfb-32fb545a-9d5d-476a-8127-e8c4621e3456`: Produce Rescue Center (PM), October 26, 2026, 13:00–16:00 America/Chicago (CDT); capacity 1, signupCount 0; startsAt 18:00Z.
- `shifts/mcfb-26c13c3d-8a03-4f49-b73d-59fa2447b82a`: Evening Volunteer Shift, October 27, 2026, 17:00–19:00 America/Chicago (CDT); capacity 3, signupCount 0; startsAt 22:00Z.
- Matching `groups/{shiftId}` for both shifts, with empty members/seats/banned and version 0. John C is creator/leader; no registration was invented for him or external volunteers, so all imported places remain open.

Sources: https://mcfoodbank.volunteerhub.com/vv2/event/32fb545a-9d5d-476a-8127-e8c4621e3456 and https://mcfoodbank.volunteerhub.com/vv2/event/26c13c3d-8a03-4f49-b73d-59fa2447b82a. Web lookup could not read the JavaScript pages and the Browser skill found no connected browser. Read their public event-detail API instead. Confirmed the page rendering uses `evt.disposition.longStatusText`: 1 slot / 3 slots remaining. The top-level `evt.slotsRemaining` values were 25 / 16, which were not the displayed availability and were not imported. Rechecked titles, start/end times and displayed availability immediately before the write. These are one-time snapshots; external slots may change. Instructions include age/supervision requirements, arrival guidance, source URLs and separate VolunteerHub registration notice. End times are in instructions and the source manifest because the existing live schedule schema stores only start times; no schema/rules change was made. The app does not enforce the source site's age eligibility or complete its registration/waiver process.

Added a source manifest and a narrowly scoped create-only importer in `tools/firebase/`. The default invocation validates locally without network or writes; `--apply` verifies the coordinator and public source, creates all records atomically, and compares all saved fields on read-back. Existing documents cause the whole commit to fail rather than overwrite. No ongoing synchronization or new app behavior was added.

Verified: local manifest validation, fresh public source checks, successful atomic Firebase commit and field-by-field read-back of all six records, `git diff --check`. Administrator read-back establishes stored data only, not client permissions. No Dart changes in this task, so Flutter analysis/tests were not run. No signed-in client QA, emulator, release build, rule/index deployment, commit or push was performed.

Manual checks (unperformed):

- Launch normal Firebase mode (without demo/mock flags), sign in, open Montgomery County Food Bank: both shifts should show the correct dates/start times, 1 and 3 available places, and full time ranges in instructions. Local demo mode intentionally will not load these database records.
- Sign in as John C in adult mode: the new bank should have approved coordinator access and both shifts should appear in Groups / QR & attendance. Another unapproved adult should not gain those management controls.
- As an eligible volunteer, book and then cancel a place: availability should decrease and restore. A second booking on the 1-place shift while full should fail; this still does not reserve a VolunteerHub place.

## 2026-10-23 — Congressional App Challenge mock QR mode

Added explicit `BUSHEL_MOCK=true` command-line mode selecting the local, Firebase-free demo. Preserved normal Firebase startup and the existing secure QR implementation. Assigned demo coordinators generate/rotate shift-specific BUSHELMOCK codes in Groups, including shifts outside the real attendance time window. Codes expire after 15 minutes. Only booked adult volunteers can redeem; coordinators, Kid Mode, and parent check-in for child participants are denied in the store as well as the UI. Successful mock redemption immediately earns 100 points once per shift, using existing Rewards thresholds (five shifts unlock Harvesting Hero). Added generation cards for every managed demo shift, a mock banner, check-in instructions, and README presentation steps. State stays in one app instance and clears on reset/restart. No Firestore/rules changes or deployment needed for mock mode.

Verified: cached SDK formatting completed; Flutter analysis passed with no issues; two existing secure QR smoke checks passed without the mock flag; one new focused mock permission/duplicate-points smoke check passed with `--dart-define=BUSHEL_MOCK=true`; `git diff --check` passed. The first mock test failed because a seeded shift has no parseable start time; fixed mock generation/check-in to ignore schedules entirely, then reran analysis and the failed check successfully. Standard SDK launch stalled; direct cached SDK execution initially hit tool-state sandbox permissions, then ran with scoped escalation. Preserved the pre-existing pubspec.lock changes.

Unperformed: browser/device launch, camera, signed-in/live backend, emulator, release build, full suite. No commit, push, or deployment.

Manual rehearsal ideas (unperformed):

- Start with BUSHEL_MOCK, choose Coordinator, generate codes in Groups, switch to Volunteer via Profile, book and redeem five different shifts within 15 minutes: points should reach 500 and Harvesting Hero should unlock in Rewards.
- Rotate a code, then try the old code or a different shift's code as a booked volunteer: it should fail with no points; the newest matching code should award 100 only once.
- Try Scan as Coordinator and Kid Mode: mock redemption should be unavailable. As an adult volunteer with booked children, only the adult should be offered for mock check-in.
- Reset demo: points/codes should clear and onboarding should reopen. Launch without flags: Firebase startup and real QR rules should remain in effect.

## 2026-10-12 — Slice 25: Android/Web camera QR scanning and handoff

Replaced the mock QR painter with qr_flutter real QR rendering, an expiry-aware leader display, and selectable manual code. Added mobile_scanner camera routes on Android/Web; camera acquisition happens only on user action. The plugin-owned controller handles app lifecycle and disposal. Denied permission, unavailable/busy cameras, unsupported platforms, and insecure Web origins show messages with manual entry fallback. Android declares CAMERA and optional camera hardware. Camera results and typed codes feed the same Slice 24 check-in method; detection alone never submits. Kid Mode has no scanner/manual/check-in controls, and direct server creates require parentMode. Token expiry hides the displayed QR; rotation changes the verifier. No Cloud Functions or paid-plan features.

Verification: two new Slice 25 smoke checks passed for real QR rendering/manual pending attendance and Kid Mode/unsupported-camera fallback. The existing leader-QR-during-attendance-error and live-attendance-update checks also passed after the screen changes. The first test run had compile errors from a test-only QR API assumption and missing foundation import; after fixes, the tests exposed viewport sizing and debug platform-override cleanup issues. Fixed those harness issues and reran only the two failed camera checks; both passed. Slice 24's two token/member checks had already passed with its two existing affected checks. Six unique affected checks passed across the two slices; no full suite run. Flutter analysis initially reported 17 brace-style findings; applied only that lint's fixes and reran because the first analysis failed. Final analysis reports no issues. The new rules compiled with no issues through the non-deploying Rules API before Slice 25 (no further rules changes). git diff --check passed.

Read-only inspection of installed package configuration found scanner Android compileSdk 36 / minSdk 23 and the installed Flutter defaults compileSdk 36 / minSdk 24; no app SDK override was needed. This is source inspection, not an Android build. No actual camera, device permission denial, Android/Web launch/build, live client permission/persistence test, emulator suite, release build, deployment, commit, or push was performed. Developer manual QA remains open.

Updated plan, README token schema/security rationale and exact manual deployment instructions, and manual test menu (four checks each for Slices 24 and 25). Publish the current complete firestore.rules manually to bushel-volunteer-20260925 / (default); the October 9 publication predates secure tokens. No new indexes: firestore.indexes.json is unchanged. Verify the four existing ascending COLLECTION_GROUP fields on attendanceEntries/revokedFamilies ownerUid/leaderUid are READY. Reopen updated clients and generate fresh QRs; old mock-code writes/check-ins are denied under the new rules, while existing attendance/reward history remains usable. Existing pubspec.lock transitive downgrades were preserved; this work makes crypto direct and adds mobile_scanner, qr_flutter, and qr. analysis_options.yaml was unchanged.

## 2026-10-12 — Slice 24: secure QR tokens

The saved CLI authentication now permits the non-deploying Rules API check. Implemented 256-bit Random.secure tokens held only in leader screen/demo memory. Firestore stores qrTokenHash = SHA256(lowercaseHex(SHA256(rawCode))) plus qrExpiresAt, while canonical attendance stores tokenProof = lowercaseHex(SHA256(rawCode)). Rules validate hashing.sha256(tokenProof).toHexString().lower() against the public verifier; reading that verifier cannot produce an accepted proof. Raw secure tokens are never written to Firestore. A proof is a sensitive bearer credential, readable only in existing private owner/leader attendance, and is usable only during the same shift/token window. It must not be published.

Only the assigned approved leader may generate/rotate; every generation replaces the verifier. Expiry is the earlier of 15 minutes from generation and 4 hours after startsAt. Generation/check-in opens 30 minutes before startsAt. Current group membership and a current participant booking are required; Kid Mode cannot independently check in. Parents select themselves or a booked child. One canonical participant/shift record rejects reuse, preserving pending confirmation/rewards and the existing assigned-leader adult self-confirmation exception. A shift QR is shared across members; already-used means the same participant has already checked in, not global consumption by the first person.

Verification: the changed rules compiled with no issues through the non-deploying Rules API. Two new secure-QR smoke checks and two existing affected attendance/leader checks passed (four total). No emulator/live client permission suite or release build. Flutter analysis is deferred to the single requested run after Slice 25. Added crypto as a direct dependency without reversing the developer's existing SDK-compatible lockfile resolution. No deployment, commit, or push. Developer must publish the updated firestore.rules before using this revision; no new indexes for Slice 24. Slice 25 follows.

## 2026-10-09 — Developer-reported manual rules/index publication

The developer confirmed manually publishing the entire repository firestore.rules, including coordinator contacts and family removal, and creating the indexes. This is developer-reported publication; active-source equality and index READY status were not independently verified. The separate non-deploying Rules API retry still returned HTTP 401 with the saved CLI credential. Slice 24 remains blocked before implementation; Slice 25 has not started. Refresh Firebase CLI login before resuming source validation. No agent deployment, app/rules changes, Flutter tests, commit, or push occurred. Documentation diff checked.

## 2026-10-09 — Part 2 blocked before implementation

Verified from the official Firebase rules-language reference that hashing.sha256 exists (https://firebase.google.com/docs/reference/rules/rules.hashing). Attempted only the requested non-deploying source validation of the existing firestore.rules using projects/bushel-volunteer-20260925:test. The workspace sandbox initially denied access to the CLI login file; the approved elevated retry reached the API and returned HTTP 401. No credentials were printed. The initial file-access failure did not establish that the login file was absent. The API did not validate the source, and this does not establish the deployment account has permission (the developer separately reported deploy HTTP 403).

Stopped at this blocker as requested. Slice 24 implementation and Slice 25 camera work were not started. Refresh Firebase CLI authentication, then resume with non-deploying validation; resolve deployment permissions separately. No Dart, rules, indexes, or dependency changes were made. No automated smoke tests, Flutter analysis, emulator/live-backend suites, release builds, deployment, commit, or push were run.

## 2026-10-09 — Part 1: authentication closeout and current plan

Marked Slices 12–13 complete based on developer manual verification on both Web (Edge/Chrome) and the Android emulator (Pixel 7): Firebase sign-in works, the session persists across app restart, logout returns to the sign-in screen, and an invalid password shows an error without opening the app. These are developer-reported checks; no additional authentication checks are claimed.

Shortened plan.md while retaining the testing policy and definition of done. Removed stale audit references from the plan and marked the September 28 audit archived, correcting its contradictory statements about records subsequently deleted September 29. Pending coordinator-contact, family-removal, and revokedFamilies index deployment belongs to the developer; their CLI deployment failed with a 403 permission error. No deployment was attempted.

Inspected the working diff: analysis_options.yaml has no uncommitted change. pubspec.lock downgrades 12 transitive packages and changes its Dart minimum from >=3.13.0 to >=3.12.2, matching the project's SDK constraint. Recommend retaining this SDK-compatible resolution provisionally. Both files were preserved; no revert or commit. Documentation diff inspected; no Flutter, emulator, or backend tests run for Part 1.

## 2026-09-29 — User-requested shift-data reset

The user requested clearing all shift data. Recursively cleared only `shifts`, `groups` (including votes), `registrations`, and `attendance` in `bushel-volunteer-20260925`, `(default)`. Read-only collection-group verification returned zero remaining shifts, groups, votes, registrations, attendance parent documents, and attendance entries. Banks, accounts/profiles, family definitions/challenges, coordinator applications, and contacts were not modified. Shift-derived points, badges, and challenge progress now have no attendance records to count.

Automatic approval review rejected the initial broader command because it included the entire `rewardPreferences` collection. Narrowed the operation to the four authorized shift-data collections; reward preferences were left untouched. The pre-delete audit found no shift-linked preference documents. No deployment, commit, or push was performed. This supersedes the earlier audit's legacy-shift inventory; no Flutter tests were needed for this data-only operation.

## 2026-09-29 — Parent booking controls, leaving shifts, and coordinator contact

**Request and clarification:** Parents manage children's bookings, adults can leave, parents can see all children's bookings with individual Leave and coordinator call/text actions, and Kid Mode cannot join/leave. The user's later “no” was interpreted as keeping the parent-attendance requirement after they initially chose independent bookings. Independent-booking changes were removed; no such schema or behavior was deployed.

**Implemented:** Replaced family checkboxes with a per-child schedule in Family Center and My shifts, a shift chooser restricted to the parent's booked shifts with open capacity, and individual Leave buttons. Adults have a Leave shift action with no date/attendance cutoff. Parent departure continues to atomically cancel managed child places, with an explicit confirmation message. Kid Mode is blocked by UI/store controls and existing server rules; demo kids no longer receive an automatic default booking.

**Contact:** Added optional coordinator phone editing in Profile and removed the fake hardcoded number. Phone values normalize punctuation/spacing and accept 7–15 digits with an optional leading +. Profile and `coordinatorContacts/{uid}` save atomically; only the explicitly shared phone is readable by signed-in adults, with no list permission and no access to private profiles. The form explains sharing and clearing it. Family booking cards display Call/Text or “no number provided”; load errors show retry. The official Flutter `url_launcher` package opens device handlers and reports unsupported devices; no calls or texts were initiated during implementation.

**Verification:** All thirteen offline smoke tests pass, including one new focused child-leave/missing-contact check and expanded Kid Mode protection coverage. Static analysis is clean after brace-style fixes. Firebase's non-deploying source validation returned no issues. No emulator suite, client backend mutation test, release build, commit, or push was performed. Contact/profile rules require fresh deployment approval; they have not been deployed. Manual device and persistence checks remain pending.

## 2026-09-29 — Approved shift-form rules deployment

Following the user's explicit approval, deployed `firestore.rules` to `bushel-volunteer-20260925` successfully. The active rules were fetched and verified as an exact match to the local file. Release timestamp: `2026-09-29T22:27:02.110191Z`; ruleset: `e6dfa67d-aad9-4a57-8003-ab0512d2da2d`.

Production now permits 00:00–23:59 and optional instructions up to 500 characters, with 40-character shift names and 30-character stations. No existing shift documents were altered, no indexes needed changes, and no client mutation tests were run. Manual checks: future midnight succeeds while 24:00 fails; length limits hold; saved instructions persist and display after restart. This supersedes the deployment-blocked status in the preceding implementation entry.

## 2026-09-29 — Military time and location instructions

**Request:** Correct military time to 00:00–23:59, reduce station/name length, and provide a box for specific location instructions.

**Changes:** Creation accepts 0:00 and normalizes it to 00:00; 24:00 is rejected. The current-minute/365-day window remains. Shift names are limited to 40 characters, stations to 30, and optional multiline location instructions to 500. Instructions persist on the shift and appear on bank shift cards, My shifts, and check-in. Existing records without instructions decode as empty, and existing names are not truncated. Matching Firestore rules enforce these limits on new records.

**Verification:** Static analysis and three existing affected smoke checks passed after correcting a misplaced display widget. No new tests, emulator runs, or live client writes. The attempted rules deployment was rejected by automatic approval review: the earlier approval covered the previous prepared ruleset, not this modification. New explicit approval is required; production still uses the prior 01:00–24:00 validation and does not allow instructions. No deployment occurred for this change.

**Manual checks after deployment:** Save a future 0:00 shift and verify 00:00 display; reject 24:00. Try pasting overlong names/stations and verify 40/30 limits. Save multiline instructions, restart, and confirm they appear on shift cards and check-in; legacy shifts should still load without instructions.

## 2026-09-28 — Approved Firestore deployment

The user explicitly approved deployment of the prepared rules and indexes. Ran `firebase deploy --only "firestore:rules,firestore:indexes" --project bushel-volunteer-20260925 --non-interactive`; deployment succeeded. Read back the active rules and verified an exact match to local `firestore.rules`. Release update: `2026-09-29T02:15:18.620415Z` (September 28, Chicago); ruleset `f42fefb4-d62b-4108-9764-7eafcb8f4022`.

Both attendance collection-group indexes (`ownerUid` and `leaderUid`) were verified READY after their build completed. Existing shifts, registrations, and schedules were not modified. No app build, hosting deployment, client mutation test, commit, or push was performed. Manual client checks remain: valid shift creation, assigned-leader QR generation, and attendance loading/check-in.

## 2026-09-28 — Live permission audit and group navigation

**Request:** Investigate failed shift creation, QR generation, attendance loading, old malformed schedules, and inaccessible removal screens.

**Live findings:** Read-only inspection confirmed the deployed rules are Slices 20–21 (release updated September 27), not the previously documented Slice 19. They reject the newer scheduling fields and contain no attendance/QR grants. Required attendance collection-group indexes are absent. Found three shifts, all with malformed times and past/far-future dates; each has its group and consistent member-registration/seat/signup counts. All creators have approved applications. No removal votes exist; groups contain two, one, and one adults, making removal impossible under the unchanged two-thirds/no-self-vote policy. Detailed findings and IDs are in `docs/firestore_audit.md`. No dates were guessed or records changed.

**Changes:** My shifts shows all booked shifts instead of hiding them behind a selected calendar date. Cards remain clickable and now expose **View group & members**; Home opens My shifts directly when bookings exist. Small groups explain the voting limit. Removed an unused rules helper flagged during source compilation.

**Verification:** One targeted offline navigation smoke check passed; Flutter analysis clean. Firebase Rules API source compilation returned no issues after removing the helper. This was not an emulator suite or a live client permission test. Deployment requires approval; production writes, legacy cleanup, release builds, commits, and pushes were not performed.

## 2026-09-28 — Scheduling bounds, empty check-in, and QR access

**Request:** Restrict times to 01:00–24:00 and group creation to now through one year ahead; fix the reported ShiftListing dropdown assertion and coordinator QR access.

**Changes:** Added shared schedule validation for the creation form, repository, and demo store. New times normalize to HH:mm; 24:00 means midnight ending the selected date. The creation window uses current-minute precision and a rolling 365-day year. Date picker bounds match the window; typed dates are checked with time on submission. New Firestore fields `startsAt` and `utcOffsetMinutes` bind the stored calendar date/time to the actual instant; pending rules enforce format, consistency, and the server-time window. Existing records remain readable.

**Fixes:** Dropdown values now use persistent shift IDs (shift identity in demo), with selection reconciled after updates and no dropdown for an empty list. QR generation no longer waits for a successful attendance query; the approved creator can generate it even with no attendees or a query error. Approval/assigned-leader enforcement remains intact. Production QR writes may still fail until the pending rules are deployed.

**Verification:** The three affected smoke checks passed: schedule bounds, populated/empty/repopulated check-in streams, and QR controls during attendance failure. Added only two smoke tests and extended an existing one. The QR fixture initially lost its error before subscription; corrected that fixture and reran only that failed check. Static analysis passed after one brace-style fix. No emulator, live backend test, build, deployment, commit, or push. Manual checks were added to `docs/manual_testing.md`; rules/index deployment and client QA remain pending.

## 2026-09-28 — Slices 22–23: persisted attendance and rewards

**Request:** Build Slices 22 and 23, retaining the manual-first testing policy.

**Implemented:** Persisted per-shift simulated QR, private participant attendance, and assigned approved leader confirmation. Bank details and coordinator Groups expose attendance management without requiring the creator to join the group. Check-in follows live registrations, handles stream updates, and displays loading/error/retry states. Canonical per-person/per-shift records and transactions make retries idempotent; rules prohibit direct confirmed creates, deletions, forged totals, or confirmation by other coordinators.

**Rewards:** Confirmed records derive 100 points per participant per shift and existing adult badge thresholds. Each confirmed child shift grants one immutable badge choice; a proof-backed featured badge persists independently. Family goals explicitly count 1–100 all-time distinct confirmed family shifts, deduplicating multiple family members. Legacy text challenges retain an explanatory notice. No Cloud Function, writable balance, real QR scanner, or token security was introduced. Demo behavior remains local.

**Verification:** Nine offline smoke checks passed, including two new checks for duplicate/pending reward exclusion and live check-in stream updates. Static analysis initially reported six brace-style issues; after fixing those, analysis passed with no issues. No emulator, live backend test, release build, or deployment was run. Backend permission/persistence checks remain manual and are listed in `docs/manual_testing.md`.

**Deployment:** Production remains on Slice 19 rules. Slices 20–23 require authorized deployment of rules and the new owner/leader attendance collection-group indexes, followed by manual client QA. Child attendance names are visible to the assigned leader, not general group members. No commit or push was performed.

## 2026-09-27 — Manual-first QA and test-suite reduction

**Request:** Refactor the plan, minimize automated testing/token overhead, remove redundant or elaborate tests (especially emulator tests), and require manual testing ideas in future agent handoffs.

**Changes:** Reorganized `plan.md` around current status, remaining slice boundaries, and a manual-first testing policy. Added root `AGENTS.md` so future agents discover that policy. New features receive at most 0–2 small smoke tests for severe regressions; low-risk work may need none. Routine emulator/live suites and release builds are no longer completion requirements. Final feature responses must include 2–4 specific developer manual checks with expected results.

**Pruning:** Replaced 46 Flutter tests across six files with seven short offline checks in `test/smoke_test.dart`: demo startup/reset, Firebase fail-closed startup, logout cleanup, late-account response isolation, no mock fallback for failed live data, approval-dependent coordinator UI, and parent-managed Kid Mode bookings. Removed long navigation/scroll scripts, field/schema permutations, redundant retry tests, badge/calendar detail checks, and fake persistence/voting implementations. Deleted all five automated backend scripts, including the 164-check emulator/live harness and standalone Auth runner. Kept the manually invoked Flutter connection diagnostic. Extracted the small HTTP helper into `tools/firebase/firestore_rest.py` so catalog administration remains functional.

**Manual QA:** Added `docs/manual_testing.md` as a pick-the-relevant-checks menu, not a mandatory full regression run. Updated README commands and removed retired-suite instructions. App behavior and Firestore security rules were not changed by this cleanup. Historical test counts in older log entries describe earlier runs, not the current testing policy.

**Verification:** Ran analysis once (clean), the reduced seven-test suite once (all pass, about two seconds of test execution), and `catalog_admin.py --help` to check local imports without contacting Firebase. No emulator, live-data test, release build, or deployment was run for this cleanup. Manual application/backend checks remain developer work. The previous deployment authorization boundary is unchanged.

## 2026-09-27 — Slices 20–21 and coordinator applications

**Request:** Build both groups/voting and persistent Family Center, plus applications on bank pages that administrators approve in the database.

**Implemented:** Bank-specific applications with required contact/reason fields, pending/approved/rejected status, retained form input on errors, and approval-controlled shift creation. Trusted administrators review the application document directly or use `catalog_admin.py approve/reject`; legacy grants no longer authorize coordination under the new rules.

**Groups:** Shift creation initializes a group. Adult signup/cancellation changes registration, capacity, and group membership atomically. Current adults vote once per target per membership version. Firestore rules verify a two-thirds quorum; removal atomically deletes the registration and adult/child places, restores capacity, revokes group access, and blocks immediate rejoining. Membership changes invalidate stale votes. Interrupted finalization has a retry action. Other families cannot read private registrations.

**Families:** Parent-owned kids, challenge titles, and profile selection persist in a private family document. Parents reserve capacity-counted child places in their own shifts. Kid Mode restores the child's real shifts and cannot independently sign up, coordinate, or vote. Attendance/reward/challenge progress remains outside this slice; demo mode stays local.

**Validation:** Clean Flutter analysis; all 46 Flutter tests pass; Web build succeeds. All 164 emulator backend checks pass (45 foundation, 43 catalog, 76 community). Tests include denial paths, last-slot races, stale/duplicate votes, atomic removal cleanup, family privacy, and persistence. Temporary emulator fixtures are cleaned up. The read-only live audit found zero existing shifts needing group migration.

**Deployment boundary:** Automatic approval review rejected production Firestore rules deployment and isolated live tests because the user had not explicitly authorized those production security changes. No new rules were deployed and no live test fixtures were created. Implementation is ready; live deployment/tests await user approval. Interactive platform verification remains open. No commit or push was made; pre-existing workspace changes were preserved.

## Project Overview

- **App Name:** Bushel
- **Purpose:** A family-friendly food bank volunteering app for discovering nearby food banks, viewing volunteer shifts, checking in, tracking community impact, and supporting coordinator and Kid Mode experiences.
- **Target Users:** Individual volunteers, families and children volunteering together, and food bank coordinators.

## Features Implemented

1. Flutter repository scaffold and Bushel Material 3 theme - **Status: Complete**
2. Responsive onboarding welcome screen - **Status: Complete**
3. Name, role, and family onboarding choices - **Status: Complete**
4. Mock volunteer home dashboard - **Status: Complete**
5. Three-bank mock discovery carousel - **Status: Complete**
6. Food bank detail pages with descriptions and operating information - **Status: Complete**
7. Mock bank shifts with dates, stations, and remaining capacity - **Status: Complete**
8. Recommended food banks on detail pages - **Status: Complete**
9. Local custom shift creation and sideways shift carousel - **Status: Complete**
10. Available shift signup and My Shifts schedule - **Status: Complete**
11. Mock map with tappable food bank markers - **Status: Complete**
12. Full calendar, real map provider, rewards, Kid Mode, and coordinator dashboard - **Status: Not Started**
13. Simulated station QR check-in with points - **Status: Complete**
14. Rewards progress with three point-based badges - **Status: Complete**
15. Kid Mode with simplified check-in and 25 selectable badges - **Status: Complete**

## Prompts Used

### Project Setup: Repository Root

**Prompt:**

> .
> └── bushel/
>     └── super-giggle (git root)/
>         ├── docs/
>         │   └── plan.md
>         ├── lib/
>         │   └── main.dart
>         └── rest of flutter stuff
>
> Edit plan.md so that project repository matches this root

**Result:** Updated the build plan to treat `bushel/super-giggle/` as the existing Git root and use root-relative Flutter paths.

**Modifications:** Removed instructions to create a nested repository, run `git init`, or replace the existing remote. Removed a machine-specific path from the setup instructions.

### Feature: Slice 0 Flutter Setup

**Prompt:**

> implement slice 0. follow docs at plan.md, don't commit work once finished

**Result:** Generated the Flutter scaffold directly in the existing Git root, added Bushel branding, configured a warm green Material 3 theme, created a minimal landing screen, and added a project README.

**Modifications:** Updated platform display names, replaced the generated counter test, and preserved the existing Git history and remote. No commit was created.

### Screen: Onboarding

**Prompt:**

> setup onboarding using this ui. and information

**Result:** Created a responsive onboarding flow inspired by the supplied visual reference. It includes a branded hero, first-name entry, volunteer/coordinator selection, family volunteering toggle, and local session state.

**Modifications:** Added mobile scrolling, form validation, a family/Kid Mode option based on the project plan, and widget tests for successful onboarding and missing-name validation.

### Screen: Home Dashboard

**Prompt:**

> we want to implement this home screen that opens after you onboard. this screen should just show mock data for now, and will late link to other screens we are adding

**Result:** Added a responsive mock home dashboard that opens after onboarding. It shows a personalized greeting, next shift, impact statistics, nearby food banks, urgent volunteer opportunities, and bottom navigation.

**Modifications:** Added temporary “coming soon” snackbars to future navigation and action points so later screens can be connected without prematurely implementing them.

### Feature: Slice 2 Food Bank Details

**Prompt:**

> I have this existing code: the home screen with 2 mock food banks Begin work on slice 2 Add the following features: - one more mock food bank - bank shifts, description, and the recomended food banks at the bottom

**Result:** Added Martha’s Kitchen as the third food bank and created navigable detail pages for all three banks. Each detail page contains a description, address, hours, upcoming shifts, stations, availability, and recommended banks.

**Modifications:** Moved food-bank content into reusable mock models and a shared data file. Kept signup as a Slice 3 placeholder and added an interaction test for home-to-detail navigation and recommendations.

### Documentation: Development Log

**Prompt:**

> create a development_log.md file in docs which will keep track of our progress. this will track prompts used day to day to create new features and solve bugs, follow this format:

**Result:** Created this development log and backfilled the project history using the prompts and outcomes recorded in the development conversation.

**Modifications:** Added current statuses, implementation notes, resolved challenges, lessons learned, and planned improvements.

### Feature: Slice 3 Custom Shifts

**Prompt:**

> Begin work on slice 3
> Add the following features:
> - Give people the ability to add their own shifts
> - Shifts should pop up in the sideways scroll bar like they already were

**Result:** Added a local custom-shift form to each food bank detail screen. Newly created shifts appear immediately in the horizontally scrolling upcoming-shifts row.

**Modifications:** Added required validation for shift name, date, time, station, and available spots. Custom shifts remain in memory for the current detail-screen session, and automated coverage verifies creation and horizontal-list display.

### Feature: Shift Signup and My Shifts

**Prompt:**

> shifts should be viewable as a list of different times and show available slots with a button to sign up. if you click that button and then confirm the shift is added to your shifts, viewable on the shifts page. shifts page will eventually show a calendar populated with available shifts.

**Result:** Added a schedule screen with Available and My shifts views, a mock date strip, time-based shift cards, remaining slot counts, signup confirmation, and shared local signup state.

**Modifications:** Connected the home bottom navigation to the Shifts page and reused the signup flow on food-bank detail cards. The date strip is intentionally a calendar placeholder until the full available-shift calendar is implemented.

### Feature: Slice 4 Mock Food Bank Map

**Prompt:**

> I want to implement the next step can you help me.

**Result:** Implemented Slice 4 as a lightweight mock map containing all three food banks, a current-location marker, selectable bank pins, a bank preview, and navigation to food bank details.

**Modifications:** Connected both the Banks bottom-navigation destination and the home screen’s See map action. The map is drawn locally without API keys, network access, or a map SDK so it remains consistent with the mock-first plan.

### Feature: Interactive Houston Map

**Prompt:**

> Implement fluttermap, latlong2, and geolocator. for the map make sure it is centered around Houston to start. have a find my location button but don't implement functionality yet. use a simple ui that matches the rest of the project.

**Result:** Replaced the illustrated map with an interactive `flutter_map` centered on Houston, backed by `latlong2` coordinates and OpenStreetMap tiles. Added `geolocator` for the future location feature.

**Modifications:** Added Houston-area coordinates to each mock food bank, preserved tappable branded markers and detail previews, included map attribution, and added a Find my location button that only displays a coming-soon message without requesting location access.

### Feature: Map Key and Persistent Navigation

**Prompt:**

> i want there to be a key to the map. this key will show different banks by having an arrow point to the bank locations. i want to fix the navigation bar because make the navagation bar stick in all pages

**Result:** Added a map key that pairs every food bank with its marker color and lets users select a bank directly. Added the shared Bushel navigation bar to the main post-onboarding screens.

**Modifications:** Changed map markers to colored location arrows, kept the bank preview behavior, and made Home, Banks, and Shifts consistently accessible from Home, Map, Shifts, and food-bank detail pages. Scan and Community remain visible placeholders for future slices.

### Improvement: Map Key Leader Arrows

**Prompt:**

> Make the key arrows point to map locations.

**Result:** Connected each map-key entry to its corresponding food-bank marker with a matching colored leader arrow.

**Modifications:** The arrow endpoints are calculated from each bank’s geographic coordinate and repaint as the interactive map moves. The overlay ignores pointer input so map panning, zooming, and marker taps continue working normally.

### Improvement: Directional Map Key Icons

**Prompt:**

> remove the lines, point the color arrow icons next to each name of food bank towards where its location is on the map. so if you were looking off way to the left of Houston all 3 icons would be pointing to the rightside of screen

**Result:** Removed the map-spanning leader lines and converted the colored key icons into live directional arrows.

**Modifications:** Each icon calculates its direction from the key to the bank’s projected screen coordinate. The arrows rotate as the map moves, including pointing right when the food banks are off-screen to the right.

### Feature: Slice 6 QR Check-in

**Prompt:**

> Work on slice 6

**Result:** Added a mock station QR scanner flow for signed-up shifts. Users simulate a scan, verify the matched station, confirm check-in, mark the shift complete, and earn 100 local points.

**Modifications:** Connected the persistent Scan navigation item and the home next-shift Check in button. Added an empty state for users without eligible shifts, duplicate check-in protection, a local points counter, completion status on the Shifts page, and widget-test coverage. Real camera scanning and production station IDs remain deferred.

### Bug Fix: Home Navigation and Check-in Consistency

**Prompt:**

> Bug fixes: clicking on the home button does not send you to the home screen. the check in button from the home screen does not have simulate qr, is a separate screen than then clicking scan from navigation bar

**Problem:** Primary navigation used replacement routes, which could remove the original Home route. The dashboard displayed a next shift even though the shared store initially had no signed-up shift, causing its check-in route to show an empty state.

**Solution:** The Home destination now rebuilds a canonical Home screen using the session’s onboarding name and clears stale primary routes. The dashboard’s displayed next shift is seeded as an initial mock signup, so both the home Check in button and Scan navigation open the same eligible simulated QR flow.

**Prompt used:** The bug-fix prompt above.

### Feature: Slice 7 Rewards Badges

**Prompt:**

> begin work on slice 7, i want to implement badges harvesting hero 500 points, family feeder 2000 points, and material mover for 10000 points

**Result:** Added a Rewards screen driven by the shared check-in points total, with Harvesting Hero at 500 points, Family Feeder at 2,000 points, and Material Mover at 10,000 points.

**Modifications:** Replaced the Community navigation placeholder with Rewards. Added total points, next-badge progress, earned count, individual badge progress bars, locked and earned visual states, and live updates when points change.

### Feature: Slice 8 Kid Mode

**Prompt:**

> implement slice 8. for kid mode make 25 kid friendly badges with different animals, plants, fruits, and veggies as the icons / name : example donkey badge, carrot badge, bunny badge, kids get to choose the badges to unlock after every check in. make a simple profile page accessible from clicking icon in top right on home: this shows your badge, and has a 3 way radio button toggle between volunteer, coordinator, and kid mode. which will change the rest of the app. implement all of kid mode simplified ui and check in process

**Result:** Added a complete Kid Mode presentation with a simplified home, large check-in controls, a three-destination navigation bar, a 25-item animal/plant/fruit/vegetable badge garden, and badge choice after successful check-in.

**Modifications:** Added a shared Volunteer/Coordinator/Kid role to session state and a profile screen opened from the home avatar. The profile displays the featured Kid badge and switches app modes. Kid check-in uses simpler language and larger controls, then requires the child to choose one locked badge. Coordinator selection changes the home presentation while its full dashboard remains reserved for Slice 9.

### Feature: Slice 9 Coordinator Group Management

**Prompt:**

> Build slice nine from plan.md

**Result:** Added a coordinator dashboard with a mock volunteer group, phone numbers on member profiles, and a local vote-to-remove workflow.

**Modifications:** Coordinator mode now exposes a Team destination and a dashboard shortcut on Home. Coordinators can open member profiles, review contact and participation details, submit one confirmed vote per member, see vote progress, and remove a member when the two-vote threshold is reached. All state remains local and mock-first.

### Change: Group-wide Removal Voting

**Prompt:**

> Anyone can start and vote in a group kick if they votes 2/3 of the total or more

**Result:** Opened group-removal voting to every member and replaced the fixed vote count with a dynamic two-thirds threshold.

**Modifications:** Added group management access to every profile. Any member may initiate or join a vote, each local user can vote once per target, and the target is removed when the yes votes reach at least two-thirds of the current group size, rounded up.

### Change: Shift-based Group Workflow and Mock Accounts

**Prompt:**

> we need to fix the workflow of groups. for each 'profile' add a fake user so that we can test. coordinator will be sir johnny john jimmy, kid will be lil jimbo, and volunteer will be jimmerson jimmies. coordinator will have one group with all 3 of them inside. groups are connected to shifts, a group is simply everyone signed up for a shift. make it so each account has one shift, which is this group of them 3. coordinators have all their groups in a 'groups' tab which you have already set up. kids and volunteers can their group by clicking on their shifts from the shift tab -> my shifts

**Result:** Reworked groups to represent the people signed up for a specific shift and added a distinct mock account for each app role.

**Modifications:** Coordinator Sir Johnny John Jimmy, kid Lil Jimbo, and volunteer Jimmerson Jimmies now share the same seeded Sorting & Packing shift and group. Coordinator mode lists the group in Groups. Volunteer and Kid Mode open it by selecting the shift under My Shifts. The group contains all three profiles, phone numbers, and the existing two-thirds removal voting flow.

### Change: Separate Test Accounts and Group Permissions

**Prompt:**

> ensure all 3 accounts are separate testing accounts with different voting capabilities. make it so the app opens up at home not the signin page since we are using these 3 testing accounts currently. once someone is removed they can no longer see that under 'my shifts'. ensure coordinators are only ones able to make new shifts on the food bank pages.

**Result:** Converted the three role profiles into separate in-memory test accounts and made account membership and permissions affect the app workflow.

**Modifications:** The app now opens directly on the active test account’s Home screen. Shifts, check-ins, points, and removal votes are tracked per account. Each account casts its own vote and cannot vote twice or vote for itself. Removed members lose access to the shared shift under My Shifts. Only the coordinator account sees the Add shift action on food-bank pages.

### Feature: Slice 10 Family Center

**Prompt:**

> Begin work on slice 10. for this slice we are going to further work on family/kids accounts. remove the 3 test accounts and reinstate the signup. kids can only be added by their parents so the two options for signup are coordinator or volunteer. if you signup with a 'family' account you get a new page -> family center. here you can signup your kids for their kids accounts and swap between parent/kid account. parents can also create challenges for their kids that will be visible for the kids in the 'family center'. for now add 3 basic challenges for example (signup for 3 shifts!)

**Result:** Restored signup and added a parent-managed Family Center for creating kid accounts, switching between family profiles, and sharing challenges.

**Modifications:** Removed the three named testing identities. Signup now offers only Volunteer and Coordinator roles, with the family option opening Family Center after setup. Parents can create kid accounts and custom challenges; kids can only enter Kid Mode through a parent-created account and can switch back to the parent. Three starter challenges are included and visible in both parent and kid Family Center views.

### Feature: Slice 11 Per-shift QR Attendance

**Prompt:**

> build slice 11

**Result:** Added a mock per-shift QR attendance workflow with coordinator generation, participant selection and provisional check-in, and coordinator confirmation.

**Modifications:** Shift listings now record their leader. Only the coordinator who leads a shift can generate its deterministic in-app QR code. Signed-up users choose an eligible shift in Scan, see that shift’s code, and submit a check-in awaiting confirmation. The coordinator’s shift group shows pending attendees and confirms them individually; only confirmation completes the shift and awards 100 points. Physical camera scanning remains deferred.

### Documentation: Firebase Phase Plan (2026-09-15)

**Prompt:** Update the plan after the completed mock slices with separate Firebase setup, Authentication, Firestore, and app-area migration slices; do not implement Firebase yet.

**Result:** Marked mock slices 0-11 complete and added planned slices 12-21 with explicit completion criteria for FlutterFire/core initialization, Email/Password auth, a restricted Firestore smoke test, and separate profile, bank, shift, group, family, attendance, and rewards migrations.

**Modifications:** Updated the YAML todos and queued next implementation prompt. Kept physical QR scanning, push, AI, and other deferred scope explicitly later. This documentation update installs no packages, configures no Firebase resources, and changes no app code.

### Slices 12-13: Firebase Core and Authentication (2026-09-15)

**Prompt:** Build slices 12 and 13.

**Result:** Added `firebase_core` and `firebase_auth`, activated FlutterFire CLI, and implemented startup loading/error/retry, an injectable auth service, adult Email/Password registration/login, restored-auth routing, and profile logout. Auth changes clear the navigation stack and all local mock account data. Firestore and profile persistence remain deferred.

**Validation:** All 23 widget/unit tests pass, including five new auth tests for initialization retry, validation and credential errors, registration, restored sessions, nested-route logout, account isolation, and logout failure. The web release build passed. Static analysis passes after fixing two formatting-related lint findings. Live Firebase behavior remains unverified.

**Remaining setup:** Firebase CLI requires `firebase login`; the intended project and platforms must be selected before FlutterFire configuration and enabling Email/Password. The options file currently reports missing configuration rather than supplying fake credentials. Live signup/login/restart verification remains pending. Flutter also reported that Windows Developer Mode is required for native plugin symlinks. Both slices remain in progress in `plan.md`.

### Slices 12-13: Android and Web Firebase Configuration (2026-09-25)

**Prompt:** Finish slices 12 and 13; configure Android and Web.

**Result:** Connected both platforms to `bushel-volunteer-20260925` with FlutterFire. Replaced the options placeholder, generated the Android service file and `firebase.json`, added the Google Services Gradle plugin, and selected Bushel in `.firebaserc`. Added an opt-in live authentication smoke test that cleans up its temporary accounts.

**Validation:** Dependency resolution, static analysis, all 23 local tests, and the Web release build pass. The live Auth check returns `CONFIGURATION_NOT_FOUND`; first-time console Authentication setup and Email/Password enablement are still needed. Console/UI automation has no connected browser. Android build/launch verification is blocked by the missing Android SDK and device/emulator. Updated README and plan with these precise remaining steps; no Firestore work was started.

### Documentation: Simpler Plan and Local Work While Firebase Is Blocked

**Prompt:** Simplify the plan and add one or two slices before further Firestore work while login is unavailable.

**Result:** Condensed `plan.md` into status and completion tables. Added Slice 14 (explicit local demo mode without Firebase login) and Slice 15 (a working mock shift calendar). Moved Firestore setup and migrations from 14-21 to 16-23, and updated YAML todos. Kept 12-13 incomplete with the school-account access restriction and Android verification gap recorded. This update changes documentation only.

### Documentation: Plan Proofreading

**Prompt:** Proofread the plan and make sure all steps are included.

**Result:** Checked slices 0-23 and their order. Clarified remaining Firebase setup/verification, demo launch documentation, database region selection, calendar migration, child shift participation, and kid badge persistence. Corrected README references to Firestore Slice 16 and profile Slice 17. Documentation only; no features implemented.

### Features: Slices 14-15 Local Demo and Shift Calendar

**Prompt:** Build slices 14 and 15.

**Result:** Added `BUSHEL_DEMO=true` startup without Firebase initialization, a persistent demo label, and a full mock-data/navigation reset. Replaced the placeholder date strip with month navigation, selectable days, shift markers, date-filtered Available/My Shifts, and empty-day guidance.

**Modifications:** Shift models now store real dates; mock shifts span three days starting at launch. Custom shifts accept a date picker or validated ISO date and remain visible when bank details reopen. Existing tests now isolate store state and scroll the calendar reliably. Updated README launch commands and marked 14-15 complete; Firebase 12-13 remains blocked and Firestore is untouched.

**Validation:** All 27 tests pass and the Web demo release build succeeds. Tests cover Firebase-free demo onboarding/reset, calendar signup and filtering, year/leap-day boundaries, invalid dates, and custom-shift visibility. Static analysis is clean. Android execution remains unverified because this machine lacks its SDK/device.

### Feature: Slice 16 Firestore in Texas (2026-09-26)

**Prompt:** Build step 16 with the database in Texas.

**Result:** Enabled the Firestore API and created the Standard Native `(default)` database in Dallas (`us-south1`) for `bushel-volunteer-20260925`. Added `cloud_firestore`, versioned rules/index configuration, and deployed owner-only rules for temporary test documents. All other app collections stay denied; no stores were migrated.

**Modifications:** Added a separate authenticated Flutter connection-check entry point and a Python emulator/live test using end-user tokens, not admin access. The test creates and cleans up temporary users/documents. Added loopback Auth/Firestore emulator configuration and used a checksum-verified portable Java 21 runtime without changing system Java.

**Validation:** 20 ownership/schema checks passed in the Emulator Suite and all 20 passed live, including write/read/delete and denial of signed-out/cross-user access. All 29 Flutter tests, static analysis, and the diagnostic Web build pass. Live Email/Password signup now works; earlier Authentication setup errors no longer block the backend test. Interactive Flutter auth verification and Android execution remain pending; Windows native plugin setup reports a Developer Mode/symlink requirement.

### Feature: Slice 17 adult profiles (2026-09-26)

**Prompt:** Set up Slice 17.

**Result:** Adult onboarding saves name, experience preference, and family setting to `profiles/{auth UID}` in the existing Dallas database. Sign-in restores the profile; missing profiles onboard, and read/write failures allow retry. Profile mode changes save before being applied. Account changes clear navigation and local data; stale responses cannot restore the old session. Demo and all other app areas remain local.

**Security and validation:** Deployed owner-only profile rules with an allowlisted schema. Coordinator preference grants no backend permissions. Static analysis is clean, the normal Web build succeeds, and all 35 Flutter tests and 45 emulator/45 live Firestore checks pass; temporary test users/documents were removed. Interactive Android/Web verification remains pending.

### Feature: Slices 18–19 food banks, shifts, and signup (2026-09-26)

**Prompt:** Build slices 18 and 19; continue.

**Result:** Normal adult mode streams banks into discovery, map, details, and recommendations, with loading/empty/retry states. Shifts use stable document IDs and date-only calendar mapping. Approved coordinators create shifts; adult signup/cancellation and My Shifts persist across sessions. Demo and kid shift data remain local. Live group/attendance actions wait for their slices; removed a stale group path that assumed a nonempty mock shift list.

**Security and setup:** Deployed bank-specific coordinator access rules separate from profile preferences. Atomic registration/count rules enforce capacity, prevent duplicate signup and count tampering, and isolate private registrations. Added administrator CLI helpers to import new bank records and grant/revoke access. No permanent access grants or sample bank data were added.

**Validation:** All 42 Flutter tests pass, analysis is clean, and the Web build succeeds. All 43 catalog/shift checks and 45 existing profile/connection checks pass in both emulator and live runs, including a simultaneous last-slot signup race. Admin import/grant/revoke payloads are exercised by the test fixtures. Temporary fixtures were cleaned up. Interactive Android/Web verification remains pending.

## Challenges & Solutions

### Challenge 1: Flutter SDK Cache Lock

**Problem:** The normal Flutter launcher stalled because an existing SDK process held Flutter’s cache lock.

**Solution:** Invoked Flutter’s cached tool snapshot directly to generate and verify the project without changing the SDK or repository Git state.

**Prompt used:** No additional user prompt; this occurred while implementing Slice 0.

### Challenge 2: Flutter Tool State Permissions

**Problem:** Flutter needed to update its per-user tool state outside the workspace sandbox.

**Solution:** Requested scoped permission for Flutter’s tool-state access, then generated the scaffold and ran analysis/tests normally.

**Prompt used:** No additional user prompt; this occurred while implementing Slice 0.

### Challenge 3: Onboarding CTA Below Test Viewport

**Problem:** The onboarding hero was taller than Flutter’s default 800×600 widget-test viewport, so automated taps initially missed controls below the fold.

**Solution:** Kept the production UI scrollable and updated tests to scroll controls into view before tapping.

**Prompt used:** The onboarding screen prompt listed above.

### Challenge 4: Hidden ListTile Material Effects

**Problem:** A decorated container around the family option obscured the `SwitchListTile` Material ink effects and triggered a framework assertion during tests.

**Solution:** Replaced the decorated container with a clipped `Material` surface using a rounded shape and border.

**Prompt used:** The onboarding screen prompt listed above.

### Challenge 5: Home Card Covered by Bottom Navigation in Tests

**Problem:** The fixed bottom navigation overlapped the lower portion of a food-bank card in the short widget-test viewport, causing navigation taps to miss.

**Solution:** Updated the interaction test to scroll the dashboard before tapping the bank card and to scroll the detail page until recommendations were built.

**Prompt used:** The Slice 2 food bank details prompt listed above.

## What I Learned

- Keep mock content in shared models and data files when multiple screens need the same information.
- Responsive production layouts should remain scrollable even when a reference design appears to fit a single device size.
- Widget tests need to account for fixed navigation and lazily built list content.
- Material controls should have their own appropriate Material surface so tap feedback remains visible.
- Each slice should stop at its intended boundary; bank detail can expose shifts without implementing signup state early.

## Future Improvements

- [ ] Persist custom shifts between app launches.
- [ ] Implement volunteer signup and cancellation for available shifts.
- [ ] Add a My Shifts screen using the selected mock shifts.
- [ ] Replace the mock map illustration with a real map provider and live coordinates.
- [ ] Persist onboarding choices locally between app launches.
- [ ] Add QR check-in simulation and volunteer points.
- [ ] Add rewards, badges, family challenges, and a leaderboard.
- [ ] Add Kid Mode and coordinator dashboard experiences.
- [ ] Replace mock data with Firebase-backed data in a later phase.
- [ ] Add real food bank photography or branded image assets.
- [ ] Continue recording each new prompt, result, modification, and bug fix in this file.

## September 29: family removal and coordinator clarity

Implemented locally: removal voting atomically cancels the parent and all child places, restores capacity, and writes an immutable family/shift revocation marker. Pending and confirmed attendance remain as audit records but no longer count toward points, badges, or family challenges. Badges earned on other shifts remain available. Voluntary leaving retains previously confirmed rewards. Removal still requires the existing two-thirds adult vote.

The assigned, approved coordinator now confirms their own parent check-in automatically; other adults and children still need confirmation. Family Center starts with booking instructions and places child booking controls above challenges. Groups shows one card per shift with explicit Members & removal votes and QR & attendance buttons.

Validation: all 14 offline smoke checks passed, Flutter analysis reported no issues, and the non-deploying Firebase Rules API returned no compilation errors. No emulator or signed-in live QA was run. Deployment is pending fresh approval: deploy firestore.rules (including the earlier optional coordinator contact rules) and firestore.indexes.json; wait for both revokedFamilies collection-group indexes to become READY before releasing this client. Earlier approvals do not cover this change.

## December 29: Houston Food Bank locations and shifts

December 29 Houston Food Bank: banks accept optional `group` and `volunteerUrl` fields, and shifts accept optional `registerUrl`. The map key lists grouped locations under one expandable heading. `tools/firebase/houston_food_bank.json` holds Portwall, Knobcrest and Trinity River (coordinates from the US Census geocoder). `tools/firebase/import_houston_food_bank.py` previews, and with `--apply` refreshes, the next 30 days of open shifts from the public, documented Rosterfy API; the project owner reports Houston Food Bank permission to demo with this data. Partner distribution sites are skipped. Imported shifts show **Register**, which opens the program on the official site; Bushel refuses to book them and they have no group. The API gives maximum size, not places left. Imported to Firebase December 28 (Central) with owner approval: 3 banks and 137 shifts, read back and matched. This is a snapshot; rerun `--apply` to refresh. On Windows, first run `python -m pip install tzdata`. In-app account connection is not built: Rosterfy only documents a password grant, with client credentials issued by Rosterfy, and its acceptable use policy forbids sharing logins. It needs a Rosterfy-issued client and an approved sign-in method, plus server-side code. No rules or index changes. Signed-in QA is pending.

Validation: Flutter analysis, the offline smoke suite, and a read-only importer preview. A program link was opened in a browser. The import was then applied and read back; signed-in app QA was not performed.

## December 29: food bank grid and shift dots

Home shows food banks in a centered grid (two across on phones, three when wider) instead of a sideways-scrolling row. Live banks were all the same green; each now gets its own color by its position in document ID order, used on Home cards, map pins, bank details and the calendar. Adding a bank can shift later banks' colors, and colors repeat after eight banks. Each calendar day shows one dot per bank, sized by its number of open shifts (one to four or more), with a color key below. Full shifts are not counted. It counts shifts rather than places because Houston Food Bank's API does not report places left. The selected day is outlined so the dot colors stay visible. No data, rules or index changes.

Validation: Flutter analysis, the offline smoke suite (one small calendar check added), and rendered screenshots with sample shifts at phone and desktop widths and at enlarged text. Signed-in QA was not performed.

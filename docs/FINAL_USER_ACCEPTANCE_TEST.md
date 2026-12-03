# Final user acceptance test — REA Account Manager for Mac

This is the complete acceptance guide for the physical MacBook Air M1 (8 GB) build.
It asks no development work: download, install, use the app, and record what you see.
Expected time: about 30–45 minutes. Do the sections in order and stop at the first
unexpected result so it can be fixed before the next step.

## Before you start

You need:

- A MacBook Air with an Apple M1 chip and 8 GB of memory.
- macOS 13 (Ventura) or newer.
- An internet connection.
- A Roblox account you are authorized to use, with its password or passkey available
  for the official Roblox sign-in page.

Known limitations before you begin:

- **Multi Roblox is unavailable.** REA does not open several signed-in Roblox Player
  windows at once. Official browser account switching is separate and does not fulfill simultaneous play. A documented supported production launch mechanism has not been established.
- The build is **ad hoc signed and not notarized**. macOS Gatekeeper will ask for
  confirmation on first launch (section 3 shows the safe way).
- Hosted automation verified profile selection, editing, removal, description, account/group ordering, backup recovery, and Settings reset. Physical Mac acceptance below remains separate.
- The app stores profiles in your **macOS login Keychain**. It never collects passwords,
  Roblox cookies, or session tokens.

## 1. Download the build

1. Open https://github.com/gilronald14/Account-Manger-for-MAC/actions/workflows/mac.yml
2. Click the most recent workflow run with a green check mark.
3. Scroll to the Artifacts section and download **REA-Account-Manager-arm64**.
4. Unzip it. You get a folder containing the app, a DMG, a ZIP and SHA256SUMS.txt.

## 2. Verify the package

1. Open Terminal (Applications → Utilities → Terminal).
2. Type `cd ` (including the space), drag the extracted artifact folder into Terminal,
   and press Return. Then run `shasum -a 256 -c SHA256SUMS.txt`.
   Expected: both package lines end with **OK**. Stop if either does not.
3. Confirm the run page shows the same commit as the artifact you downloaded.

## 3. Install

1. Open the DMG and drag **REA Account Manager** into Applications, or copy the .app
   from the unzipped folder into Applications.
2. Try opening the app. If macOS blocks the unnotarized build, review the exact
   download and checksum first. If you choose to allow this build, use the app-specific
   **Open Anyway** option in **System Settings → Privacy & Security**, following
   [Apple's instructions](https://support.apple.com/en-us/102445). Do not disable
   Gatekeeper or remove quarantine using Terminal. If the app is reported as harmful
   or damaged, stop and record the message.
3. The app should open a window titled REA Account Manager with an Accounts panel on
   the left and an Experiences panel on the right.

## 4. First launch and idle state

1. Leave REA open for two minutes with no interaction.
2. Open Activity Monitor, search for REA, and note Memory and CPU.
   Target: memory preferably below 100 MB idle, CPU around 0 percent.

## 5. Add account profiles

1. Choose **Add Profile → Create Local Profile**.
2. Enter a Roblox username, an optional alias, and Save.
3. Repeat for a second profile.
4. Choose **Add Profile → Import Usernames**, paste several usernames (one per line),
   and Import. Expected: one row per username, no duplicates.
5. Try adding a duplicate username. Expected: a clear error, no duplicate row.

## 6. Groups and ordering

1. Create a profile and set **Group** to a new name, or use **Order → Add Group**.
2. Verify the group section header appears and the profile is listed under it.
3. Use **Order → Manual Profile Order** and **Move Selected Profile Up/Down**.
4. Restart REA (section 8 covers this) and confirm the order persisted.

## 7. Aliases, descriptions and editing

1. Select a profile and choose **Edit**.
2. Change the alias and the description and Save.
3. Confirm the list shows the alias and the description line.
4. Toggle **Hide Usernames** and confirm usernames are masked; toggle back.

## 8. Persistence across restart

1. Quit REA (Command-Q) and reopen it.
2. Confirm every profile, group, alias, description and favorite is still present.

## 9. Official authentication

1. Select a profile and use **Open Roblox → Sign In**.
2. Sign in on the real Roblox page in your browser (password, passkey, or two-step
   verification as usual). REA never sees your credentials.
3. Use **Open Roblox → Open Account Switcher** and switch to another account through
   Roblox's own interface.
4. Confirm the Roblox page shows the expected account after switching.

## 10. Game launching

1. Select a profile, enter a Place ID in the Add Experience sheet or paste a public
   experience URL, and Save.
2. Choose **Open on Roblox** for that experience.
3. On the Roblox page, confirm the account is correct and select Play.
4. The official Roblox client should start. REA reports the browser handoff only;
   joining is Roblox's job.

## 11. Private server links

1. Choose **Open Private Server Link** and paste a private server invitation you are
   authorized to use.
2. Confirm it opens on Roblox and Roblox checks your access.
3. Paste an invalid link (for example a random URL). Expected: a clear error and no
   browser handoff.

## 12. Utilities

1. Use **Experience Actions → Browse Public Servers** on a busy experience.
2. Confirm player counts, pagination and refresh work, and Copy Job ID works.
3. Add and remove favorites from the Experiences list.

## 13. Settings

1. Open **REA Account Manager → Settings** (Command-comma).
2. Check the General, Appearance, About and Diagnostics tabs.
3. Change a few preferences, close and reopen Settings, and confirm they persisted.
4. Try **Reset Preferences** and confirm the sensible defaults return.

## 14. Appearance

1. Switch macOS between light and dark mode and confirm REA follows (Appearance →
   System) or honors the forced Light/Dark choices.
2. Change the accent color and profile text size and confirm the list updates.

## 15. Account Control and process monitoring

1. Start the official Roblox client and join any experience.
2. In REA choose **Account Control**.
3. Confirm the Player observation line reports the running Roblox process, that recent
   observations appear, and that Bring Forward activates the Roblox window.
4. Quit Roblox and confirm Account Control reports the process is gone.
5. Confirm REA stays lightweight while Roblox runs.

## 16. Backups and recovery

1. Use **Backup → Export Organizer Backup** and save the JSON file.
2. Add a temporary profile, then use **Backup → Import Organizer Backup** with the file
   you saved.
3. Confirm the temporary profile was replaced by the exported state and nothing was
   lost or duplicated.
4. Try importing a random non-JSON file. Expected: a clear error and unchanged data.

## 17. Memory while working

1. With about 20 profiles and a Roblox client running, note REA's memory in Activity
   Monitor. Target: preferably below 200 MB.

## 18. Restart, sleep and network

1. Restart the Mac, reopen REA, and confirm data intact.
2. Put the Mac to sleep for a minute, wake it, and confirm REA recovers without
   errors and network features resume.
3. Disconnect Wi-Fi, confirm local profile management still works, reconnect, and
   confirm public server browsing recovers.

## 19. Uninstall and reinstall

1. Quit REA, drag it from Applications to Trash, and confirm the login Keychain item
   remains (profiles survive reinstall by design).
2. Reinstall from the DMG and confirm the profiles are still listed.

## 20. Report results

Reply with one line per section: PASS, FAIL (what happened), or SKIPPED (why).
Screenshots of anything unexpected are helpful. The items the hosted runner could not
verify — profile editing and removal through row selection, real Keychain behavior in
your session, game handoff, and performance numbers — are exactly what this run
decides, so those sections matter most.

## What a passing run means

A full pass validates the supported-scope release candidate on the target hardware:
native ARM64 execution, installation, local organization, official browser
authentication and game handoff, backups, settings, and 8 GB-class resource behavior.
Multi Roblox remains an explicitly tracked requirement that stays unavailable until an
officially supported mechanism exists.

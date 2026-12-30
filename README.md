# Space TV for Roku

Native BrightScript and SceneGraph prototype for [Space TV](https://github.com/sighmon/SpaceX-TV). The Android TV banner is reused for launch artwork.

The home grid combines videos, photos and collections from the [shared v5 cache](https://www.sighmon.com/spacex-tv/x-cache.json) with Starship films, flights and talks. No API token is required. SpaceX's upcoming launch tiles and mission timings supply the countdown separately. The app refreshes every five minutes while browsing.

![Space TV home grid with Starship Flight 16 selected and a launch countdown](screenshots/space-tv-roku-1.png)

![Roku photo gallery showing Starship 43 approaching the launch tower](screenshots/space-tv-roku-2.png)

## Build 5 replay remote check

On a Roku Ultra, open a long replay and pause. Select **Last 15 min**, then pause again after playback resumes. Try **-1 hour** twice, then **+1 hour**. After each jump, check that Play/Pause and the arrows still work. Press Back during a jump and confirm the grid stays responsive after two seconds.

## Build 4 cards and galleries

Cards use full-bleed 16:9 artwork with a shaded title, date or media count and an action icon. Pinned posts and live or upcoming webcasts show indicators at the top right. Use the D-pad to check that the white outline follows the selected card on every row, including after scrolling. Roku draws the outline over the square corners without scaling the card.

- Press **OK** to open a photo or collection. **Left** and **Right** cycle through attachments in post order.
- On photos, **OK** toggles the caption and counter. They hide automatically after four seconds.
- On video previews, **OK** or **Play** starts playback. **Back** returns to that preview. Press **Back** again to return to the grid.
- Test a single photo, a five-photo gallery and a multi-video post. Check the first and last items, portrait images, and returning from a video.

The PNG overlays are included in the ZIP. To regenerate them after design changes, run `sh scripts/card-assets.sh` with ImageMagick 7.

## Build 2 playback checks

- Open **Mechazilla catches Starship** and check that picture and sound start. For X clips the app prefers a matching 720p MP4 when available and retries the same clip via HLS on player error. This trades resolution for compatibility with players that struggle with high-level H.264.
- Start **Flight 16**, let playback begin and press Play/Pause. Select **Last 15 min** on the pause screen to skip near the landing. On a 22-hour replay the target is 21:45:00. Pause again and try **-1 hour** and **+1 hour**. Use the standard arrows for fine adjustments.
- These buttons use [Roku's Video pause controls](https://developer.roku.com/dev/docs/video) on supported players for replays at least one hour long. They should be absent on live broadcasts and short clips.
- If a clip still fails or buttons are missing, record the Roku model, OS version, title and what happens on screen.

## Sideload from a Mac

Run `make package` at the repository root. It creates and checks `dist/SpaceX-TV-Roku.zip` using zip and unzip. Keep the archive compressed.

1. [Enroll as a developer](https://developer.roku.com/dev/docs/first-steps) and connect the Roku and Mac to the same local network.
2. Press Home three times, Up twice, then Right, Left, Right, Left, Right. Enable the installer, record its URL, set a password and wait for the reboot.
3. Open that URL on the Mac and sign in as `rokudev` with the device password. Upload and install the ZIP. This replaces any previously sideloaded development app.
4. If available on your developer account, the [Roku Cloud Emulator](https://developer.roku.com/dev/docs/rce) also accepts this ZIP.

See [Roku's installer guide](https://developer.roku.com/dev/docs/developer-setup). For testers outside your network, follow the [beta publishing guide](https://developer.roku.com/dev/docs/channel-publishing-guide) to upload a packaged build and issue a beta code.

## First device test

- Confirm thumbnails appear, the white focus border moves across rows with the D-pad and the countdown ticks when a future launch is available.
- Press OK on an X replay, an MP4 clip and a Starship film. Check picture, audio, pause, seek and Back. Back should restore focus to the same card.
- During a webcast, check LIVE and compare playback latency to the source. An UPCOMING card should display a message until a stream is available.
- Press * to refresh. Check recovery after a network interruption. Back from the grid exits.
- For debugging, connect with `nc ROKU_IP 8085` before launching and record the model, Roku OS, card title and any errors.

## Local checks

With Node.js and npm installed, run these commands from the repository root.

```sh
npm install --no-save --no-package-lock --ignore-scripts brighterscript@0.73.10 brs@0.45.0
PATH="$PWD/node_modules/.bin:$PATH" make check
```

The compiler and interpreter check the project and exercise feed parsing, deduplication, status expiry, fallback selection and launch timing. They do not exercise SceneGraph rendering or playback.

## Prototype limits

Broadcast availability follows the shared cache. An expired live flag loses its badge and the URL may still be stale. There is no direct X resolver. Starship videos try HLS first and retry MP4 on playback error when available. Filters, personal tokens and YouTube handoff are outside this build.

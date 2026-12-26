# ApoloxDragon's fork of Flick

Based on [Flick](https://github.com/moss-apps/Flick) by moss-apps (MIT license, see `LICENSE`). Goal: a player that handles
one-file albums with CUE sheets well and is not tied to one online service.

## Branches

- `main`: copy of official Flick. Only updated from there ("Sync fork" on GitHub), never committed to.
- `apolox-dev`: this fork. Work happens here; merge `main` into it for official updates.

## Building

`flutter build apk --flavor apolox --release --target-platform android-arm64`

The `apolox` flavor is the official `full` build with its own ID (`io.github.apoloxdragon.flick`), so it installs beside official
Flick. It is signed with the key in `android/apolox-key.properties` (same shape as `key.properties`, see `RELEASING.md`), or with
the local debug key when that file is missing. **A build can only update one that was signed with the same key**, so make one
key, keep it safe and never commit it. The app does not look for updates.

GitHub Actions are off in this fork. `canary.yml` has a nightly schedule: remove it before turning Actions on (GitHub turns
Actions off on forks that build a lot for nothing).

## Changes from official Flick

- CUE sheets of renamed rips are used: `FILE "Agony.flac"` next to `Band - Agony.flac` is matched by the sheet's own name, or by
  being the only song file in the folder. Never when several files could be meant.
- CUE sheets and rip logs in the Windows code page (EAC's default) or UTF-16 are read instead of skipped.

## Ideas

- Artist pictures, biographies and tag fixing from more places than Apple Music (Last.fm, MusicBrainz, fanart.tv), as in
  Dopamine; each one off until switched on.
- Use `artist.png` / `artist.jpg` in a band's folder as the artist picture.
- CUE albums over the network sources (Jellyfin, Navidrome, SMB).

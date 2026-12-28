# ApoloxDragon's fork of Flick

The history and decisions of both apps, the open work and the rules for agents: `docs/HANDOFF.md` on the `apolox-dev` branch of
[ApoloxDragon/dopamine](https://github.com/ApoloxDragon/dopamine/tree/apolox-dev). An agent for this app: `.claude/agents/flick-dev.md`.

Based on [Flick](https://github.com/moss-apps/Flick) by moss-apps (MIT license, see `LICENSE`). Goal: a player that handles
one-file albums with CUE sheets well and is not tied to one online service.

## Branches

- `main`: copy of official Flick. Only updated from there ("Sync fork" on GitHub), never committed to.
- `apolox-master`: released versions of this fork, as in Dopamine. Only gets `apolox-dev` merged in for a release, when the owner
  says so. It starts at official Flick (`d4b52de`), because nothing of ours is released yet.
- `apolox-dev`: this fork, the branch agents and sessions start from. Work happens here; merge `main` into it for official updates.

## Building

`flutter build apk --flavor apolox --release --target-platform android-arm64`

Use the Flutter version from `.github/workflows/ci.yml` (3.47.2): a newer one refuses the project's Android plugin. Also needed:
Rust with `aarch64-linux-android`, NDK 28.2.13676358, CMake 3.22.1, platform 37.0. (WavPack and Opus
needed a workaround for Android's system headers; official Flick fixed that on 2026-12-27.) Maven Central can answer 429 in cloud sessions: Google's mirror
`https://maven-central.storage-download.googleapis.com/maven2/`, listed before the Gradle plugin portal, works.

The `apolox` flavor is the official `full` build with its own ID (`io.github.apoloxdragon.flick`), so it installs beside official
Flick. It is signed with the key in `android/apolox-key.properties` (same shape as `key.properties`, see `RELEASING.md`), or with
the local debug key when that file is missing. **A build can only update one that was signed with the same key**, so make one
key, keep it safe and never commit it. The app does not look for updates.

GitHub Actions are off in this fork. `canary.yml` has a nightly schedule: remove it before turning Actions on (GitHub turns
Actions off on forks that build a lot for nothing).

## Official updates taken over

| Date | Official commit | In short |
| --- | --- | --- |
| 2026-12-26 | `5f6f392` | Start of the fork (0.25.0-beta.1) |
| 2026-12-28 | `d4b52de` | Direct USB uses the song's own format by default, lyrics offset the right way round, EQ presets with a byte order mark |

After a merge compare our `apolox` flavor in `android/app/build.gradle.kts` with `canary` (called "Flick Nightly" now): it needs the
same libraries and source folders.

## Changes from official Flick

- CUE sheets of renamed rips are used: `FILE "Agony.flac"` next to `Band - Agony.flac` is matched by the sheet's own name, or by
  being the only song file in the folder. Never when several files could be meant.
- CUE sheets and rip logs in the Windows code page (EAC's default) or UTF-16 are read instead of skipped.

## Ideas

- Artist pictures, biographies and tag fixing from more places than Apple Music (Last.fm, MusicBrainz, fanart.tv), as in
  Dopamine; each one off until switched on.
- Use `artist.png` / `artist.jpg` in a band's folder as the artist picture.
- CUE albums over the network sources (Jellyfin, Navidrome, SMB).

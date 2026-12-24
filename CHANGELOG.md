# Changelog

All notable changes to TekShift are listed here. Versions follow semantic versioning.

## [2.1.2] - 2026-12-24
- Settings → Appearance: clicking a built-in theme preset now clears saved custom colour overrides so the chosen theme takes effect immediately.
- CI: upgraded GitHub Actions workflow steps off deprecated Node.js 20 majors.

## [2.1.1] - 2026-12-17
- About: the note under the old name said the GitHub project keeps its old name, but it was renamed to Napistu69/TekShift. It now says so; links to the old name still lead there.
- README: the Installer and portable zip are on the Releases page now (it said "from the next release on").

## [2.1.0] - 2026-12-15
- Default theme is now called simply "Ember" (old "TekTribe Ember" settings still load as Ember).
- New "Jungle" theme: text #FFFFFF, accent #55FF00, background #00AA00, buttons #00FF7F.
- Every release now ships a Windows Installer (updates in place, keeps shortcuts), a portable zip and SHA256SUMS.txt.
- In-app GitHub link, update check and README point at the current repository, Napistu69/TekShift.

## [2.0.0] - 2026-12-11

TekTribe Audio Converter & Tagger becomes **TekShift**, now converting audio **and** video.

### Added
- **Video mode:** General MP4 1080p / 720p, Web / Share, WebM (VP9), MKV AV1, Discord 20 MB and the old 8 MB limit (works out the bitrate, lowers the size if needed, checks the result), Rewrap to MP4 / MKV (no re-encoding), and Extract audio.
- Graphics card encoding (NVIDIA, Intel, AMD) when it works, with automatic fall-back to the processor.
- Queue with progress, time left and speed per file, Cancel, Retry failed and Clear finished, plus a session History.
- Smart mode: switches to Video mode when you only add videos, and to Audio mode when you only add songs.
- New audio formats: M4A 128, MP3 V2 and 128, Opus 96, OGG Vorbis, FLAC level 5, ALAC and WAV.
- Loudness levelling: Streaming (−14 LUFS), Podcast (−16 LUFS), Broadcast (−23 LUFS).
- Settings: FFmpeg section with self-check, and Conversion & output choices.
- Self-check without a window: `TekShift.exe --diagnose report.json`.

### Changed
- New TekTribe Ember glass look (PySide6 / Qt), with the gold "Tek" and ember "Shift" title, a new Ember icon, and Settings for theme, font, text size, screen scale and colours.
- Works in narrow windows and at 28 pt / 200% on 4K screens: rows wrap and menus shorten instead of cutting words off.
- Tagging is done by ffmpeg itself (through a small tag file), so long lyrics and big covers work.
- Settings live in `%APPDATA%\TekTribe\TekShift\`. Old 1.x settings are read once and never changed.
- The LGPL ffmpeg build is included, so there is nothing extra to install.
- Update check at start-up is off unless you switch it on.

### Removed
- The tkinter interface.
- **mutagen** (GPL). The app now contains no GPL code.

### Fixed
- Loudness levelling failed on sounds shorter than 3 seconds.
- Discord sizing failed on very busy footage that the encoder could not shrink enough; it now lowers the picture size.
- Progress could briefly jump backwards.
- The sidebar Settings gear showed only a dot.
- "Conversion & output" in the Settings menu was cut off at normal size.

## Earlier versions

- **1.1.2**: keep the Convert button visible after the window is fitted to the screen.
- **1.1.1**: screen scale capped at 200%, window frame kept on screen.
- **1.1.0**: Settings, 4K / high-DPI scaling, About, update check.
- **1.0.0**: first release of TekTribe Audio Converter & Tagger.

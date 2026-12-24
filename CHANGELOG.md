# Changelog

## [Unreleased]

## [1.0.0] - 2026-12-24

The first public, stable release, made for OxiGuitar 1.0. The versions before it were for testers and aren't supported.

## [0.3.1] - 2026-12-20

### Changed

- The manual's picture of the MIDI plugin's Sound Sets window is retaken in the dark theme.

## [0.3.0] - 2026-12-01

### Added

- **Two more drum kits, SM Drums the default** (oxiguitar-midi#46): SM Drums (`sm-drums`, public domain, 3.6 GB) and Naked Drums' General MIDI program (`naked-drums`, Wilkinson Audio, SFZ by kinwie, CC BY 4.0, 359 MB), beside the MuldjordKit (`drums`). Install any combination; SM Drums is installed by default, the other two only when named. All three were checked complete (every sample their programs play is pinned) and play the same General MIDI drums; SM Drums is the most evenly mixed. It also takes about 3.6 GB of memory while drums play: with 8 GB or less, take Naked Drums (0.8 GB). Both are credited in `oxiguitar-set.json`, `CREDITS.txt`, the README and the manual's Credits page.
- **Default sets**: `--yes` (`-Yes`), Enter at the question, the `.deb`'s question and the `.rpm` install the sets marked `*` by `--list`; `--sets default` names them and `--sets all` takes every set. With dnf, `OXIGUITAR_SETS` names the sets. The `.deb` asks its question of which sets anew (`sound-sets`, default "default"), so an "all" answered before does not bring all three kits on upgrade.
- **`order` in `oxiguitar-set.json`**: each set's place among the installer's sets of its role, so the MIDI plugin plays SM Drums first when several kits are installed.

### Changed

- **Downloads are sanitised before anything is fetched**: `pin.sh` refuses to pin a path that leaves a set's folder or holds quotes, backslashes, bars or control characters, and both installers refuse a sets file (`OXIGUITAR_SETS_FILE` included) with such a path or with an address that is not `https://` (or `file://`, for tests). Every file is still checked against its pinned SHA-256.

## [0.2.4] - 2026-11-30

### Added

- **Every test with one command** (mateusrdp/oxiguitar#273): `scripts/test-all.py` builds and runs all of this repository's tests, with a progress bar, a summary to paste into an issue and a log to diagnose from. The manual has a Features page naming the tests of every feature (CI checks it) and a Testing page.
- `tests/test-packages.sh deb|rpm` builds the `.deb` or the `.rpm` and checks it without installing it; CI runs it on Linux for every pull request, not only at release.

### Fixed

- The `.rpm` of a version with a dash (such as `0.3.0-rc.1`) failed to build: bash 5.2 turned the `~` that replaces the dash into the home folder's path.

### Changed

- **CI outlasts a slow Ubuntu mirror**: it installs packages with `scripts/apt-install.sh`, the same file as in every OxiGuitar repository. apt is stopped only when its downloads have not grown for 2 minutes, then tried again on the next mirror; while they grow, it may take as long as it needs (24 Nov 2026: fixed 5-minute tries failed jobs on mirrors at 80 to 185 kB/s).
- **The manual explains the ideas behind the plugin** (its overview, with pictures), shows how to use it with screenshots, says in Architecture and strategy what it can't do yet, what is left out on purpose and where help is wanted, and has a Credits page listing every project it uses, with links and thanks. The README has a plain-words introduction and a Credits section.

## [0.2.3] - 2026-11-16

### Added

- **OxiGuitar's Flatpak** (#163): when the Flatpak is installed, `install.sh` also installs the sets into its own folder, `~/.var/app/io.github.mateusrdp.OxiGuitar/data/oxiguitar/soundfonts`, the only one the Flatpak can see (hard links where it can, so they take no more room), or only there when OxiGuitar isn't installed any other way; `--uninstall` removes them from both. `--dir`, `--system` and `OXIGUITAR_HOME` leave it out.

## [0.2.2] - 2026-11-04

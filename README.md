# oxiguitar-bettersounds-soundfonts

Recommended free sound sets for [OxiGuitar](https://github.com/mateusrdp/oxiguitar),
and the installer that fetches them.

OxiGuitar plays a score with sound sets you choose (SoundFont or SFZ files).
This repository picks one good, free instrument for each job, so you do not
have to hunt for them. Each set is **one instrument** with no variations to
choose between: pick the set for a track and it sounds right.

In plain words: a sound set is a library of recordings that turns notes into sound. Every computer has a basic one, with a few short recordings per instrument stretched over every note. These sets are each one instrument recorded in depth, string by string and soft to hard, which is why they sound so much closer to the real thing, and why they are big. The [manual](https://mateusrdp.github.io/oxiguitar-bettersounds-soundfonts/) explains more, and lets you hear the difference.

## The sets

| Set | Sound | Size | Licence | By |
|---|---|---|---|---|
| `black-and-green-guitars` | Clean electric guitars, the green one with hammer-ons (plays by itself for clean guitars; 10 other programs, 519 MB more, with all patches) | 61 MB | CC0 1.0 | Karoryfer Samples (Black and Green Guitars, green hammer-on) |
| `clean-guitar` | Clean electric guitar (listed to pick; not played by itself) | 128 MB | CC0 1.0 | FreePats (Electric Guitar FSBS, clean) |
| `overdriven-guitar` | Overdriven electric guitar | 136 MB | CC0 1.0 | FreePats (Electric Guitar FSBS, dist2) |
| `distorted-guitar` | Distorted electric guitar | 313 MB | CC0 1.0 | FreePats (Electric Guitar FSBS, dist1) |
| `nylon-guitar` | Nylon-string (classical) guitar | 5 MB | CC0 1.0 | FreePats project (Spanish classical guitar) |
| `steel-guitar` | Steel-string acoustic guitar | 13 MB | GPL-3.0-or-later with exception | FreePats (FSS Steel String Guitar) |
| `ukulele` | Ukulele | 3 MB | CC0 1.0 | Mateusz Dąbrowski, for FreePats (Ukulele) |
| `bass` | Electric bass (plucked) | 471 MB | CC0 1.0 | Karoryfer Samples (Black and Blue Basses, plucked) |
| `sm-drums` | Drum kit, the default one (SM Drums' whole kit: two rides, five crashes, a china) | 3.6 GB | Public domain | SM Drums (Deeply Sampled Free Drums) |
| `naked-drums` | Drum kit, on request (Naked Drums' General MIDI program) | 359 MB | CC BY 4.0 | Wilkinson Audio, SFZ by kinwie (Naked Drums, General MIDI) |
| `drums` | Drum kit, on request (the full DrumGizmo kit, stereo mix) | 347 MB | CC BY 4.0 | Lars Muldjord and the DrumGizmo team, SFZ by kinwie (MuldjordKit, stereo) |

Every set is credited, whatever its licence (see [Credits](#credits)). The
sets come from [FreePats](https://freepats.zenvoid.org/), a project of
freely licensed sound banks, the bass and the Black and Green Guitars from Karoryfer Samples, and the drum kits from SM Drums, Wilkinson Audio and DrumGizmo; their files
are fetched from the places listed in `sets.txt`.

### The drum kits

There are three, and you can install any of them, alone or together.
**SM Drums** is installed by default: it is the most evenly mixed and has
the most cymbals. The other two are installed only when you name them:
**Naked Drums** (General MIDI program) and the **MuldjordKit** (`drums`).
All three play the same General MIDI drums (kicks, snares, side stick, hi-hat
closed, open and pedal, six toms, crashes, splash, china, ride and bell); none
has a clap, tambourine, cowbell or Latin percussion, so those play nothing.
With more than one installed, OxiGuitar plays SM Drums, then Naked Drums, then
the MuldjordKit, unless you pick another in its MIDI Sound Sets window.

SM Drums is large: a 3.6 GB download, and about as much memory while a song
with drums plays. On a computer with 8 GB of memory or less, take one of the
other two instead (`--sets naked-drums`, about 0.8 GB of memory).

## Manual

The manual is at <https://mateusrdp.github.io/oxiguitar-bettersounds-soundfonts/>. Its source is in [docs/manual](docs/manual). It covers what the plugin is for, how it works, what it needs and how to install it.

## Install

**With the .deb or .rpm** (apt, dnf), installing the package installs the
default sets, for every user: about 4.8 GB, downloaded from their authors and checked
against the checksums in `sets.txt`. On Debian and Ubuntu the package asks
first, and which sets (the default answers are yes and "default", so an
unattended install downloads the default ones; name the drum kits you want
there, or "all"); with dnf, `OXIGUITAR_SETS=naked-drums,bass,...` or `all` in
the environment of the install names them;
answering no, or `echo 'oxiguitar-bettersounds-soundfonts oxiguitar-bettersounds-soundfonts/download boolean false' | sudo debconf-set-selections`
before installing, downloads nothing. With dnf, `OXIGUITAR_SKIP_SOUNDS=1`
in the environment of the install skips it. Removing the package removes the
sets it installed. A failed download does not fail the installation:
`sudo oxiguitar-install-sounds --system` tries again.

**By hand** (any system, and the only way on Windows and macOS): you need
`bash` and `curl` (Linux, macOS) or PowerShell (Windows). Download
this repository (green Code button, Download ZIP, or the zip of a release),
unpack it and run the installer from the unpacked folder.

Linux and macOS:

```sh
./install.sh --list          # what is on offer
./install.sh                 # asks which sets, then asks before downloading
./install.sh --sets bass,naked-drums
./install.sh --yes           # the default sets, only the recommended patch of each
./install.sh --yes --sets all --patches all   # every set, every patch
```

Windows (PowerShell):

```powershell
.\install.ps1 -List
.\install.ps1
.\install.ps1 -Sets bass,naked-drums
.\install.ps1 -Yes
.\install.ps1 -Yes -Sets all -Patches all
```

If Windows refuses to run the script, run it with
`powershell -ExecutionPolicy Bypass -File .\install.ps1`.

Before anything is downloaded the installer shows, for each set, its size,
licence, author and the hosts the files come from, and waits for a yes.

### One patch or all of them

Some sets hold several instruments (patches): the clean guitar has 2 and the
bass 11 (about 650 MB more). By default you get the recommended one of each,
which is the one OxiGuitar plays. For a set with others the installer asks
`Install them all, or only the recommended one? [a/R]`; `--patches all`
(`-Patches all`) answers yes for every set and `--patches recommended` no,
and `--yes` alone means recommended. With all of them installed the MIDI
plugin lists each by a short name, such as `FreePats: Electric Guitar FSBS
(clean bridge small)`, so you can pick any for a track, and still plays the
recommended one when you pick nothing. Run the installer again to change your
mind.

### Where the sets go

| System | Folder |
|---|---|
| Linux | `~/.local/share/oxiguitar/soundfonts/` (or under `$XDG_DATA_HOME`) |
| macOS | `~/Library/Application Support/OxiGuitar/soundfonts/` |
| Windows | `%APPDATA%\OxiGuitar\soundfonts\` |
| For every user (Linux) | `./install.sh --system`, into `/usr/share/oxiguitar/soundfonts/` (run as root) |
| OxiGuitar's Flatpak (Linux) | `~/.var/app/io.github.mateusrdp.OxiGuitar/data/oxiguitar/soundfonts/`, filled by `install.sh` by itself (below) |

`OXIGUITAR_HOME` moves OxiGuitar's whole data folder; the installer follows
it. `--dir DIR` (`-Dir DIR`) picks any other folder.

OxiGuitar's Flatpak sees only its own folders, not the ones above, so when
it is installed (`flatpak info io.github.mateusrdp.OxiGuitar` finds it, or
its folder under `~/.var/app` exists) `install.sh` installs into the
Flatpak's `soundfonts` folder as well, and says so: the files there are hard
links to the first copy where both folders are on one disk, so they take no
more room. With no other OxiGuitar installed (no `oxiguitar` program and no
folder of its own yet), the Flatpak's folder is the only one. `--uninstall`
removes the sets from both. `--dir`, `--system` and `OXIGUITAR_HOME` leave the
Flatpak's folder out.

Each set gets its own folder holding the instrument, its samples, its
licence and an `oxiguitar-set.json` that tells OxiGuitar what it is (its
name, licence and credit, and the row it is made for). OxiGuitar uses
each set for its row by itself, from the next time it plays: the clean guitar
set for clean guitars, the bass for basses, and so on. To use another set for
a row, pick it in Tools, Plugins, MIDI (SoundFont, SFZ), Settings, which
always wins over the automatic one. (The nylon-string guitar and the ukulele share the Nylon-string guitars row, where the larger, the guitar, plays unless you pick the ukulele there; the steel-string guitar has the Steel-string guitars row. A track's Sound section picks another set for just that track.)

### Update, remove

Run the installer again: files already there and unchanged are skipped.
To remove sets: `./install.sh --uninstall --sets bass` (`-Uninstall -Sets
bass`). Only folders the installer made are removed.

## What it downloads, and how it is kept honest

- Nothing is downloaded until you say yes, and nothing is sent anywhere:
  the installer only reads. There is no telemetry.
- `sets.txt` lists every file with its address, size and SHA-256. The
  addresses are pinned to a commit of the source repository, so they do not
  change under you. A file that does not match its checksum is thrown away
  and the install stops.
- The steel-string guitar is published only as one archive on the FreePats
  site, so that set downloads the archive once, checks it, and takes only the
  listed files out of it.
- The instrument file is renamed (to `Clean Guitar.sfz`, say) so it reads
  well in OxiGuitar; nothing inside any file is edited.

## Credits

Every set is credited in its `oxiguitar-set.json`, in a `CREDITS.txt` the
installer writes next to the sets, and in the licence file kept with it.
SM Drums is in the public domain (as stated on its page at
[SFZ Instruments](https://sfzinstruments.github.io/drums/sm_drums/); its files
carry no licence of their own); it is credited all the same. The other two
kits' licence (CC BY 4.0) asks for a credit wherever the sounds are used in a
published recording: **Drum samples by Wilkinson Audio (Naked Drums)** for
Naked Drums, **Drum samples provided by DrumGizmo.org** for the MuldjordKit.

The manual's [Credits](https://mateusrdp.github.io/oxiguitar-bettersounds-soundfonts/credits.html) page lists every set's authors and licence, and the tools the installer uses. Thank you to Karoryfer Samples, the FreePats contributors, SM Drums, Wilkinson Audio, the DrumGizmo team and kinwie (who made the Naked Drums and MuldjordKit SFZ programs) for recording these instruments and giving them away.

## For maintainers

`sets.in` says which instrument is in each set. `scripts/pin.sh` reads it,
finds the files each instrument plays in the source repository, downloads
them once to compute their checksums and writes `sets.txt`; commit both.
`scripts/check-sets.sh` checks they agree, and `tests/` runs both
installers against made-up sets without the network.

## Testing

Every test, with one command (the manual's Testing page says more, and how to report a failure):

```sh
python3 scripts/test-all.py
```

## Licence

The installer and scripts: GPL-3.0-or-later. See LICENSE. The sound sets
are not part of this repository; each keeps its own licence, listed above.
Contributions are welcome under the same terms; see
[CONTRIBUTING.md](CONTRIBUTING.md).

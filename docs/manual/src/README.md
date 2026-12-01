# Better sounds

OxiGuitar plays a score with sound sets you choose. This project picks one good, free instrument for each job and gives you an installer that fetches them, so you don't have to hunt. [Hear it](hear-it.md) plays the same songs with the basic system set and with these, side by side.

Each set is one instrument with no variations to choose between. Pick the set for a track and it sounds right.

The sets are not part of this repository. Each keeps its own licence and comes from its author. The installer and its scripts are GPL-3.0-or-later.

| Set | Sound | Size | Licence |
| --- | --- | --- | --- |
| `black-and-green-guitars` | Clean electric guitars | 61 MB | CC0 1.0 |
| `clean-guitar` | Clean electric guitar | 128 MB | CC0 1.0 |
| `overdriven-guitar` | Overdriven electric guitar | 136 MB | CC0 1.0 |
| `distorted-guitar` | Distorted electric guitar | 313 MB | CC0 1.0 |
| `nylon-guitar` | Nylon-string guitar | 5 MB | CC0 1.0 |
| `steel-guitar` | Steel-string acoustic guitar | 13 MB | GPL-3.0-or-later with exception |
| `ukulele` | Ukulele | 3 MB | CC0 1.0 |
| `bass` | Electric bass, plucked | 471 MB | CC0 1.0 |
| `sm-drums` | Drum kit (SM Drums), installed by default | 3.6 GB | Public domain |
| `naked-drums` | Drum kit (Naked Drums), on request | 359 MB | CC BY 4.0 |
| `drums` | Drum kit (the MuldjordKit), on request | 347 MB | CC BY 4.0 |

The guitars and the ukulele come from the FreePats project, the bass and the Black and Green Guitars from Karoryfer Samples, and the drum kits from SM Drums, Wilkinson Audio and DrumGizmo. Every set is credited in its own `oxiguitar-set.json`, in a `CREDITS.txt` the installer writes, and in the licence file kept with it.

**The drum kits.** Install any of the three, alone or together. SM Drums comes by default: it is the most evenly mixed and has the most cymbals. All three play the same General MIDI drums; none has a clap, tambourine, cowbell or Latin percussion, so those stay silent. With more than one installed, OxiGuitar plays SM Drums, then Naked Drums, then the MuldjordKit, unless you pick another in the MIDI plugin's Sound Sets window. SM Drums is big, though: 3.6 GB to download and about as much memory while drums play. With 8 GB of memory or less, take Naked Drums instead (`--sets naked-drums`, about 0.8 GB of memory).

## Why recorded sets sound so much better

OxiGuitar's MIDI plugin turns each note into sound by playing a recording from a *sound set* ([its manual](https://mateusrdp.github.io/oxiguitar-midi/) explains how). Every computer comes with a basic General MIDI set: one small file holding 128 instruments, so each one gets only a few short recordings, stretched up and down to cover every note. It works, and it sounds like a 1990s keyboard.

The sets here are the opposite: each is **one instrument recorded in depth**. A real guitar was played string by string and fret by fret, softly and hard, sometimes several times for each note, so the plugin can pick the recording closest to what the score asks for and vary it the way a player does. The drum kit is a full kit recorded in a studio with many microphones and mixed down. The difference is easiest to hear on bends, palm mutes and drums.

The cost is size: about 4.8 GB for the default sets (most of it the SM Drums kit), against a few megabytes for a system set. That is why they are a separate, optional download, and why you can take only the ones you need.

## About the licences

Every set here is free to use, but "free" comes in different shapes:

- **CC0 1.0** is no conditions at all: the author gave the recordings to the public domain.
- **Public domain** (SM Drums): the same, stated on its page at [SFZ Instruments](https://sfzinstruments.github.io/drums/sm_drums/); its files come with no licence file.
- **CC BY 4.0** (Naked Drums and the MuldjordKit) lets you do anything, as long as you credit the author. Wherever you publish something made with them, add **Drum samples by Wilkinson Audio (Naked Drums)** or **Drum samples provided by DrumGizmo.org**.
- **GPL-3.0-or-later with an exception** (the steel-string guitar): the samples are free software, and the exception says that using them in a piece of music doesn't by itself put that music under the GPL.

Each set's licence file is installed beside it (SM Drums has none to install).

![The MIDI plugin's Sound Sets dialog, where each kind of track picks its set](images/midi-sound-sets.png)

After installing, the MIDI plugin finds the sets by itself: each kind of track uses the matching set from the next time it plays. **Plugins → MIDI Sound Sets…** shows and changes the choice.

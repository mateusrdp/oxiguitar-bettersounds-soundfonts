# Requirements and assumptions

## Requirements

- About 4.8 GB of disk and a network connection for the download of the default sets, 3.6 GB of it the SM Drums kit. A few sets are much smaller.
- Memory for what plays: SM Drums takes about 3.6 GB while a song with drums plays. With 8 GB of memory or less, install Naked Drums (about 0.8 GB) or the MuldjordKit (about 1.1 GB) instead.
- `bash` and `curl` on Linux and macOS, or PowerShell on Windows.
- A sound plugin that plays SFZ and SoundFont sets, such as the MIDI plugin, to use them. See [its manual](https://mateusrdp.github.io/oxiguitar-midi/).

## Assumptions

- You are happy for the installer to fetch files from the places `sets.txt` lists, after it has shown you them and you have said yes.
- The sets' authors keep their files where they are. If one moves, the checksum fails and the install stops rather than using something else.

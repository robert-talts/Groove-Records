# Synthwave pack (Neon Nights FM)

Drop the synthwave pack's songs in this folder (`.ogg`, `.mp3` or `.wav`). Every song here plays on
one radio channel, **Neon Nights FM**, shuffled. Nothing else needs changing: the channel appears in
the Walkman's station list as soon as there is at least one song here.

**File names** become the song names on the radio, so name them `Artist - Title.ogg`.
Add the tempo to the name, for example `Artist - Title [118 BPM].ogg`, so the club's lights and
dancers pulse in time with it (songs without a tempo still play, at an assumed 100 BPM).
The DJ booth mixes the game's own generated songs, so DJ sets are always safe to stream.

**Streamer mode** (Settings) switches this channel off, so streams and videos only ever carry the
game's own generated music. Check the pack's licence for what it allows.

`.ogg` is the best format for Godot: small files and gapless. Keep the files out of git if the pack's
licence doesn't allow sharing the raw files.

## In GitHub release builds

The raw songs are never committed: this repository is public. Instead `pack.tar.gpg` holds them
encrypted (AES-256). The **Build game release** workflow decrypts it with the `SYNTHPACK_KEY`
repository secret and builds the songs into the game, where the licence allows them. The encrypted
file itself is left out of the game (`exclude_filter` in `export_presets.cfg`).

To change the songs: put the new `.ogg` files here, then rebuild the archive with the same key:
`tar cf - *.ogg | gpg --batch --symmetric --cipher-algo AES256 --passphrase-file key.txt -o pack.tar.gpg`

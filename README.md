# anitube

`anitube` is a small terminal client for [aniwaves.tv](https://aniwaves.tv).
It searches for anime, lists episodes in `fzf`, resolves a stream and plays it
with `mpv`, with a menu for moving between episodes.

```
anitube naruto
```

## Features

- Fuzzy search for anime and episodes with `fzf`.
- Subbed playback by default; `--dub` requests dubbed audio when available.
- Softsub tracks are preferred; the hardsubbed stream is used when the source
  has no separate subtitle track.
- Playback menu: `next`, `prev`, `select`, `change_quality`, `change_server`
  and `quit`.
- Watch history and continue support under the XDG state directory.
- WSL-aware: uses `mpv.exe` automatically when running under WSL, so playback
  happens natively on Windows instead of through WSLg.
- Optional `yt-dlp` fallback for embed hosts that expose a direct stream.

## Dependencies

- [`fzf`](https://github.com/junegunn/fzf)
- [`curl`](https://curl.se/)
- [`jq`](https://jqlang.github.io/jq/)
- `python3`
- [`mpv`](https://mpv.io/) (or `mpv.exe` on WSL)

`yt-dlp` is optional and is only used as a last-resort extractor.

## Install

```sh
git clone <this-repo>
cd anitube
make check
sudo make install
```

`make install` puts the script in `/usr/local/bin/anitube` and the manual page
in `/usr/local/share/man/man1/anitube.1`, so `man anitube` works afterwards.

To install somewhere else:

```sh
make install PREFIX="$HOME/.local"
```

Other targets:

```sh
make check       # verify dependencies and script syntax
make uninstall   # remove the installed files
make clean       # remove local build artifacts
```

## Usage

```sh
anitube naruto            # search and play
anitube "one piece"       # multi-word title
anitube                   # prompt for a search term
anitube --dub naruto      # request dubbed audio
anitube -c                # pick from every watched episode
anitube -h                # pick from the series you have watched
anitube --help            # usage
```

Select an anime, then an episode. After playback ends, the action menu appears:

| Action           | Meaning                                             |
| ---------------- | --------------------------------------------------- |
| `next`           | Play the next episode                               |
| `prev`           | Play the previous episode                           |
| `select`         | Choose any episode from the list                    |
| `change_quality` | Pick an HLS quality variant (or `auto`)             |
| `change_server`  | Choose another server and replay the same episode   |
| `quit`           | Leave the playback menu                             |

## History

State is stored in `${XDG_STATE_HOME:-$HOME/.local/state}/anitube`:

- `history.tsv` — append-only log with one line per play event.
- `continue.tsv` — the most recent play event.

`-c` lists every recorded play event as `title - episode N`; `-h` lists one
entry per series.

## Environment

- `XDG_STATE_HOME` — base state directory.
- `ANITUBE_PLAYER` — override the player command (for example `mpv` or
  `mpv.exe`).
- `WSL_DISTRO_NAME` — when set, or when Microsoft is detected in
  `/proc/version`, `anitube` prefers `mpv.exe` if it is installed.

## Notes

Streaming servers change and can be region-locked. If a source cannot be
resolved, try `change_server`, or update the endpoint parsing in `anitube`.
`change_quality` loads the HLS playlist on demand; if the CDN is unreachable,
the menu reports that no variants are available and playback keeps `auto`.

## Manual page

After installing:

```sh
man anitube
```

The source is in [`man/anitube.1`](man/anitube.1).

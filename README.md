# anitube

`anitube` is a small terminal client for [miruro.cx](https://miruro.cx).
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
- One quality menu lists each quality together with its provider/server, so a
  single pick sets both. Unreachable streams are skipped automatically.
- Playback menu: `next`, `prev`, `select`, `change_quality` and `quit`.
- Watch history and continue support under the XDG state directory.
- WSL-aware: uses `mpv.exe` automatically when running under WSL, so playback
  happens natively on Windows instead of through WSLg.
- Cloudflare-aware: uses `curl-impersonate` automatically when it is installed.
- Optional `yt-dlp` fallback for embed-only hosts.

## Dependencies

- [`fzf`](https://github.com/junegunn/fzf)
- [`curl`](https://curl.se/) or
  [`curl-impersonate`](https://github.com/lwthiker/curl-impersonate)
  (preferred when installed)
- [`jq`](https://jqlang.github.io/jq/)
- `python3`
- [`mpv`](https://mpv.io/) (or `mpv.exe` on WSL)

`yt-dlp` is optional and is only used as a last-resort extractor. On WSL,
`yt-dlp.exe` is preferred when playback uses `mpv.exe`.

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
| `change_quality` | Pick a quality and the server that provides it      |
| `quit`           | Leave the playback menu                             |

## History

State is stored in `${XDG_STATE_HOME:-$HOME/.local/state}/anitube`:

- `history.tsv` — append-only log with one line per play event.
- `continue.tsv` — the most recent play event.

`-c` lists every recorded play event as `title - episode N`; `-h` lists one
entry per series. History rows written by older aniwaves.tv versions are
ignored, so upgrading does not break `-c` or `-h`.

## Environment

- `XDG_STATE_HOME` — base state directory.
- `ANITUBE_PLAYER` — override the player command (for example `mpv` or
  `mpv.exe`).
- `ANITUBE_CURL` — override the HTTP client, for example
  `ANITUBE_CURL=curl` or `ANITUBE_CURL=curl_chrome136`.
- `WSL_DISTRO_NAME` — when set, or when Microsoft is detected in
  `/proc/version`, `anitube` prefers `mpv.exe` and `yt-dlp.exe` if they are
  installed.

## Notes

Miruro is behind Cloudflare. `anitube` sends browser-like `Sec-Fetch-*` headers
and uses `curl-impersonate` automatically when it is available. If requests are
still blocked, set `ANITUBE_CURL` to another client or impersonation wrapper.

Streams are HLS and often have no `.m3u8` extension, so the script forces the
`hls` demuxer for `mpv`. Provider headers are passed through to the player.

Streaming servers change and can be region-locked. Unreachable candidates are
skipped during playback. `change_quality` lists each quality together with its
provider/server, so you can pin both in one pick; `auto` returns to automatic
selection.

## Manual page

After installing:

```sh
man anitube
```

The source is in [`man/anitube.1`](man/anitube.1).

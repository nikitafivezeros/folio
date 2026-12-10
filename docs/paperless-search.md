# Full-text search in Files

This branch adds two ways to search file contents in Folio:

- **Any folder:** a `/` search calls the local `folio-content-search` helper,
  which answers from a Recoll index of the folder's tree. From the root of
  the 1 TB flash, a query finds a DOCX in any nested folder by words in its
  text, not just its name. Without an index/helper, Folio keeps its own name
  search.
- **Paperless view:** a plugin view can ask its own server for matches
  instead of Folio matching the names it already lists. The Paperless plugin
  sends the query to Paperless's OCR index; a document is found by words in
  its text even when the file name doesn't contain them.

## Local content search

Install Recoll and its DOCX helper, then point Recoll at the flash and build
the first index:

```sh
sudo pacman -S recoll docx2txt
bin/setup-recoll-local            # FOLIO_FLASH=/path for another mount
```

`bin/setup-recoll-local` writes `~/.recoll/recoll.conf`, installs the
`recoll-docx2txt` filter (the stock DOCX extractor misses text in boxes and
some tables), overrides the DOCX handler in `~/.recoll/mimeconf`, and runs
`recollindex`. The search helper runs an incremental `recollindex` itself
when the index is older than two minutes, so no standing timer is needed.
`contrib/installed/recoll-index.*` are optional if you prefer a scheduled
refresh.

The helper is installed to `~/.local/bin/folio-content-search`; Folio finds
it through PATH (with an absolute fallback). It prints NUL-separated paths
and exits 2 when there is no usable index, which makes Folio fall back to
its name search.

Typing over the folder still filters the current folder by name from the
first key. A second key switches the same field to a search of this folder
and everything below it, so typing a word in a subfolder's content finds it
without remembering `/`. Pressing `/` starts that deeper search directly.

## What changed

- `view.search` in a plugin manifest: `{ "command": ["./search"] }`.
- `Plugins` runs that command with `FOLIO_QUERY` set, parses the same
  `{"items": [...]}` object as a poll, and keeps the answer per view.
- While the command runs, the view keeps its poll items and Folio narrows
  them by name as before; when the answer arrives, the view lists it as is.
- `FolderModel.itemsAreSearch` keeps those already-matched items from being
  narrowed by name a second time.
- The view's own search is documented in `docs/plugins.md`.

The stock Folio ignores `view.search` and keeps its name search; only this
build uses it.

## Build

Qt 6, CMake, a C++17 compiler, gio, fontconfig, wayland-client and zlib are
needed. On Omarchy the packages are already present (`qt6-declarative`
provides QuickControls2).

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF
cmake --build build -j"$(nproc)"
```

## Install on the laptop

`bin/install-paperless-local` builds and installs the patched binary to
`/usr/local/bin/folio`, which is before `/usr/bin` in Omarchy's PATH, and
installs the user desktop and D-Bus overrides. Run it from a terminal; it
asks for the sudo password for the one system copy:

```sh
bin/install-paperless-local
```

What it installs, and why it survives updates:

| Path | Why |
| --- | --- |
| `/usr/local/bin/folio` | Outside pacman; a `folio` package upgrade replaces `/usr/bin/folio` only. |
| `~/.local/share/applications/folio.desktop` | User desktop entries win over `/usr/share/applications`; app search and the dock use it. |
| `~/.local/share/dbus-1/services/org.freedesktop.FileManager1.service` | User session D-Bus services win; "show in folder" opens the patched build. |
| `~/.local/share/dbus-1/services/org.freedesktop.impl.portal.desktop.folio.service` | Same for the Open/Save dialog. |
| `~/.local/share/folio/plugins/paperless` | User plugin, untouched by packages. |

Hotkeys `SUPER + SHIFT + F` and `SUPER + ALT + SHIFT + F` call
`omarchy-launch-files`, which runs `uwsm-app -- folio`; PATH resolves `folio`
to `/usr/local/bin/folio`. The dock's pinned `folio` and app search use the
user desktop entry.

## Paperless plugin

The plugin is in `contrib/folio-paperless`. Install it with the script (it
copies it only if the folder doesn't exist), then create the two files:

```sh
cd ~/.local/share/folio/plugins/paperless
printf 'http://127.0.0.1:8000\n' > url
chmod 600 url
# Create an API token in Paperless and save it as token, mode 600:
curl -sS -X POST http://127.0.0.1:8000/api/token/ \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"..."}' | jq -r .token > token
chmod 600 token
```

The plugin needs `curl` and `jq`. Open the **Paperless** section in the
sidebar, then **Documents**, and press `/` to search. A result opens the
document in Paperless.

## Upstream changes

The patch is against Folio v0.8.7. If Omarchy updates `folio`, the patched
binary in `/usr/local/bin` stays in place; rebuild and rerun the install
script when you want the upstream fixes. The plugin interface version stays
`1`, so the Paperless plugin keeps its manifest.

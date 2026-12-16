# mise-qt-creator

A [mise](https://mise.jdx.dev) tool plugin that installs prebuilt Qt Creator releases with [aqtinstall](https://github.com/omergoktas/aqtinstall), one tool version per Qt Creator release.

## Use

```toml
[plugins]
qt-creator = "https://github.com/omergoktas/mise-qt-creator/archive/<full commit SHA>.zip"

[tools]
qt-creator = "21.0.0"
```

Pin the plugin by a full commit SHA, as above, so every machine runs the same plugin code; `mise.lock` records the version alone. The archive URL needs no git on the machine, which a `#<commit>` git URL does. mise keeps an installed plugin when its URL changes, so after moving the pin, run `mise plugins install --force qt-creator <new URL>` on each machine.

## How It Installs

- **Archives:** `aqtinstall` resolves the pinned version from `official_releases/qtcreator` (falling back to `archive/qtcreator` for older releases), prefers `qtcreator-signed.7z` on macOS, includes `qtcreatorcdbext.7z` and `wininterrupt.7z` on Windows when present, verifies every archive by SHA-256 against `download.qt.io`, and extracts directly into mise's version directory.
- **Launcher and `PATH`:** the plugin writes a single launcher (`launcher/qtcreator` on macOS and Linux, `launcher/qtcreator.cmd` on Windows) and adds `launcher/` to `PATH`. Qt Creator's own `bin/` stays off `PATH` so its bundled tools do not shadow other tools managed by mise.
- **Caching:** downloaded archives stay in the plugin's cache folder by Qt Creator version, so reinstalling reuses verified archives without re-downloading. `mise cache clear` empties the cache, and `mise prune` removes unused Qt Creator versions automatically.
- **Repair:** whenever mise checks the install, the plugin looks for Qt Creator's program and the launcher, with no network; when one is missing, mise runs the install step again, which installs Qt Creator or writes the launcher anew.
- **aqtinstall:** the plugin downloads the standalone `aqtinstall` release it was written for (`4.6.0`) into its cache folder on first use and checks it against the SHA-256 digest embedded for each platform, and removes older versions' programs from the cache once it is in place.

## Listing Versions

`mise ls-remote qt-creator` and `mise outdated` list releases from `official_releases/qtcreator`. Older releases under `archive/qtcreator` can still be pinned directly by full version (such as `qt-creator = "14.0.2"`).

## Requirements

mise 2026.12.2 or newer, whose `cmd.exec` accepts the `shell` option, on Linux, macOS, or Windows (AMD64 and ARM64).

## Testing

Link the working copy in an isolated mise environment so it does not touch your live setup:

```sh
export MISE_DATA_DIR=$(mktemp -d) MISE_CACHE_DIR=$(mktemp -d) MISE_CONFIG_DIR=$(mktemp -d) MISE_SHIMS_DIR=$(mktemp -d)
mise plugins link qt-creator .
mise ls-remote qt-creator
printf '[tools]\nqt-creator = "21.0.0"\n' > mise.toml
mise install && mise which qtcreator
```

## License

MIT

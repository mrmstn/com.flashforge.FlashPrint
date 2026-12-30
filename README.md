# FlashPrint Flatpak (unofficial fork)

Fork of [flathub/com.flashforge.FlashPrint](https://github.com/flathub/com.flashforge.FlashPrint)
that works around [the printer search crash](https://github.com/flathub/com.flashforge.FlashPrint/issues/17).
Not affiliated with or supported by Flashforge or Flathub.

Installation: <https://mrmstn.github.io/com.flashforge.FlashPrint/>

## Differences from Flathub

- `ifaddrs-shim.c` is preloaded into FlashPrint. FlashPrint 5.8.7 does not
  handle network interfaces without a link-layer address, such as WireGuard,
  and crashes. The shim gives those entries an empty address.
- Builds with the current KDE SDK, which replaced `libsframe.so.2`.
- Updated eudev and shared-modules.

FlashPrint itself is proprietary and not part of this repository or the
published package. Flatpak downloads it from the vendor during installation.

## Development

Requires [devenv](https://devenv.sh). Everything is installed into `.flatpak/`,
separate from your own Flatpaks.

| Command | Purpose |
| --- | --- |
| `devenv test` | Build, then run all tests, like CI |
| `devenv shell fp-run` | Start the FlashPrint built here |
| `devenv shell fp-bundle` | Export `FlashPrint.flatpak` |

Pushes to `master` are built, tested, signed and published to GitHub Pages.
A weekly build reports SDK updates that break the package.

A weekly check asks the vendor's server for a new FlashPrint version and opens a
pull request. Merging it publishes the update.

## AI disclosure

The shim, tests, manifest changes and CI in this fork were written with the
help of Claude. Flathub does not accept AI-assisted manifests, so do not submit
these changes there.

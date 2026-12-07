# homebrew-xplanet

Xplanet Homebrew formula hosted on a personal tap to retain custom build options. See [no more options in formula](https://github.com/Homebrew/homebrew-core/issues/31510) and [no more options for default dependencies](https://github.com/Homebrew/brew/pull/2482) for background.

This tap builds the legacy Xplanet 1.6.2 formula for macOS 13 or later from
[the C/C++ source repository](https://github.com/blogabe/xplanet-legacy), a fork of
[Hari Nair’s Xplanet](https://xplanet.sourceforge.io/). The [formula](xplanet.rb)
shows the exact version it installs. It builds the standalone renderer and the
fileless desktop helper together and does not require Subversion.

## Xplanet 2 on macOS

Both formulas build locally from the same pinned Xplanet 2 source and are
supported on Apple silicon with macOS Sequoia (15) or later. Homebrew installs
the build dependencies, including Rust; this is not a prebuilt bottle.
Choose one formula: both put `xplanet2` on PATH, and neither replaces the
1.6.2 `xplanet` command.

| Formula | When to choose it |
| --- | --- |
| [`xplanet2`](xplanet2.rb) | Everyday planet and Earth wallpaper scenes. It uses built-in ephemerides and does not need CSPICE. |
| [`xplanet2-cspice`](xplanet2-cspice.rb) | Scenes that need to use JPL or mission-provided SPICE ephemerides, such as reconstructing a spacecraft flyby from a mission trajectory kernel. It also runs ordinary scenes. |

CSPICE is NASA/JPL's C toolkit for reading SPICE data. The renderer uses
supported SPK (`.bsp`) kernels for positions at the requested time.
A kernel must cover the object and date in your scene. This variant enables
that capability; it does **not** download kernels, automatically use SPICE
in every scene, or make ordinary Earth wallpapers faster.
See the [scene-file guide](https://github.com/blogabe/xplanet-renderer/blob/main/docs/scene-files.md) for the `[spice]` section and an example kernel.

Install the CSPICE variant once and upgrade that same formula to keep the
feature enabled. No kit or feature flag needs to be added on later upgrades.

```zsh
brew install blogabe/xplanet/xplanet2-cspice
xplanet2 -version  # Look for CSPICE_N followed by the toolkit version.
```

```zsh
brew update
brew upgrade blogabe/xplanet/xplanet2-cspice
```

If the standard Xplanet 2 formula is already installed, switch when no v2
wallpaper job is running: `brew uninstall blogabe/xplanet/xplanet2`, then
install the CSPICE variant. Do not uninstall `xplanet` (1.6.2). For a
launcher-managed desktop, select CSPICE through
`./scripts/xplanet.sh install --homebrew-v2-cspice --defaults` from the
launcher checkout. After it saves the Homebrew binding,
`./scripts/xplanet.sh update --keep-options` keeps the same variant.
Review and reselect a previously saved TOML scene after replacing its renderer.

## Xplanet 1.6.2 installation

Tap this repository and build Xplanet from source:

```sh
brew tap blogabe/xplanet
brew install --build-from-source blogabe/xplanet/xplanet
```

Use the fully qualified formula name to select this tap's custom options.
Homebrew [trusts that formula](https://docs.brew.sh/Tap-Trust) when you install
it by its full name; there is no need to trust the whole tap. Homebrew may
still install dependencies from bottles when available.

### Options

The default build enables FreeType, GIF, JPEG (via `jpeg-turbo`), PNG, and TIFF support. CSPICE, Pango, and Netpbm are disabled unless selected individually or through `--with-all`.

| Option | Description |
|--------|-------------|
| `--with-all` | Require and enable cspice, pango, and netpbm |
| `--with-cspice` | Add JPL SPICE toolkit support |
| `--with-pango` | Add internationalized text support |
| `--with-netpbm` | Add PNM graphic support |
| `--without-giflib` | Disable GIF support |
| `--without-jpeg-turbo` | Disable JPEG support (`--without-jpeg` remains a compatibility alias) |
| `--without-libtiff` | Disable TIFF support |

`--with-all` adds the three optional features and still honors the GIF, JPEG,
and TIFF opt-outs. PNG is mandatory for the desktop transport; the old
`--without-libpng` option is no longer offered. If you disable JPEG, use a
scene that does not reference JPEG files: the stock Earth maps and the
launcher’s cloud layer use JPEG.

For example, enable all three optional features but disable TIFF:

```sh
brew install --build-from-source blogabe/xplanet/xplanet --with-all --without-libtiff
```

Or select CSPICE alone and disable GIF:

```sh
brew install --build-from-source blogabe/xplanet/xplanet --with-cspice --without-giflib
```

### Updating an existing installation

For a managed desktop, follow the
[launcher's update instructions](https://github.com/blogabe/Xplanet/blob/main/docs/management.md#xplanet-build-choices).
If you upgrade through Homebrew directly, restart the managed desktop with
`./scripts/xplanet.sh restart` from its checkout so it uses the new renderer.
A saved Configurator scene that references a replaced renderer must be reviewed
and selected again first. On macOS 11 or 12, keep the existing compatible
launcher and renderer together.

For a standalone installation, run:

```sh
brew update
brew upgrade --build-from-source blogabe/xplanet/xplanet
```

To rebuild an already-current installation, use `brew reinstall --build-from-source blogabe/xplanet/xplanet`. Homebrew can reuse previous installation options, including the legacy
`--without-jpeg` alias. Review retired choices before rebuilding: PNG is
required by the current tap even if an older install omitted it. See the [Homebrew command reference](https://docs.brew.sh/Manpage) for details.

## Source and build details

For a direct build, use the named `xplanet-VERSION.tar.gz` asset at the URL
in the [formula](xplanet.rb), not GitHub’s automatic “Source code” archives.
The formula pins that asset’s SHA-256. See the
[renderer releases](https://github.com/blogabe/xplanet-legacy/releases) for notes
and [xplanet-legacy](https://github.com/blogabe/xplanet-legacy) for build instructions.

For macOS Finder Automation troubleshooting, see the [recovery guide](https://github.com/blogabe/Xplanet/blob/main/docs/management.md#finder-automation-permission).

For candidate releases, use the
[three-repository release gate](https://github.com/blogabe/Xplanet/blob/main/docs/release-verification.md).
Run `./scripts/verify-release-asset.sh TAP_COMMIT` in a tap clone to verify the
named archive against the checksum in an exact formula commit, without installing it.

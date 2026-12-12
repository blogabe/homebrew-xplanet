# homebrew-xplanet

Xplanet Homebrew formula hosted on a personal tap to retain custom build options. See [no more options in formula](https://github.com/Homebrew/homebrew-core/issues/31510) and [no more options for default dependencies](https://github.com/Homebrew/brew/pull/2482) for background.

This tap builds the legacy Xplanet 1.6.2 formula for macOS 13 or later from
[the C/C++ source repository](https://github.com/blogabe/xplanet-legacy), a fork of
[Hari Nair’s Xplanet](https://xplanet.sourceforge.io/). The [formula](xplanet.rb)
shows the exact version it installs. It builds the standalone renderer and the
fileless desktop helper together and does not require Subversion.

## Xplanet 2 on macOS

Starting with 2.2.1, [`xplanet2`](xplanet2.rb) is the only Xplanet 2
formula. It builds from pinned source with CSPICE on Apple silicon running
macOS Sequoia (15) or later. The separate 1.6.2 `xplanet` formula is unchanged.

```zsh
brew install blogabe/xplanet/xplanet2
xplanet2 -version  # Check for CSPICE_N followed by the toolkit version.
```

Homebrew installs the build dependencies, including Rust. This is a source
build, not a bottle. On Intel Mac, Linux, or Windows, see the [full Xplanet
portable install guide](https://github.com/blogabe/Xplanet/blob/main/docs/portable-install.md)
instead.

If you already use `xplanet2`, stay on that name. For a standalone upgrade,
run `brew update`, then
`HOMEBREW_NO_INSTALL_CLEANUP=1 brew upgrade blogabe/xplanet/xplanet2`.
For a managed install, follow the [launcher update and rollback
instructions](https://github.com/blogabe/Xplanet/blob/main/docs/management.md#xplanet-build-choices).
Re-review and select a saved scene after its renderer changes.

If you use the retired 2.2.0 `xplanet2-cspice` keg, switch to `xplanet2`
once the 2.2.1 tap is live. Follow the [launcher switch and rollback
procedure](https://github.com/blogabe/Xplanet/blob/main/docs/management.md#switch-homebrew-variants)
for a managed install. For a standalone install, run `brew unlink xplanet2-cspice` if the old keg
is linked, then run `HOMEBREW_NO_INSTALL_CLEANUP=1 brew install blogabe/xplanet/xplanet2`.
Verify the new version and CSPICE before removing the old keg. On failure,
unlink the new keg if linked and relink the old one. Never force links or
uninstall 1.6.2 `xplanet` as part of the switch.

CSPICE reads JPL or mission-provided SPK (`.bsp`) kernels. It does not
download them or change ordinary scenes, which still use the built-in
ephemerides. See the [scene-file guide](https://github.com/blogabe/xplanet-renderer/blob/main/docs/scene-files.md)
for the `[spice]` section.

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

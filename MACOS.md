# Flarial Launcher for Intel macOS

This branch builds the Flarial launcher for Intel Macs. It is based on [flarialmc/macos](https://github.com/flarialmc/macos) and shares the launcher UI and OS-neutral runtime code with [flarialmc/linux](https://github.com/flarialmc/linux).

## Compatibility

The minimum supported version is macOS 14 Sonoma. The launcher targets .NET 10 and Avalonia 12, and its graphics path uses DXMT, which also requires macOS 14.

The game and Wine engine are x86_64. Intel Macs run them natively; Rosetta is not required. The Intel graphics path is experimental and depends on the GPU:

- AMD Radeon 5000-series and 6000-series GPUs are supported experimentally.
- Intel UHD Graphics 630 and Intel Iris Plus are listed as experimental, but their Metal drivers are known to be unreliable.
- Other GPUs are not supported by DXMT.

macOS 15 is recommended. This branch is not intended for Apple silicon; use the main [flarialmc/macos](https://github.com/flarialmc/macos) branch for that build.

## Runtime

The launcher downloads Minecraft through the x86_64 build of `xodus-cli`. The source is pinned to commit `07f2527b6fdd3ab8cd53900765835a985b36be9e` on [flarialmc/xodus](https://github.com/flarialmc/xodus/tree/flarial-macos). The CLI uses the file keyring and runs as a separate GPL-3.0 process.

The launcher uses the x86_64 Wine runtime and GDK components from the pinned Blockintosh 0.7.0 build 84 archive. DXMT translates the game's Direct3D calls to Metal. The game is downloaded under the player's Microsoft Store license and decrypted on each launch. Game files are not redistributed.

On launch, the wrapper stages the decrypted game in a private RAM disk. WineGDK receives the Xbox refresh token and pre-authentication session from the launcher. The Flarial client DLL is injected into the game by the Windows injector running inside the same Wine prefix.

## Build and release

Run **Actions > Legacy Intel build** on the `flarial-macos-legacy` branch. The workflow is manual and uses the GitHub-hosted `macos-15-intel` runner. It builds xodus-cli for `x86_64-apple-darwin`, records the archive checksum in the launcher, then publishes `Flarial-Intel.dmg` and an app archive to the `legacy-intel-latest` release.

The app is ad-hoc signed unless `MACOS_SIGN_IDENTITY`, `MACOS_CERT_P12` and `MACOS_CERT_PASSWORD` are configured as repository secrets. Add the App Store Connect secrets `NOTARY_KEY_P8`, `NOTARY_KEY_ID` and `NOTARY_ISSUER_ID` to notarize and staple the app and DMG.

Automatic updates are disabled by default. The signed update feed is published only when the Developer ID, notarization and `LINUX_UPDATE_PRIVATE_KEY` secrets are all configured. The updater uses the existing ECDSA public key in `LauncherUpdater.cs` and publishes its archive and manifest to the `legacy-intel-latest` release.

## Source layout

- `src/Flarial.Launcher`: Avalonia UI and view models.
- `src/Flarial.Runtime`: shared HTTP, OAuth, DLL download, settings and version registry code.
- `src/Flarial.Runtime.Mac`: macOS paths, Wine engine, prefix, Keychain, process scan, launch wrapper and updater.
- `src/Flarial.Runtime.Linux`: Linux backend code shared by the macOS project where the implementation is OS-neutral.
- `src/Flarial.Runtime.Windows`: original Windows backend, not built by this branch.

`src/Directory.Build.props` selects the macOS backend. The launcher project and publish script set the x86_64 target.

## Local build

On an Intel Mac with the .NET 10 SDK, Rust, protobuf and CMake installed:

```sh
rustup target add x86_64-apple-darwin
WORK=$(mktemp -d)
tools/build-xodus-macos.sh "$WORK" "$WORK/out"
```

The build script prints the archive checksum. Upload the resulting archive to the `xodus-64d39eb87a56-p7-intel` release as `xodus-cli-64d39eb87a56-p7-intel-macos-x86_64.tar.gz`, then build the app:

```sh
XODUS_SHA256=<archive-sha256> tools/make-app-macos.sh publish
tools/make-dmg-macos.sh publish/Flarial.app Flarial-Intel.dmg
```

The GDK shims can be rebuilt with `src/Flarial.Runtime.Mac/Native/build-shims.sh`.

Run self-tests with a scratch home so they cannot touch an existing install:

```sh
T=$(mktemp -d)
HOME=$T Flarial.Launcher --selftest-dependencies
HOME=$T Flarial.Launcher --selftest-procscan
HOME=$T Flarial.Launcher --selftest-engine
HOME=$T Flarial.Launcher --selftest-prefix
HOME=$T Flarial.Launcher --selftest-payload
HOME=$T Flarial.Launcher --selftest-import
```

## License

GPL-3.0. See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md).

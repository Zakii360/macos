# Flarial Launcher for Intel macOS

Flarial Client launcher for Minecraft Bedrock Edition (Windows GDK), running on Intel Macs through Wine. This branch keeps the existing Flarial launcher UI and uses an x86_64 macOS build.

## Requirements

- An Intel Mac running macOS 14 Sonoma or newer.
- A Metal GPU supported by DXMT.
- A Microsoft account that owns Minecraft for Windows (Bedrock).
- Disk space for the Wine engine, game and prefix.

DXMT's Intel support is experimental. AMD Radeon 5000- and 6000-series GPUs are supported experimentally. Intel UHD Graphics 630 and Iris Plus are also listed, but their Metal drivers are known to be unreliable. Other GPUs are not supported. macOS 15 is recommended.

This build is for Intel Macs. For Apple silicon, use the main [Flarial macOS repository](https://github.com/flarialmc/macos).

## Install

Download `Flarial-Intel.dmg` from the [legacy Intel release](https://github.com/Zakii360/macos/releases/tag/legacy-intel-latest), open it and drag `Flarial.app` to Applications.

The app is x86_64 and runs natively on Intel. Rosetta 2 is not needed. When a release is ad-hoc signed, macOS may ask you to confirm the first launch: Control-click the app and choose Open.

## Using it

1. Open Flarial and sign in to your Flarial account under Settings > Accounts.
2. Sign in to Microsoft under Settings > Accounts > Microsoft.
3. Open Settings > Versions, download a Minecraft version, then press Launch.

The first launch downloads the Wine engine and creates the prefix. Later launches reuse them. Keyboard and mouse work. Controllers do not yet work because GameInput's service crashes under Wine.

## Data and logs

Flarial stores its files under `~/Library/Application Support/Flarial/macOS`.

| Path | Contents |
|---|---|
| `games/` | Downloaded Minecraft versions |
| `prefix/` | Wine prefix, client files, worlds and packs |
| `engine/`, `xodus/` | Wine engine and xodus-cli |
| `xodus-home/`, `msa/`, `winegdk-preauth/` | Microsoft and Xbox login state |
| `launcher/` | Previous launcher bundle used for update rollback |
| `logs/` | Launcher, game, setup and update logs |

To remove Flarial completely, delete the app from Applications and remove `~/Library/Application Support/Flarial/macOS`.

## Building

Use the **Legacy Intel build** workflow from the `flarial-macos-legacy` branch. It builds the x86_64 xodus-cli from the pinned `flarialmc/xodus` source, packages it, then builds the Intel app and DMG.

The workflow is manual. It does not run on every push.

## License

GPL-3.0. See [LICENSE](LICENSE) and [CREDITS.md](CREDITS.md) for third-party notices.

## Disclaimer

This project is not affiliated with, endorsed by or sponsored by Mojang Studios, Microsoft or Apple. Minecraft is a trademark of Mojang/Microsoft. You must own Minecraft for Windows. The launcher downloads the game under your own Microsoft license and does not bypass licensing.

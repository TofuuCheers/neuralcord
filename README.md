# NeuralCord

A free Windows desktop client for Discord, customized by Neuralis from RustCord. The PolyForm Noncommercial terms and upstream credits are in [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Install and use
Download **NeuralCord-Setup.exe** from [Releases](../../releases/latest), run the installer, then launch NeuralCord from Start. Sign in with your Discord account, choose a server and open a channel. Open Settings to adjust the theme. This is an unofficial third-party client. Read the upstream account-use warning in [UPSTREAM.md](UPSTREAM.md).

## Update
Open Settings > Updates and choose **Check for updates**. When a signed NeuralCord release is available, choose **Update and reopen**. Older clients can also use the installer from Releases. To use a different feed, set NEURALCORD_RELEASE_FEED.

This local NeuralCord 0.4.59.0 source incorporates RustCord v0.4.59. The update panel checks the stable RustCord release and verifies signed NeuralCord packages. New upstream versions are merged, tested and published as NeuralCord releases before they reach the app.

## Build on Windows

Install the prerequisites listed in [UPSTREAM.md](UPSTREAM.md). Build with `cargo build --release --locked -p rustcord` and test the plugin library with `cargo test --release --locked -p rencord --lib`. The desktop executable is `target/release/rustcord.exe`.

To package it, run NSIS on `windows/Packaging/NeuralCord.nsi` with `/DCLIENT_BINARY=<absolute path to rustcord.exe>`. This produces NeuralCord-Setup.exe beside the script.

Required Notice: Copyright (c) 2026 VRonGitHub (https://github.com/VRonGitHub/RustCord)


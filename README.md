# NeuralCord

A free Windows desktop client for Discord, customized by Neuralis from RustCord. The PolyForm Noncommercial terms and upstream credits are in [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Install and use
Download **NeuralCord-Setup.exe** from [Releases](../../releases/latest), run the installer, then launch NeuralCord from Start. Sign in with your Discord account, choose a server and open a channel. Open Settings to adjust the theme. This is an unofficial third-party client. Read the upstream account-use warning in [UPSTREAM.md](UPSTREAM.md).

## Update
From package 0.4.50.4, Settings > Updates checks this repository’s signed release feed. Update checks no longer launch the developer’s source builder. A custom AMBACROD_RELEASE_FEED still takes precedence.

To upgrade from an older package, exit NeuralCord from the tray and run NeuralCord-Setup.exe from the latest release. Package 0.4.50.4 updates the updater and keeps the desktop executable from 0.4.50.3. The app displays the desktop version; the update check reports the installed package version.

## Build
This repository contains the available NeuralCord 0.4.50.2 desktop source snapshot. The Windows installer is 0.4.50.4. For the development prerequisites (MSVC, Rust, CMake, LLVM and NASM), see the build section in [UPSTREAM.md](UPSTREAM.md). From a configured Windows build shell run `cargo build --release --locked -p rustcord`. Launch `target/release/rustcord.exe`.

Required Notice: Copyright (c) 2026 VRonGitHub (https://github.com/VRonGitHub/RustCord)


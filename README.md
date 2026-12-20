# NeuralCord

A free Windows desktop client for Discord, customized by Neuralis from RustCord. The PolyForm Noncommercial terms and upstream credits are in [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Install and use
Download **NeuralCord-Setup.exe** from [Releases](../../releases/latest), run the installer, then launch NeuralCord from Start. Sign in with your Discord account, choose a server and open a channel. Open Settings to adjust the theme. This is an unofficial third-party client. Read the upstream account-use warning in [UPSTREAM.md](UPSTREAM.md).

## Update
Exit the client, including its tray icon, then install the latest NeuralCord setup under the same Windows account. For the built-in updater, set the following once in PowerShell, restart NeuralCord, and open Settings > Updates.

```powershell
[Environment]::SetEnvironmentVariable('AMBACROD_RELEASE_FEED', 'https://github.com/TofuuCheers/neuralcord/releases/latest/download', 'User')
```

The updater reads the signed manifest and checks the installer before offering an update.

## Build
This repository contains the available NeuralCord 0.4.50.2 desktop source snapshot. The Windows installer is 0.4.50.3. For the development prerequisites (MSVC, Rust, CMake, LLVM and NASM), see the build section in [UPSTREAM.md](UPSTREAM.md). From a configured Windows build shell run `cargo build --release --locked -p rustcord`. Launch `target/release/rustcord.exe`.

Required Notice: Copyright (c) 2026 VRonGitHub (https://github.com/VRonGitHub/RustCord)


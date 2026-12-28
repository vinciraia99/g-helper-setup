# G-Helper Setup

[![Setup](https://github.com/vinciraia99/g-helper-setup/actions/workflows/setup.yml/badge.svg)](https://github.com/vinciraia99/g-helper-setup/actions/workflows/setup.yml)
[![Antivirus: result for the latest release](https://img.shields.io/endpoint?url=https%3A%2F%2Fgithub.com%2Fvinciraia99%2Fg-helper-setup%2Freleases%2Flatest%2Fdownload%2Fantivirus.json)](https://github.com/vinciraia99/g-helper-setup/releases/latest)

[Italiano](README.md) · English

> [!IMPORTANT]
> **This is an unofficial fork of [seerge/g-helper](https://github.com/seerge/g-helper) that adds an installer.** G-Helper
> is the work of [seerge](https://github.com/seerge), who is not involved in this version. The program is not modified: the
> setup contains the original executable with its author's digital signature. Please report setup problems
> [here](https://github.com/vinciraia99/g-helper-setup/issues) and problems with the program in the
> [original project](https://github.com/seerge/g-helper/issues).

G-Helper is a lightweight Armoury Crate alternative for Asus laptops: performance modes, fans, GPU, screen, battery charge
limit and backlight. The full guide is in the [original documentation](../docs/README.md).

## Installation

> [!NOTE]
> **Antivirus check:** every new release is scanned with Microsoft Defender and VirusTotal **before** it is published, and does
> not come out if it fails. The badge shows the latest release's result and the most detections on one file: a few
> statistical suspicions are common on unsigned executables. Full results are in the
> [release](https://github.com/vinciraia99/g-helper-setup/releases/latest) notes. No antivirus can guarantee that a file is safe.

Download `GHelper-<version>-Setup.exe` from the
[Releases](https://github.com/vinciraia99/g-helper-setup/releases/latest) page and run it. The setup is available in
**English and Italian**: you choose the language when it starts. It is not code-signed, so SmartScreen may ask for
confirmation (*More info → Run anyway*).

<p>
  <img src="images/setup-options-en.png" width="49%" alt="Setup: options for the desktop shortcut and for removing Armoury Crate">
  <img src="images/setup-done-en.png" width="49%" alt="Setup: installation completed, with the option to launch G-Helper">
</p>

### What the setup does

- Closes G-Helper, if it is running.
- Downloads .NET Desktop Runtime from Microsoft and installs it, if it is missing.
- Installs G-Helper in `C:\Program Files\GHelper` (you can change the folder), with a Start menu shortcut and an uninstaller.
- **Optional**: creates a desktop shortcut.
- **Optional**: removes Armoury Crate, as explained below.

Uninstalling removes the program and its scheduled tasks, but not the settings in `%APPDATA%\GHelper`.

### Removing Armoury Crate

The option is off by default. If you select it, the setup downloads
[Asus's official tool](https://www.asus.com/support/faq/1041654/), verifies its digital signature and opens it at the end.
You confirm in its window, then the PC restarts: save your work first.

> [!WARNING]
> The tool also removes Asus's lighting and fan components, which desktop PCs with an Asus motherboard rely on.

## Updates

- **From the app**: G-Helper checks the original releases and updates itself. Windows may ask for administrator rights,
  because the folder is protected on purpose: G-Helper registers a task that runs its executable with system privileges, so
  other programs must not be able to replace it.
- **Setup**: every 6 hours [`setup.yml`](workflows/setup.yml) checks whether the original has a new release, verifies the
  executable's signature, tests the setup and publishes it. The version is the original's with `-fork`, for example
  `0.291-fork`.
- **Antivirus**: before every release the setup and the original executable go through Microsoft Defender and VirusTotal;
  the result is in the release notes. This lowers the risk but does not guarantee that a file is safe.

## License

[GPL-3.0](../LICENSE), as the original. The source code of the distributed executable is in the matching tag of
[seerge/g-helper](https://github.com/seerge/g-helper/tags). Neither the original project nor this fork is affiliated with
Asus.

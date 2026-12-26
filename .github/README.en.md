# G-Helper Setup

[![Setup](https://github.com/vinciraia99/g-helper-setup/actions/workflows/setup.yml/badge.svg)](https://github.com/vinciraia99/g-helper-setup/actions/workflows/setup.yml)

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

Download `GHelper-<version>-Setup.exe` from the
[Releases](https://github.com/vinciraia99/g-helper-setup/releases/latest) page and run it. The setup:

- installs G-Helper in `C:\Program Files\GHelper`, with a Start menu shortcut and an uninstaller;
- downloads .NET Desktop Runtime from Microsoft and installs it, if it is missing;
- closes G-Helper before updating it;
- removes Armoury Crate, if you choose to. The option is off by default: the setup downloads
  [Asus's official tool](https://www.asus.com/support/faq/1041654/), verifies its signature and opens it at the end. You
  confirm in its window, then the PC restarts: save your work first. The tool also removes Asus's lighting and fan
  components, which desktop PCs with an Asus motherboard rely on.

The setup is not code-signed, so SmartScreen may ask for confirmation (*More info → Run anyway*). Uninstalling also removes
G-Helper's scheduled tasks, but not the settings in `%APPDATA%\GHelper`.

## Updates

- **From the app**: G-Helper checks the original releases and updates itself. Windows may ask for administrator rights,
  because the folder is protected on purpose: G-Helper registers a task that runs its executable with system privileges, so
  other programs must not be able to replace it.
- **Setup**: every 6 hours [`setup.yml`](workflows/setup.yml) checks whether the original has a new release, verifies the
  executable's signature, tests the setup and publishes it. The version is the original's with `-fork`, for example
  `0.291-fork`.

## License

[GPL-3.0](../LICENSE), as the original. The source code of the distributed executable is in the matching tag of
[seerge/g-helper](https://github.com/seerge/g-helper/tags). Neither the original project nor this fork is affiliated with
Asus.

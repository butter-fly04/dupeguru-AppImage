<div align="center">

# dupeGuru-AppImage 🔍

[![GitHub Downloads](https://img.shields.io/github/downloads/butter-fly04/dupeguru-AppImage/total?logo=github&label=GitHub%20Downloads)](https://github.com/butter-fly04/dupeguru-AppImage/releases/latest)
[![CI Build Status](https://github.com/butter-fly04/dupeguru-AppImage/actions/workflows/appimage.yml/badge.svg)](https://github.com/butter-fly04/dupeguru-AppImage/releases/latest)
[![Latest Stable Release](https://img.shields.io/github/v/release/butter-fly04/dupeguru-AppImage)](https://github.com/butter-fly04/dupeguru-AppImage/releases/latest)

<p align="center">
  <img src="https://raw.githubusercontent.com/arsenetar/dupeguru/master/images/dgse_logo_128.png" width="128" />
</p>

| Latest Stable Release | Upstream URL |
| :---: | :---: |
| [Click here](https://github.com/butter-fly04/dupeguru-AppImage/releases/latest) | [Click here](https://github.com/arsenetar/dupeguru) |

</div>

---

dupeGuru is a cross-platform GUI tool to find duplicate files on your computer. It is written mostly in Python 3 and uses Qt 5 for its user interface.

The AppImage is self-contained: it bundles its own Python interpreter, PyQt5/Qt5 runtime and the Python packages required by the application, so no host packages are required.

AppImage made using [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh), which makes it extremely easy to turn any binary into a portable package reliably without using containers or similar tricks.

**This AppImage bundles everything and it should work on any Linux distro, including old and musl-based ones.**

This AppImage doesn't require FUSE to run at all, thanks to the [uruntime](https://github.com/VHSgunzo/uruntime).

This AppImage is also supplied with a self-updater by default, so any updates to this application won't be missed, you will be prompted for permission to check for updates and if agreed you will then be notified when a new update is available.

Self-updater is disabled by default if AppImage managers like [am](https://github.com/ivan-hc/AM), [soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin) exist, which manage AppImage updates.

<details>
  <summary><b><i>raison d'être</i></b></summary>
    <img src="https://github.com/user-attachments/assets/d40067a6-37d2-4784-927c-2c7f7cc6104b" alt="Inspiration Image">
  </a>
</details>

---

More at: [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)

# AeroThemePlasma for Kubuntu

> **All the credit goes to [wackyideas](https://gitgud.io/wackyideas) and the AeroThemePlasma contributors.**
> This repo only packages their work, **[AeroThemePlasma](https://gitgud.io/aeroshell/atp/aerothemeplasma)**, as `.deb` files for Kubuntu.
> Please send desktop bugs about Kubuntu packaging here, not upstream.

**Status: v1.0 beta, for Kubuntu 26.10 (Plasma 6.7.5) only, Wayland session only.**

## Install
1. Download every file from the latest [release](../../releases) into one empty folder.
2. In that folder, run:
   ```
   sudo apt install ./*.deb
   ```
   The install downloads the Windows 7 icons and sounds from gitgud.io (pinned commit and checksum), so it needs internet access.
3. Log out. In the login screen (SDDM), pick the **AeroThemePlasma (Wayland)** session.

The install replaces Kubuntu's `libplasma` with a patched build (version `…+aero1`) and pins it.
The pin stops Kubuntu updates from overwriting the patch. Our CI rebuilds whenever Kubuntu or upstream changes.

## Uninstall and restore stock Plasma
```
bash uninstall-kde-aeroplasma.sh
```
This is included in each release. It removes all packages and the pin, then puts back Kubuntu's own libplasma.

## How it works
- `upstream.lock` pins every upstream commit.
- `.github/workflows/build.yml` builds everything in an `ubuntu:26.10` container, runs install, uninstall and reinstall tests, and publishes prereleases.
- `.github/workflows/watch.yml` checks upstream and Kubuntu every 6 hours, rebuilds on changes, and opens an issue if something breaks. The last good release stays up.

License: AGPL-3.0-or-later (see `LICENSE` and `NOTICE`).

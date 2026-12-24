# npp-exxos - an unofficial fork of Notepad++

This is **not** the official Notepad++. It is a fork with fixes for slow, removable and network drives. Please do not report problems with it to the Notepad++ team.

**Download:** the installer and the portable zip (64-bit) are in the [downloads branch](https://github.com/exxosuk/npp-exxos/tree/downloads).

**Source code:** our version is in the [npp-exxos branch](https://github.com/exxosuk/npp-exxos/tree/npp-exxos). The files listed on this page (branch "master") are the official ones, without our changes.

### Windows version

**This fork is made for Windows 7 (64-bit). No later version of Windows has been tested.** It may well work on newer ones, but nobody has checked.

### Why this fork exists

**To get back the way Notepad++ worked for me for years, before newer versions broke it.**

I keep files open from all sorts of places: floppy disks, USB sticks, a hard drive that powers down when idle, and other computers on the network that are switched off most of the time. In the older versions everything just stayed open, and that was one of the best things about it. I never had to think about it.

Then it changed:

- After version 8.7, Notepad++ was given a 3 second limit for a drive to answer. A sleeping hard drive takes longer than that to spin up, so its files are treated as missing and the tabs are dropped at start-up. Version 8.7 simply waited, and it was never a problem.
- With a floppy taken out of the drive, Windows put its own "There is no disk in the drive" box in front of Notepad++. I once clicked Cancel about 100 times and could not get out of it.
- Choosing to keep a file that had gone missing did not save its text, so it was lost at the next start.

I reported all of these. The slow drive report was closed as a duplicate of one that had been open since May 2026, and a setting for the wait time had been suggested in early 2025 but nobody has had the time to do it. I use this program every day and need it working now, so I fixed it myself.

So this fork puts the old behaviour back where it was taken away, and goes a step further by keeping the text of every open tab, so a missing drive cannot lose it. Everything else is the normal Notepad++. Anyone is welcome to use the changes, including the official project.

### What was fixed

- **Sleeping drives:** Notepad++ gave up on a file after 3 seconds at start-up, so files on a hard drive that has to spin up were dropped ([#18084](https://github.com/notepad-plus-plus/notepad-plus-plus/issues/18084), [#18183](https://github.com/notepad-plus-plus/notepad-plus-plus/issues/18183)). Local and removable drives now get 30 seconds, and there is a setting for it. Network drives keep 3 seconds.
- **Missing drives:** the text of every open tab is kept, so a file on a floppy, a USB stick or a network PC that is switched off still opens with its text.
- **"Keep this file in editor":** answering Yes now makes a backup straight away ([#18797](https://github.com/notepad-plus-plus/notepad-plus-plus/issues/18797)). If the file comes back with different text, you are asked whether to reload it or keep what you have.
- **Empty floppy drive:** no more Windows "There is no disk in the drive" box ([#18796](https://github.com/notepad-plus-plus/notepad-plus-plus/issues/18796)).

The settings are in Settings > Preferences > Backup.

**Updates:** the official updater is switched off, as it would put the official version back. "Update Notepad++" in the ? menu checks this repo instead, and offers the new installer if there is one.

More detail is in [exxos/README-exxos.txt](https://github.com/exxosuk/npp-exxos/blob/npp-exxos/exxos/README-exxos.txt). Our changes are marked "npp-exxos" in the source.

What changed in each build is in [exxos/CHANGES.md](https://github.com/exxosuk/npp-exxos/blob/npp-exxos/exxos/CHANGES.md). To build it on Ubuntu 24.04: `exxos/build.sh`, then `exxos/package.sh`.

---

*The original Notepad++ readme follows.*

What is Notepad++ ?
===================

[![GitHub release](https://img.shields.io/github/release/notepad-plus-plus/notepad-plus-plus.svg)](../../releases/latest)&nbsp;&nbsp;&nbsp;&nbsp;[![Build Status](https://img.shields.io/github/actions/workflow/status/notepad-plus-plus/notepad-plus-plus/CI_build.yml)](https://github.com/notepad-plus-plus/notepad-plus-plus/actions/workflows/CI_build.yml)
&nbsp;&nbsp;&nbsp;&nbsp;[![Join the discussions at https://community.notepad-plus-plus.org/](https://notepad-plus-plus.org/assets/images/NppCommunityBadge.svg)](https://community.notepad-plus-plus.org/)

Notepad++ is a free (free as in both "free speech" and "free beer") source code
editor and Notepad replacement that supports several programming languages and
natural languages. Running in the MS Windows environment, its use is governed by
[GPL License](LICENSE).

See the [Notepad++ official site](https://notepad-plus-plus.org/) for more information.


Notepad++ GPG Release Key
-------------------------
_Since the release of version 7.6.5 Notepad++ is signed using GPG with the following key:_

- **Signer:** Notepad++
- **E-mail:** don.h@free.fr
- **Key ID:** 0x8D84F46E
- **Key fingerprint:** 14BC E436 2749 B2B5 1F8C 7122 6C42 9F1D 8D84 F46E
- **Key type:** RSA 4096/4096
- **Created:** 2019-03-11
- **Expires:** 2027-03-13

https://github.com/notepad-plus-plus/notepad-plus-plus/blob/master/nppGpgPub.asc


Supported OS
------------

All the Windows systems still supported by Microsoft are supported by Notepad++. However, not all Notepad++ users can or want to use the newest system. Here is the [Supported systems information](SUPPORTED_SYSTEM.md) you may need in case you are one of them.




Build Notepad++
---------------

Please follow [build guide](BUILD.md) to build Notepad++ from source.


Contribution
------------

Contributions are welcome. Be mindful of our [Contribution Rules](CONTRIBUTING.md) to increase the likelihood of your contribution getting accepted.

[Notepad++ Contributors](https://github.com/notepad-plus-plus/notepad-plus-plus/graphs/contributors)


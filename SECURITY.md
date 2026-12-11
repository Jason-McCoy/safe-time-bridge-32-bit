# Security Policy

## Reporting a vulnerability

Please report security vulnerabilities **privately**. Do not open a public GitHub issue for a vulnerability.

- Email [lumnira@proton.me](mailto:lumnira@proton.me?subject=Safe%20Time%20Bridge%20security%20report) with the subject "Safe Time Bridge security report".
- Or use GitHub's private vulnerability reporting: open the **Security** tab of this repository and choose **Report a vulnerability**.

## What to include

- The image you tested, with its SHA-256.
- Your environment: hardware or virtual machine, host operating system, and emulator version.
- What you did, step by step, and what happened.
- Why you believe it is a security problem, and what an attacker could gain.
- Any logs, proof-of-concept or screenshots, with sensitive data removed.

## What happens next

- We will acknowledge your report within 14 days.
- We will tell you whether we can reproduce the problem, and keep you informed as we work on a fix.
- We ask that you give us a reasonable time to fix the problem before you disclose it publicly. We will agree a disclosure date with you.
- If you wish, we will credit you by name when the fix is published.

There is no bug bounty for this project.

## Scope

Safe Time Bridge is a research prototype. The published image is a **test image** meant to run in an isolated virtual machine such as QEMU. It is not intended for production use.

Reports are handled in four groups, because each needs a different response:

1. **Safe Time Bridge's isolation and fail-closed protections.** Any way for a program started through `stb_run` to read the true time, to set the clock, to start without a matching helper, or to keep running past a limit where it should stop. These are the most important reports.
2. **Pre-Failure Research Group's own components.** Other flaws in the Safe Time Bridge helpers, the launcher `stb_run` and its supervisors, the bridge, and the test and boot scripts.
3. **Bundled third-party software.** The Linux kernel, BusyBox, GRUB, glibc and the other components listed in the README and MANIFEST.txt keep their own security processes. We will tell you whether the image is affected and whether a rebuilt image is needed, and we encourage you to report the flaw upstream as well.
4. **Intentionally retained legacy test subjects.** The image deliberately includes 2019 Debian 10 programs, such as the Redis 5 server and dash, so that Safe Time Bridge can be tested on the kind of old software it is meant for. Publicly known vulnerabilities in those old versions are expected and are not fixed in the image. A report that shows such a vulnerability weakening Safe Time Bridge's own protections belongs in group 1.

## Supported versions

| Image | Supported |
|---|---|
| 32-bit test image of October 23, 2026 (SHA-256 `d92e9f1947d5d9867aa9f4e1ce9e408a8c50caf8c66ca7b707ec91946d1d4957`) | Yes |
| Earlier images | No |

---

This document is licensed under the Creative Commons Attribution 4.0 International License (CC BY 4.0).

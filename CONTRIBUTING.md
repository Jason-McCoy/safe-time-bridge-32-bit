# Contributing to Safe Time Bridge

Thank you for your interest in Safe Time Bridge, Pre-Failure Research Group's Year 2038 research prototype for legacy 32-bit Linux.

## What you can contribute today

The most useful contribution right now is an **independent test report**. Download the published test image, verify its checksum, follow [REPRODUCE.md](REPRODUCE.md), and tell us what you observed. Successful reproductions, failures, negative results and setup problems are all equally welcome.

- Submit a report through the [independent test report form](https://github.com/Jason-McCoy/safe-time-bridge-32-bit/issues/new?template=independent-test-report.yml) (GitHub sign-in required).
- Or email [lumnira@proton.me](mailto:lumnira@proton.me?subject=Safe%20Time%20Bridge%20test%20report), PFRG's public research contact.

You can also open an issue to report an error or an unclear step in the documentation.

## Pull requests

Pull requests that correct or improve the documentation are welcome, subject to review by the maintainer before merging.

The source code of PFRG's components in the test image is in stb-i386-source-pfrg.tar.gz beside the image. Code changes cannot be submitted here yet.

## What a report must include

The report form asks for these, and an emailed report should include them too:

1. Your test environment: hardware or virtual machine, host operating system and kernel, architecture, and the result of the SHA-256 check.
2. The test you performed and the exact steps or commands.
3. The behavior you expected.
4. The behavior you observed.
5. Whether you performed the test independently of the PFRG development team.

Logs, screenshots and timestamps help. Remove passwords, personal data and anything else sensitive before you share them.

Please write reports and issues in English.

## Internal and independent results

Results are kept in three separate classes, and are never described as one another:

- **Internal testing:** PFRG's own runs of the test image.
- **Independent emulated testing:** runs by someone unaffiliated with PFRG in an emulator or virtual machine such as QEMU.
- **Independent physical hardware testing:** runs by someone unaffiliated with PFRG on real 32-bit hardware.

Passing PFRG's own tests is not independent validation, and neither is meeting a best-practices checklist such as the OpenSSF Best Practices badge.

## Security problems

Do not report a security vulnerability in a public issue. See [SECURITY.md](SECURITY.md).

## Testing policy

Every new behavior added to the Safe Time Bridge test image gets at least one automated test in the image's boot test suite, with its expected result listed in [TEST_RESULTS.md](TEST_RESULTS.md). Where it is practical, a control is added that shows the problem happening without the Safe Time Bridge helper, so the test is known to detect what it checks.

A new test image is eligible for publication only when all applicable release-gating tests produce their documented expected results, the test harness has been validated, and unresolved release-blocking findings have been addressed. Expected refusals, negative controls, known limitations and independent verification status must be explicitly documented.

## Licensing of contributions

By contributing, you agree that your contribution is licensed under the same terms as the part of the project it belongs to:

- Code: GNU General Public License v3.0 only (GPL-3.0-only). See [LICENSE](LICENSE).
- Documentation: Creative Commons Attribution 4.0 International (CC BY 4.0). See [LICENSE-DOCS](LICENSE-DOCS).

Third-party software in the test image keeps its own licence, as listed in the README and MANIFEST.txt.

---

This document is licensed under the Creative Commons Attribution 4.0 International License (CC BY 4.0).

# Linux Box64 0.4.5-r1

Package revision r1 of Box64 0.4.5 is built from the upstream snapshot tag `v0.4.5-2` (76a690cf67ccdfd45900751873d972954001b12c, 2026-12-03). Upstream has not cut a 0.4.5 release (the latest is v0.4.4); `v0.4.5-1` and `v0.4.5-2` are tags only, and the binary prints `Box64 arm64 v0.4.5`.

Build with `BUNDLE_X86_LIBS=OFF PACKAGE_VERSION=0.4.5 scripts/linux/box64/build.sh v0.4.5-2 out r1` (arm64 Ubuntu 24.04, the Linux Box64 workflow or Docker).

- Patches 0002 (Vulkan function without a wrapper) and 0003 (thread-local cleanups, upstream 4c231eb) are already in v0.4.5-2 and are skipped for this tag (`patches/v0.4.5-2/*.skip`). 0001 and 0004 apply unchanged. 0005 (shared read-only ELF segments) is rebased in `patches/v0.4.5-2/` (one changed context line: upstream reworked the loop's `!try_mmap` branch).
- `BUNDLE_X86_LIBS` must be OFF for this tag. Since v0.4.5 the option downloads a bundle of about 230 Ubuntu x86 and x86_64 libraries (libc6, libstdc++, SDL3, ...) that would shadow the root filesystem's own; before v0.4.5 the option changed nothing. With OFF the package carries the same 15 x86_64 libraries as r4 plus the new `libwemeet_unlock_shim.so.1`.
- `test-vulkan-wrapper.sh` no longer demands that `vkCmdDispatchTileQCOM` resolves to NULL: Box64 0.4.5 wraps it. The unwrapped-function and absent-function checks stay.
- The smoke test, the Vulkan wrapper test, the 24-thread cleanup test, the DynaCache layout-hash test and all 61 upstream CTest tests pass.

# Linux Box64 r3

Package revision r3 keeps upstream v0.4.4 and the shared-storage/Vulkan lookup fixes, and backports [4c231eb0872e580a820bd8d03c4a3e2b0ea23253](https://github.com/ptitSeb/box64/commit/4c231eb0872e580a820bd8d03c4a3e2b0ea23253) (Yang Liu): per-thread cleanup callback registration and execution. The previous shared cleanup list could corrupt the heap during concurrent registration. Emulator layout headers are also included in DynaCache's compatibility hash so translated blocks using old internal offsets are rejected.

Build on ARM64 Ubuntu using `scripts/linux/box64/build.sh v0.4.4 out r3`, or run the Linux Box64 workflow. The build applies the patches in order and checks native x86 program startup, Vulkan lookup behavior, thread cleanup, cache layout hashing, and the upstream CTest suite before packaging. Backport adaptation and regression/build integration were AI-assisted for SkyNetEmu; no upstream contribution is submitted.

The published r3 binary is the exact phone-tested build (SHA-256 `9f7a39abfbc24c261f01bc5b5fea13cdc21d05ecfe37f15b2b72900347d00e7d`), built with the standalone SkyNetEmu recipe included in the release build-tools archive; its unchanged x86 library bundle comes from r2. Build metadata in the package records the compiler and flags. Rebuilding with the CI recipe validates the same patches but is not expected to produce identical binary bytes.

On the test phone, stock Box64 failed to run callbacks at thread exit and aborted in the 24-thread stress probe with `realloc(): invalid old size`. r3 passed 12,288 callbacks with owning-thread/LIFO checks and main-thread reentrant cleanup; all 34 CTest tests passed. BeamNG 0.40 loaded Automation Test Track and remained responsive in the observed run. This targets a reproduced cleanup bug; it does not establish that every game crash is fixed. r2 remains in the catalog for rollback.

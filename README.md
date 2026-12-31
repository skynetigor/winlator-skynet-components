# Winlator skyNET components

Catalog of extra components for Winlator skyNET. The app reads `contents.json` and installs each `remoteUrl` as a `.wcp` (tar.xz).

Set **Downloadable contents URL** to:

https://raw.githubusercontent.com/skynetigor/winlator-skynet-components/release/0.3.0/contents.json

This branch is the list of SkyNetEmu 0.3.0, its default. `main` is the list of 0.2.4 and older: a component for both goes on both branches.

The binaries are **not** stored in git. Each one is a GitHub Release asset, with the source, toolchain, checksums and install notes in the release description. Tags are named `<component>-<version>`.

## contents.json format

| Field | Meaning |
| --- | --- |
| `id` | Stable identifier. Never changes once published, even if the name, version or URL do. |
| `name` | Display name. Free text, can be changed at any time. |
| `type` | Component type (`DXVK`, `Box64`, `FEXCore`, `RendererDriver` for Adrenotools Turnip zips, `Container` for game configs, ...). |
| `verName` | Version string the app uses internally, shown in the version dropdowns. For ARM64EC builds it must contain `arm64ec`, the app filters on that. A native ARM64 DXVK/VKD3D build (pure ARM64 DLLs, for Windows ARM64 containers only) must contain `arm64` and not `arm64ec`: the app lists it only for native ARM64 containers. |
| `verCode` | Integer version, bump it when you republish the same `id`. |
| `remoteUrl` | Direct download URL of the `.wcp`. |
| `channel` | Optional: `stable` or `prerelease`; the app shows it as a badge. No badge when absent. |
| `gpus` | Optional, on `RendererDriver` entries: which GPUs the build is for, as Adreno models (`"840"`) or generations (`"8xx"`, `"6xx"`, `"7xx"`). The app lists a tagged driver only on a matching GPU (the user can still pick "Show all drivers"); an entry without it is shown on every Adreno as "not tested on your GPU". Tag only from what the build's own notes or a test say. |
| `family` | Optional: the GPU family the entry is for (`adreno` when absent, `mali`, `xclipse`); `gpus` are then models of that family (`"g720"`). |

## DXVK 3

Official [DXVK](https://github.com/doitsujin/dxvk) 3.x releases. Every release has two packages:

- `dxvk-<version>.wcp` (x86_64): the upstream x64 DLLs in `system32` and x86 DLLs in `syswow64`.
- `dxvk-<version>-arm64ec.wcp`: DLLs built from the upstream tag with llvm-mingw (`arm64ec-w64-mingw32`) in `system32`, and the upstream x86 DLLs in `syswow64`.

| Version | Release |
| --- | --- |
| 3.1.1 | [dxvk-3.1.1](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-3.1.1) |
| 3.1 | [dxvk-3.1](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-3.1) |
| 3.0.2 | [dxvk-3.0.2](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-3.0.2) |
| 3.0.1 | [dxvk-3.0.1](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-3.0.1) |
| 3.0 | [dxvk-3.0](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-3.0) |

### DXVK for Windows ARM64 (native)

| Version | Release |
| --- | --- |
| 1.14.1-sarek-arm64 | [dxvk-sarek-1.14.1-arm64](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-sarek-1.14.1-arm64) |
| 3.1.1-cbd2206-arm64-sm8850 (DXVK master snapshot, built for the Snapdragon 8 Elite Gen 5) | [dxvk-3.1.1-cbd2206-arm64-sm8850](https://github.com/skynetigor/winlator-skynet-components/releases/tag/dxvk-3.1.1-cbd2206-arm64-sm8850) |

Pure ARM64 DLLs in `system32`, for Windows ARM64 containers and shortcuts. Other containers do not list it.

### Rebuilding

`scripts/dxvk/` has the build recipe used for the arm64ec DLLs and the packer:

```sh
# needs llvm-mingw, meson, ninja, glslang on PATH, and a clone of doitsujin/dxvk
scripts/dxvk/build-arm64ec.sh 3.1.1 ~/src/dxvk out
scripts/dxvk/pack.py 3.1.1 dxvk-3.1.1.tar.gz out dist
```

`dxvk-3.1.1.tar.gz` is the asset from the upstream release.

## Game containers

Ready-made container configs, shown in the app under **+ > For a game** (pick a game, then a game version, then a config).

```
containers/
  <game-slug>/
    game.json                  {"name": "Display name"}
    <game-version>/
      <config>.wcfg            a Winlator container profile (exported from the app)
      configs.json             optional, {"<config>.wcfg": {"name", "description", "tags"}}
```

`contents.json` lists each config as a flat `Container` entry:

| Field | Meaning |
| --- | --- |
| `id` | Stable identifier, like every other entry. |
| `name` | Config display name. Free text. |
| `gameId`, `gameName` | Game slug (the directory) and display name. |
| `gameVersion` | Game version (the directory). Newest is listed first in the app. |
| `description`, `tags` | Shown under the config name. Optional. |
| `channel` | Optional badge: `stable` or `prerelease`. Also valid on component and driver entries. No badge when absent. |
| `remoteUrl` | Direct link to the `.wcfg`. |

Don't edit those entries by hand. Add or change files under `containers/` and run:

```sh
python3 scripts/containers/build-registry.py
```

It rewrites only the `Container` entries of `contents.json`. A config's components (Proton, DXVK, drivers...) are downloaded by the app when the container is created.

# synology-gitea (gitea-bin)

Native Synology DSM 7 SPK package for [Gitea](https://gitea.io), shipping the **upstream prebuilt binary** — no compilation required.

Distinct from SynoCommunity's `gitea` (which compiles from source via Go + Node + pnpm). This package fetches the official `gitea-<version>-linux-<arch>` binary from `dl.gitea.com` and packages it. Faster CI, simpler build pipeline, but trusts upstream binary releases.

Built on [SynoCommunity/spksrc](https://github.com/SynoCommunity/spksrc) for arch matrix, signing, and DSM metadata.

## Status

Pre-alpha. See [docs/features/](docs/features/README.md).

## Build

```bash
git submodule update --init --recursive
make x64           # build x64 SPK
make aarch64       # build arm64 SPK
make all           # all supported arches
```

First build per arch downloads the Synology toolchain (~110MB) into `spksrc/distrib/`. Subsequent builds reuse it.

Output: `spksrc/packages/gitea-bin_<arch>-<dsm>_<version>.spk`

### Build dependencies

- `bash` (Make defaults to `/bin/sh`; the top Makefile sets `SHELL=/bin/bash` because spksrc recipes use bash-only syntax)
- `wget`, `tar`, standard build tools
- `imagemagick` (`convert`) — Pillow-based shim in `tools/convert` is auto-prepended to PATH if not installed
- `moreutils` (`sponge`) — POSIX shim in `tools/sponge` is auto-prepended to PATH if not installed
- `python3` + `pillow` (only if relying on the `convert` shim)

## Install

DSM 7 → Package Center → Manual Install → upload `.spk`. First-run wizard prompts for shared folder name. Complete admin user setup at `http://<nas>:3000/`.

## Layout

| Path | Purpose | Lifetime |
|------|---------|----------|
| `/var/packages/gitea-bin/target/bin/gitea` | binary | wiped on upgrade |
| `/var/packages/gitea-bin/var/conf.ini` | active config | preserved on upgrade |
| `/volume?/<share>/data/` | SQLite DB, app data | preserved on uninstall |
| `/volume?/<share>/repositories/` | git repos | preserved on uninstall |
| `/volume?/<share>/lfs/` | LFS objects | preserved on uninstall |

`<share>` defaults to `gitea-share` (set in install wizard).

## Supported architectures

| Arch | Synology models | Gitea asset |
|------|-----------------|-------------|
| x64 | DS+ / DS-play (Intel) | `linux-amd64` |
| aarch64, armv8 | DS220+, DS920+, RT6600ax | `linux-arm64` |
| armv7 | older DS-j | `linux-arm-6` |

## Why not just use SynoCommunity's `gitea`?

| | SynoCommunity `gitea` | This `gitea-bin` |
|---|---|---|
| Build | Compiles from source | Downloads upstream binary |
| Toolchain | Go + Node + pnpm | wget |
| CI time | Long (full build) | Short |
| Trust model | Reproducible from source | Trusts upstream release |
| Install collision | — | Different SPK_NAME, can coexist |

Pick whichever fits your trust model.

## License

MIT (this packaging). Gitea: MIT.

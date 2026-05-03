# synology-gitea

Native Synology DSM 7 SPK package for [Gitea](https://gitea.io).

Built on [SynoCommunity/spksrc](https://github.com/SynoCommunity/spksrc). Fetches upstream Gitea binaries (no cross-compile) and packages per Synology arch.

## Status

Pre-alpha. See [docs/features/](docs/features/README.md) for roadmap.

## Build

```bash
git submodule update --init --recursive
make x64           # build x64 SPK
make aarch64       # build arm64 SPK
make all           # all supported arches
```

Output: `spksrc/packages/gitea_<arch>-<dsm>_<version>.spk`

## Install

DSM 7 → Package Center → Manual Install → upload `.spk`. First-run wizard prompts for HTTP/SSH ports and database choice. Complete admin setup via Gitea web UI at `http://<nas>:<port>`.

## Data

- Binary: `/var/packages/gitea/target/` (wiped on upgrade)
- Data: `<volume>/@appdata/gitea/` (preserved across upgrades and uninstall)
- Config: `<volume>/@appdata/gitea/custom/conf/app.ini`

## Supported architectures

| Arch | Synology models | Status |
|------|-----------------|--------|
| x64 | DS+/DS-play (Intel) | planned |
| aarch64 | DS220+, DS920+, RT6600ax | planned |
| armv7 | older DS-j models | planned |

## License

MIT (this packaging). Gitea itself: MIT.

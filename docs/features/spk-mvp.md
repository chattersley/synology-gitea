# Feature: SPK MVP

## Revision history

- 2026-05-03: Initial plan + scaffold.
- 2026-05-03: Discovered SynoCommunity's `spksrc` already ships a `gitea` package (source-built). Renamed to `gitea-bin` to avoid collision and as differentiator. Refactored to follow spksrc idiomatic conventions: `SERVICE_SETUP` + `SVC_BACKGROUND=y` (drop hand-rolled `start-stop-status`), `SERVICE_WIZARD_SHARENAME` for data location (drop `@appdata` approach), per-arch `ifeq` for binary URL, `PRE_COPY_TARGET` to populate `STAGING_INSTALL_PREFIX` with fetched binary.
- 2026-05-03: First successful x64 build. Worked through several local-environment build issues: copy-vs-symlink for out-of-tree spk dir (kernel resolves `..` through symlinks breaking spksrc include paths), missing `convert`/`sponge` (added Pillow-based + POSIX shims under `tools/`), `/bin/sh` is dash on Debian/WSL but spksrc requires bash (forced `SHELL=/bin/bash`).

## Goal

Ship installable DSM 7 SPK package for Gitea on x64 + aarch64. Manual install via Package Center. Wizard for port + DB choice. Data persisted across upgrade and reinstall.

## Non-goals (MVP)

- DSM 6 support
- SynoCommunity submission (defer to v1.0)
- ARM v7 builds (defer until x64 + aarch64 stable)
- Auto-update via custom package source (defer to v1.0)
- Hyper Backup integration (defer; document workaround)

## Architecture

- Package name: `gitea-bin` (distinct from SynoCommunity `gitea`)
- Build: spksrc framework, no `cross/`, only `spk/gitea-bin/`. Per-arch URL via `ifeq` blocks. Custom `POST_STRIP_TARGET` downloads + stages binary.
- Runtime: spksrc `SERVICE_USER = auto` (auto-managed `sc-gitea-bin` user). `SVC_BACKGROUND=y` lets spksrc generate start-stop-status from `SERVICE_COMMAND`.
- Data: shared folder named via wizard (`SERVICE_WIZARD_SHARENAME`). spksrc creates folder + sets perms.
- Config: `${SYNOPKG_PKGVAR}/conf.ini` rendered from template on first install. `service_restore` hook preserves on upgrade.

## Acceptance criteria

- [x] x64 SPK builds locally (`gitea-bin_x64-7.1_1.22.3-1.spk`, ~66MB)
- [ ] x64 SPK installs cleanly on VirtualDSM 7.2
- [ ] First-run wizard collects HTTP port, SSH port, DB type
- [ ] Service starts, Gitea web UI reachable
- [ ] Stop/start cycle works without orphaned processes
- [ ] Upgrade preserves `app.ini` and data
- [ ] Uninstall preserves data dir
- [ ] aarch64 SPK builds and installs (test on hardware)
- [ ] CI matrix builds both arches on tag push, attaches SPK to GitHub Release
- [ ] All shell scripts pass `shellcheck`
- [ ] README documents install, data path, reverse proxy gotchas

## Open questions

- Hyper Backup integration via `conf/resource` data-share — confirm format works on DSM 7.2.
- Gitea SSH port 222 default vs document reuse of DSM sshd — pick one, document.
- Signing: self-signed GPG key vs unsigned — decide before first release.
- Upgrade migration: run `gitea migrate` blindly, or detect schema drift first?

## Test plan

See parent plan §8. Minimum before v0.1.0 tag: x64 install/upgrade/uninstall on VirtualDSM 7.2.

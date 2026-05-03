# Feature: SPK MVP

## Revision history

- 2026-05-03: Initial plan + scaffold.

## Goal

Ship installable DSM 7 SPK package for Gitea on x64 + aarch64. Manual install via Package Center. Wizard for port + DB choice. Data persisted across upgrade and reinstall.

## Non-goals (MVP)

- DSM 6 support
- SynoCommunity submission (defer to v1.0)
- ARM v7 builds (defer until x64 + aarch64 stable)
- Auto-update via custom package source (defer to v1.0)
- Hyper Backup integration (defer; document workaround)

## Architecture

- Build: spksrc submodule, override Go cross-compile to download upstream binary per arch
- Runtime: DSM 7 `run-as: package` (auto-managed user)
- Data: `${SYNOPKG_PKGDEST_VOL}/@appdata/gitea/`
- Config: `custom/conf/app.ini` rendered from template on first install, never touched on upgrade

## Acceptance criteria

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

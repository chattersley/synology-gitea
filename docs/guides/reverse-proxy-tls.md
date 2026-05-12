# Gitea behind DSM reverse proxy with TLS

Step-by-step guide for exposing Gitea on a Synology NAS via DSM's built-in reverse proxy with a Let's Encrypt certificate.

Replace `gitea.example.com` with your real domain. NAS LAN IP assumed `192.168.1.x`.

## Why reverse proxy

- DSM owns port 443 — Gitea's native TLS would conflict.
- DSM handles Let's Encrypt issuance and 90-day auto-renewal.
- Single cert management surface for all NAS services.

## 1. DNS

Point `gitea.example.com` A record at the NAS public IP, or CNAME to an existing DDNS hostname. Wait for propagation:

```bash
dig +short gitea.example.com
```

## 2. Router port forwarding

| External | Internal | Purpose |
|----------|----------|---------|
| TCP 80   | 192.168.1.x:80 | Let's Encrypt HTTP-01 challenge |
| TCP 443  | 192.168.1.x:443 | HTTPS |
| TCP 22   | 192.168.1.x:22 | Optional — only if SSH clones over WAN |

## 3. Issue Let's Encrypt cert

Control Panel → Security → Certificate → Add → **Add a new certificate** → **Get a certificate from Let's Encrypt**.

- Domain name: `gitea.example.com`
- Email: your email
- Subject Alternative Name: blank

DSM fetches the cert and auto-renews.

## 4. Create reverse proxy entry

Control Panel → Login Portal → Advanced → Reverse Proxy → Create.

**General tab**

- Description: `Gitea`
- Source: Protocol `HTTPS`, Hostname `gitea.example.com`, Port `443`, enable HSTS, enable HTTP/2
- Destination: Protocol `HTTP`, Hostname `localhost`, Port `3000`

**Custom Header tab**

Click **Create → WebSocket** to add the Upgrade/Connection headers (required for Gitea live features).

Then add:

| Header | Value |
|--------|-------|
| `X-Real-IP` | `$remote_addr` |
| `X-Forwarded-For` | `$proxy_add_x_forwarded_for` |
| `X-Forwarded-Proto` | `$scheme` |

**Advanced Settings**

- Max upload size: `1024` MB (or higher) — large Git pushes/LFS objects.

Save.

## 5. Bind cert to hostname

Control Panel → Security → Certificate → **Settings** → find `gitea.example.com` row → assign the Let's Encrypt cert from step 3 → OK.

DSM defaults to its wildcard/system cert otherwise — explicit binding required.

## 6. Edit Gitea config

SSH into NAS:

```bash
ssh admin@192.168.1.x
sudo vi /var/packages/gitea-bin/var/gitea/custom/conf/app.ini
```

Set `[server]` section:

```ini
[server]
PROTOCOL          = http
DOMAIN            = gitea.example.com
ROOT_URL          = https://gitea.example.com/
HTTP_ADDR         = 127.0.0.1
HTTP_PORT         = 3000
SSH_DOMAIN        = gitea.example.com
DISABLE_SSH       = true
START_SSH_SERVER  = false
LFS_START_SERVER  = true
OFFLINE_MODE      = false
```

Key points:

- `HTTP_ADDR = 127.0.0.1` — only the DSM proxy reaches Gitea. Blocks direct `:3000` access from LAN.
- `START_SSH_SERVER = false` — avoids port 22 conflict with DSM SSH (prior crash-loop cause).
- `DISABLE_SSH = true` — HTTPS clones only with personal access tokens. Simpler than wiring host SSH for git.

If you really need SSH clones, leave `DISABLE_SSH = false` and set `SSH_PORT` to a non-22 value, then forward that port and configure host-side `git` user with `authorized_keys` shim. Out of scope here.

## 7. Restart Gitea

```bash
sudo synopkg restart gitea-bin
sudo synopkg status gitea-bin
```

Verify listen socket:

```bash
sudo netstat -tlnp | grep 3000
# expect: 127.0.0.1:3000   LISTEN
```

## 8. Verify

```bash
curl -I https://gitea.example.com/
# expect: HTTP/2 200, valid cert chain
```

Browser test: `https://gitea.example.com/` — login works, no cert warning.

## 9. Update existing remotes

On dev machines:

```bash
git remote set-url origin https://gitea.example.com/user/repo.git
```

Generate a personal access token in Gitea (Settings → Applications → Generate New Token) and use it as the password on first push.

## Rollback

If broken:

1. Revert `HTTP_ADDR` to `0.0.0.0` in `app.ini`.
2. Disable the reverse proxy entry in DSM.
3. `sudo synopkg restart gitea-bin`.

Direct LAN access on `http://192.168.1.x:3000` returns.

## Common gotchas

- **Cert not applied** — step 5 binding skipped; DSM serves wildcard cert and browser warns on hostname mismatch.
- **WebSocket failures** (live activity feed, web terminal) — Custom Header → WebSocket preset not added in step 4.
- **Large push fails with 413** — reverse proxy max upload size too low; bump in Advanced Settings.
- **Git clone redirects to wrong host** — `ROOT_URL` mismatch in `app.ini`. Must match the public HTTPS URL exactly, trailing slash included.
- **Crash loop after restart** — `START_SSH_SERVER = true` with port 22 already in use by DSM.

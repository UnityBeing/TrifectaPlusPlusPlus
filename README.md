# Trifecta+++

Multi-layer encrypted exit pipe. Post-quantum wrapped. Zero open ports.

## Architecture

PC → WARP TUN (PQ) → Clash 7890 → SSH 1080 → CF Tunnel → VPS Slough → MB Zurich → Internet


WARP is the sole TUN adapter. Post-quantum key exchange wraps the entire pipe.
MB VPN on PC: disabled. MB VPN on VPS: active (exit hop only).

## Layers

| # | Layer | Cipher | PQ? | Purpose |
|---|---|---|---|---|
| 1 | WARP TUN (PC → Cloudflare edge) | X25519MLKEM768 + ChaCha20-Poly1305 | ✅ | PQ envelope. Kill switch. |
| 2 | Clash Verge (app-level proxy) | — | — | Routing. MATCH→PROXY. |
| 3 | SSH tunnel (-D 1080) | ECDHE + AES | ❌ | SOCKS5 to VPS. |
| 4 | Cloudflare Tunnel (TLS 1.3) | ECDHE | ❌ | Port 22 dark. 4 edges. |
| 5 | MB VPN (VPS → Internet) | ChaCha20-Poly1305 (WireGuard) | ❌ | Zurich exit. Diskless. |

## Status

**TEST PHASE** (11 Dec 2026). 48–72h stability window.

### Leak test (11 Dec)

| Check | Result |
|---|---|
| IPv4 | 85.155.182.248 — Zurich, HostHatch |
| IPv6 | 2a0e:dc0:6:3d87:85:155:182:248 — Zurich, HostHatch |
| DNS ×4 | Cloudflare, all Zurich |
| WebRTC | Silent |
| PT / MEO | Zero |

## VPS

| Item | Value |
|---|---|
| Provider | Oracle Cloud (Always Free A1) |
| Location | Slough, UK |
| OS | Ubuntu 26.04.1 LTS |
| Kernel | 7.0.0-1017-oracle |
| Open ports | ZERO |
| UFW | Deny in. ICMP blocked. |
| Fail2ban | Active |
| Billing | PAYG. €1 budget alert. |

## Pipe Self-Heal

| End | Mechanism | Gap |
|---|---|---|
| PC (SSH) | Bat file loop (`C:\trifecta.bat`) | 5s |
| VPS (cloudflared) | systemd `Restart=always` | 5s |
| VPS (mbvpn) | Cron watchdog (`*/5 * * * *`) | 5min |
| PC (WARP) | WARP service auto-reconnect | N/A |

## Corp Blindness

| Corp | Sees | Can't see |
|---|---|---|
| Cloudflare (WARP + Tunnel) | PQ-encrypted packets to own edge | Pipe payload, browsing, origin |
| Oracle (VPS) | Packet sizes, timing | Content (SSH + MB encrypt) |
| Malwarebytes (Zurich) | Encrypted traffic from VPS IP | Content, PT origin |
| Destination servers | Traffic from Zurich IP | PT IP, VPS IP, MEO |

## PC Requirements

- Windows 10 IoT Enterprise LTSC 2021 (21H2)
- WARP: Traffic and DNS UDP mode (PQ active)
- Clash Verge: mixed-port 7890, SOCKS5 1080
- SSH key: Ed25519, stored encrypted (RAR AES-256)
- cloudflared.exe: ProxyCommand in `~/.ssh/config`

## VPS Requirements

- cloudflared (systemd, 4 connections)
- MB VPN Linux client (Homebrew, v0.2.1+)
- UFW deny-in
- Fail2ban
- DNS: 1.1.1.1 (immutable, `chattr +i`)

## Kill Switch

WARP TUN has a built-in kill switch. If the tunnel drops, the PC goes offline.
No fallback. No PT IP. No MEO. Full stop.

## Backup

`vps-backup-03nov.tar.gz` (95KB) → local drives. 30-min rebuild if instance dies.

## History

| Date | Change |
|---|---|
| Oct 2026 | Original Trifecta (WARP + Clash + SSH + CF Tunnel + MB Zurich) |
| 28 Nov 2026 | Trifecta+++ (MB TUN front, WARP removed) |
| 28 Nov 2026 | THE WORKAROUND (WARP DNS-only, MB VPN sole TUN) |
| 11 Dec 2026 | PQ Wrap (WARP TUN as PQ envelope, pipe inside) |

## Rules

1. One TUN adapter. No exceptions.
2. No VBS. No WinSW. No services. No hidden magic.
3. One bat file. One window. One job.
4. Zero open ports on VPS. Always.
5. Leak test every session: ipleak.net → Zurich, Cloudflare DNS, zero PT.

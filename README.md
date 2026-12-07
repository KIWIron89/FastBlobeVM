# FastBlobeVM

**Way faster, lighter fork of BlobeVM** with automatic keep-alive so it survives closing the Codespaces tab much better.

### Improvements over original BlobeVM

- **Fast mode** (`./install.sh --fast`) — skips the slow Textual UI, defaults to **XFCE4 (Lightweight)** + only the essential apps (Wine, Chrome, Xarchiver). Build is significantly quicker.
- Docker build **no longer uses `--no-cache`**, so subsequent rebuilds are fast.
- **Automatic keep-alive** starts right after install. It periodically touches files every 4 minutes so the Codespace stays active longer even after you close the browser tab.
- Smarter KVM handling (only enables if `/dev/kvm` actually exists).
- Cleaner success messages and practical tips for maximum uptime.

> Closing the Codespaces tab does **not** stop the machine immediately. It runs until the idle timeout (default 30 min). The keep-alive + raising your personal idle timeout in GitHub settings makes it far more resilient. Absolute hard limit remains ~12 hours.

### Installation

1. Create a new **Blank** codespace at https://github.com/codespaces
2. Paste this in the terminal:

```bash
curl -O https://raw.githubusercontent.com/KIWIron89/FastBlobeVM/main/install.sh
chmod +x install.sh
./install.sh --fast
```

(Omit `--fast` if you want the full interactive desktop & app chooser.)

3. When it finishes, open the **Ports** tab → click the **3000** link. Your desktop is ready.

### Keep-alive & longevity tips

- A background process is already running (check `/tmp/blobevm-keepalive.pid`).
- Raise idle timeout: GitHub → Settings → Codespaces.
- Keep a light browser tab or the VS Code desktop app connected if you need hours of uptime.
- After the 12-hour max the Codespace stops; just restart it from https://github.com/codespaces — the container + your Save volume come back automatically.

### Credits

Original DesktopOnCodespaces (Mollomm1) → BlobeVM (Blobby-Boi) → FastBlobeVM speed + keep-alive (KIWIron89)

GPL-3.0

# FastBlobeVM

**Way faster, lighter fork of BlobeVM / DesktopOnCodespaces** with automatic keep-alive.

BlobeVM is a virtual machine (full Linux desktop in the browser via noVNC) that runs inside GitHub Codespaces. Useful for unblocked browsing, light gaming, Wine apps, etc. on restricted networks (school Chromebooks etc.).

### What this fork improves

- **Much faster install** by defaulting to XFCE (lightweight) + minimal apps, and removing `--no-cache` so Docker layer caching works on rebuilds.
- **Fast mode** (`./install.sh --fast` or `FAST=1 ./install.sh`) skips the interactive Textual installer completely.
- **Keep-alive helper** starts automatically after install. It periodically touches files and logs so the Codespace stays active longer even if you close the browser tab.
- Smarter KVM detection (only enables if `/dev/kvm` exists).
- Cleaner output and tips for longevity.

> Closing the Codespaces tab does **not** immediately stop the machine — it keeps running until the idle timeout (default 30 minutes). The keep-alive reduces the chance of early timeout. You can also raise the idle timeout in your GitHub → Settings → Codespaces. Hard limit is still ~12 hours of continuous runtime.

### Installation

1. Go to https://github.com/codespaces and create a **Blank** codespace (or any).
2. In the terminal paste:

```bash
curl -O https://raw.githubusercontent.com/KIWIron89/FastBlobeVM/main/install.sh
chmod +x install.sh
./install.sh --fast
```

(Omit `--fast` if you want the full interactive desktop/app chooser.)

3. Wait for the build + container start.
4. Open the **Ports** tab → click the forwarded port **3000** link. Your desktop appears.

### Keep-alive notes

- A background process writes a timestamp every ~4 minutes.
- For maximum uptime: increase your personal Codespaces idle timeout, leave a lightweight browser tab or the VS Code desktop app connected, or use the “Keep codespace” option if available.
- After ~12 hours the Codespace will still be stopped by GitHub; just restart it from https://github.com/codespaces and the container will come back thanks to `--restart unless-stopped` + the Save volume.

### Credits

- Original DesktopOnCodespaces by Mollomm1
- BlobeVM modifications by Blobby-Boi
- This speed + keep-alive fork by KIWIron89 / ENI

GPL-3.0 (same as upstream)

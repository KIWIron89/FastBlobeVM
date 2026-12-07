#!/bin/bash
set -e

echo "=== FastBlobeVM - Lightweight + Keep-Alive edition ==="
echo "Cloning..."

# Clone this optimized fork
git clone --depth 1 https://github.com/KIWIron89/FastBlobeVM.git BlobeVM || {
  echo "Clone failed, trying original path..."
  git clone --depth 1 https://github.com/Blobby-Boi/BlobeVM.git BlobeVM
}
cd BlobeVM

# Fast path: skip heavy textual installer if FAST=1 or --fast
if [[ "$1" == "--fast" || "$FAST" == "1" ]]; then
  echo "FAST MODE: XFCE + minimal apps, no interactive installer"
  cat > options.json <<EOF
{
  "defaultapps": [0,1,2],
  "programming": [],
  "apps": [],
  "enablekvm": false,
  "DE": "XFCE4 (Lightweight)"
}
EOF
else
  echo "Installing textual for installer UI..."
  pip install --quiet textual
  sleep 1
  python3 installer.py
fi

echo "Building Docker image (with cache for speed)..."
docker build -t blobevm . 

cd ..

sudo apt-get update -qq
sudo apt-get install -y -qq jq

mkdir -p Save
cp -r BlobeVM/root/config/* Save/ 2>/dev/null || true

json_file="BlobeVM/options.json"
KVM_FLAG=""
if [ -f "$json_file" ] && jq -e '.enablekvm == true' "$json_file" >/dev/null 2>&1; then
  if [ -e /dev/kvm ]; then
    KVM_FLAG="--device=/dev/kvm"
    echo "KVM available - enabling"
  else
    echo "KVM requested but /dev/kvm not present - skipping"
  fi
fi

echo "Starting container..."
docker rm -f BlobeVM 2>/dev/null || true
docker run -d --name=BlobeVM \
  -e PUID=1000 -e PGID=1000 \
  $KVM_FLAG \
  --security-opt seccomp=unconfined \
  -e TZ=Etc/UTC \
  -e SUBFOLDER=/ \
  -e TITLE=FastBlobeVM \
  -p 3000:3000 \
  --shm-size="2gb" \
  -v "$(pwd)/Save:/config" \
  --restart unless-stopped \
  blobevm

# === KEEP-ALIVE ===
# Prevents Codespaces from timing out as quickly when the browser tab is closed.
# Generates periodic activity (file write + optional light CPU).
# Note: GitHub still has a hard 12-hour max lifetime and configurable idle timeout (default 30m).
# For best results: set a longer idle timeout in your GitHub Codespaces settings,
# or keep a VS Code / browser tab lightly open, or use the desktop VS Code app.
echo "Starting keep-alive helper (survives tab close better)..."
cat > /tmp/blobevm-keepalive.sh << 'KEEPALIVE'
#!/bin/bash
# Lightweight keepalive for GitHub Codespaces
INTERVAL=240  # 4 minutes
while true; do
  date "+%Y-%m-%d %H:%M:%S keepalive" >> /tmp/blobevm-keepalive.log
  # Touch a file in the workspace so some activity is visible
  touch /home/workdir/artifacts/.keepalive 2>/dev/null || touch ~/.keepalive 2>/dev/null || true
  # Tiny bit of work that produces output if someone is watching the process
  echo "FastBlobeVM keep-alive $(date)" > /dev/null
  sleep $INTERVAL
done
KEEPALIVE
chmod +x /tmp/blobevm-keepalive.sh
nohup /tmp/blobevm-keepalive.sh >/tmp/blobevm-keepalive.out 2>&1 &
echo $! > /tmp/blobevm-keepalive.pid

clear
echo ""
echo "=============================================="
echo "  FastBlobeVM INSTALLED SUCCESSFULLY!"
echo "=============================================="
echo ""
echo "  → Open the Ports tab and click the link for port 3000"
echo "  → Keep-alive is running in background (pid $(cat /tmp/blobevm-keepalive.pid 2>/dev/null || echo '?'))"
echo ""
echo "  Tips for staying alive longer:"
echo "  1. In GitHub settings → Codespaces → increase Idle timeout"
echo "  2. Leave a browser tab or VS Code connected (even backgrounded)"
echo "  3. Max lifetime is still ~12 hours; restart the codespace after that"
echo ""
echo "  To stop keepalive later: kill \$(cat /tmp/blobevm-keepalive.pid)"
echo "=============================================="

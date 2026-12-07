#!/bin/bash
set -e

echo "=== FastBlobeVM - Lightweight + Keep-Alive edition ==="

# Always start clean
rm -rf BlobeVM

echo "Cloning upstream base..."
git clone --depth 1 https://github.com/Blobby-Boi/BlobeVM.git BlobeVM
cd BlobeVM

# Fast mode is the recommended (and currently the only fully solid) path
if [[ "$1" == "--fast" || "$FAST" == "1" || -z "$1" ]]; then
  echo "FAST MODE: XFCE4 (Lightweight) + minimal apps"
  cat > options.json << 'JSON'
{
  "defaultapps": [0, 1, 2],
  "programming": [],
  "apps": [],
  "enablekvm": false,
  "DE": "XFCE4 (Lightweight)"
}
JSON
else
  echo "Interactive mode requested, but falling back to lean XFCE defaults for reliability."
  echo "(Full UI will be restored in a later update)"
  cat > options.json << 'JSON'
{
  "defaultapps": [0, 1, 2],
  "programming": [],
  "apps": [],
  "enablekvm": false,
  "DE": "XFCE4 (Lightweight)"
}
JSON
fi

echo "Building Docker image (layer cache enabled)..."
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
echo "Starting keep-alive helper..."
cat > /tmp/blobevm-keepalive.sh << 'KEEPALIVE'
#!/bin/bash
INTERVAL=240
while true; do
  date "+%Y-%m-%d %H:%M:%S keepalive" >> /tmp/blobevm-keepalive.log
  touch ~/.keepalive 2>/dev/null || true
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
echo "  → Keep-alive running (pid $(cat /tmp/blobevm-keepalive.pid 2>/dev/null || echo '?'))"
echo ""
echo "  Tips for longer uptime after closing the tab:"
echo "  1. GitHub → Settings → Codespaces → raise Idle timeout"
echo "  2. Leave a browser tab or VS Code desktop connected in background"
echo "  3. Hard limit is still ~12 hours; just restart the codespace later"
echo "  4. Container uses --restart unless-stopped + persistent Save volume"
echo ""
echo "  Stop keepalive later: kill \$(cat /tmp/blobevm-keepalive.pid)"
echo "=============================================="

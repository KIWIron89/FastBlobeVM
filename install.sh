#!/bin/bash
set -e

echo "=== FastBlobeVM - Lightweight + Keep-Alive edition ==="
echo "Cloning upstream for base files + applying FastBlobeVM speed + keep-alive..."

# Use upstream for the heavy root/ and Dockerfile base, this fork for the smart install
git clone --depth 1 https://github.com/Blobby-Boi/BlobeVM.git BlobeVM
cd BlobeVM

# Fast path: skip heavy textual installer if FAST=1 or --fast
if [[ "$1" == "--fast" || "$FAST" == "1" ]]; then
  echo "FAST MODE: XFCE + minimal apps, no interactive installer"
  cat > options.json <<JSON
{
  "defaultapps": [0,1,2],
  "programming": [],
  "apps": [],
  "enablekvm": false,
  "DE": "XFCE4 (Lightweight)"
}
JSON
else
  echo "Installing textual for installer UI..."
  pip install --quiet textual
  sleep 1
  # Use a patched installer that defaults to XFCE
  python3 -c '
from textual.app import App, ComposeResult
from textual.screen import Screen
from textual.containers import Horizontal, Vertical
from textual.widgets import Header, SelectionList, Label, Button, Markdown, Select
def savejson(j):
    open("options.json","w").write(str(j).replace("\'","\"").replace("True","true").replace("False","false"))
Head="""# FastBlobeVM Installer\n\n> Faster + keep-alive edition of BlobeVM"""
LINES = ["KDE Plasma (Heavy)", "XFCE4 (Lightweight)", "I3 (Very Lightweight)", "GNOME 42 (Very Heavy)", "Cinnamon", "LXQT"]
class InstallScreen(Screen):
    def compose(self):
        yield Header()
        yield Markdown("# Choose options")
        yield Horizontal(
            Vertical(Label("Default Apps"), SelectionList(("Wine",0,True),("Chrome",1,True),("Xarchiver",2,True),("Discord",3,True),("Steam",4,True),("Minecraft",5,True), id="defaultapps")),
            Vertical(Label("Programming"), SelectionList(("OpenJDK 8",0),("OpenJDK 17",1),("VSCodium",2), id="programming")),
            Vertical(Label("Apps"), SelectionList(("VLC",0),("LibreOffice",1),("Synaptic",2),("AQemu",3),("TLauncher",4), id="apps")),
        )
        yield Horizontal(Label("Desktop:"), Select(id="de", value="XFCE4 (Lightweight)", options=((l,l) for l in LINES)))
        yield Horizontal(Button.error("Back", id="back"), Button.warning("Install NOW", id="in"))
    def on_button_pressed(self, event):
        if event.button.id == "in":
            data = {"defaultapps": self.query_one("#defaultapps").selected, "programming": self.query_one("#programming").selected, "apps": self.query_one("#apps").selected, "enablekvm": False, "DE": self.query_one("#de").value}
            savejson(data)
            self.app.exit()
class InstallApp(App):
    def compose(self):
        yield Header()
        yield Markdown(Head)
        yield Button.success("Install", id="install")
    def on_button_pressed(self, event):
        if event.button.id == "install":
            self.push_screen(InstallScreen())
if __name__ == "__main__":
    InstallApp().run()
'
fi

echo "Building Docker image (cache enabled for speed)..."
# Remove --no-cache for faster rebuilds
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
echo "Starting keep-alive helper (helps survive tab close)..."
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
echo "  → Keep-alive is running in background (pid $(cat /tmp/blobevm-keepalive.pid 2>/dev/null || echo '?'))"
echo ""
echo "  Tips for staying alive longer after closing the tab:"
echo "  1. GitHub Settings → Codespaces → raise Idle timeout (max depends on plan)"
echo "  2. Leave a browser tab or VS Code desktop app connected in background"
echo "  3. Hard max is still ~12 hours; just restart the codespace afterwards"
echo "  4. The Docker container uses --restart unless-stopped + persistent Save volume"
echo ""
echo "  To stop keepalive: kill \$(cat /tmp/blobevm-keepalive.pid)"
echo "=============================================="

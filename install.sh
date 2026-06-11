#!/bin/bash
# NoLock Installer
# Creates NoLock.app and adds it to the Dock

set -e

APP_PATH="/Applications/NoLock.app"

echo "Installing NoLock..."

# Create app bundle structure
mkdir -p "$APP_PATH/Contents/MacOS"
mkdir -p "$APP_PATH/Contents/Resources"

# Write the executable
cat > "$APP_PATH/Contents/MacOS/NoLock" << 'SCRIPT'
#!/bin/bash
# NoLock - Toggle caffeinate to prevent screen lock

PIDFILE="/tmp/nosleep.pid"

if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    # Already running - stop it
    kill "$(cat "$PIDFILE")"
    rm -f "$PIDFILE"
    osascript -e 'display notification "Lock prevention DISABLED" with title "NoLock" subtitle "Screen may now lock normally"'
else
    # Not running - start it
    /usr/bin/caffeinate -d -i -s &
    echo $! > "$PIDFILE"
    osascript -e 'display notification "Lock prevention ENABLED" with title "NoLock" subtitle "Screen will stay awake"'
fi
SCRIPT

chmod +x "$APP_PATH/Contents/MacOS/NoLock"

# Write Info.plist
cat > "$APP_PATH/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>NoLock</string>
    <key>CFBundleIdentifier</key>
    <string>com.user.nolock</string>
    <key>CFBundleName</key>
    <string>NoLock</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSUIElement</key>
    <true/>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
</dict>
</plist>
PLIST

# Generate app icon (brown circle)
python3 - << 'ICONSCRIPT'
import struct, zlib, os, subprocess

def create_png(size, filename):
    w = h = size
    raw = b''
    for y in range(h):
        row = b'\x00'
        for x in range(w):
            cx, cy = w // 2, h // 2
            r = min(w, h) // 2 - 2
            dx, dy = x - cx, y - cy
            dist_sq = dx * dx + dy * dy
            if dist_sq <= r * r:
                # Coffee brown gradient
                factor = 1.0 - (dist_sq / (r * r)) * 0.3
                row += bytes([int(101 * factor), int(67 * factor), int(33 * factor), 255])
            else:
                row += bytes([0, 0, 0, 0])
        raw += row
    
    def chunk(tag, data):
        c = tag + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)
    
    header = struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)
    png = b'\x89PNG\r\n\x1a\n'
    png += chunk(b'IHDR', header)
    png += chunk(b'IDAT', zlib.compress(raw))
    png += chunk(b'IEND', b'')
    
    with open(filename, 'wb') as f:
        f.write(png)

iconset = '/tmp/NoLock.iconset'
os.makedirs(iconset, exist_ok=True)

sizes = [16, 32, 64, 128, 256, 512]
for size in sizes:
    create_png(size, f'{iconset}/icon_{size}x{size}.png')
    create_png(size * 2, f'{iconset}/icon_{size}x{size}@2x.png')

subprocess.run(['iconutil', '-c', 'icns', iconset, '-o', '/Applications/NoLock.app/Contents/Resources/AppIcon.icns'], check=True)
ICONSCRIPT

# Add to Dock
defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file:///Applications/NoLock.app/</string><key>_CFURLStringType</key><integer>15</integer></dict><key>file-label</key><string>NoLock</string><key>file-type</key><integer>41</integer></dict><key>tile-type</key><string>file-tile</string></dict>"

# Restart Dock to apply
killall Dock

echo ""
echo "✓ NoLock installed to /Applications/NoLock.app"
echo "✓ Added to your Dock"
echo ""
echo "Usage: Click the NoLock icon in your Dock to toggle screen lock prevention."
echo "       Click once = ON (screen won't lock)"
echo "       Click again = OFF (normal lock behavior)"

#!/bin/bash
# NoLock Uninstaller

set -e

echo "Uninstalling NoLock..."

# Kill caffeinate if running
if [ -f /tmp/nosleep.pid ]; then
    kill "$(cat /tmp/nosleep.pid)" 2>/dev/null || true
    rm -f /tmp/nosleep.pid
fi

# Remove app
rm -rf /Applications/NoLock.app

# Remove from Dock
# Read current dock apps, filter out NoLock, rewrite
python3 - << 'EOF'
import subprocess, plistlib

result = subprocess.run(
    ['defaults', 'read', 'com.apple.dock', 'persistent-apps'],
    capture_output=True, text=True
)

# Use plutil to get proper plist
result = subprocess.run(
    ['defaults', 'export', 'com.apple.dock', '-'],
    capture_output=True
)

dock = plistlib.loads(result.stdout)
apps = dock.get('persistent-apps', [])
filtered = [app for app in apps if app.get('tile-data', {}).get('file-label', '') != 'NoLock']
dock['persistent-apps'] = filtered

plist_bytes = plistlib.dumps(dock, fmt=plistlib.FMT_XML)
subprocess.run(['defaults', 'import', 'com.apple.dock', '-'], input=plist_bytes, check=True)
EOF

# Restart Dock
killall Dock

echo ""
echo "✓ NoLock uninstalled"
echo "✓ Removed from Dock"

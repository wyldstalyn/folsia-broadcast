#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${FOLSIA_BUILD_DIR:-$PWD/build}"
mkdir -p "$OUT/fOlsia Broadcast.saver/Contents/"{MacOS,Resources} "$OUT/fOlsia Broadcast Preview.app/Contents/"{MacOS,Resources}
SDK="$(xcrun --sdk macosx --show-sdk-path)"
# Local host architecture; no signing credentials or Apple subscription required.
xcrun swiftc -sdk "$SDK" -emit-library -module-name FolsiaBroadcast macos/BroadcastSaver.swift -framework AppKit -framework ScreenSaver -o "$OUT/fOlsia Broadcast.saver/Contents/MacOS/FolsiaBroadcast"
cp macos/Preview.swift "$OUT/main.swift"
xcrun swiftc -sdk "$SDK" macos/BroadcastSaver.swift "$OUT/main.swift" -framework AppKit -framework ScreenSaver -o "$OUT/fOlsia Broadcast Preview.app/Contents/MacOS/FolsiaBroadcastPreview"
python3 - "$OUT" <<'PY'
import plistlib,sys,pathlib,shutil
out=pathlib.Path(sys.argv[1])
for name,exe,kind in [('fOlsia Broadcast.saver','FolsiaBroadcast','BNDL'),('fOlsia Broadcast Preview.app','FolsiaBroadcastPreview','APPL')]:
 p=out/name/'Contents'
 info={'CFBundleIdentifier':'ai.obliqueresearch.folsia.broadcast'+('.preview' if kind=='APPL' else '.saver'),'CFBundleName':name.split('.')[0],'CFBundleExecutable':exe,'CFBundlePackageType':kind,'CFBundleVersion':'1','CFBundleShortVersionString':'0.1.0','NSPrincipalClass':'FolsiaScreenSaverView' if kind=='BNDL' else 'NSApplication','NSHighResolutionCapable':True}
 (p/'Info.plist').write_bytes(plistlib.dumps(info))
 shutil.copy('contract/demo.snapshot.json',p/'Resources/demo.snapshot.json')
PY
xattr -cr "$OUT/fOlsia Broadcast.saver" "$OUT/fOlsia Broadcast Preview.app"
codesign --force --sign - "$OUT/fOlsia Broadcast.saver"
codesign --force --sign - "$OUT/fOlsia Broadcast Preview.app"
echo "Built screensaver and preview in $OUT"

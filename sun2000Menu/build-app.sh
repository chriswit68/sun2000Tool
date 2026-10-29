#!/bin/sh
set -eu

APP_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPOSITORY_ROOT=$(CDPATH= cd -- "$APP_DIR/.." && pwd)
APP_PATH=${1:-"$REPOSITORY_ROOT/build/sun2000Menu.app"}
CONTENTS_PATH="$APP_PATH/Contents"

swift build --package-path "$APP_DIR" --configuration release

mkdir -p "$CONTENTS_PATH/MacOS" "$CONTENTS_PATH/Resources"
cp "$APP_DIR/.build/release/sun2000Menu" "$CONTENTS_PATH/MacOS/sun2000Menu"
cp "$APP_DIR/Resources/Info.plist" "$CONTENTS_PATH/Info.plist"

if [ -f "$APP_DIR/Resources/AppIcon.icns" ]; then
    cp "$APP_DIR/Resources/AppIcon.icns" "$CONTENTS_PATH/Resources/AppIcon.icns"
else
    sh "$APP_DIR/Tools/make-app-icon.sh"
    cp "$APP_DIR/Resources/AppIcon.icns" "$CONTENTS_PATH/Resources/AppIcon.icns"
fi

plutil -lint "$CONTENTS_PATH/Info.plist" > /dev/null
codesign --force --sign - "$APP_PATH"
codesign --verify --strict "$APP_PATH"

printf 'App erstellt und signiert: %s\n' "$APP_PATH"

#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
RESOURCE_DIR=$(CDPATH= cd -- "$SCRIPT_DIR/../Resources" && pwd)

swift "$SCRIPT_DIR/make-app-icon.swift" "$RESOURCE_DIR"
iconutil -c icns "$RESOURCE_DIR/AppIcon.iconset" -o "$RESOURCE_DIR/AppIcon.icns"

printf 'Icon erstellt: %s\n' "$RESOURCE_DIR/AppIcon.icns"

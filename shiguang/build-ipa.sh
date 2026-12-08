#!/usr/bin/env bash
# 拾光音乐 iOS：在 GitHub macOS runner 上编译未签名 ipa
# 由 .github/workflows/shiguang.yml 调用，工作目录 = 仓库根
set -euo pipefail

ROOT="$(pwd)"
SRC="$ROOT/_src"
OUT="$ROOT/build"

rm -rf "$SRC"
mkdir -p "$SRC"
unzip -oq "$ROOT/shiguang/shiguang-ios-source.zip" -d "$SRC"

APP_DIR="$SRC/shiguang-music-ios"
cd "$APP_DIR"

echo "==> npm install"
npm install --no-audit --no-fund

echo "==> cap sync ios"
npx cap sync ios

echo "==> pod install"
cd ios/App
pod install

echo "==> xcodebuild archive (unsigned)"
xcodebuild archive \
  -workspace App.xcworkspace \
  -scheme App \
  -configuration Release \
  -sdk iphoneos \
  -destination "generic/platform=iOS" \
  -archivePath "$OUT/App.xcarchive" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  ENABLE_BITCODE=NO

echo "==> package ipa"
mkdir -p "$OUT/ipa/Payload"
cp -R "$OUT/App.xcarchive/Products/Applications/App.app" "$OUT/ipa/Payload/"
cd "$OUT/ipa"
zip -qry ShiguangMusic-unsigned.ipa Payload
ls -lh ShiguangMusic-unsigned.ipa

echo "==> done"

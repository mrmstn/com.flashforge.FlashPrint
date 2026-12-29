#!/bin/sh
# Sign the OSTree repo and assemble the static site that serves it.
# Usage: pages/build-site.sh <repo> <site dir> <public URL>
# The private key has to be in the GnuPG keyring already.
set -eu

repo=$1
site=$2
url=$3
app=com.flashforge.FlashPrint
dir=$(dirname "$0")
key=$(gpg --batch --with-colons --show-keys "$dir/signing-key.gpg" | awk -F: '/^fpr/ { print $10; exit }')
key_data=$(base64 -w0 "$dir/signing-key.gpg")

flatpak build-sign --gpg-sign="$key" "$repo" "$app" stable
flatpak build-update-repo --gpg-sign="$key" --generate-static-deltas --prune \
    --title="FlashPrint (unofficial)" --default-branch=stable "$repo"

mkdir -p "$site"
cp -r "$repo" "$site/repo"
sed "s|@URL@|$url|g" "$dir/index.html" > "$site/index.html"

cat > "$site/flashprint.flatpakrepo" <<EOF
[Flatpak Repo]
Title=FlashPrint (unofficial)
Comment=Unofficial FlashPrint package with a fix for the printer search crash
Homepage=$url
Url=$url/repo/
DefaultBranch=stable
GPGKey=$key_data
EOF

cat > "$site/flashprint.flatpakref" <<EOF
[Flatpak Ref]
Name=$app
Branch=stable
Title=FlashPrint (unofficial)
IsRuntime=false
Url=$url/repo/
SuggestRemoteName=flashprint
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
GPGKey=$key_data
EOF

#!/bin/bash

# ==========================================
# Nessus Installer (Smart Version)
# ==========================================

# 1. Ask user for the version (Matches what you see on the website)
echo -n "Enter the Nessus Version (e.g., 10.11.1): "
read VERSION

if [ -z "$VERSION" ]; then
    echo "Error: You must enter a version number."
    exit 1
fi

# 2. Set the correct filename for Kali (Debian)
# Note: Tenable uses 'debian10_amd64.deb' as the standard naming for modern Debian/Kali
FILENAME="Nessus-${VERSION}-debian10_amd64.deb"
URL="https://www.tenable.com/downloads/api/v2/pages/nessus/files/${FILENAME}"

echo "----------------------------------------------------"
echo "Targeting: $FILENAME"
echo "----------------------------------------------------"

# 3. Download
echo "[*] Downloading..."
curl --request GET \
  --url "$URL" \
  --output "$FILENAME" \
  --progress-bar

# 4. SAFETY CHECK: Verify the file is actually a Debian package
# If the version is wrong, Tenable sends a tiny HTML file instead of the binary.
FILE_TYPE=$(file -b "$FILENAME")

if [[ "$FILE_TYPE" == *"HTML"* ]] || [[ "$FILE_TYPE" == *"ASCII"* ]]; then
    echo ""
    echo -e "\033[1;31m[!] CRITICAL ERROR: Download failed.\033[0m"
    echo "    The file downloaded is an HTML error page, not the installer."
    echo "    Cause: The version '$VERSION' likely does not exist on the server."
    echo "    Action: Check https://www.tenable.com/downloads/nessus for the exact version number."
    rm "$FILENAME"
    exit 1
else
    echo -e "\033[1;32m[+] File looks valid ($FILE_TYPE). Proceeding...\033[0m"
fi

# 5. Install
echo "[*] Installing..."
sudo dpkg -i "$FILENAME"

# 6. Start Service
echo "[*] Starting Service..."
sudo systemctl start nessusd.service
sudo systemctl enable nessusd.service

echo ""
echo "=========================================="
echo "DONE! Go to https://kali:8834 to configure"
echo "=========================================="

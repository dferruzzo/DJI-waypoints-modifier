#!/bin/sh

set -e

echo "=== DJI KMZ Waypoint Straight-Line Modifier ==="

# 1. Look for a KMZ file
KMZ_FILE=$(ls *.kmz 2>/dev/null | head -n 1)

if [ -z "$KMZ_FILE" ]; then
    echo "Error: No .kmz file found in the current directory."
    exit 1
fi

# Check if there is more than one KMZ
KMZ_COUNT=$(ls *.kmz 2>/dev/null | wc -l | tr -d ' ')
if [ "$KMZ_COUNT" -gt 1 ]; then
    echo "Error: More than one .kmz file found. Please keep only one."
    exit 1
fi

echo "Found KMZ file: $KMZ_FILE"
printf "Do you want to process this file? [y/N]: "
read ANSWER

case "$ANSWER" in
    y|Y) ;;
    *)
        echo "Aborted by user."
        exit 0
        ;;
esac

# 2. Rename KMZ to ZIP and unzip
BASE_NAME=$(basename "$KMZ_FILE" .kmz)
ZIP_FILE="$BASE_NAME.zip"

echo "Renaming $KMZ_FILE -> $ZIP_FILE"
mv "$KMZ_FILE" "$ZIP_FILE"

echo "Unzipping..."
unzip -q "$ZIP_FILE"

UNZIP_DIR="wpmz"

echo "Unzipped directory: $UNZIP_DIR"

if [ -d "$UNZIP_DIR" ]; then
    echo "Folder $UNZIP_DIR OK"
else
    echo "Folder $UNZIP_DIR does not exist"
    exit 1
fi

# 3. Look for the WPML file
WPML_FILE=$(find "$UNZIP_DIR" -name "*.wpml" | head -n 1)

if [ -z "$WPML_FILE" ]; then
    echo "Error: waylines.wpml file not found."
    exit 1
fi

echo "Found WPML file: $WPML_FILE"

# 4. Modify the WPML file
echo "Modifying waypoint parameters..."

# Use straight lines

TMP_FILE="$WPML_FILE.tmp"

sed \
  -e 's/<wpml:useStraightLine>0<\/wpml:useStraightLine>/<wpml:useStraightLine>1<\/wpml:useStraightLine>/g' \
  -e 's/<wpml:waypointTurnMode>[^<]*<\/wpml:waypointTurnMode>/<wpml:waypointTurnMode>toPointAndStopWithDiscontinuityCurvature<\/wpml:waypointTurnMode>/g' \
  -e 's/<wpml:waypointHeadingMode>[^<]*<\/wpml:waypointHeadingMode>/<wpml:waypointHeadingMode>followWayline<\/wpml:waypointHeadingMode>/g' \
  "$WPML_FILE" > "$TMP_FILE"

mv "$TMP_FILE" "$WPML_FILE"

echo "WPML modification completed."

# 5. Zip back and restore KMZ extension
echo "Repacking KMZ..."

zip -qr "$ZIP_FILE" wpmz

mv "$ZIP_FILE" "$BASE_NAME.kmz"

# 6. Cleanup
echo "Cleaning up..."
rm -rf "$UNZIP_DIR"

echo "=== Done! Modified file: $BASE_NAME.kmz ==="


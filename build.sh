#!/usr/bin/env bash
# Usage: ./build.sh /path/to/boss [image-tag]
set -e

BOSS_SRC=${1:-$BOSSdir}
TAG=${2:-boss-container:latest}

if [ -z "$BOSS_SRC" ]; then
    echo "Usage: $0 /path/to/boss [image-tag]"
    echo "  or set \$BOSSdir and run without arguments"
    exit 1
fi

if [ ! -f "$BOSS_SRC/BOSS" ]; then
    echo "Error: BOSS executable not found in $BOSS_SRC"
    exit 1
fi

echo "Copying BOSS files from $BOSS_SRC..."
rm -rf boss_files
mkdir boss_files

cp "$BOSS_SRC/BOSS"      boss_files/
cp "$BOSS_SRC/oplsaa.par" boss_files/
cp "$BOSS_SRC/oplsaa.sb"  boss_files/
cp -r "$BOSS_SRC/watbox"  boss_files/
cp -r "$BOSS_SRC/org1box" boss_files/
cp -r "$BOSS_SRC/org2box" boss_files/

echo "Building Docker image: $TAG"
docker build -t "$TAG" .

rm -rf boss_files

echo ""
echo "Done. To convert to Singularity:"
echo "  singularity pull boss-container.sif docker-daemon://$TAG"

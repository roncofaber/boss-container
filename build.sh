#!/usr/bin/env bash
# Build the BOSS container image.
#
# Usage:
#   ./build.sh [--docker|--apptainer] /path/to/boss [image-name]
#
# --docker      Build a Docker image (default if docker is found)
# --apptainer   Build a Singularity/Apptainer .sif (default if apptainer/singularity is found)
#
# Examples:
#   ./build.sh /path/to/boss                        # auto-detect
#   ./build.sh --docker /path/to/boss               # force Docker
#   ./build.sh --apptainer /path/to/boss            # force Apptainer
#   ./build.sh --apptainer /path/to/boss my.sif     # custom output name

set -e

MODE=""
BOSS_SRC=""
OUTPUT=""

for arg in "$@"; do
    case "$arg" in
        --docker)     MODE="docker" ;;
        --apptainer)  MODE="apptainer" ;;
        *)
            if [ -z "$BOSS_SRC" ]; then BOSS_SRC="$arg"
            else OUTPUT="$arg"
            fi ;;
    esac
done

BOSS_SRC="${BOSS_SRC:-$BOSSdir}"

if [ -z "$BOSS_SRC" ]; then
    echo "Usage: $0 [--docker|--apptainer] /path/to/boss [output-name]"
    echo "  or set \$BOSSdir and run without a path argument"
    exit 1
fi

if [ ! -f "$BOSS_SRC/BOSS" ]; then
    echo "Error: BOSS executable not found in $BOSS_SRC"
    exit 1
fi

# Auto-detect mode
if [ -z "$MODE" ]; then
    if command -v apptainer &>/dev/null || command -v singularity &>/dev/null; then
        MODE="apptainer"
    elif command -v docker &>/dev/null; then
        MODE="docker"
    else
        echo "Error: neither apptainer/singularity nor docker found in PATH"
        exit 1
    fi
fi

echo "Staging BOSS files from $BOSS_SRC..."
rm -rf boss_files
mkdir boss_files
cp    "$BOSS_SRC/BOSS"       boss_files/
cp    "$BOSS_SRC/oplsaa.par" boss_files/
cp    "$BOSS_SRC/oplsaa.sb"  boss_files/
cp -r "$BOSS_SRC/watbox"     boss_files/
cp -r "$BOSS_SRC/org1box"    boss_files/
cp -r "$BOSS_SRC/org2box"    boss_files/

if [ "$MODE" = "apptainer" ]; then

    OUTPUT="${OUTPUT:-boss-container.sif}"
    RUNNER="$(command -v apptainer || command -v singularity)"
    echo "Building Singularity image: $OUTPUT"
    "$RUNNER" build "$OUTPUT" boss-container.def
    echo ""
    echo "Done. To use with ligpargen, set:"
    echo "  export BOSSdir=$(realpath $OUTPUT)"

else

    OUTPUT="${OUTPUT:-boss-container:latest}"
    echo "Building Docker image: $OUTPUT"
    docker build -t "$OUTPUT" .
    echo ""
    echo "Done. To use with ligpargen, set:"
    echo "  export BOSSdir=$OUTPUT"
    echo ""
    echo "To export for HPC (convert to Apptainer .sif):"
    echo "  docker save $OUTPUT | gzip > boss-container.tar.gz"
    echo "  # transfer boss-container.tar.gz to HPC, then:"
    echo "  apptainer build boss-container.sif docker-archive://boss-container.tar.gz"
    echo "  export BOSSdir=/path/to/boss-container.sif"

fi

rm -rf boss_files

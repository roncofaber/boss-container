# boss-container

Docker and Apptainer/Singularity container for the [BOSS](http://zarbi.chem.yale.edu/software.html) molecular simulation program. BOSS is a 32-bit application, and this container bundles the required 32-bit libraries so it runs on any modern 64-bit Linux system without local library setup.

Used as the BOSS backend for [LigParGen](https://github.com/Isra3l/ligpargen).

## Prerequisites

- A licensed copy of BOSS (binary + data files)
- **Docker** and/or **Apptainer** (or Singularity) installed

## Repository layout

```
boss-container/
├── Dockerfile           # Docker image definition
├── boss-container.def   # Apptainer/Singularity definition
├── build.sh             # Unified build script (auto-detects Docker vs Apptainer)
└── boss_files/          # Staging directory (gitignored, created during build)
```

## Building the container

Run `build.sh` pointing it at your BOSS installation directory (the folder containing the `BOSS` executable, `oplsaa.par`, `oplsaa.sb`, `watbox`, `org1box`, `org2box`):

```bash
# Auto-detect Docker or Apptainer
./build.sh /path/to/boss

# Force Docker
./build.sh --docker /path/to/boss

# Force Apptainer (produces boss-container.sif)
./build.sh --apptainer /path/to/boss

# Custom output name
./build.sh --apptainer /path/to/boss myboss.sif
./build.sh --docker    /path/to/boss myboss:v1
```

If `$BOSSdir` is already set in your environment you can omit the path:

```bash
./build.sh              # uses $BOSSdir
./build.sh --docker     # uses $BOSSdir, forces Docker
```

Auto-detection order: Apptainer/Singularity → Docker.

## Using with LigParGen

LigParGen selects the BOSS execution mode based on the value of `$BOSSdir`:

| `$BOSSdir` value | Mode |
|---|---|
| A directory path | Native BOSS (requires `csh` on the host) |
| Path ending in `.sif` / `.simg` | Apptainer/Singularity container |
| Anything else | Docker image name |

### Apptainer / Singularity (recommended for HPC)

```bash
export BOSSdir=/path/to/boss-container.sif
ligpargen -s 'c1ccc(cc1)O' -n phenol -p phenol
```

### Docker (recommended for local development)

```bash
export BOSSdir=boss-container:latest
ligpargen -s 'c1ccc(cc1)O' -n phenol -p phenol
```

The container mounts your working directory at `/workspace` and sets `BOSSdir=/boss` internally — no extra configuration needed.

## HPC workflow: Docker → Apptainer

Many HPC clusters have Apptainer/Singularity but not Docker. Build locally with Docker, then convert:

```bash
# 1. Build Docker image locally
./build.sh --docker /path/to/boss

# 2. Export and compress
docker save boss-container:latest | gzip > boss-container.tar.gz

# 3. Transfer to HPC
scp boss-container.tar.gz hpc:/scratch/$USER/

# 4. On HPC: convert to .sif (no root required)
apptainer build boss-container.sif docker-archive://boss-container.tar.gz

# 5. Set BOSSdir and run
export BOSSdir=/scratch/$USER/boss-container.sif
ligpargen -s 'c1ccc(cc1)O' -n phenol -p phenol
```

## Environment variables

| Variable | Description |
|---|---|
| `BOSSdir` | BOSS location: directory (native), `.sif` path (Apptainer), or Docker image name |
| `BOSS_EXEC_DIR` | Path to BOSS *inside* the container (default: `/boss`). Override only if you customised the image. |

## What gets packaged

The build script stages the following files from your BOSS installation into the image:

- `BOSS` — the BOSS executable (32-bit)
- `oplsaa.par` — OPLS-AA force field parameters
- `oplsaa.sb` — OPLS-AA stretch/bend parameters
- `watbox` — water box for solvation
- `org1box`, `org2box` — organic solvent boxes

BOSS itself is **not** distributed with this repository (license restrictions). You must supply your own copy.

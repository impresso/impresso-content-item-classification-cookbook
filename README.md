# Impresso Content Item Classification

This repository runs the Impresso content-item ad classifier on rebuilt
newspaper JSONL files and writes a reduced JSONL output for downstream use. The
shared build machinery lives in the `cookbook/` submodule; the task-specific
logic for this repository lives in the root `Makefile`, config, and
`lib/cli_content_item_classification.py`.

## Repository Layout

```text
.
├── Makefile
├── configs/
│   └── config-content-item-classification-multilingual_v1-0-0.mk
├── lib/
│   └── cli_content_item_classification.py
├── cookbook/                # shared Impresso make cookbook submodule
├── dotenv.sample
├── pyproject.toml           # dependencies (source of truth)
├── uv.lock                  # locked versions
└── requirements.txt         # exported from uv.lock for pip-only setups
```

## What It Produces

Input is expected to be rebuilt `jsonl` or `jsonl.bz2` newspaper content. The
pipeline writes one output row per input content item:

- non-article rows keep only `id` and `tp`
- article rows keep `id`, `tp`, and `ad_classification`

The current default run ID is derived from:

- process label: `content-item-classification`
- task: `base`
- model: `multilingual`
- run version: `v1-0-0`

## Setup

### Recommended Setup (`uv`)

GNU Make 4 or newer is required. On macOS, that usually means using Homebrew
`make` instead of the system `make`.

Dependencies are declared in `pyproject.toml` and locked in `uv.lock`
(Python 3.11). Install [uv](https://docs.astral.sh/uv/) and run:

```bash
git clone --recursive <repo-url>
cd impresso-content-item-classification-cookbook
cp dotenv.sample .env
uv sync                 # creates .venv (Python 3.11) from uv.lock, incl. dev tools
source .venv/bin/activate
```

Use `uv sync --no-dev` on servers. To add or update a dependency, use
`uv add <package>` or `uv lock --upgrade-package <package>`, then refresh the
exported `requirements.txt`:

```bash
uv export --no-hashes --no-dev --no-emit-project -o requirements.txt
```

`requirements.txt` is kept for the cookbook's `make setup-venv-uv` /
`make sync-venv-uv` targets and for pip-only setups.

## Usage

Show targets:

```bash
make help
```

Run one newspaper with the committed config:

```bash
make \
  CFG=configs/config-content-item-classification-multilingual_v1-0-0.mk \
  NEWSPAPER=BNL/actionfem \
  newspaper
```

Run a collection:

```bash
make \
  CFG=configs/config-content-item-classification-multilingual_v1-0-0.mk \
  COLLECTION_JOBS=4 \
  collection
```

The build first syncs rebuilt input data, then runs
`lib/cli_content_item_classification.py`, and finally uploads the output and log
back to S3.

### Obituary / Death-Notice Classification (`floret`)

`configs/config-content-item-classification-obituary_v1-3-0.mk` runs the lightweight
55 MiB `floret` obituary classifier (`impresso-project/death-notices-floret`, pinned by
HF commit SHA) alongside (or independently of) the ad classifier:

```bash
# Obituary classification only (fast CPU run):
make \
  CFG=configs/config-content-item-classification-obituary_v1-3-0.mk \
  SKIP_AD_CLASSIFIER=1 \
  NEWSPAPER=LeTemps/JDG \
  newspaper

# Full collection in parallel:
make \
  CFG=configs/config-content-item-classification-obituary_v1-3-0.mk \
  SKIP_AD_CLASSIFIER=1 \
  COLLECTION_JOBS=8 \
  collection
```

Each `.log.gz` file records per-file classification distribution stats (`ad=...`, `ob=...`).

## Configuration

Required environment variables go in `.env`:

```bash
SE_ACCESS_KEY=<YOUR VALUE>
SE_SECRET_KEY=<YOUR VALUE>
SE_HOST_URL=https://os.zhdk.cloud.switch.ch/
```

Useful runtime overrides:

- `CFG`: select a config file
- `NEWSPAPER`: process a single newspaper, default `BNL/actionfem`
- `COLLECTION_JOBS`: number of newspapers processed in parallel
- `NEWSPAPER_JOBS`: parallelism within one newspaper
- `LOGGING_LEVEL`: make and CLI logging verbosity

Task-specific defaults live in:

- `configs/config-content-item-classification-multilingual_v1-0-0.mk`
- `cookbook/paths_content_item_classification.mk`
- `cookbook/processing_content_item_classification.mk`

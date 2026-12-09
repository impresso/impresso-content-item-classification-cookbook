# Configuration for Content Item Classification with Floret Obituary Classifier (v1.3.3)
# Adds language gate (de,fr,lb) and OCR quality gate (min_alpha_chars=50, min_alpha_ratio=0.65)
# on top of min_chars=50 (returns null when unclassified) and threshold=0.90.
#
# Usage (server deployment):
#   make CFG=configs/config-content-item-classification-obituary_v1-3-3.mk NEWSPAPER=LeTemps/JDG newspaper
#   make CFG=configs/config-content-item-classification-obituary_v1-3-3.mk COLLECTION_JOBS=16 NEWSPAPER_JOBS=1 collection

S3_BUCKET_REBUILT ?= 122-rebuilt-final
S3_PREFIX_NEWSPAPERS_TO_PROCESS_BUCKET ?= 122-rebuilt-final
S3_BUCKET_content_item_classification ?= 141-processed-data-staging
RUN_VERSION_content_item_classification ?= v1-3-3

# Obituary floret model (exported to lib/cli_content_item_classification.py via env)
export OBITUARY_MODEL_PATH ?=
export OBITUARY_MODEL_ID ?= impresso-project/death-notices-floret
export OBITUARY_MODEL_REVISION ?= a7d5cb33cde7c363df652d290388e849356cc55b
export OBITUARY_THRESHOLD ?= 0.90
export OBITUARY_MIN_CHARS ?= 50
export OBITUARY_MIN_ALPHA_CHARS ?= 50
export OBITUARY_MIN_ALPHA_RATIO ?= 0.65
export OBITUARY_LANGUAGES ?= de,fr,lb
export OBITUARY_FIELD ?= obituary_classification
export SKIP_AD_CLASSIFIER ?= 1

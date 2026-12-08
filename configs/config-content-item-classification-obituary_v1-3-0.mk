# Configuration for Content Item Classification with Floret Obituary Classifier
# Runs in parallel over 122-rebuilt-final via GNU Make + GNU Parallel.
#
# Usage (server deployment):
#   git clone --recursive -b feature/obituary-classification <repo-url>
#   cp dotenv.sample .env   # add S3 credentials
#   pipenv install          # or: pip install -r requirements.txt
#   gmake CFG=configs/config-content-item-classification-obituary_v1-3-0.mk NEWSPAPER=LeTemps/JDG newspaper
#   gmake CFG=configs/config-content-item-classification-obituary_v1-3-0.mk COLLECTION_JOBS=8 collection

S3_BUCKET_REBUILT ?= 122-rebuilt-final
S3_PREFIX_NEWSPAPERS_TO_PROCESS_BUCKET ?= 122-rebuilt-final
S3_BUCKET_content_item_classification ?= 141-processed-data-staging
RUN_VERSION_content_item_classification ?= v1-3-0

# Obituary floret model (exported to lib/cli_content_item_classification.py via env)
export OBITUARY_MODEL_PATH ?=
export OBITUARY_MODEL_ID ?= impresso-project/death-notices-floret
export OBITUARY_MODEL_REVISION ?= a7d5cb33cde7c363df652d290388e849356cc55b
export OBITUARY_THRESHOLD ?= 0.5
export OBITUARY_FIELD ?= obituary_classification
export SKIP_AD_CLASSIFIER ?= 0

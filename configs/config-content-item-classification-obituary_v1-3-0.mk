# Configuration for Content Item Classification with Floret Obituary Classifier
# Runs in parallel over 122-rebuilt-final via GNU Make + GNU Parallel.
#
# Usage:
#   gmake CFG=configs/config-content-item-classification-obituary_v1-3-0.mk NEWSPAPER=LeTemps/JDG newspaper
#   gmake CFG=configs/config-content-item-classification-obituary_v1-3-0.mk COLLECTION_JOBS=8 collection

S3_BUCKET_REBUILT ?= 122-rebuilt-final
S3_PREFIX_NEWSPAPERS_TO_PROCESS_BUCKET ?= 122-rebuilt-final
S3_BUCKET_content_item_classification ?= 141-processed-data-staging
RUN_VERSION_content_item_classification ?= v1-3-0

# Obituary floret model (use either local path during staging or pinned HF repo/revision)
OBITUARY_MODEL_PATH ?=
OBITUARY_MODEL_ID ?= impresso-project/death-notices-floret
OBITUARY_MODEL_REVISION ?= main
OBITUARY_THRESHOLD ?= 0.5
OBITUARY_FIELD ?= obituary_classification

CLI_EXTRA_ARGS_content_item_classification ?= \
  $(if $(OBITUARY_MODEL_PATH),--obituary-model-path $(OBITUARY_MODEL_PATH),--obituary-model-id $(OBITUARY_MODEL_ID) --obituary-model-revision $(OBITUARY_MODEL_REVISION)) \
  --obituary-threshold $(OBITUARY_THRESHOLD) \
  --obituary-field $(OBITUARY_FIELD)

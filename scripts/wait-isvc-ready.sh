#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="kcd-demo"
ISVC_NAME="qwen-vllm"
TIMEOUT_SECONDS="1200"

printf "Waiting for InferenceService %s/%s to be Ready...\n" "$NAMESPACE" "$ISVC_NAME"
kubectl wait --for=condition=Ready "inferenceservice/${ISVC_NAME}" -n "$NAMESPACE" --timeout="${TIMEOUT_SECONDS}s"

printf "InferenceService is Ready.\n"

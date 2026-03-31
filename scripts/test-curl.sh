#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="kcd-demo"
ISVC_NAME="qwen-vllm"

ISVC_HOST=$(kubectl get isvc "$ISVC_NAME" -n "$NAMESPACE" -o jsonpath='{.status.url}' | sed 's#^https*://##')
INGRESS_IP=$(kubectl get svc istio-ingressgateway -n istio-system -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)
INGRESS_HOSTNAME=$(kubectl get svc istio-ingressgateway -n istio-system -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>/dev/null || true)

if [[ -z "$INGRESS_IP" && -z "$INGRESS_HOSTNAME" ]]; then
  INGRESS_IP=$(kubectl get svc kourier -n kourier-system -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || true)
  INGRESS_HOSTNAME=$(kubectl get svc kourier -n kourier-system -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>/dev/null || true)
fi

INGRESS_ADDR="$INGRESS_IP"
if [[ -z "$INGRESS_ADDR" ]]; then
  INGRESS_ADDR="$INGRESS_HOSTNAME"
fi

if [[ -z "$ISVC_HOST" || -z "$INGRESS_ADDR" ]]; then
  printf "Endpoint not ready. Run:\n"
  printf "  ./scripts/wait-isvc-ready.sh\n"
  printf "  ./scripts/get-endpoint.sh\n"
  exit 1
fi

curl -s "http://${INGRESS_ADDR}/v1/chat/completions" \
  -H "Host: ${ISVC_HOST}" \
  -H "Content-Type: application/json" \
  -d @examples/chat_request.json | tee /tmp/kcd-demo-response.json

printf "\nSaved response to /tmp/kcd-demo-response.json\n"

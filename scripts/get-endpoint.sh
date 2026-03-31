#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="kcd-demo"
ISVC_NAME="qwen-vllm"

ISVC_HOST=$(kubectl get isvc "$ISVC_NAME" -n "$NAMESPACE" -o jsonpath='{.status.url}' | sed 's#^https*://##')

# Prefer istio ingress gateway service if present, else fallback to kourier service.
INGRESS_NS="istio-system"
INGRESS_SVC="istio-ingressgateway"

if ! kubectl get svc "$INGRESS_SVC" -n "$INGRESS_NS" >/dev/null 2>&1; then
  INGRESS_NS="kourier-system"
  INGRESS_SVC="kourier"
fi

INGRESS_IP=$(kubectl get svc "$INGRESS_SVC" -n "$INGRESS_NS" -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
INGRESS_HOSTNAME=$(kubectl get svc "$INGRESS_SVC" -n "$INGRESS_NS" -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

if [[ -n "$INGRESS_IP" ]]; then
  INGRESS_ADDR="$INGRESS_IP"
else
  INGRESS_ADDR="$INGRESS_HOSTNAME"
fi

printf "ISVC_HOST=%s\n" "$ISVC_HOST"
printf "INGRESS_ADDR=%s\n" "$INGRESS_ADDR"

if [[ -z "$ISVC_HOST" || -z "$INGRESS_ADDR" ]]; then
  printf "\nEndpoint information is incomplete. Check service and ISVC status:\n"
  printf "  kubectl get isvc -n %s\n" "$NAMESPACE"
  printf "  kubectl get svc -n %s\n" "$INGRESS_NS"
  exit 1
fi

printf "\nReady to call:\n"
printf "  curl -s http://%s/v1/chat/completions -H 'Host: %s' ...\n" "$INGRESS_ADDR" "$ISVC_HOST"

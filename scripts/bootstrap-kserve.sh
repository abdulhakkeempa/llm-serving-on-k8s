#!/usr/bin/env bash
set -euo pipefail

# Installs cert-manager, Knative Serving, Istio, and KServe using upstream manifests.
# Review versions below and adjust if your platform requires specific versions.

CERT_MANAGER_VERSION="v1.15.3"
KNATIVE_SERVING_VERSION="knative-v1.15.1"
KOURIER_VERSION="knative-v1.15.1"
KServe_VERSION="v0.14.1"
ISTIO_VERSION="1.22.3"

printf "\n[1/6] Installing cert-manager (%s)...\n" "$CERT_MANAGER_VERSION"
kubectl apply -f "https://github.com/cert-manager/cert-manager/releases/download/${CERT_MANAGER_VERSION}/cert-manager.yaml"

printf "\n[2/6] Installing Knative Serving (%s)...\n" "$KNATIVE_SERVING_VERSION"
kubectl apply -f "https://github.com/knative/serving/releases/download/${KNATIVE_SERVING_VERSION}/serving-crds.yaml"
kubectl apply -f "https://github.com/knative/serving/releases/download/${KNATIVE_SERVING_VERSION}/serving-core.yaml"

printf "\n[3/6] Installing Kourier for Knative networking (%s)...\n" "$KOURIER_VERSION"
kubectl apply -f "https://github.com/knative/net-kourier/releases/download/${KOURIER_VERSION}/kourier.yaml"
kubectl patch configmap/config-network -n knative-serving --type merge -p '{"data":{"ingress-class":"kourier.ingress.networking.knative.dev"}}'

printf "\n[4/6] Installing Istio (%s) for KServe mesh components...\n" "$ISTIO_VERSION"
kubectl apply -f "https://github.com/istio/istio/releases/download/${ISTIO_VERSION}/istio-base.yaml"
kubectl apply -f "https://github.com/istio/istio/releases/download/${ISTIO_VERSION}/istio-discovery.yaml"
kubectl apply -f "https://github.com/istio/istio/releases/download/${ISTIO_VERSION}/istio-ingress.yaml"

printf "\n[5/6] Installing KServe (%s)...\n" "$KServe_VERSION"
kubectl apply -f "https://github.com/kserve/kserve/releases/download/${KServe_VERSION}/kserve.yaml"
kubectl apply -f "https://github.com/kserve/kserve/releases/download/${KServe_VERSION}/kserve-runtimes.yaml"

printf "\n[6/6] Waiting for core components...\n"
kubectl wait --for=condition=Available --timeout=300s deployment/cert-manager -n cert-manager || true
kubectl wait --for=condition=Available --timeout=300s deployment/net-kourier-controller -n knative-serving || true
kubectl wait --for=condition=Available --timeout=300s deployment/kserve-controller-manager -n kserve || true

printf "\nBootstrap complete. Verify cluster health with:\n"
printf "  kubectl get pods -A\n"

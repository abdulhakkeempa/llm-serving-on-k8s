# LLM Serving on Kubernetes with KServe + vLLM

Demo repository for Kubernetes Community Day Kochi 2026.

This setup deploys a vLLM-backed model using KServe on a GPU-enabled Kubernetes cluster and exposes it through the cluster ingress.

## What This Demo Deploys

- Namespace: `kcd-demo`
- Inference platform: KServe
- Model server: `vllm/vllm-openai`
- Model: `Qwen/Qwen2.5-1.5B-Instruct` (public model)
- Access mode: LoadBalancer ingress

## Prerequisites

- Kubernetes cluster with NVIDIA GPU nodes
- `kubectl` access configured
- NVIDIA device plugin installed
- KServe installed in cluster

If KServe is not installed, use the bootstrap steps in `scripts/bootstrap-kserve.sh`.

## Quick Start (One Apply)

```bash
kubectl apply -k k8s/demo
```

Wait for the InferenceService to be ready:

```bash
./scripts/wait-isvc-ready.sh
```

Get endpoint details:

```bash
./scripts/get-endpoint.sh
```

## Send Test Requests

### Option 1: curl

```bash
./scripts/test-curl.sh
```

### Option 2: Python

```bash
python3 scripts/test-python.py
```

## Optional: Hugging Face Token Secret

This demo uses a public model and does not require a token. To demonstrate secret handling:

1. Copy `k8s/demo/01-hf-secret-template.yaml` to `k8s/demo/01-hf-secret.yaml`
2. Replace `REPLACE_WITH_YOUR_HF_TOKEN`
3. Apply it:

```bash
kubectl apply -f k8s/demo/01-hf-secret.yaml
```

The InferenceService references this secret key as optional, so deployment still works when secret is absent.

## Files

- `k8s/demo/`: all Kubernetes manifests and kustomization
- `scripts/bootstrap-kserve.sh`: KServe installation helper
- `scripts/deploy-demo.sh`: deploy helper
- `scripts/wait-isvc-ready.sh`: readiness wait helper
- `scripts/get-endpoint.sh`: host + ingress fetch helper
- `scripts/test-curl.sh`: chat completion request with curl
- `scripts/test-python.py`: chat completion request with Python stdlib

## Cleanup

```bash
kubectl delete -k k8s/demo
```

If you created the optional secret manually:

```bash
kubectl delete -f k8s/demo/01-hf-secret.yaml
```

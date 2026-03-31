#!/usr/bin/env bash
set -euo pipefail

kubectl apply -k k8s/demo
./scripts/wait-isvc-ready.sh
./scripts/get-endpoint.sh

printf "\nUse one of these next:\n"
printf "  ./scripts/test-curl.sh\n"
printf "  python3 scripts/test-python.py\n"

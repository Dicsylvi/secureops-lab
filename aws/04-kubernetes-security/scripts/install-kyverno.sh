#!/usr/bin/env bash
set -euo pipefail

# Recreates the chart installation used in Lab 15; do not run during validation.
CONTEXT="kind-secureops-lab"

# Explicitly target the lab context and ensure the Kubernetes API is reachable.
kubectl --context "$CONTEXT" cluster-info >/dev/null

helm repo add kyverno https://kyverno.github.io/kyverno/ --force-update
helm repo update kyverno
helm upgrade --install kyverno kyverno/kyverno \
  --version 3.10.0 \
  --namespace kyverno \
  --create-namespace \
  --kube-context "$CONTEXT" \
  --wait

#!/usr/bin/env bash
# Run ONCE on a fresh Ubuntu 24.04 EC2 VM (t3.xlarge, 16 GB, 40 GB disk), as the ubuntu user:
#   git clone https://github.com/CS7CS3-group8-hrc/hrc-deploy.git && bash hrc-deploy/scripts/aws-vm-setup.sh
# Installs k3s (small Kubernetes) and ArgoCD, creates the secrets, and points ArgoCD at argocd/aws/.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== 1/5 k3s (Kubernetes)"
if ! command -v k3s >/dev/null; then
  curl -sfL https://get.k3s.io | sh -
fi
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown "$USER" ~/.kube/config
kubectl wait --for=condition=Ready node --all --timeout=180s

echo "== 2/5 ArgoCD"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl -n argocd rollout status deploy/argocd-server --timeout=300s

echo "== 3/5 Secrets (generated here, never in Git)"
bash scripts/aws-secrets.sh

echo "== 4/5 Applications (app of apps)"
kubectl apply -f argocd/aws/root.yaml

echo "== 5/5 Done. Watch the pods start (Ctrl+C to stop watching):"
echo "   kubectl get applications -n argocd"
echo "   kubectl get pods -n hrc-aws -w"
echo "ArgoCD admin password:"
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo

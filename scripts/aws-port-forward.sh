#!/usr/bin/env bash
# Runs ON THE VM (started for you by aws-tunnel.ps1). Opens the demo UIs on the VM's localhost only;
# the SSH tunnel carries them to your laptop. Nothing is opened to the internet.
set -uo pipefail
kubectl -n argocd  port-forward svc/argocd-server 8444:443 >/dev/null &
kubectl -n hrc-aws port-forward svc/frontend      3000:80   >/dev/null &
kubectl -n hrc-aws port-forward svc/keycloak      8180:8080 >/dev/null &
kubectl -n hrc-aws port-forward svc/central       8080:8080 >/dev/null &
echo "Open on your laptop:"
echo "  ArgoCD     https://localhost:8444   (admin / the password from aws-vm-setup.sh)"
echo "  Frontend   http://localhost:3000    (Sign in with Keycloak: commander, dispatcher, ... + authenticator app)"
echo "  Keycloak   http://localhost:8180/admin"
echo "  Central    http://localhost:8080/swagger-ui.html"
echo "Keep this window open. Ctrl+C closes the tunnel."
wait

#!/usr/bin/env bash
# Creates the Secrets the AWS environment needs, with random passwords.
# Safe to run again: a Secret that already exists is left alone (the databases keep their password).
# Read a value later:  kubectl -n hrc-aws get secret keycloak-demo-users -o jsonpath='{.data.password}' | base64 -d
set -euo pipefail
NS=hrc-aws
kubectl create namespace "$NS" --dry-run=client -o yaml | kubectl apply -f -

pw() { openssl rand -hex 16; }   # hex: safe inside URLs and shell strings

make_secret() {   # make_secret <name> key=value ...
  local name=$1; shift
  if kubectl -n "$NS" get secret "$name" >/dev/null 2>&1; then
    echo "exists: $name (kept)"
    return
  fi
  local args=()
  for kv in "$@"; do args+=(--from-literal="$kv"); done
  kubectl -n "$NS" create secret generic "$name" "${args[@]}" >/dev/null
  echo "created: $name"
}

central_pw=$(pw); node_pw=$(pw); kc_admin_pw=$(pw); demo_pw=$(pw)
make_secret central-db-credentials username=hrc_central password="$central_pw" \
  ai-url="postgresql://hrc_central:${central_pw}@central-db:5432/central?options=-csearch_path%3Dai,public"
make_secret node-db-h001-credentials username=hrc_node password="$node_pw" \
  url="postgresql://hrc_node:${node_pw}@node-db-h001:5432/node_h001"
make_secret keycloak-admin username=admin password="$kc_admin_pw"
make_secret keycloak-demo-users password="$demo_pw"

echo
echo "keycloak-demo-users = password for the 5 test users (commander, bedmanager, icuconsultant, dispatcher, hospitalmanager)"
echo "Save these in the team password manager (shown once; read them again with the command at the top):"
for s in keycloak-admin keycloak-demo-users; do
  printf '  %-22s %s\n' "$s" "$(kubectl -n "$NS" get secret "$s" -o jsonpath='{.data.password}' | base64 -d)"
done

# hrc-deploy

What runs where, and which version. Code lives in `hrc-platform`; this repo only says **which image
version runs in which environment, with which settings**. ArgoCD watches `main` and makes each cluster
match it (GitOps). Same idea as the PLT env repo at Amdocs.

```
charts/
  hrc-service/     one generic chart for every service (Deployment + Service + ConfigMap)
  hrc-postgres/    one PostgreSQL database (StatefulSet + disk + headless Service)
infra/
  kafka/           single-node Kafka + topic job          (Kustomize)
  keycloak/        Keycloak + the hrc realm                (Kustomize)
envs/
  dev/             local kind cluster (hello-java, hello-python)
  aws/             AWS demo: regional layer + hospital H001
    release.yaml   THE platform version for AWS: change one line to deploy
argocd/
  dev/             ArgoCD applications for dev
  aws/root.yaml    app of apps: applies everything in argocd/aws/apps/
scripts/           AWS VM setup, secrets, port-forward, laptop tunnel
```

## Deploy a new version (AWS)

1. Merge to `hrc-platform` main. CI builds every image with one tag, e.g. `0.1.42-abc1234`
   (Actions run summary).
2. In this repo: branch, change `image.tag` in `envs/aws/release.yaml`, PR, approval, merge.
3. ArgoCD syncs within about 3 minutes. Watch: `kubectl get pods -n hrc-aws -w`.
4. Roll back: **Revert** that PR on GitHub. ArgoCD returns to the previous version.

## Secrets

Never in Git. On the cluster they are created by `scripts/aws-secrets.sh` with random values:
`central-db-credentials`, `node-db-h001-credentials`, `keycloak-admin`, `keycloak-demo-users`.

## Check before a PR

```bash
helm lint charts/hrc-service -f envs/aws/release.yaml -f envs/aws/central.yaml
helm template central charts/hrc-service -f envs/aws/release.yaml -f envs/aws/central.yaml
kubectl kustomize infra/keycloak
```

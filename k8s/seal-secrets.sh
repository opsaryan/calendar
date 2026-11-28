#!/usr/bin/env bash
# Generate SealedSecrets for an overlay. Run against the target cluster
# (kubeseal encrypts with that cluster's sealed-secrets controller key).
#   ./k8s/seal-secrets.sh dev
set -euo pipefail

ENV=${1:?usage: seal-secrets.sh <dev|prod>}
NS=$([ "$ENV" = prod ] && echo calendar || echo "calendar-$ENV")
OUT="$(dirname "$0")/overlays/$ENV/sealed-secrets.yaml"

MONGO_USER=calendar
MONGO_PASS=${MONGO_PASS:-$(openssl rand -hex 24)}
JWT_SEED=${JWT_SEED:-$(openssl rand -base64 48)}
DB_CONN="mongodb://${MONGO_USER}:${MONGO_PASS}@mongo-0.mongo:27017/calendar?authSource=admin"

seal() {
  kubeseal --controller-namespace kube-system --controller-name sealed-secrets --format yaml
}

{
  kubectl create secret generic mongo-auth -n "$NS" --dry-run=client -o yaml \
    --from-literal=MONGO_INITDB_ROOT_USERNAME="$MONGO_USER" \
    --from-literal=MONGO_INITDB_ROOT_PASSWORD="$MONGO_PASS" | seal
  echo '---'
  kubectl create secret generic calendar-api -n "$NS" --dry-run=client -o yaml \
    --from-literal=DB_CONN="$DB_CONN" \
    --from-literal=SECRET_JWT_SEED="$JWT_SEED" | seal
} > "$OUT"

echo "wrote $OUT (safe to commit)"

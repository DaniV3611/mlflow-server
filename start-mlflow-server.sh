#!/usr/bin/env bash
set -euo pipefail

# =========================
# Configuración básica
# =========================
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-5000}"

# Bucket S3 existente (tu caso)
S3_BUCKET="${S3_BUCKET:-mlflow-daniv}"
S3_PREFIX="${S3_PREFIX:-mlflow-artifacts}"  # carpeta/prefijo dentro del bucket

# Backend store local (SQLite)
LOCAL_ROOT="${LOCAL_ROOT:-/tmp/mlflow}"
DB_DIR="${DB_DIR:-$LOCAL_ROOT/db}"
DB_PATH="${DB_PATH:-$DB_DIR/mlflow.db}"

# Artifact root en S3
ARTIFACT_ROOT="${ARTIFACT_ROOT:-s3://$S3_BUCKET/$S3_PREFIX}"

# CORS/Hosts (útil para labs; NO recomendado para producción)
ALLOWED_HOSTS="${ALLOWED_HOSTS:-*}"
CORS_ALLOWED_ORIGINS="${CORS_ALLOWED_ORIGINS:-*}"

# Región AWS (ajusta si aplica)
export AWS_REGION="${AWS_REGION:-us-east-1}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-$AWS_REGION}"

# (Opcional) Endurecer timeouts/reintentos del SDK AWS
export AWS_RETRY_MODE="${AWS_RETRY_MODE:-standard}"
export AWS_MAX_ATTEMPTS="${AWS_MAX_ATTEMPTS:-10}"

# =========================
# Preparación
# =========================
echo "[INFO] Preparando directorios locales..."
mkdir -p "$DB_DIR"
chmod -R 777 "$LOCAL_ROOT" >/dev/null 2>&1 || true

echo "[INFO] Backend store (SQLite): sqlite:////$DB_PATH"
echo "[INFO] Artifact root (S3): $ARTIFACT_ROOT"
echo "[INFO] AWS_REGION: $AWS_REGION"

# =========================
# (Opcional) Validación rápida de credenciales AWS
# =========================
if command -v aws >/dev/null 2>&1; then
  echo "[INFO] Verificando identidad AWS (aws sts get-caller-identity)..."
  if ! aws sts get-caller-identity >/dev/null 2>&1; then
    echo "[WARN] No pude validar credenciales con AWS CLI."
    echo "       Si usas IAM Role, revisa que la instancia lo tenga; si usas keys, exporta AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY."
  fi
else
  echo "[WARN] AWS CLI no está instalado. Continuo igual (MLflow usará boto3/credenciales del entorno/role)."
fi

# =========================
# Detener servidores previos (opcional)
# =========================
echo "[INFO] Deteniendo posibles procesos previos de mlflow server..."
pkill -f "mlflow server" >/dev/null 2>&1 || true

# =========================
# Arranque del servidor
# =========================
echo "[INFO] Iniciando MLflow server con uv..."
exec uv run mlflow server \
  --host "0.0.0.0" --port "5000" \
  --allowed-hosts "*" \
  --cors-allowed-origins "*" \
  --default-artifact-root "$ARTIFACT_ROOT" \
  --serve-artifacts

#!/usr/bin/env bash
set -euo pipefail

DEV_NAME="$1" # Ex: sdb1
DEV_NODE="/dev/${DEV_NAME}"
MOUNT_DIR="/media/test_${DEV_NAME}"

cleanup() {
    echo "==> Desmontando e limpando $MOUNT_DIR..."
    if mountpoint -q "$MOUNT_DIR"; then
        umount -l "$MOUNT_DIR" || true
    fi
    rm -rf "$MOUNT_DIR"
}
trap cleanup EXIT

echo "==> Montando $DEV_NODE em $MOUNT_DIR..."
mkdir -p "$MOUNT_DIR"
mount -o ro "$DEV_NODE" "$MOUNT_DIR"

echo "==> Executando simulador Python..."
/usr/bin/python3 /opt/poc-drive-test/mock_uploader.py "$MOUNT_DIR"

echo "==> Finalizado com sucesso!"
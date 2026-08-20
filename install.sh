#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Execute como root: sudo ./install.sh"
    exit 1
fi

echo "==> 1. Copiando scripts para /opt/poc-drive-test..."
mkdir -p /opt/poc-drive-test
cp mock_uploader.py run_pipeline.sh /opt/poc-drive-test/
chmod +x /opt/poc-drive-test/*.sh /opt/poc-drive-test/*.py

echo "==> 2. Instalando Unit template do systemd..."
cat << 'EOF' > /etc/systemd/system/poc-drive-test@.service
[Unit]
Description=PoC Drive Auto Upload para %I
After=local-fs.target

[Service]
Type=oneshot
StandardOutput=journal+console
StandardError=journal+console
ExecStart=/opt/poc-drive-test/run_pipeline.sh %I

[Install]
WantedBy=multi-user.target
EOF

echo "==> 3. Instalando regra do udev..."
cat << 'EOF' > /etc/udev/rules.d/99-poc-drive.rules
ACTION=="add", SUBSYSTEM=="block", ENV{DEVTYPE}=="partition", TAG+="systemd", ENV{SYSTEMD_WANTS}+="poc-drive-test@%k.service"
EOF

echo "==> 4. Recarregando daemons..."
udevadm control --reload-rules
udevadm trigger
systemctl daemon-reload

echo "Instalação concluída! Monitore com: journalctl -u 'poc-drive-test@*' -f"
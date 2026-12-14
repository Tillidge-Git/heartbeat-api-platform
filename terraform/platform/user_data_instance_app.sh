#!/bin/bash
set -euo pipefail
dnf install -y python3.14 python3.14-pip
useradd --system --no-create-home --shell /sbin/nologin heartbeat
aws s3 cp s3://heartbeat-app-package-109169735495/heartbeat-app.tar.gz /tmp/heartbeat-app.tar.gz --region eu-west-2
mkdir -p /opt/heartbeat
tar -xzf /tmp/heartbeat-app.tar.gz -C /opt/heartbeat
python3.14 -m venv /opt/heartbeat/.venv
/opt/heartbeat/.venv/bin/pip install --no-index --find-links /opt/heartbeat/wheels -r /opt/heartbeat/requirements.txt
cat > /etc/systemd/system/heartbeat.service <<'EOF'
[Unit]
Description=Heartbeat API (gunicorn)
After=network-online.target
Wants=network-online.target

[Service]
User=heartbeat
Group=heartbeat
WorkingDirectory=/opt/heartbeat
Environment=TABLE_NAME=heartbeat_ping_table
Environment=API_KEY_PARAM=/heartbeat/api-key
Environment=AWS_DEFAULT_REGION=eu-west-2
ExecStart=/opt/heartbeat/.venv/bin/gunicorn --bind 0.0.0.0:8000 --workers 2 "app.main:create_app()"
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now heartbeat

#!/usr/bin/env bash
# Run ONCE on the VPS as root:  sudo bash install-service.sh
# Installs a systemd unit so the app starts on every server reboot and
# restarts itself if it crashes.
set -euo pipefail

# ---- EDIT THESE 4 VALUES ----------------------------------------------------
APP_DIR=/opt/sfa                       # folder where the .war lives
WAR_FILE=sfaexpert-1.0.0.war           # war/jar file name inside APP_DIR
RUN_USER=root                          # linux user that runs the app (better: a non-root user)
STORAGE_DIR=/var/sfa-storage           # uploaded files (STORAGE_BASE_DIR)
# -----------------------------------------------------------------------------

JAVA_BIN="$(command -v java)" || { echo "java not found in PATH"; exit 1; }
[ -f "$APP_DIR/$WAR_FILE" ] || { echo "$APP_DIR/$WAR_FILE not found"; exit 1; }
mkdir -p "$STORAGE_DIR"

# Pick whichever DB service exists (mysql / mysqld / mariadb)
DB_UNIT=""
for u in mysql mysqld mariadb; do
  systemctl list-unit-files "$u.service" --no-legend 2>/dev/null | grep -q "$u.service" && DB_UNIT="$u.service" && break
done

cat > /etc/systemd/system/sfaexpert.service <<UNIT
[Unit]
Description=SFA Expert (Spring Boot)
After=network.target ${DB_UNIT}
Wants=${DB_UNIT}

[Service]
User=${RUN_USER}
WorkingDirectory=${APP_DIR}
Environment=STORAGE_BASE_DIR=${STORAGE_DIR}
ExecStart=${JAVA_BIN} -Xmx512m -jar ${APP_DIR}/${WAR_FILE}
SuccessExitStatus=143
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now sfaexpert
sleep 3
systemctl --no-pager status sfaexpert || true
echo "Logs: journalctl -u sfaexpert -f"

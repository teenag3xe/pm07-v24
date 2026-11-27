#!/bin/bash
source "$(dirname "$0")/config-test.env"

db_query() {
    export MYSQL_PWD="$DB_PASS"
    mariadb -h "$DB_HOST" -u "$DB_USER" -D "$DB_NAME" -N -B -e "$1"
}

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') [$1] $2" >> "$LOG_FILE"
}

run_task() {
file="$WORK_DIR/out/subscribers-by-tariff-test.csv"
printf 'tariff,subscribers\n' > "$file"
db_query "$(cat <<SQL
SELECT CONCAT('"',REPLACE(t.name,'"','""'),'",',COUNT(s.id))
FROM tariffs t LEFT JOIN subscribers s ON s.link_id=t.id
GROUP BY t.id,t.name ORDER BY t.id;
SQL
)" >> "$file"
log INFO "csv=$file"
}

log INFO "Start run-test.sh"
run_task
log INFO "End run-test.sh"

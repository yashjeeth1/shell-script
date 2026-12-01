# Q1. File Existence Checker
#!/bin/bash
read -rp "Enter filename: " file
if [[ -f "$file" ]]; then
    echo "FILE EXISTS"
    echo "Size: $(stat -c '%s bytes' -- "$file")"
    echo "Permissions: $(stat -c '\%A (\%a)' -- "$file")"
else
    echo "FILE DOES NOT EXIST (or is not a regular file)"
fi

echo "----------------------------------------"

# Q2. Directory Creation Automation
read -rp "Enter directory path: " dir
if [[ -d "$dir" ]]; then
    echo "Directory already exists: $dir"
elif mkdir -p -- "$dir"; then
    echo "Directory created: $dir"
else
    echo "ERROR: Could not create directory: $dir" >&2
fi

echo "----------------------------------------"

# Q3. Linux User Validation
read -rp "Enter username: " username
if entry=$(getent passwd "$username"); then
    IFS=: read -r name _ uid gid _ _ _ <<< "$entry"
    group=$(getent group "$gid" | cut -d: -f1)
    echo "User: $name"
    echo "UID: $uid"
    echo "Primary group: ${group:-GID$gid}"
else
    echo "USER DOES NOT EXIST"
fi

echo "----------------------------------------"

# Q4. CPU Utilization Threshold Checker
read -rp "Enter CPU utilization (0-100): " cpu
if ! [[ "$cpu" =~ ^[0-9]+([.][0-9]+)?$ ]] || (( $(awk -v n="$cpu" 'BEGIN{print (n<0 || n>100)}') )); then
    echo "Enter a number between 0 and 100."
else
    awk -v n="$cpu" 'BEGIN {
        if (n < 70) print "NORMAL"
        else if (n <= 85) print "WARNING"
        else print "CRITICAL"
    }'
fi

echo "----------------------------------------"

# Q5. Memory Utilization Checker
read total used available percent < <(
    free -b | awk '/^Mem:/ {
        t=$2; u=$3; a=$7;
        printf "%d %d %d %.2f\n", t, u, a, (u/t)*100
    }'
)
echo "Total:     $total bytes"
echo "Used:      $used bytes"
echo "Available: $available bytes"
echo "Usage:     $percent%"
awk -v p="$percent" 'BEGIN {
    if (p > 80) print "WARNING: Memory usage exceeds 80%"
    else print "Memory usage is within threshold"
}'

echo "----------------------------------------"

# Q6. Disk Usage Monitoring
threshold=80
df -P -x tmpfs -x devtmpfs | awk -v limit="$threshold" '
NR > 1 {
    gsub(/%/, "", $5)
    if ($5+0 > limit)
        printf "WARNING: %s is %s%% full (mount: %s)\n", $1, $5, $6
}'

echo "----------------------------------------"

# Q7. Process Status Checker
read -rp "Enter process name: " process
pids=$(pgrep -x -- "$process" || true)
if [[ -n "$pids" ]]; then
    echo "PROCESS RUNNING"
    echo "PID(s):"
    printf '%s\n' "$pids"
else
    echo "PROCESS NOT RUNNING"
fi

echo "----------------------------------------"

# Q8. Linux Service Status Checker
read -rp "Enter service name (e.g. ssh): " service
if ! systemctl list-unit-files --type=service --no-legend |
     awk '{print $1}' \vert{} grep -Fxq "${service}.service"; then
    echo "INVALID OR UNKNOWN SERVICE: $service"
else
    systemctl status "$service" --no-pager
    if systemctl is-active --quiet "$service"; then
        echo "SERVICE STATUS: ACTIVE"
    else
        echo "SERVICE STATUS: INACTIVE"
    fi
fi

echo "----------------------------------------"

# Q9. Multiple Directory Creation Using Loops
directories=(development testing staging production)
for dir in "${directories[@]}"; do
    if mkdir -p -- "$dir"; then
        echo "Created/exists: $dir"
    else
        echo "FAILED: $dir" >&2
    fi
done
echo "Verification:"
for dir in "${directories[@]}"; do
    [[ -d "$dir" ]] && echo "OK: $dir" \vert{}\vert{} echo "MISSING: $dir"
done

echo "----------------------------------------"

# Q10. Server Array Processing
servers=(web01 app01 db01 cache01 backup01)
for index in "${!servers[@]}"; do
    echo "Index $index: ${servers[$index]}"
done

echo "----------------------------------------"

# Q11. Break and Continue Implementation
for number in {1..30}; do
    if (( number == 25 )); then
        echo "Reached 25; stopping."
        break
    fi
    if (( number % 3 == 0 )); then
        continue
    fi
    echo "$number"
done

echo "----------------------------------------"

# Q12. Command-Line Argument Validation
if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <username> <environment>"
    echo "Example: $0 gowrav qa"
else
    username=$1
    environment=$2
    echo "Username: $username"
    echo "Environment: $environment"
fi

echo "----------------------------------------"

# Q13. Reusable Server Health Function
CPU_WARNING_THRESHOLD=${CPU_WARNING_THRESHOLD:-70}
check_cpu() {
    local cpu=$1
    awk -v n="$cpu" -v limit="$CPU_WARNING_THRESHOLD" \
        'BEGIN { if (n ~ /^[0-9]+([.][0-9]+)?$/ && n <= limit && n >= 0) exit 0; exit 1 }'
}
read -rp "CPU utilization: " cpu
if check_cpu "$cpu"; then
    echo "CPU is within threshold"
else
    echo "CPU is above threshold or input is invalid"
fi

echo "----------------------------------------"

# Q14. Environment Variable Validation
APP_ENV=${APP_ENV:-}
APP_PORT=${APP_PORT:-8080}
case "$APP_ENV" in
    dev|qa|prod) echo "Environment: $APP_ENV" ;;
    *) echo "ERROR: Set APP_ENV to dev, qa, or prod." >&2 ;;
esac
if ! [[ "$APP_PORT" =~ ^[0-9]+$ ]] || (( APP_PORT < 1 || APP_PORT > 65535 )); then
    echo "ERROR: APP_PORT must be between 1 and 65535." >&2
else
    echo "Application port: $APP_PORT"
fi

echo "----------------------------------------"

# Q15. Timestamp-Based Logging
log_file=${1:-application.log}
log() {
    local level=$1
    shift
    printf '%s [%s] %s\n' "$(date '+\%Y-\%m-\%d \%H:\%M:\%S')" "$level" "$*" >> "$log_file"
}
log INFO "Application started"
log INFO "Configuration loaded"
log WARNING "High response time detected"
log ERROR "Database connection failed"
log INFO "Application stopped"
echo "Five events written to $log_file"

echo "----------------------------------------"

# Q16. Complete Server Health Monitoring
CPU_WARN=${CPU_WARN:-70}; CPU_CRIT=${CPU_CRIT:-85}
MEM_WARN=${MEM_WARN:-80}; MEM_CRIT=${MEM_CRIT:-90}
DISK_WARN=${DISK_WARN:-80}; DISK_CRIT=${DISK_CRIT:-90}
cpu=$(top -bn2 | awk -F'[, ]+' '/Cpu\(s\)/ {v=100-$8} END {printf "%.1f", v}')
mem=$(free | awk '/^Mem:/ {printf "%.1f", ($3/$2)*100}')
disk=$(df -P -x tmpfs -x devtmpfs | awk 'NR>1 {gsub(/%/,"",$5); if ($5+0>m) m=$5} END {print m+0}')
status=HEALTHY
for spec in "CPU:$cpu:$CPU_WARN:$CPU_CRIT" "MEMORY:$mem:$MEM_WARN:$MEM_CRIT" "DISK:$disk:$DISK_WARN:$DISK_CRIT"; do
    IFS=: read -r name value warn crit <<< "$spec"
    echo "$name utilization:$value%"
    if awk -v v="$value" -v c="$crit" 'BEGIN{exit !(v>=c)}'; then
        status=CRITICAL
    elif [[ "$status" != CRITICAL ]] && awk -v v="$value" -v w="$warn" 'BEGIN{exit !(v>=w)}'; then
        status=WARNING
    fi
done
echo "OVERALL STATUS: $status"

echo "----------------------------------------"

# Q17. Multiple Server SSH Connectivity Checker
input=${1:-servers.txt}
reachable=reachable.txt
unreachable=unreachable.txt
: > "$reachable"
: > "$unreachable"
if [[ -f "$input" ]]; then
    while IFS= read -r host || [[ -n "$host" ]]; do
        [[ -z "$host" \vert{}\vert{} "$host" == \#* ]] && continue
        if ssh -o BatchMode=yes -o ConnectTimeout=5 \
            -o StrictHostKeyChecking=accept-new "$host" 'true' </dev/null; then
            echo "$host" \vert{} tee -a "$reachable"
        else
            echo "$host" \vert{} tee -a "$unreachable"
        fi
    done < "$input"
    echo "Reachable list: $reachable"
    echo "Unreachable list: $unreachable"
fi

echo "----------------------------------------"

# Q18. Service Monitoring and Alerting
service=${1:-ssh}
log_file=${LOG_FILE:-/var/log/service-monitor.log}
admin_email=${ADMIN_EMAIL:-}
if systemctl is-active --quiet "$service"; then
    echo "$service is ACTIVE"
else
    message="$(date '+%F %T') ALERT: service $service is inactive on$(hostname)"
    echo "$message" \vert{} tee -a "$log_file"
    if [[ -n "$admin_email" ]] && command -v mail >/dev/null 2>&1; then
        printf '%s\n' "$message" | mail -s "Service alert: $service" "$admin_email"
    else
        echo "Email not sent: configure ADMIN_EMAIL and install/configure a mail transport." >&2
    fi
fi

echo "----------------------------------------"

# Q19. API Retry Automation
url=${1:-http://localhost}
max_attempts=5
delay=3
for ((attempt=1; attempt<=max_attempts; attempt++)); do
    code=$(curl -sS -L --connect-timeout 5 --max-time 15 \ -o /tmp/api-response.$$ -w '\%{http_code}' "$url")
    rc=$?
    if (( rc == 0 )) && [[ "$code" =~ ^2[0-9][0-9]$ ]]; then
        echo "SUCCESS: HTTP $code (attempt$attempt)"
        cat "/tmp/api-response.$$" rm -f "/tmp/api-response.$$"
        break
    fi
    echo "Attempt $attempt failed (curl=$rc, HTTP=${code:-none})"
    (( attempt < max_attempts )) && sleep "$delay" done rm -f "/tmp/api-response.$$"

echo "----------------------------------------"

# Q20. Application Log Analysis
log=${1:-application.log}
if [[ -f "$log" ]]; then
    echo "ERROR count:   $(grep -ci 'ERROR' "$log" || true)"
    echo "WARNING count: $(grep -ci 'WARNING' "$log" || true)"
    echo "INFO count:    $(grep -ci 'INFO' "$log" || true)"
    echo "Top 5 error messages:"
    grep -i 'ERROR' "$log" |
        sed -E 's/^.*ERROR[: ]*//' |
        sort | uniq -c | sort -nr | head -5
fi

echo "----------------------------------------"

# Q21. Old File Identification
dir=${1:-/tmp}
report=${2:-old-files-report.txt}
if [[ -d "$dir" ]]; then
    {
        echo "Files older than 7 days in $dir"
        find "$dir" -type f -mtime +7 -printf 'Name: %p | Size: %s bytes | Modified: %TY-%Tm-%Td %TH:%TM\n'
    } > "$report"
    echo "Report generated: $report"
fi

echo "----------------------------------------"

# Q22. Automated Directory Backup
src=${1:-/tmp}
dest=${2:-/tmp/backups}
if [[ -d "$src" ]]; then
    mkdir -p -- "$dest"
    name="$(basename "$src")_$(date +%Y%m%d_%H%M%S).tar.gz"
    archive="$dest/$name"
    if tar -czf "$archive" -C "$(dirname "$src")" "$(basename "$src")" &&
       tar -tzf "$archive" >/dev/null; then
        echo "Backup created and verified: $archive"
    else
        echo "Backup failed or archive is unreadable" >&2
    fi
fi

echo "----------------------------------------"

# Q23. SSL Certificate Expiry Monitoring
domain=${1:-example.com}
port=${2:-443}
expiry=$(timeout 15 openssl s_client -connect "${domain}:${port}" -servername "$domain" </dev/null 2>/dev/null |
    openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
if [[ -n "$expiry" ]]; then
    expiry_epoch=$(date -d "$expiry" +%s)
    now_epoch=$(date +%s)
    days_left=$(( (expiry_epoch - now_epoch) / 86400 ))
    echo "Domain: $domain"
    echo "Certificate expires: $expiry"
    echo "Days remaining: $days_left"
    if (( days_left < 0 )); then
        echo "CRITICAL: Certificate has expired"
    elif (( days_left <= 30 )); then
        echo "WARNING: Certificate expires within 30 days"
    else
        echo "OK: Certificate validity is greater than 30 days"
    fi
fi

echo "----------------------------------------"

# Q24. Deployment Configuration Validation
errors=0
case "${APP_ENV:-}" in dev|qa|prod) ;; *) echo "Invalid APP_ENV"; errors=$((errors+1));; esac
if ! [[ "${APP_PORT:-}" =~ ^[0-9]+$ ]] || (( APP_PORT < 1 || APP_PORT > 65535 )); then
    echo "Invalid APP_PORT"; errors=$((errors+1))
fi
[[ -r "${APP_CONFIG:-}" ]] || { echo "Config missing or unreadable: ${APP_CONFIG:-}"; errors=$((errors+1)); }
[[ -d "${APP_DIR:-}" && -w "${APP_DIR:-}" ]] || { echo "App directory missing or not writable: ${APP_DIR:-}"; errors=$((errors+1)); }
if (( errors > 0 )); then
    echo "VALIDATION FAILED: deployment stopped"
else
    echo "VALIDATION PASSED: safe to proceed with deployment"
fi

echo "----------------------------------------"

# Q25. CSV-Based Server Health Analysis
input=${1:-health.csv}
output=${2:-unhealthy-servers.csv}
CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
if [[ -f "$input" ]]; then
    awk -F, -v c="$CPU_LIMIT" -v m="$MEM_LIMIT" -v d="$DISK_LIMIT" '
    BEGIN { OFS=","; print "hostname,cpu,memory,disk,reason" }
    NR==1 { next }
    {
        reason=""
        if ($2+0 > c) reason=reason "CPU;"
        if ($3+0 > m) reason=reason "MEMORY;"
        if ($4+0 > d) reason=reason "DISK;"
        if (reason != "") print $1,$2,$3,$4,reason
    }' "$input" > "$output"
    echo "Unhealthy server report: $output"
fi

echo "----------------------------------------"

# Q26. Interactive Service Management Menu
allowed_services=(apache2 ssh)
read -rp "Enter approved service name: " service
approved=false
for item in "${allowed_services[@]}"; do
    [[ "$service" == "$item" ]] && approved=true
done
if [[ "$approved" == true ]]; then
    echo "1) Check  2) Start  3) Stop  4) Restart"
    read -rp "Choose an option: " choice
    case "$choice" in
        1) systemctl status "$service" --no-pager ;;
        2) sudo systemctl start "$service" ;;
        3) sudo systemctl stop "$service" ;;
        4) sudo systemctl restart "$service" ;;
        *) echo "Invalid option" ;;
    esac
else
    echo "Service is not approved."
fi

echo "----------------------------------------"

# Q27. Configuration File Comparison
old=${1:-old.conf}
new=${2:-new.conf}
report=${3:-config-diff.txt}
if [[ -f "$old" && -f "$new" ]]; then
    diff -u --label "OLD: $old" "$old" --label "NEW: $new" "$new" > "$report"
    rc=$?
    case "$rc" in
        0) echo "No differences found." ;;
        1) echo "Differences saved to $report (+: added, -: removed/old)." ;;
        *) echo "diff encountered an error." >&2 ;;
    esac
fi

echo "----------------------------------------"

# Q28. Automated Server Health Report
output=${1:-server-health.csv}
timestamp=$(date '+%Y-%m-%d %H:%M:%S')
hostname=$(hostname -f 2>/dev/null || hostname)
ip=$(hostname -I | awk '{print $1}')
uptime_text=$(uptime -p)
cpu=$(top -bn2 | awk -F'[, ]+' '/Cpu\(s\)/ {v=100-$8} END {printf "%.1f", v}')
memory=$(free | awk '/^Mem:/ {printf "%.1f", $3/$2*100}')
disk=$(df -P -x tmpfs -x devtmpfs | awk 'NR>1 {gsub(/%/,"",$5); if($5+0>m)m=$5} END{print m+0}')
if [[ ! -s "$output" ]]; then
    echo 'timestamp,hostname,ip,uptime,cpu_percent,memory_percent,max_disk_percent' > "$output"
fi
printf '"%s","%s","%s","%s",%s,%s,%s\n' \
    "$timestamp" "$hostname" "$ip" "$uptime_text" "$cpu" "$memory" "$disk" >> "$output"
echo "Report appended to $output"

echo "----------------------------------------"

# Q29. Website Availability Monitoring
input=${1:-urls.txt}
if [[ -f "$input" ]]; then
    while IFS= read -r url || [[ -n "$url" ]]; do
        [[ -z "$url" \vert{}\vert{} "$url" == \#* ]] && continue
        result=$(curl -L -sS -o /dev/null --connect-timeout 5 --max-time 15 \
            -w '%{http_code} %{time_total}' "$url")
        rc=$?
        if (( rc != 0 )); then
            echo "UNAVAILABLE $url (curl exit$rc)"
            continue
        fi
        read -r code seconds <<< "$result"
        if [[ "$code" =~ ^2|3 ]]; then
            awk -v u="$url" -v c="$code" -v t="$seconds" \
                'BEGIN {printf "AVAILABLE %s HTTP=%s time=%.3fs",u,c,t; if(t>2) printf " SLOW"; print ""}'
        else
            echo "UNAVAILABLE $url HTTP=$code response_time=${seconds}s"
        fi
    done < "$input"
fi

echo "----------------------------------------"

# Q30. Scheduled Daily Log Report
log=${1:-application.log}
report_dir=${2:-"$HOME/log-reports"}
mkdir -p "$report_dir"
yesterday=$(date -d 'yesterday' '+%Y-%m-%d')
report="$report_dir/log-report-$yesterday.txt"
if [[ -f "$log" ]]; then
    {
        echo "Log summary for $yesterday"
        grep "^$yesterday" "$log" | awk '
            /ERROR/ {e++}
            /WARNING/ {w++}
            END {printf "Errors: %d\nWarnings: %d\n",e,w}'
    } > "$report"
    echo "Report generated:


#!/bin/bash

# Q31. Multi-Server Health Monitoring Automation
input=${1:-servers.txt}
report=${2:-multi-server-health.csv}
echo 'server,uptime,cpu_percent,memory_percent,disk_percent,status' > "$report"
if [[ -f "$input" ]]; then
    while IFS= read -r host || [[ -n "$host" ]]; do
        [[ -z "$host" || "$host" == \#* ]] && continue
        remote='
          up=$(uptime -p | tr "," ";")
          cpu=$(top -bn2 | awk -F"[, ]+" "/Cpu\\(s\\)/ {v=100-\\$8} END {printf \"%.1f\",v}")
          mem=$(free | awk "/^Mem:/ {printf \"%.1f\",\\$3/\\$2*100}")
          disk=$(df -P -x tmpfs -x devtmpfs | awk "NR>1 {gsub(/%/,\"\",\\$5); if(\\$5+0>m)m=\\$5} END{print m+0}")
          printf "%s|%s|%s|%s" "$up" "$cpu" "$mem" "$disk"
        '
        result=$(timeout 20 ssh -o BatchMode=yes -o ConnectTimeout=5 "$host" "$remote" 2>/dev/null)
        if [[ $? -eq 0 && -n "$result" ]]; then
            IFS='|' read -r up cpu mem disk <<< "$result"
            status=HEALTHY
            awk -v c="$cpu" -v m="$mem" -v d="$disk" 'BEGIN{exit !(c>85 || m>90 || d>90)}' && status=CRITICAL
            if [[ "$status" == HEALTHY ]]; then
                awk -v c="$cpu" -v m="$mem" -v d="$disk" 'BEGIN{exit !(c>70 || m>80 || d>80)}' && status=WARNING
            fi
            printf '"%s","%s",%s,%s,%s,%s\n' "$host" "$up" "$cpu" "$mem" "$disk" "$status" >> "$report"
        else
            printf '"%s",,,,,UNREACHABLE\n' "$host" >> "$report"
            echo "Could not collect metrics from $host; continuing."
        fi
    done < "$input"
    echo "Consolidated report: $report"
fi

echo "----------------------------------------"

# Q32. Automated Log Rotation and Retention
LOG_DIR=${LOG_DIR:-/var/log/myapp}
ARCHIVE_DIR=${ARCHIVE_DIR:-/var/log/myapp/archive}
DAYS_OLD=${DAYS_OLD:-7}
KEEP_DAYS=${KEEP_DAYS:-30}
DRY_RUN=${DRY_RUN:-true}
LOG_FILE=${LOG_FILE:-/tmp/log-rotation.log}
log_rot() { echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE"; }
if [[ -d "$LOG_DIR" ]]; then
    mkdir -p "$ARCHIVE_DIR"
    while IFS= read -r -d '' file; do
        base=$(basename "$file")
        archive="$ARCHIVE_DIR/${base}_$(date -r "$file" +%Y%m%d).gz"
        if [[ "$DRY_RUN" == true ]]; then
            log_rot "DRY RUN: would compress $file to $archive"
        else
            if gzip -c -- "$file" > "$archive" && gzip -t "$archive"; then
                log_rot "Archived $file"
                rm -- "$file" && log_rot "Removed archived source $file"
            else
                log_rot "ERROR: archive verification failed for $file"
                rm -f -- "$archive"
            fi
        fi
    done < <(find "$LOG_DIR" -maxdepth 1 -type f -name '*.log.*' -mtime +"$DAYS_OLD" -print0)
    while IFS= read -r -d '' archive; do
        if [[ "$DRY_RUN" == true ]]; then
            log_rot "DRY RUN: would delete expired archive $archive"
        else
            rm -- "$archive" && log_rot "Deleted expired archive $archive"
        fi
    done < <(find "$ARCHIVE_DIR" -maxdepth 1 -type f -name '*.gz' -mtime +"$KEEP_DAYS" -print0)
fi

echo "----------------------------------------"

# Q33. AWS EC2 Inventory Automation
REGIONS=${REGIONS:-"ap-south-1"}
OUTPUT=${OUTPUT:-ec2-inventory.csv}
echo 'region,instance_id,name,instance_type,state,availability_zone,tags_json' > "$OUTPUT"
for region in $REGIONS; do
    echo "Collecting region: $region" >&2
    aws ec2 describe-instances --region "$region" \
      --query 'Reservations[].Instances[].[InstanceId,Tags[?Key==`Name`]|[0].Value,InstanceType,State.Name,Placement.AvailabilityZone,Tags]' \
      --output json |
    jq -r --arg region "$region" '
      .[] | [
        $region,
        .[0],
        (.[1] // ""),
        .[2],
        .[3],
        .[4],
        ((.[5] // []) | tojson)
      ] | @csv' >> "$OUTPUT"
done
echo "Inventory saved to $OUTPUT"

echo "----------------------------------------"

# Q34. AWS Unattached EBS Volume Audit
REGIONS=${REGIONS:-"ap-south-1"}
RATE_Gp3=${RATE_Gp3:-0.08}
RATE_Gp2=${RATE_Gp2:-0.10}
RATE_St1=${RATE_St1:-0.045}
RATE_Sc1=${RATE_Sc1:-0.025}
RATE_IO1=${RATE_IO1:-0.125}
RATE_IO2=${RATE_IO2:-0.125}
RATE_STANDARD=${RATE_STANDARD:-0.05}
OUTPUT=${OUTPUT:-unattached-ebs-audit.csv}
echo 'region,volume_id,size_gib,volume_type,create_time,estimated_monthly_usd' > "$OUTPUT"
for region in $REGIONS; do
  aws ec2 describe-volumes --region "$region" \
    --filters Name=status,Values=available --output json |
  jq -r --arg region "$region" \
    --arg gp3 "$RATE_Gp3" --arg gp2 "$RATE_Gp2" \
    --arg st1 "$RATE_St1" --arg sc1 "$RATE_Sc1" \
    --arg io1 "$RATE_IO1" --arg io2 "$RATE_IO2" \
    --arg standard "$RATE_STANDARD" '
    .Volumes[] |
    . as $v |
    (if .VolumeType=="gp3" then ($gp3|tonumber)
     elif .VolumeType=="gp2" then ($gp2|tonumber)
     elif .VolumeType=="st1" then ($st1|tonumber)
     elif .VolumeType=="sc1" then ($sc1|tonumber)
     elif .VolumeType=="io1" then ($io1|tonumber)
     elif .VolumeType=="io2" then ($io2|tonumber)
     elif .VolumeType=="standard" then ($standard|tonumber)
     else 0 end) as $rate |
    [$region,.VolumeId,.Size,.VolumeType,.CreateTime,
     (($v.Size * $rate)|tostring)] | @csv' >> "$OUTPUT"
done
echo "Review report saved to $OUTPUT"
echo "NOTE: estimates exclude IOPS, throughput, snapshots, taxes, and pricing differences."

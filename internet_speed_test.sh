#!/usr/bin/env bash
# Internet speed test from the terminal: download, upload, ping and HTTP response time.
# Author: Fahad ALGhathbar (فهد الغثبر) — MIT Licence
# Repository: https://github.com/fahad4x4/measure-internet

set -uo pipefail

VERSION="1.1.0"
PROG=${0##*/}

# Cloudflare's public speed test endpoints
DOWN_URL="https://speed.cloudflare.com/__down?bytes="
UP_URL="https://speed.cloudflare.com/__up"

SIZE="normal"
PING_HOST="google.com"
HTTP_URL="https://www.google.com"
JSON=0
QUIET=0

# ---------- colours: only on a terminal, and never when NO_COLOR is set ----------
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_OK=$'\033[0;32m'; C_WARN=$'\033[1;33m'; C_ERR=$'\033[0;31m'; C_N=$'\033[0m'
else
    C_OK=""; C_WARN=""; C_ERR=""; C_N=""
fi

note() { if (( QUIET == 0 && JSON == 0 )); then printf '%s\n' "$*"; fi; return 0; }
ok()   { if (( QUIET == 0 && JSON == 0 )); then printf '%s%s%s\n' "$C_OK" "$*" "$C_N"; fi; return 0; }
warn() { if (( JSON == 0 )); then printf '%s%s%s\n' "$C_WARN" "$*" "$C_N" >&2; else NOTES+=("$*"); fi; return 0; }
die()  { if (( JSON == 0 )); then printf '%s%s%s\n' "$C_ERR" "$*" "$C_N" >&2; else NOTES+=("$*"); fi; exit 1; }

usage() {
    cat <<EOF
${PROG} ${VERSION} — measure download, upload, ping and HTTP response time

Usage: ${PROG} [options]

Options:
  -h, --help          show this help and exit
  -V, --version       show the version and exit
  -s, --size SIZE     test size: small (10 MB), normal (25 MB), large (100 MB)
      --host HOST     host used for the ping test (default: google.com)
      --url URL       URL used for the response-time test (default: https://www.google.com)
      --json          print one JSON object instead of the report
  -q, --quiet         print the result lines only

Exit codes:
  0  every test ran
  1  the download test failed (the core measurement)
  2  finished, but at least one test failed or was cut short
EOF
}

while (( $# )); do
    case $1 in
        -h|--help)    usage; exit 0 ;;
        -V|--version) printf '%s %s\n' "$PROG" "$VERSION"; exit 0 ;;
        -s|--size)    [[ -n "${2:-}" ]] || die "--size needs a value: small, normal or large"; SIZE=$2; shift ;;
        --size=*)     SIZE=${1#*=} ;;
        --host)       [[ -n "${2:-}" ]] || die "--host needs a hostname"; PING_HOST=$2; shift ;;
        --host=*)     PING_HOST=${1#*=} ;;
        --url)        [[ -n "${2:-}" ]] || die "--url needs a URL"; HTTP_URL=$2; shift ;;
        --url=*)      HTTP_URL=${1#*=} ;;
        --json)       JSON=1 ;;
        -q|--quiet)   QUIET=1 ;;
        *)            die "Unknown option: $1 (try: $PROG --help)" ;;
    esac
    shift
done

case $SIZE in
    small)  DOWN_BYTES=10000000;  UP_BYTES=5000000;  TIMEOUT=30 ;;
    normal) DOWN_BYTES=25000000;  UP_BYTES=10000000; TIMEOUT=60 ;;
    large)  DOWN_BYTES=100000000; UP_BYTES=25000000; TIMEOUT=180 ;;
    *)      die "Unknown size: $SIZE (use: small, normal, large)" ;;
esac

for tool in curl ping awk; do
    command -v "$tool" > /dev/null 2>&1 || die "$tool is not installed"
done

NOTES=()
DOWN_BPS=""; DOWN_GOT=""; UP_BPS=""; UP_GOT=""; PING_AVG=""; PING_LOSS=""; HTTP_MS=""
failures=0

# bytes per second -> "<n> Mbit/s" and "<n> MB/s"
mbits() { awk -v b="${1:-0}" 'BEGIN { printf "%.2f", b * 8 / 1000000 }'; }
mbytes() { awk -v b="${1:-0}" 'BEGIN { printf "%.2f", b / 1000000 }'; }
human_mb() { awk -v b="${1:-0}" 'BEGIN { printf "%.1f", b / 1000000 }'; }
avg2() { awk '{ s += $1; n++ } END { if (n) printf "%.2f", s / n }' <<<"$1"; }

# ---------- download ----------
note "Measuring download speed ($(human_mb "$DOWN_BYTES") MB)..."
for _ in 1 2; do
    if out=$(curl -sS -o /dev/null --max-time "$TIMEOUT" \
             -w '%{speed_download} %{size_download}' "${DOWN_URL}${DOWN_BYTES}" 2>/dev/null) \
       && [[ -n "$out" ]]; then
        DOWN_BPS=${out%% *}
        DOWN_GOT=${out##* }
        break
    fi
done
if [[ -z "$DOWN_BPS" ]]; then
    warn "Download test failed (no response from speed.cloudflare.com)."
    failures=$(( failures + 1 ))
elif awk -v got="$DOWN_GOT" -v want="$DOWN_BYTES" 'BEGIN { exit !(got < want * 0.98) }'; then
    warn "Download measurement cut short: got $(human_mb "$DOWN_GOT") MB of $(human_mb "$DOWN_BYTES") MB, the speed reads low."
    failures=$(( failures + 1 ))
fi

# ---------- upload ----------
note "Measuring upload speed ($(human_mb "$UP_BYTES") MB)..."
for _ in 1 2; do
    if out=$(head -c "$UP_BYTES" /dev/zero | curl -sS -o /dev/null --max-time "$TIMEOUT" \
             -w '%{speed_upload} %{size_upload}' -X POST --data-binary @- "$UP_URL" 2>/dev/null) \
       && [[ -n "$out" ]]; then
        UP_BPS=${out%% *}
        UP_GOT=${out##* }
        break
    fi
done
if [[ -z "$UP_BPS" ]]; then
    warn "Upload test failed (no response from speed.cloudflare.com)."
    failures=$(( failures + 1 ))
elif awk -v got="$UP_GOT" -v want="$UP_BYTES" 'BEGIN { exit !(got < want * 0.98) }'; then
    warn "Upload measurement cut short: sent $(human_mb "$UP_GOT") MB of $(human_mb "$UP_BYTES") MB."
    failures=$(( failures + 1 ))
fi

# ---------- ping ----------
note "Measuring ping to $PING_HOST..."
ping_out=$(ping -c 10 -W 2 "$PING_HOST" 2>/dev/null)
PING_AVG=$(awk -F'/' '/rtt|round-trip/ { print $5; exit }' <<<"$ping_out")
[[ -n "$PING_AVG" ]] && PING_AVG=$(awk -v v="$PING_AVG" 'BEGIN { printf "%.1f", v }')
PING_LOSS=$(awk -F',' '/packet loss/ { print $3; exit }' <<<"$ping_out" | tr -dc '0-9')
if [[ -z "$PING_AVG" ]]; then
    warn "Ping failed: $PING_HOST did not answer."
    failures=$(( failures + 1 ))
fi

# ---------- HTTP response time (3 tries) ----------
note "Measuring response time from $HTTP_URL..."
samples=""
for _ in 1 2 3; do
    if t=$(curl -sS -o /dev/null --max-time 15 -w '%{time_total}' "$HTTP_URL" 2>/dev/null) && [[ -n "$t" ]]; then
        samples+="$t"$'\n'
    fi
done
if [[ -n "$samples" ]]; then
    HTTP_MS=$(awk -v s="$(avg2 "$samples")" 'BEGIN { printf "%.0f", s * 1000 }')
else
    warn "Response-time test failed: $HTTP_URL did not answer."
    failures=$(( failures + 1 ))
fi

# ---------- output ----------
json_num() { if [[ -n "$1" ]]; then printf '%s' "$1"; else printf 'null'; fi; }

if (( JSON )); then
    notes_json=""
    for n in ${NOTES[@]+"${NOTES[@]}"}; do
        notes_json+="${notes_json:+,}\"${n//\"/\\\"}\""
    done
    printf '{"version":"%s","size":"%s","download_mbps":%s,"download_MBps":%s,"download_bytes":%s,"upload_mbps":%s,"upload_MBps":%s,"upload_bytes":%s,"ping_ms":%s,"ping_loss_pct":%s,"http_ms":%s,"notes":[%s]}\n' \
        "$VERSION" "$SIZE" \
        "$(json_num "$([[ -n "$DOWN_BPS" ]] && mbits "$DOWN_BPS")")" \
        "$(json_num "$([[ -n "$DOWN_BPS" ]] && mbytes "$DOWN_BPS")")" \
        "$(json_num "$DOWN_GOT")" \
        "$(json_num "$([[ -n "$UP_BPS" ]] && mbits "$UP_BPS")")" \
        "$(json_num "$([[ -n "$UP_BPS" ]] && mbytes "$UP_BPS")")" \
        "$(json_num "$UP_GOT")" \
        "$(json_num "$PING_AVG")" \
        "$(json_num "$PING_LOSS")" \
        "$(json_num "$HTTP_MS")" \
        "$notes_json"
else
    note ""
    if [[ -n "$DOWN_BPS" ]]; then
        ok "Download:  $(mbits "$DOWN_BPS") Mbit/s  ($(mbytes "$DOWN_BPS") MB/s)"
        note "           $(human_mb "$DOWN_GOT") MB transferred"
    else
        printf '%sDownload:  failed%s\n' "$C_ERR" "$C_N"
    fi
    if [[ -n "$UP_BPS" ]]; then
        ok "Upload:    $(mbits "$UP_BPS") Mbit/s  ($(mbytes "$UP_BPS") MB/s)"
        note "           $(human_mb "$UP_GOT") MB sent"
    else
        printf '%sUpload:    failed%s\n' "$C_ERR" "$C_N"
    fi
    if [[ -n "$PING_AVG" ]]; then
        ok "Ping:      ${PING_AVG} ms average${PING_LOSS:+ to $PING_HOST (${PING_LOSS}% loss)}"
    else
        printf '%sPing:      failed%s\n' "$C_ERR" "$C_N"
    fi
    if [[ -n "$HTTP_MS" ]]; then
        ok "Response:  ${HTTP_MS} ms average (3 tries, $HTTP_URL)"
    else
        printf '%sResponse:  failed%s\n' "$C_ERR" "$C_N"
    fi
fi

# ---------- exit code ----------
if [[ -z "$DOWN_BPS" ]]; then
    exit 1
elif (( failures > 0 )); then
    exit 2
fi
exit 0

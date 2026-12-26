#!/usr/bin/env bash
# Writes rate.json with today's AED to INR rate. The API key comes from a GitHub secret
# and is never printed or written to a file.
set -uo pipefail
out="${1:?usage: get-rate.sh OUTPUT_FILE}"

save() { # reads the API answer, keeps only the rate and its time
  jq -ce "select(.result == \"success\") | {rate: ($1), updated: .time_last_update_unix}
    | select((.rate | type) == \"number\" and .rate > 1 and .rate < 1000)" > "$out.tmp" 2>/dev/null \
    && mv "$out.tmp" "$out"
}

show() { # prints the published rate in the log, times in Dubai
  local at; at=$(TZ=Asia/Dubai date -d "@$(jq -r .updated "$out")" '+%-d %b %Y, %-I:%M %p')
  echo "1 AED = $(jq -r .rate "$out") INR"
  echo "Set by the API: $at Dubai time"
  echo "Fetched:        $(TZ=Asia/Dubai date '+%-d %b %Y, %-I:%M %p') Dubai time"
}

if [ -n "${EXCHANGE_RATE_API_KEY:-}" ]; then
  # the address is passed on stdin so the key does not show in the process list
  if printf 'url = "https://v6.exchangerate-api.com/v6/%s/pair/AED/INR"\n' "$EXCHANGE_RATE_API_KEY" \
      | curl -fs --max-time 20 --retry 2 -K - 2>/dev/null | save .conversion_rate; then
    echo "Rate saved using the API key."; show; exit 0
  fi
  echo "::warning::The API key did not return a rate. Check the EXCHANGE_RATE_API_KEY secret. Trying the open link."
else
  echo "No API key set. Using the open link."
fi
if curl -fs --max-time 20 --retry 2 https://open.er-api.com/v6/latest/AED | save .rates.INR; then
  echo "Rate saved from the open link."; show; exit 0
fi
rm -f "$out.tmp"
echo "::warning::No rate today. The page will look it up by itself."

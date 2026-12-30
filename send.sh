#!/usr/bin/env bash
# Sends one text through AgentSMS. Fails the step, with the reason, if it isn't accepted.
set -u

if [ -z "${AGENTSMS_KEY:-}" ]; then
  echo "::error title=AgentSMS::No key. Save your AgentSMS key as a repository secret and pass it as api-key. Runs started from a fork or by Dependabot don't get secrets."
  exit 1
fi

message="${AGENTSMS_MESSAGE:-}"
if [ -z "$message" ]; then
  message="$GITHUB_WORKFLOW failed on $GITHUB_REF_NAME: $GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID"
fi

args=(--data-urlencode "message=$message")
if [ -n "${AGENTSMS_TO:-}" ]; then
  args+=(--data-urlencode "to=$AGENTSMS_TO")
fi

reply="$(mktemp)"
trap 'rm -f "$reply"' EXIT

# No automatic retry: a retry after a slow reply could send the same text twice.
status=$(curl -sS --max-time 30 -o "$reply" -w '%{http_code}' \
  "${AGENTSMS_URL:-https://agentsms.dev}/api/v1/send" \
  -H "Authorization: Bearer $AGENTSMS_KEY" "${args[@]}")

case "$status" in
  2??) echo "Text sent." ;;
  *)
    reason=$(grep -o '"error"[[:space:]]*:[[:space:]]*"[^"]*"' "$reply" | head -n 1 | cut -d '"' -f 4)
    echo "::error title=AgentSMS::Text not sent (${status}). ${reason:-No reason was given.}"
    exit 1
    ;;
esac

#!/bin/sh -eu
# Usage: trigger-ci.sh URL [BRANCH]
#
# Submit the triaged revision to the Buildbot at URL, under the identity the master
# reports to Patchwork, on BRANCH of git_url, else on git_base.
url=${1:?usage: trigger-ci.sh URL [BRANCH]}
jq --arg owner "${SASHING_OWNER:?}" --arg branch "${2:-}" \
    '{jsonrpc: "2.0", method: "force", id: 1, params: {
      builderNames: ["series"], branch: $branch,
      msgid: ((.cover_letter // .patches[0]).msgid | ltrimstr("<") | rtrimstr(">")),
      username: $owner, reason: "patchwork series \(.id)"}}' "$PW_TRIAGE_BOT_JSON" |
    curl -fsS -H 'Content-Type: application/json' -d @- "${url%/}/api/v2/forceschedulers/series" |
    jq -e '.result // false'

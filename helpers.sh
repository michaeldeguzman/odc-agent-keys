# Helper functions for calling the OutSystems MCP from a terminal.
# Needs curl, jq and odc-mcp-token.sh in the same folder.
#
# Set your tenant and client first, then load this file:
#   T=YOUR_TENANT
#   ID=CLIENT_ID
#   source ./helpers.sh

S=./odc-mcp-token.sh
H2="Content-Type: application/json"
H3="Accept: application/json, text/event-stream"
F='.result.content[0].text // .error.message'

# newtoken: get a token for the API client. Tokens last 12 hours.
newtoken() {
  J=$(ODC_TENANT=$T ODC_CLIENT_ID=$ID $S)
  AUTH=$(echo "$J" | jq -r .Authorization)
  H1="Authorization: $AUTH"
  case "$AUTH" in
    Bearer*) echo "token: ok" ;;
    *) echo "token: failed" ;;
  esac
}

# mcp BODY: send a raw request to the MCP server.
mcp() {
  curl -s -H "$H1" -H "$H2" -H "$H3" \
    -d "$1" "https://$T/mcp"
}

# full TOOL ARGUMENTS: call one tool and print its reply.
full() {
  local a='{"jsonrpc":"2.0","id":6,'
  local b='"method":"tools/call","params":'
  local c="{\"name\":\"$1\",\"arguments\":$2}"
  mcp "$a$b$c}" | jq -r "$F"
}

# pick REPLY FILTER: print one value from a reply. If it isn't there, show the reply.
pick() {
  printf '%s' "$1" | jq -er "$2" 2>/dev/null && return 0
  printf 'failed: %s\n' "$1" >&2
  return 1
}

# newsession: open a Mentor session.
newsession() {
  R=$(full mentor_start_session '{}')
  SID=$(pick "$R" .sessionId) || { SID=; return 1; }
  echo "session: $SID"
}

# ask MESSAGE: send a message to Mentor in the open session.
# Don't use double quotes inside the message.
ask() {
  local a="{\"sessionId\":\"$SID\",\"message\":\"$1\"}"
  R=$(full mentor_prompt "$a")
  RID=$(pick "$R" .runId) || { RID=; return 1; }
  echo "run: $RID"
}

# appkey APP: print the key of an app, by its exact name.
appkey() {
  R=$(full app_list "{\"search\":\"$1\",\"limit\":500}")
  pick "$R" ".results[] | select(.name==\"$1\") | .assetKey"
}

# live APP: show the revision that is live in Development.
# For another stage, set STAGE first, for example STAGE=Test
live() {
  R=$(full env_list '{}')
  E=$(pick "$R" ".results[] | select(.name==\"${STAGE:-Development}\") | .key") || return 1
  K=$(appkey "$1") || return 1
  R=$(full env_app "{\"env_key\":\"$E\",\"key\":\"$K\"}")
  pick "$R" .revision > /dev/null || return 1
  printf '%s' "$R" | jq '{revision, deploymentDateTime}'
}

# check FILE: save the last run to FILE, then show its status and Mentor's reply.
check() {
  local b="{\"sessionId\":\"$SID\",\"runId\":\"$RID\""
  full mentor_get_run "$b,\"cursor\":0}" > "$1"
  pick "$(cat "$1")" .status > /dev/null || return 1
  jq '{status, result}' "$1"
  jq -r '.. | strings' "$1" \
    | grep '"MsgType":"text"'
}

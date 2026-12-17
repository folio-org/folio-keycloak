#!/bin/bash

set -euo pipefail

KEYCLOAK_URL=${KEYCLOAK_URL:-"http://keycloak:8080"}
ADMIN_USER="${1:?Usage: $0 <admin_username> <admin_password>}"
ADMIN_PASS="${2:?Usage: $0 <admin_username> <admin_password>}"
LOGIN_CLIENT_SUFFIX=${KC_LOGIN_CLIENT_SUFFIX:-"-login-application"}
IMPERSONATION_CLIENT=${KC_IMPERSONATION_CLIENT:-"impersonation-client"}
MAPPER_NAME="audience mapper"

get_token() {
  local response token error_msg
  response=$(curl -sS -X POST "${KEYCLOAK_URL}/realms/master/protocol/openid-connect/token" \
    --data-urlencode "username=${ADMIN_USER}" \
    --data-urlencode "password=${ADMIN_PASS}" \
    -d 'grant_type=password' \
    -d 'client_id=admin-cli') || {
    echo "ERROR: Cannot reach Keycloak at ${KEYCLOAK_URL}" >&2
    exit 1
  }

  token=$(jq -r '.access_token // empty' <<< "$response")
  if [[ -z "$token" ]]; then
    error_msg=$(jq -r '.error_description // empty' <<< "$response" 2>/dev/null || true)
    echo "ERROR: Failed to retrieve admin token. Please check username/password." >&2
    [[ -n "$error_msg" ]] && echo "Details: $error_msg" >&2
    exit 1
  fi
  echo "$token"
}

# Adds the audience mapper used by Keycloak 26.6+ token introspection to the client.
# The mapper puts the login client id into the 'aud' claim, the same way mgr-tenants does for new tenants.
# A missing client is an error, unless the fifth argument is 'optional'.
add_audience_mapper() {
  local realm=$1 client_id=$2 audience=$3 token=$4 missing=${5:-required}
  local response code body client_uuid mappers_url

  response=$(curl -s -w "%{http_code}" -H "Authorization: Bearer $token" \
    "${KEYCLOAK_URL}/admin/realms/${realm}/clients?clientId=${client_id}")
  code="${response: -3}"
  body="${response%???}"
  if [[ "$code" != "200" ]]; then
    echo "ERROR: Failed to find client '$client_id' in realm '$realm' (HTTP $code)" >&2
    return 1
  fi

  client_uuid=$(jq -r '.[0].id // empty' <<< "$body") || {
    echo "ERROR: Unexpected response while looking up client '$client_id' in realm '$realm'" >&2
    return 1
  }
  if [[ -z "$client_uuid" && "$missing" == "optional" ]]; then
    echo "  Warning: client '$client_id' not found in realm '$realm', skipping" >&2
    return 0
  fi
  if [[ -z "$client_uuid" ]]; then
    echo "ERROR: Client '$client_id' not found in realm '$realm'. Check KC_LOGIN_CLIENT_SUFFIX." >&2
    return 1
  fi

  mappers_url="${KEYCLOAK_URL}/admin/realms/${realm}/clients/${client_uuid}/protocol-mappers/models"
  response=$(curl -s -w "%{http_code}" -H "Authorization: Bearer $token" "$mappers_url")
  code="${response: -3}"
  body="${response%???}"
  if [[ "$code" != "200" ]]; then
    echo "ERROR: Failed to read protocol mappers of client '$client_id' in realm '$realm' (HTTP $code)" >&2
    return 1
  fi

  if jq -e --arg name "$MAPPER_NAME" 'any(.[]; .name == $name)' <<< "$body" > /dev/null; then
    if jq -e --arg name "$MAPPER_NAME" --arg audience "$audience" '
        .[] | select(.name == $name) | .config
        | .["included.client.audience"] == $audience
          and .["access.token.claim"] == "true"
          and .["lightweight.claim"] == "true"
          and .["introspection.token.claim"] == "true"' <<< "$body" > /dev/null; then
      echo "  '$MAPPER_NAME' already exists in client '$client_id', skipping"
      return 0
    fi
    echo "ERROR: '$MAPPER_NAME' in client '$client_id' (realm '$realm') differs from the expected one" \
      "(audience '$audience'; access token, lightweight and introspection claims on). Left unchanged, fix it manually." >&2
    return 1
  fi

  response=$(curl -s -w "%{http_code}" -X POST -H "Authorization: Bearer $token" \
    -H "Content-Type: application/json" --data @- "$mappers_url" <<EOF
{
  "name": "${MAPPER_NAME}",
  "protocol": "openid-connect",
  "protocolMapper": "oidc-audience-mapper",
  "config": {
    "included.client.audience": "${audience}",
    "id.token.claim": "false",
    "access.token.claim": "true",
    "userinfo.token.claim": "false",
    "lightweight.claim": "true",
    "introspection.token.claim": "true"
  }
}
EOF
  )
  code="${response: -3}"
  if [[ "$code" != "201" ]]; then
    echo "ERROR: Failed to add '$MAPPER_NAME' to client '$client_id' in realm '$realm' (HTTP $code): ${response%???}" >&2
    return 1
  fi
  echo "  Added '$MAPPER_NAME' to client '$client_id'"
}

TOKEN=$(get_token)
response=$(curl -s -w "%{http_code}" -H "Authorization: Bearer $TOKEN" \
  "${KEYCLOAK_URL}/admin/realms?briefRepresentation=true")
if [[ "${response: -3}" != "200" ]]; then
  echo "ERROR: Failed to list realms (HTTP ${response: -3})" >&2
  exit 1
fi
REALMS=()
while IFS= read -r realm; do
  REALMS+=("$realm")
done < <(jq -r '.[].realm' <<< "${response%???}")

failures=0
for realm in "${REALMS[@]}"; do
  [[ "$realm" == "master" ]] && continue
  echo "Processing realm: $realm"
  # The admin-cli token lives 60 seconds by default, so get a fresh one for each realm
  TOKEN=$(get_token)
  login_client="${realm}${LOGIN_CLIENT_SUFFIX}"
  # Without the login client the audience is unknown, so the impersonation client is skipped too
  if add_audience_mapper "$realm" "$login_client" "$login_client" "$TOKEN"; then
    add_audience_mapper "$realm" "$IMPERSONATION_CLIENT" "$login_client" "$TOKEN" optional || failures=$((failures + 1))
  else
    failures=$((failures + 1))
  fi
done

if [[ $failures -gt 0 ]]; then
  echo "Done with $failures error(s), see the messages above. The script is safe to run again." >&2
  exit 1
fi
echo "All done."

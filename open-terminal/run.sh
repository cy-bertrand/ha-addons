#!/usr/bin/env bash
# Point d'entrée de l'app Home Assistant « Open Terminal ».
#
#   1. rend le workspace persistant (/home/user -> /data/home) ;
#   2. traduit les options de l'app (/data/options.json) en variables
#      d'environnement Open Terminal ;
#   3. n'expose l'accès à Home Assistant que si l'option `ha_access` est active
#      et qu'un jeton d'accès longue durée a été fourni ;
#   4. cède la main au point d'entrée officiel de l'image, en tant que `user`.
set -euo pipefail

OPTIONS_FILE="/data/options.json"
DATA_HOME="/data/home"
APP_USER="user"
HA_HELPER="$DATA_HOME/.local/bin/ha"

log() { printf '[open-terminal] %s\n' "$*"; }

# Lit une option ; renvoie une chaîne vide si elle est absente.
option() {
    local key="$1"

    if [ ! -r "$OPTIONS_FILE" ]; then
        return 0
    fi

    jq -r --arg key "$key" \
        'if .[$key] == null then "" else (.[$key] | tostring) end' \
        "$OPTIONS_FILE" 2>/dev/null || true
}

# Installe le client REST Home Assistant dans le PATH du terminal.
write_ha_helper() {
    cat > "$HA_HELPER" <<'HELPER'
#!/usr/bin/env bash
# Client REST minimal pour Home Assistant, installé par l'app Open Terminal.
set -euo pipefail

: "${HA_URL:?Accès Home Assistant désactivé (option ha_access)}"
: "${HA_TOKEN:?Accès Home Assistant désactivé (option ha_access)}"

api() {  # api <méthode> <chemin> [corps JSON]
    local method="$1" path="$2" body="${3-}"

    if [ -n "$body" ]; then
        curl -fsS -X "$method" \
            -H "Authorization: Bearer $HA_TOKEN" \
            -H 'Content-Type: application/json' \
            -d "$body" "${HA_URL}${path}"
    else
        curl -fsS -X "$method" \
            -H "Authorization: Bearer $HA_TOKEN" \
            "${HA_URL}${path}"
    fi
}

cmd="${1:-help}"
if [ $# -gt 0 ]; then
    shift
fi

case "$cmd" in
    states)
        api GET /api/states | jq -r '.[] | "\(.entity_id)\t\(.state)"'
        ;;
    state)
        api GET "/api/states/${1:?entity_id manquant}" | jq .
        ;;
    call)
        service="${1:?service manquant (ex. light.turn_on)}"
        shift
        body="${1-}"
        if [ -z "$body" ]; then
            body='{}'
        fi
        api POST "/api/services/$(printf '%s' "$service" | tr '.' '/')" "$body" | jq .
        ;;
    get)
        api GET "${1:?chemin manquant (ex. /api/config)}" | jq .
        ;;
    post)
        path="${1:?chemin manquant}"
        shift
        body="${1-}"
        if [ -z "$body" ]; then
            body='{}'
        fi
        api POST "$path" "$body" | jq .
        ;;
    *)
        cat <<'USAGE'
ha — client REST minimal pour Home Assistant

  ha states                            liste toutes les entités et leur état
  ha state <entity_id>                 détail d'une entité
  ha call <domaine.service> '<json>'   appelle un service
  ha get <chemin>                      GET brut sur l'API (ex. /api/config)
  ha post <chemin> '<json>'            POST brut sur l'API
USAGE
        ;;
esac
HELPER
    chmod 0755 "$HA_HELPER"
}

cd /

API_KEY="$(option api_key)"
HA_ACCESS="$(option ha_access)"
HA_TOKEN="$(option ha_token)"
HA_URL="$(option ha_url)"
EXECUTE_TIMEOUT="$(option execute_timeout)"

# --- 1. Workspace persistant -------------------------------------------------
# L'image fournit /home/user dans sa couche : tout ce qui y est écrit disparaît
# à chaque mise à jour de l'app. On le remplace par un lien vers /data, seul
# volume conservé, et on adopte /data/home comme HOME.
mkdir -p "$DATA_HOME"

if [ ! -L /home/user ]; then
    rm -rf /home/user
    ln -s "$DATA_HOME" /home/user
fi

chown -h "$APP_USER:$APP_USER" /home/user 2>/dev/null || true
chown -R "$APP_USER:$APP_USER" "$DATA_HOME" 2>/dev/null || true
export HOME="$DATA_HOME"

# --- 2. Clé d'API exigée par Open WebUI --------------------------------------
if [ -z "$API_KEY" ]; then
    if [ -s /data/api_key ]; then
        API_KEY="$(cat /data/api_key)"
    else
        API_KEY="$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
        printf '%s' "$API_KEY" > /data/api_key
        chmod 0600 /data/api_key
    fi
fi
export OPEN_TERMINAL_API_KEY="$API_KEY"
log "Clé d'API : $API_KEY"

if [ -n "$EXECUTE_TIMEOUT" ]; then
    export OPEN_TERMINAL_EXECUTE_TIMEOUT="$EXECUTE_TIMEOUT"
fi

# --- 3. Accès Home Assistant : uniquement à la demande -----------------------
mkdir -p "$DATA_HOME/.local/bin"

if [ "$HA_ACCESS" = "true" ] && [ -n "$HA_TOKEN" ]; then
    export HA_URL="${HA_URL:-http://homeassistant:8123}"
    export HA_TOKEN="$HA_TOKEN"
    write_ha_helper
    log "Accès Home Assistant : ACTIVÉ ($HA_URL)"
else
    unset HA_URL HA_TOKEN || true
    rm -f "$HA_HELPER"
    log "Accès Home Assistant : désactivé"
fi

chown -R "$APP_USER:$APP_USER" "$DATA_HOME/.local" 2>/dev/null || true

# --- 4. Dossier d'échange avec Home Assistant --------------------------------
if [ -d /share ]; then
    mkdir -p /share/open-terminal
    chown "$APP_USER:$APP_USER" /share/open-terminal 2>/dev/null || true
fi

# --- 5. Bac à sable ----------------------------------------------------------
# Le Supervisor fournit un jeton à chaque app ; celle-ci n'ayant aucune
# permission Supervisor, autant ne pas l'exposer au terminal.
unset SUPERVISOR_TOKEN || true

# Les options peuvent contenir le jeton HA : réservées à root.
chmod 0600 "$OPTIONS_FILE" 2>/dev/null || true

# --- 6. Démarrage en tant que `user` -----------------------------------------
log "Démarrage d'Open Terminal en tant que « $APP_USER »"
exec setpriv --reuid="$APP_USER" --regid="$APP_USER" --init-groups \
    -- /usr/bin/tini -- /app/entrypoint.sh "$@"

#!/usr/bin/env bash
# Point d'entree de l'app Home Assistant Open Terminal.
#
# 1. rend le workspace persistant (/home/user -> /data/home) ;
# 2. traduit les options de l'app (/data/options.json) en variables
#    d'environnement Open Terminal ;
# 3. n'expose l'acces a Home Assistant que si l'option ha_access est active
#    et qu'un jeton d'acces longue duree a ete fourni ;
# 4. demarre le serveur dans le workspace, en tant que user.
set -euo pipefail

OPTIONS_FILE="/data/options.json"
DATA_HOME="/data/home"
APP_USER="user"
HA_HELPER="$DATA_HOME/.local/bin/ha"

log() { echo "[open-terminal] $*"; }

option() {
    local key="$1"

    if [ ! -r "$OPTIONS_FILE" ]; then
        return 0
    fi

    jq -r --arg key "$key" 'if .[$key] == null then "" else (.[$key] | tostring) end' "$OPTIONS_FILE" 2>/dev/null || true
}

write_ha_helper() {
    cat > "$HA_HELPER" <<'HELPER'
#!/usr/bin/env bash
# Client REST minimal pour Home Assistant, installe par l'app Open Terminal.
set -euo pipefail

: "${HA_URL:?Acces Home Assistant desactive (option ha_access)}"
: "${HA_TOKEN:?Acces Home Assistant desactive (option ha_access)}"

api() {
    local method="$1" path="$2" body="${3-}"

    if [ -n "$body" ]; then
        curl -fsS -X "$method" -H "Authorization: Bearer $HA_TOKEN" -H 'Content-Type: application/json' -d "$body" "${HA_URL}${path}"
    else
        curl -fsS -X "$method" -H "Authorization: Bearer $HA_TOKEN" "${HA_URL}${path}"
    fi
}

cmd="${1:-help}"
if [ "$#" -gt 0 ]; then
    shift
fi

case "$cmd" in
    states)
        api GET /api/states | jq -r '.[] | [.entity_id, .state] | @tsv'
        ;;
    state)
        api GET "/api/states/${1:?entity_id manquant}" | jq .
        ;;
    call)
        service="${1:?service manquant}"
        shift
        body="${1-}"
        if [ -z "$body" ]; then body='{}'; fi
        api POST "/api/services/$(printf '%s' "$service" | tr '.' '/')" "$body" | jq .
        ;;
    get)
        api GET "${1:?chemin manquant}" | jq .
        ;;
    post)
        path="${1:?chemin manquant}"
        shift
        body="${1-}"
        if [ -z "$body" ]; then body='{}'; fi
        api POST "$path" "$body" | jq .
        ;;
    *)
        echo 'ha - client REST minimal pour Home Assistant'
        echo '  ha states'
        echo '  ha state <entity_id>'
        echo '  ha call <domaine.service> <json>'
        echo '  ha get <chemin>'
        echo '  ha post <chemin> <json>'
        ;;
esac
HELPER
    chmod 0755 "$HA_HELPER"
}

# Depuis /tmp : /home/user va etre supprime puis remplace par un lien symbolique.
cd /tmp

API_KEY="$(option api_key)"
HA_ACCESS="$(option ha_access)"
HA_TOKEN="$(option ha_token)"
HA_URL="$(option ha_url)"
EXECUTE_TIMEOUT="$(option execute_timeout)"

# --- 1. Workspace persistant ---
# L'image fournit /home/user dans sa couche : tout ce qui y est ecrit disparait
# a chaque mise a jour de l'app. On le remplace par un lien vers /data, seul
# volume conserve, et on adopte /data/home comme HOME.
mkdir -p "$DATA_HOME"

if [ ! -L /home/user ]; then
    rm -rf /home/user
    ln -s "$DATA_HOME" /home/user
fi

chown -h "$APP_USER:$APP_USER" /home/user 2>/dev/null || true
chown -R "$APP_USER:$APP_USER" "$DATA_HOME" 2>/dev/null || true
export HOME="$DATA_HOME"

# --- 2. Cle d'API exigee par Open WebUI ---
if [ -z "$API_KEY" ]; then
    if [ -s /data/api_key ]; then
        API_KEY="$(cat /data/api_key)"
    else
        API_KEY="$(head -c 32 /dev/urandom | od -An -tx1 | tr -d '[:space:]')"
        printf '%s' "$API_KEY" > /data/api_key
        chmod 0600 /data/api_key
    fi
fi
export OPEN_TERMINAL_API_KEY="$API_KEY"
log "Cle d'API : $API_KEY"

if [ -n "$EXECUTE_TIMEOUT" ]; then
    export OPEN_TERMINAL_EXECUTE_TIMEOUT="$EXECUTE_TIMEOUT"
fi

# --- 3. Acces Home Assistant : uniquement a la demande ---
mkdir -p "$DATA_HOME/.local/bin"

if [ "$HA_ACCESS" = "true" ] && [ -n "$HA_TOKEN" ]; then
    export HA_URL="${HA_URL:-http://homeassistant:8123}"
    export HA_TOKEN="$HA_TOKEN"
    write_ha_helper
    log "Acces Home Assistant : ACTIVE ($HA_URL)"
else
    unset HA_URL HA_TOKEN || true
    rm -f "$HA_HELPER"
    log 'Acces Home Assistant : desactive'
fi

chown -R "$APP_USER:$APP_USER" "$DATA_HOME/.local" 2>/dev/null || true

# --- 4. Dossier d'echange avec Home Assistant ---
if [ -d /share ]; then
    mkdir -p /share/open-terminal
    chown "$APP_USER:$APP_USER" /share/open-terminal 2>/dev/null || true
fi

# --- 5. Bac a sable ---
# Le Supervisor fournit un jeton a chaque app ; celle-ci n'ayant aucune
# permission Supervisor, autant ne pas l'exposer au terminal.
unset SUPERVISOR_TOKEN || true

# Les options peuvent contenir le jeton HA : reservees a root.
chmod 0600 "$OPTIONS_FILE" 2>/dev/null || true

# --- 6. Demarrage en tant que user ---
# En mode mono-utilisateur, Open Terminal prend le repertoire de travail
# courant comme racine des fichiers (UserFS() sans argument). Il DOIT donc
# etre le workspace : sinon la racine vaut / (inaccessible a user) et le
# profil du navigateur, le depot de fichiers ou les notes vocales echouent.
cd "$DATA_HOME"

log "Demarrage d'Open Terminal en tant que user (racine : $DATA_HOME)"
exec setpriv --reuid="$APP_USER" --regid="$APP_USER" --init-groups -- /usr/bin/tini -- /app/entrypoint.sh "$@"

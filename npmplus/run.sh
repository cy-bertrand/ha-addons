#!/usr/bin/env bash
# Point d'entrée : traduit /data/options.json en variables d'environnement pour
# NPMplus, prépare les journaux et le bouncer CrowdSec, puis passe la main à
# l'init d'origine de l'image amont.
#
# Repris de LuckyTriple7/HA-AddOns (licence MIT, voir LICENSE.md) : les
# commentaires sont traduits en français et le correctif set_real_ip_from est
# intégré ci-dessous.
set -e

OPTIONS=/data/options.json

log()  { echo "[INFO] [$(date '+%Y-%m-%d %H:%M:%S')] $*"; }
warn() { echo "[WARN] [$(date '+%Y-%m-%d %H:%M:%S')] $*"; }

# Volontairement pas `.key // $default` : en jq, `false // x` vaut `x`, donc un
# interrupteur mis à false reviendrait comme sa propre valeur par défaut.
opt() { jq -r --arg k "$1" --arg d "$2" 'if has($k) and (.[$k] != null) then .[$k] else $d end' "$OPTIONS"; }

# Retire les fins de ligne et les espaces. Qui copie une clé ou une URL depuis
# un fichier ou un terminal y laisse vite un \r ou une espace finale — dans un
# en-tête HTTP, cela rend la clé invalide sans que rien ne le montre.
trim() {
    local v="${1//$'\r'/}"
    v="${v//$'\n'/}"
    v="${v#"${v%%[![:space:]]*}"}"
    v="${v%"${v##*[![:space:]]}"}"
    printf '%s' "$v"
}
opt_trim() { trim "$(opt "$1" "$2")"; }

# N'exporter que si la valeur n'est pas vide. NPMplus teste beaucoup de
# variables sur « définie ou pas » et non sur le contenu — une chaîne vide y est
# autre chose qu'une variable absente.
export_if_set() {
    [ -n "$2" ] || return 0
    export "$1=$2"
}

###############################################################################
# Lecture des options
###############################################################################
TZ_OPT=$(opt TZ "Europe/Berlin")
ACME_EMAIL_OPT=$(opt acme_email "")
ACME_PROFILE_OPT=$(opt_trim acme_profile "shortlived")
INITIAL_ADMIN_EMAIL_OPT=$(opt initial_admin_email "")
INITIAL_ADMIN_PASSWORD_OPT=$(opt initial_admin_password "")
HTTP_PORT_OPT=$(opt http_port "80")
HTTPS_PORT_OPT=$(opt https_port "443")
ADMIN_PORT_OPT=$(opt admin_port "81")
DISABLE_IPV6_OPT=$(opt disable_ipv6 "false")
DISABLE_H3_QUIC_OPT=$(opt disable_h3_quic "false")
ENABLE_MPTCP_OPT=$(opt enable_mptcp "false")
LOGROTATE_OPT=$(opt logrotate "true")
LOGROTATIONS_OPT=$(opt logrotations "3")
ERROR_LOG_LEVEL_OPT=$(opt error_log_level "warn")
SHARE_LOGS_OPT=$(opt share_logs "true")
LOG_TO_STDOUT_OPT=$(opt log_to_stdout "true")
GOA_OPT=$(opt goaccess "false")
GOA_LOCALHOST_OPT=$(opt goaccess_listen_localhost "true")
TRUST_IP_OPT=$(opt trust_ip "")
TRUST_CLOUDFLARE_OPT=$(opt trust_cloudflare "false")
CS_ENABLED_OPT=$(opt crowdsec_enabled "false")
CS_LAPI_OPT=$(opt_trim crowdsec_lapi_url "http://127.0.0.1:8080")
CS_KEY_OPT=$(opt_trim crowdsec_api_key "")
CS_APPSEC_OPT=$(opt_trim crowdsec_appsec_url "http://127.0.0.1:7422")
CS_FALLBACK_OPT=$(opt_trim crowdsec_fallback_remediation "default")
CS_APPSEC_FAIL_OPT=$(opt_trim crowdsec_appsec_failure_action "passthrough")
CS_RETRY_OPT=$(opt crowdsec_retry_minutes "15")
CS_RETRY_RESTART_OPT=$(opt crowdsec_retry_restart "true")
CS_CAPTCHA_PROVIDER_OPT=$(opt_trim crowdsec_captcha_provider "off")

# Les listes déroulantes de la configuration de l'app ont besoin, pour « ne rien
# faire », d'une entrée visible — une valeur vide y apparaîtrait comme un bouton
# radio sans libellé. En interne, on reste sur la chaîne vide.
# Pas de « [ .. ] && .. » : si le test échoue, set -e arrête le script.
if [ "$CS_FALLBACK_OPT" = "default" ]; then
    CS_FALLBACK_OPT=""
fi
if [ "$CS_CAPTCHA_PROVIDER_OPT" = "off" ]; then
    CS_CAPTCHA_PROVIDER_OPT=""
fi
CS_CAPTCHA_SITE_OPT=$(opt_trim crowdsec_captcha_site_key "")
CS_CAPTCHA_SECRET_OPT=$(opt_trim crowdsec_captcha_secret_key "")
GEO_MODE_OPT=$(opt_trim geo_mode "off")
GEO_PRESET_OPT=$(opt_trim geo_preset "none")
GEO_REFRESH_OPT=$(opt geo_refresh_hours "24")
GEO_DENY_ACTION_OPT=$(opt_trim geo_deny_action "403")
GEO_LOG_COUNTRY_OPT=$(opt geo_log_country "true")
WORKER_PROCESSES_OPT=$(opt nginx_worker_processes "auto")
WORKER_CONNECTIONS_OPT=$(opt nginx_worker_connections "512")
COOKIE_SECRET_OPT=$(opt cookie_secret "")

###############################################################################
# Variables d'environnement pour NPMplus
###############################################################################
export TZ="$TZ_OPT"
export HTTP_PORT="$HTTP_PORT_OPT"
export HTTPS_PORT="$HTTPS_PORT_OPT"
export NPM_PORT="$ADMIN_PORT_OPT"
export DISABLE_IPV6="$DISABLE_IPV6_OPT"
export DISABLE_H3_QUIC="$DISABLE_H3_QUIC_OPT"
export ENABLE_MPTCP="$ENABLE_MPTCP_OPT"
export TRUST_CLOUDFLARE="$TRUST_CLOUDFLARE_OPT"
export GOA="$GOA_OPT"
export GOA_LISTEN_LOCALHOST="$GOA_LOCALHOST_OPT"
export NGINX_WORKER_PROCESSES="$WORKER_PROCESSES_OPT"
export NGINX_WORKER_CONNECTIONS="$WORKER_CONNECTIONS_OPT"
export LOGROTATIONS="$LOGROTATIONS_OPT"

export_if_set ACME_EMAIL "$ACME_EMAIL_OPT"
export_if_set ACME_PROFILE "$ACME_PROFILE_OPT"
export_if_set INITIAL_ADMIN_EMAIL "$INITIAL_ADMIN_EMAIL_OPT"
export_if_set INITIAL_ADMIN_PASSWORD "$INITIAL_ADMIN_PASSWORD_OPT"
export_if_set TRUST_IP "$TRUST_IP_OPT"
export_if_set COOKIE_SECRET "$COOKIE_SECRET_OPT"

# GoAccess et la transmission à CrowdSec ont besoin tous deux des logs d'accès écrits.
LOGROTATE_EFFECTIVE="$LOGROTATE_OPT"
if [ "$LOG_TO_STDOUT_OPT" = "true" ] && [ "$LOGROTATE_EFFECTIVE" != "true" ]; then
    warn "log_to_stdout is on — enabling logrotate as well, otherwise nginx writes no access logs"
    LOGROTATE_EFFECTIVE="true"
fi
if [ "$CS_ENABLED_OPT" = "true" ] && [ "$LOGROTATE_EFFECTIVE" != "true" ]; then
    warn "CrowdSec is on — enabling logrotate as well, otherwise CrowdSec has no logs to read"
    LOGROTATE_EFFECTIVE="true"
fi
export LOGROTATE="$LOGROTATE_EFFECTIVE"

# Tout ce que l'app n'expose pas comme option propre passe par extra_env.
# Format attendu par entrée : KEY=VALUE
while IFS= read -r entry; do
    [ -n "$entry" ] || continue
    case "$entry" in
        *=*)
            key="${entry%%=*}"
            value="${entry#*=}"
            export "$key=$value"
            log "extra_env: ${key} set"
            ;;
        *)
            warn "ignoring extra_env entry without '=': ${entry}"
            ;;
    esac
done < <(jq -r '.extra_env // [] | .[]' "$OPTIONS")

# Remarque placée après extra_env : qui y définit GOA_LISTEN_LOCALHOST lui-même
# doit aussi voir l'adresse correspondante.
#
# GoAccess tourne dans cette version de NPMplus sur un port HTTPS à part (91) et
# non sous /goaccess de l'interface — et ce port ne connaît aucune authentification.
# Le tableau de bord montre les IP des visiteurs et toutes les URL demandées ;
# c'est pourquoi l'app le lie par défaut à localhost seulement.
if [ "$GOA" = "true" ]; then
    if [ "$GOA_LISTEN_LOCALHOST" = "true" ]; then
        log "GoAccess enabled on 127.0.0.1:91 (HTTPS). Not reachable from the LAN — put a NPMplus proxy host with an access list in front of it, or set goaccess_listen_localhost to false."
    else
        warn "GoAccess enabled on 0.0.0.0:91 (HTTPS) WITHOUT authentication — everyone on the LAN can read visitor IPs and requested URLs. Never forward port 91 in your router."
    fi
fi

###############################################################################
# Journaux
#
# NPMplus écrit ses logs d'accès et d'erreur dans /data/nginx/logs. /data
# n'appartient qu'à l'app — aucune autre app ne peut y regarder. Pour CrowdSec, il
# existe donc deux voies, activables indépendamment l'une de l'autre :
#
#   share_logs    -> /data/nginx/logs pointe par lien symbolique vers
#                    /share/npmplus/logs, lisible par toute app avec un mapping
#                    share (acquisition par fichier)
#   log_to_stdout -> les lignes de log vont en plus vers la sortie du conteneur et
#                    arrivent ainsi dans journald (acquisition journald)
###############################################################################
LOG_DIR=/data/nginx/logs
SHARED_LOG_DIR=/share/npmplus/logs

if [ "$SHARE_LOGS_OPT" = "true" ]; then
    mkdir -p "$SHARED_LOG_DIR"
    if [ -d "$LOG_DIR" ] && [ ! -L "$LOG_DIR" ]; then
        # Emporter les journaux déjà présents plutôt que de les rendre inatteignables.
        find "$LOG_DIR" -mindepth 1 -maxdepth 1 -exec mv -n {} "$SHARED_LOG_DIR"/ \; 2>/dev/null || true
        rm -rf "$LOG_DIR"
    fi
    mkdir -p /data/nginx
    ln -sfn "$SHARED_LOG_DIR" "$LOG_DIR"
    log "Logs in ${SHARED_LOG_DIR} (readable by other add-ons)"
else
    if [ -L "$LOG_DIR" ]; then
        rm -f "$LOG_DIR"
        log "Log sharing to /share disabled — logs stay in /data"
    fi
    mkdir -p "$LOG_DIR"
fi

if [ "$LOG_TO_STDOUT_OPT" = "true" ]; then
    touch "$LOG_DIR/access.log" 2>/dev/null || true
    # Volontairement le log d'accès seulement : le log d'erreur n'est pas
    # nécessaire à CrowdSec et noie le journal de l'app (voir error_log_level).
    # -F au lieu de -f : logrotate remplace les fichiers, tail doit suivre le nom
    # et non l'ancien descripteur de fichier.
    tail -qn0 -F "$LOG_DIR/access.log" 2>/dev/null &
    TAIL_PID=$!
    log "Mirroring access log to stdout as well (journald)"
    # Home Assistant nomme chaque conteneur d'app « app_<repo>_<slug> », le nom
    # d'hôte est le même nom avec des tirets. C'est exactement cette valeur qu'il
    # faut dans journalctl_filter de l'acquisition CrowdSec — on l'affiche ici pour
    # que personne n'ait à la chercher via docker inspect.
    OWN_HOST=$(cat /etc/hostname 2>/dev/null | tr -d '\r\n')
    if [ -n "$OWN_HOST" ]; then
        log "CrowdSec acquisition filter: SYSLOG_IDENTIFIER=app_${OWN_HOST//-/_}"
    fi
fi

###############################################################################
# Niveau de détail du log d'erreur
#
# Avec LOGROTATE=true, l'init amont décommente la ligne
# « #error_log /data/nginx/logs/error.log info; » dans son nginx.conf. Le niveau
# « info » journalise chaque changement de worker et chaque SIGCHLD — cela remplit
# le journal et le disque. On règle donc à l'avance la ligne modèle encore
# commentée sur le niveau souhaité, avant que l'init ne l'active.
###############################################################################
NGINX_CONF=/usr/local/nginx/conf/nginx.conf
if [ -f "$NGINX_CONF" ]; then
    sed -i "s|^#error_log /data/nginx/logs/error.log .*;|#error_log /data/nginx/logs/error.log ${ERROR_LOG_LEVEL_OPT};|" "$NGINX_CONF"
    log "Error log level: ${ERROR_LOG_LEVEL_OPT}"

    ###########################################################################
    # Plages privées retirées de set_real_ip_from
    #
    # L'image amont déclare « set_real_ip_from » pour 10.0.0.0/8, 172.16.0.0/12,
    # 192.168.0.0/16, 169.254.0.0/16, fc00::/7 et fec0::/10. Or l'app tourne en
    # host_network : les clients du réseau local arrivent avec leur vraie adresse.
    # Avec ces plages dans la liste de confiance, nginx réécrit l'adresse cliente
    # avec l'en-tête « X-Forwarded-For » fourni par la requête : n'importe quelle
    # machine du réseau local peut alors se faire passer pour une autre adresse,
    # dans les journaux comme dans les décisions du bouncer CrowdSec.
    #
    # Ces lignes sont lues par le module realip au niveau http{} : elles ne peuvent
    # pas être neutralisées par vhost (même depuis l'onglet Advanced, inséré dans
    # location /). On les retire donc ici, à la source, avant que nginx démarre.
    # 127.0.0.0/8, ::1/128 et unix: restent dans la liste.
    ###########################################################################
    PRIVATE_BEFORE=$(grep -c 'set_real_ip_from' "$NGINX_CONF" || true)
    sed -i -e '/^[[:space:]]*set_real_ip_from[[:space:]]*10\.0\.0\.0\/8;/d' \
           -e '/^[[:space:]]*set_real_ip_from[[:space:]]*172\.16\.0\.0\/12;/d' \
           -e '/^[[:space:]]*set_real_ip_from[[:space:]]*192\.168\.0\.0\/16;/d' \
           -e '/^[[:space:]]*set_real_ip_from[[:space:]]*169\.254\.0\.0\/16;/d' \
           -e '/^[[:space:]]*set_real_ip_from[[:space:]]*fc00::\/7;/d' \
           -e '/^[[:space:]]*set_real_ip_from[[:space:]]*fec0::\/10;/d' \
           "$NGINX_CONF"
    PRIVATE_AFTER=$(grep -c 'set_real_ip_from' "$NGINX_CONF" || true)
    log "set_real_ip_from : ${PRIVATE_BEFORE} -> ${PRIVATE_AFTER} entrées (plages privées retirées)"
else
    warn "${NGINX_CONF} not found — keeping the image default for the error log level"
fi

###############################################################################
# Détermination des adresses de CrowdSec
#
# Docker attribue une nouvelle IP de conteneur (172.16.0.0/12) à chaque
# démarrage — après un redémarrage de Home Assistant, une IP saisie en dur pointe
# dans le vide et le bouncer s'arrête en silence. Le nom d'hôte du conteneur, lui,
# ne change pas.
###############################################################################

# Partie hôte d'une URL, sans schéma, port ni chemin.
host_of_url() {
    local u="${1#*://}"
    u="${u%%/*}"
    printf '%s' "${u%%:*}"
}

warn_if_container_ip() {
    local name="$1" host
    host=$(host_of_url "$2")
    if [[ "$host" =~ ^172\.(1[6-9]|2[0-9]|3[01])\.[0-9]+\.[0-9]+$ ]]; then
        warn "${name} points at the container IP ${host}. Docker hands out a new one on every"
        warn "start — after a Home Assistant restart this address is dead. Use the container"
        warn "hostname instead: docker inspect -f '{{.Config.Hostname}}' <crowdsec-container>"
        warn "or set the option to \"auto\" and let the add-on look it up."
    fi
}

# Demander au Supervisor le nom d'hôte de l'app CrowdSec. Le slug d'une app est
# « <repo>_<slug> », le nom d'hôte du conteneur est le même avec un tiret. Le
# firewall-bouncer finit par « -firewall-bouncer » et n'est donc pas capté par la
# recherche de « _crowdsec » en fin de nom.
discover_crowdsec_host() {
    [ -n "${SUPERVISOR_TOKEN:-}" ] || return 1
    local slug
    slug=$(curl -s -m 5 -H "Authorization: Bearer ${SUPERVISOR_TOKEN}" \
        "http://supervisor/addons" 2>/dev/null \
        | jq -r '[.data.addons[]?.slug | select(test("_crowdsec$"))] | first // empty' 2>/dev/null)
    [ -n "$slug" ] || return 1
    printf '%s' "${slug//_/-}"
}

CS_AUTO_HOST=""
if [ "$CS_LAPI_OPT" = "auto" ] || [ "$CS_APPSEC_OPT" = "auto" ]; then
    CS_AUTO_HOST=$(discover_crowdsec_host || true)
    if [ -n "$CS_AUTO_HOST" ]; then
        log "CrowdSec add-on found: ${CS_AUTO_HOST}"
    else
        warn "crowdsec_lapi_url/crowdsec_appsec_url is set to \"auto\", but no installed add-on"
        warn "whose slug ends in _crowdsec was found. Enter the address by hand."
    fi
fi
if [ "$CS_LAPI_OPT" = "auto" ]; then
    if [ -n "$CS_AUTO_HOST" ]; then
        CS_LAPI_OPT="http://${CS_AUTO_HOST}:8080"
    else
        CS_LAPI_OPT=""
    fi
fi
if [ "$CS_APPSEC_OPT" = "auto" ]; then
    if [ -n "$CS_AUTO_HOST" ]; then
        CS_APPSEC_OPT="http://${CS_AUTO_HOST}:7422"
    else
        CS_APPSEC_OPT=""
    fi
fi

###############################################################################
# Bouncer CrowdSec
#
# NPMplus lit sa configuration de bouncer dans /data/crowdsec/crowdsec.conf.
# L'init amont crée normalement ce fichier lui-même — on le devance ici pour
# pouvoir y écrire les options de l'app avant que nginx n'évalue la config. Les
# valeurs saisies à la main sont conservées, seules les quatre clés ci-dessous
# appartiennent à l'app.
###############################################################################
CS_CONF=/data/crowdsec/crowdsec.conf

set_conf() {
    local key="$1" value="$2"
    if grep -q "^${key}=" "$CS_CONF"; then
        # Séparateur ~, pour que les URL et les clés contenant / ou | ne gênent pas.
        sed -i "s~^${key}=.*~${key}=${value}~" "$CS_CONF"
    else
        echo "${key}=${value}" >> "$CS_CONF"
    fi
}

mkdir -p /data/crowdsec
if [ ! -s "$CS_CONF" ]; then
    cp -n /etc/crowdsec.conf.example "$CS_CONF"
fi

# Contrôle préalable : interroger la LAPI avec la clé configurée.
#
# Sans ce contrôle, une faute de frappe dans la clé est fatale : la LAPI répond
# 403, AppSec aussi — et un 403 signifie « bloquer » dans le protocole AppSec.
# Le bouncer bloquerait donc chaque requête et rendrait tous les services derrière
# le proxy inaccessibles. Mieux vaut démarrer sans protection et avertir
# bruyamment que de tout bloquer.
check_lapi() {
    local url="$1" key="$2" code
    for path in "/v1/decisions?ip=127.0.0.1" "/v1/decisions/stream?startup=true"; do
        # curl écrit déjà « 000 » lui-même en cas d'erreur de connexion — pas besoin
        # d'un echo supplémentaire, sinon on lirait « 000000 ».
        code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' \
            -H "X-Api-Key: ${key}" \
            -A "npmplus-addon/1.0" \
            "${url%/}${path}" 2>/dev/null || true)
        case "${code:-000}" in
            200|404) printf '%s' "$code"; return 0 ;;
        esac
    done
    printf '%s' "${code:-000}"
}

# AppSec répond 401 sans clé de bouncer — toute réponse HTTP prouve donc que
# l'endpoint est vivant. Seul « 000 » signifie : personne au bout.
check_appsec() {
    local url="$1" code
    code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' \
        -A "npmplus-addon/1.0" "${url%/}/" 2>/dev/null || true)
    printf '%s' "${code:-000}"
}

# Écrire toutes les clés qui appartiennent à l'app. Dans une fonction à part car le
# même bloc sert deux fois : une fois au démarrage, et une fois depuis le répéteur
# en arrière-plan quand CrowdSec ne tournait pas encore au démarrage.
cs_apply_conf() {
    set_conf ENABLED true
    set_conf API_URL "$CS_LAPI_OPT"
    set_conf API_KEY "$CS_KEY_OPT"
    set_conf APPSEC_URL "$CS_APPSEC_OPT"
    # Captcha au lieu d'un blocage sec. N'agit que sur les décisions de type
    # « captcha » — c'est à CrowdSec de les émettre via son profiles.yaml, sinon
    # un ban reste un ban.
    if [ -n "$CS_CAPTCHA_PROVIDER_OPT" ]; then
        if [ -n "$CS_CAPTCHA_SITE_OPT" ] && [ -n "$CS_CAPTCHA_SECRET_OPT" ]; then
            set_conf CAPTCHA_PROVIDER "$CS_CAPTCHA_PROVIDER_OPT"
            set_conf SITE_KEY "$CS_CAPTCHA_SITE_OPT"
            set_conf SECRET_KEY "$CS_CAPTCHA_SECRET_OPT"
            log "Captcha enabled (${CS_CAPTCHA_PROVIDER_OPT})"
        else
            set_conf CAPTCHA_PROVIDER ""
            warn "crowdsec_captcha_provider is set but site key or secret key is missing — captcha disabled"
        fi
    else
        set_conf CAPTCHA_PROVIDER ""
    fi
    # Le bouncer ne signale pas en exploitation une adresse AppSec morte, il laisse
    # simplement le contrôle s'évanouir. D'où ce contrôle ici.
    if [ -n "$CS_APPSEC_OPT" ]; then
        if [ "$(check_appsec "$CS_APPSEC_OPT")" = "000" ]; then
            warn "AppSec at ${CS_APPSEC_OPT} does not answer — requests will not be"
            warn "checked by the WAF. Either the appsec source is missing from the"
            warn "CrowdSec acquisition, or the address is wrong. Leave"
            warn "crowdsec_appsec_url empty if AppSec is not in use."
        fi
    fi
    # Comportement quand la requête AppSec elle-même échoue (délai dépassé, hôte
    # injoignable). La valeur par défaut de l'image est « deny » — et « deny » veut
    # dire : chaque requête est bloquée tant qu'AppSec ne répond pas. C'est
    # précisément ce qui arrive au redémarrage ou à la mise à jour de l'app
    # CrowdSec : NPMplus continue de tourner, AppSec disparaît une à deux minutes,
    # et le proxy répond alors TOUT par un blocage (« denied ... by appsec » dans
    # le log). C'est pourquoi l'app écrit elle-même la clé, avec pour défaut
    # « passthrough » : pas d'AppSec = pas de contrôle WAF, mais pas de blocage
    # non plus.
    set_conf APPSEC_FAILURE_ACTION "$CS_APPSEC_FAIL_OPT"
    if [ "$CS_APPSEC_FAIL_OPT" = "deny" ]; then
        warn "crowdsec_appsec_failure_action is \"deny\" — while AppSec is unreachable"
        warn "(restart or update of the CrowdSec add-on) every request is blocked."
    fi
    # Mesure de secours quand le bouncer ne peut pas appliquer une décision : type
    # de décision inconnu, ou captcha configuré mais inutilisable. S'applique aussi
    # si la requête AppSec a échoué, dès lors qu'APPSEC_FAILURE_ACTION vaut
    # « deny ». Pas le comportement en cas de panne de la LAPI — là, le bouncer
    # laisse passer chaque requête en mode live. Laissé vide, la valeur de
    # crowdsec.conf reste intacte.
    if [ -n "$CS_FALLBACK_OPT" ]; then
        set_conf FALLBACK_REMEDIATION "$CS_FALLBACK_OPT"
        log "Fallback remediation: ${CS_FALLBACK_OPT}"
    fi
}

# Mis à true quand le bouncer reste désactivé uniquement parce que la LAPI ne
# répondait pas au démarrage — il vaut alors la peine de redemander plus tard.
CS_RETRY_WANTED=false
# Mis à true quand le bouncer a été activé au démarrage — le veilleur CrowdSec
# plus bas surveille alors si CrowdSec redémarre en cours de route.
CS_ACTIVE=false

if [ "$CS_ENABLED_OPT" = "true" ]; then
    warn_if_container_ip "crowdsec_lapi_url" "$CS_LAPI_OPT"
    # Pas de « [ -n .. ] && .. » : avec set -e, le test qui échoue arrêterait le
    # script dès que crowdsec_appsec_url est vide.
    if [ -n "$CS_APPSEC_OPT" ]; then
        warn_if_container_ip "crowdsec_appsec_url" "$CS_APPSEC_OPT"
    fi
    if [ -z "$CS_KEY_OPT" ]; then
        warn "crowdsec_enabled is on but crowdsec_api_key is empty — bouncer stays OFF"
        set_conf ENABLED false
    elif [ -z "$CS_LAPI_OPT" ]; then
        warn "crowdsec_enabled is on but no LAPI address is known — bouncer stays OFF"
        set_conf ENABLED false
    else
        CS_CODE=$(check_lapi "$CS_LAPI_OPT" "$CS_KEY_OPT")
        case "$CS_CODE" in
            200|404)
                cs_apply_conf
                CS_ACTIVE=true
                log "CrowdSec bouncer active against ${CS_LAPI_OPT} (AppSec: ${CS_APPSEC_OPT:-off})"
                ;;
            403|401)
                set_conf ENABLED false
                warn "CrowdSec rejected the bouncer key (HTTP ${CS_CODE}) — bouncer stays OFF."
                warn "Configured key is ${#CS_KEY_OPT} characters long (cscli generates 44)."
                warn "Create a new key: cscli -c <addon-config> bouncers add npmplus -o raw"
                ;;
            000)
                set_conf ENABLED false
                CS_RETRY_WANTED=true
                warn "CrowdSec unreachable at ${CS_LAPI_OPT} — bouncer stays OFF for now."
                warn "If CrowdSec runs in its own container, 127.0.0.1 is wrong:"
                warn "use its container hostname (docker inspect -f '{{.Config.Hostname}}')"
                warn "or an address published on the host instead."
                ;;
            *)
                set_conf ENABLED false
                warn "Unexpected reply from CrowdSec (HTTP ${CS_CODE}) — bouncer stays OFF."
                ;;
        esac
    fi
else
    set_conf ENABLED false
fi

###############################################################################
# Blocage par pays
#
# Sans MaxMind : les listes CIDR d'ipverse/country-ip-blocks viennent des fichiers
# de délégation des registres Internet régionaux et se chargent directement dans
# le module geo intégré à nginx — pas de compte, pas de clé de licence, pas de
# module supplémentaire.
#
# Le contrôle agit donc dès le premier paquet, alors que CrowdSec ne décide qu'après
# l'analyse de la première requête. Les deux ne s'excluent pas.
#
# L'injection passe par /data/custom_nginx : http_top.conf vaut une fois pour tout
# le bloc http, server_http.conf l'inclut dans chaque proxy, redirection et dead
# host. Ces deux fichiers peuvent contenir des entrées de l'utilisateur, c'est
# pourquoi l'app n'écrit qu'entre ses marqueurs et ne touche à rien d'autre.
###############################################################################
GEO_DIR=/data/geoip
GEO_RANGES="$GEO_DIR/ranges.conf"
GEO_COUNTRY_CONF="$GEO_DIR/countries.conf"
GEO_HTTP="$GEO_DIR/http.conf"
GEO_META="$GEO_DIR/lists.meta"
GEO_PAGE="$GEO_DIR/blocked.html"
GEO_BLOCK_LOG=/data/nginx/logs/blocked.log
CUSTOM_NGINX=/data/custom_nginx
GEO_MARK_BEGIN="# >>> npmplus-addon geoip >>>"
GEO_MARK_END="# <<< npmplus-addon geoip <<<"
GEO_IPVERSE_BASE="https://raw.githubusercontent.com/ipverse/country-ip-blocks/master/country"

# Ne retirer que notre propre section d'un fichier. Sans cette étape, les blocs
# s'empileraient à chaque démarrage.
geo_strip() {
    local file="$1"
    [ -f "$file" ] || return 0
    awk -v b="$GEO_MARK_BEGIN" -v e="$GEO_MARK_END" '
        $0 == b { skip = 1 }
        skip == 0 { print }
        $0 == e { skip = 0 }
    ' "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
}

geo_include() {
    local file="$1" line="$2"
    geo_strip "$file"
    printf '%s\n%s\n%s\n' "$GEO_MARK_BEGIN" "$line" "$GEO_MARK_END" >> "$file"
}

# Télécharger les listes et les réécrire en syntaxe geo. Retourne 1 si aucun pays
# n'a pu être chargé — l'ancien fichier reste alors en place.
#
# Volontairement pas de « curl | awk » d'un seul tenant : le code de retour d'un
# pipeline est celui du dernier maillon, awk serait donc satisfait même après un
# 404 et un pays manquant passerait inaperçu.
geo_fetch() {
    local mark="$1" target="$2"; shift 2
    local tmp tmpc raw cc file url code total=0 failed=0 count before start
    tmp=$(mktemp); tmpc=$(mktemp); raw=$(mktemp)
    start=$(date +%s)
    log "Downloading country lists for $# countries from ipverse..."
    for cc in "$@"; do
        count=0
        for file in ipv4-aggregated ipv6-aggregated; do
            url="${GEO_IPVERSE_BASE}/${cc}/${file}.txt"
            code=$(curl -sL -m 30 -o "$raw" -w '%{http_code}' "$url" 2>/dev/null || true)
            case "${code:-000}" in
                200)
                    # Compter avant et après l'ajout. Compter le fichier brut serait
                    # faux : les lignes vides disparaissent dans le filtre awk, et le
                    # nombre du journal ne correspondrait pas au fichier final.
                    before=$(wc -l < "$tmp")
                    awk -v m="$mark" 'NF && $1 !~ /^#/ { print "    " $1 " " m ";" }' "$raw" >> "$tmp"
                    count=$((count + $(wc -l < "$tmp") - before))
                    # Les mêmes plages une seconde fois, cette fois avec le code pays
                    # comme valeur. Uniquement pour la colonne du journal.
                    if [ "$GEO_LOG_COUNTRY_OPT" = "true" ]; then
                        awk -v c="$cc" 'NF && $1 !~ /^#/ { print "    " $1 " " c ";" }' "$raw" >> "$tmpc"
                    fi
                    ;;
                404)
                    # Pas une erreur : la Corée du Nord par exemple n'a aucune
                    # attribution IPv6, ipverse ne publie alors pas de fichier.
                    log "  ${cc}/${file}: not published by ipverse, skipped"
                    ;;
                *)
                    failed=$((failed + 1))
                    warn "Country list ${cc}/${file} could not be downloaded (HTTP ${code:-000})"
                    ;;
            esac
        done
        total=$((total + count))
        log "  ${cc}: ${count} ranges"
    done
    rm -f "$raw"
    if [ ! -s "$tmp" ]; then
        rm -f "$tmp" "$tmpc"
        warn "No country list could be downloaded"
        return 1
    fi
    mv "$tmp" "$target"
    chmod 644 "$target"
    if [ "$GEO_LOG_COUNTRY_OPT" = "true" ]; then
        mv "$tmpc" "$GEO_COUNTRY_CONF"
        chmod 644 "$GEO_COUNTRY_CONF"
    else
        rm -f "$tmpc" "$GEO_COUNTRY_CONF"
    fi
    # Noter une empreinte de la sélection. Au démarrage suivant, elle décide si les
    # fichiers présents correspondent encore à la configuration.
    printf '%s' "$GEO_SIG" > "$GEO_META"
    log "Country lists ready: ${total} ranges in $(( $(date +%s) - start ))s"
    [ "$failed" = "0" ] || warn "${failed} country list(s) could not be downloaded — the filter works, but is incomplete"
    return 0
}

# Réécrire des adresses isolées d'une liste d'options en lignes geo. Les valeurs
# arrivent telles quelles dans une configuration nginx, d'où un contrôle strict
# ici : uniquement des chiffres, points, deux-points, hexadécimal et un préfixe
# optionnel. Tout le reste est écarté au lieu d'être injecté — un guillemet ou un
# point-virgule dans l'option décomposerait la configuration.
geo_ip_lines() {
    local key="$1" mark="$2" entry
    while IFS= read -r entry; do
        entry=$(trim "$entry")
        [ -n "$entry" ] || continue
        case "$entry" in
            *[!0-9a-fA-F.:/]*)
                warn "Ignoring ${key} entry '${entry}' — not an IP address or CIDR range"
                continue ;;
        esac
        printf '    %s %s;\n' "$entry" "$mark"
    done < <(jq -r --arg k "$key" '.[$k] // [] | .[]' "$OPTIONS")
}

# Contrôler aussi les noms d'hôte, même raison.
geo_host_lines() {
    local host
    while IFS= read -r host; do
        host=$(trim "$host")
        [ -n "$host" ] || continue
        case "$host" in
            *[!0-9a-zA-Z.*_-]*)
                warn "Ignoring geo_exempt_hosts entry '${host}' — not a hostname"
                continue ;;
        esac
        printf '    "%s" 1;\n' "$host"
    done < <(jq -r '.geo_exempt_hosts // [] | .[]' "$OPTIONS")
}

# Construire le bloc geo/map.
#
#   $npmplus_geo_ban    1 = l'adresse figure sur notre propre liste de blocage
#   $npmplus_geo_hit    1 = le pays doit être bloqué
#   $npmplus_geo_exempt 1 = ce nom d'hôte échappe au blocage par pays
#   $npmplus_geo_acme   1 = défi ACME, ne jamais bloquer
#
# Le dernier map résume le blocage par pays en une décision : seule la combinaison
# « pays bloqué, pas d'hôte exempt, pas de défi » mène à un 403. La liste
# d'adresses isolées passe délibérément à côté et s'applique aussi aux noms d'hôte
# exemptés.
#
# $1 vide = pas de blocage par pays, seulement la liste d'adresses isolées.
geo_write_conf() {
    local default_hit="$1"
    {
        printf 'geo $npmplus_geo_ban {\n'
        printf '    default 0;\n'
        geo_ip_lines geo_deny_ips 1
        printf '}\n\n'

        if [ -n "$default_hit" ]; then
            # L'ordre n'importe pas : dans le module geo, l'entrée la plus précise
            # gagne toujours. Une adresse isolée l'emporte donc sur le bloc pays qui
            # la contient.
            printf 'geo $npmplus_geo_hit {\n'
            printf '    default %s;\n' "$default_hit"
            printf '    include %s;\n' "$GEO_RANGES"
            geo_ip_lines geo_allow_ips 0
            printf '}\n\n'
            printf 'map $host $npmplus_geo_exempt {\n'
            printf '    default 0;\n'
            geo_host_lines
            printf '}\n\n'
            # Let's Encrypt valide depuis les États-Unis. Sans cette exception, la
            # première émission et le renouvellement seraient morts en mode liste
            # blanche.
            printf 'map $uri $npmplus_geo_acme {\n'
            printf '    default 0;\n'
            printf '    "~^/\\.well-known/acme-challenge/" 1;\n'
            printf '}\n\n'
            printf 'map "$npmplus_geo_hit$npmplus_geo_exempt$npmplus_geo_acme" $npmplus_geo_deny {\n'
            printf '    default 0;\n'
            printf '    "100" 1;\n'
            printf '}\n\n'
        else
            # Sans blocage par pays, la variable doit quand même exister, pour que
            # server_http.conf ait la même tête dans les deux cas.
            printf 'map $npmplus_geo_ban $npmplus_geo_deny {\n'
            printf '    default 0;\n'
            printf '}\n\n'
        fi

        # Second arbre, cette fois avec le code pays comme valeur. Coûte la même
        # mémoire une deuxième fois et ne sert qu'à la colonne du journal.
        #
        # En mode liste blanche, n'y figurent que les pays autorisés — pour une
        # requête bloquée il reste donc « - ». Ce n'est pas une panne : les listes
        # des 200 autres pays n'ont jamais été chargées.
        if [ "$GEO_LOG_COUNTRY_OPT" = "true" ] && [ -s "$GEO_COUNTRY_CONF" ]; then
            printf 'geo $npmplus_geo_country {\n'
            printf '    default "-";\n'
            printf '    include %s;\n' "$GEO_COUNTRY_CONF"
            printf '}\n\n'
        else
            printf 'map $npmplus_geo_ban $npmplus_geo_country {\n'
            printf '    default "-";\n'
            printf '}\n\n'
        fi

        printf 'map "$npmplus_geo_ban$npmplus_geo_deny" $npmplus_geo_blocked {\n'
        printf '    default 1;\n'
        printf '    "00" 0;\n'
        printf '}\n\n'
        # Volontairement $time_iso8601 plutôt que $time_local : ce dernier contient
        # une espace avant le fuseau horaire et décale donc chaque numéro de colonne
        # dans awk de un. Le pays est ainsi toujours en colonne 4.
        printf 'log_format npmplus_geo '"'"'$time_iso8601 $host $remote_addr $npmplus_geo_country "$request" $status "$http_user_agent"'"'"';\n'
    } > "$GEO_HTTP"
}

# Modèle de la page de blocage. Créé seulement s'il n'existe pas encore — vos
# propres modifications du fichier survivent ainsi aux mises à jour.
geo_write_page() {
    [ -s "$GEO_PAGE" ] && return 0
    cat > "$GEO_PAGE" <<'HTML'
<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Zugriff gesperrt / Access denied</title>
<style>
  :root { color-scheme: light dark; }
  body {
    margin: 0; min-height: 100vh; display: flex; align-items: center;
    justify-content: center; padding: 2rem;
    font: 16px/1.6 system-ui, -apple-system, "Segoe UI", sans-serif;
    background: #f4f4f5; color: #18181b;
  }
  @media (prefers-color-scheme: dark) {
    body { background: #18181b; color: #e4e4e7; }
    .card { background: #27272a !important; border-color: #3f3f46 !important; }
    .hint { color: #a1a1aa !important; }
  }
  .card {
    max-width: 34rem; background: #fff; border: 1px solid #e4e4e7;
    border-radius: .75rem; padding: 2rem;
  }
  h1 { margin: 0 0 .25rem; font-size: 1.35rem; }
  h2 { margin: 1.75rem 0 .25rem; font-size: 1.1rem; font-weight: 600; }
  p { margin: .5rem 0; }
  .hint { color: #52525b; font-size: .9rem; margin-top: 1.75rem; }
</style>
</head>
<body>
  <div class="card">
    <h1>Zugriff gesperrt</h1>
    <p>Diese Seite nimmt derzeit keine Anfragen aus deiner Region entgegen.</p>
    <p>Wenn du meinst, dass das ein Versehen ist, wende dich bitte an den Betreiber der Seite und nenne ihm den Zeitpunkt sowie deine IP-Adresse.</p>

    <h2>Access denied</h2>
    <p>This site currently does not accept requests from your region.</p>
    <p>If you believe this is a mistake, please contact the site owner and mention the time of your visit and your IP address.</p>

    <p class="hint">HTTP 403</p>
  </div>
</body>
</html>
HTML
    chmod 644 "$GEO_PAGE"
    log "Block page created at ${GEO_PAGE} — edit it to your liking, it is never overwritten"
}

# Les listes présentes correspondent-elles encore à la configuration et sont-elles
# assez récentes ? Alors on économise le téléchargement et on démarre tout de
# suite. La passe en arrière-plan récupère de toute façon des listes fraîches.
geo_cache_valid() {
    [ -s "$GEO_RANGES" ] || return 1
    [ -f "$GEO_META" ] || return 1
    [ "$(cat "$GEO_META" 2>/dev/null)" = "$GEO_SIG" ] || return 1
    if [ "$GEO_LOG_COUNTRY_OPT" = "true" ] && [ ! -s "$GEO_COUNTRY_CONF" ]; then
        return 1
    fi
    # Rafraîchissement désactivé : la liste présente vaut alors sans limite d'âge.
    [ "${GEO_REFRESH_OPT:-0}" -gt 0 ] 2>/dev/null || return 0
    find "$GEO_RANGES" -mmin "-$((GEO_REFRESH_OPT * 60))" 2>/dev/null | grep -q . || return 1
    return 0
}

mkdir -p "$GEO_DIR" "$CUSTOM_NGINX"

# Sélection de pays toute faite. Juste un raccourci pour geo_countries — ce qui en
# sort va dans la même liste et peut s'y compléter.
#
# high_risk : pays d'origine d'où, sur un serveur privé, n'arrivent en pratique que
# des accès automatisés. Volontairement EXCLUS : les grands pays d'Internet avec
# beaucoup de vrais utilisateurs (IN, BR, MX, ID, TR) — le préjudice des visiteurs
# bloqués y pèse plus lourd que le gain. Qui les veut quand même les ajoute en plus
# dans geo_countries.
geo_preset_countries() {
    case "$1" in
        high_risk)
            printf '%s' "cn ru kp ir pk bd vn my th ph ng gh za ar co eg" ;;
        *)
            printf '' ;;
    esac
}

GEO_COUNTRIES=""
geo_add_country() {
    local cc
    cc=$(trim "$1" | tr 'A-Z' 'a-z')
    [ -n "$cc" ] || return 0
    case "$cc" in
        [a-z][a-z]) ;;
        *) warn "Ignoring country entry '${cc}' — expected a two-letter country code like 'cn'"; return 0 ;;
    esac
    # Éviter les doublons : la présélection et la liste propre se recoupent
    # facilement, un pays deux fois dans le bloc geo ne ferait que du travail
    # inutile pour nginx.
    case " ${GEO_COUNTRIES}" in
        *" ${cc} "*) return 0 ;;
    esac
    GEO_COUNTRIES="${GEO_COUNTRIES}${cc} "
}

case "$GEO_PRESET_OPT" in
    none|"") ;;
    high_risk)
        case "$GEO_MODE_OPT" in
            allow)
                warn "geo_preset '${GEO_PRESET_OPT}' is meant for geo_mode 'block' — ignoring it, otherwise it would be an allow list"
                ;;
            off)
                # Erreur de manipulation la plus fréquente : présélection choisie,
                # interrupteur oublié.
                warn "geo_preset '${GEO_PRESET_OPT}' is set, but geo_mode is 'off' — nothing is blocked. Set geo_mode to 'block' to activate it"
                ;;
            *)
                for cc in $(geo_preset_countries "$GEO_PRESET_OPT"); do
                    geo_add_country "$cc"
                done
                log "Country preset '${GEO_PRESET_OPT}' adds $(printf '%s' "$GEO_COUNTRIES" | wc -w) countries"
                ;;
        esac
        ;;
    *)
        warn "Unknown geo_preset '${GEO_PRESET_OPT}' — ignoring it" ;;
esac

while IFS= read -r cc; do
    geo_add_country "$cc"
done < <(jq -r '.geo_countries // [] | .[]' "$OPTIONS")

if [ "$GEO_MODE_OPT" = "off" ] && [ -n "$GEO_COUNTRIES" ]; then
    warn "geo_countries is filled, but geo_mode is 'off' — nothing is blocked. Set geo_mode to 'block' to activate it"
fi

GEO_ACTIVE=false
case "$GEO_MODE_OPT" in
    block|allow)
        if [ -z "$GEO_COUNTRIES" ]; then
            warn "geo_mode is '${GEO_MODE_OPT}' but no country is selected — set geo_preset or geo_countries. Country filter stays OFF"
        else
            # block : tout est autorisé, les pays listés sont bloqués.
            # allow : tout est bloqué, les pays listés sont autorisés.
            if [ "$GEO_MODE_OPT" = "block" ]; then
                GEO_DEFAULT=0; GEO_MARK=1
            else
                GEO_DEFAULT=1; GEO_MARK=0
            fi
            GEO_SIG="mode=${GEO_MODE_OPT} mark=${GEO_MARK} country_log=${GEO_LOG_COUNTRY_OPT} countries=${GEO_COUNTRIES}"
            # shellcheck disable=SC2086
            if geo_cache_valid; then
                log "Country lists on disk are still current ($(grep -c ';' "$GEO_RANGES") ranges) — skipping download"
                GEO_ACTIVE=true
            elif geo_fetch "$GEO_MARK" "$GEO_RANGES" $GEO_COUNTRIES; then
                GEO_ACTIVE=true
            elif [ -s "$GEO_RANGES" ]; then
                warn "Country lists could not be downloaded — keeping the previous lists"
                GEO_ACTIVE=true
            else
                warn "Country lists could not be downloaded and none are cached — country filter stays OFF"
            fi
        fi
        ;;
    off)
        ;;
    *)
        warn "Unknown geo_mode '${GEO_MODE_OPT}' — country filter stays OFF"
        ;;
esac

# La liste d'adresses isolées est indépendante du blocage par pays et fonctionne
# aussi avec geo_mode « off ».
GEO_DENY_COUNT=$(jq -r '[.geo_deny_ips // [] | .[] | select(. != "")] | length' "$OPTIONS")

if [ "$GEO_ACTIVE" = "true" ] || [ "$GEO_DENY_COUNT" -gt 0 ]; then
    if [ "$GEO_ACTIVE" = "true" ]; then
        geo_write_conf "$GEO_DEFAULT"
        log "Country filter active (${GEO_MODE_OPT}): $(printf '%s' "$GEO_COUNTRIES" | tr ' ' ',' | sed 's/,$//'), $(grep -c ';' "$GEO_RANGES") ranges"
    else
        geo_write_conf ""
    fi
    [ "$GEO_DENY_COUNT" -gt 0 ] && log "IP deny list active: ${GEO_DENY_COUNT} entries"

    # Journaliser les requêtes bloquées dans un fichier à part. Le log d'accès
    # normal de NPMplus reste intact à côté.
    GEO_SERVER_CONF="access_log ${GEO_BLOCK_LOG} npmplus_geo if=\$npmplus_geo_blocked;"

    if [ "$GEO_DENY_ACTION_OPT" = "444" ]; then
        # 444 est propre à nginx : fermer la connexion sans répondre une seule
        # ligne. Il n'y a donc naturellement pas de page.
        GEO_SERVER_CONF="${GEO_SERVER_CONF}
if (\$npmplus_geo_ban) { return 444; }
if (\$npmplus_geo_deny) { return 444; }"
    else
        geo_write_page
        # Détour par un code à nous plutôt que 403 direct : un « error_page 403 »
        # intercepterait aussi les 403 de CrowdSec et des listes d'accès et
        # remplacerait leurs pages par la nôtre. 460 n'appartient qu'à nous.
        GEO_SERVER_CONF="${GEO_SERVER_CONF}
if (\$npmplus_geo_ban) { return 460; }
if (\$npmplus_geo_deny) { return 460; }
error_page 460 =403 /npmplus-geo-blocked.html;
location = /npmplus-geo-blocked.html { internal; alias ${GEO_PAGE}; }"
    fi

    geo_include "$CUSTOM_NGINX/http_top.conf" "include ${GEO_HTTP};"
    geo_include "$CUSTOM_NGINX/server_http.conf" "$GEO_SERVER_CONF"
    log "Blocked requests are logged to ${GEO_BLOCK_LOG} (response: ${GEO_DENY_ACTION_OPT})"
else
    # Nettoyer aussi à l'état désactivé, sinon un blocage déjà posé resterait actif
    # après passage à « off ».
    geo_strip "$CUSTOM_NGINX/http_top.conf"
    geo_strip "$CUSTOM_NGINX/server_http.conf"
    rm -f "$GEO_HTTP"
fi

###############################################################################
# Passage à l'init d'origine
#
# Volontairement pas de exec : ce script reste PID 1 et intercepte SIGTERM
# lui-même. Avec exec, tini serait PID 1 et mourrait au signal — le conteneur
# finirait alors avec le code 143, ce que le Supervisor signale comme « l'app n'a
# pas traité SIGTERM ». De plus, le processus tail du miroir de logs ne recevrait
# jamais de signal, car tini ne transmet qu'à son propre enfant.
#
# tini tourne avec -g pour que le signal aille à tout le groupe de processus de
# NPMplus et pas seulement à entrypoint.sh. Et avec -s : comme tini n'est pas
# PID 1 ici, il doit s'enregistrer comme child subreaper, sinon les processus
# orphelins atterrissent sur ce script et ne sont pas nettoyés.
###############################################################################
log "Starting NPMplus — UI at https://<HA-IP>:${ADMIN_PORT_OPT}"

TINI=$(command -v tini || true)
if [ -n "$TINI" ]; then
    "$TINI" -s -g -- entrypoint.sh &
else
    warn "tini not found — starting entrypoint.sh directly"
    entrypoint.sh &
fi
APP_PID=$!

# Les registres déplacent en permanence des blocs d'adresses. Sans rafraîchissement,
# la liste bloquerait les mauvaises personnes au bout de quelques mois. Après le
# démarrage seulement, pour qu'un téléchargement bloquant ne retarde pas le
# démarrage du proxy.
if [ "$GEO_ACTIVE" = "true" ] && [ "${GEO_REFRESH_OPT:-0}" -gt 0 ] 2>/dev/null; then
    (
        while sleep "$((GEO_REFRESH_OPT * 3600))"; do
            before=$(md5sum "$GEO_RANGES" 2>/dev/null | cut -d' ' -f1)
            # shellcheck disable=SC2086
            geo_fetch "$GEO_MARK" "$GEO_RANGES" $GEO_COUNTRIES || continue
            after=$(md5sum "$GEO_RANGES" 2>/dev/null | cut -d' ' -f1)
            # Un reload relance tous les workers — seulement en cas de vrai changement.
            if [ "$before" != "$after" ]; then
                nginx -s reload 2>/dev/null \
                    && log "Country lists updated, nginx reloaded" \
                    || warn "Country lists updated, but nginx reload failed"
            fi
        done
    ) &
    GEO_PID=$!
    log "Country lists are refreshed every ${GEO_REFRESH_OPT} h"
fi

###############################################################################
# Rattrapage CrowdSec
#
# Le Supervisor démarre toutes les apps de niveau « services » sans ordre fixe. Si
# NPMplus passe avant CrowdSec, la LAPI ne répond pas encore au contrôle
# préalable — le bouncer resterait alors éteint jusqu'au prochain redémarrage de
# l'app, alors que CrowdSec tourne peu après. C'est exactement ce qui se produit
# après chaque redémarrage de Home Assistant OS.
#
# D'où ce questionnement en arrière-plan. Volontairement après le démarrage du
# proxy : l'attente ne doit pas retenir nginx, sinon toute la redirection est
# morte pendant des minutes.
#
# L'activation se fait par redémarrage de l'app, PAS par « nginx -s reload ».
# Mesuré sur le système en marche : après le reload, le bouncer ne récupérait plus
# aucune décision, seul un redémarrage manuel de l'app le ramenait à la vie. L'app
# annonçait pourtant le reload comme réussi.
#
# Ce n'est pas faute de hooks — conf.d/crowdsec.conf avec cs.init() est dans la
# configuration nginx indépendamment de ENABLED. Où exactement l'ancien état
# survit au reload (init_by_lua, le shared dict crowdsec_cache, ou les anciens
# workers encore ouverts) n'a pas été déterminé. Peu importe pour le résultat :
# seul le redémarrage est prouvé efficace, donc on redémarre.
###############################################################################

# Redémarrage via l'API du Supervisor. /addons/self/restart est accessible avec
# son propre token, hassio_api: true est dans config.yaml.
cs_restart_addon() {
    [ -n "${SUPERVISOR_TOKEN:-}" ] || return 1
    curl -s -m 30 -X POST         -H "Authorization: Bearer ${SUPERVISOR_TOKEN}"         "http://supervisor/addons/self/restart" >/dev/null 2>&1
}
if [ "$CS_RETRY_WANTED" = "true" ] && [ "${CS_RETRY_OPT:-0}" -gt 0 ] 2>/dev/null; then
    (
        CS_DEADLINE=$(( $(date +%s) + CS_RETRY_OPT * 60 ))
        while [ "$(date +%s)" -lt "$CS_DEADLINE" ]; do
            sleep 30
            case "$(check_lapi "$CS_LAPI_OPT" "$CS_KEY_OPT")" in
                200|404)
                    cs_apply_conf
                    if [ "$CS_RETRY_RESTART_OPT" != "true" ]; then
                        warn "CrowdSec is up now and crowdsec.conf was written, but"
                        warn "crowdsec_retry_restart is off — the bouncer stays inactive until"
                        warn "the add-on is restarted by hand. A reload is not enough."
                        exit 0
                    fi
                    # Frein de boucle : si CrowdSec clignote, l'app se
                    # redémarrerait sinon elle-même chaque minute. Un tampon par
                    # redémarrage, au plus tôt toutes les 10 minutes.
                    CS_STAMP=/data/crowdsec/.retry_restart
                    CS_NOW=$(date +%s)
                    CS_LAST=$(cat "$CS_STAMP" 2>/dev/null || echo 0)
                    case "$CS_LAST" in *[!0-9]*|"") CS_LAST=0 ;; esac
                    if [ "$(( CS_NOW - CS_LAST ))" -lt 600 ]; then
                        warn "CrowdSec is up now, but the add-on already restarted for this"
                        warn "less than 10 min ago — not restarting again. If CrowdSec keeps"
                        warn "flapping, restart the add-on by hand once it is stable."
                        exit 0
                    fi
                    echo "$CS_NOW" > "$CS_STAMP" 2>/dev/null || true
                    log "CrowdSec is up now — restarting the add-on to activate the bouncer"
                    if cs_restart_addon; then
                        # Le Supervisor va envoyer SIGTERM. Ne plus rien faire ici.
                        exit 0
                    fi
                    warn "CrowdSec is up now and crowdsec.conf was written, but the restart"
                    warn "via the Supervisor failed. Restart the add-on by hand — without it"
                    warn "the bouncer fetches no decisions at all."
                    exit 0
                    ;;
            esac
        done
        warn "CrowdSec still unreachable after ${CS_RETRY_OPT} min — bouncer stays OFF."
        warn "Check the address in crowdsec_lapi_url and whether the CrowdSec add-on is running."
    ) &
    CS_RETRY_PID=$!
    log "CrowdSec was not reachable at start — retrying every 30 s for up to ${CS_RETRY_OPT} min"
fi

###############################################################################
# Veilleur CrowdSec
#
# Si CrowdSec redémarre pendant que NPMplus tourne (mise à jour, redémarrage de
# l'app, redémarrage de Home Assistant sans redémarrage de NPMplus), le bouncer ne
# se remet pas — jusqu'à ce que NPMplus soit redémarré à la main. C'est la même
# situation que le rattrapage ci-dessus, mais en pleine exploitation.
#
# D'où cette vérification permanente en arrière-plan : CrowdSec est-il vivant ? Si
# le veilleur constate une panne puis le retour, il redémarre l'app dès que LAPI
# et AppSec répondent à nouveau.
#
# On interroge /health : cela ne demande pas de clé de bouncer. Avec la clé, chaque
# requête compterait dans CrowdSec comme un appel du bouncer, et le User-Agent du
# veilleur y apparaîtrait à la place de celui du bouncer nginx. Les versions plus
# anciennes de CrowdSec sans /health répondent 404 — cela aussi prouve que la LAPI
# vit. Seuls « 000 » (pas de connexion) et 5xx comptent comme panne.
#
# Frein : au plus un redémarrage toutes les 5 minutes (tampon comme pour le
# rattrapage). Contrairement à là-bas, un redémarrage n'est pas abandonné mais
# différé — si CrowdSec redémarre deux fois de suite, le bouncer resterait sinon
# de nouveau en panne après le second.
###############################################################################
CS_WATCH_INTERVAL=10
CS_WATCH_MIN_GAP=300

cs_alive() {
    local code
    code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' \
        -A "npmplus-addon/1.0" "${1%/}${2:-}" 2>/dev/null || true)
    case "${code:-000}" in
        000|5??) return 1 ;;
    esac
    return 0
}

if [ "$CS_ACTIVE" = "true" ] && [ "$CS_RETRY_RESTART_OPT" = "true" ]; then
    (
        set +e
        CS_DOWN_SINCE=0
        CS_UP_STREAK=0
        CS_STAMP=/data/crowdsec/.retry_restart
        while true; do
            sleep "$CS_WATCH_INTERVAL"
            CS_UP=true
            cs_alive "$CS_LAPI_OPT" "/health" || CS_UP=false
            if [ "$CS_UP" = "true" ] && [ -n "$CS_APPSEC_OPT" ]; then
                cs_alive "$CS_APPSEC_OPT" "/" || CS_UP=false
            fi

            if [ "$CS_UP" = "false" ]; then
                CS_UP_STREAK=0
                if [ "$CS_DOWN_SINCE" -eq 0 ]; then
                    CS_DOWN_SINCE=$(date +%s)
                    warn "CrowdSec stopped answering — the add-on restarts itself once it is back,"
                    warn "otherwise the bouncer would stay stuck until a manual restart."
                fi
                continue
            fi

            [ "$CS_DOWN_SINCE" -eq 0 ] && continue

            # Deux bonnes réponses de suite : CrowdSec annonce LAPI et AppSec prêtes
            # séparément, et juste après le démarrage l'une des deux peut retomber.
            CS_UP_STREAK=$(( CS_UP_STREAK + 1 ))
            [ "$CS_UP_STREAK" -lt 2 ] && continue

            CS_NOW=$(date +%s)
            CS_LAST=$(cat "$CS_STAMP" 2>/dev/null || echo 0)
            case "$CS_LAST" in *[!0-9]*|"") CS_LAST=0 ;; esac
            if [ "$(( CS_NOW - CS_LAST ))" -lt "$CS_WATCH_MIN_GAP" ]; then
                # Ne signaler qu'une fois par période d'attente, pas toutes les 10 s.
                if [ "$CS_UP_STREAK" -eq 2 ]; then
                    log "CrowdSec is back, but the add-on restarted less than $(( CS_WATCH_MIN_GAP / 60 )) min ago —"
                    log "restart postponed until $(date -d "@$(( CS_LAST + CS_WATCH_MIN_GAP ))" '+%H:%M:%S' 2>/dev/null || echo later)."
                fi
                continue
            fi

            echo "$CS_NOW" > "$CS_STAMP" 2>/dev/null
            log "CrowdSec is back after $(( CS_NOW - CS_DOWN_SINCE )) s — restarting the add-on so the bouncer reconnects"
            if cs_restart_addon; then
                exit 0
            fi
            warn "Restart via the Supervisor failed. Restart the add-on by hand — otherwise"
            warn "the bouncer may stay stuck."
            CS_DOWN_SINCE=0
            CS_UP_STREAK=0
        done
    ) &
    CS_WATCH_PID=$!
    log "CrowdSec watcher active — the add-on restarts itself after a CrowdSec restart"
fi

_term() {
    log "SIGTERM received, stopping NPMplus..."
    kill -TERM "$APP_PID" 2>/dev/null || true
    [ -n "${TAIL_PID:-}" ] && kill -TERM "$TAIL_PID" 2>/dev/null || true
    [ -n "${GEO_PID:-}" ] && kill -TERM "$GEO_PID" 2>/dev/null || true
    [ -n "${CS_RETRY_PID:-}" ] && kill -TERM "$CS_RETRY_PID" 2>/dev/null || true
    [ -n "${CS_WATCH_PID:-}" ] && kill -TERM "$CS_WATCH_PID" 2>/dev/null || true
    # nginx a besoin d'un instant pour fermer les connexions ouvertes.
    wait "$APP_PID" 2>/dev/null || true
    log "NPMplus stopped"
    exit 0
}
trap _term SIGTERM SIGINT

# errexit désactivé ici : un code de sortie non nul doit être évalué et non
# transmis silencieusement avant que l'avertissement ne soit dans le journal.
set +e
wait "$APP_PID"
APP_EXIT=$?
set -e

# Arriver ici sans signal signifie : NPMplus est mort de lui-même.
# Transmettre le code de sortie pour que le watchdog du Supervisor réagisse.
warn "NPMplus exited without a stop request (exit code ${APP_EXIT})"
[ -n "${TAIL_PID:-}" ] && kill -TERM "$TAIL_PID" 2>/dev/null || true
[ -n "${GEO_PID:-}" ] && kill -TERM "$GEO_PID" 2>/dev/null || true
[ -n "${CS_RETRY_PID:-}" ] && kill -TERM "$CS_RETRY_PID" 2>/dev/null || true
[ -n "${CS_WATCH_PID:-}" ] && kill -TERM "$CS_WATCH_PID" 2>/dev/null || true
exit "$APP_EXIT"

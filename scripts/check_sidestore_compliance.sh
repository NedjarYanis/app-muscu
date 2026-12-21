#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# Garde-fou SideStore / 0 EUR — App_Muscu (APPLE KINETIC V2)
# Vérifie l'absence totale d'entitlements, clés Info.plist et packages payants
# ou incompatibles SideStore (hors commentaires XML / YAML), la présence des
# schémas deep-link iOS (spotify, basicfit), et l'absence de secrets embarqués
# dans codemagic.yaml (mode 100 % BYOK).
# =============================================================================

ROOT_DIR="${1:-$(pwd)}"
INFO_PLIST="${ROOT_DIR}/ios/Runner/Info.plist"
PUBSPEC="${ROOT_DIR}/pubspec.yaml"
CODEMAGIC="${ROOT_DIR}/codemagic.yaml"
ERRORS=0

fail() {
  echo "[FAIL] $1" >&2
  ERRORS=$((ERRORS + 1))
}

pass() {
  echo "[OK]   $1"
}

strip_xml_comments() {
  local file="$1"
  if command -v perl >/dev/null 2>&1; then
    perl -0777 -pe 's/<!--.*?-->//gs' "$file"
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$file" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
sys.stdout.write(re.sub(r"<!--.*?-->", "", text, flags=re.S))
PY
  elif command -v python >/dev/null 2>&1; then
    python - "$file" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
sys.stdout.write(re.sub(r"<!--.*?-->", "", text, flags=re.S))
PY
  else
    # Fallback minimal si ni perl ni python ne sont disponibles.
    sed -E ':a;N;$!ba;s/<!--[^>]*-->//g' "$file"
  fi
}

strip_yaml_comments() {
  local file="$1"
  if command -v perl >/dev/null 2>&1; then
    perl -pe '
      s/(^|\s)#.*$// unless /^\s*["\x27]/;
    ' "$file"
  else
    sed -E 's/(^|[[:space:]])#.*$//' "$file"
  fi
}

echo "=== Audit Conformité SideStore (0 EUR) ==="
echo "Répertoire analysé : ${ROOT_DIR}"

# 1. Vérification des fichiers iOS (Info.plist + tous les *.entitlements)
PLIST_FORBIDDEN_REGEX='com\.apple\.developer\.applesignin|com\.apple\.developer\.healthkit|com\.apple\.developer\.icloud|aps-environment|NSHealthShareUsageDescription|NSHealthUpdateUsageDescription|sign_in_with_apple|icloud_storage|firebase_messaging'

if [[ ! -f "$INFO_PLIST" ]]; then
  fail "Fichier manquant : ios/Runner/Info.plist"
else
  STRIPPED_PLIST="$(strip_xml_comments "$INFO_PLIST")"
  if echo "$STRIPPED_PLIST" | grep -iEn "$PLIST_FORBIDDEN_REGEX" >/dev/null; then
    fail "Entrée interdite SideStore détectée dans ios/Runner/Info.plist :"
    echo "$STRIPPED_PLIST" | grep -iEn "$PLIST_FORBIDDEN_REGEX" >&2 || true
  else
    pass "ios/Runner/Info.plist ne contient aucune entrée interdite SideStore."
  fi

  # Vérification stricte de LSApplicationQueriesSchemes (spotify + basicfit)
  if ! echo "$STRIPPED_PLIST" | grep -iFq "<key>LSApplicationQueriesSchemes</key>"; then
    fail "Clé <key>LSApplicationQueriesSchemes</key> absente de ios/Runner/Info.plist."
  else
    SCHEMES_BLOCK="$(
      echo "$STRIPPED_PLIST" | awk '
        BEGIN { IGNORECASE=1; in_key=0; in_arr=0 }
        /<key>[[:space:]]*LSApplicationQueriesSchemes[[:space:]]*<\/key>/ { in_key=1; next }
        in_key && /<array>/ { in_arr=1 }
        in_arr { print }
        in_arr && /<\/array>/ { exit }
      '
    )"
    if echo "$SCHEMES_BLOCK" | grep -iEq '<string>[[:space:]]*spotify[[:space:]]*</string>'; then
      pass "LSApplicationQueriesSchemes contient le schéma 'spotify'."
    else
      fail "Schéma 'spotify' manquant dans LSApplicationQueriesSchemes (ios/Runner/Info.plist)."
    fi
    if echo "$SCHEMES_BLOCK" | grep -iEq '<string>[[:space:]]*basicfit[[:space:]]*</string>'; then
      pass "LSApplicationQueriesSchemes contient le schéma 'basicfit'."
    else
      fail "Schéma 'basicfit' manquant dans LSApplicationQueriesSchemes (ios/Runner/Info.plist)."
    fi
  fi
fi

# Entitlements (ios/Runner/Runner.entitlements + tout autre *.entitlements sous ios/)
ENTITLEMENTS_FOUND=0
if [[ -d "${ROOT_DIR}/ios" ]]; then
  while IFS= read -r -d '' ent_file; do
    ENTITLEMENTS_FOUND=$((ENTITLEMENTS_FOUND + 1))
    rel_ent="${ent_file#"${ROOT_DIR}/"}"
    STRIPPED_ENT="$(strip_xml_comments "$ent_file")"
    if echo "$STRIPPED_ENT" | grep -iEn "$PLIST_FORBIDDEN_REGEX" >/dev/null; then
      fail "Entitlement interdit SideStore détecté dans ${rel_ent} :"
      echo "$STRIPPED_ENT" | grep -iEn "$PLIST_FORBIDDEN_REGEX" >&2 || true
    else
      pass "${rel_ent} conforme SideStore."
    fi
  done < <(find "${ROOT_DIR}/ios" -type f -iname "*.entitlements" -print0)
fi
if [[ "$ENTITLEMENTS_FOUND" -eq 0 ]]; then
  pass "Aucun fichier *.entitlements restreint détecté sous ios/."
fi

# 2. Vérification de pubspec.yaml (hors commentaires YAML)
PUBSPEC_FORBIDDEN_REGEX='(sign_in_with_apple|icloud_storage|firebase_messaging|com\.apple\.developer\.applesignin|com\.apple\.developer\.healthkit|com\.apple\.developer\.icloud|aps-environment|^[[:space:]]*health[[:space:]]*:|^[[:space:]]*health_kit[[:space:]]*:)'

if [[ ! -f "$PUBSPEC" ]]; then
  fail "Fichier manquant : pubspec.yaml"
else
  STRIPPED_PUBSPEC="$(strip_yaml_comments "$PUBSPEC")"
  if echo "$STRIPPED_PUBSPEC" | grep -iEn "$PUBSPEC_FORBIDDEN_REGEX" >/dev/null; then
    fail "Dépendance ou entrée interdite SideStore détectée dans pubspec.yaml :"
    echo "$STRIPPED_PUBSPEC" | grep -iEn "$PUBSPEC_FORBIDDEN_REGEX" >&2 || true
  else
    pass "pubspec.yaml ne contient aucune dépendance interdite SideStore."
  fi
fi

# 3. Garde-fou bonus BYOK / OAuth PKCE sur codemagic.yaml (si présent)
if [[ -f "$CODEMAGIC" ]]; then
  STRIPPED_CM="$(strip_yaml_comments "$CODEMAGIC")"
  CM_FORBIDDEN_REGEX='GEMINI_API_KEY|client_secret|SPOTIFY_CLIENT_SECRET|--dart-define-from-file'
  if echo "$STRIPPED_CM" | grep -iEn -- "$CM_FORBIDDEN_REGEX" >/dev/null; then
    fail "Secret ou injection interdite (GEMINI_API_KEY / client_secret / --dart-define-from-file) détectée dans codemagic.yaml (mode BYOK obligatoire)."
    echo "$STRIPPED_CM" | grep -iEn -- "$CM_FORBIDDEN_REGEX" >&2 || true
  else
    pass "codemagic.yaml respecte BYOK (aucun GEMINI_API_KEY, client_secret ni dart-define-from-file)."
  fi
fi

echo "========================================="
if [[ "$ERRORS" -gt 0 ]]; then
  echo "ÉCHEC : ${ERRORS} non-conformité(s) SideStore/sécurité détectée(s)." >&2
  exit 1
fi
echo "SUCCÈS : Conformité SideStore (0 EUR) & BYOK validée."

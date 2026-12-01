#!/usr/bin/env bash
# Заводит магазин VELIQEN на GitHub из этой папки: репозиторий veliqen-store, GitHub Pages, права автопубликации
# и вход для публикации из лаунчера. Перед каждым шагом, который что-то меняет на GitHub, спрашивает.
# Работает в копии (~/VELIQENLauncher-out/veliqen-store), эту папку не меняет. Сборку ОС не трогает.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
say() { printf '\n\033[1;31m▌\033[0m \033[1m%s\033[0m\n' "$*"; }
info() { printf '  %s\n' "$*"; }
warn() { printf '\033[33m  ! %s\033[0m\n' "$*"; }
die() { printf '\n\033[1;31mОшибка:\033[0m %s\n' "$*" >&2; exit 1; }
ask() {
    local a
    read -r -p "  $1 [Y/n] " a
    [[ -z "$a" || "$a" =~ ^[YyДд] ]]
}

say "1/6 Программы"
command -v git >/dev/null || die "нужен git: sudo apt install git"
if ! command -v gh >/dev/null; then
    ask "Нет GitHub CLI (gh). Поставить его: sudo apt install gh?" || die "нужен gh: sudo apt install gh"
    sudo apt install -y gh
fi
info "git и gh на месте"

say "2/6 Вход в GitHub"
if ! gh auth status -h github.com >/dev/null 2>&1; then
    info "Сейчас откроется вход: GitHub.com → HTTPS → Login with a web browser."
    info "gh покажет код — введи его на https://github.com/login/device"
    gh auth login -h github.com -p https -w -s workflow
fi
# Залить .github/workflows можно только с правом workflow.
if ! gh auth status -h github.com 2>&1 | grep -q "workflow"; then
    info "Нужно ещё право workflow (чтобы залить автопроверку) — подтверди в браузере"
    gh auth refresh -h github.com -s workflow
fi
LOGIN="$(gh api user --jq .login)"
info "ты вошёл как $LOGIN"

say "3/6 Чей магазин"
info "Лаунчер по умолчанию ищет магазин по адресу https://veliqen.github.io/veliqen-store/,"
info "то есть в организации veliqen. Создать её: https://github.com/account/organizations/new (тариф Free)."
info "Можно и у себя ($LOGIN) — тогда в лаунчере нужно будет поменять адрес магазина."
read -r -p "  Владелец [veliqen]: " OWNER
OWNER="${OWNER:-veliqen}"
TYPE="$(gh api "users/$OWNER" --jq .type 2>/dev/null || true)"
[ -n "$TYPE" ] || die "на GitHub нет «$OWNER». Создай организацию по ссылке выше и запусти скрипт снова"
REPO="$OWNER/veliqen-store"
OWNER_LC="$(printf '%s' "$OWNER" | tr '[:upper:]' '[:lower:]')"
URL="https://$OWNER_LC.github.io/veliqen-store/"
info "магазин: https://github.com/$REPO → $URL"

say "4/6 Репозиторий"
WORK="${VELIQEN_STORE_DIR:-$HOME/VELIQENLauncher-out/veliqen-store}"
if gh repo view "$REPO" >/dev/null 2>&1; then
    info "репозиторий уже есть: https://github.com/$REPO"
    if [ ! -d "$WORK/.git" ]; then
        rm -rf "$WORK"
        gh repo clone "$REPO" "$WORK"
    fi
else
    ask "Создать публичный репозиторий $REPO и залить туда магазин?" || die "остановлено, на GitHub ничего не менял"
    rm -rf "$WORK"
    mkdir -p "$WORK"
    cp -a "$HERE/." "$WORK/"
    cd "$WORK"
    sed -i "s#\"repo\": \"[^\"]*\"#\"repo\": \"$REPO\"#" store.json
    EMAIL="$(git config --global user.email || true)"
    git init -q -b main
    git add -A
    git -c user.name="$LOGIN" -c user.email="${EMAIL:-$LOGIN@users.noreply.github.com}" commit -q -m "VELIQEN Store"
    gh repo create "$REPO" --public --description "VELIQEN Store: widgets, AIZ apps and themes for VELIQEN Launcher" --source . --remote origin --push
    info "залито: https://github.com/$REPO"
fi

say "5/6 GitHub Pages и автопубликация"
if gh api -X POST "repos/$REPO/pages" -f build_type=workflow >/dev/null 2>&1 || gh api -X PUT "repos/$REPO/pages" -f build_type=workflow >/dev/null 2>&1; then
    info "Pages: публикация из GitHub Actions"
else
    warn "Pages не включились сами: https://github.com/$REPO/settings/pages → Source: GitHub Actions"
fi
if gh api -X PUT "repos/$REPO/actions/permissions/workflow" -f default_workflow_permissions=write -F can_approve_pull_request_reviews=false >/dev/null 2>&1; then
    info "Actions: чтение и запись (автопроверка сможет сливать заявки)"
else
    warn "права не выставились: https://github.com/$REPO/settings/actions → Workflow permissions: Read and write"
    [ "$TYPE" = "Organization" ] && warn "у организации то же: https://github.com/organizations/$OWNER/settings/actions"
fi
gh workflow run publish.yml -R "$REPO" >/dev/null 2>&1 && info "первая публикация запущена" || true

say "6/6 Вход для публикации из лаунчера"
CID="$(sed -n 's/.*"clientId": "\([^"]*\)".*/\1/p' "$WORK/store.json")"
if [ -n "$CID" ]; then
    info "вход уже настроен (clientId $CID)"
else
    if [ "$TYPE" = "Organization" ]; then NEW="https://github.com/organizations/$OWNER/settings/applications/new"; else NEW="https://github.com/settings/applications/new"; fi
    info "Открой $NEW и заполни:"
    info "  Application name: VELIQEN Store"
    info "  Homepage URL: $URL"
    info "  Authorization callback URL: $URL"
    info "  поставь галочку Enable Device Flow → Register application"
    info "Скопируй Client ID. Client secret НЕ создавай — он не нужен."
    read -r -p "  Client ID (Enter — сделаю позже, тогда запусти скрипт ещё раз): " CID
    if [ -n "$CID" ]; then
        [[ "$CID" =~ ^[A-Za-z0-9._-]{8,64}$ ]] || die "это не похоже на Client ID: «$CID»"
        cd "$WORK"
        sed -i "s#\"clientId\": \"[^\"]*\"#\"clientId\": \"$CID\"#" store.json
        EMAIL="$(git config --global user.email || true)"
        git add store.json
        git -c user.name="$LOGIN" -c user.email="${EMAIL:-$LOGIN@users.noreply.github.com}" commit -q -m "Sign-in for publishing from the launcher"
        git push -q origin main
        info "clientId записан в store.json и залит"
    fi
fi

say "Готово"
info "Через 2–3 минуты проверь: ${URL}store.json (там должен быть твой repo и clientId)"
info "Ход проверок и публикаций: https://github.com/$REPO/actions"
if [ "$OWNER_LC" != "veliqen" ]; then
    warn "Лаунчер по умолчанию ищет магазин у veliqen. Чтобы он нашёл твой, поменяй адрес на $URL"
    warn "(store.url в style.toml лаунчера) или напиши Claude владельца — он пропишет его в сборке."
fi

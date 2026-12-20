#!/bin/sh

GREEN=$'\033[32m'
GREEN_BOLD=$'\033[1;32m'
RED=$'\033[31m'
RED_BOLD=$'\033[1;31m'
NC=$'\033[0m'
NCN="$NC\n\n"
BLUE=$'\033[1;34m'
YELLOW=$'\033[1;33m'
CYAN=$'\033[1;96m'

ERROR="\n${RED} ❌${RED_BOLD}"
SUCCESS="\n${GREEN} ✅${GREEN_BOLD}"
INFO="\n${CYAN} ℹ️ "

XKEENUI_BIN="/opt/sbin/xkeen-ui-rework"
XKEENUI_INIT="/opt/etc/init.d/S99xkeen-ui-rework"
XKEENUI_CONF="/opt/etc/xkeen/xkeen-ui-rework.json"
LEGACY_BIN="/opt/sbin/xkeen-ui"
LEGACY_INIT="/opt/etc/init.d/S99xkeen-ui"
LEGACY_CONF="/opt/etc/xkeen/xkeen-ui.json"
STATIC_DIR="/opt/share/www/XKeen-UI"
LIGHTTPD_INIT="/opt/etc/init.d/S80lighttpd"
LIGHTTPD_DIR="/opt/etc/lighttpd"
LIGHTTPD_CONF="$LIGHTTPD_DIR/conf.d/90-xkeenui.conf"

PRERELEASE=""
LOCAL=false
ACTION=""
DEFAULT_PORT=1010
XKEENUI_PORT=$DEFAULT_PORT

for argument in "$@"; do
  case "$argument" in
    --force-prerelease) PRERELEASE=force ;;
    --allow-prerelease) PRERELEASE=allow ;;
    install|update|uninstall) ACTION=$argument ;;
  esac
done

spinner() {
  local pid=$1 msg=$2
  trap 'kill "$pid" 2>/dev/null; printf "\r${RED} ❌ ${NC}%s\033[K\n" "$msg"; printf "\033[?25h"; return 130' INT
  set -- ⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏
  printf "\033[?25l"
  while kill -0 "$pid" 2>/dev/null; do
    printf "\r${GREEN} %s ${NC} %s\033[K" "$1" "$msg"
    set -- "$@" "$1"
    shift
    usleep 100000
  done
  printf "\033[?25h"
  wait "$pid" && printf "\r ✔  %s\033[K\n" "$msg" || { printf "\r ❌ %s\033[K\n" "$msg"; return 1; }
}

get_arch() {
  case "$(opkg print-architecture)" in
    *aarch64*) ARCH='arm64-v8a' ;;
    *mipsel*)  ARCH='mips32le' ;;
    *mips*)    ARCH='mips32' ;;
    *) printf "${RED_BOLD}\n Не удалось определить архитектуру.${NCN}" >&2; exit 1 ;;
  esac
}

read_port() {
  XKEENUI_PORT=$(sed -n 's/^ARGS=.*-p \([0-9]*\).*/\1/p' $XKEENUI_INIT $LEGACY_INIT 2>/dev/null | head -n 1)
  XKEENUI_PORT=${XKEENUI_PORT:-$DEFAULT_PORT}
}

valid_port() {
  case "$1" in
    ''|*[!0-9]*|??????*) return 1 ;;
  esac
  [ "$1" -ge 1 ] && [ "$1" -le 65535 ]
}

ask_port() {
  local input
  while true; do
    input=""
    read -p " Порт веб-панели [$DEFAULT_PORT]: " input < /dev/tty || input=""
    input=${input:-$DEFAULT_PORT}
    valid_port "$input" && break
    printf "${RED_BOLD} Порт должен быть числом от 1 до 65535.${NC}\n"
  done
  XKEENUI_PORT=$input
}

download_files() {
  local base_url="https://github.com/watereks/XKeen-UI-rework/releases"
  local download_url="$base_url/latest/download"
  local bin_name="xkeen-ui-rework-$ARCH"
  local tmp_bin="$XKEENUI_BIN.part"

  if [ -n "$PRERELEASE" ]; then
    local tag_file="/tmp/xkeen_release_tag"
    local release_filter='.[0] | select(.prerelease == true) | .tag_name'
    [ "$PRERELEASE" = allow ] && release_filter='.[0].tag_name'
    trap "rm -f $tag_file" EXIT
    (curl -s https://api.github.com/repos/watereks/XKeen-UI-rework/releases | jq -re "$release_filter" > $tag_file) &
    if ! spinner $! "Поиск пререлиза..."; then
      printf "${RED_BOLD}\n Нет актуального пререлиза${NCN}"
      exit 1
    fi
    download_url="$base_url/download/$(cat $tag_file)"
  fi

  if [ "$LOCAL" = true ] && [ -f "/opt/tmp/$bin_name" ]; then
    ( set -e; mv "/opt/tmp/$bin_name" $XKEENUI_BIN && chmod +x $XKEENUI_BIN ) &
    if ! spinner $! "Локальная установка бинарника..."; then
      printf "${RED_BOLD}\n Не удалось переместить бинарник.${NCN}"
      exit 1
    fi
  else
    ( set -e; curl -Lsfo $tmp_bin $download_url/$bin_name && chmod +x $tmp_bin && mv -f $tmp_bin $XKEENUI_BIN ) &
    if ! spinner $! "Загрузка бинарника..."; then
      rm -f $tmp_bin
      printf "${RED_BOLD}\n Не удалось загрузить бинарник.${NCN}"
      exit 1
    fi
  fi
}

stop_panels() {
  $XKEENUI_INIT stop &>/dev/null || :
  $LEGACY_INIT stop &>/dev/null || :
  killall -q -9 xkeen-ui-rework xkeen-ui &>/dev/null || :
}

remove_legacy_panel() {
  rm -f $LEGACY_BIN $LEGACY_INIT
  if [ -f $LEGACY_CONF ] && [ ! -f $XKEENUI_CONF ]; then
    mv $LEGACY_CONF $XKEENUI_CONF
  fi
}

install_xkeenui() {
  if [[ -d $STATIC_DIR || -f $XKEENUI_BIN || -f $XKEENUI_INIT || -f $LIGHTTPD_CONF ]]; then
    printf "${YELLOW}\n Обнаружены файлы XKeen UI Rework, запуск переустановки...\n${NC}"
    uninstall_xkeenui
  fi

  ask_port

  printf "${INFO} Начинаем установку...${NCN}"

  [ -f "/opt/tmp/xkeen-ui-rework-$ARCH" ] && LOCAL=true

  download_files

  ( stop_panels; remove_legacy_panel ) &
  spinner $! "Остановка XKeen UI..."

  create_xkeenui_init

  sync & spinner $! "Запись данных..."

  $XKEENUI_INIT start &>/dev/null &
  if ! spinner $! "Запуск XKeen UI Rework..."; then
    printf "${RED_BOLD}\n Не удалось запустить XKeen UI Rework.${NCN}"
    exit 1
  fi

  finish_setup "установлен"
}

update_xkeenui() {
  [ -f "$XKEENUI_BIN" ] || [ -f "$LEGACY_BIN" ] || { printf "${ERROR} Ошибка: XKeen UI Rework не установлен!${NCN}"; exit 1; }

  printf "${INFO} Начинаем обновление...${NCN}"

  read_port
  download_files

  ( stop_panels; remove_legacy_panel ) &
  spinner $! "Остановка XKeen UI..."

  [ -f $XKEENUI_INIT ] || create_xkeenui_init
  legacy_installation_check

  sync & spinner $! "Запись данных..."

  $XKEENUI_INIT start &>/dev/null &
  if ! spinner $! "Запуск XKeen UI Rework..."; then
    printf "${RED_BOLD}\n Не удалось запустить XKeen UI Rework.${NCN}"
    exit 1
  fi

  finish_setup "обновлен"
}

uninstall_xkeenui() {
  printf "\n Данное действие ${RED_BOLD}удалит${NC} XKeen UI Rework, его файлы и зависимости.\n\n"
  read -p " Продолжить? [y/N]: " response < /dev/tty
  response=$(printf '%s' "$response" | tr -cd 'YyNn')
  case "$response" in
    [Yy]) printf "${INFO} Начинаем удаление...${NCN}";;
    *) printf "${ERROR} Отмена операции.${NCN}"; exit 1;;
  esac

  (
    if [[ -f "$LIGHTTPD_INIT" && -f "$LIGHTTPD_CONF" ]]; then
      if $LIGHTTPD_INIT status &>/dev/null; then
          $LIGHTTPD_INIT stop &>/dev/null || :
          opkg remove --autoremove --force-removal-of-dependent-packages lighttpd &>/dev/null
          rm -rf $LIGHTTPD_DIR
      fi
    fi
    if [ -f $XKEENUI_INIT ]; then
      if $XKEENUI_INIT status &>/dev/null; then
        $XKEENUI_INIT stop &>/dev/null || :
        killall -q -9 xkeen-ui-rework || :
      fi
    fi
  ) &
  spinner $! "Остановка XKeen UI Rework..."

  (rm -rf $STATIC_DIR; rm -f $XKEENUI_BIN $XKEENUI_INIT) &
  spinner $! "Удаление файлов XKeen UI Rework..."
  printf "${SUCCESS} Удаление XKeen UI Rework завершено${NCN}"
}

finish_setup() {
  local ip=$(ip -4 a s br0 2>/dev/null | sed -n 's/.*inet \([0-9.]*\).*/\1/p'); ip=${ip:-"IP_Роутера"}

  printf "${SUCCESS} XKeen UI Rework успешно $1!${NCN}"
  printf " Панель доступна по адресу: ${GREEN_BOLD}http://$ip:$XKEENUI_PORT${NC}\n\n"
}

legacy_installation_check() {
  if [ -f "$LIGHTTPD_CONF" ]; then
    $LIGHTTPD_INIT status &>/dev/null && $LIGHTTPD_INIT stop
    rm -f "$LIGHTTPD_CONF"
    printf "${YELLOW}\n Веб-сервер lighttpd для работы XKeen UI Rework более не используется.\n${NC}"
    read -p " Удалить его? [Y/n]: " response < /dev/tty
    response=$(printf '%s' "$response" | tr -cd 'YyNn')
    case "$response" in
      [Nn]) return;;
      *) opkg remove --autoremove --force-removal-of-dependent-packages lighttpd; rm -rf $LIGHTTPD_DIR;;
    esac
  fi
}

create_xkeenui_init() {
  cat << EOF > $XKEENUI_INIT
#!/bin/sh

ENABLED=yes
PROCS=xkeen-ui-rework
ARGS="-p $XKEENUI_PORT"
PREARGS=""
DESC="\$PROCS"
PATH=/opt/sbin:/opt/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

. /opt/etc/init.d/rc.func
EOF
  chmod +x $XKEENUI_INIT
}

get_status() {
  if [ ! -f "$XKEENUI_BIN" ]; then
    if [ -f "$LEGACY_BIN" ]; then
      printf "Статус панели: ${YELLOW}установлена старая версия XKeen UI, требуется обновление${NC}"
    else
      printf "Статус панели: ${RED_BOLD}не установлена${NC}"
    fi
    return
  fi

  local version=$($XKEENUI_BIN -v 2>/dev/null | awk 'NR==1{print $3}')
  local status="${RED_BOLD}не запущена"

  version=${version:-"N/A"}

  pidof xkeen-ui-rework &>/dev/null && status="${GREEN_BOLD}запущена"
  printf "Статус панели: $status ${NC}[$version]"
}

get_arch

if [ -z "$ACTION" ]; then
  clear
  printf "${CYAN}"
  cat <<'EOF'
   _  __  __ __                       __  __ ____
  | |/ / / //_/___   ___   ____      / / / //  _/
  |   / / ,<  / _ \ / _ \ / __ \    / / / / / /
 /   | / /| |/  __//  __// / / /   / /_/ /_/ /
/_/|_|/_/ |_|\___/ \___//_/ /_/    \____//___/
EOF

  printf "${NC}\n$(get_status)\n"
  printf "Архитектура: ${GREEN_BOLD}$ARCH\n"
  printf "\nДобро пожаловать! Выберите действие:${NCN}"
  printf "  1. Установить/переустановить\n"
  printf "  2. Обновить\n"
  printf "  3. Удалить\n"
  printf "\n  0. Выйти\n\n"

  read -p "${GREEN_BOLD}>: ${NC}" ACTION < /dev/tty
fi

case $ACTION in
  1|install) install_xkeenui;;
  2|update) update_xkeenui;;
  3|uninstall) uninstall_xkeenui;;
  0) echo; exit;;
  *) printf "${ERROR} Неверный выбор.${NCN}"; exit 1;;
esac

#!/bin/bash
# Версия v5: оборудование, безопасность, хранение и Docker
set -euo pipefail
export LC_ALL=C
die() { echo "Ошибка: $*" >&2; exit 1; }
usage() { echo "Использование: $0 [файл_отчёта] | -h"; }
check_privileges() {
    if [ "$EUID" -eq 0 ]; then return; fi
    if ! id -nG | tr ' ' '\n' | grep -x sudo >/dev/null; then
        die 'Нужны права root или членство в sudo с рабочим sudo.'
    fi
    command -v sudo >/dev/null || die 'Установите пакет sudo.'
    sudo -v || die 'sudo не подтвердил полномочия.'
    # Повторный запуск с абсолютным путём сохраняет аргументы и рабочий каталог.
    exec sudo -- bash "$(readlink -f -- "$0")" "$@"
}
check_tool() {
    command -v "$1" >/dev/null 2>&1 || die "Нет $1. Установите пакет: apt install $2"
}
write_section() { printf '\n=== %s ===\n' "$1"; cat -- "$2"; }
log_run() { printf 'Скрипт был запущен: %s; формат=v5; пользователь=%s; отчёт=%s\n' "$(date '+%F %T')" "${SUDO_USER:-root}" "$report" >> "$base/log/report.log"; }
cleanup() {
    # Удаляется только собственный каталог, созданный mktemp.
    if [ -n "${tmpdir:-}" ] && [ -d "$tmpdir" ]; then rm -rf -- "$tmpdir"; fi
}
last_login() {
    local value=''
    if command -v lastlog2 >/dev/null; then
        value=$(lastlog2 -u "$1" 2>/dev/null | tail -n +2) || true
    fi
    if [ -z "$value" ] && command -v lslogins >/dev/null; then
        value=$(lslogins --noheadings --output LAST-LOGIN -- "$1" 2>/dev/null) || true
    fi
    if [ -z "${value// /}" ] || [[ "$value" == *'Never logged in'* ]]; then
        echo 'нет данных'
    else printf '%s\n' "$value"; fi
}
if [ "${1:-}" = -h ] || [ "${1:-}" = --help ]; then usage; exit 0; fi
[ "$#" -le 1 ] || { usage >&2; exit 1; }
check_privileges "$@"
export PATH="/usr/sbin:/usr/bin:/sbin:/bin:$PATH"
for program in lscpu lspci dmidecode lshw; do
    case "$program" in
        lscpu) package=util-linux;; lspci) package=pciutils;; *) package=$program;;
    esac
    check_tool "$program" "$package"
done
check_tool sshd openssh-server
check_tool chage passwd
report=${1:-PASSPORT/inventory.txt}
base=$(dirname -- "$report")
mkdir -p -- "$base/log" "$base/tmp"
chmod 700 "$base/tmp"
tmpdir=$(mktemp -d "$base/tmp/run.XXXXXXXX")
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
umask 077

# 1. Сбор исходных данных из v2.

date > "$tmpdir"/date.tmp
hostname > "$tmpdir"/host.tmp
whoami > "$tmpdir"/user.tmp
who > "$tmpdir"/sessions.tmp
pwd > "$tmpdir"/pwd.tmp
ls -la > "$tmpdir"/files.tmp
uname -srm > "$tmpdir"/kernel.tmp
getconf LONG_BIT > "$tmpdir"/bits.tmp
cat /etc/os-release > "$tmpdir"/os.tmp
lscpu > "$tmpdir"/cpu.tmp
lscpu --caches > "$tmpdir"/cache.tmp
cat /proc/cpuinfo > "$tmpdir"/cpuinfo.tmp
cat /proc/meminfo > "$tmpdir"/memory.tmp
dmidecode -t baseboard > "$tmpdir"/board.tmp
dmidecode -t bios > "$tmpdir"/bios.tmp
lspci > "$tmpdir"/pci.tmp
lshw -short > "$tmpdir"/hardware.tmp

# Дополнительные сырые данные безопасности.
getent passwd > "$tmpdir/passwd.tmp"
/usr/sbin/sshd -T > "$tmpdir/sshd.tmp"
# -ddd показывает реально открытые Include и значения с номерами строк.
/usr/sbin/sshd -T -ddd > /dev/null 2> "$tmpdir/sshd-trace.tmp"
ps -eo pid,ppid,user,pmem,comm --sort=-pmem > "$tmpdir/processes.tmp"
awk -F: '$2 == "" {print "Пустой пароль: " $1}' /etc/shadow > "$tmpdir/suspicious.tmp"
awk -F: '$3 == 0 && $1 != "root" {print "Дополнительный UID 0: " $1}' "$tmpdir/passwd.tmp" >> "$tmpdir/suspicious.tmp"
find /usr/bin /usr/sbin -type f -perm -4000 -printf '%m %u:%g %p\n' | sort > "$tmpdir/suid.tmp"
while IFS=: read -r name password uid gid info home shell; do
    if ((uid == 0 || uid >= 1000)); then
        printf '%s UID=%s; группы=%s\n' "$name" "$uid" "$(id -nG "$name")"
        printf 'Последний вход: '; last_login "$name"
        LC_ALL=C chage -l "$name" | grep '^Last password change' || true
    fi
done < "$tmpdir/passwd.tmp" > "$tmpdir/users.tmp"

# Подсистема хранения. Выбираю столбцы по именам, а не по позиции в lsblk
for tool in lsblk blockdev findmnt blkid; do
    check_tool "$tool" util-linux
done
check_tool df coreutils
lsblk -dnpe 7 -o NAME,TYPE > "$tmpdir/devices.tmp"
{
    printf 'Устройство | Байт | Байт в секторе | Секторов | Модель\n'
    while read -r dev type; do
        [ "$type" = disk ] || continue
        bytes=$(blockdev --getsize64 "$dev")
        sector=$(blockdev --getss "$dev")
        model=$(lsblk -dn -o MODEL "$dev" | sed 's/ *$//')
        # --getsz считает единицы по 512 байт, в том числе для диска с сектором 4096
        units=$(blockdev --getsz "$dev")
        printf '%s | %s | %s | %s | %s\n' "$dev" "$bytes" "$sector" "$((units * 512 / sector))" "${model:-—}"
    done < "$tmpdir/devices.tmp"
} > "$tmpdir/disks.tmp"

# Оставляю и сами диски, чтобы был виден диск без разделов
lsblk -p -e 7 -P -o NAME,TYPE,PKNAME,SIZE,PTTYPE,PARTUUID |
    awk '/ TYPE="(disk|part)"/' | sed 's/=""/="—"/g' > "$tmpdir/parts.tmp"
lsblk -p -e 7 -P -o NAME,FSTYPE,UUID,LABEL,SIZE,FSSIZE,FSUSED,FSUSE% |
    sed 's/=""/="—"/g' | awk '!seen[$0]++' > "$tmpdir/fs.tmp"
df -hT --local -x tmpfs -x devtmpfs -x overlay > "$tmpdir/df.tmp"
findmnt -rn -o SOURCE,TARGET,FSTYPE,OPTIONS |
    awk '$1 ~ /^\/dev\// {print}' > "$tmpdir/mounts.tmp"

# Для swap нет точки монтирования. Сверяю и источник, и каталог
findmnt --fstab -rn -o SOURCE,TARGET,FSTYPE,OPTIONS > "$tmpdir/fstab.tmp" || true
while read -r src point type options; do
    [ "$type" != swap ] || continue
    device=$(printf '%b' "$src")
    target=$(printf '%b' "$point")
    case "$device" in
        UUID=*|LABEL=*|PARTUUID=*|PARTLABEL=*)
            device=$(blkid -t "$device" -o device | head -n 1) || device='' ;;
    esac
    actual=$(findmnt -rn -M "$target" -o SOURCE --first-only || true)
    if [ -n "$actual" ] && [ -n "$device" ] &&
        { [ "$actual" = "$device" ] || [ "$actual" -ef "$device" ]; }; then
        state='смонтировано'
    else
        state='не смонтировано по записи fstab'
    fi
    printf '%s -> %s (%s, %s) | %s\n' "$src" "$point" "$type" "$options" "$state"
done < "$tmpdir/fstab.tmp" > "$tmpdir/compare.tmp"

# Отсутствие LVM допустимо. Ошибку чтения не выдаю за пустой список
{
    if ! command -v pvs >/dev/null || ! command -v vgs >/dev/null || ! command -v lvs >/dev/null; then
        echo 'LVM не используется'
    elif ! pvs --noheadings -o pv_name > "$tmpdir/pvnames.tmp"; then
        echo 'Ошибка чтения списка PV'
    elif ! grep -q '[^[:space:]]' "$tmpdir/pvnames.tmp"; then
        echo 'LVM не используется'
    else
        pvs --separator ' | ' -o pv_name,vg_name,pv_size,pv_free,pv_uuid
        vgs --separator ' | ' -o vg_name,pv_count,lv_count,vg_size,vg_free,vg_extent_size
        lvs -a --separator ' | ' -o vg_name,lv_name,lv_size,lv_attr,segtype,copy_percent,devices
    fi
} > "$tmpdir/lvm.tmp"

# Docker. Вызовы клиента делаю только при запущенной службе
{
    if ! command -v docker >/dev/null; then
        echo 'Docker не установлен'
    elif ! systemctl is-active --quiet docker; then
        echo 'Docker установлен, служба не запущена'
    else
        docker version --format 'Клиент {{.Client.Version}} | Сервер {{.Server.Version}}'
        echo 'Репозиторий | Тег | ID | Размер'
        docker images --format '{{.Repository}} | {{.Tag}} | {{.ID}} | {{.Size}}'
        docker ps --format '{{.ID}} | {{.Names}} | {{.Image}} | {{.Status}} | {{.Ports}}' > "$tmpdir/containers.tmp"
        if [ -s "$tmpdir/containers.tmp" ]; then
            echo 'ID | Имя | Образ | Статус | Порты'
            cat "$tmpdir/containers.tmp"
        else
            echo 'Запущенных контейнеров нет'
        fi
    fi
} > "$tmpdir/docker.tmp"

# 2. Формирование разделов из v2.

{
    echo '=== Дата ==='
    cat "$tmpdir"/date.tmp
    echo '=== Хост ==='
    cat "$tmpdir"/host.tmp
    echo '=== Пользователь ==='
    cat "$tmpdir"/user.tmp
    echo '=== Сеансы ==='
    cat "$tmpdir"/sessions.tmp
    echo '=== Текущий каталог ==='
    cat "$tmpdir"/pwd.tmp
    echo '=== Файлы ==='
    cat "$tmpdir"/files.tmp
    echo '=== Ядро и архитектура ==='
    cat "$tmpdir"/kernel.tmp
    printf 'Разрядность: '
    cat "$tmpdir"/bits.tmp
    echo '=== Операционная система ==='
    grep '^PRETTY_NAME=' "$tmpdir"/os.tmp | sed 's/^PRETTY_NAME=//; s/"//g'
    echo '=== Модель процессора ==='
    grep '^Model name:' "$tmpdir"/cpu.tmp | sed 's/^Model name:[[:space:]]*//'
    echo '=== Частота процессора ==='
    frequency=$(grep -m 1 '^cpu MHz' "$tmpdir"/cpuinfo.tmp | sed 's/^[^:]*:[[:space:]]*//')
    if [ -n "$frequency" ]; then
        echo "$frequency MHz (текущее значение, доступное гостевой ОС)"
    else
        echo 'Частота не предоставлена гостевой ОС'
    fi
    echo '=== Количество логических ядер ==='
    grep '^CPU(s):' "$tmpdir"/cpu.tmp | sed 's/^CPU(s):[[:space:]]*//'
    echo '=== Кэши всех доступных уровней ==='
    cat "$tmpdir"/cache.tmp
    echo '=== Объём физической памяти ==='
    grep '^MemTotal:' "$tmpdir"/memory.tmp
    echo '=== Материнская плата ==='
    grep -E 'Manufacturer:|Product Name:|Version:' "$tmpdir"/board.tmp | sed 's/^[[:space:]]*//'
    echo '=== Версия и дата BIOS ==='
    grep -E 'Vendor:|Version:|Release Date:' "$tmpdir"/bios.tmp | sed 's/^[[:space:]]*//'
    echo '=== Все устройства PCI ==='
    cat "$tmpdir"/pci.tmp
    echo '=== Сводка lshw ==='
    cat "$tmpdir"/hardware.tmp
} > "$tmpdir/report.tmp"

{
    echo 'Паспорт v5; сбор выполнен с правами root.'
    printf 'Инициатор: %s\n' "${SUDO_USER:-root}"
    cat "$tmpdir/report.tmp"
    write_section 'Пользователи' "$tmpdir/users.tmp"
    echo 'UID >= 1000 включает nobody (UID 65534), это служебная учётная запись.'
    echo; echo '=== Параметры sshd ==='
    for parameter in permitrootlogin port logingracetime maxauthtries passwordauthentication pubkeyauthentication; do
        grep -E "^$parameter " "$tmpdir/sshd.tmp"
        matches=$(grep -iE "setting $parameter " "$tmpdir/sshd-trace.tmp" || true)
        if [ -n "$matches" ]; then
            printf 'Явные директивы (источник:строка; первое применимое значение):\n%s\n' "$matches"
        else echo 'Источник: значение по умолчанию (явных директив не найдено).'; fi
    done
    echo 'Значения приведены для глобального контекста sshd -T; Match для отдельного подключения требует -C.'
    echo; echo '=== Топ-5 процессов по памяти ==='
    head -n 6 "$tmpdir/processes.tmp"
    echo; echo '=== Подозрительные учётные записи ==='
    if [ -s "$tmpdir/suspicious.tmp" ]; then cat "$tmpdir/suspicious.tmp"; else echo 'Не обнаружены.'; fi
    write_section 'Файлы с suid в /usr/bin и /usr/sbin' "$tmpdir/suid.tmp"
    write_section 'Диски' "$tmpdir/disks.tmp"
    write_section 'Разделы' "$tmpdir/parts.tmp"
    write_section 'Файловые системы' "$tmpdir/fs.tmp"
    write_section 'Занятое место (df)' "$tmpdir/df.tmp"
    write_section 'Точки монтирования' "$tmpdir/mounts.tmp"
    write_section 'Сверка с fstab' "$tmpdir/compare.tmp"
    write_section 'LVM' "$tmpdir/lvm.tmp"
    write_section 'Docker' "$tmpdir/docker.tmp"
} > "$tmpdir/final.tmp"
# Итог создаётся после успешного сбора всех данных.
mv -- "$tmpdir/final.tmp" "$report"
log_run
printf 'Отчёт: %s\n' "$report"

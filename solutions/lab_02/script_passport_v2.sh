#!/bin/bash
# Расширение приложенной базовой версии script_passport.sh.
set -e
export LC_ALL=C
for program in lscpu lspci dmidecode lshw; do
    if ! which "$program" >/dev/null 2>&1; then
        echo "Отсутствует $program. Установите: apt install pciutils dmidecode lshw util-linux" >&2
        exit 1
    fi
done
if [ "$EUID" -ne 0 ]; then
    echo 'Запустите скрипт под root или через sudo для чтения DMI' >&2
    exit 1
fi
mkdir -p PASSPORT/log PASSPORT/tmp
# 1. Сбор исходных данных: базовые и новые временные файлы.
date > PASSPORT/tmp/date.tmp
hostname > PASSPORT/tmp/host.tmp
whoami > PASSPORT/tmp/user.tmp
who > PASSPORT/tmp/sessions.tmp
pwd > PASSPORT/tmp/pwd.tmp
ls -la > PASSPORT/tmp/files.tmp
uname -srm > PASSPORT/tmp/kernel.tmp
getconf LONG_BIT > PASSPORT/tmp/bits.tmp
cat /etc/os-release > PASSPORT/tmp/os.tmp
lscpu > PASSPORT/tmp/cpu.tmp
lscpu --caches > PASSPORT/tmp/cache.tmp
cat /proc/cpuinfo > PASSPORT/tmp/cpuinfo.tmp
cat /proc/meminfo > PASSPORT/tmp/memory.tmp
dmidecode -t baseboard > PASSPORT/tmp/board.tmp
dmidecode -t bios > PASSPORT/tmp/bios.tmp
lspci > PASSPORT/tmp/pci.tmp
lshw -short > PASSPORT/tmp/hardware.tmp
# 2. Формирование отчёта только из сохранённых данных.
{
    echo '=== Дата ==='
    cat PASSPORT/tmp/date.tmp
    echo '=== Хост ==='
    cat PASSPORT/tmp/host.tmp
    echo '=== Пользователь ==='
    cat PASSPORT/tmp/user.tmp
    echo '=== Сеансы ==='
    cat PASSPORT/tmp/sessions.tmp
    echo '=== Текущий каталог ==='
    cat PASSPORT/tmp/pwd.tmp
    echo '=== Файлы ==='
    cat PASSPORT/tmp/files.tmp
    echo '=== Ядро и архитектура ==='
    cat PASSPORT/tmp/kernel.tmp
    printf 'Разрядность: '
    cat PASSPORT/tmp/bits.tmp
    echo '=== Операционная система ==='
    grep '^PRETTY_NAME=' PASSPORT/tmp/os.tmp | sed 's/^PRETTY_NAME=//; s/"//g'
    echo '=== Модель процессора ==='
    grep '^Model name:' PASSPORT/tmp/cpu.tmp | sed 's/^Model name:[[:space:]]*//'
    echo '=== Частота процессора ==='
    frequency=$(grep -m 1 '^cpu MHz' PASSPORT/tmp/cpuinfo.tmp | sed 's/^[^:]*:[[:space:]]*//')
    if [ -n "$frequency" ]; then
        echo "$frequency MHz (текущее значение, доступное гостевой ОС)"
    else
        echo 'Частота не предоставлена гостевой ОС'
    fi
    echo '=== Количество логических ядер ==='
    grep '^CPU(s):' PASSPORT/tmp/cpu.tmp | sed 's/^CPU(s):[[:space:]]*//'
    echo '=== Кэши всех доступных уровней ==='
    cat PASSPORT/tmp/cache.tmp
    echo '=== Объём физической памяти ==='
    grep '^MemTotal:' PASSPORT/tmp/memory.tmp
    echo '=== Материнская плата ==='
    grep -E 'Manufacturer:|Product Name:|Version:' PASSPORT/tmp/board.tmp | sed 's/^[[:space:]]*//'
    echo '=== Версия и дата BIOS ==='
    grep -E 'Vendor:|Version:|Release Date:' PASSPORT/tmp/bios.tmp | sed 's/^[[:space:]]*//'
    echo '=== Все устройства PCI ==='
    cat PASSPORT/tmp/pci.tmp
    echo '=== Сводка lshw ==='
    cat PASSPORT/tmp/hardware.tmp
} > PASSPORT/inventory.txt
# 3. Логирование и удаление временных файлов.
echo "Скрипт был запущен: $(date '+%F %T')" >> PASSPORT/log/report.log
find PASSPORT/tmp -type f -name '*.tmp' -delete
echo 'Отчёт: PASSPORT/inventory.txt'

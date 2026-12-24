#!/bin/bash
# Базовая версия восстановлена по заданию лабораторной № 1.
set -e
mkdir -p PASSPORT/log PASSPORT/tmp
# 1. Сбор исходных данных.
date > PASSPORT/tmp/date.tmp
hostname > PASSPORT/tmp/host.tmp
whoami > PASSPORT/tmp/user.tmp
who > PASSPORT/tmp/sessions.tmp
pwd > PASSPORT/tmp/pwd.tmp
ls -la > PASSPORT/tmp/files.tmp
# 2. Формирование отчёта из временных файлов.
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
} > PASSPORT/passport.txt
# 3. Логирование и удаление временных файлов.
echo "Скрипт был запущен: $(date '+%F %T')" >> PASSPORT/log/report.log
find PASSPORT/tmp -type f -name '*.tmp' -delete

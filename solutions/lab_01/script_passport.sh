#!/bin/bash
# script_passport.sh — диагностический отчёт о системе

# --- Подготовка: создание каталогов (повторный запуск безопасен) ---
mkdir -p PASSPORT/log PASSPORT/tmp

# --- Шаг 1. Сбор сырых данных во временные файлы ---
{ date; hostname; } > PASSPORT/tmp/host.tmp          # дата и имя хоста
{ whoami; who; } > PASSPORT/tmp/user.tmp             # пользователь и сессии
{ pwd; ls; } > PASSPORT/tmp/dir.tmp                  # текущий каталог и его файлы

# --- Шаг 2. Обработка данных, формирование отчёта ---
{
    echo "=== Информация о хосте ==="
    cat PASSPORT/tmp/host.tmp
    echo
    echo "=== Информация о пользователе ==="
    cat PASSPORT/tmp/user.tmp
    echo
    echo "=== Текущий каталог и список файлов ==="
    cat PASSPORT/tmp/dir.tmp
} > PASSPORT/passport.txt

# --- Шаг 3. Логирование работы скрипта ---
echo "Скрипт был запущен: $(date)" >> PASSPORT/log/report.log

# --- Очистка: удаление всех .tmp-файлов одной командой ---
find PASSPORT -type f -name "*.tmp" -delete

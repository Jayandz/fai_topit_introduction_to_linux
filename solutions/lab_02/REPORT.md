Министерство науки и высшего образования Российской Федерации

ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ

«НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО»

(Университет ИТМО)

Факультет прикладной информатики

Образовательная программа: Управление эксплуатацией систем ИИ

Направление подготовки: 09.03.03 Прикладная информатика

# ПРАКТИЧЕСКАЯ РАБОТА № 2

По дисциплине «Введение в ОС Linux»

Тема: Расширение скриптов на BASH. Работа с оборудованием и модулями ядра

Выполнил студент гр. К3141 Мерный Л. А.

Проверил: Береснев А. Д.

Дата: 03.11.2026

Санкт-Петербург 2026

---

## Цель работы

Закрепить работу с переменными, условиями, циклами и функциями Bash; доработать скрипт инвентаризации; освоить утилиты оборудования и управление модулями ядра Linux.

## Ход работы

### Подготовка стенда

Работа выполнена в виртуальной машине VirtualBox dsgfbv, имя хоста kill. ОС — Debian GNU/Linux 13 (trixie), ядро Linux 6.12.111+deb13-amd64, архитектура x86_64, разрядность 64 бита. Виртуальной машине доступны 1 логический процессор и 2 ГиБ оперативной памяти. Команды администрирования выполнялись под root.

Через apt установлены или проверены пакеты bc, pciutils (lspci), usbutils (lsusb), lshw, dmidecode, links, nano, vim-tiny (vi), lsof и psmisc (fuser). Модули обслуживают утилиты пакета kmod.

```bash
apt-get update
apt-get install bc pciutils usbutils lshw dmidecode links nano vim-tiny lsof psmisc
```

### Часть 1 Приглашение ввода и алиас

В конец /root/.bashrc добавлены следующие строки. Подстановка whoami выполняется при вызове алиаса, поэтому имя пользователя не задано статически.

```bash
PS1='\t \u \w $ '
alias hi='echo "Have a nice day, $(whoami)!"'
```

После source ~/.bashrc в реальной консоли приглашение отображает время → root → текущий каталог → $. Команда echo "$PS1" показывает строку \t \u \w $ . Алиас hi выводит Have a nice day, root!. Настройки проверены после запуска нового интерактивного сеанса Bash.

### Часть 2 Простые задачи на Bash

Созданы исполняемые файлы script221–script226. script221 сравнивает строки; script222 находит максимум трёх целых чисел; script223 соединяет строки до q; script224 считает введённые числа, включая завершающее чётное; script225 запускает nano, vi, links либо завершает меню; script226 читает начало или конец файла с подавлением ошибок доступа.

Во всех задачах, где нужны параметры, проверяется их количество. Для целых чисел проверяется формат. В задаче 3 строка q в результат не включается, а пустой ввод до q даёт пустую строку. В задаче 4 неверная строка не считается числом. Для задачи 6 нулевое число строк допустимо.

На стенде прошли проверки синтаксиса всех скриптов и 23 сценария, включая обычные, граничные и ошибочные. В автоматической проверке переходов меню редакторы заменялись короткими заглушками, чтобы проверить выбор каждого пункта. Дополнительно настоящее меню с установленными программами запущено и закрыто пунктом 4. Исходные тексты приведены в приложении А.

script221: «abc», «abc» → «Строки равны»; две пустые строки → «Строки равны»; «a b», «a» → «Строки не равны»; отсутствие параметров → ошибка использования.

script222: 1, 8, 3 → 8; −9, −1, −5 → −1; 7, 7, 7 → 7; 08, 009, 1 → 009; нечисловой аргумент отклоняется.

script223: hello, world, q → hello world; q первой строкой → пустая строка. Проверено сохранение пробелов и обратной косой черты.

script224: 1, −3, 0 → 3; 2 первым числом → 1; abc, 1, 4 → 2 и сообщение о неверном вводе.

script225: пункты 1–3 вызывают соответствующие программы; 4 завершает меню; отсутствие links определяется до показа меню с понятным сообщением.

script226: для файла one/two/three ключ h и число 2 → one, two; t и 1 → three; h и 0 → пустой вывод; отсутствующий файл → пустые stdout и stderr, код завершения 1; ключ x отклоняется.

### Часть 3 Оценка производительности

Скрипт script23 выполняет 10 000 умножений 1.2345678901 × 1.2345678901 в bc при scale=10. Вычисления оформлены функцией calculate, вывод bc перенаправлен в /dev/null. Время снимается командой date +%s%N до и после вызова функции. Итог вычисляется как N × 10⁹ / Δtнс через bc.

```text
Умножений: 10000
Время, с: .0388700190
FLOPS: 257267.69
```

Это результат отдельного запуска на виртуальном стенде, а не паспортная производительность CPU. В замер входят запуск bc, цикл интерпретатора и работа планировщика; десятичная арифметика bc не измеряет напрямую аппаратные инструкции с плавающей запятой. Результат меняется от запуска к запуску.

### Часть 4 Инвентаризация оборудования

Базовая версия script_passport.sh восстановлена по требованиям лабораторной № 1 и расширена до script_passport_v2.sh. Сохранены исходные разделы о дате, хосте, пользователе, сеансах, каталоге и файлах, а также порядок этапов: сбор → обработка → логирование.

Новые исходные данные сохраняются в отдельные .tmp-файлы. Итоговый PASSPORT/inventory.txt содержит ядро и разрядность, ОС, модель и частоту CPU, количество логических ядер, все доступные уровни кэша, объём памяти, плату, BIOS и полный перечень PCI. lshw добавляет общую сводку. Для разбора полей используются grep и sed; номера строк не фиксируются. Скрипт требует root и заранее проверяет наличие утилит.

После двух запусков расширенной версии PASSPORT/log/report.log содержит ровно две строки. Команда find PASSPORT/tmp -type f -name "*.tmp" -delete удаляет только временные файлы в выделенном каталоге; после запусков их не осталось.

```text
Скрипт был запущен: 2026-11-03 16:34:28
Скрипт был запущен: 2026-11-03 16:34:30
```

Стенд видит AMD Ryzen 5 7640HS, 1 логический CPU; кэш L1d 32 КиБ, L1i 32 КиБ, L2 1 МиБ, L3 16 МиБ. MemTotal составляет 2 021 292 КиБ; часть выделенных 2 ГиБ занята нуждами ядра. Плата — Oracle Corporation VirtualBox 1.2, BIOS — innotek GmbH VirtualBox от 01.12.2006. Эти значения описывают оборудование, представленное гостевой системе. Полный отчёт приведён в приложении Б.

### Часть 5 Модули драйверов

Команда lsmod показала snd и зависящие от него snd_seq, snd_seq_device, snd_intel8x0, snd_timer, snd_ac97_codec и snd_pcm. Прямая выгрузка snd завершилась ошибкой занятости. Сначала успешно выгружен неиспользуемый snd_seq_dummy. Следующая попытка выгрузить snd_seq также дала ошибку занятости.

```text
$ rmmod snd
rmmod: ERROR: Module snd is in use by: snd_seq snd_seq_device snd_intel8x0 snd_timer snd_ac97_codec snd_pcm
$ lsmod | grep snd
snd_seq_dummy          12288  0
snd_hrtimer            12288  1
snd_seq               110592  7 snd_seq_dummy
snd_seq_device         16384  1 snd_seq
snd_intel8x0           49152  0
snd_ac97_codec        196608  1 snd_intel8x0
ac97_bus               12288  1 snd_ac97_codec
snd_pcm               188416  2 snd_intel8x0,snd_ac97_codec
snd_timer              53248  3 snd_seq,snd_hrtimer,snd_pcm
snd                   151552  8 snd_seq,snd_seq_device,snd_intel8x0,snd_timer,snd_ac97_codec,snd_pcm
soundcore              16384  1 snd
$ fuser -v /dev/snd/*
                     USER        PID ACCESS COMMAND
/dev/snd/seq:        Debian-gdm    832 F.... pipewire
$ lsof /dev/snd/*
lsof: WARNING: can't stat() fuse.portal file system /run/user/110/doc
      Output information may be incomplete.
COMMAND  PID       USER FD   TYPE DEVICE SIZE/OFF NODE NAME
pipewire 832 Debian-gdm 57u   CHR  116,1      0t0  346 /dev/snd/seq
pipewire 832 Debian-gdm 58u   CHR  116,1      0t0  346 /dev/snd/seq
$ rmmod snd_seq_dummy
$ rmmod snd_seq
rmmod: ERROR: Module snd_seq is in use
```

Причина установлена: PipeWire пользователя Debian-gdm, PID 832, держит /dev/snd/seq. В соответствии с примечанием к заданию принудительная выгрузка не выполнялась; snd и занятые зависимости остаются загруженными. В столбце Used by перечисляются потребители модуля; поэтому сначала удаляют модули-потребители, а уже затем используемый ими модуль.

Создан отдельный /etc/modprobe.d/blacklist-lab2-sound.conf. Его директивы проверены через modprobe -c. blacklist подавляет автоматическую загрузку через внутренние псевдонимы устройств; он не выгружает работающие модули и не запрещает любую явную загрузку по имени. Каталог /etc/modules-load.d предназначен для списка загружаемых модулей, поэтому директивы blacklist помещены именно в /etc/modprobe.d. Проверка после перезагрузки не выполнялась.

```bash
# Лабораторная № 2: запрет автоматической загрузки звуковых модулей стенда.
blacklist snd
blacklist snd_seq_dummy
blacklist snd_hrtimer
blacklist snd_seq
blacklist snd_seq_device
blacklist snd_intel8x0
blacklist snd_ac97_codec
blacklist snd_pcm
blacklist snd_timer
```

Драйвер e100 загружен командой modprobe -v e100, после чего присутствует в lsmod. Вместе с ним автоматически загружена зависимость mii. Эмулируемая сетевая карта стенда — Intel 82540EM, поэтому наличие загруженного e100 не означает, что он обслуживает эту карту.

```text
insmod /lib/modules/6.12.111+deb13-amd64/kernel/drivers/net/mii.ko.xz 
insmod /lib/modules/6.12.111+deb13-amd64/kernel/drivers/net/ethernet/intel/e100.ko.xz 
e100                   49152  0
```

Примеры ключей: lsmod --help — справка (у lsmod нет ключей фильтрации); modprobe -v — подробный вывод, -r — выгрузка, -n — пробный запуск; rmmod -v — подробный вывод; modinfo -n — путь к файлу модуля, -F depends — зависимости.

### Ответы на вопросы

### 1 Как определить число параметров

Специальный параметр $# содержит количество позиционных аргументов. Например, if [ "$#" -ne 2 ]; then echo "Нужно два аргумента"; exit 1; fi. Кавычки при передаче строк сохраняют пустую строку и строку с пробелами как один аргумент.

### 2 Недостатки оценки FLOPS

Измеряется работа Bash и bc, включая запуск процесса, интерпретацию цикла и десятичную арифметику произвольной точности. Влияют точность таймера, нагрузка хоста, планирование VM, частота CPU и число повторений. Нет проверки параллельных вычислений и SIMD. Поэтому результат пригоден для учебного сравнения одинаковых запусков, но не является аппаратным пиком FLOPS.

### 3 Сбор CPU конвейером

Без временного файла: LC_ALL=C lscpu | grep -E "^(Model name|CPU\(s\)|CPU max MHz|CPU MHz|L[123].*cache):" | sed "s/^[[:space:]]*//". Доступность частоты зависит от системы; при её отсутствии можно взять cpu MHz из /proc/cpuinfo. Плюс конвейера — краткость и отсутствие дисковых промежуточных файлов; минус — сложнее отдельно просмотреть и повторно обработать исходные данные. Плюс временных файлов — сохранение результата этапа для отладки и повторного разбора; минус — дополнительные операции ввода-вывода и необходимость очистки.

### 4 Разница modprobe и insmod

insmod загружает указанный файл .ko по пути и не подбирает зависимости автоматически. modprobe обычно получает имя модуля, находит подходящий файл для текущего ядра, учитывает конфигурацию и загружает зависимости по базе depmod.

### 5 Поддержка аппаратного AES

На данном x86_64-стенде проверяется флаг aes: grep -m1 -w aes /proc/cpuinfo или lscpu | grep -w aes. Флаг aes обнаружен. Это подтверждает доступность процессорных инструкций AES для гостевой ОС, но само по себе не доказывает, что конкретная программа ими пользуется: программе нужна соответствующая реализация. В /proc/crypto можно изучить зарегистрированные криптографические реализации.

### 6 Откуда modprobe знает путь

Он использует дерево /lib/modules/$(uname -r) (на системах с объединённым /usr также /usr/lib/modules) и индексы, созданные depmod, в частности modules.dep.bin и данные псевдонимов. modinfo -n e100 на стенде возвращает /lib/modules/6.12.111+deb13-amd64/kernel/drivers/net/ethernet/intel/e100.ko.xz. Файл сжат, но kmod умеет его загружать.

### 7 Форматы отчётов lshw

По умолчанию — подробный текст для терминала; -short — краткая таблица аппаратных путей; -businfo — таблица адресов шин; -html — страница для просмотра браузером; -xml — дерево для обмена и обработки XML-инструментами; -json — структурированные данные для скриптов и систем инвентаризации; -dump файл — сохранение сведений в базу SQLite, если сборка поддерживает эту возможность.

### 8 Поля lsmod

Module — имя загруженного модуля; Size — размер модуля в памяти в байтах; Used by — счётчик использования и перечисленные модули-потребители. Счётчик может быть больше числа перечисленных модулей, в том числе из-за открытых устройств и других ссылок. lsmod форматирует сведения из /proc/modules; модулей, встроенных непосредственно в ядро, в этом списке нет.

## Артефакты проверки

![Проверка меню Bash в терминале Debian](evidence/bashrc-terminal.png)

[Проверка прав](evidence/permissions.txt) · [Пакеты](evidence/packages.txt) · [Модули до](evidence/lsmod-before.txt) · [Модули после](evidence/lsmod-after.txt) · [Проверка blacklist](evidence/blacklist-effective.txt)

## Вывод

Созданы и проверены скрипты Bash с параметрами, вводом, условиями, циклами и меню. Выполнен учебный замер 10 000 умножений через bc. Скрипт паспорта расширен с сохранением этапов сбора, обработки и логирования; сформирован отчёт об оборудовании. Изучены зависимости модулей, установлена причина занятости звукового модуля, создан blacklist и успешно загружен e100. Настройки приглашения и алиаса сохранены в .bashrc и проверены в новом Bash.

### Источники

1. Практическая работа № 2 «Расширение скриптов на BASH: работа с оборудованием и модулями ядра».

2. Конспекты лекции 2 «CLI и BASH», части 1 и 2.

3. modprobe(8): https://manpages.debian.org/trixie/kmod/modprobe.8.en.html

4. modprobe.d(5): https://manpages.debian.org/trixie/kmod/modprobe.d.5.en.html

5. lshw(1): https://manpages.debian.org/trixie/lshw/lshw.1.en.html

## Приложение А Исходные тексты

### script221

```bash
#!/bin/bash
# Сравнение двух строк, включая пустые.
if [ "$#" -ne 2 ]; then
    echo 'Использование: script221 строка1 строка2' >&2
    exit 1
fi
if [ "$1" = "$2" ]; then
    echo 'Строки равны'
else
    echo 'Строки не равны'
fi
```

### script222

```bash
#!/bin/bash
if [ "$#" -ne 3 ]; then
    echo 'Использование: script222 число1 число2 число3' >&2
    exit 1
fi
for number in "$@"; do
    if ! [[ "$number" =~ ^-?[0-9]+$ ]]; then
        echo 'Все три аргумента должны быть целыми числами' >&2
        exit 1
    fi
done
# sort -n сравнивает числа и не интерпретирует ведущий ноль как восьмеричный.
printf '%s\n' "$@" | sort -n | tail -n 1
```

### script223

```bash
#!/bin/bash
result=''
separator=''
while IFS= read -r line; do
    [ "$line" = 'q' ] && break
    result="${result}${separator}${line}"
    separator=' '
done
printf '%s\n' "$result"
```

### script224

```bash
#!/bin/bash
count=0
while IFS= read -r number; do
    if ! [[ "$number" =~ ^-?[0-9]+$ ]]; then
        echo 'Введите целое число' >&2
        continue
    fi
    count=$((count + 1))
    # Чётность определяется последней цифрой; размер числа не ограничен int64.
    case "$number" in
        *[02468]) break ;;
    esac
done
echo "$count"
```

### script225

```bash
#!/bin/bash
missing=0
for program in nano vi links; do
    if ! which "$program" >/dev/null 2>&1; then
        echo "Не установлена программа: $program" >&2
        missing=1
    fi
done
[ "$missing" -eq 1 ] && exit 1
while true; do
    printf '1. nano\n2. vi\n3. links\n4. Выход\n'
    IFS= read -r choice || break
    case "$choice" in
        1) nano ;;
        2) vi ;;
        3) links ;;
        4) break ;;
        *) echo 'Введите номер от 1 до 4' ;;
    esac
done
```

### script226

```bash
#!/bin/bash
if [ "$#" -ne 3 ]; then
    echo 'Использование: script226 файл h|t число_строк' >&2
    exit 1
fi
if ! [[ "$3" =~ ^[0-9]+$ ]]; then
    echo 'Число строк должно быть целым неотрицательным' >&2
    exit 1
fi
case "$2" in
    h) head -n "$3" -- "$1" 2>/dev/null ;;
    t) tail -n "$3" -- "$1" 2>/dev/null ;;
    *) echo 'Второй параметр должен быть h или t' >&2; exit 1 ;;
esac
```

### script23

```bash
#!/bin/bash
if ! which bc >/dev/null 2>&1; then
    echo 'Установите bc: sudo apt install bc' >&2
    exit 1
fi
operations=10000
calculate() {
    bc >/dev/null <<EOF
scale=10
for (i=0; i<$operations; i++) { 1.2345678901 * 1.2345678901; }
EOF
}
start=$(date +%s%N)
calculate || exit 1
finish=$(date +%s%N)
nanoseconds=$((finish - start))
if [ "$nanoseconds" -le 0 ]; then
    echo 'Недостаточная точность таймера' >&2
    exit 1
fi
seconds=$(echo "scale=10; $nanoseconds / 1000000000" | bc)
flops=$(echo "scale=2; $operations * 1000000000 / $nanoseconds" | bc)
printf 'Умножений: %s\nВремя, с: %s\nFLOPS: %s\n' "$operations" "$seconds" "$flops"
```

### script_passport.sh

```bash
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
```

### script_passport_v2.sh

```bash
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
```

## Приложение Б Паспорт оборудования

```text
=== Дата ===
Tue Nov  3 16:34:28 MSK 2026
=== Хост ===
kill
=== Пользователь ===
root
=== Сеансы ===
root     seat0        Nov  3 16:30
root     tty3         Nov  3 16:30
Debian-gdm seat0        Nov  3 16:29
Debian-gdm tty1         Nov  3 16:29
=== Текущий каталог ===
/root/lab_02
=== Файлы ===
total 56
drwx------ 4 root root 4096 Nov  3 16:34 .
drwx------ 6 root root 4096 Nov  3 16:34 ..
drwxr-xr-x 4 root root 4096 Nov  3 16:34 PASSPORT
drwxr-xr-x 2 root root 4096 Nov  3 16:34 baseline
-rw-r--r-- 1 root root  156 Nov  3 16:34 bashrc_lab2.txt
-rwxr-xr-x 1 root root  310 Nov  3 16:34 script221
-rwxr-xr-x 1 root root  513 Nov  3 16:34 script222
-rwxr-xr-x 1 root root  183 Nov  3 16:34 script223
-rwxr-xr-x 1 root root  413 Nov  3 16:34 script224
-rwxr-xr-x 1 root root  516 Nov  3 16:34 script225
-rwxr-xr-x 1 root root  483 Nov  3 16:34 script226
-rwxr-xr-x 1 root root  698 Nov  3 16:34 script23
-rwxr-xr-x 1 root root 1112 Nov  3 16:34 script_passport.sh
-rwxr-xr-x 1 root root 3677 Nov  3 16:34 script_passport_v2.sh
=== Ядро и архитектура ===
Linux 6.12.111+deb13-amd64 x86_64
Разрядность: 64
=== Операционная система ===
Debian GNU/Linux 13 (trixie)
=== Модель процессора ===
AMD Ryzen 5 7640HS w/ Radeon 760M Graphics
=== Частота процессора ===
4292.012 MHz (текущее значение, доступное гостевой ОС)
=== Количество логических ядер ===
1
=== Кэши всех доступных уровней ===
NAME ONE-SIZE ALL-SIZE WAYS TYPE        LEVEL SETS PHY-LINE COHERENCY-SIZE
L1d       32K      32K   16 Data            1   32        1             64
L1i       32K      32K   16 Instruction     1   32        1             64
L2         1M       1M    8 Unified         2 2048        1             64
L3        16M      16M 1024 Unified         3  256        1             64
=== Объём физической памяти ===
MemTotal:        2021292 kB
=== Материнская плата ===
Manufacturer: Oracle Corporation
Product Name: VirtualBox
Version: 1.2
=== Версия и дата BIOS ===
Vendor: innotek GmbH
Version: VirtualBox
Release Date: 12/01/2006
=== Все устройства PCI ===
00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
00:02.0 VGA compatible controller: VMware SVGA II Adapter
00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)
=== Сводка lshw ===
H/W path            Device      Class       Description
=======================================================
                                system      VirtualBox
/0                              bus         VirtualBox
/0/0                            memory      128KiB BIOS
/0/1                            memory      2GiB System memory
/0/2                            processor   AMD Ryzen 5 7640HS w/ Radeon 760M Graphics
/0/100                          bridge      440FX - 82441FX PMC [Natoma]
/0/100/1                        bridge      82371SB PIIX3 ISA [Natoma/Triton II]
/0/100/1/0                      input       PnP device PNP0303
/0/100/1/1                      input       PnP device PNP0f03
/0/100/1.1          scsi0       storage     82371AB/EB/MB PIIX4 IDE
/0/100/1.1/0.0.0    /dev/cdrom  disk        CD-ROM
/0/100/2            /dev/fb0    display     SVGA II Adapter
/0/100/3            enp0s3      network     82540EM Gigabit Ethernet Controller
/0/100/4            input8      input       VirtualBox mouse integration
/0/100/5            card0       multimedia  82801AA AC'97 Audio Controller
/0/100/6                        bus         KeyLargo/Intrepid USB
/0/100/6/1          usb2        bus         OHCI PCI host controller
/0/100/6/1/1        input6      input       VirtualBox USB Tablet
/0/100/7                        bridge      82371AB/EB/MB PIIX4 ACPI
/0/100/b                        bus         82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
/0/100/b/1          usb1        bus         EHCI Host Controller
/0/100/d            scsi2       storage     82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode]
/0/100/d/0.0.0      /dev/sda    disk        21GB VBOX HARDDISK
/0/100/d/0.0.0/1    /dev/sda1   volume      18GiB EXT4 volume
/0/100/d/0.0.0/2    /dev/sda2   volume      1101MiB Extended partition
/0/100/d/0.0.0/2/5  /dev/sda5   volume      1101MiB Linux swap volume
/1                  input0      input       AT Translated Set 2 keyboard
/2                  input2      input       Power Button
/3                  input3      input       Sleep Button
/4                  input4      input       Video Bus
/5                  input5      input       ImExPS/2 Generic Explorer Mouse
/6                  input7      input       PC Speaker
```

#! /bin/bash

PRGNAME="syshealth-utils"
VERSION="1.1.0"

#
# Version: 1.1.0 [30.12.2026]
# Author:  MyRequiem <mrvladislavovich@gmail.com>
#

### syshealth-utils (System Health and Audit Utilities)
# Комплексная проверка состояния LFS-системы.
#
# Состав пакета (Python и Bash скрипты):
#
# --------------------
# check-rc-duplicates
# --------------------
#    Выявляет дубликаты и «битые» ссылки в директориях инициализации системы
#    /etc/rc.d/rcX.d/, т.е. когда несколько разных ссылок в одной директории
#    ведут на один и тот же исполняемый скрипт (например, если вы случайно
#    создали лишнюю ссылку при настройке уровня загрузки), или ссылка ведет на
#    несуществующий скрипт в /etc/rc.d/init.d/
#
#    Результат выводит в "удобочитаемом" виде:
#       $ check-rc-duplicates
#
#       [ Directory: /etc/rc.d/rc4.d ]
#       Duplicate links for target: sshd
#         -> S30sshd      (Modified: 24-03-2026 05:58:46)
#         -> S32sshd      (Modified: 25-03-2026 01:48:10)
#       ------------------------------
#       Review the red entries and remove outdated links manually.
#       ------------------------------
#
#    Параметры:
#       -h, --help:    Выводит справку по использованию скрипта.
#       -v, --verbose: Расширенный режим. Помимо ошибок, выводит полный список
#                      всех найденных ссылок в каждой директории.
###
# --------------------
# check-system-deps
# --------------------
#    Проверяет целостность системных библиотек и исполняемых файлов (формата
#    ELF). Помогает убедиться, что все программы в LFS-системе имеют
#    необходимые зависимости и не выдают ошибок из-за отсутствующих файлов или
#    конфликтов версий через ldd.
#
#    Выводит статистику качества системы в виде:
#       $ check-system-deps
#       Starting dependency check...
#       opt/
#       /usr/bin/
#       /usr/lib/
#       /usr/libexec/
#       /usr/sbin/
#       ------------------------------
#       Total ELF files checked: 7971
#       Dependency integrity: 100.00%
#       ------------------------------
#       Congratulations! No dependency problems were found.
#
#       $ check-system-deps /usr/bin/python3
#       Starting dependency check...
#       ------------------------------
#       Total ELF files checked: 1
#       Dependency integrity: 100.00%
#       ------------------------------
#       Congratulations! No dependency problems were found.
#
#    Логирует ошибки: если найдены проблемы, отчет выводится в консоль во время
#                       работы скрипта и сохраняется в лог
#                       /tmp/check-system-deps.py.log
#
#    Параметры:
#       -h, --help: Выводит справку по использованию скрипта.
#       [target]:   Путь к конкретному файлу или директории, которые вы хотите
#                   проверить (опционально). Если не указан, скрипт проверит
#                   все стандартные системные пути.
#
###
# --------------------
# check-system-health
# --------------------
#    Проверяет целостность установленных в системе пакетов. Сверяет файлы,
#    фактически находящиеся на диске, со списками файлов, которые были
#    зафиксированы при установке каждого пакета в /var/log/packages/. Это
#    отличный способ найти случайно удаленные библиотеки или бинарные файлы.
#
#    Вывод в виде:
#       $ ./check-system-health
#       ------------------------------
#       Total packages: 746
#       Total files checked: 341025
#       System integrity: 100.00%
#       ------------------------------
#       Congratulations! All package files are in place.
#       ------------------------------
#
#       $ ./check-system-health /var/log/packages/mirage-0.11.2
#       ------------------------------
#       Total packages: 1
#       Total files checked: 77
#       System integrity: 100.00%
#       ------------------------------
#       Congratulations! All package files are in place.
#       ------------------------------
#
#    Если файл отсутствует, скрипт выводит название «пострадавшего» пакета и
#    путь к потерянному файлу. Записывает все найденные несоответствия в лог
#    /tmp/check-system-health-log.txt
#
#    Параметры:
#       -h, --help:     Выводит справку по использованию скрипта.
#       [package_path]: Путь к конкретному пакету (опционально). Например,
#                       /var/log/packages/bash-5.2 Если параметр не указан,
#                       скрипт проверит все пакеты в системе.
###
# --------------------
# find-new-config
# --------------------
#    Сканирует директорию /etc на наличие конфигурационных файлов с
#    расширениями .new и .old. Такие файлы обычно создаются при обновлении
#    пакетов, чтобы избежать автоматической перезаписи существующих
#    пользовательских настроек.
#
#    Помогает администратору решить, следует ли сохранить, объединить
#    или удалить избыточные файлы конфигурации.
#
#    Вывод в виде:
#       $ find-new-config
#       /etc/ssh/sshd_config.new
#       /etc/ssh/ssh_config.new
###
# --------------------
# find-orphans
# --------------------
#    Инструмент для очистки системы от «мусора». Находит файлы и папки, которые
#    не принадлежат ни одному установленному пакету.
#
#    Вывод в виде:
#       $ ./find-orphans
#       Comparing system objects (files + dirs) with logs...
#       /usr/bin/000_asdf.sh
###
# --------------------
# lddd
# --------------------
#    Интерактивная обертка над ldd для быстрого просмотра прямых зависимостей
#    ELF-бинарников и разделяемых библиотек (.so). Отфильтровывает адреса
#    памяти, виртуальные объекты (linux-vdso) и лишнее форматирование, выводя
#    только отсортированный список уникальных абсолютных путей к необходимым
#    библиотекам.
#
#    Поведение:
#       Запуск утилиты:
#       $ lddd
#       Target binary path: /usr/bin/git
#       /usr/lib/libc.so.6
#       /usr/lib/libpcre2-8.so.0
#       /usr/lib/libz.so.1
#
#    Утилита интерактивно запрашивает путь к целевому файлу (с поддержкой
#    автодополнения по Tab). Если указанный файл не найден, выводится сообщение
#    об ошибке и скрипт завершается с кодом 1.
###
# --------------------
# lddh
# --------------------
#    Интерактивная утилита для поиска обратных зависимостей пакетов (аналог
#    sbbdep --whoneeds для LFS). Определяет все разделяемые библиотеки (.so),
#    входящие в состав указанного пакета, сканирует исполняемые ELF-файлы и
#    библиотеки в системе с помощью readelf -d (учитывая только прямые
#    NEEDED-связи) и выводит отсортированный список пакетов, которым требуются
#    эти библиотеки.
#
#    Поведение:
#       Запуск утилиты:
#       $ lddh
#       /var/log/packages$ Package: mesa-26.2.3
#       brave-origin-1.101.63
#       coreutils-9.11
#       fltk-1.3.11
#       ...
#       xorg-server-21.1.25
#
#    Утилита переходит в каталог /var/log/packages и интерактивно запрашивает
#    имя пакета (с поддержкой автодополнения по Tab). Если пакет не найден,
#    выводится сообщение об ошибке и скрипт завершается с кодом 1. Если пакет
#    не содержит .so-библиотек, скрипт завершается без вывода.
###
# --------------------
# remove-la-files.sh
# --------------------
#    Находит и перемещает файлы архивов libtool (.la) в директорию
#    /var/log/removed_la_files/. В современных дистрибутивах Linux эти файлы
#    зачастую являются избыточными и могут вызывать проблемы при линковке или
#    обновлении системы.
####
# --------------------
# removepkg
# --------------------
#    Корректно удаляет установленный пакет из системы. Утилита анализирует лог
#    установки пакета в /var/log/packages/, удаляет все связанные с ним файлы
#    и пустые директории, а также обновляет системную базу данных
#    установленного ПО.
#
#    Предотвращает появление «осиротевших» файлов и нарушение целостности
#    файловой системы после удаления программ.
#
#    Параметры:
#       -h, --help: Выводит справку по использованию скрипта.
#       --fake:     Режим тестирования (Dry run): выводит в стандартный поток
#                   список файлов и директорий, которые были бы удалены, но
#                   фактически не удаляет пакет из системы.
#       --backup:   Полная копия структуры пакета воссоздается в директории
#                   /var/log/setup/tmp/preserved/pkgname-version_date_time,
#                   после чего пакет удаляется из системы.
#       --copy:     Полная копия структуры пакета воссоздается в директории
#                   /var/log/setup/tmp/preserved/pkgname-version_date_time, но
#                   сам пакет при этом не удаляется из системы.
#       --no-color: Отключает цветной вывод в консоль.
###
# --------------------
# syshealth-utils-menu
# --------------------
#    Интерактивное текстовое меню для удобного запуска всех утилит пакета.
#    Позволяет выполнять системные проверки и аудит без необходимости вводить
#    команды вручную.
#
#    Поведение:
#       Запуск меню:
#       $ syshealth-utils-menu
#
#       Утилита открывает curses-интерфейс в терминале. Выбранная пользователем
#       команда выполняется в чистом системном окруженииk
#
#    === LFS System Health Utils ===
#
#      > 1) Edit ~/.syshealth-utils-rc
#        2) Check System Dependencies (check-system-deps)
#        3) Check System Health (check-system-health)
#        4) Find Orphans (find-orphans)
#        5) List Binary Dependencies (lddd)
#        6) Find Reverse Package Dependencies (lddh)
#        7) Find New/Old Configs (find-new-config)
#        8) Check RC Duplicates (check-rc-duplicates)
#        9) Remove .la Files (remove-la-files.sh)
#        10) Exit
###

source "/check_environment.sh" || exit 1

SCRIPTS="
check-rc-duplicates \
check-system-deps \
check-system-health \
find-new-config \
find-orphans \
lddd \
lddh \
remove-la-files.sh \
removepkg \
syshealth-utils-menu \
"

for SCRIPT in ${SCRIPTS} ; do
    ! [ -r "/${SCRIPT}" ] && {
        echo "Error: /${SCRIPT} not found."
        exit 1
    }
done

for SCRIPT in ${SCRIPTS} ; do
    install -v -m 754 -o root -g root "/${SCRIPT}" /usr/sbin/
done

cat << EOF > "/var/log/packages/${PRGNAME}-${VERSION}"
# Package: ${PRGNAME} (System Health and Audit Utilities)
#
# A collection of Python and Bash scripts designed to audit and maintain the
# integrity of a Linux system. It includes tools to check for duplicate or
# broken RC links, verify ELF binary dependencies using ldd, and
# cross-reference installed package logs with actual files on the disk.
#
# These utilities help ensure system consistency by identifying missing
# libraries or broken package installations.
#
# Included tools:
#    * check-rc-duplicates  - Finds duplicate or broken runlevel links in the
#                             /etc/rc.d/rcX.d/
#    * check-system-deps    - Verifies ELF binary dependencies via ldd.
#    * check-system-health  - Validates files against package logs.
#    * find-new-config      - Searches for .new and .old configuration files in
#                             the /etc directory.
#    * find-orphans         - Scans for files and directories not tracked by
#                             the package manager. Cross-references the live
#                             filesystem against installed package logs in
#                             /var/log/packages.
#    * lddd                 - Lists unique, resolved shared library paths for a
#                             given ELF binary.
#    * lddh                 - Lists installed packages that directly depend on
#                             shared libraries provided by a given package.
#    * remove-la-files.sh   - Strips libtool archives (.la) from the system.
#    * removepkg            - Properly uninstalls packages from the system.
#    * syshealth-utils-menu - Provides a simple text menu to easily launch any
#                             of the utilities listed above.
#
/usr/sbin/check-rc-duplicates
/usr/sbin/check-system-deps
/usr/sbin/check-system-health
/usr/sbin/find-new-config
/usr/sbin/find-orphans
/usr/sbin/lddd
/usr/sbin/lddh
/usr/sbin/remove-la-files.sh
/usr/sbin/removepkg
/usr/sbin/syshealth-utils-menu
EOF

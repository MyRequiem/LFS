#! /bin/bash

PRGNAME="make"

### Make (GNU make utility to maintain groups of programs)
# Программа, которая управляет процессом сборки программ из исходного кода,
# следя за тем, чтобы пересобирались только изменившиеся части.

ROOT="/"
source "${ROOT}check_environment.sh"                  || exit 1
source "${ROOT}unpack_source_archive.sh" "${PRGNAME}" || exit 1

TMP_DIR="/tmp/pkg-${PRGNAME}-${VERSION}"
rm -rf "${TMP_DIR}"
mkdir -pv "${TMP_DIR}"

# Отключаем поддержку Guile, чтобы при пересборке на живой системе configure не
# цеплял опциональные зависимости из BLFS: guile, gc и libunistring.
#    --without-guile
./configure       \
    --prefix=/usr \
    --without-guile || exit 1

make || make -j1 || exit 1

# chown -R tester .
# su tester -c "PATH=${PATH} make check"
# chown -R root:root

make install DESTDIR="${TMP_DIR}"

rm -rf "${TMP_DIR}/usr/share"/{doc,gtk-doc,help,licenses}

source "${ROOT}stripping.sh"      || exit 1
source "${ROOT}update-info-db.sh" || exit 1
source "${ROOT}clean-locales.sh"  || exit 1
/bin/cp -vR "${TMP_DIR}"/* /

cat << EOF > "/var/log/packages/${PRGNAME}-${VERSION}"
# Package: ${PRGNAME} (GNU make utility to maintain groups of programs)
#
# This is the GNU implementation of make. The purpose of the make utility is to
# determine automatically which pieces of a large program need to be
# recompiled, and issue the commands to recompile them. This is needed to
# compile just about any major C program, including the Linux kernel.
#
# Home page: https://www.gnu.org/software/${PRGNAME}/
# Download:  https://mirror.yandex.ru/mirrors/gnu/${PRGNAME}/${PRGNAME}-${VERSION}.tar.gz
#
EOF

source "${ROOT}write_to_var_log_packages.sh" \
    "${TMP_DIR}" "${PRGNAME}-${VERSION}"

#! /bin/bash

PRGNAME="nodejs"
ARCH_NAME="node"

### Node.js (JavaScript runtime)
# Популярная программная платформа, построенная на движке Chrome V8 JavaScript,
# которая позволяет запускать код на языке JavaScript прямо на сервере или в
# системе. Она необходима для работы множества современных веб-инструментов.
# Пакетная система npm (Node Package Manager), является крупнейшей системой
# библиотек с открытым исходным кодом.

# Required:    which
# Recommended: brotli
#              c-ares
#              icu
#              libuv
#              nghttp2
#              simdutf
# Optional:    no

ROOT="/root/src/lfs"
source "${ROOT}/check_environment.sh"                    || exit 1
source "${ROOT}/unpack_source_archive.sh" "${ARCH_NAME}" || exit 1

VERSION="$(echo "${VERSION}" | cut -d v -f 2)"
TMP_DIR="${BUILD_DIR}/package-${PRGNAME}-${VERSION}"
mkdir -pv "${TMP_DIR}/etc/profile.d"

# ============= Обход проблемы TLS-рукопожатия (read ETIMEDOUT) ================
# В связке Node.js + OpenSSL-4.x при работе с Cloudflare (в т.ч.
# registry.npmjs.org) OpenSSL по умолчанию шлёт в ClientHello постквантовый
# обмен ключами X25519MLKEM768, из-за чего пакет раздувается и обрывается DPI
# на маршруте. Настройки Groups из /etc/ssl/openssl.cnf Node.js перетирает
# своей константой tls.DEFAULT_ECDH_CURVE = "auto", поэтому принудительно
# задаём классические кривые.

# /etc/profile.d/node-tls-fix.js
cat << EOF > "${TMP_DIR}/etc/profile.d/node-tls-fix.js"
// Workaround for TLS handshake timeouts (read ETIMEDOUT) with OpenSSL 4.x and
// Cloudflare: OpenSSL 4.x defaults to post-quantum hybrid key exchange
// (X25519MLKEM768), bloating the TLS ClientHello packet so it gets dropped by
// DPI/middleboxes on the route. Node.js overrides /etc/ssl/openssl.cnf Groups
// with tls.DEFAULT_ECDH_CURVE = "auto", so force classic elliptic curves
// explicitly.

require("tls").DEFAULT_ECDH_CURVE = "X25519:P-256:P-384";
EOF
chmod 644 "${TMP_DIR}/etc/profile.d/node-tls-fix.js"

# Подключаем preload-скрипт /etc/profile.d/node-tls-fix.sh глобально для всех
# процессов node/npm через NODE_OPTIONS.
cat << EOF > "${TMP_DIR}/etc/profile.d/node-tls-fix.sh"
#! /bin/bash

export NODE_OPTIONS="--require /etc/profile.d/node-tls-fix.js"
EOF
chmod 755 "${TMP_DIR}/etc/profile.d/node-tls-fix.sh"
# ==============================================================================

PATCH="${SOURCES}/${ARCH_NAME}-v${VERSION}-icu4c-79_fix-1.patch"
patch --verbose -Np1 -d deps/v8 < "${PATCH}" || exit 1

./configure          \
    --prefix=/usr    \
    --shared-brotli  \
    --shared-cares   \
    --shared-libuv   \
    --shared-nghttp2 \
    --shared-openssl \
    --shared-simdutf \
    --shared-zlib    \
    --with-intl=system-icu || exit 1

make || exit 1
# make test-only
make install DESTDIR="${TMP_DIR}"

rm -rf "${TMP_DIR}/usr/share"/{doc,gtk-doc,help,licenses}

source "${ROOT}/stripping.sh"      || exit 1
source "${ROOT}/update-info-db.sh" || exit 1
source "${ROOT}/clean-locales.sh"  || exit 1
/bin/cp -vpR "${TMP_DIR}"/* /

cat << EOF > "/var/log/packages/${PRGNAME}-${VERSION}"
# Package: ${PRGNAME} (JavaScript runtime)
#
# Node.js is a JavaScript runtime built on Chrome's V8 JavaScript engine.
# Node.js uses an event-driven, non-blocking I/O model that makes it
# lightweight and efficient. Node.js' package ecosystem, npm, is the largest
# ecosystem of open source libraries in the world.
#
# Home page: https://${PRGNAME}.org/
# Download:  https://mirror.yandex.ru/mirrors/${PRGNAME}.org/dist/v${VERSION}/${ARCH_NAME}-v${VERSION}.tar.xz
#
EOF

source "${ROOT}/write_to_var_log_packages.sh" \
    "${TMP_DIR}" "${PRGNAME}-${VERSION}"

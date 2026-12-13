#!/usr/bin/env bash
# 2-package (arm64 / arm32) EasyTier KoolCenter package builder.
# Written to be compatible with both bash and POSIX sh -n syntax checks.

set -e

CURR_PATH="$(cd "$(dirname "$0")" && pwd)"
VERSION_FILE="${CURR_PATH}/VERSION"

_ENV_EASYTIER_VERSION="${EASYTIER_VERSION:-}"
_ENV_PLUGIN_PATCH="${PLUGIN_PATCH:-}"
_ENV_PLUGIN_VERSION="${PLUGIN_VERSION:-}"

if [ -f "${VERSION_FILE}" ]; then
    # shellcheck disable=SC1090
    . "${VERSION_FILE}"
fi

[ -n "${_ENV_EASYTIER_VERSION}" ] && EASYTIER_VERSION="${_ENV_EASYTIER_VERSION}"
[ -n "${_ENV_PLUGIN_PATCH}" ] && PLUGIN_PATCH="${_ENV_PLUGIN_PATCH}"

EASYTIER_VERSION="${EASYTIER_VERSION:-2.6.4}"
PLUGIN_PATCH="${PLUGIN_PATCH:-1}"

if [ -n "${_ENV_PLUGIN_VERSION}" ]; then
    PLUGIN_VERSION="${_ENV_PLUGIN_VERSION}"
else
    PLUGIN_VERSION="${EASYTIER_VERSION}-${PLUGIN_PATCH}"
fi
USE_UPX="${USE_UPX:-1}"
INCLUDE_CLI="${INCLUDE_CLI:-1}"
SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-0}"

CACHE_DIR="${CURR_PATH}/.cache/easytier/v${EASYTIER_VERSION}"
BUILD_DIR="${CURR_PATH}/build_tmp"
PKG_DIR="${CURR_PATH}/packages"

ALL_ARCHES="arm64 arm32"

DOWNLOAD_ONLY=0
NO_DOWNLOAD=0
TARGET_ARCHES=""

usage() {
    cat <<EOF
Usage: $0 [--download-only | --no-download] [all | arm64 | arm32]

Packages (zero duplicate binaries):
  arm64    64-bit ARMv8 (RT-AX86U, RT-AX86U-PRO, RT-AX88U, GT-AX11000, GT-AX11000-PRO, RT-BE86U, RT-BE88U, MT798x, IPQ53xx-64)
  arm32    32-bit ARMv7 (RT-AX89X, 32-bit Broadcom HND, IPQ53xx-32)
  all      Both arm64 and arm32 (default)
EOF
}

for arg in "$@"; do
    case "${arg}" in
        --download-only)
            DOWNLOAD_ONLY=1
            ;;
        --no-download)
            NO_DOWNLOAD=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        all)
            TARGET_ARCHES="${TARGET_ARCHES} ${ALL_ARCHES}"
            ;;
        arm64|arm32)
            TARGET_ARCHES="${TARGET_ARCHES} ${arg}"
            ;;
        *)
            echo "Unknown argument or target arch: ${arg}" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [ -z "${TARGET_ARCHES}" ]; then
    TARGET_ARCHES="${ALL_ARCHES}"
fi

DEDUP_ARCHES=""
for p in ${TARGET_ARCHES}; do
    case " ${DEDUP_ARCHES} " in
        *" ${p} "*) ;;
        *) DEDUP_ARCHES="${DEDUP_ARCHES} ${p}" ;;
    esac
done
TARGET_ARCHES="${DEDUP_ARCHES# }"

pkg_to_upstream_arch() {
    case "$1" in
        arm64) echo "aarch64" ;;
        arm32) echo "armv7" ;;
        *) return 1 ;;
    esac
}

pkg_to_desc() {
    case "$1" in
        arm64) echo "RT-AX86U / RT-AX86U-PRO / RT-AX88U / GT-AX11000 / GT-AX11000-PRO / RT-BE86U / RT-BE88U / MTK / IPQ64" ;;
        arm32) echo "RT-AX89X / 32-bit HND / IPQ32" ;;
    esac
}

write_valid_file() {
    local pkg_arch="$1"
    local valid_path="$2"
    case "${pkg_arch}" in
        arm64)
            printf 'hnd\nmtk\nipq64\n' > "${valid_path}"
            ;;
        arm32)
            printf 'qca\nhnd\nipq32\n' > "${valid_path}"
            ;;
    esac
}

extract_zip() {
    local zip_file="$1"
    local dest_dir="$2"
    mkdir -p "${dest_dir}"
    if command -v unzip >/dev/null 2>&1; then
        unzip -oq "${zip_file}" -d "${dest_dir}"
    elif command -v python3 >/dev/null 2>&1; then
        python3 -m zipfile -e "${zip_file}" "${dest_dir}"
    else
        echo "Error: neither unzip nor python3 is installed to extract ${zip_file}" >&2
        exit 1
    fi
}

fetch_arch() {
    local arch="$1"
    local zip_name="easytier-linux-${arch}-v${EASYTIER_VERSION}.zip"
    local zip_path="${CACHE_DIR}/${zip_name}"
    local extract_dir="${CACHE_DIR}/raw/${arch}"
    local url="https://github.com/EasyTier/EasyTier/releases/download/v${EASYTIER_VERSION}/${zip_name}"

    mkdir -p "${CACHE_DIR}"

    if [ ! -s "${zip_path}" ]; then
        if [ "${NO_DOWNLOAD}" -eq 1 ]; then
            echo "Error: --no-download specified, but missing cached archive ${zip_path}" >&2
            exit 1
        fi
        echo ">>> Downloading ${zip_name} ..."
        if command -v curl >/dev/null 2>&1; then
            curl -fL --retry 3 --connect-timeout 15 -o "${zip_path}.tmp" "${url}"
            mv -f "${zip_path}.tmp" "${zip_path}"
        elif command -v wget >/dev/null 2>&1; then
            wget -q -O "${zip_path}.tmp" "${url}"
            mv -f "${zip_path}.tmp" "${zip_path}"
        else
            echo "Error: neither curl nor wget is available" >&2
            exit 1
        fi
    fi

    if [ ! -f "${extract_dir}/.extracted_ok" ]; then
        rm -rf "${extract_dir}"
        extract_zip "${zip_path}" "${extract_dir}"
        if [ -z "$(find "${extract_dir}" -type f -name "easytier-core" | head -n 1)" ]; then
            echo "Error: easytier-core not found inside ${zip_name}" >&2
            exit 1
        fi
        touch "${extract_dir}/.extracted_ok"
    fi
}

prepare_arch_bins() {
    local arch="$1"
    local raw_dir="${CACHE_DIR}/raw/${arch}"
    local bin_cache="${CACHE_DIR}/bins/${arch}"
    local core_src cli_src bin

    if [ -f "${bin_cache}/.ready_${USE_UPX}" ] && [ -x "${bin_cache}/easytier-core" ]; then
        return 0
    fi

    rm -rf "${bin_cache}"
    mkdir -p "${bin_cache}"

    core_src=$(find "${raw_dir}" -type f -name "easytier-core" | head -n 1)
    cli_src=$(find "${raw_dir}" -type f -name "easytier-cli" | head -n 1)

    if [ -z "${core_src}" ]; then
        echo "Error: missing easytier-core for ${arch}" >&2
        exit 1
    fi

    cp -f "${core_src}" "${bin_cache}/easytier-core"
    chmod 755 "${bin_cache}/easytier-core"

    if [ -n "${cli_src}" ]; then
        cp -f "${cli_src}" "${bin_cache}/easytier-cli"
        chmod 755 "${bin_cache}/easytier-cli"
    fi

    if [ "${USE_UPX}" = "1" ] && command -v upx >/dev/null 2>&1; then
        echo ">>> Checking/compressing ${arch} binaries with UPX..."
        for bin in "${bin_cache}/easytier-core" "${bin_cache}/easytier-cli"; do
            [ -f "${bin}" ] || continue
            if upx -t "${bin}" >/dev/null 2>&1; then
                echo "    $(basename "${bin}") (${arch}): already UPX-compressed"
            else
                upx --best -q "${bin}" >/dev/null 2>&1 || echo "⚠️ Warning: UPX failed on ${arch}/$(basename "${bin}"), keeping uncompressed binary"
            fi
        done
    fi

    touch "${bin_cache}/.ready_${USE_UPX}"
}

write_archive() {
    local stage_parent="$1"
    local archive="$2"
    export LC_ALL=C TZ=UTC
    unset TAR_OPTIONS GZIP POSIXLY_CORRECT
    (
        cd "${stage_parent}"
        tar --format=gnu --sort=name --mtime="@${SOURCE_DATE_EPOCH}" \
            --owner=0 --group=0 --numeric-owner \
            -cf - easytier | gzip -n -6 > "${archive}.tmp"
    )
    mv -f "${archive}.tmp" "${archive}"
}

pack_arch() {
    local pkg_arch="$1"
    local upstream_arch bin_cache stage_parent stage_dir archive md5val sha256val

    upstream_arch=$(pkg_to_upstream_arch "${pkg_arch}")
    bin_cache="${CACHE_DIR}/bins/${upstream_arch}"
    stage_parent="${BUILD_DIR}/${pkg_arch}"
    stage_dir="${stage_parent}/easytier"
    archive="${PKG_DIR}/easytier_${pkg_arch}.tar.gz"

    prepare_arch_bins "${upstream_arch}"

    rm -rf "${stage_parent}"
    mkdir -p "${stage_dir}/bin"
    cp -rf "${CURR_PATH}/easytier/"* "${stage_dir}/"

    cp -f "${bin_cache}/easytier-core" "${stage_dir}/bin/easytier-core"
    chmod 755 "${stage_dir}/bin/easytier-core"
    if [ "${INCLUDE_CLI}" = "1" ] && [ -f "${bin_cache}/easytier-cli" ]; then
        cp -f "${bin_cache}/easytier-cli" "${stage_dir}/bin/easytier-cli"
        chmod 755 "${stage_dir}/bin/easytier-cli"
    else
        rm -f "${stage_dir}/bin/easytier-cli"
    fi

    write_valid_file "${pkg_arch}" "${stage_dir}/.valid"

    sed -i "s/^PKG_VERSION=.*/PKG_VERSION=\"${PLUGIN_VERSION}\"/" "${stage_dir}/install.sh"
    sed -i "s/^PKG_ARCH=.*/PKG_ARCH=\"${pkg_arch}\"/" "${stage_dir}/install.sh"
    sed -i "s/^var PKG_ARCH=.*/var PKG_ARCH=\"${pkg_arch}\";/" "${stage_dir}/webs/Module_easytier.asp"
    sed -i "s/^var PKG_VERSION=.*/var PKG_VERSION=\"${PLUGIN_VERSION}\";/" "${stage_dir}/webs/Module_easytier.asp"
    sed -i "s/\"version\": \"[^\"]*\"/\"version\": \"${PLUGIN_VERSION}\"/" "${stage_dir}/config.json.js"
    sed -i "s/\"arch\": \"[^\"]*\"/\"arch\": \"${pkg_arch}\"/" "${stage_dir}/config.json.js"

    chmod 755 "${stage_dir}/install.sh" "${stage_dir}/uninstall.sh" "${stage_dir}/scripts/"*.sh "${stage_dir}/bin/"*

    write_archive "${stage_parent}" "${archive}"

    md5val=$(md5sum "${archive}" | awk '{print $1}')
    sha256val=$(sha256sum "${archive}" | awk '{print $1}')

    printf '  ,"md5_%s": "%s"\n' "${pkg_arch}" "${md5val}" >> "${PKG_DIR}/version_tmp.json.js"
    printf '  ,"sha256_%s": "%s"\n' "${pkg_arch}" "${sha256val}" >> "${PKG_DIR}/version_tmp.json.js"
    printf '%s  easytier_%s.tar.gz\n' "${md5val}" "${pkg_arch}" >> "${PKG_DIR}/MD5SUMS"
    printf '%s  easytier_%s.tar.gz\n' "${sha256val}" "${pkg_arch}" >> "${PKG_DIR}/SHA256SUMS"
}

main() {
    local p arch size_str desc

    echo "============================================================"
    echo "  EasyTier KoolCenter Builder"
    echo "  Plugin v${PLUGIN_VERSION} | EasyTier Core v${EASYTIER_VERSION} | UPX=${USE_UPX}"
    echo "  Packages: ${TARGET_ARCHES}"
    echo "============================================================"

    for p in ${TARGET_ARCHES}; do
        arch=$(pkg_to_upstream_arch "${p}")
        fetch_arch "${arch}"
    done

    if [ "${DOWNLOAD_ONLY}" -eq 1 ]; then
        echo "✅ Download complete. Cached under ${CACHE_DIR}"
        exit 0
    fi

    rm -rf "${BUILD_DIR}" "${PKG_DIR}"
    mkdir -p "${BUILD_DIR}" "${PKG_DIR}"

    cat > "${PKG_DIR}/version_tmp.json.js" <<EOF
{
  "name": "easytier"
  ,"version": "${PLUGIN_VERSION}"
  ,"easytier_version": "${EASYTIER_VERSION}"
EOF
    : > "${PKG_DIR}/MD5SUMS"
    : > "${PKG_DIR}/SHA256SUMS"

    for p in ${TARGET_ARCHES}; do
        pack_arch "${p}"
    done

    echo "}" >> "${PKG_DIR}/version_tmp.json.js"
    if command -v jq >/dev/null 2>&1; then
        jq '.' "${PKG_DIR}/version_tmp.json.js" > "${PKG_DIR}/version.json.js"
    elif command -v python3 >/dev/null 2>&1; then
        python3 -m json.tool "${PKG_DIR}/version_tmp.json.js" > "${PKG_DIR}/version.json.js"
    else
        mv -f "${PKG_DIR}/version_tmp.json.js" "${PKG_DIR}/version.json.js"
    fi
    rm -f "${PKG_DIR}/version_tmp.json.js"

    echo ""
    echo "Build Summary:"
    printf '%-8s %-8s %-26s %s\n' "Arch" "Size" "Archive" "Target Routers"
    printf '%-8s %-8s %-26s %s\n' "----" "----" "-------" "--------------"
    for p in ${TARGET_ARCHES}; do
        size_str=$(ls -lh "${PKG_DIR}/easytier_${p}.tar.gz" | awk '{print $5}')
        desc=$(pkg_to_desc "${p}")
        printf '%-8s %-8s %-26s %s\n' "${p}" "${size_str}" "easytier_${p}.tar.gz" "${desc}"
    done
    echo ""
    echo "✅ Packages ready in ${PKG_DIR}"
}

main

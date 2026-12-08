PKG_CODE="SSTgrep"
VERSION="3.12"
URL="https://ftpmirror.gnu.org/gnu/grep/grep-${VERSION}.tar.xz"
SHA256="2649b27c0e90e632eadcd757be06c6e9a4f48d941de51e7c0f83ff76408a07b9"

build_grep() {
    banner "Building: grep ${VERSION}"
    local dest="${STAGING}/grep"
    rm -rf "$dest" "${WORK}/grep-${VERSION}"

    download "${URL}" "${SOURCES}/grep-${VERSION}.tar.xz"
    cd "$WORK" && tar xf "${SOURCES}/grep-${VERSION}.tar.xz"

    std_cross_build grep "${WORK}/grep-${VERSION}" "$dest" \
        --disable-nls \
        --enable-perl-regexp \
        CPPFLAGS="${COMMON_CPPFLAGS}" \
        LDFLAGS="${COMMON_LDFLAGS}" \
        LIBS="${COMMON_LIBS} -lpcre2-8"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/grep"
}

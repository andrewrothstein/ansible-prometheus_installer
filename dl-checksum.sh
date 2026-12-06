#!/usr/bin/env sh
# Emits the prometheus_installer_checksums YAML for one app at one or more versions.
#
#   ./dl-checksum.sh                    # every app at its default (latest) version
#   ./dl-checksum.sh <app>              # one app at its default version
#   ./dl-checksum.sh <app> <ver>...     # one app at the given versions
#
# Hashes come from the release's upstream sha256sums.txt; when a release has no
# such file the tarballs are downloaded fresh and hashed instead.
# linux-amd64 and linux-arm64 are required; other platforms missing upstream are
# skipped with a note on stderr.
set -eu

MIRROR=https://github.com
APPS='prometheus alertmanager blackbox_exporter consul_exporter graphite_exporter haproxy_exporter memcached_exporter mysqld_exporter node_exporter promlens pushgateway statsd_exporter bind_exporter'
PLATFORMS='darwin-amd64 darwin-arm64 linux-amd64 linux-arm64 windows-amd64'

# https://prometheus.io/download/
# https://github.com/prometheus-community/bind_exporter/releases
default_ver() {
    case "$1" in
        prometheus) echo 3.16.0 ;;
        alertmanager) echo 0.35.1 ;;
        blackbox_exporter) echo 0.30.0 ;;
        consul_exporter) echo 0.13.0 ;;
        graphite_exporter) echo 0.17.0 ;;
        haproxy_exporter) echo 0.15.0 ;;
        memcached_exporter) echo 0.18.0 ;;
        mysqld_exporter) echo 0.21.0 ;;
        node_exporter) echo 1.13.1 ;;
        promlens) echo 0.4.0 ;;
        pushgateway) echo 1.11.4 ;;
        statsd_exporter) echo 0.31.0 ;;
        bind_exporter) echo 0.8.0 ;;
        *) die "unknown app: $1 (known: $APPS)" ;;
    esac
}

ghuser_of() {
    case "$1" in
        bind_exporter) echo prometheus-community ;;
        *) echo prometheus ;;
    esac
}

die() {
    echo "dl-checksum.sh: $*" >&2
    exit 1
}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
trap 'exit 1' HUP INT TERM

# fetch <url> <dest>: 0 = ok, 1 = not published upstream (HTTP error); anything else aborts
fetch() {
    rc=0
    curl -fsSL --proto '=https' --tlsv1.2 -o "$2" "$1" 2>"$TMP/curl.err" || rc=$?
    case "$rc" in
        0) return 0 ;;
        22) rm -f "$2"; return 1 ;;
        *) cat "$TMP/curl.err" >&2; die "download failed (curl exit $rc): $1" ;;
    esac
}

is_sha256() {
    printf '%s\n' "$1" | grep -Eq '^[0-9a-f]{64}$'
}

dl_ver() {
    app=$1
    ver=$2
    printf '%s\n' "$ver" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || die "not a stable x.y.z version: $ver"
    ghuser=$(ghuser_of "$app")
    base="$MIRROR/$ghuser/$app/releases/download/v${ver}"
    sums_url="$base/sha256sums.txt"
    sums="$TMP/$app-$ver.sha256sums.txt"

    have_sums=1
    fetch "$sums_url" "$sums" || have_sums=0

    out="$TMP/$app-$ver.yml"
    if [ "$have_sums" = 1 ]; then
        printf '    # %s\n' "$sums_url" > "$out"
    else
        echo "note: $app $ver: no sha256sums.txt upstream, hashing downloaded tarballs" >&2
        : > "$out"
    fi
    printf "    '%s':\n" "$ver" >> "$out"

    for platform in $PLATFORMS; do
        file="${app}-${ver}.${platform}.tar.gz"
        url="$base/$file"
        hash=
        if [ "$have_sums" = 1 ]; then
            # exact filename match on the second field
            hash=$(awk -v f="$file" '{ n = $2; sub(/^\*/, "", n) } n == f { print $1 }' "$sums")
            if [ "$(printf '%s\n' "$hash" | grep -c .)" -gt 1 ]; then
                die "$app $ver: $file listed more than once in $sums_url"
            fi
        else
            lfile="$TMP/$file"
            if fetch "$url" "$lfile"; then
                hash=$(sha256sum "$lfile" | awk '{print $1}')
                rm -f "$lfile"
            fi
        fi
        if [ -z "$hash" ]; then
            case "$platform" in
                linux-*) die "$app $ver: required asset $file is missing upstream" ;;
                *) echo "note: $app $ver: no $file upstream, skipping $platform" >&2; continue ;;
            esac
        fi
        is_sha256 "$hash" || die "$app $ver: bad sha256 for $file: '$hash'"
        printf '      # %s\n' "$url" >> "$out"
        printf '      %s: sha256:%s\n' "$platform" "$hash" >> "$out"
    done
    # only print a version once it is complete
    cat "$out"
}

dl_app() {
    app=$1
    shift
    default=$(default_ver "$app")
    printf '  %s:\n' "$app"
    for v in "${@:-$default}"; do
        dl_ver "$app" "$v"
    done
}

if [ "$#" -eq 0 ]; then
    for a in $APPS; do
        dl_app "$a"
    done
else
    dl_app "$@"
fi

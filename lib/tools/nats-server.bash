#!/usr/bin/env bash
# nats-server - https://github.com/nats-io/nats-server
# Release tags are formatted "v<version>" (pre-releases add "-RC.<n>"); assets
# are "nats-server-v<version>-<os>-<arch>.tar.gz" containing
# "nats-server-v<version>-<os>-<arch>/nats-server" alongside docs.

readonly NATS_SERVER_REPO="nats-io/nats-server"

list_all_versions() {
  # Tags look like "v2.15.3" -> strip leading "v", keep x.y.z (drops RCs), sort.
  list_github_versions "$NATS_SERVER_REPO" |
    sed -n 's#^v##p' |
    grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' |
    sort_versions |
    tr '\n' ' '
}

# Map the current platform to nats-server's <os>-<arch> naming, which matches
# get_os/get_arch.
get_nats_server_platform() {
  local os arch
  os="$(get_os)"
  arch="$(get_arch)"
  case "${os}_${arch}" in
    linux_amd64 | linux_arm64 | darwin_amd64 | darwin_arm64) echo "${os}-${arch}" ;;
    *) error_exit "nats-server does not support platform: ${os}_${arch}" ;;
  esac
}

get_download_url() {
  local version="$1" platform
  platform="$(get_nats_server_platform)"
  echo "https://github.com/${NATS_SERVER_REPO}/releases/download/v${version}/nats-server-v${version}-${platform}.tar.gz"
}

download_tool() {
  local install_type="$1" version="$2" download_path="$3"
  [ "$install_type" = "version" ] ||
    error_exit "nats-server only supports version installs, not ref installs"

  local url archive
  url="$(get_download_url "$version")"
  archive="${download_path}/nats-server.tar.gz"

  mkdir -p "$download_path"
  download_file "$url" "$archive"
  extract_tar_gz "$archive" "$download_path"
  rm -f "$archive"
}

# shellcheck disable=SC2034
install_tool() {
  local install_type="$1" version="$2" download_path="$3" install_path="$4"
  # The tarball extracts to nats-server-v<version>-<os>-<arch>/nats-server.
  local platform
  platform="$(get_nats_server_platform)"
  install_binary \
    "${download_path}/nats-server-v${version}-${platform}/nats-server" \
    "${install_path}/bin/nats-server" "nats-server"
}

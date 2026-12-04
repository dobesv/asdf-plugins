#!/usr/bin/env bash
# nats - the NATS CLI, https://github.com/nats-io/natscli
# Release tags are formatted "v<version>"; assets drop the "v":
# "nats-<version>-<os>-<arch>.zip" containing
# "nats-<version>-<os>-<arch>/nats" alongside docs.

readonly NATS_REPO="nats-io/natscli"

list_all_versions() {
  # Tags look like "v0.5.2" -> strip leading "v", keep x.y.z, sort.
  list_github_versions "$NATS_REPO" |
    sed -n 's#^v##p' |
    grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' |
    sort_versions |
    tr '\n' ' '
}

# Map the current platform to natscli's <os>-<arch> naming, which matches
# get_os/get_arch.
get_nats_platform() {
  local os arch
  os="$(get_os)"
  arch="$(get_arch)"
  case "${os}_${arch}" in
    linux_amd64 | linux_arm64 | darwin_amd64 | darwin_arm64) echo "${os}-${arch}" ;;
    *) error_exit "nats does not support platform: ${os}_${arch}" ;;
  esac
}

get_download_url() {
  local version="$1" platform
  platform="$(get_nats_platform)"
  echo "https://github.com/${NATS_REPO}/releases/download/v${version}/nats-${version}-${platform}.zip"
}

download_tool() {
  local install_type="$1" version="$2" download_path="$3"
  [ "$install_type" = "version" ] ||
    error_exit "nats only supports version installs, not ref installs"

  local url archive
  url="$(get_download_url "$version")"
  archive="${download_path}/nats.zip"

  mkdir -p "$download_path"
  download_file "$url" "$archive"
  extract_zip "$archive" "$download_path"
  rm -f "$archive"
}

# shellcheck disable=SC2034
install_tool() {
  local install_type="$1" version="$2" download_path="$3" install_path="$4"
  # The zip extracts to nats-<version>-<os>-<arch>/nats.
  local platform
  platform="$(get_nats_platform)"
  install_binary \
    "${download_path}/nats-${version}-${platform}/nats" \
    "${install_path}/bin/nats" "nats"
}

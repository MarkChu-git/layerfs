#!/bin/sh
# Installs or updates a prebuilt LayerFS (docs/install/prebuilt.md):
#
#   curl -fsSL https://raw.githubusercontent.com/MarkChu-git/layerfs/main/install.sh | sh
#
# The build goes to ~/.local/opt/layerfs, a link to its command to ~/.local/bin,
# and PATH and LAYERFS_CALLER to the shell's startup file. It asks for no root.
# LAYERFS_VERSION names another release than `nightly`; LAYERFS_INSTALL_URL
# another place to download from.
set -eu

fail() {
  echo "layerfs install: $*" >&2
  exit 1
}

# All in a function called on the last line: a download cut short runs nothing.
main() {
  case "$(uname -s)" in
    Darwin) os=macos ;;
    Linux) os=linux ;;
    *) fail "no build for $(uname -s); on Windows, run this inside WSL2" ;;
  esac
  case "$(uname -m)" in
    arm64 | aarch64) arch=aarch64 ;;
    x86_64 | amd64) arch=x86_64 ;;
    *) fail "no build for $(uname -m)" ;;
  esac
  name="layerfs-$os-$arch"
  url="${LAYERFS_INSTALL_URL:-https://github.com/MarkChu-git/layerfs/releases/download/${LAYERFS_VERSION:-nightly}}"
  opt="$HOME/.local/opt"
  bin="$HOME/.local/bin"
  if [ -e "$opt/layerfs" ] && [ ! -x "$opt/layerfs/bin/layerfs" ]; then
    fail "$opt/layerfs is there and is no LayerFS install; move it away first"
  fi

  mkdir -p "$opt" "$bin"
  # beside its final place, so the swap below is a rename
  tmp="$(mktemp -d "$opt/.layerfs-install.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM

  echo "Downloading $name (about 450 MB)"
  curl -fL --progress-bar -o "$tmp/$name.tar.gz" "$url/$name.tar.gz"
  curl -fsSL -o "$tmp/SHA256SUMS" "$url/SHA256SUMS"
  want="$(awk -v file="$name.tar.gz" '$2 == file { print $1 }' "$tmp/SHA256SUMS")"
  if command -v sha256sum > /dev/null; then
    got="$(sha256sum "$tmp/$name.tar.gz")"
  else
    got="$(shasum -a 256 "$tmp/$name.tar.gz")"
  fi
  if [ -z "$want" ] || [ "${got%% *}" != "$want" ]; then
    fail "the download does not match its checksum; nothing was changed. Run this again"
  fi

  tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
  "$tmp/$name/bin/layerfs" --version > /dev/null || fail "this build does not run here; nothing was changed"
  if [ -e "$opt/layerfs" ]; then mv "$opt/layerfs" "$tmp/old"; fi
  mv "$tmp/$name" "$opt/layerfs"
  ln -sf "$opt/layerfs/bin/layerfs" "$bin/layerfs"

  # shellcheck disable=SC2016 # the startup file expands them, not this script
  lines='export PATH="$HOME/.local/bin:$PATH"
export LAYERFS_CALLER="${LAYERFS_CALLER:-user_$(id -un)}"'
  case "${SHELL:-}" in
    */zsh) rc="${ZDOTDIR:-$HOME}/.zshrc" ;;
    */bash) if [ "$os" = macos ]; then rc="$HOME/.bash_profile"; else rc="$HOME/.bashrc"; fi ;;
    *) rc="" ;;
  esac
  echo "Installed $("$bin/layerfs" --version) in $opt/layerfs"
  if [ -z "$rc" ]; then
    printf 'Add these to your shell startup file:\n%s\n' "$lines"
  elif ! grep -qs '^# layerfs$' "$rc"; then
    printf '\n# layerfs\n%s\n' "$lines" >> "$rc"
    echo "Added PATH and LAYERFS_CALLER to $rc: open a new terminal to use layerfs"
  fi
  if [ "$os" = linux ] && ! command -v fusermount3 > /dev/null; then
    echo "For host mode, also install fuse3: sudo apt-get install -y fuse3"
  fi
}

main

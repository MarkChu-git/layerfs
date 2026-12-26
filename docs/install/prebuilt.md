# Install a prebuilt LayerFS

> **Status:** Current general guide.

Each release of this fork holds a ready build for four platforms, so nothing is
compiled: no Rust, no Docker build and no clone. The
[`release` workflow](../../.github/workflows/release.yml) makes them; to build
LayerFS yourself, follow [the install guide](README.md).

| Your computer | File |
| --- | --- |
| Linux or Windows (WSL2), Intel or AMD | `layerfs-linux-x86_64.tar.gz` |
| Linux, ARM64 | `layerfs-linux-aarch64.tar.gz` |
| macOS, Apple silicon | `layerfs-macos-aarch64.tar.gz` |
| macOS, Intel | `layerfs-macos-x86_64.tar.gz` |

Each holds the `layerfs` command (`bin/`), on macOS the daemon beside it, the
sealed Linux bundle (`bundle/`) and the agent skills (`skills/`): steps 2 and 3
of the install guide, already done, as optimized (`--release`) builds. The Linux
programs need glibc 2.34 or newer (Ubuntu 22.04, Debian 12).

## Install or update

The same commands install and update. Unmount your Workspaces and stop your
machines before an update.

```bash
case "$(uname -s)" in Darwin) os=macos ;; *) os=linux ;; esac
case "$(uname -m)" in arm64|aarch64) arch=aarch64 ;; *) arch=x86_64 ;; esac
name="layerfs-$os-$arch"
url=https://github.com/MarkChu-git/layerfs/releases/download/nightly

cd "$(mktemp -d)"
curl -fLO "$url/$name.tar.gz"
curl -fLO "$url/SHA256SUMS"
grep " $name.tar.gz\$" SHA256SUMS > sum
{ sha256sum -c sum 2>/dev/null || shasum -a 256 -c sum; } && tar -xzf "$name.tar.gz" &&
  mkdir -p ~/.local/opt ~/.local/bin &&
  rm -rf ~/.local/opt/layerfs &&
  mv "$name" ~/.local/opt/layerfs &&
  ln -sf ~/.local/opt/layerfs/bin/layerfs ~/.local/bin/layerfs
```

Keep the folder whole: `layerfs` finds its daemon and its bundle beside itself. A
link to it, as above, works; a copy of the program alone does not.

Then add these to `~/.zshrc` or `~/.bashrc`, and go on with
[step 5 of the install guide](README.md#5-check-the-install):

```bash
export PATH="$HOME/.local/bin:$PATH"
export LAYERFS_CALLER="user_$USER"
```

What is still yours to install: `fuse3` on Linux and WSL2, for host mode
(`sudo apt-get install -y fuse3`), and Docker for `docker` Sandboxes.

## Which release

| Release | Made from |
| --- | --- |
| `nightly` | the last push to `main`, syncing the fork included; each one replaces it |
| `v<version>` | a tag of that name: `git tag v2.0.0-mc.1 && git push origin v2.0.0-mc.1`; it stays |

For a tagged release, put its name in place of `nightly` in `url`.
`layerfs --version --json` names the commit a build was made from. A release is
tried before it is published (a Store, a project, a host-mode mount and a Commit
on each platform); the test suites are not run.

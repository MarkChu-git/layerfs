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

```bash
curl -fsSL https://raw.githubusercontent.com/MarkChu-git/layerfs/main/install.sh | sh
```

Then open a new terminal and go on with
[step 5 of the install guide](README.md#5-check-the-install). The same command
updates; unmount your Workspaces and stop your machines before it.

[`install.sh`](../../install.sh) picks the file for your computer, checks it
against the release's `SHA256SUMS`, puts it in `~/.local/opt/layerfs` with a link
in `~/.local/bin`, and once adds `PATH` and `LAYERFS_CALLER` to your shell's
startup file. It uses no `sudo`. Keep the folder whole: `layerfs` finds its daemon
and its bundle beside itself.

What is still yours to install: `fuse3` on Linux and WSL2, for host mode
(`sudo apt-get install -y fuse3`), and Docker for `docker` Sandboxes.

## Which release

| Release | Made from |
| --- | --- |
| `nightly` | the last push to `main`, syncing the fork included; each one replaces it |
| `v<version>` | a tag of that name: `git tag v2.0.0-mc.1 && git push origin v2.0.0-mc.1`; it stays |

For a tagged release, name it: `curl … | LAYERFS_VERSION=v2.0.0-mc.1 sh`.
`layerfs --version --json` names the commit a build was made from. A release is
tried before it is published (a Store, a project, a host-mode mount and a Commit
on each platform); the test suites are not run.

To remove it: `~/.local/opt/layerfs`, `~/.local/bin/layerfs` and the `# layerfs`
lines of your startup file. Your data is apart, in `~/.layerfs`.

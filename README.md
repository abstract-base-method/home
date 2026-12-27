<div align="center">
  <i>
    <strong>
      <h1>🏠 Home</h1>
    </strong>
    <h6>My personal <a href="https://github.com/nix-community/home-manager">Home Manager</a> setup</h6>
  </i>
</div>

## What you get

- Nix flakes and nightly garbage collection at 11 PM local time
- direnv with nix-direnv for cached development shells in Zsh
- Zsh with a Starship prompt, the Eldritch theme, and Paper Mono
- Neovim with LazyVim in a separate `nvim-home` profile
- OpenAI Codex CLI (`codex`) and OpenCode (`opencode`)
- Podman for running containers
- Git with Delta, Lazygit, and interactive Git helpers, plus Jujutsu
- GitHub CLI (`gh`) with Zsh completions
- SSH key loading and automatic Git signing with GnuPG
- Terminal tools including fzf, ripgrep, jq, and btop
- AeroSpace window tiling on macOS

## How to get it

On Apple silicon Macs or x86-64 and ARM64 Linux (including NixOS), run
these commands as your regular user with Git and GNU Make installed.
Setup uses curl to install Nix if needed.

On macOS, `make install` builds your Home Manager configuration first. If
the build succeeds, it uses sudo to switch to this repo's nix-darwin
configuration, then activates Home Manager as your regular user. If you
already use nix-darwin, merge your existing system settings into
`darwinConfigurations.default` in `flake.nix` before switching.

```sh
git clone https://github.com/abstract-base-method/home.git
cd home
make setup
make install
```

Restart your terminal after installation. Run `gh auth login` to connect a
GitHub account. Home Manager leaves your GitHub accounts and Git credential
helpers under your control.

On macOS, launchd runs garbage collection system-wide. On Linux, Home Manager
installs a persistent systemd user timer. Both keep old profile generations.

## Package updates

`flake.lock` pins the rolling `nixpkgs-unstable` channel so macOS and Linux
can use current stable tool releases. `releases.nix` pins upstream releases
when the channel lags or ships a development snapshot. Each override yields
to Nixpkgs once it packages the same or a newer release. AeroSpace is still
in public beta, so macOS uses its latest published beta.

To refresh the pins, run `nix flake update`, review the versions and hashes
in `releases.nix`, then run `make check`. Commit the updated lockfile with
any changes to the overrides. `make update` installs the pins from this repo.

## Podman on macOS

Podman uses Apple's virtualization framework through `vfkit` (`applehv`).
Run `podman machine list` to see existing machines. On a fresh setup, run
`podman machine init` once. Use `podman machine start` to start a stopped
machine and `podman info` to check the connection.

## SSH keys

Run `load-keys` to add OpenSSH and PEM private keys under `~/.ssh` to the
current SSH agent. It scans subdirectories and skips public keys and config
files. On macOS, Apple's `ssh-add` also saves passphrases in Keychain.
On Linux, Home Manager provides an SSH agent for your login session.

## Git signing

Home Manager installs GnuPG and checks your keyring on activation. With one
usable signing key, Git signs commits, tags, and pushes to remotes that
support signed pushes. An existing `user.signingKey` takes precedence.
Without a matching key, Home Manager leaves signing to your own Git settings.

On a fresh machine, import your existing secret key with `gpg --import`
or create one with `gpg --full-generate-key`. Run `refresh-git-signing` after
adding or removing keys. Private keys stay out of the Nix store.

If you have several signing keys, choose one by fingerprint in `~/.gitconfig`.

```sh
gpg --list-secret-keys --fingerprint
git config --file ~/.gitconfig user.signingKey YOUR_FINGERPRINT
refresh-git-signing
```

## Pure evaluation

Checks, installs, and uninstalls use pure flake evaluation. No command needs
`--impure`. The checked-in `host.json` gives direct Home Manager flake builds
an example macOS account. Use `make install` to switch your own account.
To build for your account without activating anything, run

```sh
sh scripts/with-host.sh home-manager build --flake .#default --no-out-link
```

Home Manager needs the username and absolute home directory to manage the
right files. The Nix system selects packages, and Linux hosts need different
shell settings on NixOS and other distributions. For install and uninstall,
`scripts/with-host.sh` reads these values once and passes a temporary JSON
file as the `host` flake input. Nix may warn that it is skipping a lock file
update. This is expected. The override only applies to that command.

`make check` builds with a fixed example account. To evaluate macOS, Linux,
and NixOS checks on all supported architectures without building them, run
`nix flake check --all-systems --no-build`.

## Development shells

In a project with a flake that provides a default development shell, put
`use flake` in `.envrc`. Review the file and run `direnv allow` once, then
again whenever it changes. Zsh loads the environment when you enter the
directory and restores the previous one when you leave.

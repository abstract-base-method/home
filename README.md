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
- Git with Delta, Lazygit, and interactive Git helpers, plus Jujutsu
- Terminal tools including fzf, ripgrep, jq, and btop
- AeroSpace window tiling on macOS

## How to get it

On Apple silicon Macs or x86-64 and ARM64 Linux (including NixOS), run
these commands as your regular user with Git and GNU Make installed.
Setup uses curl to install Nix if needed.

On macOS, `make install` uses sudo to switch to this repo's nix-darwin
configuration before running Home Manager as your regular user. If you
already use nix-darwin, merge your existing system settings into
`darwinConfigurations.default` in `flake.nix` before switching.

```sh
git clone https://github.com/abstract-base-method/home.git
cd home
make setup
make install
```

Restart your terminal after installation.

On macOS, launchd runs garbage collection system-wide. On Linux, Home Manager
installs a persistent systemd user timer. Both keep old profile generations.

## Development shells

In a project with a flake that provides a default development shell, put
`use flake` in `.envrc`. Review the file and run `direnv allow` once, then
again whenever it changes. Zsh loads the environment when you enter the
directory and restores the previous one when you leave.

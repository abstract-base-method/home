<div align="center">
  <i>
    <strong>
      <h1>🏠 Home</h1>
    </strong>
    <h6>My personal <a href="https://github.com/nix-community/home-manager">Home Manager</a> setup</h6>
  </i>
</div>

## What you get

- Zsh with a Starship prompt, the Eldritch theme, and Paper Mono
- Neovim with LazyVim in a separate `nvim-home` profile
- Git with Delta, Lazygit, and interactive Git helpers, plus Jujutsu
- Terminal tools including fzf, ripgrep, jq, and btop
- AeroSpace window tiling on macOS

## How to get it

On Apple silicon Macs or x86-64 and ARM64 Linux (including NixOS), run
these commands as your regular user with Git and GNU Make installed.
Setup uses curl to install Nix if needed.

```sh
git clone https://github.com/abstract-base-method/home.git
cd home
make setup
make install
```

Restart your terminal to pick up the changes.

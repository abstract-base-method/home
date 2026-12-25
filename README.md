<div align="center">
  <i>
    <strong>
      <h1>🏠 Home</h1>
    </strong>
    <h6>My personal <a href="https://github.com/nix-community/home-manager">Home Manager</a> setup</h6>
  </i>
</div>

This standalone Home Manager flake supports Apple silicon macOS and both
x86-64 and ARM64 Linux, including NixOS. Make gets the username from `id -un`
and uses `$HOME` for the home directory. Checks and activation use `--impure`
so Nix can read those values and select the local platform.

Edit [home.nix](home.nix) to add packages and dotfiles. Keep `home.stateVersion`
at its initial value unless you've reviewed the migration notes.

## Getting started

Run these commands as your regular user with Git and GNU Make available.
Setup reuses Nix when available. A fresh Nix installation requires curl and
may prompt for administrator access.

```sh
make setup
make
make install
```

On a **managed machine**, use `make setup NIX_INSTALL=never` in place of
`make setup`. This installs the tools into your user profile using an existing
Nix installation. If Nix is missing, setup stops so you can request it from IT.

| Host | Setup behavior |
| --- | --- |
| Apple silicon Mac | Uses the [official multi-user installer](https://nixos.org/download/) if Nix is missing. |
| Linux | Installs the daemon on systemd hosts without SELinux. Otherwise it uses the single-user installer. Home Manager enables its generic Linux settings. |
| NixOS | Uses system Nix and leaves the OS configuration alone. Use this standalone setup only if the NixOS Home Manager module does not already manage the same user. |

## Commands

| Command | Action |
| --- | --- |
| `make` | Format Nix files in place, lint with Statix, and build the Home Manager generation without activating it. |
| `make setup` | Install Nix if needed, then add Home Manager, nixfmt-tree, and Statix to your Nix profile. |
| `make install` | Build and activate the local configuration. |
| `make nvim-lock` | Import the active Lazy plugin versions and LazyVim settings into this checkout and show the diff. |
| `make update` | Fast-forward a clean `main` from `origin/main` and run `make install` using the updated Makefile. |
| `make uninstall` | Remove the active standalone Home Manager configuration, all its generations, and Nix. |

Git must track new Nix files for the flake to see them. Use `git add` before
testing new modules. Updates require a remote named `origin` and use the
dependency versions recorded in [flake.lock](flake.lock).

## Neovim

The Nix-wrapped `nvim` defaults to the `nvim-home` profile. It uses the
[neovim-btw configuration at 1dec921](https://github.com/abstract-base-method/neovim-btw/tree/1dec921d36ea25d73561ae5fe9515bea2b3b860e)
in [nvim/](nvim/), including the Eldritch theme, dashboard, language extras,
SourceKit, OpenCode mappings and floating terminal. Your existing
`~/.config/nvim` and its plugins stay separate. Use `NVIM_APPNAME=nvim nvim`
to open that profile.

Home Manager links the Lua files and keeps a read-only snapshot of the two
JSON files under `~/.config/nvim-home/pins/`. Lazy and LazyVim write to regular
copies one directory up. Activation advances those copies when they still
match the previous generation and preserves local edits otherwise. The first
launch needs network access to install lazy.nvim and the plugins at the
revisions in [lazy-lock.json](nvim/lazy-lock.json).

After `:Lazy update` or `:LazyExtras` finishes, quit Neovim and run the
following from this repository.

```sh
make nvim-lock
# Review the diff, then record the changes you want to keep.
git add nvim/lazy-lock.json nvim/lazyvim.json
git commit -m "chore(neovim): update Lazy plugins"
make install
```

Lazy records the versions of all installed plugins. The import checks both
JSON files and stops if it would overwrite newer checkout changes. If the
versions diverge, compare the writable files with the ones in `nvim/` before
choosing which to keep. Plugin updates do not require a `flake.lock` change.

On another machine, run `make install` after pulling the changes, then
`:Lazy restore` and restart Neovim to move existing plugin checkouts to the
recorded commits. If activation reported local changes, reconcile them first.

## Git commands

Home Manager installs four shell commands with [Gum](gum.nix) prompts and
the shared Eldritch palette.

| Command | Action |
| --- | --- |
| `prep-ship` | Review hunks under the current directory, including new files. Choose `feat`, `fix`, `chore`, `vibe`, or `doc`, enter a scope and summary, then confirm a commit such as `feat(shell): add Git helpers`. |
| `ship-it` | Run `prep-ship`, then confirm a push to the same branch name on the displayed remote. The first push sets an upstream. |
| `update-it` | Fast-forward the primary branch, switch back and rebase the starting branch onto it. On the primary branch, only pull. |
| `diff-it` | Show per-file additions and deletions across the repository, grouped by staged, unstaged and new files. Binary files are labeled separately. |

Git's built-in `git add -p` handles hunk selection. [Delta](delta.nix) is
Git's pager and colors interactive patches. Git skips binary files in patch
mode, so stage those with `git add` first. The commit includes everything
already staged. Canceling leaves selected hunks staged. Declining the push
keeps the commit local.

`update-it` uses the default branch of `origin` (or the only remote), falling
back to `main` or `master`. Commit or stash tracked changes before running it.

## Fonts

`make install` installs [Paper Mono](https://github.com/paper-design/paper-mono)
and sets it as the Fontconfig monospace default, the Neovim GUI font, and
the terminal font for Ghostty and Rex (macOS). The shell, prompt, and other
terminal tools inherit their font from the terminal. Restart open terminals
after activation. For other terminals, select **Paper Mono** in their settings.

[fonts.nix](fonts.nix) manages Ghostty's `~/.config/ghostty/config.ghostty`
and leaves the legacy `config` file and Neovim's `init.lua` in place.

## Shell prompt

[Starship](starship.nix) uses the shared Eldritch palette in Zsh. Home Manager
sets `STARSHIP_CONFIG` to `~/.config/starship/home-manager.toml` and leaves
any existing `~/.config/starship.toml` untouched. Git
directories show the branch or detached commit and working tree status.
Jujutsu directories show the bookmark when available, change ID, and status.
In colocated repositories, the prompt shows only jj.

## Uninstalling

**On a shared or managed host, use `make uninstall NIX_INSTALL=never`.**
This removes your standalone Home Manager configuration and the three setup
tools from your profile while keeping Nix. NixOS always uses this mode.

On a personal machine with the official Nix installer, close programs running
from Nix and run `make uninstall` as your regular user. Type `uninstall` at the
prompt to confirm. This deletes **the entire Nix store for all users**, even
if Nix was installed before setup. It also removes the daemon and build users
where applicable, your Nix profiles, settings and caches. It may request sudo.
The Git checkout and personal files outside the managed configuration remain.

Start a new login shell afterwards. On macOS the empty `/nix` mount point
disappears at the next reboot. For other installers, use `NIX_INSTALL=never`
and follow that installer's removal instructions.

# Dotfiles

Personal developer-environment configuration and installation recipes for macOS and Debian-based Linux systems.

The repository uses [`just`](https://github.com/casey/just) to coordinate installation. It manages shell configuration, terminal and editor settings, command-line tools, language tooling, Python packages, and agent-harness integrations from one version-controlled directory.

## What is included

- zsh configuration with completions, syntax highlighting, autosuggestions, history search, aliases, Starship, and mise
- Neovim, tmux, Alacritty, WezTerm, btop, ncspot, neofetch, and Git configuration
- Common command-line tools such as `eza`, `bat`, `lazygit`, `ripgrep`, `tealdeer`, and `httpie`
- mise-managed versions of tree-sitter, Node.js, Python, Go, Lua, fzf, stylua, OpenCode, and Herdr
- Python packages for data work, Jupyter, HTTP requests, and terminal utilities
- Docker tooling and Alacritty themes
- Utility recipes for SSH keys, Python test directories, and Obsidian backups

## Installation

The bootstrap process has two stages:

1. `setup.sh` installs Rust and the `just` command.
2. `just setup-dev` performs the platform-specific installation and configuration.

### Prerequisites

You need Git, curl, and an account with permission to install software. The installation also requires network access and may prompt for `sudo` credentials.

On macOS, install Apple’s command-line tools first:

```sh
xcode-select --install
```

On Debian or Ubuntu, install the basic build tools first:

```sh
sudo apt update
sudo apt install -y build-essential curl git
```

### Bootstrap a machine

```sh
git clone <repository-url> ~/dotfiles
cd ~/dotfiles
chmod +x setup.sh
./setup.sh
source "$HOME/.cargo/env"
just setup-dev
```

`setup-dev` asks for a hostname, then:

1. Links the repository’s `.config` directory to `~/.config`.
2. Installs platform-specific packages and tools.
3. Configures zsh, installs the mise-managed tools, and installs Codex ACP globally through the mise-managed Node.js runtime.
4. Changes the hostname.
5. Installs Alacritty themes when Alacritty is available.
6. Installs the Herdr navigation plugin required by `config.toml` and configures its agent integrations.

After installation, restart the shell or source the generated shell configuration:

```sh
source ~/.zshrc
```

## Platform support

### macOS

The macOS recipes install Homebrew, Brew formulae, and GUI applications from the package lists in [`installation/packages/`](installation/packages/). The current Homebrew paths assume Apple Silicon (`/opt/homebrew`). The generated zsh configuration points `CODEX_PATH` at the Homebrew Codex binary so the ACP adapter uses the same Codex installation. Docker Compose is additionally linked into Docker’s CLI plugin directory so that `docker compose` is available.

### Debian-based Linux

The Linux recipes target Debian-based distributions with `apt`, `dpkg`, and systemd. They update the system, install packages, configure mise, install Docker Engine, build Neovim from source, and install tools such as eza, HTTPie, Starship, and pastel.

The Linux installation is intended primarily for a headless development workstation or VM. GUI support remains optional and is not part of the default Linux installation. On a graphical Debian-based Linux system, install the terminal font and terminal emulator separately:

```sh
just install-nerdfonts
just install-alacritty
```

`install-nerdfonts` installs the pinned FiraCode Nerd Font release under `~/.local/share/fonts/FiraCode`. The Alacritty configuration expects the `FiraCode Nerd Font Mono` family, so the Mono Regular and Bold font files are verified and `fc-cache` is run when available. Restart the terminal after installation if the new font is not immediately available. `install-alacritty` installs Alacritty from Cargo after installing its native Debian build dependencies; it does not alter the existing `.config/alacritty` configuration. If a native `codex` executable is already available, the generated zsh configuration uses it; otherwise the ACP adapter keeps using its bundled Codex.

This repository does not currently provide equivalent recipes for Arch, Fedora, Alpine, WSL-specific Docker setups, or non-systemd Linux environments.

## Package lists and configuration

Platform-specific packages are declared in:

- [`installation/packages/brew.txt`](installation/packages/brew.txt) — macOS command-line tools
- [`installation/packages/brew_cask.txt`](installation/packages/brew_cask.txt) — macOS GUI applications and fonts
- [`installation/packages/debian.txt`](installation/packages/debian.txt) — Debian packages
- [`installation/packages/python.txt`](installation/packages/python.txt) — Python packages installed with pip
- [`installation/packages/taps.txt`](installation/packages/taps.txt) — Homebrew taps

The shared configuration lives under [`.config/`](.config/). `setup-dev` symlinks the entire directory into `~/.config`, so changes made in the repository are immediately used by applications. The link target is derived from the location of the repository’s `justfile`, so the repository does not need to be cloned to `~/dotfiles`.

## Useful recipes

Run `just --list` to see every available recipe. Common commands include:

```sh
just setup-dev
just symlink-config -f
just configure-zshrc-file
just install-globals
just install-codex-acp
just install-pypi
just install-alacritty-themes
just install-herdr-plugin
just apply-codex-settings
just install-nerdfonts       # Linux GUI support, optional
just install-alacritty       # Linux GUI support, optional
just ssh-keygen
just python-test-directory
just obsidian-backup
```

### Herdr App and terminal fallback

Herdr App preferences live in `~/.config/herdr-app/` (inside this repository through the existing `~/.config` link). Dotfiles track `keys.json`, `settings.json`, the personal `layouts/tui-seashells.json`, and `themes/seashells.json`; generated guides, shipped mods/layouts, connection sockets, and session state stay ignored. Select the personal layout with `herdr-app do layout.switch --name tui-seashells`. That layout selects the Sea Shells palette imported from Ghostty; other layouts keep their own themes. Ghostty's opacity and blur are not part of the imported color palette.

Cmd-K opens workspace/tab search. The migrated keys retain native Cmd shortcuts and add Alt-Shift-H/L for tabs plus Ctrl-Space followed by: `?` help, `s` settings, `Shift-N/W/D` create/rename/close space, `c` new tab, `,` rename tab, `n/p` next/previous tab, `1..9` select tab, `Shift-X` close tab, `Shift-P` rename pane, `x` close pane, `v` or `|` split right, `-` or `_` split down, `h/j/k/l` move panes, `w` picker, `z` zoom, `b` sidebar. Close commands end the affected terminals; space close keeps the app's confirmation. Ctrl-Space twice sends a literal Ctrl-Space. TUI session navigation/detach/reload, worktree actions, resize/copy modes, scrollback editing, pane cycling/last-pane, notification targeting and picker-local keys have no migrated equivalent. The bottom tabs use the shipped app mod; the personal `mods/tui-status/` bar adds pane zoom, hostname or remote machine label, focused-pane Git branch, local laptop battery percentage and local date/time, while retaining agent counts and the command hint. The percentages are labelled `BAT` (local laptop battery) and `UI` (live interface scale). Battery refreshes every 60 seconds and is hidden when unavailable; date/time uses `YYYY-MM-DD HH:MM`. The dot-style preference is not reproduced exactly. Editing keys makes the file user-owned: future default shortcuts must be merged manually.

Cmd-Shift-L opens the personal `mods/layout-picker/` popup: type to filter layouts, use arrows and Enter or click to switch. It excludes `main` and `terminals`; new layouts appear automatically. The standard menus and command palette still list all layouts. Check with `node --test .config/herdr-app/mods/layout-picker/main.test.js` and `herdr-app check .config/herdr-app/mods/layout-picker`.

The personal `mods/nvim-navigation/` mod supplies direct Ctrl-H/J/K/L in `tui-seashells`: normal-mode Neovim windows move first, then adjacent app panes; other terminal programs move panes directly. This takes those keys from shell editing (including Ctrl-L clear-screen); prefix navigation is still available. Reopen existing Neovim instances after installing the updated dotfiles so the helper starts its private local RPC socket. It requires `nvim` on the target machine's PATH and the helper on that machine; other Neovim modes receive the original key. Original Herdr/tmux navigation stays unchanged. Remote routing is implemented but has not been validated on a remote machine; one active desktop viewer is supported. RPC errors do not move pane focus. To disable, remove the four `nvim-navigation.*` bindings from the layout section in `keys.json`.

Status bar checks: `node --test .config/herdr-app/mods/tui-status/main.test.js` and `herdr-app check .config/herdr-app/mods/tui-status`.

For another personal layout, add a zero-width block with `{"id":"nvim-navigation","type":"block","size":{"px":0},"content":{"mod":"nvim-navigation"}}` to its children. Merge `"ctrl-h":"nvim-navigation.left"`, `"ctrl-j":"nvim-navigation.down"`, `"ctrl-k":"nvim-navigation.up"`, and `"ctrl-l":"nvim-navigation.right"` into that layout's `layout:<name>` section in `keys.json`. Keep the mod enabled wherever those bindings apply.

Use `herdr-app` (macOS cask) as the primary interface. Open the desktop app to set up and manage `herdr-core`; core is not managed by mise. Headless machine setup is deferred.

For a Ghostty-based fallback, run the original `herdr` TUI (managed by mise). Its configuration, navigation plugin and Neovim integrations remain in place. The TUI uses a separate runtime from Herdr App, so their running sessions are not shared. The official iOS app connects to core over SSH.

### SSH keys

`just ssh-keygen` creates an Ed25519 key, appends a host entry to `~/.ssh/config`, copies the public key to the clipboard when `pbcopy` or `xclip` is available, and removes the public-key file afterward. It does not configure an SSH agent or platform keychain.

### Configuration safety

`just symlink-config` is safe by default: it succeeds without changes when `~/.config` already links to this repository’s `.config`, creates the link when `~/.config` is absent, and otherwise refuses to replace the existing path. Use `just symlink-config -f` to proceed. It renames the existing file, directory, or symlink with `mv` to `~/.config.backup-YYYYMMDD-HHMMSS` (adding `-1`, `-2`, and so on if necessary), then creates the new link. The recipe prints the exact recovery command; it has the form `rm ~/.config && mv ~/.config.backup-YYYYMMDD-HHMMSS ~/.config`.

The repository ignores machine-local credentials, including `.config/gcloud/`. Do not commit cloud credentials, API keys, tokens, or generated application state.

`just apply-codex-settings` merges the portable preferences in `.config/codex/config.toml` into `$CODEX_HOME/config.toml` (default `~/.codex/config.toml`). Tracked values win; unrelated local settings and comments remain. Existing files are backed up alongside the config before changes, and repeated runs do nothing when settings already match. Invalid TOML stops the update. `just setup-agent-workflows` applies these settings as part of agent setup, including when called by `just setup-dev`. You can also run the recipe directly; it requires `uv`, which manages the pinned `tomlkit` dependency.

## macOS/Linux parity

The shared shell, application configuration, mise tools, Python package list, and agent-harness integrations are intended to work on both platforms. The installation mechanisms and available applications differ:

| Area | macOS | Debian-based Linux |
| --- | --- | --- |
| Package manager | Homebrew | apt plus external repositories and installers |
| Neovim | Homebrew HEAD build | Latest source build |
| Docker | Docker formulae plus Compose plugin link | Docker Engine installer |
| GUI applications | Brew casks, including Alacritty and fonts | Not installed by default |
| Shell plugins | Homebrew paths | `/usr/share` paths |
| Hostname | `scutil` | `hostnamectl` and `/etc/hosts` |

Parity is currently partial. Linux has a working Debian-oriented path, but it does not yet match the macOS application set or all workstation conveniences. See the TODO list below for known gaps.

## Known issues and TODO

### Installation and portability

- Add a shebang and portable shell behavior to `setup.sh`; its current `[[ ... ]]` syntax assumes Bash even though the script has no shebang.
- Replace hardcoded `~/dotfiles` and `/Users/...` paths with paths derived from the repository and current user.
- Make the zsh history path portable; Linux currently receives a macOS `/Users/<user>/.zhistory` path.
- Make repeated setup runs idempotent instead of appending duplicate entries to `.zshrc`.
- Add explicit checks for required commands, supported architectures, and failed package installations.
- Decide whether to support only Debian/Ubuntu or add package-manager implementations for other Linux distributions.
- Support Intel macOS as well as Apple Silicon Homebrew paths.

### macOS/Linux parity

- Decide on a consistent Docker strategy between Docker Desktop/Colima on macOS and Docker Engine on Linux.
- Add Linux equivalents for important macOS cask applications where applicable.
- Make Neovim installation reproducible by pinning versions or using the same installation strategy on both platforms.
- Ensure Python and pip installation works with Debian’s externally managed Python environments.
- Install or remove the `bulletty`/`rss` alias consistently on both platforms.

### Shell, security, and tooling

- Add further ignore rules for generated credentials and application state as new tools are adopted.
- Add macOS Keychain support for API keys and SSH-agent persistence.
- Improve SSH key-agent setup on Linux and macOS.
- Replace discontinued neofetch or document an alternative.
- Document ncspot keybindings and investigate audio-device switching.
- Add tests or dry-run validation for the `just` recipes.
- [ ] Trial [Neotest](https://github.com/nvim-neotest/neotest) with the project's Python environment for running the nearest test and inspecting failures. See the [Neovim notes](.config/nvim/README.md) for deferred shortcuts.
- Expand Neovim documentation, including CodeCompanion history, LLM defaults, merge-conflict navigation, and Telescope filtering.

## Skills

- First Mate keeps agent worktrees in the isolated `~/.local/share/worktrees/<repository>/<task>` hierarchy. Set `WORKTREE_ROOT` to override the root for a different local layout.

## License

This is a personal configuration repository. Review the files and installation commands before using them on another machine.

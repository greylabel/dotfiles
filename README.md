# Dotfiles

These dotfiles configure Bash, terminals, editors and Git on macOS. They also work on Linux with small changes. They do not configure zsh, the default shell on macOS, so [make Bash your login shell](#bash-as-your-login-shell).

They are based on these sources, and others:

- [Mathias Bynens](https://github.com/mathiasbynens/dotfiles)
- [Paul Irish](https://github.com/paulirish/dotfiles)
- [dotfiles](https://dotfiles.github.io)
- [Mac OS X Setup Guide](http://sourabhbajaj.com/mac-setup/)

> **CAUTION:** These settings change your shell, your editors and your Git configuration. Do not use them before you read them. Fork this repository first. Then read the code and remove the settings that you do not need.

## Automated macOS setup

The [Mac Development Ansible Playbook](https://github.com/greylabel/mac-dev-playbook) configures macOS and installs applications, including the Homebrew packages. The playbook also installs and updates these dotfiles.

Use the playbook to set up a new Mac fully. Use the instructions in this file to install only the dotfiles.

## Set up a new Mac by hand

Do these steps in this order:

1. Open Terminal and run `bash`. The commands in this file are for Bash.
2. Install [Homebrew](#homebrew).
3. Install the [tools and fonts](#prerequisites).
4. Make [Bash your login shell](#bash-as-your-login-shell).
5. Make an [SSH key](#ssh) and add it to GitHub.
6. Make the [directories for source code](#directories-for-source-code).
7. [Install the dotfiles](#install-from-this-repository) and open a new terminal window.
8. Set your [Git identity](#git) and [allowed signers](#allowed-signers).
9. Install [Node.js](#neovim-tools), then start Neovim.
10. Set up the apps: [iTerm2](#terminals), [Rex](#rex), [tmux plugins](#tmux-plugins-tpm) and [1Password](#private-files-and-secrets).

## Install from this repository

The bootstrap script makes symbolic links from your home directory to the files in this repository. Because the files are links, a change in the repository has an immediate effect. When a tool changes one of its files, for example `lazy-lock.json`, the change goes into the repository.

Run `./bootstrap.sh` from Bash or zsh. Only source the script from Bash; sourcing it from zsh is not supported.

To install the dotfiles:

1. Install the [prerequisites](#prerequisites).
2. Clone the repository. This needs an [SSH key](#ssh) on GitHub:

   ```bash
   cd ~/Projects
   git clone git@github.com:greylabel/dotfiles.git
   ```

3. Go into the repository:

   ```bash
   cd dotfiles
   ```

4. Run the bootstrap script:

   ```bash
   ./bootstrap.sh
   ```

5. Type `y` to confirm.

If a file is already where the script puts a link, the script moves that file to `~/.dotfiles-backup/<timestamp>/`.

To update the dotfiles:

1. Go into the repository.
2. Run `./bootstrap.sh`.
3. If the remote repository has new commits, the script shows them with their signature status. `G` is a good signature. `N` is no signature. Type `y` to get the commits before the script makes the links.

Also run the script after you add a file to the repository. To skip the questions, run `./bootstrap.sh -f`. With `-f`, the script also gets the new commits without a question.

### Layout

The bootstrap script links each dotfile in the root of the repository into your home directory. Examples are `.bash_profile`, `.aliases`, `.inputrc` and `.editorconfig`.

The script links each directory in `config/` into `~/.config/`:

| Directory | Tool | Notes |
| --- | --- | --- |
| `config/ghostty` | [Ghostty](https://ghostty.org/docs/config/reference) terminal | |
| `config/ghosthub` | [Ghosthub](https://ghosthub.ai/docs/) session browser for tmux and herdr | The script links only `ghostty.conf`, because Ghosthub keeps runtime files in the same directory. The file includes the Ghostty configuration. |
| `config/herdr` | [herdr](https://herdr.dev/docs/configuration/) agent workspace | The script links only `config.toml`, because herdr keeps runtime files in the same directory. |
| `config/rex` | [Rex](https://www.superlogical.com/rex/docs/) terminal and multiplexer | `init.lua` has the key bindings. Rex keeps its other settings in the app; `settings.sh` sets them. See [Rex](#rex). |
| `config/tmux` | tmux | tmux 3.1 and later read `~/.config/tmux/tmux.conf`. The Tokyo Night colors need tmux 3.6 or later; older versions use the default tmux colors. |
| `config/nvim` | Neovim | Uses lazy.nvim, Mason and nvim-treesitter. |
| `config/vim` | Vim | Vim 9.1 and later read `~/.config/vim/vimrc`. Older versions get a compatibility link at `~/.vim/vimrc`. |
| `config/git` | Git | Shared settings and the global ignore file. The script also makes `~/.gitconfig` as a separate file outside the repository. `git config --global` writes to that file, not to this public repository. |
| `config/curl`, `config/wget` | curl and wget | Research profiles. Use them only through the `rcurl` and `rwget` aliases. Plain `curl` and `wget` keep their default settings. |

To add a tool, add a `config/<tool>/` directory. You do not have to change the bootstrap script.

Some tools do not read `~/.config`. They have a directory in the root of the repository, and the script links their files where the tool looks for them. For example, it links `iterm2/dotfiles.json` as an iTerm2 Dynamic Profile if iTerm2 is installed.

### Prerequisites

On macOS, install Homebrew first. See [Homebrew](#homebrew). Linux users can install the tools with their distribution's package manager.

Install these tools on macOS:

```bash
# Git, make and a C compiler. Neovim uses them to build parsers and plugins.
xcode-select --install

# Shell, Git and search tools
brew install bash bash-completion@2 git git-delta ripgrep fd

# Editors. Neovim needs tree-sitter-cli to build parsers.
brew install neovim tree-sitter-cli

# Python 3.15, for Neovim tools and iterm2/generate.py (or use pyenv)
brew install python

# Multiplexers: tmux, herdr, or both
brew install tmux herdr

# Terminals: Ghostty, iTerm2, or both
brew install --cask ghostty iterm2

# Optional: Ghosthub, one window for local and SSH tmux and herdr sessions
brew install kenn-io/tap/ghosthub

# Optional: Rex, a terminal with its own multiplexer (macOS 15 or later)
brew install --cask rex-app

# Fallback fonts
brew install --cask font-fira-code font-symbols-only-nerd-font
```

Install [OpenMono](https://openmono.com), the main font for the terminals and VS Code:

<!-- Replace with `brew install --cask` when this is merged: https://github.com/anomalyco/openmono/pull/23 -->

```bash
curl -fL -o /tmp/OpenMonoAll.zip https://github.com/anomalyco/openmono/releases/latest/download/OpenMonoAll.zip
unzip -joq /tmp/OpenMonoAll.zip '*OpenMono-*.ttf' '*OpenMonoNerd-*.ttf' -d ~/Library/Fonts
```

Also do these steps:

- **Install Node.js with nvm.** Neovim uses Node.js for language servers and formatters. See [Neovim tools](#neovim-tools).
- **Make Bash your login shell.** See [Bash as your login shell](#bash-as-your-login-shell).

These tools are optional. Some aliases and functions need them:

| Install | Necessary for |
| --- | --- |
| `brew install --cask 1password-cli` | The 1Password shell plugins and the `~/.config/op-run` wrappers. See [Private files and secrets](#private-files-and-secrets). |
| `brew install tree wget pigz` | The `tre` function, the `rwget` alias, and a faster `targz` function. |
| `brew install uv pnpm pyenv` | Python and JavaScript tools. The shell configures them if they are installed. |
| [TPM](#tmux-plugins-tpm) | tmux plugins. |

The minimum versions are:

- Neovim 0.12
- Vim 9.1
- tmux 3.1. The Tokyo Night colors need tmux 3.6.
- Git 2.37
- Python 3.15. `ruff.toml` uses this version as its target.
- bash 4. The bash 3.2 from macOS also works, but without the `autocd` and `globstar` options.

On Linux, install the tools you want with your package manager; Homebrew is not required. For `make` and a C compiler, install `build-essential` or an equivalent package. For the `open` command, install `xdg-utils`. Ubuntu and most other distributions already use Bash as the login shell. Linux distributions often supply a Neovim version that is older than 0.12. Use the [official Neovim release](https://github.com/neovim/neovim/releases) in its place. If `git-delta` is not installed, Git uses `less` to show its output.

### Neovim tools

When Neovim starts for the first time, lazy.nvim installs the plugins and Mason installs the language servers and formatters. To see the progress, use the `:Lazy` and `:Mason` commands. These installers need the tools in this table on your `PATH`:

| Tool on `PATH` | Necessary for |
| --- | --- |
| `git` | lazy.nvim, to get the plugins. |
| `make` and a C compiler | telescope-fzf-native. |
| `tree-sitter` CLI and a C compiler | nvim-treesitter, to build the parsers. |
| `node` and `npm` | Mason: vtsls, eslint, jsonls, yamlls, bashls, dockerls and prettierd. |
| `python3`, with `venv` and `pip` | Mason: basedpyright and sqlfluff. |
| `curl`, `unzip`, `tar` and `gzip` | Mason: lua_ls, ruff, taplo, stylua and shfmt. Mason downloads these as prebuilt binaries. macOS includes these four tools. |
| `rg` and `fd` | Telescope search. |

To install Node.js with [nvm](https://github.com/nvm-sh/nvm):

1. Install nvm. `PROFILE=/dev/null` stops the installer from editing your shell files. `.bash_profile` already loads nvm.

   ```bash
   curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/HEAD/install.sh | PROFILE=/dev/null bash
   ```

2. Install the current long-term support (LTS) version of Node.js:

   ```bash
   nvm install --lts
   ```

3. Make this version the default version:

   ```bash
   nvm alias default 'lts/*'
   ```

> **NOTE:** `.bash_profile` adds only the default nvm version to `PATH`. Neovim finds Node.js only if you set a default version and start Neovim from a login shell.

To install Python 3.15, use one of these methods:

- With pyenv: run `pyenv install 3.15`, then run `pyenv global 3.15`.
- With Homebrew: run `brew install python`.

To check the setup, run `:checkhealth lazy mason` in Neovim. Mason also checks languages that this configuration does not use. You can ignore the warnings for luarocks, Java, Julia, Ruby, Go, cargo, PHP and Composer.

### Installers that edit shell files

`~/.bashrc` and `~/.bash_profile` are links to files in this repository. Thus, an installer that adds lines to these files changes the repository.

`.bash_profile` already configures nvm, pnpm, pyenv and `~/.local/bin`. Do not let installers add lines for these tools. Use the options in this table:

| Tool | How to install without changes to the shell files |
| --- | --- |
| nvm | Run the installer with `PROFILE=/dev/null`, as in [Neovim tools](#neovim-tools). |
| pnpm | Run `brew install pnpm`. Do not run `pnpm setup`. |
| uv | Run `brew install uv`. If you use the install script, set `UV_NO_MODIFY_PATH=1`. |
| rustup | Run `rustup-init --no-modify-path`. |
| Docker Desktop | There is no arbitrary path field; choose the system or user CLI-tools location if the option is available. It is in **Settings > Advanced** in newer versions, and during installation in versions 4.88.0 and earlier. The default user location (`~/.docker/bin`) is already added to `PATH` by `.bash_profile`. See [Docker's Mac installation guide](https://docs.docker.com/desktop/setup/install/mac-install/). |

Homebrew does not edit shell files. If an installer has no option to stop the changes, do these steps after you install:

1. In this repository, run `git diff` to see the changes.
2. Move the lines that you need to `~/.extra`. Git does not track this file.
3. Run `git checkout -- <file>` to remove the changes from the file in the repository.

Install pnpm with Homebrew, not with Corepack. There are two reasons:

- nvm keeps global packages separately for each Node.js version. Thus, the Corepack version of pnpm disappears when you upgrade Node.js.
- Node.js 25 and later do not include Corepack.

A project can still set its pnpm version with the `packageManager` field in `package.json`.

### Theme and shared keys

All the tools use the Tokyo Night theme: Storm in dark mode and Day in light mode. This applies to Ghostty, iTerm2, Rex, herdr, tmux and Neovim. The terminal follows the macOS appearance setting. The other tools follow the terminal.

herdr, tmux and Rex use the same keys. Neovim and Vim also use the same keys:

| Keys | herdr, tmux and Rex | Neovim and Vim |
| --- | --- | --- |
| `Ctrl+A` | The prefix key. | |
| Prefix, then `h`, `j`, `k` or `l` | Move the focus to a different pane. | |
| Prefix, then `H`, `J`, `K` or `L` | Change the size of the pane. | |
| Prefix, then `\|` or `-` | Split the pane side by side or one above the other. | |
| Prefix, then `Ctrl+L` | Clear the pane and its scrollback. | |
| `Ctrl+H`, `Ctrl+J`, `Ctrl+K` or `Ctrl+L` | | Move to a different window. |
| `Space`, then `w`, `q`, `v`, `s` or `e` | | Write, quit, split vertically, split horizontally, or open the file tree. |
| `Space`, then `f`, `g`, `c`, `x`, `u` or `a` | | Neovim only: groups of keys to find, use Git, work with code, show diagnostics, toggle settings, and connect to an agent. which-key shows all the keys in a group. |

Neovim also closes brackets and quotes as you type, and changes surrounding characters with `ys`, `cs` and `ds` (for example, `cs"'` turns `"word"` into `'word'`). `Space g g` opens a Git status window where you can stage and commit, and `Space g B` shows who last changed each line. Markdown files wrap long lines and show formatted headings, tables and lists; `Space u m` switches between formatted and plain text. `Space u u` shows the undo history as a tree. Reopening a file returns to where you left off.

### Terminals

You can use any combination of these tools: Ghostty or iTerm2, herdr or tmux, and Neovim or Vim. Each tool uses only standard terminal features, not the special features of one terminal:

- **Keys.** All the shortcuts use standard terminal keys: the prefix, `Ctrl` and `Space`. No shortcut uses `Cmd`. In both terminals, the left Option key is Alt (Meta), so the Alt shortcuts in the shell and in Neovim are the same. The right Option key types special characters.
- **Colors.** All the tools use true color. Each terminal sets its own `TERM` value: `xterm-ghostty`, `xterm-256color` or `tmux-256color`. Only the Ghosthub file sets `TERM`, to its own default, `xterm-256color`.
- **Light and dark mode.** The terminal changes its palette when macOS changes its appearance. tmux and Neovim get the background color from the terminal. herdr gets the setting from macOS directly.
- **Clipboard.** The tools use OSC 52 for the clipboard. Thus, tmux copy mode, herdr and Neovim can copy to the macOS clipboard through any terminal that permits it. This also works over SSH. Selecting text does not copy it: in Ghostty and Ghosthub, press `Cmd+C`.
- **Icons.** OpenMono Nerd includes the Nerd Font symbols used by Neovim. Ghostty also falls back to Symbols Nerd Font Mono for missing glyphs. The iTerm2 profile uses OpenMono Nerd for both ASCII and non-ASCII text; unlike Ghostty, it has no ordered fallback list.

The two terminals are different in these ways:

| | Ghostty | iTerm2 |
| --- | --- | --- |
| Configuration | `config/ghostty` | `iterm2/dotfiles.json`, which adds the profile "Dotfiles". Make it the default profile in **Settings → Profiles**. |
| Source of the palette | The themes that the `theme =` line names. Ghostty includes these themes. | `iterm2/generate.py` makes the palette from the same Ghostty themes. |
| Light and dark palette | `theme = dark:…,light:…` | The profile has separate colors for light mode and dark mode. |
| Tabs on the left | Not available. | Set **Settings → Appearance → General → Tab Bar Location** to **Left**. The profile makes each tab show its title, directory and running job (iTerm2 3.7.10 or later). |
| Clipboard (OSC 52) | Permitted by default. | Enable **Settings → General → Selection → Applications in terminal may access clipboard**. |
| Select text in the terminal while tmux or herdr is open | Hold `Shift` while you drag. | Hold `Option` while you drag. |
| Copy a herdr selection | `Cmd+C` or `Ctrl+C` | `Ctrl+C` |

The colors in both terminals come from [iTerm2-Color-Schemes](https://iterm2colorschemes.com/). Ghostty includes these color schemes as its themes. Select the theme only on the `theme =` line in the Ghostty configuration. After you change this line or update Ghostty, run `python3 iterm2/generate.py`. This script makes the iTerm2 profile again with the same palettes. If you use Rex, also run `~/.config/rex/settings.sh`.

The terminals start your login shell, so they all use the same Bash.

Ghosthub uses the Ghostty engine, and `config/ghosthub/ghostty.conf` includes the Ghostty configuration, so the theme, font and keys are the same. Ghosthub attaches to tmux and herdr sessions as an ordinary client, so their keys and settings stay the same too. Two differences:

- When Ghosthub creates a tmux session, it sets that session's status bar and message colors from its **Tmux Theme** setting. This replaces the Tokyo Night bar, which switches between light and dark. To keep the bar, create sessions in a shell (`tmux new -s <name>`) and open them in Ghosthub. Ghosthub does not change the colors of sessions it only attaches to.
- Ghosthub can write a "managed terminal settings" block into `ghostty.conf`, which is a file in this repository. If `git status` shows this change, commit the block or remove it.

Neovim gets its colors from tokyonight.nvim. Some ANSI colors in tokyonight.nvim are slightly different from the colors in the terminal palette.

To add a different terminal, configure it with these settings:

- The Tokyo Night Storm and Day themes.
- The OpenMono Nerd font, with Fira Code, Symbols Nerd Font Mono, and the macOS monospace fonts as glyph fallbacks.
- The left Option key as Alt.
- Access to the clipboard through OSC 52.

### Rex

[Rex](https://www.superlogical.com/rex/docs/) is a terminal with its own multiplexer. It uses the Ghostty engine. Its sessions run on a Rex server, so they stay open when you close the app. After a restart, Rex starts agent sessions again. It keeps `CLAUDE_CONFIG_DIR`, so a `claude-ultra` session comes back with the same account.

Rex.app replaces both the terminal and herdr or tmux. Do not run herdr or tmux in Rex: you get two layers of panes. Ghosthub can also open Rex sessions, with fewer of the Rex keys.

- **Keys.** `config/rex/init.lua` sets the same prefix keys as herdr and tmux. Rex's own `Cmd` shortcuts stay as they are. The prefix, then `Ctrl+L`, clears the screen but not the scrollback.
- **Keys in Ghosthub.** Ghosthub does not use `init.lua`, so `.bash_profile` binds the split, focus, zoom and clear keys in Bash. They work only at the Bash prompt. Press `Ctrl+A` two times to go to the start of the line.
- **Settings.** Rex keeps its other settings in the app. `config/rex/settings.sh` sets the theme, fonts, cursor, Option key and other settings to match Ghostty, and puts the tabs on the left.

To apply the settings:

1. In Rex.app, turn on **Settings → General → Remote Control**. While it is on, any program that runs as your user can control Rex.app.
2. Run the script:

   ```bash
   ~/.config/rex/settings.sh
   ```

3. Turn off **Remote Control**.

Run the script again after you change the Ghostty configuration.

To check `init.lua`, run `rex config check`. To load it again after a change, run `rex config reload` or press the prefix, then `r`.

#### Rex and Claude Code accounts

The `claude-ultra` alias starts Claude Code with `CLAUDE_CONFIG_DIR=~/.claude-ultra`, which has its own login, history and settings. Rex installs a skill and a `SessionStart` hook, which tells Claude which Rex pane it is in, into each config directory.

To set up both accounts:

1. Install the skill and the hook for each account:

   ```bash
   rex skill setup --agent claude
   CLAUDE_CONFIG_DIR=~/.claude-ultra rex skill setup --agent claude
   ```

2. Make sure that both report `current`:

   ```bash
   rex skill status
   CLAUDE_CONFIG_DIR=~/.claude-ultra rex skill status
   ```

Run these commands again after you add another config directory.

To make sure that both accounts work in Rex:

1. In Rex.app, run `claude` in one pane and `claude-ultra` in a different pane.
2. In each pane, run `/status` to see the account.
3. Ask each agent which Rex pane it is in. A correct answer shows that the hook works.
4. Run `rex server stop`, then `rex server start`. This closes all Rex sessions. Both agent sessions come back, each with its own account.

### tmux plugins (TPM)

The tmux configuration loads the [TPM](https://github.com/tmux-plugins/tpm) plugin manager if it is installed. To install TPM and the plugins:

1. Clone TPM:

   ```bash
   git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
   ```

2. Start tmux.
3. Press `Ctrl+A`, then press `I`.

### Work with AI agents

- **Files that change outside the editor.** Neovim and Vim load a file again when a different program changes it. An example is an agent in a different pane. They do this when they get the focus again. tmux sends the focus events that make this work.
- **Review changes.** To see all the changes in the working tree, press `Space g d` in Neovim. This opens diffview.
- **Stage or reset changes.** To stage a hunk, press `Space g s`. To reset a hunk, press `Space g r`. In visual mode, these keys stage or reset only the selected lines.
- **Claude Code bridge (optional).** Neovim can show the edits from Claude Code as diffs:
  1. In Neovim, press `Space a c`.
  2. In a `claude` session, run `/ide`.
  3. To accept a diff, press `Space a a`. To reject a diff, press `Space a d`.

  The bridge does not run until you use a `Space a` key. To remove the bridge, delete `config/nvim/lua/plugins/agent.lua`.

## Extend and override

### Add directories to `PATH`

If `~/.path` exists, `.bash_profile` loads it before the other files. Thus, the directories that you add are available when the other files look for tools. For example, `.aliases` looks for the installed version of `ls`.

### Add custom commands

If `~/.extra` exists, `.bash_profile` loads it after the other files. Use this file for commands that you do not want in a public repository.

You can also use `~/.extra` to override settings, functions and aliases from these dotfiles. For larger changes, [fork this repository](https://github.com/greylabel/dotfiles/fork).

### Private files and secrets

Git does not track `~/.extra`, `~/.path` and `~/.gitconfig.local`. Each time the bootstrap script runs, it sets these files to `chmod 600`. Thus, only your user can read them.

> **CAUTION:** `.bash_profile` loads `~/.extra` into every shell, including the shells where AI agents run commands. Do not export secret values from `~/.extra`.

Keep secrets in 1Password. Each command gets its secrets from 1Password only when it runs:

- **Tools with a [1Password shell plugin](https://developer.1password.com/docs/cli/shell-plugins/),** for example `gh`, `aws` and `terraform`. Run `op plugin init <tool>`. 1Password writes `~/.config/op/plugins.sh`, and `.bash_profile` loads this file.
- **All other tools.** Make the file `~/.config/op-run/<command>.env`. In this file, write one [secret reference](https://developer.1password.com/docs/cli/secret-references/) on each line, in the format `VARIABLE=op://vault/item/field`. `.functions` then wraps `<command>`, so that each time the command runs, it gets these variables from 1Password for that run only.

To get a secret reference, right-click a field in 1Password and select **Copy Secret Reference**. The `.env` files contain references, not secrets. They are not in the repository.

Only human shells load the shell plugins and the wrappers. Agent shells do not load them.

### Human and agent shells

The shells where AI agents run commands get plain commands with predictable output. `.bash_profile` identifies an agent shell in two ways:

- The shell is not interactive.
- One of these variables is set: `CLAUDECODE` (Claude Code), `AI_AGENT`, `CODEX_SANDBOX` (Codex) or `GEMINI_CLI`.

For a different agent, set `DOTFILES_AGENT=1` in the environment of that agent.

Agent shells do not get these items:

- The aliases for `rm -i`, `cp -v`, `mv -v`, `mkdir -p`, `df -h` and `du -h`, and the alias that runs `git diff` in place of `diff`.
- `man` in Neovim. Agents get `less`, which does not wait for a terminal.
- The shell options `nocaseglob`, `cdspell`, `autocd` and `globstar`.
- The 1Password shell plugins and the `~/.config/op-run` wrappers.

An agent session keeps the shell environment that it had when it started. After you change these files, start the agent session again.

### Formatting and checks

All files use spaces for indentation, as `.editorconfig` specifies. The indentation is 2 spaces, or 4 spaces for Python. Only Makefiles and Go files use tabs, because their tools need tabs.

Neovim formats a file when you save it. CI checks the same formatting with the same tool versions:

| Files | Formatter or linter | CI workflow |
| --- | --- | --- |
| `config/nvim/**/*.lua` | StyLua, with `config/nvim/.stylua.toml` | `stylua.yml` |
| `bootstrap.sh`, `.bash_profile`, `.bashrc`, `.bash_prompt`, `.aliases`, `.exports` and `.functions` | shfmt, with the indentation from `.editorconfig` | `shfmt.yml` |
| The same shell files | ShellCheck, with `.shellcheckrc` | `shellcheck.yml` |
| `iterm2/generate.py` and other Python files | Ruff (lint and format), with `ruff.toml` | `ruff.yml` |

basedpyright checks Python types in Neovim. CI does not check types.

Keep the tool versions in CI the same as the versions in Mason. Mason installs the newest StyLua, shfmt and Ruff one time. After that, Mason updates them only when you tell it to: open `:Mason`, then press `U`.

After you update StyLua, shfmt or Ruff in Mason, do these steps:

1. Get the version that Mason installed:

   ```bash
   ~/.local/share/nvim/mason/bin/stylua --version
   ~/.local/share/nvim/mason/bin/shfmt --version
   ~/.local/share/nvim/mason/bin/ruff --version
   ```

2. For StyLua, set `version` in `.github/workflows/stylua.yml` to the same version.
3. For Ruff, set `version` in both steps of `.github/workflows/ruff.yml` to the same version.
4. For shfmt, set `SHFMT_VERSION` in `.github/workflows/shfmt.yml` to the same version.
5. For shfmt, also set `SHFMT_SHA256` in the same file. To get the checksum, use this command with the new version:

   ```bash
   v=v3.14.1
   curl -fsSL "https://github.com/mvdan/sh/releases/download/$v/shfmt_${v}_linux_amd64" | shasum -a 256
   ```

## Additional configuration

### Git

Put your name, email address and signing key in `~/.gitconfig.local`. `~/.config/git/config` includes this file. Do not put tokens in it. The GitHub CLI gets its credentials from 1Password.

```bash
git config --file ~/.gitconfig.local user.name "Your Name"
git config --file ~/.gitconfig.local user.email "you@example.com"
git config --file ~/.gitconfig.local user.signingkey "~/.ssh/id_ed25519.pub"
git config --file ~/.gitconfig.local github.user "ghusername"
```

Git signs each commit, so commits fail until the signing key exists.

### SSH

#### Make a new SSH key pair

> **NOTE:** For more information, see the GitHub guide [Generating a new SSH key and adding it to the ssh-agent](https://help.github.com/articles/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent/).

1. Make the directory for SSH keys and SSH configuration. Only your user can use this directory:

   ```bash
   mkdir -p ~/.ssh && chmod 0700 ~/.ssh
   ```

2. Make a new SSH key:

   ```bash
   ssh-keygen -t ed25519
   ```

3. Set the permissions of the key files:

   ```bash
   chmod 600 ~/.ssh/id_ed25519 && chmod 644 ~/.ssh/id_ed25519.pub
   ```

#### Configure SSH

Add these settings to `~/.ssh/config`. `UseKeychain` is only for macOS; the `IgnoreUnknown` line makes Linux ignore it.

```bash
cat >> ~/.ssh/config <<'EOF'
IgnoreUnknown AddKeysToAgent,UseKeychain

Host *
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
EOF
chmod 600 ~/.ssh/config
```

#### Add your SSH key to the ssh-agent

1. Start the ssh-agent:

   ```bash
   eval "$(ssh-agent -s)"
   ```

2. On macOS, add your key and keep its passphrase in the keychain:

   ```bash
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```

   On Linux, use the standard `ssh-add` command:

   ```bash
   ssh-add ~/.ssh/id_ed25519
   ```

#### Add your SSH key to GitHub

1. Copy the public key:

   ```bash
   pbcopy < ~/.ssh/id_ed25519.pub
   ```

2. In [GitHub's SSH key settings](https://github.com/settings/keys), add it two times: as an **Authentication Key** and as a **Signing Key**.
3. Test the connection. GitHub replies with your username:

   ```bash
   ssh -T git@github.com
   ```

#### Allowed signers

Git uses the allowed signers file to verify SSH signatures on commits. `config/git/config` sets the location of this file to `~/.ssh/allowed_signers`. For more information, see:

- [ssh-keygen: ALLOWED SIGNERS](https://man7.org/linux/man-pages/man1/ssh-keygen.1.html#ALLOWED_SIGNERS)
- [GitLab: Sign commits with SSH keys](https://docs.gitlab.com/ee/user/project/repository/ssh_signed_commits/)

After you set your [Git identity](#git), add your key to the file:

```bash
echo "$(git config user.email) namespaces=\"git\" $(cat ~/.ssh/id_ed25519.pub)" >> ~/.ssh/allowed_signers
```

To check it, make a commit, then run `git log --show-signature -1`. It shows `Good "git" signature`.

#### Ghostty terminfo on remote hosts

Ghostty sets `TERM=xterm-ghostty`, a terminal type that only Ghostty's own terminfo describes. Programs find it through the `TERMINFO` variable. The Ghostty configuration turns on these shell integration features:

- `ssh-terminfo` and `ssh-env`: when you connect with `ssh`, Ghostty installs its terminfo entry on the server. If that fails, Ghostty uses `TERM=xterm-256color` for that connection.
- `sudo`: `sudo` keeps `TERMINFO`, so `sudo vim` and `sudo htop` work.

Setuid programs ignore `TERMINFO`, so macOS's `/usr/bin/top` shows `Error opening terminal: xterm-ghostty.` Use `htop` or `btop`. Ghosthub sets `TERM=xterm-256color` and does not have these problems.

If you connect without the shell integration, for example from a script, copy the terminfo entry to the server one time:

```bash
infocmp -x xterm-ghostty | ssh <host> -- tic -x -
```

#### Add a passphrase to an SSH key

To add or change the passphrase of a private key, use this command. You do not have to make a new key pair.

```bash
ssh-keygen -p -f ~/.ssh/id_ed25519
```

#### Show the fingerprint of an SSH key

To show the SHA256 fingerprint of your public key, use this command:

```bash
ssh-keygen -lf ~/.ssh/id_ed25519.pub
```

### Directories for source code

Make the `Projects` and `Sites` directories in your home directory. `Projects` is for source code. `Sites` is for websites. Only your user can use these directories.

```bash
mkdir -p ~/Projects && chmod u+rwx,go-rwx ~/Projects
```

```bash
mkdir -p ~/Sites && chmod u+rwx,go-rwx ~/Sites
```

### ACLs for Projects and Sites (macOS only)

These macOS access control lists prevent the deletion of the `Projects` and `Sites` directories. They do not prevent the deletion of the files in the directories. Linux users can skip this optional section.

```bash
chmod +a "group:everyone deny delete" ~/Projects
```

```bash
chmod +a "group:everyone deny delete" ~/Sites
```

## Homebrew

To install Homebrew, use the official command:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

The dotfiles add Homebrew to your `PATH`. Until you install them, run this command in each new terminal window on a Mac with Apple silicon:

```bash
eval "$(/opt/homebrew/bin/brew shellenv)"
```

> **NOTE:** If a Homebrew command fails, you possibly must accept the Xcode license, or correct a different problem. To find the problem, run `brew doctor`.

### Bash as your login shell

Terminals, tmux, herdr and Neovim all start your login shell, and the dotfiles only work in Bash. macOS uses zsh by default, so change it once. This is the only shell setting these dotfiles need.

**Without Homebrew (Bash 3.2).** macOS Bash is already in the list of permitted shells, so this needs no `sudo`. It works, without `autocd` and `globstar`:

```bash
chsh -s /bin/bash
```

**With Homebrew Bash (recommended).** Bash 4 or later has all the shell conveniences:

1. Get the location of Homebrew:

   ```bash
   BREW_PREFIX=$(brew --prefix)
   ```

2. Add the Homebrew bash to the list of permitted shells, if it is not in the list:

   ```bash
   grep -qxF "${BREW_PREFIX}/bin/bash" /etc/shells || echo "${BREW_PREFIX}/bin/bash" | sudo tee -a /etc/shells
   ```

3. Make the Homebrew bash your login shell:

   ```bash
   chsh -s "${BREW_PREFIX}/bin/bash"
   ```

4. Open a new terminal window and check the version:

   ```bash
   echo "$BASH_VERSION"
   ```

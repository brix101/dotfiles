# DOTFILES

macOS dev environment via GNU Stow: the repo mirrors `~`, and `stow .`
links it into place. Zsh + Neovim + Rex + Ghostty + agent skills. Setup
steps live in `README.md`.

## STRUCTURE

```
.dotfiles/
├── .zshrc                  # Zsh (zinit, Starship, fzf); ~/.zshrc -> here
├── .config/
│   ├── nvim/               # Neovim 0.13+ (vim.pack); ~/.config/nvim -> here
│   ├── rex/                # Rex multiplexer (AGENTS.md); per-file links in ~/.config/rex
│   ├── ghostty/            # Ghostty config + shaders/; ~/.config/ghostty -> here
│   └── lazygit/            # ~/.config/lazygit -> here (empty)
├── .agents/skills/         # Shared agent skills; ~/.agents -> .dotfiles/.agents
├── .local/bin/             # ~/.local/bin -> here; installers write tools here (gitignored), scripts like dsql-token are force-added
├── .stow-local-ignore      # What `stow .` skips (git files, README, AGENTS.md, CLAUDE.md)
├── README.md               # Stow + Claude Code skill setup for a new machine
├── AGENTS.md
└── CLAUDE.md               # `@AGENTS.md`, so Claude Code reads this file
```

## WHERE TO LOOK

| Task | Location |
|------|----------|
| Shell alias / PATH | `.zshrc` |
| Shell prompt (Starship) | `.config/starship.toml` |
| Node versions, global npm packages | Vite+, see "Node and global packages" below |
| Neovim option / keymap / autocmd / command | `.config/nvim/lua/{options,keymaps,autocmds,commands}.lua` |
| Neovim theme, icons | `.config/nvim/lua/core.lua`; shared icons in `lua/icons.lua` |
| Neovim pickers (fzf-lua) and their keys | `.config/nvim/plugin/fzf-lua.lua`; LSP ones in `lua/lsp.lua` |
| Neovim plugin | `.config/nvim/plugin/<name>.lua`, through the helper in `lua/vim-pack.lua` |
| Neovim language (server, parser, tools, formatter) | One entry in `.config/nvim/lua/languages.lua`; single-language plugins in `plugin/languages.lua` |
| LSP keys / settings of one server | `.config/nvim/lua/lsp.lua` / `.config/nvim/after/lsp/<server>.lua` |
| Neovim AI plugins (copilot, sidekick; off) | `.config/nvim/plugin/ai.lua` |
| Rex keys, modes, actions | `.config/rex/brix/` (read `.config/rex/AGENTS.md` first) |
| Rex app settings (font, theme, cursor, padding) | Rex Settings window (cmd+,), not files: `rex.set` only covers resume rules |
| Ghostty | `.config/ghostty/config`; shaders in `.config/ghostty/shaders/` |
| Agent skill | `.agents/skills/<name>/SKILL.md` |
| Personal script | `.local/bin/<name>`, then `git add -f` (the folder is gitignored) |

## CONVENTIONS

- Stow layout: the repo root mirrors `~`, so `.config/nvim` lands at
  `~/.config/nvim`. Run `stow .` from `~/.dotfiles` after adding a file;
  preview with `stow -n -v .`. Stow links a whole folder when nothing else is
  in it (nvim, ghostty, .agents) and single files when the folder holds app
  state too (rex). Never create these links by hand.
- A file at the repo root that must not land in `~` goes in
  `.stow-local-ignore`. That file replaces Stow's defaults, so keep the
  default block in it.
- Neovim: `init.lua` loads the modules in `lua/`; Neovim then sources every
  `plugin/*.lua` itself. Plugins are managed by the built-in `vim.pack`: update with
  `:packupdate`, remove with `:packdel`, and commit `nvim-pack-lock.json`. The old
  lazy.nvim config is on the `nvim-lazy` branch.
  Format Lua with `stylua` (`.config/nvim/stylua.toml`).
- Rex: `init.lua` only does `require("brix")`; prefix `ctrl+;`. After editing,
  run `rex config check && rex config reload`.
- Commits: one area per commit, prefixed with the area (`nvim:`, `rex:`,
  `ghostty:`, `agents:`). Stage files by name; `.zshrc` often holds
  installer-added lines that are not meant to be committed.

## NODE AND GLOBAL PACKAGES (VITE+)

Vite+ (`vp`) manages Node and npm. `nvm` was removed on purpose: both put their
own `node` on PATH, and nvm added about a second to every new shell. Don't add it back.

| Task | Command |
|------|---------|
| Install a global package | `vp install -g <package>` (or `<package>@<version>`) |
| List / check for updates | `vp list -g` / `vp outdated -g` |
| Update / remove | `vp update -g <package>` / `vp remove -g <package>` |
| Which Node is used here, and why | `vp env current` |
| Node version for this shell only | `vp env use 22`, undo with `vp env use --unset` |
| Default Node version | `vp env default <version>` |

- Don't use `npm i -g`: those packages belong to one Node version and go missing
  after switching to another.
- If a project's CI pins a CLI version, install that version, not the latest.
- Vite+ picks a project's Node from `.node-version`, then `devEngines.runtime` and
  `engines.node` in `package.json`, then `.nvmrc`. When `.nvmrc` loses to a wider
  `engines.node` range, run `vp env use <version>`. `vp env pin` writes to the
  project, so don't run it in shared repos without asking.
- Installed globally: `eas-cli`, `aws-cdk`, `@aws-amplify/cli`. Language servers come
  from Mason, not from here.

## AGENT SKILLS

- Skills live in `.agents/skills/<name>/`. Agents that read `~/.agents/skills`
  (Codex and others) get them through the `~/.agents` link.
- Claude Code reads only `~/.claude/skills`. Each skill there is a relative
  link to `../../.dotfiles/.agents/skills/<name>`; the loop in `README.md`
  creates them. A new skill needs that link too.
- `rex` is the exception: `rex skill setup` installs its own copy in
  `~/.claude/skills/rex`. Do not link it.
- Before adding a third-party skill, read every file in it. Leave out skills
  that send data to outside services, screenshot or record the screen, or
  bypass compliance processes.

## PHI AND SECRETS

This machine is used for healthcare work with PHI.

- Never commit secrets, tokens, `.env` files, AWS credentials or PHI. Scripts
  read credentials from the environment or AWS SSO (see `dsql-token`).
- Skills and docs that capture output (handoffs, diagrams, debugging traces)
  use synthetic or de-identified data, never real patient or customer records.
- The Obsidian plugin pushes `~/vaults` to GitHub after each save
  (`.config/nvim/plugin/obsidian.lua`): keep PHI out of the vaults.

## ANTI-PATTERNS

- Editing `~/.config/*` copies instead of the files here (check that the path is a link first)
- Making links by hand for stowed files; run `stow .` instead
- Absolute symlinks in the repo (Stow refuses them)
- Repo-only files at the root without a `.stow-local-ignore` entry (`~/CLAUDE.md` would load into every project)
- Committing `.zshrc` installer blocks (conda, Postman) without asking
- A second copy of a skill under `~/.claude/skills` instead of a link
- Rex app settings in Lua

## KEY CONFIGS

| Tool | Entry | Notes |
|------|-------|-------|
| Zsh | `.zshrc` | zinit plugins, Starship, fzf, `~/.local/bin` and pnpm on PATH |
| Neovim | `.config/nvim/init.lua` | vim.pack, blink.cmp, Mason, fzf-lua, Catppuccin Mocha |
| Rex | `.config/rex/init.lua` -> `brix/` | Prefix `ctrl+;`, resize mode, ctrl+h/j/k/l pane focus, Catppuccin Macchiato theme |
| Ghostty | `.config/ghostty/config` | JetBrains Mono Light, Catppuccin Mocha, cursor shaders |

## UNIQUE STYLES

- Leader: space
- nvim: `jj` exits insert mode; ctrl+h/j/k/l move between splits
- Rex: ctrl+; then a key (`s` sessions, `c` new tab, `/` split right, `enter` split down, `x` close, `shift+r` resize mode)
- Theme: Catppuccin (Mocha in nvim and Ghostty, Macchiato in Rex)

## NOTES

- `~/.local/bin` is a Stow link to `.local/bin`, so tools installed there (claude,
  uv, postman, cursor-agent) land in the repo folder; `.local/bin/*` is
  gitignored and only force-added scripts are tracked
- `README.md` holds the setup commands; `stow` is installed with Homebrew

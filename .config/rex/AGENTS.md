# REX CONFIG

Lua 5.1 config for the Rex multiplexer.
Lives in `~/.dotfiles/.config/rex/` and is symlinked into `~/.config/rex/`
(`init.lua`, `brix/`, `themes/`, `.luarc.json`, `AGENTS.md`; one symlink each, like the
Herdr and Ghostty configs). `init.lua` only bootstraps; everything lives in `brix/`.

## STRUCTURE

```
rex/
├── init.lua                  # require("brix") only
├── brix/
│   ├── init.lua              # ordered requires (actions before keymaps)
│   ├── keymaps.lua           # every C-; prefix bind
│   ├── close_pane_or_tab.lua # last pane closes the tab
│   ├── resize_mode.lua       # resize/* mode binds
│   ├── smart_splits.lua      # ctrl+h/j/k/l, Neovim-aware (needs smart-splits.nvim + Rex backend)
│   └── import_theme.lua      # import_catppuccin_macchiato action
├── themes/                   # Catppuccin Macchiato theme for the app
├── .luarc.json               # lua-language-server: Lua 5.1, `rex` global
└── .gitignore                # ssh_config, terminfo-hosts (written by `rex terminfo setup`)
```

A new file inside `brix/` needs no new symlink. A new top-level file or folder
does: `ln -s ../../.dotfiles/.config/rex/<name> ~/.config/rex/<name>`.

## REFERENCE

- Full Lua reference: https://www.superlogical.com/rex/docs/reference/lua
- Docs index: https://www.superlogical.com/rex/docs/llms.txt
- Local CLI: `rex keymap` (resolved binds + source file:line),
  `rex client ls && rex -C <label> actions` (bindable actions),
  `rex api list` / `rex api describe <method>` (Lua `rex.session.*` calls).
- `rex` on PATH may not be Rex's own binary. When in doubt use
  `"$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/<n>/Rex Server.app/Contents/MacOS/rex"`.

## CONVENTIONS

- `require` resolves from this folder: `require("brix.keymaps")` loads
  `brix/keymaps.lua`, and `require("brix")` loads `brix/init.lua`.
- Custom actions are defined in their own file; `keymaps.lua` binds them by name.
  Require them before `keymaps.lua`.
- Prefix is `ctrl+;>` (`local P` in `keymaps.lua`), the same prefix Herdr used.
- Keys are written unshifted as a US key cap reads: `(` is `shift+9`, `?` is `shift+/`.
- A key either runs an action or starts a sequence, never both. Keep
  `ctrl+;>ctrl+;` sending a literal ctrl+; to the terminal.
- Mode bindings name an action, never a Lua function.

## AFTER EDITING

Rex does not watch these files:

```bash
rex config check && rex config reload && rex keymap
```

`config check` must print no error or warning lines, and `rex keymap --json`
must show an empty `diagnostics` list.

## ANTI-PATTERNS

- Putting config back into the root `init.lua`
- Binding a custom action before its file is required
- App settings (fonts, theme, cursor, padding, tabs) in Lua: `rex.set` only
  covers resume rules. Set them in Rex's Settings window (cmd+,)
- Binding macOS system shortcuts (cmd+q, cmd+h, cmd+m, cmd+tab, cmd+space,
  shift+cmd+3/4/5, ctrl+cmd+q)

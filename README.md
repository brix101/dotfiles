# dotfiles

Clone to `~/.dotfiles`, then symlink each config into place.

## Symlinks

```sh
# Ghostty
ln -s ../.dotfiles/.config/ghostty ~/.config/ghostty

# Rex (see .config/rex/AGENTS.md)
mkdir -p ~/.config/rex
for n in init.lua brix themes .luarc.json AGENTS.md; do
  ln -s "../../.dotfiles/.config/rex/$n" ~/.config/rex/$n
done

# Agent skills (agents that read ~/.agents/skills, such as Codex)
ln -s .dotfiles/.agents ~/.agents
```

## Claude Code skills

Claude Code reads skills from `~/.claude/skills`, not `~/.agents`, so link each
skill in `.agents/skills` there too. `rex` is skipped because `rex skill setup`
installs its own copy in `~/.claude/skills/rex`.

```sh
mkdir -p ~/.claude/skills
for s in ~/.dotfiles/.agents/skills/*; do
  n=$(basename "$s")
  [ "$n" = rex ] || ln -s "../../.dotfiles/.agents/skills/$n" ~/.claude/skills/$n
done
```

Run it again after adding a skill to `.agents/skills`; it reports "File exists"
for the skills already linked and links the new ones.

# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/): the repo mirrors
`~`, and Stow links each file or folder into place.

## Setup

```sh
brew install stow
git clone git@github.com:brix101/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
stow .
```

`stow .` links everything except what `.stow-local-ignore` lists (the git
files, `README.md`, `AGENTS.md` and `CLAUDE.md`). Preview with `stow -n -v .`.
After adding a file to the repo, run `stow .` again. If a real file is already
in the way, Stow stops and names it: move it into the repo, then run `stow .`.

## Claude Code skills

Stow links `~/.agents`, which agents such as Codex read. Claude Code reads
skills from `~/.claude/skills` instead, so link each skill there too. `rex` is
skipped because `rex skill setup` installs its own copy in `~/.claude/skills/rex`.

```sh
mkdir -p ~/.claude/skills
for s in ~/.dotfiles/.agents/skills/*; do
  n=$(basename "$s")
  [ "$n" = rex ] || ln -s "../../.dotfiles/.agents/skills/$n" ~/.claude/skills/$n
done
```

Run it again after adding a skill to `.agents/skills`; it reports "File exists"
for the skills already linked and links the new ones.

## Claude Code settings

Claude Code rewrites `~/.claude/settings.json` itself, so it isn't stowed.
`.claude/settings.base.json` holds the personal settings (model, theme, status
line, plugins, Rex hook). On a new machine, copy it into place, then add any
work-specific settings by hand:

```sh
cp ~/.dotfiles/.claude/settings.base.json ~/.claude/settings.json
```

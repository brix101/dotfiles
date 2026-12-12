#!/usr/bin/env bash
# Install everything these dotfiles need on a Mac, then link them with stow.
# Safe to run again: anything already installed is skipped.
# The list it follows is INSTALL.txt.
#
#   ./install.sh             install
#   ./install.sh --dry-run   print what would run, change nothing
#   ./install.sh --laravel   also install php + composer

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
WITH_LARAVEL=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --laravel) WITH_LARAVEL=1 ;;
    -h | --help)
      sed -n '2,9p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

BREW_FORMULAE=(
  stow git fzf zoxide ripgrep fd lazygit jq
  neovim tree-sitter-cli
  node nvm pnpm go libpq
  awscli gh glab
)
BREW_CASKS=(ghostty font-jetbrains-mono docker-desktop)
RUST_COMPONENTS=(rust-analyzer clippy rustfmt)

step() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '\033[1;33m    ! %s\033[0m\n' "$*"; }
has() { command -v "$1" >/dev/null 2>&1; }

# Run a command, or only print it in dry-run mode.
run() {
  if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

# Same, for commands that need a shell (pipes, curl | sh).
run_sh() {
  if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] %s\n' "$1"
  else
    bash -c "$1"
  fi
}

if [ "$(uname -s)" != Darwin ]; then
  echo "This script is for macOS." >&2
  exit 1
fi

# --- 1. Xcode Command Line Tools ---------------------------------------------
step "Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
  info "already installed"
else
  run xcode-select --install
  if [ "$DRY_RUN" = 0 ]; then
    info "Finish the installer window; waiting for it..."
    until xcode-select -p >/dev/null 2>&1; do sleep 5; done
  fi
fi

# --- 2. Homebrew -------------------------------------------------------------
step "Homebrew"
if has brew; then
  info "already installed"
else
  run_sh 'NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
fi
# Put brew on PATH for the rest of this script (fresh install on Apple Silicon).
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  [ -x "$b" ] && eval "$("$b" shellenv)" && break
done

# --- 3. Brew packages --------------------------------------------------------
step "Brew formulae"
if has brew; then
  installed_formulae="$(brew list --formula -1 2>/dev/null || true)"
  for f in "${BREW_FORMULAE[@]}"; do
    # The command each formula provides, to skip tools installed some other way.
    case "$f" in
      awscli) bin=aws ;;
      ripgrep) bin=rg ;;
      neovim) bin=nvim ;;
      tree-sitter-cli) bin=tree-sitter ;;
      node) bin=node ;;
      libpq) bin=psql ;;
      nvm) bin="" ;;
      *) bin="$f" ;;
    esac
    if grep -qx "$f" <<<"$installed_formulae"; then
      info "$f: already installed"
    elif [ -n "$bin" ] && has "$bin"; then
      info "$f: $bin already on PATH ($(command -v "$bin"))"
    else
      run brew install "$f"
    fi
  done
  if [ "$WITH_LARAVEL" = 1 ]; then
    for f in php composer; do
      grep -qx "$f" <<<"$installed_formulae" && info "$f: already installed" || run brew install "$f"
    done
  fi

  step "Brew casks"
  installed_casks="$(brew list --cask -1 2>/dev/null || true)"
  for c in "${BREW_CASKS[@]}"; do
    if grep -qx "$c" <<<"$installed_casks"; then
      info "$c: already installed"
    elif [ "$c" = docker-desktop ] && [ -d /Applications/Docker.app ]; then
      info "$c: Docker.app already present"
    elif [ "$c" = ghostty ] && [ -d /Applications/Ghostty.app ]; then
      info "$c: Ghostty.app already present"
    else
      run brew install --cask "$c"
    fi
  done
else
  warn "brew not found (dry run on a fresh machine?); skipping packages"
fi

# --- 4. Rust (rustup, not brew rust) -----------------------------------------
step "Rust"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
if has rustup; then
  info "rustup already installed"
else
  run_sh 'curl --proto "=https" --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path'
  [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
fi
if has rustup; then
  run rustup component add "${RUST_COMPONENTS[@]}"
fi

# --- 5. uv (Python) ----------------------------------------------------------
step "uv"
if has uv; then
  info "already installed"
else
  run_sh 'curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh'
fi

# --- 6. Claude Code ----------------------------------------------------------
step "Claude Code"
if has claude || [ -x "$HOME/.local/bin/claude" ]; then
  info "already installed"
else
  run_sh 'curl -fsSL https://claude.ai/install.sh | bash'
fi

# --- 7. Link the dotfiles ----------------------------------------------------
step "stow ."
if has stow; then
  if stow -n -d "$DOTFILES" -t "$HOME" . 2>/tmp/stow-check.$$; then
    run stow -d "$DOTFILES" -t "$HOME" .
  else
    warn "stow found files in the way; move them into the repo, then run 'stow .':"
    sed 's/^/      /' /tmp/stow-check.$$
  fi
  rm -f /tmp/stow-check.$$
else
  warn "stow not installed; skipping"
fi

# --- 8. Claude Code settings and skills --------------------------------------
step "Claude Code settings and skills"
if [ -f "$HOME/.claude/settings.json" ]; then
  info "~/.claude/settings.json exists; leaving it alone"
else
  run mkdir -p "$HOME/.claude"
  run cp "$DOTFILES/.claude/settings.base.json" "$HOME/.claude/settings.json"
fi

run mkdir -p "$HOME/.claude/skills"
for s in "$DOTFILES"/.agents/skills/*; do
  n="$(basename "$s")"
  [ "$n" = rex ] && continue
  if [ -e "$HOME/.claude/skills/$n" ] || [ -L "$HOME/.claude/skills/$n" ]; then
    info "skill $n: already linked"
  else
    run ln -s "../../.dotfiles/.agents/skills/$n" "$HOME/.claude/skills/$n"
  fi
done

if has rex; then
  if [ -e "$HOME/.claude/skills/rex" ]; then
    info "rex skill: already installed"
  else
    run rex skill setup
  fi
fi

# --- 9. What's left by hand --------------------------------------------------
step "Left to do by hand"
has rex || warn "Install the Rex app, then run: rex skill setup"
[ -f "$HOME/.vite-plus/env" ] || warn "Install Vite+ (https://viteplus.dev); .zshrc sources ~/.vite-plus/env"
[ -f "$HOME/.config/laravel-cli/env.sh" ] || warn "Install the Laravel CLI; .zshrc sources ~/.config/laravel-cli/env.sh"
if grep -q '^# eval "$(zoxide init' "$HOME/.zshrc" 2>/dev/null; then
  warn "zoxide is off in .zshrc; to use it, uncomment: eval \"\$(zoxide init --cmd cd zsh)\""
fi
info "Open nvim once: lazy.nvim and Mason install plugins, LSPs and formatters."
info "Then run :checkhealth and :Mason to check for failures."
info "Run 'p10k configure' if ~/.p10k.zsh is missing."
info "Restart your shell (exec zsh)."

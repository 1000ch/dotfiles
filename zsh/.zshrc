# Source "$1" only if it is a regular file; silently skip missing paths and directories
source_if_exists() {
  if [ -f "$1" -a -r "$1" ]; then
    source "$1" "$2"
  elif [ -f "$1" ]; then
    # -r checks whether "$1" is readable or not
    echo "$1 is ignored because it's not readable"
  fi
}

# Enable starship
eval "$(starship init zsh)"

# Enable prompt to customize themes
autoload -Uz promptinit; promptinit

# Install missing modules and update $ZIM_HOME/init.zsh if missing or outdated.
if [[ ! $ZIM_HOME/init.zsh -nt $ZIM_CONFIG_FILE ]]; then
  source_if_exists "$HOMEBREW_PREFIX/opt/zimfw/share/zimfw.zsh" init
fi

# Make zsh-completions visible to compinit, which only scans fpath once.
# The other modules are initialized at the end because they wrap existing widgets
typeset -U fpath
fpath=("$ZIM_HOME/modules/zsh-completions/src" $fpath)

# Enable auto completion
autoload -Uz compinit
if [[ -d /opt/homebrew && ! -O /opt/homebrew ]]; then
  compinit -u
else
  compinit
fi

# Enable gcloud completion
[ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ] && source "$HOME/google-cloud-sdk/completion.zsh.inc"

# Enable colors
autoload -Uz colors; colors

# Export LS_COLORS
eval "$(gdircolors)"

# Apply LS_COLORS styles if defined
if [ -n "$LS_COLORS" ]; then
  zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
fi

# Load custom aliases/functions
source_if_exists "$DOTREPO/zsh/extra.zsh"

# Load several dotfiles if exists
for file in $HOME/.{local,variables}; do
  source_if_exists "$file"
done

# Initialize zim modules.
source_if_exists "$ZIM_HOME/init.zsh"

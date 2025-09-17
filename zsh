# Solarized Zsh Prompt Configuration
# Add this to your ~/.zshrc file

# Load version control information
autoload -Uz vcs_info
precmd() { vcs_info }

# Format the vcs_info_msg_0_ variable
zstyle ':vcs_info:git:*' formats '%b'

# Enable command substitution in the prompt (IMPORTANT)
setopt PROMPT_SUBST

# Enable 256 color support
autoload -U colors && colors

# ============================================================================
# SOLARIZED COLOR DEFINITIONS
# ============================================================================
# Based on Ethan Schoonover's Solarized color scheme
# http://ethanschoonover.com/solarized

# Solarized colors using 256-color terminal codes
typeset -A sol
sol[base03]="234"   # #002b36 - darkest background
sol[base02]="235"   # #073642 - background highlights
sol[base01]="240"   # #586e75 - comments / secondary content
sol[base00]="241"   # #657b83 - body text / default code / primary content
sol[base0]="244"    # #839496 - body text / default code / primary content
sol[base1]="245"    # #93a1a1 - comments / secondary content
sol[base2]="254"    # #eee8d5 - background highlights
sol[base3]="230"    # #fdf6e3 - lightest background
sol[yellow]="136"   # #b58900
sol[orange]="166"   # #cb4b16
sol[red]="160"      # #dc322f
sol[magenta]="125"  # #d33682
sol[violet]="61"    # #6c71c4
sol[blue]="33"      # #268bd2
sol[cyan]="37"      # #2aa198
sol[green]="64"     # #859900

# Helper function to use Solarized colors
sol_color() {
    echo "%F{${sol[$1]}}"
}

# Helper function to use bold Solarized colors
sol_color_bold() {
    echo "%B%F{${sol[$1]}}"
}

# Reset color
rst="%f%b"

# ============================================================================
# CUSTOMIZABLE COLOR SCHEME
# ============================================================================
# Edit these variables to customize your prompt colors using Solarized palette

# Choose your color scheme: 'dark' or 'light'
SOLARIZED_SCHEME="dark"

if [[ "$SOLARIZED_SCHEME" == "dark" ]]; then
    # Dark scheme colors (now bold)
    PROMPT_USER_COLOR="$(sol_color_bold cyan)"           # Username color
    PROMPT_HOST_COLOR="$(sol_color_bold yellow)"         # Hostname color  
    PROMPT_PATH_COLOR="$(sol_color_bold green)"          # Directory path color
    PROMPT_GIT_CLEAN_COLOR="$(sol_color_bold green)"     # Clean git branch color
    PROMPT_GIT_DIRTY_COLOR="$(sol_color_bold red)"       # Dirty git branch color
    PROMPT_GIT_STATUS_COLOR="$(sol_color_bold red)"      # Git status indicators color
    PROMPT_SYMBOL_COLOR="$(sol_color_bold base0)"        # Prompt symbol color
    PROMPT_TIME_COLOR="$(sol_color_bold base01)"         # Time color (right prompt)
else
    # Light scheme colors (now bold)
    PROMPT_USER_COLOR="$(sol_color_bold cyan)"
    PROMPT_HOST_COLOR="$(sol_color_bold orange)" 
    PROMPT_PATH_COLOR="$(sol_color_bold green)"
    PROMPT_GIT_CLEAN_COLOR="$(sol_color_bold green)"
    PROMPT_GIT_DIRTY_COLOR="$(sol_color_bold red)"
    PROMPT_GIT_STATUS_COLOR="$(sol_color_bold red)"
    PROMPT_SYMBOL_COLOR="$(sol_color_bold base00)"
    PROMPT_TIME_COLOR="$(sol_color_bold base01)"
fi

# ============================================================================
# ADVANCED COLOR CUSTOMIZATION
# ============================================================================
# Uncomment and modify these to override individual elements:

# PROMPT_USER_COLOR="$(sol_color_bold blue)"           # Try: blue, cyan, magenta, violet
# PROMPT_HOST_COLOR="$(sol_color_bold orange)"         # Try: yellow, orange, red
# PROMPT_PATH_COLOR="$(sol_color_bold green)"          # Try: green, blue, cyan
# PROMPT_GIT_CLEAN_COLOR="$(sol_color_bold green)"     # Clean branches
# PROMPT_GIT_DIRTY_COLOR="$(sol_color_bold red)"       # Dirty branches
# PROMPT_GIT_STATUS_COLOR="$(sol_color_bold orange)"   # Status indicators
# PROMPT_SYMBOL_COLOR="$(sol_color_bold base0)"        # $ symbol
# PROMPT_TIME_COLOR="$(sol_color_bold base01)"         # Right-side time

# Available Solarized colors:
# base03, base02, base01, base00, base0, base1, base2, base3
# yellow, orange, red, magenta, violet, blue, cyan, green

# ============================================================================
# GIT STATUS FUNCTION
# ============================================================================
git_prompt_info() {
    local git_status=""
    local git_branch=""
    
    if git rev-parse --git-dir > /dev/null 2>&1; then
        git_branch=$(git branch --show-current 2>/dev/null)
        
        # Check for uncommitted changes in the index
        if ! git diff --quiet --ignore-submodules --cached; then
            git_status="${git_status}+"
        fi
        
        # Check for unstaged changes
        if ! git diff-files --quiet --ignore-submodules --; then
            git_status="${git_status}!"
        fi
        
        # Check for untracked files
        if [ -n "$(git ls-files --others --exclude-standard)" ]; then
            git_status="${git_status}?"
        fi
        
        # Check for stashed files
        if git rev-parse --verify refs/stash >/dev/null 2>&1; then
            git_status="${git_status}$"
        fi
        
        # Check if branch is ahead/behind
        local ahead_behind=$(git rev-list --left-right --count HEAD...@{upstream} 2>/dev/null)
        if [ -n "$ahead_behind" ]; then
            local ahead=$(echo $ahead_behind | cut -f1)
            local behind=$(echo $ahead_behind | cut -f2)
            if [ "$ahead" -gt 0 ]; then
                git_status="${git_status}↑"
            fi
            if [ "$behind" -gt 0 ]; then
                git_status="${git_status}↓"
            fi
        fi
        
        # Color the branch based on status
        if [ -n "$git_status" ]; then
            echo " on ${PROMPT_GIT_DIRTY_COLOR}${git_branch}${rst}${PROMPT_GIT_STATUS_COLOR}[${git_status}]${rst}"
        else
            echo " on ${PROMPT_GIT_CLEAN_COLOR}${git_branch}${rst}"
        fi
    fi
}

# ============================================================================
# PROMPT CONFIGURATION
# ============================================================================

# Main prompt (with newline before prompt)
PROMPT='
${PROMPT_USER_COLOR}%n${rst} at ${PROMPT_HOST_COLOR}%m${rst} in ${PROMPT_PATH_COLOR}%~${rst}$(git_prompt_info)
${PROMPT_SYMBOL_COLOR}$ ${rst}'

# Right prompt (shows time)
RPROMPT='${PROMPT_TIME_COLOR}%T${rst}'

# ============================================================================
# ADDITIONAL CUSTOMIZATION OPTIONS
# ============================================================================

# Uncomment to use a single-line prompt instead (with newline before):
# PROMPT='
# ${PROMPT_USER_COLOR}%n${rst} at ${PROMPT_HOST_COLOR}%m${rst} in ${PROMPT_PATH_COLOR}%~${rst}$(git_prompt_info) ${PROMPT_SYMBOL_COLOR}$ ${rst}'

# Uncomment to remove the right-side time display:
# RPROMPT=''

# Uncomment to show full hostname instead of short hostname:
# Replace %m with %M in the PROMPT definition above

# Uncomment to show username only (no hostname, with newline before):
# PROMPT='
# ${PROMPT_USER_COLOR}%n${rst} in ${PROMPT_PATH_COLOR}%~${rst}$(git_prompt_info)
# ${PROMPT_SYMBOL_COLOR}$ ${rst}'

# Git status legend:
# + = staged changes
# ! = unstaged changes  
# ? = untracked files
# $ = stashed changes
# ↑ = ahead of remote
# ↓ = behind remote

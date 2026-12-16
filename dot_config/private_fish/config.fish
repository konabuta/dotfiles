# copy from https://github.com/craftzdog/dotfiles/blob/master/dot_config/fish/config.fish

set -gx LANG 'en_US.UTF-8'
set fish_greeting ""

set -gx XDG_CONFIG_HOME $HOME/.config

# theme
set -g theme_color_scheme terminal-dark
set -g fish_prompt_pwd_dir_length 1
set -g theme_display_user yes
set -g theme_hide_hostname no
set -g theme_hostname always

# aliases
alias ls "ls -p -G"
alias la "ls -A"
alias ll "ls -l"
alias lla "ll -A"
alias g git
alias claude-yolo "claude --dangerously-skip-permissions"
alias pn pnpm
alias cz chezmoi
command -qv nvim && alias vim nvim

set -gx EDITOR nvim

set -gx PATH bin $PATH
set -gx PATH ~/bin $PATH
set -gx PATH ~/.local/bin $PATH

# NodeJS
set -gx PATH node_modules/.bin $PATH

# Go
set -g GOPATH $HOME/go
set -gx PATH $GOPATH/bin $PATH

# Rust
set -gx PATH $HOME/.cargo/bin $PATH

set -l ROOT_PATH (dirname (status --current-filename))

# OS 別の設定は、このリポジトリで管理しているものだけ読み込む。
set -l OS_CONFIG
switch (uname)
    case Darwin
        set OS_CONFIG $ROOT_PATH/config-mac.fish
    case Linux
        set OS_CONFIG $ROOT_PATH/config-linux.fish
    case '*'
        set OS_CONFIG $ROOT_PATH/config-windows.fish
end
if test -f $OS_CONFIG
    source $OS_CONFIG
end

set LOCAL_CONFIG $ROOT_PATH/config-local.fish
if test -f $LOCAL_CONFIG
    source $LOCAL_CONFIG
end

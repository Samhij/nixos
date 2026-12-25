function fish_greeting
end

if status is-interactive
    abbr -a cl clear
end

fish_add_path "~/.cargo/bin"

starship init fish | source
direnv hook fish | source

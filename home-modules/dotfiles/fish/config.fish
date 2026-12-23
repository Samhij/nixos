function fish_greeting
end

if status is-interactive
    abbr -a cl clear
end

starship init fish | source
direnv hook fish | source

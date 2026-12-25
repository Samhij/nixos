function fish_greeting
end

if status is-interactive
  abbr -a cl clear
  set -U fish_user_paths /home/sam/.cargo/bin
end


starship init fish | source
direnv hook fish | source

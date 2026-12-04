function mkcd
    mkdir -p -- "$argv[1]"; and builtin cd -- "$argv[1]"
end

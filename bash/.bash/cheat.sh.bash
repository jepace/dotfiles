# Completion for cht.sh: topic names from cheat.sh/:list, cached for a week
# so a TAB doesn't go to the network (or hang when offline).
_cht_complete()
{
    local line=${COMP_LINE:0:COMP_POINT}
    local cur=${line##*[[:space:]]}
    local words
    read -ra words <<< "$line"
    [[ $line == *[[:space:]] ]] && words+=("")
    COMPREPLY=()
    (( ${#words[@]} == 2 )) || return 0

    local cache=${XDG_CACHE_HOME:-$HOME/.cache}/cht.sh.list
    if [[ ! -s $cache || -n $(find "$cache" -mtime +7 2>/dev/null) ]]; then
        mkdir -p "${cache%/*}"
        # curl, or fetch(1) on FreeBSD where curl isn't in base
        { curl -fsm 5 cheat.sh/:list 2>/dev/null ||
          fetch -qo - -T 5 https://cheat.sh/:list 2>/dev/null; } > "$cache.tmp" &&
            [[ -s $cache.tmp ]] && mv "$cache.tmp" "$cache"
        rm -f "$cache.tmp"
    fi
    [[ -s $cache ]] || return 0

    mapfile -t COMPREPLY < <(compgen -W "$(< "$cache")" -- "$cur")
    # ':' splits words for bash, so strip what's before the last one
    if [[ $cur == *:* && $COMP_WORDBREAKS == *:* ]]; then
        local pre=${cur%"${cur##*:}"}
        COMPREPLY=("${COMPREPLY[@]#"$pre"}")
    fi
    return 0
}
complete -F _cht_complete cht.sh

# Skyrim prompt for bash. Sourced from ~/.bashrc.
#   ╭─◆ girdap ── ~/Masaüstü ── ⎇ main
#   ╰─❯
# The diamond turns red when the last command failed.

[ -f /usr/share/git-core/contrib/completion/git-prompt.sh ] && . /usr/share/git-core/contrib/completion/git-prompt.sh

__skyrim_prompt() {
    local st=$?
    local silver='\[\e[38;2;185;199;214m\]' dim='\[\e[38;2;110;124;140m\]' txt='\[\e[38;2;229;224;213m\]'
    local teal='\[\e[38;2;127;178;181m\]' gold='\[\e[38;2;201;174;122m\]' red='\[\e[38;2;208;110;110m\]' r='\[\e[0m\]'
    local mark="${silver}◆"
    [ $st -ne 0 ] && mark="${red}◆"
    local git=""
    if declare -F __git_ps1 >/dev/null; then
        local b; b=$(__git_ps1 '%s')
        [ -n "$b" ] && git=" ${dim}──${r} ${gold} ${b}"
    fi
    local venv=""
    [ -n "$VIRTUAL_ENV" ] && venv=" ${dim}──${r} ${teal} ${VIRTUAL_ENV##*/}"
    PS1="\n${dim}╭─${mark}${r} ${txt}\u${r} ${dim}──${r} ${teal}\w${r}${git}${venv}${r}\n${dim}╰─${silver}❯${r} "
}
PROMPT_COMMAND="__skyrim_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# Greeting card (quote, word of power, date, weather), once per new Konsole tab (not in scripts or other terminals)
if [[ $- == *i* && -n "$KONSOLE_VERSION" && -z "$SKYRIM_GREETED" ]]; then
    export SKYRIM_GREETED=1
    bash ~/.config/skyrim-rice/greet.sh
fi

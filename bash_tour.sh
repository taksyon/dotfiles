#!/usr/bin/env bash

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  bash_tour.sh — a runnable tour of (nearly) all of Bash's syntax
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  Usage:
#     ./bash_tour.sh                 # run every section
#     ./bash_tour.sh -s arrays       # run one section
#     ./bash_tour.sh -l              # list the sections
#     ./bash_tour.sh -v -s loops     # -v turns on `set -x` tracing
#
#  Read it top to bottom: every section is a function that prints what it
#  demonstrates. Comments explain the *why*; the output shows the *what*.
#  Requires Bash 4.4+ (a few extras need 5.x and are guarded).
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

# ━━━━ Shell options ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# set -u          : using an unset variable is an error (catches typos)
# set -o pipefail : a pipeline fails if ANY command in it fails, not just the last
# set -e          : exit on any failing command. Deliberately NOT turned on
#                   globally here because it has many surprising edge cases
#                   (see section `errors` for a demo inside a subshell).
# shellcheck disable=SC2016
set -uo pipefail
# extglob patterns like !(*.txt) are checked when bash PARSES the code, so this
# must be enabled up here, before any function that uses them is defined.
shopt -s extglob

# Small helper used everywhere: prints a section banner.
# `$*` joins all arguments with the first char of IFS (a space by default).
header() {
    printf '\n\033[1;36m==== %s ====\033[0m\n' "$*"
}
# Prints a dim "label: value" line.
show() {
    printf '  %-28s -> %s\n' "$1" "$2"
}


# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. COMMENTS, COMMANDS, AND BASIC STRUCTURE (sec means section)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_basics() {
    header "1. Basics: commands, ;, &&, ||, grouping"

    echo "one"; echo "two"            # ; runs commands sequentially
    true && echo "&& runs if the left side SUCCEEDED (exit 0)"
    false || echo "|| runs if the left side FAILED (non-zero exit)"

    # A line can be continued with a trailing backslash
    echo "this line is" \
         "continued"

    # : is the "null command" — does nothing, always succeeds. Handy as a
    # placeholder or to trigger expansions for their side effects.
    : "this text is ignored"

    # Exit status of the last command lives in $?
    ls /definitely/not/here 2>/dev/null
    show 'exit status of failed ls' "$?"

    # ! negates an exit status
    if ! false; then echo "! false is true"; fi

    # Multi-line comment trick: a heredoc fed to the null command
    : <<'COMMENT'
    Nothing in here runs. It's a common way to comment out a block.
COMMENT
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. VARIABLES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_variables() {
    header "2. Variables"

    name="Ada"                      # NO spaces around = (name = "Ada" is a command!)
    greeting="Hello, $name"         # double quotes expand variables
    literal='Hello, $name'          # single quotes are 100% literal
    show 'double-quoted' "$greeting"
    show 'single-quoted' "$literal"
    show 'braces to delimit' "${name}son"   # without braces: $nameson (unset)

    # declare / typeset give variables attributes
    declare -i num=10               # integer: assignments are evaluated as math
    num+=5                          # += on an integer adds
    show 'declare -i, num+=5' "$num"

    str="abc"; str+="def"           # += on a string appends
    show 'string +=' "$str"

    declare -r PI=3.14159           # readonly (same as: readonly PI=...)
    show 'readonly PI' "$PI"
    # PI=3   # would error: "PI: readonly variable"

    declare -l lower="MiXeD"        # -l forces lowercase on assignment
    declare -u upper="MiXeD"        # -u forces uppercase
    show 'declare -l / -u' "$lower / $upper"

    export APP_MODE="demo"          # exported vars are inherited by child processes
    show 'child sees export' "$(bash -c 'echo "$APP_MODE"')"

    # A variable assignment placed before a command applies ONLY to that command
    show 'one-shot env var' "$(LANG=C bash -c 'echo $LANG')"

    unset name                      # remove a variable
    show 'after unset (default)' "${name:-<unset>}"

    # declare -p prints a variable in re-usable form
    show 'declare -p num' "$(declare -p num)"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. QUOTING
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_quoting() {
    header "3. Quoting"

    file="my file.txt"
    # Word splitting: unquoted $file becomes TWO words. Always quote!
    set -- $file;   show 'unquoted -> # of words' "$#"
    set -- "$file"; show 'quoted   -> # of words' "$#"

    show 'escape with \' "\$HOME is not expanded, \"quotes\" kept"
    show "ANSI-C \$'...'" $'tab:[\t] newline-escaped:[\\n] unicode:[λ]'
    show 'single quote inside' 'it'\''s'      # end quote, escaped ', reopen
    show 'mixing styles' "He said: 'hi' and cost was \$5"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. SPECIAL PARAMETERS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_special_params() {
    header "4. Special parameters"
    # Inside a function, positional params refer to the FUNCTION's args.
    inner() {
        show '$0 (script name)' "$0"
        show '$1 $2' "$1 $2"
        show '$# (arg count)' "$#"
        show '"$@" (each arg separately)' "$(printf '[%s]' "$@")"
        show '"$*" (one joined string)' "$(printf '[%s]' "$*")"
        show '${@:2} (args from 2nd on)' "${*:2}"
        show '${!#} (last arg)' "${!#}"
        shift                         # drop $1; everything moves left
        show 'after shift, $1' "$1"
    }
    inner "alpha" "beta gamma" "delta"

    show '$$ (shell PID)' "$$"
    sleep 0.1 &
    show '$! (last background PID)' "$!"
    wait
    show '$- (current shell flags)' "$-"
    echo "last arg of previous cmd" > /dev/null
    show '$_ (last arg of prev cmd)' "$_"
    show 'BASH_VERSION' "$BASH_VERSION"
    show 'RANDOM (0-32767)' "$RANDOM"
    show 'SECONDS since start' "$SECONDS"
    show 'LINENO' "$LINENO"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. PARAMETER EXPANSION  (the Swiss Army knife)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_param_expansion() {
    header "5. Parameter expansion"
    local path="/home/user/docs/report.final.tar.gz"
    local empty=""
    unset -v missing 2>/dev/null; local missing

    # --- defaults ---
    unset missing
    show '${missing:-default}' "${missing:-default}"        # use default, don't assign
    show '${empty:-default}'   "${empty:-default}"          # : means "unset OR empty"
    show '${empty-default}'    "[${empty-default}]"         # no colon: only if UNSET
    show '${path:+alt}'        "${path:+set-and-nonempty}"  # alternate value if set
    : "${assigned:=now_set}"                                # assign default if unset
    show '${assigned:=now_set}' "$assigned"
    # ${var:?message} prints message and aborts if unset/empty:
    ( : "${missing:?is required}" ) 2>&1 | sed 's/^/  (subshell error) /'

    # --- length & substrings ---
    show '${#path} (length)' "${#path}"
    show '${path:6:4} (offset:len)' "${path:6:4}"
    show '${path: -6} (from end)' "${path: -6}"   # space needed before -
    show '${path:(-6):3}' "${path:(-6):3}"

    # --- removing patterns (glob patterns, not regex) ---
    show '${path#*/}  shortest prefix' "${path#*/}"
    show '${path##*/} longest prefix (basename)' "${path##*/}"
    show '${path%.*}  shortest suffix' "${path%.*}"
    show '${path%%.*} longest suffix' "${path%%.*}"
    show '${path%/*}  (dirname)' "${path%/*}"

    # --- search & replace ---
    local s="foo bar foo baz"
    show '${s/foo/X}  first' "${s/foo/X}"
    show '${s//foo/X} all' "${s//foo/X}"
    show '${s/#foo/X} anchored start' "${s/#foo/X}"
    show '${s/%baz/X} anchored end' "${s/%baz/X}"
    show '${s// /}    delete spaces' "${s// /}"

    # --- case modification (bash 4+) ---
    local w="hello World"
    show '${w^}  first upper' "${w^}"
    show '${w^^} all upper' "${w^^}"
    show '${w,,} all lower' "${w,,}"
    show '${w~~} toggle case' "${w~~}"

    # --- indirection & name matching ---
    local target="I am the target"
    local ref="target"
    show '${!ref} (indirect)' "${!ref}"
    local prefix_a=1 prefix_b=2
    show '${!prefix_*} (names)' "${!prefix_*}"

    # --- @ operators (bash 4.4+) ---
    local q="it's \"quoted\""
    show '${q@Q} (shell-quoted)' "${q@Q}"
    local esc='a\tb'
    show '${esc@E} (expand escapes)' "${esc@E}"
    show '${num@A} (assignment form)' "$(num=5; echo "${num@A}")"
    if (( BASH_VERSINFO[0] >= 5 && BASH_VERSINFO[1] >= 1 )) || (( BASH_VERSINFO[0] > 5 )); then
        show '${w@U} (bash 5.1+)' "${w@U}"
    fi
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 6. ARITHMETIC
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_arithmetic() {
    header "6. Arithmetic (integers only)"
    local a=17 b=5
    show '$((a + b))' "$((a + b))"
    show '$((a - b)), $((a * b))' "$((a - b)), $((a * b))"
    show '$((a / b)) int division' "$((a / b))"
    show '$((a % b)) modulo' "$((a % b))"
    show '$((2 ** 10)) power' "$((2 ** 10))"
    show 'variables w/o $ inside' "$(( a*2 + b ))"
    show 'bitwise & | ^ << >> ~' "$((a & b)) $((a | b)) $((a ^ b)) $((1 << 4)) $((a >> 1)) $((~0))"
    show 'comparisons -> 1/0' "$((a > b)) $((a == b))"
    show 'logical && || !' "$((1 && 0)) $((1 || 0)) $((!0))"
    show 'ternary ?:' "$(( a > b ? a : b ))"
    show 'hex 0xff, octal 017' "$((0xff)) $((017))"
    show 'base#num: 2#1011, 36#zz' "$((2#1011)) $((36#zz))"

    # (( )) is a COMMAND: exit status 0 if result non-zero. Used in ifs/loops.
    local i=0
    (( i++ )); (( i += 10 )); (( i *= 2 ))
    show 'i after ++, +=10, *=2' "$i"
    if (( i > 20 )); then echo "  (( i > 20 )) is true"; fi

    let "c = a * 2" "c++"           # let: older form of (( ))
    show 'let c=a*2; c++' "$c"

    # Floating point? Bash can't. Delegate to awk or bc:
    show 'float via awk' "$(awk 'BEGIN { printf "%.4f", 22/7 }')"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 7. ARRAYS (indexed and associative)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_arrays() {
    header "7. Arrays"
    # --- indexed ---
    local -a fruits=("apple" "banana" "cherry pie")
    fruits+=("date")                       # append
    fruits[10]="fig"                       # sparse: gaps are allowed
    show '${fruits[0]}' "${fruits[0]}"
    show '${fruits[-1]} (last)' "${fruits[-1]}"
    show '${#fruits[@]} (count)' "${#fruits[@]}"
    show '${!fruits[@]} (indices)' "${!fruits[*]}"
    show '${fruits[@]:1:2} (slice)' "${fruits[*]:1:2}"
    show '${#fruits[2]} (elem length)' "${#fruits[2]}"
    show '${fruits[@]^} (map upper)' "${fruits[*]^}"
    show '${fruits[@]/a/A} (map repl)' "${fruits[*]/a/A}"

    echo "  iterate with \"\${arr[@]}\" (quotes keep 'cherry pie' whole):"
    for f in "${fruits[@]}"; do printf '    - %s\n' "$f"; done

    unset 'fruits[1]'                      # remove one element (index 1 now gone)
    show 'after unset [1], indices' "${!fruits[*]}"

    # Copy & re-index, join, split
    local -a copy=("${fruits[@]}")
    show 'copied (re-indexed)' "${!copy[*]}"
    local IFS=','; show 'join with IFS=,' "${copy[*]}"; unset IFS
    local csv="x,y,z"
    IFS=',' read -r -a parts <<< "$csv"
    show 'split "x,y,z"' "${#parts[@]} parts: ${parts[*]}"

    # mapfile / readarray: lines -> array
    mapfile -t lines < <(printf 'line1\nline2\nline3\n')
    show 'mapfile -t lines' "${lines[1]} (of ${#lines[@]})"

    # --- associative (must declare -A) ---
    local -A capital=([France]="Paris" [Japan]="Tokyo")
    capital[Peru]="Lima"
    show '${capital[Japan]}' "${capital[Japan]}"
    show 'keys ${!capital[@]}' "$(printf '%s ' "${!capital[@]}" | tr ' ' '\n' | sort | tr '\n' ' ')"
    for country in "${!capital[@]}"; do :; done   # iterate keys (order is NOT guaranteed)
    [[ -v capital[Peru] ]] && echo "  [[ -v capital[Peru] ]] -> key exists"
    [[ -v capital[Mars] ]] || echo "  [[ -v capital[Mars] ]] -> key missing"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 8. CONDITIONALS: if, test, [ ], [[ ]]
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_conditionals() {
    header "8. Conditionals"
    local n=42 s="hello" tmp
    tmp=$(mktemp)

    # if / elif / else / fi   — any COMMAND can be the condition (exit 0 = true)
    if (( n < 10 )); then echo "  small"
    elif (( n < 100 )); then echo "  medium ($n)"
    else echo "  large"
    fi

    # [ ] is the `test` builtin (POSIX). Spaces inside brackets are REQUIRED.
    [ "$n" -eq 42 ] && echo "  [ \$n -eq 42 ]  numeric: -eq -ne -lt -le -gt -ge"
    test "$s" = "hello" && echo "  test \$s = hello  (same thing as [ ])"

    # [[ ]] is Bash's improved test: no word splitting, supports &&, ||, patterns, regex
    [[ $s == h* ]] && echo "  [[ \$s == h* ]]  glob pattern match"
    [[ $s != *z* && ${#s} -gt 3 ]] && echo "  [[ a && b ]] combined"
    [[ "abc" < "abd" ]] && echo "  [[ a < b ]] lexicographic string compare"

    # Regex with =~ ; capture groups land in BASH_REMATCH
    local date="2026-11-20"
    local re='^([0-9]{4})-([0-9]{2})-([0-9]{2})$'   # keep regex in a var (unquoted on use)
    if [[ $date =~ $re ]]; then
        show 'regex match whole' "${BASH_REMATCH[0]}"
        show 'year / month / day' "${BASH_REMATCH[1]} / ${BASH_REMATCH[2]} / ${BASH_REMATCH[3]}"
    fi

    # String tests
    [[ -z "" ]]  && echo "  -z  : string is empty"
    [[ -n "$s" ]] && echo "  -n  : string is non-empty"
    [[ -v n ]]   && echo "  -v  : variable is set"

    # File tests
    [[ -e $tmp ]] && echo "  -e  : exists"
    [[ -f $tmp ]] && echo "  -f  : regular file"
    [[ -d /tmp ]] && echo "  -d  : directory"
    [[ -r $tmp && -w $tmp ]] && echo "  -r -w : readable & writable"
    [[ -s $tmp ]] || echo "  -s  : (false) file is empty"
    [[ -x /bin/sh ]] && echo "  -x  : executable"
    [[ -L /proc/self ]] && echo "  -L  : symlink"
    [[ $tmp -nt /etc/hostname ]] && echo "  -nt : newer than"
    rm -f "$tmp"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 9. CASE STATEMENTS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_case() {
    header "9. case"
    for word in apple Banana 42 hello.txt xyz; do
        case "$word" in
            apple|orange)   echo "  $word: a fruit (| = or)" ;;
            [Bb]anana)      echo "  $word: bracket class" ;;
            [0-9]*)         echo "  $word: starts with a digit" ;;
            *.txt)          echo "  $word: a text file name" ;;
            *)              echo "  $word: default branch (*)" ;;
        esac
    done

    # ;& falls through to the next body; ;;& tests the next patterns too
    echo "  fall-through demo with 'a':"
    case "a" in
        a) echo "    matched a" ;&
        b) echo "    (fell into b via ;&)" ;;&
        *) echo "    (also matched * via ;;&)" ;;
    esac
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 10. LOOPS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_loops() {
    header "10. Loops"

    printf '  for-in list:      '; for x in red green blue; do printf '%s ' "$x"; done; echo
    printf '  brace range:      '; for i in {1..5}; do printf '%s ' "$i"; done; echo
    printf '  range w/ step:    '; for i in {0..20..5}; do printf '%s ' "$i"; done; echo
    printf '  C-style for:      '; for (( i=0; i<5; i++ )); do printf '%s ' "$i"; done; echo
    printf '  seq command:      '; for i in $(seq 3 -1 1); do printf '%s ' "$i"; done; echo

    local n=0
    printf '  while:            '; while (( n < 3 )); do printf '%s ' "$n"; ((n++)); done; echo
    printf '  until:            '; until (( n == 0 )); do printf '%s ' "$n"; ((n--)); done; echo

    printf '  continue (odds):  '
    for i in {1..9}; do (( i % 2 == 0 )) && continue; printf '%s ' "$i"; done; echo

    printf '  break 2 (nested): '
    for i in 1 2 3; do
        for j in a b c; do
            [[ $i$j == 2b ]] && break 2     # exits BOTH loops
            printf '%s ' "$i$j"
        done
    done; echo

    # Reading a file/stream line by line — the canonical, safe form:
    #   IFS=   -> keep leading/trailing whitespace
    #   -r     -> don't treat backslashes as escapes
    echo "  while read loop:"
    while IFS= read -r line; do
        printf '    > %s\n' "$line"
    done <<'EOF'
  indented line
back\slash kept
EOF

    # Reading fields
    echo "  read multiple fields:"
    while IFS=: read -r user _ uid _; do
        printf '    user=%-6s uid=%s\n' "$user" "$uid"
    done < <(printf 'root:x:0:0\nada:x:1000:1000\n')

    # Infinite loop with a manual break
    local k=0
    while true; do (( ++k >= 3 )) && break; done
    show 'while true ... break' "k=$k"

    # select builds a numbered menu (normally interactive; we feed it input)
    echo "  select menu (fed choice '2'):"
    PS3="  pick> "
    select opt in coffee tea water; do
        echo "    you chose: $opt (reply=$REPLY)"
        break
    done <<< "2" 2>&1 | sed 's/^/  /'
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 11. FUNCTIONS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Two equivalent definition styles:
function greet { echo "  Hi, ${1:-stranger}!"; }
add() { echo $(( $1 + $2 )); }          # "return" data by echoing it

sec_functions() {
    header "11. Functions"
    greet "Grace"; greet

    # Capture output with command substitution
    show 'result=$(add 2 3)' "$(add 2 3)"

    # `return` sets the exit status (0-255) — it's for success/failure, not data
    is_even() { (( $1 % 2 == 0 )); }   # status of the last command is returned
    is_even 4 && echo "  is_even 4 -> true"
    is_even 7 || echo "  is_even 7 -> false (return status $?)"

    # local scoping (bash uses DYNAMIC scope: callees see callers' locals)
    local who="outer"
    change() { local who="inner"; show 'inside change()' "$who"; }
    change
    show 'after change()' "$who"

    # Recursion
    fact() { (( $1 <= 1 )) && { echo 1; return; }; echo $(( $1 * $(fact $(( $1 - 1 ))) )); }
    show 'fact 10' "$(fact 10)"

    # Namerefs (declare -n): pass a variable BY REFERENCE — great for arrays
    fill_array() {
        local -n out=$1                 # `out` is now an alias for the caller's var
        out=("x" "y" "z")
    }
    local -a result
    fill_array result
    show 'nameref filled array' "${result[*]}"

    # Introspection
    whoami_fn() { show 'FUNCNAME[0] / caller' "${FUNCNAME[0]} / ${FUNCNAME[1]}"; }
    whoami_fn
    show 'type -t add' "$(type -t add)"
    declare -F add >/dev/null && echo "  declare -F add -> function exists"

    # Default + required arguments pattern
    need() { local name=${1:?"need: name required"} count=${2:-1}; echo "  $name x$count"; }
    need "widget" 3
    ( need ) 2>&1 | sed 's/^/  (error) /'
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 12. COMMAND SUBSTITUTION, SUBSHELLS, GROUPS, PROCESS SUBSTITUTION
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_substitution() {
    header "12. Substitution, subshells, groups"
    show '$(command)' "$(echo "today is $(date +%A)")"   # nests cleanly
    show '`backticks` (old style)' "`echo legacy`"

    local x=1
    ( x=99; echo "  inside ( subshell ): x=$x" )   # child process: changes vanish
    show 'after subshell x' "$x"
    { x=2; echo "  inside { group; }: x=$x"; }      # same shell: changes stick
    show 'after group x' "$x"

    # Groups are useful for redirecting several commands at once
    { echo "first"; echo "second"; } | wc -l | xargs printf '  group piped to wc -l -> %s lines\n'

    # Process substitution: <(cmd) acts like a file containing cmd's output
    echo "  diff <(...) <(...):"
    diff <(printf 'a\nb\nc\n') <(printf 'a\nB\nc\n') | sed 's/^/    /'
    # >(cmd) is a "file" that feeds into cmd
    echo "hello tee" | tee >(tr a-z A-Z | sed 's/^/  via >(): /') >/dev/null
    sleep 0.1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 13. REDIRECTION, HEREDOCS, FILE DESCRIPTORS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_redirection() {
    header "13. Redirection"
    local dir; dir=$(mktemp -d)
    local f="$dir/out.txt"

    echo "line 1" >  "$f"          # > overwrite (create)
    echo "line 2" >> "$f"          # >> append
    show 'wc -l < file' "$(wc -l < "$f")"   # < read stdin from file

    ls /nope 2> "$dir/err.txt"     # 2> redirect stderr
    show 'captured stderr' "$(cut -c1-40 < "$dir/err.txt")"
    ls /nope "$f" > "$dir/both.txt" 2>&1   # 2>&1 : stderr -> wherever stdout goes (ORDER MATTERS)
    ls /nope "$f" &> "$dir/both2.txt"      # &> : bash shorthand for both
    show 'lines with stdout+stderr' "$(wc -l < "$dir/both2.txt")"
    ls /nope 2>/dev/null || echo "  2>/dev/null discards errors"
    echo "  (this line was written to stderr with >&2)" >&2

    # noclobber protects existing files from >; >| overrides it
    set -o noclobber
    { echo "x" > "$f"; } 2>/dev/null || echo "  noclobber blocked > on existing file"
    echo "forced" >| "$f"; set +o noclobber
    show '>| forced overwrite' "$(cat "$f")"

    # Here-document: multi-line stdin. Unquoted delimiter -> expansions happen
    local who="world"
    cat <<EOF
  heredoc: hello $who, 2+2=$((2+2))
EOF
    # Quoted delimiter -> completely literal
    cat <<'EOF'
  quoted heredoc: $who and $((2+2)) stay literal
EOF
    # <<- strips leading TABS (lets you indent heredocs in code)
	cat <<-EOF
	  <<- stripped the leading tab on this line
	EOF

    # Here-string: a single string as stdin
    show 'tr <<< "string"' "$(tr a-z A-Z <<< "here string")"

    # Custom file descriptors with exec
    exec 3> "$dir/fd3.txt"         # open fd 3 for writing
    echo "written via fd 3" >&3
    exec 3>&-                      # close fd 3
    exec 4< "$dir/fd3.txt"         # open fd 4 for reading
    read -r -u 4 fromfd            # read from fd 4
    exec 4<&-
    show 'read -u 4' "$fromfd"

    # {var}> lets bash pick a free fd number for you
    exec {myfd}> "$dir/auto.txt"; echo "auto fd" >&"$myfd"; exec {myfd}>&-
    show 'exec {myfd}> (auto fd)' "$(cat "$dir/auto.txt")"

    rm -rf "$dir"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 14. PIPELINES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_pipelines() {
    header "14. Pipelines"
    show 'cmd | cmd | cmd' "$(printf 'b\na\nc\na\n' | sort | uniq -c | tr -s ' ' | xargs)"

    # PIPESTATUS holds the exit status of each command in the last pipeline
    true | false | true
    show 'PIPESTATUS after t|f|t' "$(echo "${PIPESTATUS[*]}")"
    true | false | true; local ps=("${PIPESTATUS[@]}")
    show 'PIPESTATUS (saved)' "${ps[*]}"
    # with pipefail (set at top), the pipeline's own status is the rightmost failure
    false | true; show 'status w/ pipefail' "$?"

    # |& pipes stderr AND stdout
    show '|& (stderr too)' "$(ls /nope |& head -c 30)"

    # lastpipe: run the last pipeline segment in the current shell
    # (normally `... | while read` runs in a subshell, so variables are lost)
    local count=0
    printf '1\n2\n3\n' | while read -r _; do ((count++)); done
    show 'count after piped while' "$count  (lost in subshell!)"
    count=0
    while read -r _; do ((count++)); done < <(printf '1\n2\n3\n')
    show 'count w/ < <(...) instead' "$count"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 15. EXPANSIONS: brace, tilde, globbing
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_expansions() {
    header "15. Brace, tilde, and glob expansion"
    show '{a,b,c}' "$(echo {a,b,c})"
    show 'file.{txt,md,sh}' "$(echo file.{txt,md,sh})"
    show '{1..3}{x,y}' "$(echo {1..3}{x,y})"
    show '{a..e}' "$(echo {a..e})"
    show '{01..10..3} (zero-pad)' "$(echo {01..10..3})"
    show 'mkdir -p proj/{src,test}' "(common idiom)"
    show '~ (tilde)' "$(echo ~)"
    show '~+ (=$PWD)' "$(echo ~+)"

    local d; d=$(mktemp -d)
    touch "$d"/{a,b,c}.txt "$d"/{x,y}.log "$d"/data{1..3}.csv "$d"/.hidden
    mkdir -p "$d/sub/deep"; touch "$d/sub/deep/z.txt"
    (
        cd "$d" || exit
        show '*.txt' "$(echo *.txt)"
        show '?.log (one char)' "$(echo ?.log)"
        show 'data[12].csv (class)' "$(echo data[12].csv)"
        show 'data[!1].csv (negate)' "$(echo data[!1].csv)"
        show '*.nope (no match, default)' "$(echo *.nope)"
        shopt -s nullglob;  show '*.nope with nullglob' "[$(echo *.nope)]"; shopt -u nullglob
        shopt -s dotglob;   show '.* included w/ dotglob' "$(echo .h*)"; shopt -u dotglob
        shopt -s globstar;  show '**/*.txt (globstar)' "$(echo **/*.txt)"; shopt -u globstar
        # extglob (enabled at the top): ?(pat) *(pat) +(pat) @(pat) !(pat)
        show '!(*.txt) (extglob)' "$(echo !(*.txt))"
        show '@(a|x).*' "$(echo @(a|x).*)"
        show '+([a-c]).txt' "$(echo +([a-c]).txt)"
        shopt -s nocaseglob; show 'A.TXT nocaseglob' "$(echo A.TXT)"; shopt -u nocaseglob
    )
    rm -rf "$d"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 16. read AND printf
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_io() {
    header "16. read and printf"
    read -r first last <<< "Alan Turing"
    show 'read first last' "$first | $last"
    read -r -a words <<< "one two three"
    show 'read -a (into array)' "${words[1]}"
    IFS= read -r -d '' multi <<< $'para 1\npara 2' || true   # -d ' reads until NUL/EOF
    show 'read -d "" (whole input)' "${multi//$'\n'/\\n}"
    read -r -n 3 chunk <<< "abcdef"
    show 'read -n 3 (3 chars)' "$chunk"
    # Interactive options (not run here):
    #   read -p "Name: " name      prompt
    #   read -s -p "Pass: " pw     silent (passwords)
    #   read -t 5 ans              timeout after 5 seconds

    printf '  %-8s|%8s|%05d|%.3f|%x|%o|%e\n' "left" "right" 42 3.14159 255 8 12345.678
    printf '  %s\n' "printf" "reuses" "format"           # format repeats per arg
    printf '  %q\n' "needs 'quoting' & \$stuff"          # shell-escaped
    printf -v formatted '%03d-%s' 7 "seven"              # -v: print into a variable
    show 'printf -v' "$formatted"
    printf -v now '%(%Y-%m-%d %H:%M)T' -1                # %(fmt)T: date formatting builtin
    show 'printf %(...)T' "$now"
    printf '  %b\n' 'escape\tsequences\tvia %b'
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 17. ERROR HANDLING, EXIT CODES, set OPTIONS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_errors() {
    header "17. Errors, exit codes, set -e"
    # Exit codes: 0 = success, 1-255 = failure. 127 = not found, 126 = not executable,
    # 128+N = killed by signal N (e.g. 130 = Ctrl-C).
    nonexistent_cmd_xyz 2>/dev/null; show 'command not found' "$?"
    bash -c 'exit 7';                show 'bash -c "exit 7"' "$?"

    # set -e demo in a subshell so it doesn't kill this script
    ( set -e; echo "  set -e: before failure"; false; echo "  never printed" )
    show 'subshell exit status' "$?"

    # set -e does NOT trigger in conditions — a common gotcha
    ( set -e; if false; then :; fi; false || true; echo "  set -e: survived conditions" )

    # Explicit checking idioms
    cd /nonexistent 2>/dev/null || echo "  cmd || handle_error"
    if ! output=$(ls /nope 2>&1); then show 'capture + check' "${output:0:35}"; fi

    # A reusable die() function
    die() { printf 'ERROR: %s\n' "$*" >&2; exit "${2:-1}"; }
    ( die "something broke" ) 2>&1 | sed 's/^/  /'
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 18. TRAPS AND SIGNALS
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_traps() {
    header "18. trap"
    (
        tmp=$(mktemp)
        # EXIT trap: runs when the shell exits for ANY reason — perfect for cleanup
        trap 'rm -f "$tmp"; echo "  EXIT trap: cleaned up temp file"' EXIT
        # ERR trap: runs whenever a command fails
        trap 'echo "  ERR trap: line $LINENO failed with status $?"' ERR
        # Signal trap
        trap 'echo "  caught SIGUSR1"' USR1

        kill -USR1 $BASHPID       # send a signal to ourselves ($BASHPID = this subshell)
        false                     # triggers ERR
        trap - ERR                # reset ERR trap to default
        false                     # silent now
        echo "  subshell finishing..."
    )
    # Other common ones:  trap 'echo interrupted; exit 130' INT TERM
    #                     trap '' INT          (ignore Ctrl-C)
    #                     trap 'echo $BASH_COMMAND' DEBUG   (before every command)
    #                     trap 'echo bye' RETURN            (when a function returns)
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 19. JOBS, BACKGROUND PROCESSES, COPROCESSES
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_jobs() {
    header "19. Background jobs & coproc"
    local start=$SECONDS
    sleep 1 & local p1=$!
    sleep 1 & local p2=$!
    wait "$p1" "$p2"                      # wait for specific PIDs (or `wait` for all)
    show 'two 1s sleeps in parallel' "$(( SECONDS - start ))s elapsed"

    ( exit 3 ) & wait $!
    show 'wait returns job status' "$?"

    # wait -n: wait for whichever job finishes first (bash 4.3+)
    sleep 0.3 & sleep 0.1 &
    wait -n; show 'wait -n' "first job done"; wait

    # coproc: a background process you can talk to via ${NAME[0]} (read) / ${NAME[1]} (write)
    coproc UPPER { while read -r l; do echo "${l^^}"; done; }
    echo "talk to coproc" >&"${UPPER[1]}"
    read -r reply <&"${UPPER[0]}"
    show 'coproc reply' "$reply"
    eval "exec ${UPPER[1]}>&-"; wait "$UPPER_PID" 2>/dev/null
    # Interactive job control (not shown): jobs, fg %1, bg %1, Ctrl-Z, disown, nohup
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 20. MISC BUILTINS: eval, source, exec, command, type, shopt, time, getopts
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_misc() {
    header "20. Misc builtins"
    local cmd='echo "  eval ran: $((6*7))"'
    eval "$cmd"                                # re-parse a string as code (use sparingly!)

    local lib; lib=$(mktemp)
    echo 'LIB_VAR="loaded from sourced file"' > "$lib"
    source "$lib"                              # also spelled: . "$lib"
    show 'source file' "$LIB_VAR"; rm -f "$lib"

    show 'type -a echo' "$(type -a echo | head -1)"
    show 'command -v bash' "$(command -v bash)"
    command -v nonexistent_xyz >/dev/null || echo "  command -v: check if a program exists"
    ls() { echo "  (my ls wrapper)"; command ls "$@"; }   # `command` bypasses functions
    ls -d / ; unset -f ls

    # alias (needs expand_aliases in scripts; mostly for interactive use)
    shopt -s expand_aliases; alias hi='echo "  alias hi works"'
    eval hi; unalias hi

    # time keyword
    echo "  time sleep 0.2:"; { time sleep 0.2; } 2>&1 | grep real | sed 's/^/    /'

    # Debug tracing for a block
    echo "  set -x tracing (PS4 customizes the prefix):"
    ( PS4='    + line $LINENO: '; set -x; local_var=5; echo "      $((local_var * 2))" ) 2>&1

    # getopts: parse short flags. See parse_args() at the bottom for the real use.
    demo_getopts() {
        local OPTIND opt
        while getopts ":ab:c" opt; do        # leading : = silent errors; b: takes an argument
            case $opt in
                a) echo "    -a set" ;;
                b) echo "    -b with arg '$OPTARG'" ;;
                c) echo "    -c set" ;;
                :) echo "    -$OPTARG needs an argument" ;;
                ?) echo "    unknown -$OPTARG" ;;
            esac
        done
        shift $((OPTIND - 1))
        echo "    remaining args: $*"
    }
    echo "  getopts on: -a -b value -c -z file1 file2"
    demo_getopts -a -b value -c -z file1 file2
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 21. STRINGS: handy idioms
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
sec_strings() {
    header "21. String idioms"
    local s="  padded string   "
    local trimmed="${s#"${s%%[![:space:]]*}"}"; trimmed="${trimmed%"${trimmed##*[![:space:]]}"}"
    show 'trim whitespace' "[$trimmed]"

    local word="racecar" rev=""
    for (( i=${#word}-1; i>=0; i-- )); do rev+="${word:i:1}"; done
    show 'reverse string' "$rev"
    [[ $word == "$rev" ]] && echo "  -> palindrome!"

    local hay="the quick brown fox"
    [[ $hay == *quick* ]] && echo "  contains 'quick'"
    show 'count chars "o"' "$(tr -cd 'o' <<< "$hay" | wc -c)"
    show 'repeat a char' "$(printf '%.0s=' {1..20})"
    show 'string to array of chars' "$(grep -o . <<< "abc" | xargs)"
    show 'ord / chr' "$(printf '%d' "'A") / $(printf "\\x$(printf '%x' 66)")"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# Driver: argument parsing and dispatch
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SECTIONS=(basics variables quoting special_params param_expansion arithmetic
          arrays conditionals case loops functions substitution redirection
          pipelines expansions io errors traps jobs misc strings)

usage() {
    cat <<EOF
Usage: ${0##*/} [-l] [-v] [-s SECTION] [-h]
  -l          list sections
  -s SECTION  run only one section
  -v          trace with set -x
  -h          help
EOF
}

main() {
    local only="" opt
    while getopts ":hls:v" opt; do
        case $opt in
            h) usage; exit 0 ;;
            l) printf '%s\n' "${SECTIONS[@]}"; exit 0 ;;
            s) only=$OPTARG ;;
            v) set -x ;;
            :) echo "Option -$OPTARG requires an argument" >&2; usage >&2; exit 2 ;;
            *) echo "Unknown option -$OPTARG" >&2; usage >&2; exit 2 ;;
        esac
    done
    shift $(( OPTIND - 1 ))

    if (( BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 4) )); then
        echo "This tour needs Bash 4.4+ (you have $BASH_VERSION)" >&2; exit 1
    fi

    if [[ -n $only ]]; then
        if declare -F "sec_$only" >/dev/null; then "sec_$only"
        else echo "No section '$only'. Try -l." >&2; exit 1; fi
    else
        for s in "${SECTIONS[@]}"; do "sec_$s"; done
    fi
    printf '\nDone. Total runtime: %ss\n' "$SECONDS"
}

# Only run main when executed, not when sourced (lets you `source` this file to
# reuse its functions). BASH_SOURCE[0] is this file; $0 is what was executed.
if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    main "$@"
fi

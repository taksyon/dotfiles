#!/usr/bin/env bash
# =====================================================================
#  A TOUR OF AWK SYNTAX
#  Run it with:   bash awk_tour.sh
#  Read the code and the output side by side, one section at a time.
# =====================================================================

# ---------------------------------------------------------------------
# PART 1: A self-contained awk program (only a BEGIN block, no input)
# ---------------------------------------------------------------------
# - The awk program goes inside SINGLE quotes so bash leaves $ and
#   other special characters alone.
# - A BEGIN block runs once, before any input is read. If a program has
#   ONLY a BEGIN block, awk never waits for input, which makes it handy
#   as a calculator inside bash.

awk 'BEGIN {
    print "===== 1. Variables and printing ====="
    # No declarations and no $ on variables. Every number is a decimal.
    x = 7
    y = 2
    name = "awk"
    print "x / y =", x / y          # commas print with a space between
    print "hello " name "!"         # side-by-side strings are joined
    printf "x / y to 3 places: %.3f\n", x / y   # printf, like C
    printf "%-10s|%5d|\n", "padded", 42          # width and alignment

    print ""
    print "===== 2. Math operators and built-ins ====="
    print "7 % 2   =", 7 % 2        # remainder
    print "2 ^ 10  =", 2 ^ 10       # power (2 ** 10 also works in gawk)
    print "sqrt(16)=", sqrt(16)
    print "exp(1)  =", exp(1)       # e
    print "log(100)=", log(100)     # NATURAL log (ln)
    print "log10(1000) =", log(1000) / log(10)   # change-of-base trick
    print "int(3.9)  =", int(3.9)   # chops toward zero
    print "int(-3.9) =", int(-3.9)

    print ""
    print "===== 3. Increment, compound assignment ====="
    n = 5
    n++             # n is now 6
    n += 10         # 16
    n *= 0.5        # 8
    n -= 1          # 7
    print "n =", n

    print ""
    print "===== 4. if / else if / else ====="
    temp = 68
    if (temp > 80) {
        print "hot"
    } else if (temp > 60) {
        print "nice"
    } else {
        print "cold"
    }
    # The ternary (condition ? a : b) also works:
    print (temp % 2 == 0) ? "even" : "odd"

    print ""
    print "===== 5. Loops ====="
    # for loop, C-style
    for (i = 1; i <= 5; i++) {
        printf "%d ", i
    }
    print ""

    # while loop: halve a number until it is small
    v = 100
    steps = 0
    while (v >= 1) {
        v = v / 2
        steps++
    }
    print "halved", steps, "times, ended at", v

    # do-while: the body always runs at least once
    k = 10
    do {
        print "do-while ran with k =", k
        k++
    } while (k < 10)

    # break and continue
    for (i = 1; i <= 10; i++) {
        if (i % 2 == 0) continue     # skip even numbers
        if (i > 7) break             # stop entirely
        printf "%d ", i
    }
    print ""

    print ""
    print "===== 6. Arrays (they are really dictionaries) ====="
    age["alice"] = 30
    age["bob"]   = 25
    age["cara"]  = 35
    for (person in age) {             # order is NOT guaranteed
        print person, "is", age[person]
    }
    if ("bob" in age) print "bob is in the array"
    delete age["bob"]
    if (!("bob" in age)) print "bob was deleted"

    # split() turns a string into a numbered array (starting at 1)
    count = split("red,green,blue", colors, ",")
    for (i = 1; i <= count; i++) print i ": " colors[i]

    print ""
    print "===== 7. String functions ====="
    s = "Hello, World"
    print "length:   ", length(s)
    print "substr:   ", substr(s, 1, 5)   # start at 1, take 5 characters
    print "index:    ", index(s, "World") # position, 0 if missing
    print "toupper:  ", toupper(s)
    print "tolower:  ", tolower(s)
    t = s
    gsub(/o/, "0", t)                     # replace ALL matches, in place
    print "gsub:     ", t
    if (s ~ /World$/) print "regex match with ~"

    print ""
    print "===== 8. Calling your own function ====="
    print "square(9) =", square(9)
    print "max(3, 8) =", max(3, 8)
}

# Functions are defined OUTSIDE any block. When CALLING one, put no
# space between the name and "(" -- square(9), not square (9).
# Variables you create inside a function are GLOBAL unless you list
# them as extra parameters, e.g. function f(a, b,    tmp1, tmp2).
function square(n) {
    return n * n
}
function max(a, b) {
    return (a > b) ? a : b
}'

# ---------------------------------------------------------------------
# PART 2: Passing bash variables into awk with -v
# ---------------------------------------------------------------------
# Inside the single quotes, $1 means something else to awk (see Part 3),
# so you DON'T write "$1" inside the program to get bash's variables.
# Use -v name="$bash_var" instead.

echo
echo "===== 9. Bash variables into awk with -v ====="
radius=2.5
awk -v r="$radius" 'BEGIN {
    pi = atan2(0, -1)        # a common way to get pi in awk
    printf "circle area with r=%s: %.4f\n", r, pi * r * r
}'

# ---------------------------------------------------------------------
# PART 3: Capturing awk output in a bash variable / bash function
# ---------------------------------------------------------------------
echo
echo "===== 10. Using awk inside a bash function ====="
hypotenuse() {
    local a=$1
    local b=$2
    awk -v a="$a" -v b="$b" 'BEGIN { printf "%.2f\n", sqrt(a*a + b*b) }'
}
result=$(hypotenuse 3 4)       # capture whatever the function echoes
echo "hypotenuse of 3 and 4 is $result"

# ---------------------------------------------------------------------
# PART 4: What awk is really built for: processing lines of input
# ---------------------------------------------------------------------
# Structure:   pattern { action }
# - awk reads input one line at a time.
# - Each line is split into fields: $1, $2, ... and $0 is the whole line.
# - NR = line number, NF = number of fields on this line.
# - END runs once after all lines are read.

echo
echo "===== 11. Processing input lines ====="
printf "alice 90 85\nbob 72 64\ncara 88 95\n" | awk '
    BEGIN { print "name   avg"; total = 0 }

    # No pattern: this runs for EVERY line
    {
        avg = ($2 + $3) / 2
        printf "%-6s %.1f\n", $1, avg
        total += avg
    }

    # Pattern with an action: runs only on lines where it is true
    $2 >= 85 { honors[$1] = 1 }

    END {
        printf "class average: %.2f over %d students\n", total / NR, NR
        for (s in honors) print s, "made honors"
    }'

echo
echo "Tour complete!"

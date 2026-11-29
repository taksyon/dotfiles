BEGIN {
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

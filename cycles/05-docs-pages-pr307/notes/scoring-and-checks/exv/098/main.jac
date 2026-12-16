# expect: W2001 x2, E1454 x2
glob count = 0;

def tally {
    count = 4;
    count: int = 9;
    step = 1;
    def bump {
        step += 1;
        step: int = 5;
    }
    bump();
}

with entry {
    tally();
    print([j for j in range(2)]);
    print(j);
    print(never_assigned);
}

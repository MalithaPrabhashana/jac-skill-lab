glob limit: int = 10,
     label = "n";
glob total: int;
glob low = high = 7;

def bump {
    limit += 1;
}

with entry {
    bump();
    total = limit * 2;
    print(limit, label, total, low, high);
}

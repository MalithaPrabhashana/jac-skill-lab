def kind(n: int) -> str {
    match n {
        case 0:
            return "zero";
        case 1 | 2:
            return "small";
        case x if x < 0:
            return "negative";
        case _:
            return "large";
    }
}

with entry {
    for i = 0 while i < 6 with i += 2 {
        print(i, end=" ");
    }
    print([kind(v) for v in [0, 2, -5, 9]]);
    switch 3 {
        case 3:
            print("falls");
        case 4:
            print("through");
            break;
        default:
            print("not reached");
    }
}

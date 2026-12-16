with entry {
    data = [3, 8, 1];
    if (n := len(data)) > 2 {
        print("long", n);
    }
    print([y for x in data if (y := x * 2) > 4]);
    while (k := len(data)) > 1 {
        data.pop();
    }
    print(k, data);
}

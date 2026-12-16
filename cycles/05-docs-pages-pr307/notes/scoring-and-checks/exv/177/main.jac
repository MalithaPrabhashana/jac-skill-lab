enum Color {
    RED = 1,
    GREEN,
    BLUE,
}

with entry {
    c = Color.GREEN;
    print(c, c.name, c.value, Color(3), Color["RED"], [m.name for m in Color]);
}

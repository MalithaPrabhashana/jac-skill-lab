import from z {
    def zlibVersion -> str;
}

with entry {
    print(len(zlibVersion()) > 0);
}

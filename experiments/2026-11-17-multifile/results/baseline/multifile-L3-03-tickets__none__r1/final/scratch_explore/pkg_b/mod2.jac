import from pkg_a.mod1 { Foo, make_foo }

def describe(f: Foo) -> str {
    return f"Foo({f.x})";
}

with entry:__main__ {
    f = make_foo(5);
    print(describe(f));
}

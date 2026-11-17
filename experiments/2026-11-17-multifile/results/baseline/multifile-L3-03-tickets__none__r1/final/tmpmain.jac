import from tmpcore.tmpmod { Foo }

with entry:__main__ {
    f = Foo(x=3);
    print(f.x);
}

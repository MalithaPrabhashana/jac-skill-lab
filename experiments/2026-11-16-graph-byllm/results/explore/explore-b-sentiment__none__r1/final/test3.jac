with entry {
    base = "/Users/malithaprabhashana/Library/Caches/jac/rt/76e9dcf008c0e055/site/jaclang/byllm";
    with open(base + "/README.md") as f {
        content = f.read();
    }
    print(content[:4000]);
}

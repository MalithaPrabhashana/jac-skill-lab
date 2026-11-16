def cat(path: str) -> None {
    f = open(path, "r");
    print(f.read());
    f.close();
}

with entry {
    cat("/Users/malithaprabhashana/Library/Caches/jac/rt/76e9dcf008c0e055/site/jaclang/byllm/tests/fixtures/tool_method.jac");
    print("=====");
    cat("/Users/malithaprabhashana/Library/Caches/jac/rt/76e9dcf008c0e055/site/jaclang/byllm/tests/test_object_validation.jac");
}

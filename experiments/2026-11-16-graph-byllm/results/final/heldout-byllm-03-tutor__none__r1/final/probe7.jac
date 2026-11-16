import os;

def walk_dir(base: str) -> None {
    for e in os.scandir(base) {
        if e.is_dir() {
            walk_dir(e.path);
        } else {
            print(e.path);
        }
    }
}

with entry {
    walk_dir("/Users/malithaprabhashana/Library/Caches/jac/rt/76e9dcf008c0e055/site/jaclang/byllm");
}

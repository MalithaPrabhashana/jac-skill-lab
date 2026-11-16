with entry {
    for p in [
        "/Users/malithaprabhashana/Library/Caches/jac/rt/76e9dcf008c0e055/site/jaclang/byllm/impl/mtir.impl.jac",
    ] {
        f = open(p, "r");
        lines = f.readlines();
        f.close();
        for (i, line) in enumerate(lines) {
            if "finish_tool" in line {
                lo = max(0, i - 5);
                hi = min(len(lines), i + 5);
                print("--- around line " + str(i+1) + " ---");
                for j in range(lo, hi) {
                    print(str(j+1) + ": " + lines[j].rstrip());
                }
            }
        }
    }
}

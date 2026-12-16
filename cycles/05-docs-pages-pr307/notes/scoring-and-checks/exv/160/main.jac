# expect: E5149
import from "zlib" {
    def zlibVersion -> str;
}

with entry {
    print(zlibVersion());
}

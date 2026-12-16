# expect: E5148
import from "zlib1.dll" {
    def zlibVersion -> str;
}

with entry {
    print(zlibVersion());
}

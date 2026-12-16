import json;
import from math { sqrt }
import from os.path { join, basename }

with entry {
    print(json.dumps({"side": [3, 4]}), sqrt(16.0), basename(join("docs", "a.txt")));
}

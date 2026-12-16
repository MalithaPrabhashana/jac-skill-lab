# expect: E5142
import from collections { namedtuple }

with entry {
    Point = namedtuple("Point", ["x", "y"]);
}

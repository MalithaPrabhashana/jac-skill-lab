# expect: E1490, E1491, E1492 x2, E1493, E1494, E1495, E1496, E1561, E1572
import from jaclang.comptime { inline, noinline, cold, align, fast_math }

def wrap(f: Callable[[int], int]) -> Callable[[int], int] {
    return f;
}

@wrap
def wrapped(x: int) -> int {
    return x;
}

@inline
comptime def twice(n: int) -> int {
    return n * 2;
}

@inline
obj Point {
    has x: int = 0;
}

@inline
def countdown(n: int) -> int {
    return 0 if n == 0 else countdown(n - 1);
}

@inline
@cold
def torn(x: int) -> int {
    return x;
}

@align(24)
def odd(x: int) -> int {
    return x;
}

@align(2)
struct Tight {
    has x: f32 = 0.0;
}

@fast_math("fast")
def blended(x: float) -> float {
    return x * 2.0 + 1.0;
}

def body -> int;

@noinline
impl body -> int {
    return 1;
}

with entry {
    inline(wrapped);
}

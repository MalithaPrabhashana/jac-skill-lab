def twice(x: int) -> int {
    return x * 2;
}

def thrice(x: int) -> int {
    return x * 3;
}

glob scale: Callable[[int], int] = twice;

def swap {
    scale = thrice;
}

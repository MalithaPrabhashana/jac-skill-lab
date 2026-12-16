def shout(s: str) -> str {
    import from helper { loud }
    return loud(s);
}

with entry {
    print(shout("hi"), loud("x"));
}

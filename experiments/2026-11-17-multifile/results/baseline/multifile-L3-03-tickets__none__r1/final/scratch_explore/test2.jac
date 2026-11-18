obj UnknownEvent(Exception) {}

obj SoldOut(Exception) {}

with entry:__main__ {
    try {
        raise UnknownEvent("nope");
    } except UnknownEvent as e {
        print("caught", e);
    }
}

node Course {
    has name: str;
}

node Assignment {
    has title: str,
        due: str,
        done: bool = False;
}

obj DueItem {
    has course: str,
        title: str,
        due: str;
}

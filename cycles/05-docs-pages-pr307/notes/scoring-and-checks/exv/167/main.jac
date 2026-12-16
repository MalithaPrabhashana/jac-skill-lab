# expect: W3005 x3, W3013, E0155, E0156, E0158, E0002 x3
enum Status() {
    OPEN,
    DONE
}

obj Board() {
    has name: str = "";

    async static def load() -> int {
        return 1;
    }
}

sem Board.name is "The board's name.";

node Task {}

walker Sweep {
    can go with Task entry {
        visit [-->]
    }
}

with entry {
    print(Board().name);;
    match [1, 2] {
        case (x, y):
            print(x, y);
    }
    print(len([root -->][?:Task done == False]));
}

# expect: E1643 x2
import from jaclang.comptime { reads }

glob asked: int = 0;

obj Shelf {
    has taken: list[str] = [];

    @reads
    def take(title: str) -> bool {
        self.taken.append(title);
        return True;
    }
}

@reads
def count(word: str) -> int {
    asked += 1;
    return asked;
}

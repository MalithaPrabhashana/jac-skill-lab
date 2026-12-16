class Twice(Error) {
    def init(m: str) {
        if m {
            super.init(m);
        }
        super.init(m);
    }
}

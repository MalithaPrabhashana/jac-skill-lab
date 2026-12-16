obj Square(Figure) {
    has side: float;

    def init(side: float) {
        self.side = side;
        super.init(i32(4));
    }
}

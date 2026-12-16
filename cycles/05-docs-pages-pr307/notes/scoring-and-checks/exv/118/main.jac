class Early(Error) {
    has at: int = 0;

    def init(m: str) {
        self.at = 1;
        super.init(m);
    }
}

obj Kid(Keeper[Kid]) {
    has seed: int = 0;

    def init(seed: i32) {
        super.init(seed + i32(1));
        self.seed = int(seed);
    }
}

obj Shoot(Sprout[Shoot]) {
    has w: int = 0;

    def init(w: &Weight, why: str) {
        super.init(w);
        self.w = int(w.value());
    }
}

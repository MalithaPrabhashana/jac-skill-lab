# expect: W3001, W3043
obj Box {
    has width: int = 1;

    @staticmethod
    def unit -> int {
        return 1;
    }

    @property
    def area -> int {
        return self.width * self.width;
    }
}

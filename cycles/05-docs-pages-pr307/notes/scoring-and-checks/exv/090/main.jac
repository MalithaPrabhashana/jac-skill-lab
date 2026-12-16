obj Pos {
    has x: float = 0.0,
        tag: any = None,
        _n: int = 0;

    has n: int {
        getter {
            return self._n;
        }
        setter(v: int) {
            self._n = v * 2;
        }
    }
}

obj Grid {
    has cells: dict[str, int] = {};

    def __setitem__(k: str, v: int) {
        self.cells[k.upper()] = v;
    }
}

with entry {
    p = Pos();
    g = Grid();
    d: dict[str, int] = {};
    (p.x, p.tag, p.n, d["k"], g["a"]) = (3, 7, 5, 1, 2);
    print(p.x, p.tag, p.n, d, g.cells);
}

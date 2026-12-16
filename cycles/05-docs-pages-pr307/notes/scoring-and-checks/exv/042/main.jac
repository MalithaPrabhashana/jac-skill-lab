import from jaclang.comptime { align, packed }

@packed
@align(4)
struct Header {
    has size: u32 = u32(0),
        used: u64 = u64(0);
}

@packed(2)
struct Halved {
    has tag: u8 = u8(0),
        n: i32 = i32(0),
        x: f64 = 0.0;
}

@packed
struct Tight {
    has tag: u8 = u8(0),
        n: i32 = i32(0);
}

def main {
    hs: list[Header] = [Header(size=u32(1)), Header(size=u32(2), used=u64(9))];
    qs: list[Halved] = [Halved(), Halved(n=i32(6))];
    ts: list[Tight] = [Tight(), Tight(tag=u8(1), n=i32(5))];
    ph = ptr[Header](__list_data_ptr(hs));
    pq = ptr[Halved](__list_data_ptr(qs));
    pt = ptr[Tight](__list_data_ptr(ts));
    print(int(ph + 1) - int(ph), int(pq + 1) - int(pq), int(pt + 1) - int(pt));
    print(ph[1].used, pq[1].n, pt[1].n, hs[1].size, qs[1].tag, ts[1].tag);
}

with entry {
    main();
}

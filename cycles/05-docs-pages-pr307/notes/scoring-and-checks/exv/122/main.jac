# expect: E2262, E2263 x2
import from c {
    obj Packed {
        has ready: u32: 1,
            ratio: f32: 4,
            wide: u8: 9;
    }
}

struct Plain {
    has flag: u32: 1 = 0;
}

with entry {
    print(Packed(ready=u32(1)).ready, Plain().flag);
}

import from jaclang.comptime { align }

@align(16)
struct Vec3 {
    has x: f32 = 0.0,
        y: f32 = 0.0,
        z: f32 = 0.0;
}

struct Tagged {
    has tag: u8 = 0,
        at: Vec3 = Vec3();
}

def main {
    vs: list[Vec3] = [Vec3(x=1.0), Vec3(z=3.0)];
    ts: list[Tagged] = [Tagged(), Tagged(tag=1)];
    pv = ptr[Vec3](__list_data_ptr(vs));
    pt = ptr[Tagged](__list_data_ptr(ts));
    print(int(pv + 1) - int(pv), int(pt + 1) - int(pt), pv[1].z);
}

with entry {
    main();
}

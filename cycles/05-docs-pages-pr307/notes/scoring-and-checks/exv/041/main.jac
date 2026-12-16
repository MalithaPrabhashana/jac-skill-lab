import from jaclang.comptime { align }

@align(64)
glob lanes: array[f32, _] = [0.25, 0.5, 0.75, 1.0] * 4,
     count: int = 16;

with entry {
    print(int(addressof(lanes)) % 64, int(addressof(count)) % 64, lanes[5]);
}

import json;
import from stdjac { CodecError, decode, encode }

enum Size {
    SMALL,
    LARGE,
}

obj Item {
    has name: str,
        size: Size = Size.SMALL,
        tags: set[str] = set(),
        counts: dict[int, int] = {},
        blob: bytes = b"";
}

with entry {
    it = Item(name="cup", size=Size.LARGE, tags={"x"}, counts={1: 2}, blob=b"\x01\xff");
    v = encode(it);
    print(json.dumps(v));
    back = decode[Item](json.loads(json.dumps(v)));
    print(back.name, back.size, back.tags, back.counts, back.blob);
    try {
        decode[Item]({"name": 3});
    } except CodecError as e {
        print("CodecError:", e);
    }
    try {
        decode[int]("12");
    } except CodecError as e {
        print("CodecError:", e);
    }
}

import from stdjac { By, ByCall, CodecError }

obj Wrong(By) {
    def invoke(call: ByCall) -> any {
        return call.decode({"n": "seven"});
    }
}

obj Count {
    has n: int;
}

def count(text: str) -> Count by Wrong();

with entry {
    try {
        print(count("a b c"));
    } except CodecError as e {
        print("CodecError:", e);
    }
}

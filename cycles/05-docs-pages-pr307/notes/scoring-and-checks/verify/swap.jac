import from stdjac { By, ByCall }

obj Reading {
    has shop: str;
}

"""Answers every call with the same reading."""
obj Fixed(By) {
    has shop: str;

    def invoke(call: ByCall) -> any {
        return call.decode({"shop": self.shop});
    }
}

glob reader: dyn By = llm();

"""Read a receipt's text."""
def read(text: str) -> Reading by reader;

with entry {
    reader = Fixed(shop="A");
    print(read("x").shop);
    reader = Fixed(shop="B");
    print(read("y").shop);
}

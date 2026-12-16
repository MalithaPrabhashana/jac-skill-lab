import from stdjac { ByTool }

def lookup(word: str) -> str {
    return word.upper();
}

sem lookup = "Look a word up.";

obj Shelf {
    has books: list[str] = [];

    def find(title: str) -> bool {
        return title in self.books;
    }
}

sem Shelf.find = "Whether the shelf holds a book.";

glob READING: list[ByTool] = [lookup];

def describe(tools: list[ByTool]) -> list[str] {
    return [f"{t.name}: {t.doc}" for t in tools];
}

with entry {
    shelf = Shelf(books=["Dune"]);
    tools = READING + [shelf.find];
    print(describe(tools));
    print(tools[0].call({"word": "day"}).value, tools[1].call({"title": "Dune"}).value);
    print(tools[1].schema);
}

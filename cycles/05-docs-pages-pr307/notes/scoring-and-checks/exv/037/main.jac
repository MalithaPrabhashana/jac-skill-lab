import from stdjac { By, ByCall, ByTool }

"""An answerer without a model: it calls its tool, and notes what
the tool gave."""
obj Canned(By) {
    has tools: list[ByTool] = [],
        notes: list[str] = [];

    def invoke(call: ByCall) -> any {
        print("args:", call.args);
        print("arg docs:", call.arg_docs);
        tool = self.tools[0];
        print("tool:", tool.name, "|", tool.doc);
        print("schema:", tool.schema);
        self.notes.append(call.shows(tool.call({"path": "a.py"})));
        return call.decode(self.notes[-1]);
    }
}

obj Reviewer {
    has repo: str;

    def read_file(path: str, lines: int = 3) -> str {
        return f"{self.repo}/{path}: {lines} lines";
    }
}

sem Reviewer = "A reviewer of one repository.";
sem Reviewer.repo = "Where the repository is.";
sem Reviewer.read_file = "Read the start of a file.";
sem Reviewer.read_file.path = "The file, from the repository's root.";

def review(r: Reviewer, path: str, notes: list[str]) -> str by Canned(
    tools=[r.read_file], notes=notes
);

sem review = "Review one file.";
sem review.r = "The reviewer.";
sem review.notes = "What was read.";

with entry {
    notes: list[str] = [];
    print(review(Reviewer(repo="/src"), "a.py", notes));
    print(notes);
}

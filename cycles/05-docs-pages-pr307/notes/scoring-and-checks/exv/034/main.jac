import from stdjac { By, ByCall, ByTool }

enum Mood {
    HAPPY,
    SAD,
}

obj Verdict {
    has mood: Mood,
        score: int = 0;
}

sem Verdict.mood = "How the writer feels.";
sem Verdict.score = "0 to 10: how strongly.";

"""An answerer without a model, printing what a call carries."""
obj Canned(By) {
    has tools: list[ByTool] = [];

    def invoke(call: ByCall) -> any {
        print("name:", call.name);
        print("doc:", call.doc);
        print("args:", call.args);
        print("arg docs:", call.arg_docs);
        print("schema:", call.result_schema);
        tool = self.tools[0];
        print("tool:", tool.name, "|", tool.doc, "|", tool.call({"word": "day"}).value);
        return call.decode({"mood": "HAPPY", "score": 7});
    }
}

def lookup(word: str) -> str {
    return word.upper();
}

sem lookup = "Look a word up.";

def judge(text: str, strict: bool = False) -> Verdict by Canned(tools=[lookup]);

sem judge = "Judge the mood of a text.";
sem judge.text = "The text to judge.";

with entry {
    v = judge("what a day");
    print(v, v.mood.name);
}

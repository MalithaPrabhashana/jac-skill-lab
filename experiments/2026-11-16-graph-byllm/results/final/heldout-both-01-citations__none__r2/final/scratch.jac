import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=[
    "1",
    "1",
    "1",
    "1"
]);

enum Field {
    BIOLOGY,
    PHYSICS,
    COMPUTING,
    OTHER
}

sem classify = "Pick the research field of a paper from its abstract.";

def classify(abstract: str) -> Field by llm();

with entry {
    print(classify("test abstract"));
}

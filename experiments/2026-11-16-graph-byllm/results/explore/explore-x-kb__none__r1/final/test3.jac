import from jaclang.byllm.lib { MockLLM }

glob llm = MockLLM(outputs=["hello from mock"]);

def greet(name: str) -> str by llm();

with entry {
    print(greet(name="world"));
}

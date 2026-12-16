# expect: E5090, E1001
obj Desk {
    def look(word: str) -> str {
        return word;
    }
}

def ask(d: Desk | None, word: str) -> str by llm(tools=[d.look]);

def name(word: str) -> str by llm(tools=["look"]);

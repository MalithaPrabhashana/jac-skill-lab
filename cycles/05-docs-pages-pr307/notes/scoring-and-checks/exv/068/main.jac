import from stdjac { LLM, Effort }

obj Reviewer(LLM) {
    has effort: Effort = Effort.HIGH,
        max_tokens: int = 8000;
}

obj Fast(LLM) {}

def chat(message: str) -> str by llm();
def review(code: str) -> str by Reviewer();
def route(request: str) -> str by Fast();
def ask(question: str, picked: str) -> str by Fast(model=picked);

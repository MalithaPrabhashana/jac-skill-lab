import from stdjac { By }

obj Reading {
    has total: float;
}

def read(text: str) -> Reading by reader;

glob reader: By = llm();

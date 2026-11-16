import from jaclang.byllm.lib { MockLLM }
import from jaclang.byllm.lib { OutputConversionError }

glob llm = MockLLM(outputs=[]);

enum Sentiment { POSITIVE, NEUTRAL, NEGATIVE }

obj Review {
    has sentiment: Sentiment;
    has stars: int;
    has complaint: str | None = None;
}
sem Review.stars = "Star rating from 1 to 5.";
sem Review.complaint = "The product feature the reviewer complains about most, or None if there is no complaint.";

def analyse(text: str) -> Review by llm();
sem analyse = "Analyse a product review.";

def safe_analyse(text: str) -> Review {
    try {
        return analyse(text);
    } except OutputConversionError {
        return Review(sentiment=Sentiment.NEUTRAL, stars=3, complaint=None);
    }
}

def complaints(texts: list[str]) -> list[str] {
    out: list[str] = [];
    for t in texts {
        c = safe_analyse(t).complaint;
        if c is not None {
            out.append(c);
        }
    }
    return out;
}

with entry:__main__ {
    llm.outputs = [Review(sentiment=Sentiment.NEGATIVE, stars=2, complaint="battery")];
    print(safe_analyse("battery dies fast"));
}

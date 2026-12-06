import from jaclang.byllm.lib { MockLLM, Model }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj Analysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = MockLLM(outputs=[
    Analysis(subject="Stale bagels in afternoon stock", points=["Bagels were stale", "Sold at 3pm", "Needed fresher daily inventory"], sentiment=Sentiment.NEGATIVE),
    Analysis(subject="Excellent croissant quality", points=["Very flaky and buttery", "Perfect temperature", "Better than other bakeries"], sentiment=Sentiment.POSITIVE),
    Analysis(subject="Long wait times during rush", points=["Queue was 15+ minutes", "Only one cashier", "Frustrating during lunch hour"], sentiment=Sentiment.NEGATIVE),
    Analysis(subject="Love the sourdough", points=["Perfect crust", "Great flavor", "Competitive pricing"], sentiment=Sentiment.POSITIVE),
] * 10);

def analyze(text: str) -> Analysis by llm();
sem analyze = "Analyze customer feedback and return a short subject line, main points, and overall sentiment.";
sem analyze.text = "The customer feedback text to analyze.";

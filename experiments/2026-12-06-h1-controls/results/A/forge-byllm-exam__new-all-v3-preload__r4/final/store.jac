import from jaclang.byllm.lib { Model }

node Feedback {
    has text: str,
        subject: str,
        points: list[str],
        sentiment: str;
}

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }
obj Analysis {
    has subject: str,
        points: list[str],
        sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze(feedback: str) -> Analysis by llm();
sem analyze = "Analyze customer feedback and extract key information. Return sentiment as POSITIVE, NEGATIVE, or NEUTRAL.";
sem analyze.feedback = "The customer feedback text to analyze.";

async def:protect add_feedback(text: str) -> Feedback {
    analysis: Analysis | None = None;
    analysis = await analyze(text);
    if analysis is None {
        analysis = Analysis(subject="Error", points=[], sentiment=Sentiment.NEUTRAL);
    }
    return root ++> Feedback(
        text=text,
        subject=analysis.subject,
        points=analysis.points,
        sentiment=analysis.sentiment.name
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

def:protect remove_feedback(feedback_id: str) -> bool {
    for f in [root -->][?:Feedback] {
        if jid(f) == feedback_id {
            del f;
            return True;
        }
    }
    return False;
}

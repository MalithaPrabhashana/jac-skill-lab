import from jaclang.byllm.lib { Model, OutputConversionError }

enum Sentiment { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

node Feedback {
    has text: str;
    has subject: str;
    has points: list[str];
    has sentiment: Sentiment;
}

glob llm = Model(model_name="gpt-4o-mini");

def analyze_feedback(text: str) -> FeedbackAnalysis by llm();
sem analyze_feedback = "Analyze customer feedback for a bakery supply shop. Extract a brief subject line (5-10 words max), list 2-4 key points raised, and classify sentiment as POSITIVE (satisfied/complimentary), NEGATIVE (unhappy/complaint/issue), or NEUTRAL (informational/mixed).";
sem analyze_feedback.text = "The customer's message.";

def:protect process_feedback(text: str) -> Feedback | None {
    if not text.strip() { return None; }
    try {
        analysis = analyze_feedback(text.strip());
        return root ++> Feedback(
            text=text.strip(),
            subject=analysis.subject,
            points=analysis.points,
            sentiment=analysis.sentiment
        );
    } except OutputConversionError {
        return None;
    }
}

walker:protect ListFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

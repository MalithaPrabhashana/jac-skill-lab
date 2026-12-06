enum Tone { POSITIVE, NEGATIVE, NEUTRAL }

obj FeedbackAnalysis {
    has subject: str;
    has points: list[str];
    has tone: Tone;
}

sem FeedbackAnalysis.subject = "A subject line summarizing the main issue, 3-8 words max.";
sem FeedbackAnalysis.points = "List of 2-4 key issues or points mentioned in the feedback.";
sem FeedbackAnalysis.tone = "One of: POSITIVE, NEGATIVE, or NEUTRAL.";

node Feedback {
    has text: str,
        subject: str,
        tone: Tone,
        points: list[str];
}

def:pub analyze(text: str) -> FeedbackAnalysis by llm(model_name="zai-org/GLM-5.3-Flash", temperature=0.3);
sem analyze = "Extract the subject, key points, and sentiment from customer feedback. Return a FeedbackAnalysis object.";
sem analyze.text = "Customer feedback text to analyze.";

def:protect add_feedback(text: str, analysis: FeedbackAnalysis) -> Feedback {
    return root ++> Feedback(
        text=text,
        subject=analysis.subject,
        tone=analysis.tone,
        points=analysis.points
    );
}

def:protect list_feedback -> list[Feedback] {
    return [root -->][?:Feedback];
}

walker:protect GetFeedback {
    has reports: list[Feedback] = [];
    can start with Root entry { visit [-->][?:Feedback]; }
    can each with Feedback entry { report here; }
}

node Person {
    has name: str;
    has headline: str = "";
    has skills: list[str] = [];
    has company: str = "";
    has title: str = "";
}

node Post {
    has content: str;
    has ts: int;
}

node JobOpening {
    has title: str;
    has company: str;
    has description: str = "";
    has skills: list[str] = [];
    has posted_ts: int = 0;
}

edge Connects: Person --> Person {}
edge Authored: Person --> Post {}

obj Suggestion {
    has id: str;
    has name: str;
    has headline: str;
    has mutual: int;
}

obj FeedItem {
    has author: str;
    has content: str;
    has ts: int;
}

obj FitRating {
    has score: int;
    has explanation: str;
}
sem FitRating.score = "A whole number on a 0-to-100 scale, where 0 means no fit at all and 100 means a perfect fit. This is a percentage-style score out of 100, not a score out of 10 — for example a strong fit should be in the 80-95 range, not 8 or 9.";
sem FitRating.explanation = "One or two sentences explaining the score, mentioning matching or missing skills.";

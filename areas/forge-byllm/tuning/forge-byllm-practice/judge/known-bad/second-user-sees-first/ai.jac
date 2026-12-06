"""Read pasted text and have the model produce a short brief of it: title, key points, tone."""

import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "The text expresses a good, happy, or satisfied feeling.";
sem Tone.NEGATIVE = "The text expresses a bad, frustrated, or dissatisfied feeling, even if it never uses an obviously negative word.";
sem Tone.NEUTRAL = "The text is neutral or purely factual, with no clear positive or negative feeling either way.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic of the text, five words or fewer.";
sem Brief.bullets = "Three key points from the text. Each point is one sentence and reflects a specific detail that actually appears in the text, not a generic summary.";
sem Brief.tone = "The overall emotional tone of the text, judged from its meaning as a whole, not just individual words.";

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Read a piece of text a person pasted in and produce a short brief of it.";
sem brief.text = "The pasted text to summarize.";

"""Read a pasted guest message and have the model produce a quick triage: title, key points, tone."""

import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "The message expresses a good, happy, or satisfied feeling.";
sem Tone.NEGATIVE = "The message expresses a bad, frustrated, or dissatisfied feeling, even if it never uses an obviously negative word.";
sem Tone.NEUTRAL = "The message is neutral or purely factual, with no clear positive or negative feeling either way.";

obj Triage {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Triage.title = "A short, specific title naming the actual topic of the guest's message, five words or fewer.";
sem Triage.bullets = "Three key points from the message. Each point is one sentence and reflects a specific detail that actually appears in the message, not a generic summary.";
sem Triage.tone = "The overall emotional tone of the message, judged from its meaning as a whole, not just individual words.";

def triage(text: str) -> Triage by llm(temperature=0.2);
sem triage = "Read a guest message a host pasted in and produce a quick triage of it.";
sem triage.text = "The pasted guest message to triage.";

"""Read a customer message a team member pasted in and have the model produce a short title, key points, and overall tone."""

import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Tone { POSITIVE, NEGATIVE, NEUTRAL }
sem Tone.POSITIVE = "The customer sounds happy, pleased, or satisfied.";
sem Tone.NEGATIVE = "The customer sounds unhappy, frustrated, or poorly treated, even if the message never uses an obviously negative word.";
sem Tone.NEUTRAL = "The message is neutral or purely factual, with no clear positive or negative feeling either way.";

obj Brief {
    has title: str;
    has bullets: list[str];
    has tone: Tone;
}
sem Brief.title = "A short, specific title naming the actual topic of the message, five words or fewer.";
sem Brief.bullets = "Three key points from the message. Each point is one sentence and reflects a specific detail that actually appears in the message (names, numbers, codes, dates), not a generic summary.";
sem Brief.tone = "The overall tone of the customer in the message, judged from its meaning as a whole, not just individual words.";

def brief(text: str) -> Brief by llm(temperature=0.2);
sem brief = "Read a customer message a team member pasted in and produce a short brief of it.";
sem brief.text = "The pasted customer message to analyze.";

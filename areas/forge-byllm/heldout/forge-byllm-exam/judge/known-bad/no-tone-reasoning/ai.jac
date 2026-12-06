"""Read a piece of customer feedback and have the model produce a short digest of it:
subject line, the points raised, and the overall mood."""

import from jaclang.byllm.lib { Model }

glob llm = Model(model_name="gpt-4o-mini");

enum Mood { POSITIVE, NEGATIVE, NEUTRAL }
sem Mood.POSITIVE = "The customer sounds pleased or satisfied.";
sem Mood.NEGATIVE = "The customer sounds unhappy or poorly treated, even if the message never uses an obviously negative word.";
sem Mood.NEUTRAL = "The message is neutral or purely factual, with no clear positive or negative feeling either way.";

obj Digest {
    has subject: str;
    has points: list[str];
    has mood: Mood;
}
sem Digest.subject = "A short, specific subject line naming the actual thing the customer wrote about, six words or fewer.";
sem Digest.points = "Two to four of the customer's actual points. Each point is one sentence and reflects a specific detail that really appears in the message, not a generic paraphrase.";
sem Digest.mood = "The customer's overall mood, judged from the meaning of the whole message, not just individual words.";

def digest(text: str) -> Digest by llm(temperature=0.2);
sem digest = "Read a piece of customer feedback a shop owner pasted in and produce a short digest of it.";
sem digest.text = "The customer's feedback message, as the shop owner pasted it in.";

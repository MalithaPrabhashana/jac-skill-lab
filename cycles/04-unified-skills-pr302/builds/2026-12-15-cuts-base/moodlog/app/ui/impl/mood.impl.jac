impl mood_face(mood: int) -> str {
    return FACES[mood] if 1 <= mood and mood <= 5 else "?";
}

impl mood_word(mood: int) -> str {
    return WORDS[mood] if 1 <= mood and mood <= 5 else "Unknown";
}

impl MoodBadge(mood: int) -> JsxElement {
    return <span
        className={f"mood mood-{mood}"}
        title={f"Mood {mood} of 5: {mood_word(mood)}"}
    ><span className="mood-face">{mood_face(mood)}</span> {mood}/5 {mood_word(mood)}</span>;
}

impl MoodPicker(value: int, onPick: Callable[[int], None]) -> JsxElement {
    return <div className="mood-picker" role="radiogroup" aria-label="Mood">
        {[
            <button
                key={m}
                type="button"
                role="radio"
                aria-checked={"true" if value == m else "false"}
                className={"mood-choice mood-" + str(m) + (" picked" if value == m else "")}
                onClick={lambda { onPick(m); }}
            >
                <span className="mood-face">{mood_face(m)}</span>
                <span className="mood-num">{m}</span>
                <span className="mood-word">{mood_word(m)}</span>
            </button>
            for m in [1, 2, 3, 4, 5]
        ]}
    </div>;
}

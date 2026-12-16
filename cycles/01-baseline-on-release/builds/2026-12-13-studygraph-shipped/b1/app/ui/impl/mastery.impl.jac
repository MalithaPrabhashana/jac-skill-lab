impl level_class(mastery: float) -> str {
    return level_of(mastery).name.lower();
}

impl level_word(mastery: float) -> str {
    return LEVELS[level_of(mastery).name];
}

impl due_word(due: float) -> str {
    return "Due now" if due * 1000 <= Date.now() else f"Next review {day(due)}";
}

impl MasteryBar(mastery: float, label: str = "Mastery") -> JsxElement {
    return <div
        className={"mastery " + level_class(mastery)}
        role="meter"
        aria-label={label}
        aria-valuemin={0}
        aria-valuemax={100}
        aria-valuenow={round(mastery * 100)}
        aria-valuetext={f"{percent(mastery)}, {level_word(mastery)}"}
    >
        <span className="bar"><span style={{"width": percent(max(mastery, 0.02))}} /></span>
        <span className="figure">{percent(mastery)}</span>
        <span className="word">{level_word(mastery)}</span>
    </div>;
}

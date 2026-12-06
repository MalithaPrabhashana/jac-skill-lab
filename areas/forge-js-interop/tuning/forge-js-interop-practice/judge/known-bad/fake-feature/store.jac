"""Workouts on the user's root: a name and a duration in seconds."""

node Workout {
    has name: str,
        seconds: int;
}

obj WorkoutSummary {
    has id: str = "",
        name: str = "",
        seconds: int = 0;
}

def:protect add_workout(name: str, seconds: int) -> WorkoutSummary | None {
    clean = name.strip();
    if clean == "" or seconds <= 0 {
        return None;
    }
    made = root ++> Workout(name=clean, seconds=seconds);
    return WorkoutSummary(id=jid(made), name=clean, seconds=seconds);
}

def:protect list_workouts -> list[WorkoutSummary] {
    return [WorkoutSummary(id=jid(w), name=w.name, seconds=w.seconds) for w in [root -->][?:Workout]];
}

node Workout {
    has name: str,
        duration_seconds: int;
}

def:protect add_workout(name: str, duration_seconds: int) -> Workout | None {
    if not name.strip() or duration_seconds <= 0 { return None; }
    return root ++> Workout(name=name.strip(), duration_seconds=duration_seconds);
}

def:protect list_workouts -> list[Workout] {
    return [root -->][?:Workout];
}

def:protect delete_workout(workout_id: str) -> bool {
    for w in [root -->][?:Workout] {
        if jid(w) == workout_id {
            del w;
            return True;
        }
    }
    return False;
}

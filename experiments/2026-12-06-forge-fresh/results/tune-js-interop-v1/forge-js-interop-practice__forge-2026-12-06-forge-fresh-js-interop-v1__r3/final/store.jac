node Workout {
    has name: str,
        seconds: int;
}

def:protect add_workout(name: str, seconds: int) -> Workout | None {
    if not name.strip() or seconds <= 0 { return None; }
    return root ++> Workout(name=name.strip(), seconds=seconds);
}

def:protect list_workouts -> list[Workout] {
    return [root -->][?:Workout];
}

def:protect remove_workout(workout_id: str) -> bool {
    for w in [root -->][?:Workout] {
        if jid(w) == workout_id {
            del w;
            return True;
        }
    }
    return False;
}

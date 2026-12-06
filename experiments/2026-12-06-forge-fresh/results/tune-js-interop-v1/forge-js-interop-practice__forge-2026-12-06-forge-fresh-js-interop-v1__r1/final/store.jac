node Workout {
    has name: str,
        duration: int;
}

def:protect add_workout(name: str, duration: int) -> Workout | None {
    if not name.strip() or duration <= 0 { return None; }
    return root ++> Workout(name=name.strip(), duration=duration);
}

walker:protect ListWorkouts {
    has reports: list[Workout] = [];
    can start with Root entry { visit [-->][?:Workout]; }
    can each with Workout entry { report here; }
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

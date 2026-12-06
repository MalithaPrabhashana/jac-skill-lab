import from store { Workout, WorkoutSummary, add_workout, list_workouts }

def:pub app(children: any) -> JsxElement {
    <>{children}</>
}

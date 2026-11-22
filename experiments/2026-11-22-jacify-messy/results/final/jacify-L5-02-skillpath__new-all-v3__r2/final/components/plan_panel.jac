import from ai { Plan, study_plan }

def:pub PlanPanel(topicId: str) -> JsxElement {
    has plan: Plan | None = None,
        planMissing: bool = False;

    async def makePlan {
        plan = None;
        planMissing = False;
        result: Plan | None = None;
        result = await study_plan(topicId);
        plan = result;
        planMissing = result is None;
    }

    <>
        <button onClick={lambda { makePlan(); }}>Plan study</button>
        {planMissing and <p>No plan</p>}
        {plan and <div>
            <p>{"Plan hours: " + str(plan.hours)}</p>
            <ol>
                {[<li key={i}>{plan.sessions[i]}</li> for i in range(len(plan.sessions))]}
            </ol>
        </div>}
    </>
}

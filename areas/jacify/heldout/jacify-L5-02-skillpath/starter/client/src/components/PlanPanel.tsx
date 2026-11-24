import { useAppDispatch, useAppSelector } from "../store/hooks";
import { makePlan } from "../store/topicSlice";

export default function PlanPanel({ topicId }: { topicId: string }) {
  const dispatch = useAppDispatch();
  const { plan, planMissing } = useAppSelector((s) => s.topic);

  return (
    <>
      <button onClick={() => dispatch(makePlan(topicId))}>Plan study</button>
      {planMissing && <p>No plan</p>}
      {plan && (
        <div>
          <p>{`Plan hours: ${plan.hours}`}</p>
          <ol>
            {plan.sessions.map((s, i) => (
              <li key={i}>{s}</li>
            ))}
          </ol>
        </div>
      )}
    </>
  );
}

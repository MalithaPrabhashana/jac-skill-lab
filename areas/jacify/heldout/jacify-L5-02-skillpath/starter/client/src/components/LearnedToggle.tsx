import { useAppDispatch } from "../store/hooks";
import { toggleLearned } from "../store/topicSlice";

export default function LearnedToggle({ topicId, learned }: { topicId: string; learned: boolean }) {
  const dispatch = useAppDispatch();
  return (
    <>
      <p>{"Status: " + (learned ? "learned" : "not learned")}</p>
      <button onClick={() => dispatch(toggleLearned({ id: topicId, learned: !learned }))}>
        {learned ? "Mark not learned" : "Mark learned"}
      </button>
    </>
  );
}

import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { checkFit } from "../store/jobSlice";
import TextField from "./TextField";

export default function FitPanel({ jobId }: { jobId: string }) {
  const dispatch = useAppDispatch();
  const { fit, error } = useAppSelector((s) => s.job);
  const [candidate, setCandidate] = useState("");

  const submit = (e: FormEvent) => {
    e.preventDefault();
    dispatch(checkFit({ jobId, candidate }));
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={candidate} placeholder="Candidate" onChange={setCandidate} />
        <button type="submit">Check fit</button>
      </form>
      {error && <p>{error}</p>}
      {fit && (
        <div>
          <p>{`Score: ${fit.score}`}</p>
          <ul>
            {fit.reasons.map((r, i) => (
              <li key={i}>{r}</li>
            ))}
          </ul>
        </div>
      )}
    </>
  );
}

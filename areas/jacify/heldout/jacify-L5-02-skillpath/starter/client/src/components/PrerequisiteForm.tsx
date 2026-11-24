import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { addPrerequisiteByName } from "../store/topicSlice";
import TextField from "./TextField";

export default function PrerequisiteForm({ topicId }: { topicId: string }) {
  const dispatch = useAppDispatch();
  const error = useAppSelector((s) => s.topic.prereqError);
  const [target, setTarget] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    const result = await dispatch(addPrerequisiteByName({ id: topicId, name: target }));
    if (addPrerequisiteByName.fulfilled.match(result)) setTarget("");
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={target} placeholder="Requires" onChange={setTarget} />
        <button type="submit">Add prerequisite</button>
      </form>
      {error && <p>{error}</p>}
    </>
  );
}

import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { createTopic } from "../store/topicsSlice";
import TextField from "./TextField";

export default function TopicForm() {
  const dispatch = useAppDispatch();
  const error = useAppSelector((s) => s.topics.error);
  const [name, setName] = useState("");
  const [summary, setSummary] = useState("");
  const [hours, setHours] = useState("");
  const [tags, setTags] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    const result = await dispatch(createTopic({ name, summary, hours, tags }));
    if (createTopic.fulfilled.match(result)) {
      setName("");
      setSummary("");
      setHours("");
      setTags("");
    }
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={name} placeholder="Name" onChange={setName} />
        <TextField value={summary} placeholder="Summary" onChange={setSummary} />
        <TextField value={hours} placeholder="Hours" onChange={setHours} />
        <TextField value={tags} placeholder="Tags" onChange={setTags} />
        <button type="submit">Add topic</button>
      </form>
      {error && <p>{error}</p>}
    </>
  );
}

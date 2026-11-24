import { FormEvent, useState } from "react";
import { useAppDispatch } from "../store/hooks";
import { writePost } from "../store/personSlice";
import TextField from "./TextField";

export default function PostForm({ personId }: { personId: string }) {
  const dispatch = useAppDispatch();
  const [draft, setDraft] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    await dispatch(writePost({ id: personId, text: draft }));
    setDraft("");
  };

  return (
    <form onSubmit={submit}>
      <TextField value={draft} placeholder="Write a post" onChange={setDraft} />
      <button type="submit">Post</button>
    </form>
  );
}

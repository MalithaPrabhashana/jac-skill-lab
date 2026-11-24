import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { addResource } from "../store/topicSlice";
import TextField from "./TextField";

export default function ResourceForm({ topicId }: { topicId: string }) {
  const dispatch = useAppDispatch();
  const error = useAppSelector((s) => s.topic.resourceError);
  const [title, setTitle] = useState("");
  const [url, setUrl] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    const result = await dispatch(addResource({ id: topicId, title, url }));
    if (addResource.fulfilled.match(result)) {
      setTitle("");
      setUrl("");
    }
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={title} placeholder="Resource title" onChange={setTitle} />
        <TextField value={url} placeholder="Resource URL" onChange={setUrl} />
        <button type="submit">Add resource</button>
      </form>
      {error && <p>{error}</p>}
    </>
  );
}

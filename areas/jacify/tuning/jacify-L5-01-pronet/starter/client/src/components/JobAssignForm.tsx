import { FormEvent, useState } from "react";
import { useAppDispatch } from "../store/hooks";
import { saveJob } from "../store/personSlice";
import TextField from "./TextField";

export default function JobAssignForm({ personId }: { personId: string }) {
  const dispatch = useAppDispatch();
  const [company, setCompany] = useState("");
  const [title, setTitle] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    await dispatch(saveJob({ id: personId, company, title }));
    setCompany("");
    setTitle("");
  };

  return (
    <form onSubmit={submit}>
      <TextField value={company} placeholder="Company" onChange={setCompany} />
      <TextField value={title} placeholder="Job title" onChange={setTitle} />
      <button type="submit">Save job</button>
    </form>
  );
}

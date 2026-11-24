import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { createJob } from "../store/jobsSlice";
import TextField from "./TextField";

export default function JobForm() {
  const dispatch = useAppDispatch();
  const error = useAppSelector((s) => s.jobs.addError);
  const [title, setTitle] = useState("");
  const [company, setCompany] = useState("");
  const [description, setDescription] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    const made = await dispatch(createJob({ title, company, description })).unwrap().catch(() => null);
    if (made) {
      setTitle("");
      setCompany("");
      setDescription("");
    }
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={title} placeholder="Title" onChange={setTitle} />
        <TextField value={company} placeholder="Company" onChange={setCompany} />
        <TextField value={description} placeholder="Description" onChange={setDescription} />
        <button type="submit">Add job</button>
      </form>
      {error && <p>{error}</p>}
    </>
  );
}

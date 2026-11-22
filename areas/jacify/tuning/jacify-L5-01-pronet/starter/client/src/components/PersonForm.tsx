import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { createPerson } from "../store/peopleSlice";
import TextField from "./TextField";

export default function PersonForm() {
  const dispatch = useAppDispatch();
  const error = useAppSelector((s) => s.people.addError);
  const [name, setName] = useState("");
  const [headline, setHeadline] = useState("");
  const [skills, setSkills] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    const made = await dispatch(createPerson({ name, headline, skills })).unwrap().catch(() => null);
    if (made) {
      setName("");
      setHeadline("");
      setSkills("");
    }
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={name} placeholder="Name" onChange={setName} />
        <TextField value={headline} placeholder="Headline" onChange={setHeadline} />
        <TextField value={skills} placeholder="Skills" onChange={setSkills} />
        <button type="submit">Add person</button>
      </form>
      {error && <p>{error}</p>}
    </>
  );
}

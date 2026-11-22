import { FormEvent, useState } from "react";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { connectByName } from "../store/personSlice";
import TextField from "./TextField";

export default function ConnectForm({ personId }: { personId: string }) {
  const dispatch = useAppDispatch();
  const error = useAppSelector((s) => s.person.error);
  const [target, setTarget] = useState("");

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    const result = await dispatch(connectByName({ id: personId, name: target }));
    if (connectByName.fulfilled.match(result)) setTarget("");
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={target} placeholder="Connect with" onChange={setTarget} />
        <button type="submit">Connect</button>
      </form>
      {error && <p>{error}</p>}
    </>
  );
}

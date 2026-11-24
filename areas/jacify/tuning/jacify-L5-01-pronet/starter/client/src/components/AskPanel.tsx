import { FormEvent, useState } from "react";
import { askQuestion } from "../store/askSlice";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import TextField from "./TextField";

export default function AskPanel() {
  const dispatch = useAppDispatch();
  const answer = useAppSelector((s) => s.ask.answer);
  const [question, setQuestion] = useState("");

  const submit = (e: FormEvent) => {
    e.preventDefault();
    dispatch(askQuestion(question));
  };

  return (
    <>
      <form onSubmit={submit}>
        <TextField value={question} placeholder="Question" onChange={setQuestion} />
        <button type="submit">Ask</button>
      </form>
      {answer && <p>{answer}</p>}
    </>
  );
}

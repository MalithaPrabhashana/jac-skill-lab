import { FormEvent, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { addNote, ask, listNotes, NoteSummary } from "../api";

export default function NotesPage() {
  const [notes, setNotes] = useState<NoteSummary[]>([]);
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [error, setError] = useState("");
  const [question, setQuestion] = useState("");
  const [answer, setAnswer] = useState("");

  const refresh = async () => setNotes(await listNotes());
  useEffect(() => {
    refresh();
  }, []);

  async function onAdd(e: FormEvent) {
    e.preventDefault();
    const made = await addNote(title, body);
    if (made === null) {
      setError("Could not add note");
      return;
    }
    setError("");
    setTitle("");
    setBody("");
    await refresh();
  }

  async function onAsk(e: FormEvent) {
    e.preventDefault();
    setAnswer(await ask(question));
  }

  return (
    <div>
      <h1>Notes</h1>
      <form onSubmit={onAdd}>
        <input placeholder="Title" value={title} onChange={(e) => setTitle(e.target.value)} />
        <textarea placeholder="Body" value={body} onChange={(e) => setBody(e.target.value)} />
        <button type="submit">Add note</button>
      </form>
      {error && <p>{error}</p>}
      <ul>
        {notes.map((n) => (
          <li key={n.id}>
            <Link to={`/notes/${n.id}`}>{n.title}</Link>
          </li>
        ))}
      </ul>
      <form onSubmit={onAsk}>
        <input placeholder="Question" value={question} onChange={(e) => setQuestion(e.target.value)} />
        <button type="submit">Ask</button>
      </form>
      {answer && <p>{answer}</p>}
    </div>
  );
}

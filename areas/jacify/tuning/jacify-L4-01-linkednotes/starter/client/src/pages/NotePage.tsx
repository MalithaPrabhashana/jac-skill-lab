import { FormEvent, useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import { deleteNote, getNote, Insight, link, listNotes, noteInsight, NoteView, related } from "../api";

export default function NotePage() {
  const { id = "" } = useParams();
  const nav = useNavigate();
  const [note, setNote] = useState<NoteView | null>(null);
  const [rel, setRel] = useState<string[]>([]);
  const [target, setTarget] = useState("");
  const [error, setError] = useState("");
  const [insight, setInsight] = useState<Insight | null>(null);

  async function load() {
    setNote(await getNote(id));
    setRel(await related(id, 2));
    setInsight(null);
    setError("");
  }

  useEffect(() => {
    load();
  }, [id]);

  async function onLink(e: FormEvent) {
    e.preventDefault();
    const all = await listNotes();
    const hit = all.find((n) => n.title.toLowerCase() === target.trim().toLowerCase());
    if (!hit) {
      setError("No such note");
      return;
    }
    await link(id, hit.id);
    setTarget("");
    await load();
  }

  if (note === null) {
    return <p>Loading...</p>;
  }

  return (
    <div>
      <Link to="/notes">All notes</Link>
      <h1>{note.title}</h1>
      <p>{note.body}</p>
      <h2>Links to</h2>
      <ul>
        {note.links_out.map((n) => (
          <li key={n.id}>
            <Link to={`/notes/${n.id}`}>{n.title}</Link>
          </li>
        ))}
      </ul>
      <h2>Linked from</h2>
      <ul>
        {note.backlinks.map((n) => (
          <li key={n.id}>
            <Link to={`/notes/${n.id}`}>{n.title}</Link>
          </li>
        ))}
      </ul>
      <p>Related: {rel.length ? rel.join(", ") : "none"}</p>
      <form onSubmit={onLink}>
        <input placeholder="Link to" value={target} onChange={(e) => setTarget(e.target.value)} />
        <button type="submit">Add link</button>
      </form>
      {error && <p>{error}</p>}
      <button onClick={async () => setInsight(await noteInsight(id))}>Get insight</button>
      {insight && (
        <div>
          <p>{insight.summary}</p>
          <p>Tags: {insight.tags.join(", ")}</p>
        </div>
      )}
      <button
        onClick={async () => {
          await deleteNote(id);
          nav("/notes");
        }}
      >
        Delete note
      </button>
    </div>
  );
}

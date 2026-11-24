import { FormEvent, useEffect, useState } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import {
  Brief,
  connect,
  findByName,
  getPerson,
  introPath,
  personBrief,
  PersonView,
  removePerson,
  Suggestion,
  suggestions,
} from "../api";

export default function PersonPage() {
  const { id = "" } = useParams();
  const nav = useNavigate();
  const [person, setPerson] = useState<PersonView | null>(null);
  const [suggested, setSuggested] = useState<Suggestion[]>([]);
  const [other, setOther] = useState("");
  const [error, setError] = useState("");
  const [target, setTarget] = useState("");
  const [path, setPath] = useState("");
  const [brief, setBrief] = useState<Brief | null>(null);

  async function load() {
    setPerson(await getPerson(id));
    setSuggested(await suggestions(id));
  }

  useEffect(() => {
    setBrief(null);
    setError("");
    setPath("");
    load();
  }, [id]);

  async function addConnection(e: FormEvent) {
    e.preventDefault();
    const found = await findByName(other);
    if (!found) {
      setError("No such person");
      return;
    }
    await connect(id, found.id);
    setError("");
    setOther("");
    await load();
  }

  async function findPath(e: FormEvent) {
    e.preventDefault();
    const found = await findByName(target);
    const names = found ? await introPath(id, found.id) : [];
    setPath(names.length ? "Path: " + names.join(" > ") : "No path");
  }

  async function remove() {
    await removePerson(id);
    nav("/people");
  }

  const shown = suggested.map((s) => `${s.name} (${s.shared})`).join(", ");

  return (
    <div>
      <Link to="/people">All people</Link>
      <h1>{person?.name}</h1>
      <p>{person?.about}</p>
      <h2>Connections</h2>
      <ul>
        {(person?.connections ?? []).map((c) => (
          <li key={c.id}>
            <Link to={`/people/${c.id}`}>{c.name}</Link>
          </li>
        ))}
      </ul>
      <form onSubmit={addConnection}>
        <input placeholder="Connect to" value={other} onChange={(e) => setOther(e.target.value)} />
        <button type="submit">Connect</button>
      </form>
      {error && <p>{error}</p>}
      <p>{"Suggestions: " + (shown || "none")}</p>
      <form onSubmit={findPath}>
        <input placeholder="Path to" value={target} onChange={(e) => setTarget(e.target.value)} />
        <button type="submit">Find path</button>
      </form>
      {path && <p>{path}</p>}
      <button onClick={async () => setBrief(await personBrief(id))}>Get brief</button>
      {brief && (
        <div>
          <p>{brief.headline}</p>
          <p>{"Topics: " + brief.topics.join(", ")}</p>
        </div>
      )}
      <button onClick={remove}>Remove person</button>
    </div>
  );
}

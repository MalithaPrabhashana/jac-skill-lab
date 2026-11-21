import { FormEvent, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { addPerson, ask, listPeople, PersonSummary } from "../api";

export default function PeoplePage() {
  const [people, setPeople] = useState<PersonSummary[]>([]);
  const [name, setName] = useState("");
  const [about, setAbout] = useState("");
  const [error, setError] = useState("");
  const [question, setQuestion] = useState("");
  const [reply, setReply] = useState("");

  async function load() {
    setPeople(await listPeople());
  }

  useEffect(() => {
    load();
  }, []);

  async function add(e: FormEvent) {
    e.preventDefault();
    const made = await addPerson(name, about);
    if (made === null) {
      setError("Could not add person");
      return;
    }
    setError("");
    setName("");
    setAbout("");
    await load();
  }

  async function send(e: FormEvent) {
    e.preventDefault();
    setReply(await ask(question));
  }

  return (
    <div>
      <h1>My people</h1>
      <form onSubmit={add}>
        <input placeholder="Name" value={name} onChange={(e) => setName(e.target.value)} />
        <textarea placeholder="About" value={about} onChange={(e) => setAbout(e.target.value)} />
        <button type="submit">Add person</button>
      </form>
      {error && <p>{error}</p>}
      <ul>
        {people.map((p) => (
          <li key={p.id}>
            <Link to={`/people/${p.id}`}>{p.name}</Link>
          </li>
        ))}
      </ul>
      <form onSubmit={send}>
        <input placeholder="Question" value={question} onChange={(e) => setQuestion(e.target.value)} />
        <button type="submit">Ask</button>
      </form>
      {reply && <p>{reply}</p>}
    </div>
  );
}

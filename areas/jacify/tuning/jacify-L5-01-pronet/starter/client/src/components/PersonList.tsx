import { Link } from "react-router-dom";
import { PersonSummary } from "../api/types";

export default function PersonList({ people }: { people: PersonSummary[] }) {
  return (
    <ul>
      {people.map((p) => (
        <li key={p.id}>
          <Link to={`/people/${p.id}`}>{p.name}</Link>
        </li>
      ))}
    </ul>
  );
}

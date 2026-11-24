import { Resource } from "../api/types";

export default function ResourceList({ resources }: { resources: Resource[] }) {
  return (
    <ul>
      {resources.map((r, i) => (
        <li key={i}>
          <a href={r.url} target="_blank" rel="noreferrer">
            {r.title}
          </a>
        </li>
      ))}
    </ul>
  );
}

import { Link } from "react-router-dom";
import { TopicSummary } from "../api/types";

export default function TopicList({ topics }: { topics: TopicSummary[] }) {
  return (
    <ul>
      {topics.map((t) => (
        <li key={t.id}>
          <Link to={`/topics/${t.id}`}>{t.name}</Link>
          {t.learned && <span> (learned)</span>}
        </li>
      ))}
    </ul>
  );
}

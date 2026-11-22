import { Fragment } from "react";
import { Link } from "react-router-dom";

export default function TagLinks({ tags }: { tags: string[] }) {
  return (
    <p>
      {"Tags: "}
      {tags.length === 0
        ? "none"
        : tags.map((tag, i) => (
            <Fragment key={tag}>
              {i > 0 && ", "}
              <Link to={`/tags/${encodeURIComponent(tag)}`}>{tag}</Link>
            </Fragment>
          ))}
    </p>
  );
}

import { PostView } from "../api/types";

export default function FeedList({ posts }: { posts: PostView[] }) {
  return (
    <ul>
      {posts.map((p, i) => (
        <li key={i}>{`${p.author}: ${p.text}`}</li>
      ))}
    </ul>
  );
}

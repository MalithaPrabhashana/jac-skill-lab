import { useEffect } from "react";
import { useParams } from "react-router-dom";
import TopicList from "../components/TopicList";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { loadTag } from "../store/tagSlice";

export default function TagPage() {
  const { tag = "" } = useParams();
  const dispatch = useAppDispatch();
  const { topics, loaded } = useAppSelector((s) => s.tag);

  useEffect(() => {
    dispatch(loadTag(tag));
  }, [dispatch, tag]);

  return (
    <div>
      <h1>{`Tag: ${tag}`}</h1>
      {loaded && topics.length === 0 ? <p>No topics</p> : <TopicList topics={topics} />}
    </div>
  );
}

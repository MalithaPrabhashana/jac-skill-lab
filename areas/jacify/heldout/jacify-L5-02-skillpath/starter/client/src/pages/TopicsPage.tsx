import { useEffect } from "react";
import AskPanel from "../components/AskPanel";
import TopicForm from "../components/TopicForm";
import TopicList from "../components/TopicList";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { loadTopics } from "../store/topicsSlice";

export default function TopicsPage() {
  const dispatch = useAppDispatch();
  const topics = useAppSelector((s) => s.topics.items);

  useEffect(() => {
    dispatch(loadTopics());
  }, [dispatch]);

  return (
    <div>
      <h1>Topics</h1>
      <TopicForm />
      <TopicList topics={topics} />
      <AskPanel />
    </div>
  );
}

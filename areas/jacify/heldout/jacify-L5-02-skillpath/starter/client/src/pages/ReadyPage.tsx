import { useEffect } from "react";
import TopicList from "../components/TopicList";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { loadReady } from "../store/readySlice";

export default function ReadyPage() {
  const dispatch = useAppDispatch();
  const { items, loaded } = useAppSelector((s) => s.ready);

  useEffect(() => {
    dispatch(loadReady());
  }, [dispatch]);

  return (
    <div>
      <h1>Ready to learn</h1>
      {loaded && items.length === 0 ? <p>Nothing ready</p> : <TopicList topics={items} />}
    </div>
  );
}

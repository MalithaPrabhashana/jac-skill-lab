import { useEffect } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import LearnedToggle from "../components/LearnedToggle";
import NameLine from "../components/NameLine";
import PlanPanel from "../components/PlanPanel";
import PrerequisiteForm from "../components/PrerequisiteForm";
import ResourceForm from "../components/ResourceForm";
import ResourceList from "../components/ResourceList";
import TagLinks from "../components/TagLinks";
import TopicList from "../components/TopicList";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { deleteTopic, loadTopic, resetTopic } from "../store/topicSlice";

export default function TopicPage() {
  const { id = "" } = useParams();
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const { view, near, order, related } = useAppSelector((s) => s.topic);

  // Re-runs when the id changes: going from one topic to another reuses this page.
  useEffect(() => {
    dispatch(resetTopic());
    dispatch(loadTopic(id));
  }, [dispatch, id]);

  const remove = async () => {
    await dispatch(deleteTopic(id));
    navigate("/topics");
  };

  return (
    <div>
      <Link to="/topics">All topics</Link>
      <h1>{view?.name ?? ""}</h1>
      <p>{view?.summary ?? ""}</p>
      <p>{`Hours: ${view?.hours ?? 0}`}</p>
      <TagLinks tags={view?.tags ?? []} />
      <LearnedToggle topicId={id} learned={view?.learned ?? false} />
      <h2>Requires</h2>
      <TopicList topics={view?.requires ?? []} />
      <PrerequisiteForm topicId={id} />
      <h2>Unlocks</h2>
      <TopicList topics={view?.unlocks ?? []} />
      <NameLine label="Within two steps" names={near} />
      <NameLine label="Study order" names={order} />
      <NameLine label="Related" names={related} />
      <h2>Resources</h2>
      <ResourceList resources={view?.resources ?? []} />
      <ResourceForm topicId={id} />
      <PlanPanel topicId={id} />
      <button onClick={remove}>Remove topic</button>
    </div>
  );
}

import { useEffect } from "react";
import { Link, useNavigate, useParams } from "react-router-dom";
import ConnectForm from "../components/ConnectForm";
import FeedList from "../components/FeedList";
import JobAssignForm from "../components/JobAssignForm";
import PersonList from "../components/PersonList";
import PostForm from "../components/PostForm";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { deletePerson, loadPerson, resetPerson } from "../store/personSlice";

export default function PersonPage() {
  const { id = "" } = useParams();
  const dispatch = useAppDispatch();
  const navigate = useNavigate();
  const { view, suggested, posts } = useAppSelector((s) => s.person);

  // Re-runs when the id changes: going from one person to another reuses this page.
  useEffect(() => {
    dispatch(resetPerson());
    dispatch(loadPerson(id));
  }, [dispatch, id]);

  const remove = async () => {
    await dispatch(deletePerson(id));
    navigate("/people");
  };

  const skillsText = view && view.skills.length ? view.skills.join(", ") : "none";
  const jobText = view && view.company ? `${view.title} at ${view.company}` : "none";

  return (
    <div>
      <Link to="/people">All people</Link>
      <h1>{view?.name ?? ""}</h1>
      <p>{view?.headline ?? ""}</p>
      <p>{"Skills: " + skillsText}</p>
      <p>{"Works at: " + jobText}</p>
      <h2>Connections</h2>
      <PersonList people={view?.connections ?? []} />
      <p>{"Suggested: " + (suggested.length ? suggested.join(", ") : "none")}</p>
      <ConnectForm personId={id} />
      <JobAssignForm personId={id} />
      <PostForm personId={id} />
      <h2>Feed</h2>
      <FeedList posts={posts} />
      <button onClick={remove}>Remove person</button>
    </div>
  );
}

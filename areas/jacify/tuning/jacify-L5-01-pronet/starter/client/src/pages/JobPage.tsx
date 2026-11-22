import { useEffect } from "react";
import { Link, useParams } from "react-router-dom";
import FitPanel from "../components/FitPanel";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { loadJob, resetJob } from "../store/jobSlice";

export default function JobPage() {
  const { id = "" } = useParams();
  const dispatch = useAppDispatch();
  const job = useAppSelector((s) => s.job.view);

  useEffect(() => {
    dispatch(resetJob());
    dispatch(loadJob(id));
  }, [dispatch, id]);

  return (
    <div>
      <Link to="/jobs">All jobs</Link>
      <h1>{job?.title ?? ""}</h1>
      <p>{job?.company ?? ""}</p>
      <p>{job?.description ?? ""}</p>
      <FitPanel jobId={id} />
    </div>
  );
}

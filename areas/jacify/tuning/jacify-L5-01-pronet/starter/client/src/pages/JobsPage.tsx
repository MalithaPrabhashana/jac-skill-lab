import { useEffect } from "react";
import { Link } from "react-router-dom";
import JobForm from "../components/JobForm";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { fetchJobs } from "../store/jobsSlice";

export default function JobsPage() {
  const dispatch = useAppDispatch();
  const jobs = useAppSelector((s) => s.jobs.items);

  useEffect(() => {
    dispatch(fetchJobs());
  }, [dispatch]);

  return (
    <div>
      <h1>Jobs</h1>
      <JobForm />
      <ul>
        {jobs.map((j) => (
          <li key={j.id}>
            <Link to={`/jobs/${j.id}`}>{j.title}</Link>
          </li>
        ))}
      </ul>
    </div>
  );
}

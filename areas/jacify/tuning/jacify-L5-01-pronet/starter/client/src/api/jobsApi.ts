import { http, statusOf } from "./http";
import { Fit, JobSummary, JobView } from "./types";

export async function listJobs(): Promise<JobSummary[]> {
  return (await http.get<JobSummary[]>("/jobs")).data;
}

export async function addJob(title: string, company: string, description: string): Promise<JobSummary | null> {
  try {
    return (await http.post<JobSummary>("/jobs", { title, company, description })).data;
  } catch (e) {
    if (statusOf(e) === 400) return null;
    throw e;
  }
}

export async function getJob(id: string): Promise<JobView | null> {
  try {
    return (await http.get<JobView>(`/jobs/${encodeURIComponent(id)}`)).data;
  } catch (e) {
    if (statusOf(e) === 404) return null;
    throw e;
  }
}

export async function jobFit(jobId: string, personId: string): Promise<Fit | null> {
  return (await http.post<Fit | null>(`/jobs/${encodeURIComponent(jobId)}/fit`, { person_id: personId })).data;
}

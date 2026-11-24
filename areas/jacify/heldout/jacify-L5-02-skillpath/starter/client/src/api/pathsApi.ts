import { http, statusOf } from "./http";
import { TopicSummary } from "./types";

const enc = encodeURIComponent;

export async function addPrerequisite(id: string, requiresId: string): Promise<boolean> {
  try {
    await http.post(`/topics/${enc(id)}/prerequisites`, { requires_id: requiresId });
    return true;
  } catch (e) {
    if (statusOf(e) === 409) return false;
    throw e;
  }
}

export async function removePrerequisite(id: string, requiresId: string): Promise<boolean> {
  try {
    await http.delete(`/topics/${enc(id)}/prerequisites/${enc(requiresId)}`);
    return true;
  } catch (e) {
    if (statusOf(e) === 404) return false;
    throw e;
  }
}

export async function prerequisites(id: string, depth: number): Promise<string[]> {
  return (await http.get<string[]>(`/topics/${enc(id)}/prerequisites`, { params: { depth } })).data;
}

export async function studyOrder(id: string): Promise<string[]> {
  return (await http.get<string[]>(`/topics/${enc(id)}/study-order`)).data;
}

export async function related(id: string): Promise<string[]> {
  return (await http.get<string[]>(`/topics/${enc(id)}/related`)).data;
}

export async function ready(): Promise<TopicSummary[]> {
  return (await http.get<TopicSummary[]>("/ready")).data;
}

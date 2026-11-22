import { http, statusOf } from "./http";
import { PersonSummary, PersonView, PostView } from "./types";

export async function listPeople(): Promise<PersonSummary[]> {
  return (await http.get<PersonSummary[]>("/people")).data;
}

export async function addPerson(name: string, headline: string, skills: string[]): Promise<PersonSummary | null> {
  try {
    return (await http.post<PersonSummary>("/people", { name, headline, skills })).data;
  } catch (e) {
    if (statusOf(e) === 409) return null;
    throw e;
  }
}

export async function getPerson(id: string): Promise<PersonView | null> {
  try {
    return (await http.get<PersonView>(`/people/${encodeURIComponent(id)}`)).data;
  } catch (e) {
    if (statusOf(e) === 404) return null;
    throw e;
  }
}

export async function removePerson(id: string): Promise<boolean> {
  try {
    await http.delete(`/people/${encodeURIComponent(id)}`);
    return true;
  } catch (e) {
    if (statusOf(e) === 404) return false;
    throw e;
  }
}

export async function connect(id: string, targetId: string): Promise<boolean> {
  try {
    await http.post(`/people/${encodeURIComponent(id)}/connections`, { target_id: targetId });
    return true;
  } catch (e) {
    if (statusOf(e) === 409) return false;
    throw e;
  }
}

export async function setJob(id: string, company: string, title: string): Promise<boolean> {
  try {
    await http.put(`/people/${encodeURIComponent(id)}/job`, { company, title });
    return true;
  } catch (e) {
    if (statusOf(e) === 400) return false;
    throw e;
  }
}

export async function suggestions(id: string): Promise<string[]> {
  return (await http.get<string[]>(`/people/${encodeURIComponent(id)}/suggestions`)).data;
}

export async function addPost(id: string, text: string): Promise<boolean> {
  try {
    await http.post(`/people/${encodeURIComponent(id)}/posts`, { text });
    return true;
  } catch (e) {
    if (statusOf(e) === 400) return false;
    throw e;
  }
}

export async function feed(id: string): Promise<PostView[]> {
  return (await http.get<PostView[]>(`/people/${encodeURIComponent(id)}/feed`)).data;
}

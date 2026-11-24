import { http, statusOf } from "./http";
import { TopicSummary, TopicView } from "./types";

const enc = encodeURIComponent;

export async function listTopics(): Promise<TopicSummary[]> {
  return (await http.get<TopicSummary[]>("/topics")).data;
}

export async function addTopic(
  name: string,
  summary: string,
  hours: number,
  tags: string[],
): Promise<TopicSummary | null> {
  try {
    return (await http.post<TopicSummary>("/topics", { name, summary, hours, tags })).data;
  } catch (e) {
    if (statusOf(e) === 409 || statusOf(e) === 422) return null;
    throw e;
  }
}

export async function getTopic(id: string): Promise<TopicView | null> {
  try {
    return (await http.get<TopicView>(`/topics/${enc(id)}`)).data;
  } catch (e) {
    if (statusOf(e) === 404) return null;
    throw e;
  }
}

export async function removeTopic(id: string): Promise<boolean> {
  try {
    await http.delete(`/topics/${enc(id)}`);
    return true;
  } catch (e) {
    if (statusOf(e) === 404) return false;
    throw e;
  }
}

export async function setLearned(id: string, learned: boolean): Promise<boolean> {
  try {
    await http.put(`/topics/${enc(id)}/learned`, { learned });
    return true;
  } catch (e) {
    if (statusOf(e) === 404) return false;
    throw e;
  }
}

export async function addResource(id: string, title: string, url: string): Promise<boolean> {
  try {
    await http.post(`/topics/${enc(id)}/resources`, { title, url });
    return true;
  } catch (e) {
    if (statusOf(e) === 400) return false;
    throw e;
  }
}

export async function tagged(tag: string): Promise<TopicSummary[]> {
  return (await http.get<TopicSummary[]>(`/tags/${enc(tag)}/topics`)).data;
}

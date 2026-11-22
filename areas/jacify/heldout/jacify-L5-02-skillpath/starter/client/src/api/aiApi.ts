import { http } from "./http";
import { Plan } from "./types";

export async function studyPlan(topicId: string): Promise<Plan | null> {
  return (await http.post<Plan | null>(`/topics/${encodeURIComponent(topicId)}/plan`)).data;
}

export async function ask(question: string): Promise<string> {
  return (await http.post<{ answer: string }>("/ai/ask", { question })).data.answer;
}

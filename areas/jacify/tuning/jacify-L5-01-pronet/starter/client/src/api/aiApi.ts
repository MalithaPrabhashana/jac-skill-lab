import { http } from "./http";

export async function ask(question: string): Promise<string> {
  return (await http.post<{ answer: string }>("/ai/ask", { question })).data.answer;
}

import { Tool } from "../chain/tool";
import { ToolCallingAgent } from "../chain/toolAgent";
import { ChatModel } from "../llm/chatModel";

export const ASK_INSTRUCTION = "Answer a question about the user's learning plan.";

export async function answerQuestion(
  model: ChatModel,
  question: string,
  tools: Tool[],
  maxIterations: number,
): Promise<string> {
  const agent = new ToolCallingAgent(model, tools, maxIterations);
  return agent.run([
    { role: "system", content: ASK_INSTRUCTION },
    { role: "user", content: question },
  ]);
}

import { LLMChain } from "../chain/llmChain";
import { StructuredOutputParser } from "../chain/outputParser";
import { ChatPromptTemplate } from "../chain/promptTemplate";
import { ChatModel } from "../llm/chatModel";
import { Plan, PlanRequest } from "../types";

export const PLAN_INSTRUCTION = "Plan the study sessions for learning a topic.";
export const HOURS_DESCRIPTION = "Total hours of study the plan needs.";

const prompt = ChatPromptTemplate.fromMessages([
  ["system", `${PLAN_INSTRUCTION}\n\n{format_instructions}`],
  [
    "user",
    "Topic: {name}\nSummary: {summary}\nEstimated hours: {hours}\n\n" +
      "Still to learn first, in order: {still_to_learn}",
  ],
]);

export const planParser = new StructuredOutputParser<Plan>({
  sessions: { type: "string[]", description: "One line per study session, in order." },
  hours: { type: "integer", description: HOURS_DESCRIPTION },
});

export async function planStudy(model: ChatModel, req: PlanRequest, maxRetries: number): Promise<Plan> {
  const chain = new LLMChain(prompt, model, planParser, maxRetries);
  const plan = await chain.invoke({
    name: req.topic.name,
    summary: req.topic.summary,
    hours: req.topic.hours,
    still_to_learn: req.still_to_learn.length ? req.still_to_learn : "nothing",
  });
  return { sessions: plan.sessions, hours: plan.hours };
}

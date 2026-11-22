import { LLMChain } from "../chain/llmChain";
import { StructuredOutputParser } from "../chain/outputParser";
import { ChatPromptTemplate } from "../chain/promptTemplate";
import { ChatModel } from "../llm/chatModel";
import { Fit, FitRequest } from "../types";

export const FIT_INSTRUCTION = "Rate how well a person fits a job.";
export const SCORE_DESCRIPTION = "From 0 to 100, how well the person fits the job.";

const prompt = ChatPromptTemplate.fromMessages([
  ["system", `${FIT_INSTRUCTION}\n\n{format_instructions}`],
  [
    "user",
    "Job title: {job_title}\nCompany: {company}\nDescription: {description}\n\n" +
      "Person: {name}\nHeadline: {headline}\nSkills: {skills}",
  ],
]);

export const fitParser = new StructuredOutputParser<Fit>({
  score: { type: "integer", description: SCORE_DESCRIPTION },
  reasons: { type: "string[]", description: "Short reasons for the score." },
});

export async function rateFit(model: ChatModel, req: FitRequest, maxRetries: number): Promise<Fit> {
  const chain = new LLMChain(prompt, model, fitParser, maxRetries);
  const fit = await chain.invoke({
    job_title: req.job.title,
    company: req.job.company,
    description: req.job.description,
    name: req.person.name,
    headline: req.person.headline,
    skills: req.person.skills,
  });
  return { score: fit.score, reasons: fit.reasons };
}

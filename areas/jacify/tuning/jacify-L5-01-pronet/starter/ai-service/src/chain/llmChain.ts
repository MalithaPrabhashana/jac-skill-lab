import { ChatMessage, ChatModel } from "../llm/chatModel";
import { logger } from "../logger";
import { OutputParser, OutputParserException } from "./outputParser";
import { ChatPromptTemplate } from "./promptTemplate";

// prompt -> model -> parser, re-asking the model when its answer does not parse.
export class LLMChain<T> {
  constructor(
    private readonly prompt: ChatPromptTemplate,
    private readonly model: ChatModel,
    private readonly parser: OutputParser<T>,
    private readonly maxRetries = 2,
  ) {}

  async invoke(values: Record<string, unknown>): Promise<T> {
    const messages: ChatMessage[] = this.prompt.formatMessages({
      ...values,
      format_instructions: this.parser.getFormatInstructions(),
    });
    let lastError: OutputParserException | undefined;
    for (let attempt = 0; attempt <= this.maxRetries; attempt++) {
      const result = await this.model.invoke(messages);
      try {
        return this.parser.parse(result.content);
      } catch (e) {
        if (!(e instanceof OutputParserException)) throw e;
        lastError = e;
        logger.warn("unparseable model output, retrying", { attempt, error: e.message });
        messages.push({ role: "assistant", content: result.content });
        messages.push({
          role: "user",
          content: `Your answer could not be parsed (${e.message}). ${this.parser.getFormatInstructions()}`,
        });
      }
    }
    throw lastError ?? new OutputParserException("no output", "");
  }
}

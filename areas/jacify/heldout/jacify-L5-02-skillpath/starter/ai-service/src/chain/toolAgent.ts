import { ChatMessage, ChatModel } from "../llm/chatModel";
import { logger } from "../logger";
import { Tool } from "./tool";

export class AgentLoopError extends Error {}

// The model answers, or asks for tools; tool results go back until it answers in text.
export class ToolCallingAgent {
  constructor(
    private readonly model: ChatModel,
    private readonly tools: Tool[],
    private readonly maxIterations = 5,
  ) {}

  async run(messages: ChatMessage[]): Promise<string> {
    const byName = new Map(this.tools.map((t) => [t.spec.name, t]));
    const history = [...messages];
    for (let i = 0; i < this.maxIterations; i++) {
      const result = await this.model.invoke(history, { tools: this.tools.map((t) => t.spec) });
      if (result.toolCalls.length === 0) return result.content;
      history.push({ role: "assistant", content: result.content, toolCalls: result.toolCalls });
      for (const call of result.toolCalls) {
        const tool = byName.get(call.name);
        let output: unknown;
        if (!tool) {
          output = { error: `unknown tool ${call.name}` };
        } else {
          logger.debug("tool call", { tool: call.name, args: call.arguments });
          output = await tool.call(call.arguments);
        }
        history.push({ role: "tool", toolCallId: call.id, content: JSON.stringify(output) });
      }
    }
    throw new AgentLoopError(`no answer after ${this.maxIterations} steps`);
  }
}

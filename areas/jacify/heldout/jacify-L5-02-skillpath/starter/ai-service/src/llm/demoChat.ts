import { ChatMessage, ChatModel, ChatResult, ToolSpec } from "./chatModel";

// Demo mode: replays canned answers in order, cycling, and records what it was sent.
export class DemoChatModel implements ChatModel {
  readonly name = "demo";
  readonly seen: ChatMessage[][] = [];
  readonly seenTools: (ToolSpec[] | undefined)[] = [];
  private next = 0;

  constructor(private readonly answers: (string | ChatResult)[]) {}

  async invoke(messages: ChatMessage[], options: { tools?: ToolSpec[] } = {}): Promise<ChatResult> {
    this.seen.push(messages.map((m) => ({ ...m })));
    this.seenTools.push(options.tools);
    const answer = this.answers[this.next % this.answers.length];
    this.next += 1;
    return typeof answer === "string" ? { content: answer, toolCalls: [] } : answer;
  }
}

export const DEMO_PLAN_ANSWER = JSON.stringify({ sessions: ["Demo session."], hours: 3 });
export const DEMO_ASK_ANSWER = "A demo answer.";

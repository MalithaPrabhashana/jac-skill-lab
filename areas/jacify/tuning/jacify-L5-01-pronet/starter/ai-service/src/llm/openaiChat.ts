import { ChatMessage, ChatModel, ChatResult, ModelError, ToolCall, ToolSpec } from "./chatModel";

interface OpenAiOptions {
  apiKey: string;
  baseUrl: string;
  model: string;
  temperature: number;
  fetchImpl?: typeof fetch;
}

// A chat-completions client: messages and tools in, text or tool calls out.
export class OpenAiChatModel implements ChatModel {
  readonly name: string;

  constructor(private readonly opts: OpenAiOptions) {
    this.name = `openai:${opts.model}`;
  }

  private toWire(m: ChatMessage): Record<string, unknown> {
    if (m.role === "tool") return { role: "tool", content: m.content, tool_call_id: m.toolCallId };
    if (m.role === "assistant" && m.toolCalls?.length) {
      return {
        role: "assistant",
        content: m.content || null,
        tool_calls: m.toolCalls.map((c) => ({
          id: c.id,
          type: "function",
          function: { name: c.name, arguments: JSON.stringify(c.arguments) },
        })),
      };
    }
    return { role: m.role, content: m.content };
  }

  async invoke(messages: ChatMessage[], options: { tools?: ToolSpec[] } = {}): Promise<ChatResult> {
    const body: Record<string, unknown> = {
      model: this.opts.model,
      temperature: this.opts.temperature,
      messages: messages.map((m) => this.toWire(m)),
    };
    if (options.tools?.length) {
      body.tools = options.tools.map((t) => ({
        type: "function",
        function: { name: t.name, description: t.description, parameters: t.parameters },
      }));
    }
    const doFetch = this.opts.fetchImpl ?? fetch;
    const resp = await doFetch(`${this.opts.baseUrl}/chat/completions`, {
      method: "POST",
      headers: { "Content-Type": "application/json", Authorization: `Bearer ${this.opts.apiKey}` },
      body: JSON.stringify(body),
    });
    if (!resp.ok) throw new ModelError(`model call failed: ${resp.status} ${await resp.text()}`, resp.status);
    const data = (await resp.json()) as any;
    const msg = data?.choices?.[0]?.message;
    if (!msg) throw new ModelError("model returned no choices");
    const toolCalls: ToolCall[] = (msg.tool_calls ?? []).map((c: any) => ({
      id: String(c.id),
      name: String(c.function?.name),
      arguments: safeArgs(c.function?.arguments),
    }));
    return { content: typeof msg.content === "string" ? msg.content : "", toolCalls };
  }
}

function safeArgs(raw: unknown): Record<string, unknown> {
  if (typeof raw !== "string") return {};
  try {
    const parsed = JSON.parse(raw);
    return parsed && typeof parsed === "object" ? parsed : {};
  } catch {
    return {};
  }
}

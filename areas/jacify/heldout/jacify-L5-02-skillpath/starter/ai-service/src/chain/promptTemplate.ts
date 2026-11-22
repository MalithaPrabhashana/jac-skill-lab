import { ChatMessage, Role } from "../llm/chatModel";

// "{name}" placeholders filled from a values object; a missing value is an error, not "undefined".
export class PromptTemplate {
  constructor(readonly template: string) {}

  get variables(): string[] {
    return [...this.template.matchAll(/\{([a-z_][a-z0-9_]*)\}/gi)].map((m) => m[1]);
  }

  format(values: Record<string, unknown>): string {
    return this.template.replace(/\{([a-z_][a-z0-9_]*)\}/gi, (_all, key: string) => {
      if (!(key in values)) throw new Error(`prompt variable missing: ${key}`);
      const v = values[key];
      return Array.isArray(v) ? v.join(", ") : String(v);
    });
  }
}

export class ChatPromptTemplate {
  constructor(private readonly parts: [Role, PromptTemplate][]) {}

  static fromMessages(parts: [Role, string][]): ChatPromptTemplate {
    return new ChatPromptTemplate(parts.map(([role, t]) => [role, new PromptTemplate(t)]));
  }

  formatMessages(values: Record<string, unknown>): ChatMessage[] {
    return this.parts.map(([role, t]) => ({ role, content: t.format(values) }));
  }
}

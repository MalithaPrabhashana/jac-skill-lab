import { ToolSpec } from "../llm/chatModel";

export interface Tool {
  spec: ToolSpec;
  call(args: Record<string, unknown>): Promise<unknown>;
}

export function stringParam(name: string, description: string): Record<string, unknown> {
  return {
    type: "object",
    properties: { [name]: { type: "string", description } },
    required: [name],
  };
}

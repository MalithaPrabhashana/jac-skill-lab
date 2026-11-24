export class OutputParserException extends Error {
  constructor(message: string, readonly llmOutput: string) {
    super(message);
    this.name = "OutputParserException";
  }
}

export interface OutputParser<T> {
  parse(text: string): T;
  getFormatInstructions(): string;
}

export type FieldType = "integer" | "string" | "string[]";

export interface FieldSpec {
  type: FieldType;
  description: string;
}

// Parses a JSON object out of the model's text (fenced or bare) and checks each field's type.
export class StructuredOutputParser<T> implements OutputParser<T> {
  constructor(private readonly fields: Record<string, FieldSpec>) {}

  getFormatInstructions(): string {
    const lines = Object.entries(this.fields).map(
      ([name, f]) => `- "${name}" (${f.type === "string[]" ? "array of strings" : f.type}): ${f.description}`,
    );
    return ["Reply with only a JSON object with these fields:", ...lines].join("\n");
  }

  parse(text: string): T {
    const body = extractJson(text);
    let data: unknown;
    try {
      data = JSON.parse(body);
    } catch (e) {
      throw new OutputParserException(`not JSON: ${(e as Error).message}`, text);
    }
    if (!data || typeof data !== "object" || Array.isArray(data)) {
      throw new OutputParserException("expected a JSON object", text);
    }
    const obj = data as Record<string, unknown>;
    for (const [name, f] of Object.entries(this.fields)) {
      if (!checkType(obj[name], f.type)) throw new OutputParserException(`field "${name}" is not ${f.type}`, text);
    }
    return obj as T;
  }
}

function extractJson(text: string): string {
  const fenced = text.match(/```(?:json)?\s*([\s\S]*?)```/);
  if (fenced) return fenced[1].trim();
  const start = text.indexOf("{");
  const end = text.lastIndexOf("}");
  return start >= 0 && end > start ? text.slice(start, end + 1) : text.trim();
}

function checkType(v: unknown, t: FieldType): boolean {
  if (t === "integer") return typeof v === "number" && Number.isInteger(v);
  if (t === "string") return typeof v === "string";
  return Array.isArray(v) && v.every((x) => typeof x === "string");
}

// Mirrors server/app/schemas.
export interface TokenOut {
  access_token: string;
  token_type: string;
}

export interface TopicSummary {
  id: string;
  name: string;
  learned: boolean;
}

export interface Resource {
  title: string;
  url: string;
}

export interface TopicView {
  id: string;
  name: string;
  summary: string;
  hours: number;
  tags: string[];
  learned: boolean;
  requires: TopicSummary[];
  unlocks: TopicSummary[];
  resources: Resource[];
}

export interface Plan {
  sessions: string[];
  hours: number;
}

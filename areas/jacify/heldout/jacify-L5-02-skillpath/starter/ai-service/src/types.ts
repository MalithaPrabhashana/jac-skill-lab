export interface TopicInput {
  name: string;
  summary: string;
  hours: number;
}

export interface PlanRequest {
  topic: TopicInput;
  // Names of the topics still to learn before this one, in study order.
  still_to_learn: string[];
}

export interface Plan {
  sessions: string[];
  hours: number;
}

export interface AskRequest {
  question: string;
}

export interface AskResponse {
  answer: string;
}

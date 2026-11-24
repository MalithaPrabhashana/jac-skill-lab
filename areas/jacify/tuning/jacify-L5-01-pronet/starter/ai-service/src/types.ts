export interface JobInput {
  title: string;
  company: string;
  description: string;
}

export interface PersonInput {
  name: string;
  headline: string;
  skills: string[];
}

export interface FitRequest {
  job: JobInput;
  person: PersonInput;
}

export interface Fit {
  score: number;
  reasons: string[];
}

export interface AskRequest {
  question: string;
}

export interface AskResponse {
  answer: string;
}

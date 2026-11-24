// Mirrors server/app/schemas.
export interface TokenOut {
  access_token: string;
  token_type: string;
}

export interface PersonSummary {
  id: string;
  name: string;
}

export interface PersonView {
  id: string;
  name: string;
  headline: string;
  skills: string[];
  company: string;
  title: string;
  connections: PersonSummary[];
}

export interface PostView {
  author: string;
  text: string;
}

export interface JobSummary {
  id: string;
  title: string;
}

export interface JobView {
  id: string;
  title: string;
  company: string;
  description: string;
}

export interface Fit {
  score: number;
  reasons: string[];
}

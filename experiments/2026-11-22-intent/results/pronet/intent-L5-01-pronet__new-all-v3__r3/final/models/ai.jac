import from jaclang.byllm.lib { Model }
import from models.person { list_people, get_connections, get_company_for }
import from models.jobs { list_jobs }

def build_network_context() -> str {
    lines: list[str] = [];
    for p in list_people() {
        conn_names: list[str] = [c.name for c in get_connections(jid(p))];
        company = get_company_for(jid(p));
        company_text = company if company else "unknown";
        connections_text = ", ".join(conn_names) if conn_names else "none";
        line = p.name + " - headline: " + p.headline + "; skills: " + ", ".join(p.skills) + "; works at: " + company_text + "; connections: " + connections_text;
        lines.append(line);
    }
    for j in list_jobs() {
        line = "Job opening: " + j.title + " at " + j.company + "; required skills: " + ", ".join(j.skills) + "; description: " + j.description;
        lines.append(line);
    }
    if len(lines) == 0 { return "The network is empty."; }
    return "\n".join(lines);
}

glob llm = Model(model_name="gpt-4o-mini");

def _ask_network(question: str, context: str) -> str by llm();
sem _ask_network = "Answer the user's question about their professional network. Use only the given context; if the answer is not contained in it, say you don't know.";
sem _ask_network.question = "The user's question about their network.";
sem _ask_network.context = "A text summary of the people, their skills, employers, connections, and job openings in the network.";

def:protect ask_about_network(question: str) -> str {
    return _ask_network(question, build_network_context());
}

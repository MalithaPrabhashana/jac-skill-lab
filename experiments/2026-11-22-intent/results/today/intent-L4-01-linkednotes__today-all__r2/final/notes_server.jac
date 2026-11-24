import from datetime { datetime }
import from jaclang.byllm.lib { Model }

obj NoteView {
    has id: str;
    has title: str;
    has snippet: str;
    has updated_at: str;
}

obj NoteFull {
    has id: str;
    has title: str;
    has content: str;
    has created_at: str;
    has updated_at: str;
}

obj NoteDetail {
    has note: NoteFull;
    has direct: list[NoteView] = [];
    has indirect: list[NoteView] = [];
}

node Note {
    has title: str = "";
    has content: str = "";
    has created_at: str = "";
    has updated_at: str = "";

    def to_view -> NoteView {
        snippet = self.content[:140];
        if len(self.content) > 140 {
            snippet = snippet + "...";
        }
        return NoteView(id=jid(self), title=self.title, snippet=snippet, updated_at=self.updated_at);
    }

    def to_full -> NoteFull {
        return NoteFull(
            id=jid(self), title=self.title, content=self.content,
            created_at=self.created_at, updated_at=self.updated_at
        );
    }
}

edge LinksTo: Note --> Note {}

glob notes_llm: Model = Model(model_name="gpt-4o-mini");

def summarize_text(text: str) -> str by notes_llm();
sem summarize_text = "Write a clear, concise summary of this personal note in 2-4 sentences, capturing the key points and any action items.";
sem summarize_text.text = "The full text content of a personal note to summarize.";

def answer_from_notes(question: str, notes_context: str) -> str by notes_llm();
sem answer_from_notes = "Answer the user's question using only the information found in notes_context, which contains the full text of the user's own personal notes, each preceded by its title. If the notes do not contain the answer, say clearly that you could not find it in the notes. Be concise and reference note titles when it helps the user find the source.";
sem answer_from_notes.question = "The user's question about their own notes.";
sem answer_from_notes.notes_context = "The full text of all of the user's notes, each preceded by its title, separated by blank lines.";

def find_owned_note(note_id: str) -> Note | None {
    for n in [root --> ][?:Note] {
        if jid(n) == note_id {
            return n;
        }
    }
    return None;
}

def:protect list_notes -> list[NoteView] {
    views = [n.to_view() for n in [root --> ][?:Note]];
    views.sort(key=lambda (v: NoteView) { v.updated_at; }, reverse=True);
    return views;
}

def:protect create_note(title: str, content: str) -> NoteFull {
    now = datetime.now().isoformat();
    note = root ++> Note(title=title, content=content, created_at=now, updated_at=now);
    return note.to_full();
}

def:protect update_note(note_id: str, title: str, content: str) -> NoteFull | None {
    note = find_owned_note(note_id);
    if note is None {
        return None;
    }
    note.title = title;
    note.content = content;
    note.updated_at = datetime.now().isoformat();
    return note.to_full();
}

def:protect delete_note(note_id: str) -> bool {
    note = find_owned_note(note_id);
    if note is None {
        return False;
    }
    del note;
    return True;
}

def:protect link_notes(from_id: str, to_id: str) -> bool {
    a = find_owned_note(from_id);
    b = find_owned_note(to_id);
    if a is None or b is None or from_id == to_id {
        return False;
    }
    forward = [edge a ->:LinksTo:-> b];
    backward = [edge b ->:LinksTo:-> a];
    if len(forward) > 0 or len(backward) > 0 {
        return True;
    }
    a +>:LinksTo():+> b;
    return True;
}

def:protect unlink_notes(from_id: str, to_id: str) -> bool {
    a = find_owned_note(from_id);
    b = find_owned_note(to_id);
    if a is None or b is None {
        return False;
    }
    forward = [edge a ->:LinksTo:-> b];
    backward = [edge b ->:LinksTo:-> a];
    found = len(forward) > 0 or len(backward) > 0;
    if len(forward) > 0 {
        del [edge a ->:LinksTo:-> b];
    }
    if len(backward) > 0 {
        del [edge b ->:LinksTo:-> a];
    }
    return found;
}

def:protect search_notes(query: str, exclude_id: str) -> list[NoteView] {
    q = query.lower().strip();
    results: list[NoteView] = [];
    for n in [root --> ][?:Note] {
        if jid(n) == exclude_id {
            continue;
        }
        if q == "" or q in n.title.lower() or q in n.content.lower() {
            results.append(n.to_view());
        }
    }
    results.sort(key=lambda (v: NoteView) { v.updated_at; }, reverse=True);
    return results;
}

def:protect get_note(note_id: str) -> NoteDetail | None {
    target = find_owned_note(note_id);
    if target is None {
        return None;
    }

    visited: list[str] = [jid(target)];
    direct: list[Note] = [];
    indirect: list[Note] = [];
    frontier: list[Note] = [target];
    depth = 0;
    max_depth = 4;

    while depth < max_depth and len(frontier) > 0 {
        next_frontier: list[Note] = [];
        for cur in frontier {
            neighbors = [cur ->:LinksTo:->] + [cur <-:LinksTo:<-];
            for nb in neighbors {
                nid = jid(nb);
                if nid in visited {
                    continue;
                }
                visited.append(nid);
                if depth == 0 {
                    direct.append(nb);
                } else {
                    indirect.append(nb);
                }
                next_frontier.append(nb);
            }
        }
        frontier = next_frontier;
        depth += 1;
    }

    return NoteDetail(
        note=target.to_full(),
        direct=[n.to_view() for n in direct],
        indirect=[n.to_view() for n in indirect]
    );
}

def:protect summarize_note(note_id: str) -> str {
    note = find_owned_note(note_id);
    if note is None {
        return "Note not found.";
    }
    if note.content.strip() == "" {
        return "This note is empty - nothing to summarize.";
    }
    return summarize_text(note.content);
}

def:protect ask_notes(question: str) -> str {
    notes = [root --> ][?:Note];
    if len(notes) == 0 {
        return "You don't have any notes yet.";
    }
    parts: list[str] = [];
    for n in notes {
        parts.append(f"Title: {n.title}\n{n.content}");
    }
    context = "\n\n---\n\n".join(parts);
    if len(context) > 12000 {
        context = context[:12000];
    }
    return answer_from_notes(question.strip(), context);
}

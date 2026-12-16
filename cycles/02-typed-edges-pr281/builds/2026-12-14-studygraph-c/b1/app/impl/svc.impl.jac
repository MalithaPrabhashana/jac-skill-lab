impl new_id -> str {
    return uuid.uuid4().hex;
}

impl ai_reason(err: Exception) -> str {
    text = str(err).lower();
    if "401" in text or "api key" in text or "api_key" in text or "unauthorized" in text {
        return "The AI service rejected the app's API key. Please check the key and try again.";
    }
    if "429" in text or "rate limit" in text or "quota" in text {
        return "The AI service is busy or over its limit right now. Wait a moment and try again.";
    }
    if "timeout" in text or "timed out" in text {
        return "The AI took too long to respond. Please try again.";
    }
    if "connect" in text or "network" in text or "resolve" in text {
        return "The app could not reach the AI service. Check the connection and try again.";
    }
    if "context" in text and "length" in text {
        return "This was too long for the AI to handle in one go. Try a shorter request.";
    }
    return "Something went wrong on the AI's side. Please try again.";
}

impl now -> float {
    return time.time();
}

impl clean_name(text: str, most: int) -> str {
    return " ".join(text.split())[:most];
}

impl note_kind(ctype: str) -> str {
    if ctype == "application/pdf" {
        return "pdf";
    }
    if ctype.startswith("image/") {
        return "image";
    }
    return "text";
}

impl find_course(course_id: str) -> Course {
    for c in [root ->:HasCourse:->] {
        if c.uid == course_id {
            return c;
        }
    }
    raise RemoteRejected(detail="That course was not found.");
}

impl find_note(note_id: str) -> tuple[Course, Note] {
    for c in [root ->:HasCourse:->] {
        for n in [c ->:HasNote:->] {
            if n.uid == note_id {
                return (c, n);
            }
        }
    }
    raise RemoteRejected(detail="That note was not found.");
}

impl note_info(c: Course, n: Note) -> NoteInfo {
    status = n.status;
    if status == "processing" and n.uid not in running {
        status = "interrupted";
    }
    return NoteInfo(
        id=n.uid,
        course_id=c.uid,
        title=n.title,
        kind=n.kind,
        status=status,
        error=n.error,
        created=n.created,
        size=n.size,
        chars=len(n.text),
        concept_count=len([n <-:FromNote:<-]),
        excerpt=" ".join(n.text.split())[:220],
        file=n.file,
    );
}

impl course_info(c: Course) -> CourseInfo {
    notes = [c ->:HasNote:->];
    concepts = [c ->:HasConcept:->];
    t = now();
    mastery = sum([k.mastery for k in concepts]) / len(concepts) if len(concepts) > 0 else 0.0;
    return CourseInfo(
        id=c.uid,
        name=c.name,
        description=c.description,
        created=c.created,
        note_count=len(notes),
        concept_count=len(concepts),
        mastery=mastery,
        due_count=len([k for k in concepts if k.next_review <= t]),
    );
}

impl list_courses -> list[CourseInfo] {
    courses = sorted([root ->:HasCourse:->], key=lambda (c: Course) -> float { c.created });
    return [course_info(c) for c in courses];
}

impl get_course(course_id: str) -> CourseInfo {
    return course_info(find_course(course_id));
}

impl create_course(name: str, description: str = "") -> CourseInfo {
    title = clean_name(name, 80);
    if title == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c = Course(uid=new_id(), name=title, description=clean_name(description, 300), created=now());
    root +>:HasCourse:+> c;
    return course_info(c);
}

impl update_course(course_id: str, name: str, description: str = "") -> CourseInfo {
    c = find_course(course_id);
    title = clean_name(name, 80);
    if title == "" {
        raise RemoteRejected(detail="Give the course a name.");
    }
    c.name = title;
    c.description = clean_name(description, 300);
    return course_info(c);
}

impl delete_course(course_id: str) -> Outcome {
    c = find_course(course_id);
    for x in [c -->] {
        del x;
    }
    del c;
    return Outcome(ok=True);
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = find_course(course_id);
    notes = sorted([c ->:HasNote:->], key=lambda (n: Note) -> float { -n.created });
    return [note_info(c, n) for n in notes];
}

impl get_note(note_id: str) -> NoteDetail {
    (c, n) = find_note(note_id);
    return NoteDetail(
        note=note_info(c, n), text=n.text, concepts=sorted([k.name for k in [n <-:FromNote:<-]])
    );
}

impl delete_note(note_id: str) -> Outcome {
    (c, n) = find_note(note_id);
    if n.uid in running {
        raise RemoteRejected(
            detail="Wait for these notes to finish processing before deleting them."
        );
    }
    del n;
    drop_orphans(c);
    return Outcome(ok=True);
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = find_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="The note is empty.");
    }
    name = clean_name(title, 120) or clean_name(body.split("\n")[0], 60);
    n = Note(
        uid=new_id(),
        title=name,
        kind="text",
        text=body,
        status="uploaded",
        created=now(),
        size=len(body),
    );
    c +>:HasNote:+> n;
    return note_info(c, n);
}

impl add_note(course_id: str, upload: File, title: str = "") -> NoteInfo {
    c = find_course(course_id);
    kind = note_kind(upload.ctype);
    name = clean_name(title, 120) or "Untitled notes";
    n = Note(
        uid=new_id(),
        title=name,
        kind=kind,
        file=upload,
        status="uploaded",
        created=now(),
        size=upload.size,
    );
    if kind == "text" {
        n.text = upload.read().decode("utf-8", errors="replace").strip();
        if n.text == "" {
            raise RemoteRejected(detail="That file has no text in it.");
        }
    }
    c +>:HasNote:+> n;
    return note_info(c, n);
}

impl process_note(note_id: str) -> Iterator[Progress] {
    (c, n) = find_note(note_id);
    with running_lock {
        if n.uid in running {
            yield Progress(
                stage="busy", percent=0, error="These notes are already being processed."
            );
            return;
        }
        running.add(n.uid);
    }
    try {
        n.status = "processing";
        n.error = "";
        commit();
        if n.text == "" and n.file is not None {
            yield Progress(
                stage="reading",
                percent=8,
                message=(
                    "Reading your handwriting…" if n.kind == "image" else "Reading your notes…"
                ),
            );
            read = read_document(n.file);
            n.text = read.text.strip();
            if n.text == "" or n.text.replace("[illegible]", "").strip() == "" {
                raise ValueError(
                    "No readable text was found in this file. Try a clearer scan or photo."
                );
            }
            commit();
        }
        yield Progress(
            stage="read",
            percent=30,
            message=f"Read {len(n.text)} characters. Finding key concepts…",
        );
        parts = chunks_of(n.text, 12000)[:8];
        mine: list[Concept] = [];
        for (i, part) in enumerate(parts) {
            if len(parts) > 1 {
                yield Progress(
                    stage="concepts",
                    percent=30 + (i * 40) // len(parts),
                    message=f"Finding key concepts (part {i + 1} of {len(parts)})…",
                );
            }
            known = [k.name for k in course_concepts(c)][:300];
            found = extract_concepts(n.title, part, known);
            for k in merge_concepts(c, n, found.concepts) {
                if k not in mine {
                    mine.append(k);
                }
            }
            commit();
        }
        if len(mine) == 0 {
            raise ValueError("No study concepts were found in these notes.");
        }
        everything = course_concepts(c);
        if len(everything) > 1 {
            yield Progress(stage="concepts", percent=66, message="Merging duplicate concepts…");
            dupes = find_duplicates([f"{k.name}: {k.definition[:140]}" for k in everything][:300]);
            if merge_duplicates(c, dupes.pairs) > 0 {
                alive = course_concepts(c);
                mine = [k for k in mine if k in alive];
                for k in alive {
                    if n in [k ->:FromNote:->] and k not in mine {
                        mine.append(k);
                    }
                }
            }
            commit();
        }
        yield Progress(
            stage="concepts", percent=72, message=f"Found {len(mine)} concepts. Linking them…"
        );
        linked = 0;
        all_names = [k.name for k in course_concepts(c)][:300];
        focus = [k.name for k in mine][:60];
        links = find_links(all_names, focus, n.text[:16000]);
        linked = save_links(c, links.links, False);
        n.status = "ready";
        commit();
        yield Progress(
            stage="done",
            percent=100,
            message=f"Done: {len(mine)} concepts and {linked} new links.",
            done=True,
        );
    } except ByError as e {
        n.status = "failed";
        n.error = "The AI could not process these notes. " + ai_reason(e);
        commit();
        yield Progress(stage="failed", percent=100, error=n.error);
    } except Exception as e {
        n.status = "failed";
        n.error = str(e)[:300] or "Processing failed.";
        commit();
        yield Progress(stage="failed", percent=100, error=n.error);
    } finally {
        with running_lock {
            running.discard(n.uid);
        }
    }
}

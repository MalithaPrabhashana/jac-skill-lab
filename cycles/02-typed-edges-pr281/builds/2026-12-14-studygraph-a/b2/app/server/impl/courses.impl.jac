impl list_courses -> list[CourseInfo] {
    found = [course_info(c) for c in [root --> [?:Course]]];
    return sorted(found, key=lambda (c: CourseInfo) -> float { c.created });
}

impl create_course(name: str) -> CourseInfo {
    c = Course(name=clean_name(name, "course"), created=time.time());
    root ++> c;
    return course_info(c);
}

impl rename_course(course_id: str, name: str) -> CourseInfo {
    c = owned_course(course_id);
    c.name = clean_name(name, "course");
    return course_info(c);
}

impl delete_course(course_id: str) -> bool {
    c = owned_course(course_id);
    for n in course_notes(c) {
        remove(n);
    }
    for k in course_concepts(c) {
        remove(k);
    }
    remove(c);
    return True;
}

impl list_notes(course_id: str) -> list[NoteInfo] {
    c = owned_course(course_id);
    found = [note_info(n) for n in course_notes(c)];
    return sorted(found, key=lambda (n: NoteInfo) -> float { -n.created });
}

impl get_note(course_id: str, note_id: str) -> NoteDetail {
    n = owned_note(owned_course(course_id), note_id);
    return NoteDetail(
        info=note_info(n), text=n.text, concept_names=[k.name for k in [n ->:Covers:->]]
    );
}

impl add_text_note(course_id: str, title: str, text: str) -> NoteInfo {
    c = owned_course(course_id);
    body = text.strip();
    if body == "" {
        raise RemoteRejected(detail="The note is empty: paste or type some text first.");
    }
    if len(body) > 200000 {
        raise RemoteRejected(detail="That note is too long: 200,000 characters at most.");
    }
    n = Note(
        title=clean_name(title, "note"),
        kind="text",
        text=body,
        status="uploaded",
        created=time.time(),
    );
    c ++> n;
    return note_info(n);
}

impl upload_note(course_id: str, title: str, upload: File) -> NoteInfo {
    c = owned_course(course_id);
    kind = "text";
    if upload.ctype == "application/pdf" {
        kind = "pdf";
    } elif upload.ctype.startswith("image/") {
        kind = "image";
    }
    text = "";
    if kind == "text" {
        text = upload.read().decode("utf-8", errors="replace").strip();
        if text == "" {
            raise RemoteRejected(detail="That file is empty.");
        }
    }
    n = Note(
        title=clean_name(title, "note"),
        kind=kind,
        file=upload,
        text=text,
        status="uploaded",
        created=time.time(),
    );
    c ++> n;
    return note_info(n);
}

impl delete_note(course_id: str, note_id: str) -> bool {
    c = owned_course(course_id);
    n = owned_note(c, note_id);
    remove(n);
    prune_orphans(c);
    return True;
}

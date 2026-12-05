node User { has name: str; has username: str; }

node Document {
    has title: str;
    has text: str;
    has created_at: int;
    has updated_at: int;
    has doc_id: str;
    has doc_num: int = 0;
}

edge Owns: any --> Document {}
edge SharedWith: any --> Document {}
edge DocOwner: Document --> User {}

def:pub app(children: any) -> JsxElement {
    return <>{children}</>;
}

def:protect create_document(title: str, text: str) -> dict[str, str] {
    walker CountDocs {
        has count: int = 0;
        can step with Root entry {
            for doc in [here ->:Owns:->] {
                if doc is Document {
                    self.count = self.count + 1;
                }
            }
        }
    }
    w = CountDocs();
    root spawn w;
    has doc_id: str = "doc_" + str(w.count);
    has doc: Document = Document(
        title=title,
        text=text,
        created_at=0,
        updated_at=0,
        doc_id=doc_id,
        doc_num=w.count
    );
    root +>:Owns:+> doc;
    return {"id": doc_id, "title": title};
}

def:protect get_user_documents() -> list[dict[str, any]] {
    has docs: list[dict[str, any]] = [];
    walker ListDocs {
        has result: list[dict[str, any]] = [];
        can step with Root entry {
            for doc in [here ->:Owns:->] {
                if doc is Document {
                    has d: Document = doc as Document;
                    self.result.append({
                        "id": d.doc_id,
                        "title": d.title,
                        "text": d.text,
                        "created_at": d.created_at,
                        "updated_at": d.updated_at
                    });
                }
            }
        }
    }
    w = ListDocs();
    root spawn w;
    return w.result;
}

def:protect can_access_document(doc_id: str) -> bool {
    walker CheckAccess {
        has found: bool = False;
        can step with Root entry {
            for doc in [here ->:Owns:->] {
                if doc is Document and (doc as Document).doc_id == doc_id {
                    self.found = True;
                    skip;
                }
            }
            if not self.found {
                for doc in [here ->:SharedWith:->] {
                    if doc is Document and (doc as Document).doc_id == doc_id {
                        self.found = True;
                        skip;
                    }
                }
            }
        }
    }
    w = CheckAccess();
    root spawn w;
    return w.found;
}

def:protect get_document(doc_id: str) -> dict[str, any] | None {
    if not can_access_document(doc_id) {
        return None;
    }
    walker GetDoc {
        has result: dict[str, any] | None = None;
        can step with Root entry {
            for doc in [here ->:Owns:->] {
                if doc is Document and (doc as Document).doc_id == doc_id {
                    has d: Document = doc as Document;
                    self.result = {
                        "id": d.doc_id,
                        "title": d.title,
                        "text": d.text,
                        "created_at": d.created_at,
                        "updated_at": d.updated_at,
                        "is_owner": True
                    };
                    skip;
                }
            }
            if self.result is None {
                for doc in [here ->:SharedWith:->] {
                    if doc is Document and (doc as Document).doc_id == doc_id {
                        has d: Document = doc as Document;
                        self.result = {
                            "id": d.doc_id,
                            "title": d.title,
                            "text": d.text,
                            "created_at": d.created_at,
                            "updated_at": d.updated_at,
                            "is_owner": False
                        };
                        skip;
                    }
                }
            }
        }
    }
    w = GetDoc();
    root spawn w;
    return w.result;
}

def:protect update_document(doc_id: str, title: str, text: str) -> bool {
    walker UpdateDoc {
        has success: bool = False;
        can step with Root entry {
            for doc in [here ->:Owns:->] {
                if doc is Document and (doc as Document).doc_id == doc_id {
                    has d: Document = doc as Document;
                    d.title = title;
                    d.text = text;
                    d.updated_at = 0;
                    self.success = True;
                    skip;
                }
            }
        }
    }
    w = UpdateDoc();
    root spawn w;
    return w.success;
}

def:protect share_document(doc_id: str, target_username: str) -> bool {
    walker ShareDoc {
        has success: bool = False;
        can step with Root entry {
            for doc in [here ->:Owns:->] {
                if doc is Document and (doc as Document).doc_id == doc_id {
                    has d: Document = doc as Document;
                    walker FindUser {
                        has found: User | None = None;
                        can step with User entry {
                            if here.username == target_username {
                                self.found = here;
                                skip;
                            }
                            visit [here <-:DocOwner:<-];
                        }
                    }
                    w = FindUser();
                    root spawn w;
                    if w.found is not None {
                        w.found +>:SharedWith:+> d;
                        self.success = True;
                    }
                    skip;
                }
            }
        }
    }
    w = ShareDoc();
    root spawn w;
    return w.success;
}

walker:pub GetAllUsers {
    has users: list[dict[str, str]] = [];
    has seen: list[User] = [];
    can step with User entry {
        if here not in self.seen {
            self.seen.append(here);
            self.users.append({"id": here.username, "name": here.username});
        }
    }
}

def:pub get_all_users() -> list[dict[str, str]] {
    w = GetAllUsers();
    root spawn w;
    return w.users;
}

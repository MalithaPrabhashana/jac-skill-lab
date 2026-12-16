import from stdjac { allroots, commit, jobj, remove }

node Note {
    has text: str;
}

with entry {
    n = Note(text="milk");
    root ++> n;
    commit();
    print(jobj(jid(n)) is n, len(allroots()));
    remove(n);
    print(jobj(jid(n)), len([root --> [?:Note]]));
}

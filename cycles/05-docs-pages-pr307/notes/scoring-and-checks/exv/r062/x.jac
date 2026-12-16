node Author {
    has name: str;
}

node Book {
    has title: str;
}

edge Wrote: Author --> Book {
    has year: int = 0;
}

with entry {
    ann = Author(name="Ann");
    bo = Author(name="Bo");
    first = ann +>:Wrote(year=1999):+> Book(title="First");
    ann +>:Wrote(year=2004):+> Book(title="Second");
    bo +>:Wrote(year=2001):+> first;
    print([b.title for b in [ann ->:Wrote:->]]);
    print([a.name for a in [first <-:Wrote:<-]]);
    print([e.year for e in [edge first <-:Wrote:<-]]);
    e = [edge ann ->:Wrote:-> first][0];
    print([e <--][0].name, "wrote", [e -->][0].title, "in", e.year);
    e.year = 1998;
    print([edge ann ->:Wrote:->][0]);
    del e;
    print(len([ann ->:Wrote:->]), len([first <-:Wrote:<-]));
}

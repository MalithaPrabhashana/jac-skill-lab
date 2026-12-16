node Page {
    has title: str;
}

walker Crawl {
    has seen: set[str] = set(),
        order: list[str] = [];

    can at_page with Page entry {
        if jid(here) in self.seen {
            return;
        }
        self.seen.add(jid(here));
        self.order.append(here.title);
        visit [-->];
    }
}

with entry {
    home = Page(title="home");
    docs = home ++> Page(title="docs");
    blog = home ++> Page(title="blog");
    docs ++> home;
    blog ++> docs;
    print((home spawn Crawl()).order);
}

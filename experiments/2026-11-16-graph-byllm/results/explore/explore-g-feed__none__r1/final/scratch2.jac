node User {
    has name: str;
}

node Post {
    has text: str,
        timestamp: int;
}

edge Follows: User --> User {}

edge Authored: User --> Post {}

walker BuildFeed {
    has feed: list[Post] = [];

    can collect with User entry {
        followed = [here->:Follows:->[?:User]];
        for u in followed {
            posts = [u->:Authored:->[?:Post]];
            for p in posts {
                self.feed.append(p);
            }
        }
        self.feed.sort(key=lambda (p: Post) -> int { return -p.timestamp; });
    }
}

with entry {
    alice = User(name="alice");
    bob = User(name="bob");
    carol = User(name="carol");

    alice +>:Follows:+> bob;
    alice +>:Follows:+> carol;

    p1 = bob +>:Authored:+> Post(text="bob post 1", timestamp=1);
    p2 = carol +>:Authored:+> Post(text="carol post 1", timestamp=2);

    w = BuildFeed();
    alice spawn w;
    for p in w.feed {
        print(p.text, p.timestamp);
    }

    # unfollow bob
    for e in [edge alice ->:Follows:-> bob] {
        del e;
    }

    w2 = BuildFeed();
    alice spawn w2;
    print("after unfollow:");
    for p in w2.feed {
        print(p.text, p.timestamp);
    }
}

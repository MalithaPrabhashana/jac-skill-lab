"""Tiny social network: users and posts as nodes, follows/authored as edges,
a walker that builds a per-user feed."""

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
        for followee in [here ->:Follows:-> [?:User]] {
            for post in [followee ->:Authored:-> [?:Post]] {
                self.feed.append(post);
            }
        }
        self.feed.sort(key=lambda (p: Post) -> int { return -p.timestamp; });
    }
}

def feed_for(user: User) -> list[Post] {
    builder = BuildFeed();
    user spawn builder;
    return builder.feed;
}

def print_feed(label: str, posts: list[Post]) {
    print(label);
    if not posts {
        print("  (empty)");
    }
    for p in posts {
        print(f"  [{p.timestamp}] {p.text}");
    }
}

with entry {
    alice = User(name="alice");
    bob = User(name="bob");
    carol = User(name="carol");

    # alice follows both bob and carol
    alice +>:Follows:+> bob;
    alice +>:Follows:+> carol;

    bob +>:Authored:+> Post(text="bob: good morning!", timestamp=100);
    carol +>:Authored:+> Post(text="carol: just shipped a feature", timestamp=300);
    bob +>:Authored:+> Post(text="bob: lunch time", timestamp=200);
    # alice has never followed herself, and never follows nobody's posts
    alice +>:Authored:+> Post(text="alice: hello world", timestamp=50);

    print("=== Alice's feed while following bob and carol ===");
    print_feed("Alice's feed (newest first):", feed_for(alice));

    print("");
    print("=== Alice unfollows bob ===");
    for e in [edge alice ->:Follows:-> bob] {
        del e;
    }
    print_feed("Alice's feed after unfollowing bob:", feed_for(alice));

    print("");
    print("=== Bob (follows nobody) sees an empty feed ===");
    print_feed("Bob's feed:", feed_for(bob));
}

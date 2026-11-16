node User {
    has name: str;
}

node Post {
    has text: str;
    has timestamp: int;
}

edge Follows: User --> User {}

edge Authored: User --> Post {}

walker BuildFeed {
    has posts: list[Post] = [];

    can start with User entry {
        followed = [here ->:Follows:->];
        for u in followed {
            visit [u ->:Authored:->];
        }
    }

    can gather with Post entry {
        self.posts.append(here);
    }

    can finish with User exit {
        self.posts = sorted(self.posts, key=lambda (p: Post) { -p.timestamp; });
        report self.posts;
    }
}

def print_feed(label: str, posts: list[Post]) {
    print(label);
    if len(posts) == 0 {
        print("  (empty)");
    }
    for p in posts {
        print(f"  [{p.timestamp}] {p.text}");
    }
}

with entry:__main__ {
    alice = User(name="alice");
    bob = User(name="bob");
    carol = User(name="carol");

    alice +>:Follows():+> bob;
    alice +>:Follows():+> carol;

    bob +>:Authored():+> Post(text="bob's first post", timestamp=100);
    bob +>:Authored():+> Post(text="bob's second post", timestamp=300);
    carol +>:Authored():+> Post(text="carol's post", timestamp=200);

    print("=== Alice follows bob and carol ===");
    result = alice spawn BuildFeed();
    feed = result.reports[0] if result.reports else [];
    print_feed("Alice's feed (newest first):", feed);

    print("");
    print("=== Alice unfollows bob ===");
    del [edge alice ->:Follows:-> bob];

    result2 = alice spawn BuildFeed();
    feed2 = result2.reports[0] if result2.reports else [];
    print_feed("Alice's feed after unfollowing bob:", feed2);
}

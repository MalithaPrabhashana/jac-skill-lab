node User {
    has name: str;
}

node Post {
    has text: str,
        timestamp: int;
}

edge Follows: User --> User {}

edge Authored: User --> Post {}

with entry {
    alice = User(name="alice");
    bob = User(name="bob");
    alice +>:Follows:+> bob;
    post1 = bob +>:Authored:+> Post(text="hello", timestamp=1);
    followed = [alice->:Follows:->[?:User]];
    print(followed);
    posts = [bob->:Authored:->[?:Post]];
    print(posts);
}

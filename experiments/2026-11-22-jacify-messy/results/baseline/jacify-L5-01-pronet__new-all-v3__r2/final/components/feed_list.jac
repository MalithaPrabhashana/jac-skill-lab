import from feed { PostView }

def:pub FeedList(posts: list[PostView]) -> JsxElement {
    <ul>
        {[<li key={str(i)}>{p.author + ": " + p.text}</li> for (i, p) in enumerate(posts)]}
    </ul>
}

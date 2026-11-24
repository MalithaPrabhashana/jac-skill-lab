import from feed { PostView }

def FeedList(posts: list[PostView]) -> JsxElement {
    <ul>
        {[<li key={str(idx)}>{posts[idx].author + ": " + posts[idx].text}</li> for idx in range(len(posts))]}
    </ul>
}

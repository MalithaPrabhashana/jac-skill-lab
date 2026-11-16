Model the pages of a small wiki and the links between them in Jac, using nodes, edges and a walker.

Contract (exact names):
- `node Page` with `title: str`.
- `edge Link` from a page to the page it links to, with fields `anchor: str` (the link text) and
  `nofollow: bool` (default False).
- `def link(a: Page, b: Page, anchor: str, nofollow: bool = False) -> None`: add a link from `a` to `b`.
  The same two pages may be linked more than once with different anchors.
- `def backlinks(p: Page) -> list[str]`: titles of the pages that link to `p` (followed or nofollow),
  sorted, each title once.
- `def anchors_to(a: Page, b: Page) -> list[str]`: the anchor texts of every link from `a` to `b`, sorted.
- `def crawl(start: Page) -> list[str]`: titles of every page reachable from `start` by following links
  that are not nofollow, any number of hops, sorted, without `start` itself. Must use a walker.
  Pages can link in circles.
- `def orphans(pages: list[Page]) -> list[str]`: titles of the pages in the list that no other page
  links to, sorted. A page linking to itself does not stop it being an orphan.
- `def unlink(a: Page, b: Page) -> int`: remove every link from `a` to `b` and return how many were
  removed. Links from `b` to `a`, and links from `a` to other pages, stay.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.

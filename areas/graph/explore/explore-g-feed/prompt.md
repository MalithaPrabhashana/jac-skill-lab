Build a tiny social network in Jac using nodes, edges and walkers.
- Users and posts are nodes. "follows" edges go user to user; "authored" edges go user to post.
  Posts have text and a timestamp (int).
- A walker builds a user's feed: posts by everyone they follow, newest first.
- Unfollowing removes the edge. A user should not see posts from people they don't follow.

Write everything in `main.jac` in the current directory. `jac run main.jac` must run without
errors and print a short demo showing each requirement working. Use the `jac` command on PATH.
You are done when `jac check main.jac` reports no errors and `jac run main.jac` works.

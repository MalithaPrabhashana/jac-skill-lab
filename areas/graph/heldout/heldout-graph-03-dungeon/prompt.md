Model the rooms of a dungeon and the doors between them in Jac, using nodes, edges and a walker.

Contract (exact names):
- `node Room` with `name: str` and `gold: int` (default 0).
- `edge Door` from a room to a room (doors are one-way), with fields `locked: bool` (default False) and
  `key: str` (default "", the name of the key that opens it).
- `def door(a: Room, b: Room, locked: bool = False, key: str = "") -> None`: add a door from `a` to `b`.
  A door may lead from a room back into the same room.
- `def open_exits(r: Room) -> list[str]`: names of the rooms that unlocked doors out of `r` lead to, sorted,
  each name once.
- `def entrances(r: Room) -> list[str]`: names of the rooms that have a door (locked or not) into `r`,
  sorted, each name once, not counting `r` itself.
- `def loot(start: Room, keys: list[str]) -> int`: the total gold of every room the player can reach from
  `start`, including `start`. The player can go through unlocked doors, and through locked doors whose
  key is in `keys`. Each room's gold counts once. Must use a walker. Doors can form loops.
- `def unlock(r: Room, key: str) -> int`: unlock every locked door leading out of `r` whose key is `key`
  and return how many were unlocked. The doors stay.
- `def brick_up(r: Room) -> int`: remove every door into or out of `r` and return how many doors were
  removed, counting each door once. The rooms stay.

Write everything in `main.jac`. `jac check main.jac` must report no errors and `jac run main.jac` must run.
Hidden tests will import these names from `main.jac` and check their behaviour.

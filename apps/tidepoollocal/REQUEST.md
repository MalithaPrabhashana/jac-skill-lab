# Tidepool: the build request

Draft 1, 2026-12-16. Scouting app for games (building-a-game, library/raylib). Same layout as the other requests; only the two marked lines change.

| {FIRST_LINE} | {SETUP_LINE} |
|---|---|
| I want to build Tidepool, a small arcade game, using neojac. https://github.com/jaseci-labs/neojac | neojac <version> (release v<version>) is already installed at ~/.local/bin/neojac; use it, and build it here: <folder> |

## Text

```
{FIRST_LINE}

What it is:
You are a small fish in a tide pool. Food drifts down from the top; eat it to grow. Jellyfish drift across the pool; touching one costs a life. Grow big enough and the tide comes in: the next level starts, with faster food, more jellyfish and a new colour for the water.

Features:

1. Playing
   - Move the fish with the arrow keys or WASD; it speeds up a little as you hold a key and slows when you let go
   - Food falls at random places; eating it makes the fish bigger and adds to the score
   - Jellyfish move side to side in a wavy line; touching one costs a life, and the fish blinks and cannot be hurt for 2 seconds
   - 3 lives; the game ends when they are gone
   - 5 levels, each harder than the last; after level 5 the player wins

2. Screens
   - A title screen with "press Enter to start"
   - The score, level and lives shown while playing
   - P pauses and resumes
   - A game over screen and a win screen, each showing the score and the high scores

3. High scores
   - The best 5 scores are kept between runs, with the date
   - A new high score asks for a 3-letter name

Rules:
- Draw everything with simple shapes; no image or sound files are needed
- It runs as a desktop program in its own window, and the same game runs in a web browser
- The game logic (movement, eating, collisions, levels, scores) is tested by tests that `neojac test` runs without opening a window
- It runs smoothly at 60 frames a second in a window of 960 by 640

Build it step by step, in this order, and make sure each step works before moving on:
1. The fish moving in the pool
2. Food, growing and the score
3. Jellyfish, lives and levels
4. Screens and high scores
5. The browser version
6. The tests

{SETUP_LINE}

Do not use previously available data. Start with an empty context.
```

"""The page of tidepool in a browser: the game's canvas, and the high scores it keeps between visits."""

import from "@jac/wasm_host" { canvas_host, program_files, run_program }

glob SCORES_KEY: str = "tidepool-scores",
     SCORES_FILE: str = "tidepool-scores.txt";

def save_scores(host: any);

async def start;

with entry {
    await start();
}

"""Tidepool's page in a browser: the canvas the game runs on, with the high scores kept in the browser's storage."""

import "./front.css";
import from "@jac/runtime" { mount }
import from "@jac/wasm_host" { canvas_host, program_files, run_program }

glob SCORES_AT: str = "tidepool-scores.json",
     STORE_KEY: str = "tidepool.scores";

def Page -> JsxElement;
def keep_scores(host: any, last: str) -> str;
async def start;

with entry {
    mount(lambda -> any { return <Page />; }, document.getElementById("root"));
    await start();
}

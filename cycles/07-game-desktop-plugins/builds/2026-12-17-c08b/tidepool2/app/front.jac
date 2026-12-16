"""Tidepool's page: the game's canvas, with the high-score file kept in the browser's localStorage between visits."""

import "./front.css";
import from js { JsNull }
import from "@jac/runtime" { mount }
import from "@jac/wasm_host" { canvas_host, program_files, run_program }

glob SCORE_FILE: str = "tidepool_scores.json",
     STORE_KEY: str = "tidepool.scores";

def Page -> JsxElement;
def stored -> str;
def keep_scores(host: any);
async def start;

with entry {
    mount(lambda -> any { return <Page />; }, document.getElementById("root"));
    await start();
}

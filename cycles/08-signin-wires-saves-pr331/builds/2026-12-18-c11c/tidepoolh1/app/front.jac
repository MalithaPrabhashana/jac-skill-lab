"""The page of Tidepool in a browser: the canvas the game runs on, and the high scores kept in the browser between visits."""

import from "@jac/runtime" { mount }
import from "@jac/wasm_host" { canvas_host, program_files, run_program }

def keep(host: any);

async def start;

def Page -> JsxElement;

with entry {
    mount(lambda -> any { return <Page />; }, document.getElementById("root"));
    await start();
}

"""The browser version's page: the game's canvas, and its best scores kept in this browser between visits."""

import from "@jac/runtime" { mount }
import from "@jac/wasm_host" { canvas_host, program_files, run_program }

def two_digits(n: int) -> str;

def today_text -> str;

def keep(host: any);

async def start;

def Page -> JsxElement;

with entry {
    mount(lambda -> any { return <Page />; }, document.getElementById("root"));
    await start();
}

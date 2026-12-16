"""The game's web page: the canvas Tidepool runs on, its high scores kept in the browser's localStorage between visits."""

import from "@jac/wasm_host" { canvas_host, program_files, run_program }

glob SCORES_FILE: str = "tidepool_scores.txt",
     STORE_KEY: str = "tidepool-scores",
     PAGE_STYLE: str = "html,body{margin:0;height:100%;background:#06121f;color:#9fc6dc;font:15px "
         "system-ui,sans-serif}body{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:12px}canvas{width:min(96vw,calc((100vh "
         "- 60px) * 1.5));aspect-ratio:3/2;height:auto;border-radius:10px;box-shadow:0 8px 40px "
         "#0008;outline:none}p{margin:0}#root{display:none}kbd{background:#16324a;border-radius:4px;padding:1px "
         "6px;color:#e6f3fa}";

def build_page -> any;
def keep_scores(host: any);
async def start;

with entry {
    await start();
}

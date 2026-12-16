"""The game's web page: the canvas the same main runs on, and the high scores kept in the browser's localStorage."""

import from "@jac/wasm_host" { canvas_host, program_files, run_program }

glob SCORES_KEY: str = "tidepool.scores",
     SCORES_FILE: str = "tidepool_scores.txt",
     PAGE_STYLE: str = "html,body{margin:0;height:100%;background:#06202e;color:#cfe8f5;font-family:system-ui,sans-serif}body{display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px}canvas{display:block;width:min(96vw,calc((100vh "
         "- 60px) * 1.5));aspect-ratio:3/2;height:auto;border-radius:10px;box-shadow:0 8px 30px "
         "rgba(0,0,0,.5);outline:none}p{margin:0;font-size:14px;opacity:.8}";

def keep_scores(host: any);
async def start;

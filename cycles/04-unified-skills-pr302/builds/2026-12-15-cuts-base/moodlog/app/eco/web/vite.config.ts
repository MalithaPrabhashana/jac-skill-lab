import { defineConfig, type Plugin } from "vite";
import react from "@vitejs/plugin-react";
import jac from "@jac/vite";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));

// The project's own TypeScript (loaders.ts) sits outside this npm tree, so a bare package
// import from it is resolved as if it were made from here, where node_modules is.
function packagesFromTree(): Plugin {
    return {
        name: "moodlog-packages-from-tree",
        enforce: "pre",
        async resolveId(source, importer, options) {
            if (!importer || importer.startsWith(here) || importer.includes("/.jac/")) return null;
            if (/^[./\0]/.test(source) || source.startsWith("@jac/") || path.isAbsolute(source)) return null;
            return this.resolve(source, path.join(here, "index.html"), { ...options, skipSelf: true });
        },
    };
}

export default defineConfig({
    plugins: [packagesFromTree(), jac(), react()],
});

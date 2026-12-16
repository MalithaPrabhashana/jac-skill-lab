import { fileURLToPath } from "node:url";
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import jac from "@jac/vite";

// lib/loaders.js sits outside this tree and imports its packages lazily,
// so those packages are resolved from this tree's node_modules.
const packages = fileURLToPath(new URL("./node_modules/", import.meta.url));

export default defineConfig({
    plugins: [jac(), react()],
    resolve: {
        alias: [{ find: /^(marked|chart\.js|flatpickr)(\/.*)?$/, replacement: packages + "$1$2" }],
    },
});

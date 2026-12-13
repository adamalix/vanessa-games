import react from "@vitejs/plugin-react";
import { defineConfig } from "vite";

export function webGame(slug: string, publicDir = "public") {
  return defineConfig({
    base: `/vanessa-games/${slug}/`,
    plugins: [react()],
    publicDir,
  });
}

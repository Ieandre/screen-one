import { fileURLToPath } from 'node:url'
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

// The site takes its pictures from the repository itself (the logo in
// design/logo, the screenshots in docs/readme), so they are never copied.
const repositoryRoot = fileURLToPath(new URL('..', import.meta.url))

export default defineConfig({
  // Relative paths: the site works from any address, a domain of its own
  // or a sub-folder of GitHub Pages.
  base: './',
  // Two pages: the home page and the privacy policy, at privacy/.
  input: {
    main: fileURLToPath(new URL('index.html', import.meta.url)),
    privacy: fileURLToPath(new URL('privacy/index.html', import.meta.url)),
  },
  plugins: [react()],
  server: {
    fs: { allow: [repositoryRoot] },
  },
  build: {
    target: 'es2022',
    // Pictures stay files, cached by the browser, never inlined in the code.
    assetsInlineLimit: 0,
    // Three.js is one block, loaded on its own while the opening plays.
    chunkSizeWarningLimit: 700,
  },
})

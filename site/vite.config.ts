import { statSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import react from '@vitejs/plugin-react'
import { defineConfig, type Plugin } from 'vite'

// The site takes its pictures from the repository itself (the logo in
// design/logo, the screenshots in docs/readme), so they are never copied.
const repositoryRoot = fileURLToPath(new URL('..', import.meta.url))

/** `import size from './file?size'` gives the weight of a file, in bytes. */
const fileSize: Plugin = {
  name: 'file-size',
  enforce: 'pre',
  load(id) {
    if (id.endsWith('?size')) return `export default ${statSync(id.slice(0, -'?size'.length)).size}`
  },
}

/**
 * The page where passwords are typed runs its own scripts only, and talks
 * to the account alone. Not while developing: Vite adds scripts of its own.
 */
const accountPolicy: Plugin = {
  name: 'account-policy',
  apply: 'build',
  transformIndexHtml: (_, { path }) =>
    path.startsWith('/account/')
      ? [
          {
            tag: 'meta',
            attrs: {
              'http-equiv': 'Content-Security-Policy',
              content: [
                "default-src 'none'",
                "script-src 'self' 'wasm-unsafe-eval'",
                "worker-src 'self'",
                "style-src 'self' 'unsafe-inline'",
                "font-src 'self'",
                "img-src 'self' data:",
                'connect-src https://identitytoolkit.googleapis.com https://securetoken.googleapis.com https://firestore.googleapis.com',
                "base-uri 'none'",
                "form-action 'none'",
              ].join('; '),
            },
            injectTo: 'head-prepend',
          },
        ]
      : [],
}

export default defineConfig({
  // Relative paths: the site works from any address, a domain of its own
  // or a sub-folder of GitHub Pages.
  base: './',
  // Three pages: the home page, the privacy policy at privacy/, and the
  // account at account/.
  input: {
    main: fileURLToPath(new URL('index.html', import.meta.url)),
    privacy: fileURLToPath(new URL('privacy/index.html', import.meta.url)),
    account: fileURLToPath(new URL('account/index.html', import.meta.url)),
  },
  plugins: [react(), fileSize, accountPolicy],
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

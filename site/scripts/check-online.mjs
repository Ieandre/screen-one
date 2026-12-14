// Says whether the site can go online: once a release carries the APK it
// offers, and once the Downloader code it shows leads to that APK. Before
// that, a visitor would meet a download that does not exist, or a code that
// leads elsewhere.
//
// Writes ready=true or ready=false for GitHub Actions, and the reason as a
// notice. Exits with code 0 either way: waiting is not a failure.

import { appendFileSync, readFileSync } from 'node:fs'

const release = JSON.parse(readFileSync(new URL('../src/release.json', import.meta.url), 'utf8'))
const apkUrl = `${release.repository}/releases/latest/download/${release.apk}`

const reasons = []

const code = release.downloaderCode
if (typeof code !== 'string' || !/^\d+$/.test(code)) {
  reasons.push('no Downloader code in src/release.json')
} else {
  // The info page of a code (its short URL followed by "+") names where it
  // leads, without going there.
  const info = await fetch(`https://aftv.news/${code}+`, { redirect: 'follow' })
  const page = info.ok ? await info.text() : ''
  if (!page.includes(apkUrl)) {
    reasons.push(`the Downloader code ${code} does not lead to ${apkUrl} (HTTP ${info.status})`)
  }
}

// One byte is enough to know the file is there.
const response = await fetch(apkUrl, { headers: { Range: 'bytes=0-0' }, redirect: 'follow' })
await response.body?.cancel()
if (response.status !== 200 && response.status !== 206) {
  reasons.push(`no release carries ${release.apk} (HTTP ${response.status})`)
}

const ready = reasons.length === 0
if (ready) {
  console.log('The APK and the Downloader code are there: the site can go online.')
} else {
  console.log(`::notice::The site stays offline: ${reasons.join('; ')}.`)
}
if (process.env.GITHUB_OUTPUT) {
  appendFileSync(process.env.GITHUB_OUTPUT, `ready=${ready}\n`)
}

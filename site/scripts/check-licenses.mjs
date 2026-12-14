// Checks the license of every package of the website, indirect ones and
// build tools included, against the licenses allowed by DECISIONS.md
// (point 9): the same list as tool/check_licenses.dart, with OFL-1.1 for the
// fonts and ISC, a shorter MIT.
//
// Reads package-lock.json, where npm records each package's license.
// Exits with code 1 when a package has no license or one not on the list.

import { readFileSync } from 'node:fs'

const allowed = new Set([
  'Apache-2.0',
  'BSD-2-Clause',
  'BSD-3-Clause',
  'ISC',
  'MIT',
  'MPL-2.0',
  'OFL-1.1',
  'Zlib',
])

const lock = JSON.parse(readFileSync(new URL('../package-lock.json', import.meta.url), 'utf8'))

const failures = []
let checked = 0
for (const [path, entry] of Object.entries(lock.packages ?? {})) {
  // The empty path is the website itself.
  if (path === '') continue
  checked++
  const name = path.slice(path.lastIndexOf('node_modules/') + 'node_modules/'.length)
  const license = entry.license
  if (typeof license !== 'string' || license === '') {
    failures.push(`${name}: no license recorded`)
    continue
  }
  // An SPDX expression such as "(MIT OR Apache-2.0)": one allowed choice is
  // enough. "AND" would need every part; none is used today.
  if (license.includes(' AND ')) {
    failures.push(`${name}: ${license} must be read by hand`)
    continue
  }
  const choices = license.replace(/[()]/g, '').split(' OR ')
  if (!choices.some((choice) => allowed.has(choice.trim()))) {
    failures.push(`${name}: ${license} is not allowed`)
  }
}

if (failures.length > 0) {
  console.error(failures.join('\n'))
  process.exit(1)
}
console.log(`${checked} packages, every license allowed.`)

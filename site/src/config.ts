import release from './release.json'

/*
 * The addresses of a version of Screen One live in release.json, read by the
 * site and by scripts/check-online.mjs: the site goes online only once they
 * all lead somewhere.
 */

/** The repository of Screen One: its code, its versions and their APKs. */
export const REPOSITORY_URL: string = release.repository

/**
 * The APK of the latest version. GitHub always serves the asset of the
 * latest release at this address, so the site never changes with a version.
 */
export const APK_URL = `${REPOSITORY_URL}/releases/latest/download/${release.apk}`

/** The Windows version of the latest version: a zip, served the same way. */
export const WINDOWS_URL = `${REPOSITORY_URL}/releases/latest/download/${release.windows}`

/** The macOS version of the latest version: a disk image, served the same way. */
export const MACOS_URL = `${REPOSITORY_URL}/releases/latest/download/${release.macos}`

/** The license of the code. */
export const LICENSE_URL = `${REPOSITORY_URL}/blob/main/LICENSE`

/**
 * The code typed on a TV in Downloader, made with the AFTVnews URL shortener
 * and leading to APK_URL. Null until it exists: the site then shows no code,
 * and stays offline.
 */
export const DOWNLOADER_CODE: string | null = release.downloaderCode

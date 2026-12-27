import { REPOSITORY_URL } from '../config'

/** The addresses the privacy policy points to, the same in every language. */
export const policyLinks = {
  tmdb: 'https://www.themoviedb.org/privacy-policy',
  imdb: 'https://www.imdb.com/privacy',
  wikimedia: 'https://foundation.wikimedia.org/wiki/Policy:Privacy_policy',
  subtitleDb: 'https://thesubtitledb.org',
  theIntroDb: 'https://theintrodb.org/docs/privacy',
  github: 'https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement',
  /** Every version of the policy: the history of this folder. */
  history: `${REPOSITORY_URL}/commits/main/site/src/privacy`,
  firebase: 'https://firebase.google.com/support/privacy',
  google: 'https://policies.google.com/privacy',
  issues: `${REPOSITORY_URL}/issues`,
  source: REPOSITORY_URL,
} as const

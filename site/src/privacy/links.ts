import { REPOSITORY_URL } from '../config'

/** The addresses the privacy policy points to, the same in every language. */
export const policyLinks = {
  tmdb: 'https://www.themoviedb.org/privacy-policy',
  subtitleDb: 'https://thesubtitledb.org',
  theIntroDb: 'https://theintrodb.org/docs/privacy',
  github: 'https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement',
  /** Every version of the policy: the history of this folder. */
  history: `${REPOSITORY_URL}/commits/main/site/src/privacy`,
  google: 'https://policies.google.com/privacy',
  issues: `${REPOSITORY_URL}/issues`,
  source: REPOSITORY_URL,
} as const

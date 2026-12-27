// The site and the app open the same accounts: the values below are those of
// packages/account/test/account_crypto_test.dart. Never change one alone.
import assert from 'node:assert/strict'
import { test } from 'node:test'
import { codeOf, open, seal } from '../src/account/box.ts'
import { fromBase64, toBase64 } from '../src/account/bytes.ts'
import { keysOf } from '../src/account/keys.ts'
import { readLink } from '../src/account/link.ts'

test('a password gives the keys of the app', async () => {
  const keys = await keysOf(' Camille@Example.com ', 'un secret')
  assert.equal(keys.signIn, 'ukkeEqIRzbznuMR_1_EXQgmj1cDyRxsxy1uBjuBj59k=')
  assert.equal(toBase64(keys.wrap), 'SGrp8Dviw0bNZWTHs13HJCxvTbVluS4ig805m3uEcxY=')
})

test('a box is that of the app, for one use and one key', async () => {
  const key = new Uint8Array(32).fill(7)
  const clear = Uint8Array.of(1, 2, 3)
  const box = await seal(clear, key, 'a', new Uint8Array(12).fill(9))
  assert.equal(toBase64(box), 'CQkJCQkJCQkJCQkJJoeHBm5FoRdNt2tu6S1ZYlUyfQ==')
  assert.deepEqual(await open(box, key, 'a'), clear)
  assert.equal(await open(box, key, 'b'), null)
  assert.equal(await open(box, new Uint8Array(32), 'a'), null)
})

test('the code is the one the TV shows', async () => {
  assert.equal(await codeOf('0'.repeat(32)), '0263')
})

test('the address tells what the page is for', () => {
  const at = (rest) => readLink(new URL(`https://example.com/account/${rest}`))
  const id = 'ab'.repeat(16)
  const key = 'A'.repeat(42) + 'E'

  const tv = at(`?lang=fr&new=#tv=${id}.${key}`)
  assert.equal(tv.tv?.id, id)
  assert.deepEqual(tv.tv?.key, fromBase64(key))
  assert.equal(tv.tv?.key.length, 32)
  assert.equal(tv.create, true)

  assert.equal(at('?mode=resetPassword&oobCode=abc&lang=fr').resetCode, 'abc')
  assert.equal(at('?mode=verifyEmail&oobCode=abc').resetCode, null)
  for (const wrong of ['', '#tv=', `#tv=${id}`, `#tv=${id}.short`, `#tv=../x.${key}`]) {
    assert.equal(at(wrong).tv, null)
  }
})

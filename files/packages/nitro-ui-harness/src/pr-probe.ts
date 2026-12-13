import { expect, AssertionError } from './expect'

function outcomes(run: () => void, n = 3): string {
  const result: string[] = []
  for (let i = 0; i < n; i++) {
    try {
      run()
      result.push('pass')
    } catch (error) {
      if (error instanceof AssertionError) result.push('fail')
      else result.push('error:' + String(error))
    }
  }
  return result.join(',')
}

let failures = 0
function check(label: string, actual: string, wanted: string) {
  const ok = actual === wanted
  if (!ok) failures++
  console.log(`${ok ? 'OK  ' : 'BAD '} ${label}: got=${actual} want=${wanted}`)
}

{
  const re = /a/g
  check('toMatch /a/g x3', outcomes(() => expect('a').toMatch(re)), 'pass,pass,pass')
}
{
  const re = /a/y
  check('toMatch /a/y x3', outcomes(() => expect('a').toMatch(re)), 'pass,pass,pass')
}
{
  const re = /a/g
  check('not.toMatch /a/g on "a" x3', outcomes(() => expect('a').not.toMatch(re)), 'fail,fail,fail')
}
{
  const re = /a/g
  check('not.toMatch /a/g on "b" x3', outcomes(() => expect('b').not.toMatch(re)), 'pass,pass,pass')
}
{
  const re = /a/g
  expect('xa').toMatch(re)
  check('caller lastIndex after toMatch', String(re.lastIndex), '0')
}
{
  const re = /a/g
  re.lastIndex = 5
  check('preset lastIndex=5 then toMatch("a")', outcomes(() => expect('a').toMatch(re), 1), 'pass')
  check('preset lastIndex preserved', String(re.lastIndex), '5')
}
check('/A/i matches "a"', outcomes(() => expect('a').toMatch(/A/i), 1), 'pass')
check('sticky /a/y on "ba" fails', outcomes(() => expect('ba').toMatch(/a/y), 1), 'fail')
check('/a/g on "ba" passes', outcomes(() => expect('ba').toMatch(/a/g), 1), 'pass')
check('string substring still works', outcomes(() => expect('hello').toMatch('ell'), 1), 'pass')
check('string with regex chars is literal', outcomes(() => expect('a.b').toMatch('.b'), 1) + '/' + outcomes(() => expect('axb').toMatch('.b'), 1), 'pass/fail')

// Informational, out of scope for this PR
{
  const matcher = expect.stringMatching(/a/g)
  console.log('INFO stringMatching(/a/g) x3:', outcomes(() => expect({ v: 'a' }).toEqual({ v: matcher })))
}
{
  const re = /a/g
  console.log('INFO toThrow(/a/g) x3:', outcomes(() => expect(() => { throw new Error('a') }).toThrow(re)))
}

console.log(`in-scope failures=${failures}`)
process.exit(failures === 0 ? 0 : 1)

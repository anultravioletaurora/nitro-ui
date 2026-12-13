import { test, expect } from 'bun:test'
import { mkdtempSync, existsSync, readFileSync } from 'node:fs'
import { join, resolve } from 'node:path'
import { tmpdir } from 'node:os'

const cli = resolve(import.meta.dir, '../src/cli.ts')

function run(name: string) {
  const dir = mkdtempSync(join(tmpdir(), 'cnu-'))
  const target = join(dir, name)
  const p = Bun.spawnSync([process.execPath, cli, target, '--no-install'], { cwd: dir, stdout: 'pipe', stderr: 'pipe' })
  return { code: p.exitCode, out: p.stdout.toString(), err: p.stderr.toString(), target }
}

const hard = ['as', 'break', 'class', 'continue', 'do', 'else', 'false', 'for', 'fun', 'if', 'in', 'interface', 'is', 'null',
  'object', 'package', 'return', 'super', 'this', 'throw', 'true', 'try', 'typealias', 'typeof', 'val', 'var', 'when', 'while']
const cap = (w: string) => w[0]!.toUpperCase() + w.slice(1)
const rejected = [...hard.map(cap), 'FUN', 'TypeAlias', 'wHeN']

for (const name of rejected) {
  test(`rejects ${name}`, () => {
    const r = run(name)
    const lower = name.toLowerCase()
    console.log(`[${name}] exit=${r.code} dirExists=${existsSync(r.target)} stderr=${r.err.trim().slice(0, 160)}`)
    expect(r.code).toBe(1)
    expect(r.err).toContain(`com.example.${lower}`)
    expect(existsSync(r.target)).toBe(false)
  }, 60000)
}

for (const name of ['MyApp', 'Import', 'Data', 'Switch', 'Enum', 'Value', 'Fun2']) {
  test(`accepts ${name}`, () => {
    const r = run(name)
    const lower = name.toLowerCase()
    const activity = join(r.target, 'android/app/src/main/java/com/example', lower, 'MainActivity.kt')
    console.log(`[${name}] exit=${r.code} activity=${existsSync(activity)} stderr=${r.err.trim().slice(0, 160)}`)
    expect(r.code).toBe(0)
    expect(existsSync(activity)).toBe(true)
    expect(readFileSync(activity, 'utf8')).toContain(`package com.example.${lower}`)
  }, 60000)
}

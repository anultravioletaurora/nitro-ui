import { expect, mock, test } from 'bun:test'
import { mkdtempSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const captured: any[] = []
const answers: any[] = []
mock.module('prompts', () => ({
  default: async (question: any) => {
    captured.push(question)
    return answers.shift() ?? {}
  },
}))
const { selectAndroidDevice, selectIOSDevice } = await import('../src/selectDevice')

const dir = mkdtempSync(join(tmpdir(), 'select-device-'))
function fixture(name: string, contents: string) {
  const path = join(dir, name)
  writeFileSync(path, contents)
  return path
}
function reset() {
  captured.length = 0
  answers.length = 0
}

test('android: lists only devices in the device state, with model titles', async () => {
  reset()
  process.env.FAKE_ADB_DEVICES = fixture('a1.txt', 'List of devices attached\nemulator-5554\tdevice\nR58M123ABC\tunauthorized\n0A1B2C3D\toffline\n192.168.1.5:5555\tdevice\n\n')
  answers.push({ device: '192.168.1.5:5555' })
  const result = await selectAndroidDevice(dir)
  console.log('android choices:', JSON.stringify(captured[0]?.choices))
  expect(captured[0].type).toBe('select')
  expect(captured[0].choices).toEqual([
    { title: 'Model-emulator-5554 (emulator-5554)', value: 'emulator-5554' },
    { title: 'Model-192.168.1.5:5555 (192.168.1.5:5555)', value: '192.168.1.5:5555' },
  ])
  expect(result).toBe('192.168.1.5:5555')
})

test('android: daemon start-up lines on stdout are ignored', async () => {
  reset()
  process.env.FAKE_ADB_DEVICES = fixture('a2.txt', '* daemon not running; starting now at tcp:5037\n* daemon started successfully\nList of devices attached\nemulator-5554\tdevice\n')
  answers.push({ device: 'emulator-5554' })
  await selectAndroidDevice(dir)
  console.log('android daemon choices:', JSON.stringify(captured[0]?.choices))
  expect(captured[0].choices.map((c: any) => c.value)).toEqual(['emulator-5554'])
})

test('android: no ready device gives the missing message without prompting', async () => {
  reset()
  process.env.FAKE_ADB_DEVICES = fixture('a3.txt', 'List of devices attached\nR58M123ABC\tunauthorized\n\n')
  await expect(selectAndroidDevice(dir)).rejects.toThrow('No Android device is connected')
  expect(captured.length).toBe(0)
})

test('android: cancelling the prompt throws No device selected', async () => {
  reset()
  process.env.FAKE_ADB_DEVICES = fixture('a4.txt', 'List of devices attached\nemulator-5554\tdevice\n')
  answers.push({})
  await expect(selectAndroidDevice(dir)).rejects.toThrow('No device selected.')
})

const devicectl = JSON.stringify({ info: { outcome: 'success' }, result: { devices: [
  { hardwareProperties: { udid: '00008101-PHONE', platform: 'iOS', reality: 'physical' }, deviceProperties: { name: 'iPhone 12', osVersionNumber: '18.1' }, connectionProperties: { transportType: 'wired' } },
  { hardwareProperties: { udid: 'OFFLINE', platform: 'iOS', reality: 'physical' }, deviceProperties: { name: 'Old iPhone', osVersionNumber: '17.0' }, connectionProperties: {} },
  { hardwareProperties: { udid: 'WATCH', platform: 'watchOS', reality: 'physical' }, deviceProperties: { name: 'Watch', osVersionNumber: '11.0' }, connectionProperties: { transportType: 'localNetwork' } },
  { hardwareProperties: { udid: 'UNPREPARED', platform: 'iOS' }, deviceProperties: { name: 'New iPhone', osVersionNumber: '18.0' }, connectionProperties: { transportType: 'wired' } },
] } })

test('ios: connected prepared iPhone plus booted iOS simulator', async () => {
  reset()
  process.env.FAKE_DEVICECTL = fixture('d1.json', devicectl)
  process.env.FAKE_SIMCTL = fixture('s1.json', JSON.stringify({ devices: {
    'com.apple.CoreSimulator.SimRuntime.iOS-18-1': [{ udid: 'SIM-1', name: 'iPhone 16', state: 'Booted', isAvailable: true }],
    'com.apple.CoreSimulator.SimRuntime.iOS-17-5': [],
  } }))
  answers.push({ device: 'SIM-1' })
  const result = await selectIOSDevice(dir)
  console.log('ios choices:', JSON.stringify(captured[0]?.choices))
  expect(captured[0].choices).toEqual([
    { title: 'iPhone 12 (iOS 18.1)', value: '00008101-PHONE' },
    { title: 'iPhone 16 (simulator)', value: 'SIM-1' },
  ])
  expect(result).toBe('SIM-1')
})

test('ios probe: booted watchOS/tvOS simulators are not offered as iOS targets', async () => {
  reset()
  process.env.FAKE_DEVICECTL = fixture('d2.json', JSON.stringify({ result: { devices: [] } }))
  process.env.FAKE_SIMCTL = fixture('s2.json', JSON.stringify({ devices: {
    'com.apple.CoreSimulator.SimRuntime.iOS-18-1': [{ udid: 'SIM-1', name: 'iPhone 16', state: 'Booted' }],
    'com.apple.CoreSimulator.SimRuntime.watchOS-11-1': [{ udid: 'WATCH-SIM', name: 'Apple Watch Series 10 (46mm)', state: 'Booted' }],
    'com.apple.CoreSimulator.SimRuntime.tvOS-18-1': [{ udid: 'TV-SIM', name: 'Apple TV 4K', state: 'Booted' }],
  } }))
  answers.push({ device: 'SIM-1' })
  await selectIOSDevice(dir)
  console.log('ios mixed-runtime choices:', JSON.stringify(captured[0]?.choices))
  expect(captured[0].choices.map((c: any) => c.value)).toEqual(['SIM-1'])
})

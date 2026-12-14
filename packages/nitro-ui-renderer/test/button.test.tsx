import { expect, mock, test } from 'bun:test'
import { FakeView, created, mount } from './listHarness'
import type { Button as NativeButton, ButtonControlSize, ButtonStyle } from '../src/specs/Button.nitro'
import type { ListenerSubscription } from '../src/specs/ListenerSubscription'

class FakeButton
  extends FakeView
  implements Pick<NativeButton, 'title' | 'buttonStyle' | 'controlSize' | 'isEnabled' | 'addOnPressListener'>
{
  title?: string
  buttonStyle: ButtonStyle = 'plain'
  controlSize: ButtonControlSize = 'regular'
  isEnabled = true
  pressListeners: (() => void)[] = []

  constructor() { super('button') }

  addOnPressListener(listener: () => void): ListenerSubscription {
    this.pressListeners.push(listener)
    return {
      remove: () => {
        this.pressListeners = this.pressListeners.filter(candidate => candidate !== listener)
      },
    }
  }

  press() {
    const current = [...this.pressListeners]
    for (const listener of current) listener()
  }
}

mock.module('../src/specs/Button.nitro', () => ({ Button: FakeButton }))
const { Button } = await import('../src/components/Button')

function nativeButton(): FakeButton {
  const view = created.findLast(view => view instanceof FakeButton)
  if (view instanceof FakeButton) return view
  throw new Error('Expected a native button')
}

test('applies title, style, size and disabled to the native button', () => {
  const app = mount()
  app.render(<Button title="Play" buttonStyle="filled" controlSize="large" disabled />)
  const view = nativeButton()
  expect(view.title).toBe('Play')
  expect(view.buttonStyle).toBe('filled')
  expect(view.controlSize).toBe('large')
  expect(view.isEnabled).toBe(false)

  app.render(<Button title="Play" />)
  expect(view.buttonStyle).toBe('plain')
  expect(view.controlSize).toBe('regular')
  expect(view.isEnabled).toBe(true)
  app.unmount()
})

test('a press reaches the latest onPress, and unmounting removes the listener', () => {
  const app = mount()
  const presses: string[] = []
  app.render(<Button title="Play" onPress={() => presses.push('first')} />)
  const view = nativeButton()
  view.press()
  expect(presses).toEqual(['first'])

  app.render(<Button title="Play" onPress={() => presses.push('second')} />)
  view.press()
  expect(presses).toEqual(['first', 'second'])

  app.unmount()
  expect(view.pressListeners).toHaveLength(0)
})

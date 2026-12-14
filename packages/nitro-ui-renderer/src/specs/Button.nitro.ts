import { Android, iOS } from 'nitro-core'
import type { ListenerSubscription } from './ListenerSubscription'
import type { View } from './View.nitro'

export * from '#nitro/Button'

/**
 * Visual styles accepted by {@linkcode Button.buttonStyle}, named after `UIButton.Configuration`.
 * Android maps them to Material button styles: text for `plain`, tonal for `gray`, `tinted` and
 * `glass`, outlined for `bordered`, and filled for `filled` and `prominentGlass`.
 * On iOS, `glass` and `prominentGlass` are Liquid Glass on iOS 26 and later, and fall back to
 * `gray` and `filled` before it.
 */
export type ButtonStyle = 'plain' | 'gray' | 'tinted' | 'filled' | 'bordered' | 'glass' | 'prominentGlass'

/**
 * Sizes accepted by {@linkcode Button.controlSize}. On iOS, `regular` maps to
 * `UIButton.Configuration.Size.medium`.
 */
export type ButtonControlSize = 'mini' | 'small' | 'regular' | 'large'

/**
 * A platform push button: `UIButton` with a `UIButton.Configuration` on iOS and a Material button
 * on Android. The button fills its laid-out frame, and measures at its natural size without one.
 */
@Android({
  language: 'kotlin',
  implementation: { className: 'HybridButton' },
})
@iOS({
  language: 'swift',
  implementation: {
    className: 'HybridButton',
  },
})
export declare class Button extends View {
  public constructor()

  /** Title text. Defaults to none. */
  title?: string

  /** Visual style. Defaults to plain. */
  buttonStyle: ButtonStyle

  /** Control size. Defaults to regular. */
  controlSize: ButtonControlSize

  /** Whether the button responds to touches. A disabled button is dimmed. Defaults to true. */
  isEnabled: boolean

  /** Observes presses. Remove the subscription when observation ends. */
  addOnPressListener(listener: () => void): ListenerSubscription
}

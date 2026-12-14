import { useCallback, useImperativeHandle, useLayoutEffect, useRef, type RefAttributes } from "react";
import { Button as ButtonHybrid } from "../specs/Button.nitro";
import type { Button as NativeButton, ButtonControlSize, ButtonStyle } from "../specs/Button.nitro";
import { viewPropsSetters } from "../ViewPropSetters";
import { registerView } from "../ViewRegistry";
import type { SharedViewProps } from "./View";

/** Props for the internal Button host. */
export type ButtonHostProps = Omit<SharedViewProps, "children"> & {
  /** Title text. Omit for no title. */
  title?: string;
  /**
   * Visual style, named after `UIButton.Configuration`. Android maps it to a Material button:
   * text for `plain`, tonal for `gray`, `tinted` and `glass`, outlined for `bordered`, and
   * filled for `filled` and `prominentGlass`. On iOS, `glass` and `prominentGlass` are Liquid
   * Glass on iOS 26 and later, and fall back to `gray` and `filled` before it. Defaults to plain.
   */
  buttonStyle?: ButtonStyle;
  /**
   * Control size. On iOS, `regular` maps to `UIButton.Configuration.Size.medium`.
   * Defaults to regular.
   */
  controlSize?: ButtonControlSize;
  /** Whether the button ignores touches and dims. Defaults to false. */
  disabled?: boolean;
};

/** Props for the Button component. The ref exposes the native {@linkcode NativeButton}. */
export type ButtonProps = ButtonHostProps & RefAttributes<NativeButton> & {
  /** Called when the user presses the button. */
  onPress?: () => void;
};

const ButtonHost = registerView("Button", () => new ButtonHybrid(), {
  ...viewPropsSetters,
  title(view, propValue) {
    view.title = propValue;
  },
  buttonStyle(view, propValue) {
    view.buttonStyle = propValue ?? "plain";
  },
  controlSize(view, propValue) {
    view.controlSize = propValue ?? "regular";
  },
  disabled(view, propValue) {
    view.isEnabled = propValue !== true;
  },
});

/**
 * A platform push button: `UIButton` with a `UIButton.Configuration` on iOS and a Material button
 * on Android. Layout uses the button's natural size unless `layout` sets one; the button fills
 * its laid-out frame.
 */
export function Button({ onPress, ref, ...props }: ButtonProps) {
  const buttonRef = useRef<NativeButton | null>(null);
  const latestOnPress = useRef(onPress);

  useLayoutEffect(() => {
    latestOnPress.current = onPress;
  });

  const attachButton = useCallback((view: NativeButton | null) => {
    buttonRef.current = view;
    if (view === null) {
      return;
    }
    const subscription = view.addOnPressListener(() => {
      latestOnPress.current?.();
    });
    return () => {
      subscription.remove();
      buttonRef.current = null;
    };
  }, []);

  useImperativeHandle(ref, () => {
    const view = buttonRef.current;
    if (view === null) {
      throw new Error("Button native view is not mounted.");
    }
    return view;
  }, []);

  return <ButtonHost {...props} ref={attachButton} />;
}

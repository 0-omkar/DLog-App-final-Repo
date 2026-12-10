//
//  KeyboardDismissManager.swift
//  DLogXapp
//

import UIKit
import SwiftUI

final class KeyboardDismissManager: NSObject, UIGestureRecognizerDelegate {
    static let shared = KeyboardDismissManager()
    private weak var attachedWindow: UIWindow?
    private var tapGesture: UITapGestureRecognizer?

    private override init() {
        super.init()
    }

    func attach(to window: UIWindow?) {
        guard let window = window else { return }
        if attachedWindow === window && tapGesture != nil { return }

        if let existing = tapGesture, let prev = attachedWindow {
            prev.removeGestureRecognizer(existing)
        }

        let gesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        gesture.cancelsTouchesInView = false
        gesture.delegate = self
        window.addGestureRecognizer(gesture)

        self.attachedWindow = window
        self.tapGesture = gesture
    }

    @objc private func handleTap() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchView = touch.view else { return true }

        // If the touch is directly on a text input, don't dismiss so the field gains focus or keeps cursor
        if touchView is UITextField || touchView is UITextView {
            return false
        }

        // If the touch is inside the keyboard hierarchy or system input view, don't dismiss
        var current: UIView? = touchView
        while let view = current {
            let className = NSStringFromClass(type(of: view))
            if className.contains("Keyboard") || className.contains("Input") || className.contains("RemoteKeyboard") {
                return false
            }
            current = view.superview
        }

        return true
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        return true
    }
}

struct KeyboardDismissOnTapModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(KeyboardWindowHook())
    }
}

private struct KeyboardWindowHook: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = HookView()
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let window = uiView.window {
            KeyboardDismissManager.shared.attach(to: window)
        }
    }

    class HookView: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let window = self.window {
                KeyboardDismissManager.shared.attach(to: window)
            }
        }
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        self.modifier(KeyboardDismissOnTapModifier())
    }
}

//
//  KeyboardCaptureView.swift
//  Kachari
//
//  Created by YOSHiTAK on 2026/08/10.
//

import SwiftUI

struct KeyboardCaptureView: UIViewRepresentable {
    let onKeyPress: (_ isEnter: Bool) -> Void

    func makeUIView(context: Context) -> KeyCaptureUIView {
        let view = KeyCaptureUIView()
        view.onKeyPress = onKeyPress
        view.backgroundColor = .clear
        DispatchQueue.main.async {
            view.becomeFirstResponder()
        }
        return view
    }

    func updateUIView(_ uiView: KeyCaptureUIView, context: Context) {
        uiView.onKeyPress = onKeyPress
        if !uiView.isFirstResponder {
            DispatchQueue.main.async {
                uiView.becomeFirstResponder()
            }
        }
    }
}

class KeyCaptureUIView: UIView {
    var onKeyPress: ((_ isEnter: Bool) -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        for press in presses {
            if let key = press.key {
                let isEnter = key.keyCode == .keyboardReturnOrEnter || key.keyCode == .keypadEnter
                onKeyPress?(isEnter)
                return
            }
        }
        super.pressesBegan(presses, with: event)
    }
}

struct EnterKeyModifier: ViewModifier {
    let action: () -> Void
    @FocusState private var isFocused: Bool

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content
                .focusable()
                .focused($isFocused)
                .onKeyPress(.return) {
                    action()
                    return .handled
                }
                .onAppear { isFocused = true }
        } else {
            content.overlay {
                KeyboardCaptureView { isEnter in
                    if isEnter { action() }
                }
                .frame(width: 1, height: 1)
                .opacity(0)
            }
        }
    }
}

extension View {
    func onEnterKey(perform action: @escaping () -> Void) -> some View {
        modifier(EnterKeyModifier(action: action))
    }
}

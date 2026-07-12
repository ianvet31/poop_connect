import SwiftUI
import PencilKit

struct DrawingCanvasView: View {
    @Environment(\.dismiss) private var dismiss
    var onSend: (UIImage) -> Void

    @State private var canvas = PKCanvasView()
    @State private var toolPicker = PKToolPicker()

    var body: some View {
        NavigationStack {
            CanvasRepresentable(canvas: $canvas, toolPicker: toolPicker)
                .background(Theme.porcelain)
                .navigationTitle("Draw")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Send") {
                            let image = canvas.drawing.image(from: canvas.bounds, scale: UIScreen.main.scale)
                            onSend(image)
                            dismiss()
                        }
                    }
                }
        }
    }
}

private struct CanvasRepresentable: UIViewRepresentable {
    @Binding var canvas: PKCanvasView
    let toolPicker: PKToolPicker

    func makeUIView(context: Context) -> PKCanvasView {
        canvas.drawingPolicy = .anyInput
        canvas.backgroundColor = .white
        toolPicker.setVisible(true, forFirstResponder: canvas)
        toolPicker.addObserver(canvas)
        canvas.becomeFirstResponder()
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

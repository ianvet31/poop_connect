import SwiftUI

struct ChatView: View {
    @StateObject private var viewModel: ChatViewModel
    @State private var draftText = ""
    @State private var showDrawing = false
    @State private var showEndConfirm = false
    let onExit: () -> Void

    init(session: Session, myUID: String, onExit: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(session: session, myUID: myUID))
        self.onExit = onExit
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(message: message, isMine: message.senderId == viewModel.myUID)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _ in
                    if let last = viewModel.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            inputBar
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("🚽 In Session")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { showEndConfirm = true }
                    .foregroundColor(Theme.accentYellow)
            }
        }
        .confirmationDialog("Finish up and leave the chat?", isPresented: $showEndConfirm, titleVisibility: .visible) {
            Button("I'm Done", role: .destructive) {
                viewModel.endSession()
            }
            Button("Keep Chatting", role: .cancel) {}
        }
        .sheet(isPresented: $showDrawing) {
            DrawingCanvasView { image in
                viewModel.sendDrawing(image)
            }
        }
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
        .onChange(of: viewModel.sessionEnded) { ended in
            if ended { onExit() }
        }
    }

    private var inputBar: some View {
        HStack(spacing: 12) {
            Button {
                showDrawing = true
            } label: {
                Image(systemName: "pencil.tip.crop.circle")
                    .font(.title2)
                    .foregroundColor(Theme.accentYellow)
            }

            TextField("Say something...", text: $draftText)
                .textFieldStyle(.plain)
                .padding(10)
                .background(Theme.tile.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .foregroundColor(Theme.porcelain)

            Button {
                viewModel.sendText(draftText)
                draftText = ""
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
                    .foregroundColor(Theme.bowlBlue)
            }
        }
        .padding()
        .background(Theme.background)
    }
}

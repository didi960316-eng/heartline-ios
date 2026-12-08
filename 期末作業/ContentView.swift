import SwiftUI

private enum HeartlineRoute: Hashable {
    case addContact
    case editContact(SupportContact)
    case chatList
    case chatRoom(SupportContact)
    case profileSettings
    case missedCall(SupportContact)
    case callSummary(contact: SupportContact, durationSeconds: Int)
}

private enum HeartlineCallModal: Identifiable {
    case calling(SupportContact)
    case activeCall(contact: SupportContact, startDate: Date)
    case incomingCall(SupportContact)

    var id: String {
        switch self {
        case .calling(let contact):
            return "calling-\(contact.id)"
        case .activeCall(let contact, _):
            return "active-\(contact.id)"
        case .incomingCall(let contact):
            return "incoming-\(contact.id)"
        }
    }
}

struct ContentView: View {
    @Environment(ContactStore.self) private var store

    @State private var path: [HeartlineRoute] = []
    @State private var activeModal: HeartlineCallModal?
    @State private var minimizedCall:
        (contact: SupportContact, startDate: Date)?
    @State private var isShowingWelcomeReplay = false

    var body: some View {
        Group {
            if !store.hasCompletedOnboarding || isShowingWelcomeReplay {
                WelcomeView(
                    onSkip: {
                        withAnimation(.easeOut(duration: 0.24)) {
                            store.hasCompletedOnboarding = true
                            isShowingWelcomeReplay = false
                        }
                    },
                    onAddFirstContact: {
                        withAnimation(.easeOut(duration: 0.24)) {
                            store.hasCompletedOnboarding = true
                            isShowingWelcomeReplay = false
                            path = [.addContact]
                        }
                    },
                    onExploreHome: {
                        withAnimation(.easeOut(duration: 0.24)) {
                            store.hasCompletedOnboarding = true
                            isShowingWelcomeReplay = false
                            path = []
                        }
                    }
                )
            } else {
                NavigationStack(path: $path) {
                    HomeContactsView(
                        minimizedCall: minimizedCall,
                        onResumeMinimizedCall: {
                            if let minimized = minimizedCall {
                                minimizedCall = nil
                                activeModal = .activeCall(
                                    contact: minimized.contact,
                                    startDate: minimized.startDate
                                )
                            }
                        },
                        onOpenChatList: {
                            path.append(.chatList)
                        },
                        onOpenProfile: {
                            path.append(.profileSettings)
                        },
                        onAddContact: {
                            path.append(.addContact)
                        },
                        onEditContact: { contact in
                            path.append(.editContact(contact))
                        },
                        onOpenChatRoom: { contact in
                            path.append(.chatRoom(contact))
                        },
                        onCallContact: { contact in
                            startCall(to: contact)
                        }
                    )
                    .navigationDestination(for: HeartlineRoute.self) { route in
                        destinationView(for: route)
                    }
                }
                .fullScreenCover(item: $activeModal) { modal in
                    modalView(for: modal)
                }
            }
        }
        .preferredColorScheme(store.userProfile.isDarkMode ? .dark : .light)
    }

    // MARK: - Navigation Destinations

    @ViewBuilder
    private func destinationView(for route: HeartlineRoute) -> some View {
        switch route {
        case .addContact:
            AddContactView()

        case .editContact(let contact):
            AddContactView(existingContact: contact)

        case .chatList:
            ChatListView(
                onAddContact: {
                    path.append(.addContact)
                },
                onSelectContact: { contact in
                    path.append(.chatRoom(contact))
                }
            )

        case .chatRoom(let contact):
            ChatRoomView(
                contact: contact,
                onCallContact: { target in
                    startCall(to: target)
                }
            )

        case .profileSettings:
            ProfileSettingsView(
                onPreviewIncomingCall: {
                    let target =
                        store.trustedContacts.first
                        ?? DefaultHelplines.initialTrustedContacts[0]
                    activeModal = .incomingCall(target)
                },
                onReplayWelcome: {
                    path = []
                    withAnimation(.easeOut(duration: 0.24)) {
                        isShowingWelcomeReplay = true
                    }
                }
            )

        case .missedCall(let contact):
            MissedCallFallbackView(
                contact: contact,
                onOpenChatRoom: { target in
                    path.append(.chatRoom(target))
                },
                onCallContact: { target in
                    startCall(to: target)
                }
            )

        case .callSummary(let contact, let durationSeconds):
            CallSummaryView(
                contact: contact,
                durationSeconds: durationSeconds,
                onGoHome: {
                    path.removeAll()
                },
                onOpenChatRoom: {
                    path = [.chatRoom(contact)]
                }
            )
        }
    }

    // MARK: - Full-Screen Call Modals

    @ViewBuilder
    private func modalView(for modal: HeartlineCallModal) -> some View {
        switch modal {
        case .calling(let contact):
            CallingOverlayView(
                contact: contact,
                onConnected: {
                    let startDate = Date()
                    minimizedCall = nil
                    activeModal = .activeCall(
                        contact: contact,
                        startDate: startDate
                    )
                },
                onMissed: {
                    minimizedCall = nil
                    activeModal = nil
                    path.append(.missedCall(contact))
                },
                onCancel: {
                    activeModal = nil
                }
            )

        case .activeCall(let contact, let startDate):
            ActiveCallView(
                contact: contact,
                startDate: startDate,
                onMinimize: {
                    minimizedCall = (contact: contact, startDate: startDate)
                    activeModal = nil
                },
                onMissed: {
                    minimizedCall = nil
                    activeModal = nil
                    path.append(.missedCall(contact))
                },
                onEndCall: { elapsed in
                    minimizedCall = nil
                    activeModal = nil
                    path.append(
                        .callSummary(contact: contact, durationSeconds: elapsed)
                    )
                }
            )

        case .incomingCall(let contact):
            IncomingCallView(
                contact: contact,
                onDecline: {
                    activeModal = nil
                },
                onReplyText: {
                    activeModal = nil
                    path.append(.chatRoom(contact))
                },
                onAccept: {
                    minimizedCall = nil
                    activeModal = .activeCall(
                        contact: contact,
                        startDate: Date()
                    )
                }
            )
        }
    }

    // MARK: - Call Helper

    private func startCall(to contact: SupportContact) {
        minimizedCall = nil
        activeModal = .calling(contact)
    }
}

#Preview {
    ContentView()
        .environment(ContactStore.previewStore())
}

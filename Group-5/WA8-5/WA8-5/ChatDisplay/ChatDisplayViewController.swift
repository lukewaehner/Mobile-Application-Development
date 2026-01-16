import CommonCrypto
import FirebaseAuth
import FirebaseFirestore
import UIKit

class ChatDisplayViewController: UIViewController {
    var currentUser: FirebaseAuth.User?
    var friend: Friend?

    var chatView = ChatDisplayView()
    var database = Firestore.firestore()
    var messages: [Message] = []
    var listener: ListenerRegistration?

    override func loadView() {
        view = chatView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = friend?.name ?? "Chat"
        navigationController?.navigationBar.prefersLargeTitles = false

        chatView.tableView.delegate = self
        chatView.tableView.dataSource = self
        chatView.tableView.separatorStyle = .none
        chatView.tableView.rowHeight = UITableView.automaticDimension
        chatView.tableView.estimatedRowHeight = 80
        chatView.tableView.backgroundColor = .white

        chatView.buttonSend.addTarget(self, action: #selector(sendTapped), for: .touchUpInside)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startListening()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        listener?.remove()
    }

    // MARK: - Generate Chat ID (MD5 of sorted emails)

    private func chatId() -> String {
        guard let me = currentUser?.email?.lowercased(),
              let friendEmail = friend?.email.lowercased()
        else {
            return "unknown"
        }
        let sorted = [me, friendEmail].sorted()
        let combined = sorted.joined()
        let data = Data(combined.utf8)
        var hash = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
        data.withUnsafeBytes {
            _ = CC_MD5($0.baseAddress, CC_LONG(data.count), &hash)
        }
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Realtime Listener

    private func startListening() {
        let id = chatId()

        listener = database.collection("chats")
            .document(id)
            .collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener(includeMetadataChanges: false) { [weak self] querySnapshot, error in
                guard let self = self else { return }

                if let error = error {
                    print("Error loading messages: \(error.localizedDescription)")
                    self.showAlert("Error loading messages: \(error.localizedDescription)")
                    return
                }

                guard let documents = querySnapshot?.documents else {
                    self.messages = []
                    DispatchQueue.main.async {
                        self.chatView.tableView.reloadData()
                    }
                    return
                }

                self.messages.removeAll()
                for document in documents {
                    do {
                        let message = try document.data(as: Message.self)
                        self.messages.append(message)
                    } catch {
                        print("Error decoding message: \(error)")
                    }
                }

                print("Loaded \(self.messages.count) messages")

                DispatchQueue.main.async {
                    self.chatView.tableView.reloadData()
                    self.scrollToBottom()
                }
            }
    }

    // MARK: - Send Message

    @objc private func sendTapped() {
        guard let text = chatView.textFieldMessage.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty
        else {
            showAlert("Please type a message.")
            return
        }

        guard let me = currentUser?.email,
              let name = currentUser?.displayName
        else {
            showAlert("User info missing.")
            return
        }

        let msg = Message(senderEmail: me, senderName: name, text: text)
        let id = chatId()

        do {
            _ = try database.collection("chats")
                .document(id)
                .collection("messages")
                .addDocument(from: msg) { [weak self] error in
                    if let error = error {
                        print("Send failed: \(error.localizedDescription)")
                        self?.showAlert("Send failed: \(error.localizedDescription)")
                    } else {
                        print("Message sent successfully")
                        DispatchQueue.main.async {
                            self?.chatView.textFieldMessage.text = ""
                        }
                    }
                }
        } catch {
            print("Encoding error: \(error.localizedDescription)")
            showAlert("Encoding error: \(error.localizedDescription)")
        }
    }

    // MARK: - Scroll to Bottom

    private func scrollToBottom() {
        guard !messages.isEmpty else { return }
        let indexPath = IndexPath(row: messages.count - 1, section: 0)
        chatView.tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
    }

    // MARK: - Helper

    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: "Notice", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - Table View

extension ChatDisplayViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        return messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let msg = messages[indexPath.row]
        let isMe = msg.senderEmail.lowercased() == currentUser?.email?.lowercased()

        let cellID = isMe ? Configs.TableViewSelfChatID : Configs.TableViewFriendChatID
        let cell = tableView.dequeueReusableCell(withIdentifier: cellID, for: indexPath) as! BaseChatTableViewCell

        cell.labelName.text = msg.senderName
        cell.labelText.text = msg.text

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short
        cell.labelTime.text = dateFormatter.string(from: msg.timestamp)

        return cell
    }
}

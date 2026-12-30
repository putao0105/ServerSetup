import SwiftUI
import PhotosUI
import UIKit

struct ContentView: View {
    // MARK: - 每個輸入元件綁定的資料
    @State private var serverName = ""                  // TextField
    @State private var adminID = ""                     // TextField
    @State private var maxPlayers = 10                  // Stepper
    @State private var viewDistance = 10.0              // Slider
    @State private var pvp = true                       // Toggle
    @State private var whitelist = false                // Toggle
    @State private var onlineMode = true                // Toggle
    @State private var difficulty: Difficulty = .normal // Picker（segmented）
    @State private var gameMode: GameMode = .survival   // Picker（menu）
    @State private var version = gameVersions[0]        // Picker（wheel）
    @State private var openDate = Date()                // DatePicker
    @State private var eventDates: Set<DateComponents> = []   // MultiDatePicker
    @State private var rules = "1. 不要偷別人的東西\n2. 不要炸別人的家\n3. 玩得開心"  // TextEditor
    @State private var themeColor: Color = .green       // ColorPicker
    @State private var photoItem: PhotosPickerItem? = nil   // PhotosPicker
    @State private var iconImage: Image? = nil

    // MARK: - alert 用的狀態
    @State private var showResultAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            Form {
                // 即時預覽卡（長按有 contextMenu）
                Section {
                    previewCard
                        .contextMenu {
                            Button("複製伺服器名稱", systemImage: "doc.on.doc") {
                                UIPasteboard.general.string = serverName
                            }
                            Button("隨機取名", systemImage: "dice") {
                                serverName = ["葡萄生存服", "紅石工程師之家", "宿舍 SMP", "台大方塊村"].randomElement()!
                            }
                            Button("重設全部", systemImage: "arrow.counterclockwise", role: .destructive) {
                                showResetAlert = true
                            }
                        }
                } footer: {
                    Text("長按預覽卡可以複製名稱、隨機取名或重設")
                }

                Section("基本資料") {
                    TextField("伺服器名稱", text: $serverName)
                    TextField("管理員 Minecraft ID（至少 3 個字）", text: $adminID)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(iconImage == nil ? "選擇伺服器圖示" : "更換伺服器圖示", systemImage: "photo")
                    }
                    ColorPicker("主題色", selection: $themeColor, supportsOpacity: false)
                }

                Section("遊戲設定") {
                    Picker("版本", selection: $version) {
                        ForEach(gameVersions, id: \.self) { v in
                            Text(v).tag(v)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 110)

                    Picker("遊戲模式", selection: $gameMode) {
                        ForEach(GameMode.allCases) { mode in
                            Text("\(mode.emoji) \(mode.rawValue)").tag(mode)
                        }
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading) {
                        Text("難度")
                        Picker("難度", selection: $difficulty) {
                            ForEach(Difficulty.allCases) { d in
                                Text(d.rawValue).tag(d)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    Stepper("最大玩家數：\(maxPlayers) 人", value: $maxPlayers, in: 2...100)

                    VStack(alignment: .leading) {
                        Text("視距：\(Int(viewDistance)) chunks")
                        Slider(value: $viewDistance, in: 2...32, step: 1) {
                            Text("視距")
                        } minimumValueLabel: {
                            Text("2")
                        } maximumValueLabel: {
                            Text("32")
                        }
                    }

                    Toggle("PVP", isOn: $pvp)
                    Toggle("白名單", isOn: $whitelist)
                    Toggle("正版驗證（online-mode）", isOn: $onlineMode)
                }

                Section("時間") {
                    DatePicker("開服時間", selection: $openDate, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                    MultiDatePicker("活動日", selection: $eventDates)
                    Text("已選 \(eventDates.count) 天活動日")
                        .foregroundStyle(.secondary)
                }

                Section("伺服器規則") {
                    TextEditor(text: $rules)
                        .frame(minHeight: 110)
                }

                Section {
                    Button {
                        submit()
                    } label: {
                        Text("建立伺服器 🚀")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    Button("重設", role: .destructive) {
                        showResetAlert = true
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("開服小幫手")
            .tint(themeColor)
            // 選了照片之後把它讀成 Image
            .onChange(of: photoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        iconImage = Image(uiImage: uiImage)
                    }
                }
            }
            // 結果 alert（成功或錯誤）
            .alert(alertTitle, isPresented: $showResultAlert) {
                Button("好") { }
            } message: {
                Text(alertMessage)
            }
            // 重設確認 alert
            .alert("確定要重設全部設定嗎？", isPresented: $showResetAlert) {
                Button("重設", role: .destructive) { reset() }
                Button("取消", role: .cancel) { }
            } message: {
                Text("所有輸入的內容都會清空")
            }
        }
    }

    // MARK: - 預覽卡
    var previewCard: some View {
        HStack(alignment: .top, spacing: 14) {
            Group {
                if let iconImage {
                    iconImage
                        .resizable()
                        .scaledToFill()
                } else {
                    Text("🟩")
                        .font(.system(size: 40))
                }
            }
            .frame(width: 64, height: 64)
            .background(themeColor.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(serverName.isEmpty ? "未命名伺服器" : serverName)
                    .font(.headline)
                    .foregroundStyle(themeColor)
                Text("\(gameMode.emoji) \(gameMode.rawValue)・\(difficulty.rawValue)・\(version)")
                    .font(.subheadline)
                Text("👥 0/\(maxPlayers)　👀 \(Int(viewDistance)) chunks　\(pvp ? "⚔️ PVP" : "🕊️ 和平")")
                    .font(.caption)
                Text("開服：\(openDate.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - 按下建立時檢查輸入，顯示 alert
    func submit() {
        let name = serverName.trimmingCharacters(in: .whitespaces)
        let admin = adminID.trimmingCharacters(in: .whitespaces)

        if name.isEmpty {
            alertTitle = "還沒取名字 🤔"
            alertMessage = "請先輸入伺服器名稱，或長按預覽卡隨機取一個。"
        } else if admin.count < 3 {
            alertTitle = "管理員 ID 太短"
            alertMessage = "Minecraft ID 至少要 3 個字。"
        } else if gameMode == .hardcore && difficulty != .hard {
            alertTitle = "設定衝突 💀"
            alertMessage = "極限模式只能搭配「困難」難度，請把難度改成困難。"
        } else if !onlineMode && !whitelist {
            alertTitle = "安全性警告 ⚠️"
            alertMessage = "關閉正版驗證又沒開白名單，任何人都能用別人的名字登入。建議打開白名單。"
        } else {
            alertTitle = "伺服器建立成功 🎉"
            alertMessage = """
            \(name)（\(version)）
            模式：\(gameMode.rawValue)｜難度：\(difficulty.rawValue)
            最多 \(maxPlayers) 人｜視距 \(Int(viewDistance))
            PVP：\(pvp ? "開" : "關")｜白名單：\(whitelist ? "開" : "關")
            開服：\(openDate.formatted(date: .long, time: .shortened))
            活動日：\(eventDates.count) 天
            管理員：\(admin)
            """
        }
        showResultAlert = true
    }

    func reset() {
        serverName = ""
        adminID = ""
        maxPlayers = 10
        viewDistance = 10
        pvp = true
        whitelist = false
        onlineMode = true
        difficulty = .normal
        gameMode = .survival
        version = gameVersions[0]
        openDate = Date()
        eventDates = []
        rules = ""
        themeColor = .green
        photoItem = nil
        iconImage = nil
    }
}

#Preview {
    ContentView()
}

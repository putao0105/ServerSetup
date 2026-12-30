# #7 結合各種輸入元件 & 顯示 alert｜Minecraft 開服小幫手 🟩

> GitHub：https://github.com/putao0105/ServerSetup

## 開發動機
我自己有架過 Minecraft 伺服器，每次開服都要調一堆設定：難度、模式、人數、視距、白名單⋯⋯。所以我把這些設定做成一張表單，填完就能看到伺服器的預覽卡，按下建立時還會幫你檢查設定有沒有問題。

## 用到的輸入元件
| 元件 | 用途 |
|---|---|
| TextField | 伺服器名稱、管理員 ID |
| PhotosPicker | 選擇伺服器圖示 |
| ColorPicker | 主題色（預覽卡與整個 App 的顏色會跟著變） |
| Picker（wheel） | 遊戲版本 |
| Picker（menu） | 遊戲模式 |
| Picker（segmented） | 難度 |
| Stepper | 最大玩家數 2～100 |
| Slider | 視距 2～32 chunks |
| Toggle | PVP、白名單、正版驗證 |
| DatePicker | 開服日期與時間（不能選過去的時間） |
| MultiDatePicker | 選多天活動日 |
| TextEditor | 伺服器規則 |
| contextMenu | 長按預覽卡：複製名稱、隨機取名、重設 |
| alert | 建立結果（成功／各種錯誤）、重設確認 |

## alert 的檢查邏輯
- 沒有輸入名稱 → 「還沒取名字」
- 管理員 ID 少於 3 個字 → 「管理員 ID 太短」
- 極限模式但難度不是困難 → 「設定衝突」
- 關閉正版驗證又沒開白名單 → 「安全性警告」
- 全部沒問題 → 顯示完整的伺服器設定摘要
- 按重設 → 兩個按鈕的確認 alert（重設／取消）

## 重點程式
```swift
.alert(alertTitle, isPresented: $showResultAlert) {
    Button("好") { }
} message: {
    Text(alertMessage)
}
```
```swift
.onChange(of: photoItem) { _, newItem in
    Task {
        if let data = try? await newItem?.loadTransferable(type: Data.self),
           let uiImage = UIImage(data: data) {
            iconImage = Image(uiImage: uiImage)
        }
    }
}
```

## 截圖

<img src="medium/iphone-1-form.png" width="220"> <img src="medium/iphone-2-context-menu.png" width="220"> <img src="medium/iphone-3-settings.png" width="220"> <img src="medium/iphone-4-dates-rules.png" width="220"> <img src="medium/iphone-5-alert-error.png" width="220"> <img src="medium/iphone-6-alert-success.png" width="220">

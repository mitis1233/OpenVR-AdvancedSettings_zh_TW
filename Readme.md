![language](https://img.shields.io/badge/Language-C%2B%2B20%2C%20QML-green.svg)
![dependencies](https://img.shields.io/badge/Dependencies-OpenVR%2C%20Qt6%2C%20Vulkan-green.svg)
![license_gpl3](https://img.shields.io/badge/License-GPL%203.0-green.svg)

[![Discord Shield](https://discordapp.com/api/guilds/593808397304987648/widget.png?style=shield)](https://discordapp.com/api/guilds/593808397304987648/widget.png?style=shield)

# OpenVR Advanced Settings Overlay（OVR Advanced Settings）

這是一個掛在 OpenVR 儀表板（Dashboard）上的進階設定覆蓋介面，讓你不必離開 VR，就能調整 SteamVR、遊玩空間、導護系統、音訊、影像與各種實用工具。

本文件為**繁體中文客製版**說明，已補上目前移植到新版的首頁功能、1% 最低亮度、校正與重置邏輯，以及 Windows 編譯與可攜版說明。

![介面範例](docs/screenshots/InVRScreenshot.png)

## 目錄

- [本版重點改動](#changes)
- [功能總覽](#features)
- [使用方式](#usage)
  - [Windows](#windows)
  - [Linux](#linux)
  - [指南文件](#guides)
  - [按鍵綁定動作](#bindings)
  - [預設按鍵綁定](#default-bindings)
  - [命令列參數](#command-line-arguments)
  - [INI 設定檔選項](#ini-file-options)
  - [解除安裝](#un-installing)
- [各頁面說明](#documentation)
  - [首頁](#top-page)
  - [動態設定](#motion-page)
  - [面向設定](#orient-page)
  - [轉向設定](#rotation-page)
  - [SteamVR](#steamvr-page)
  - [裝置配對資訊](#steamvr-pair-page)
  - [音訊設定](#audio-page)
  - [影像設定](#video-page)
  - [導護系統設定](#chaperone-page)
  - [實用功能](#utilities-page)
  - [統計數據](#statistics-page)
  - [OVRAS 設定](#settings-page)
- [如何編譯](#how-to-compile)
- [翻譯與語系](#translations)
- [注意事項](#notes)
- [常見問題](#common-issues)
- [授權](#license)

<a id="changes"></a>
## 本版重點改動（繁體中文客製版）

- **首頁移植舊版自訂區塊**：首頁現在提供「亮度」、「俯仰 (Pitch)」、「高度切換／重力地面高度偏移」、「重力」與「麥克風」區塊，操作方式沿用舊版首頁。
- **亮度最低降到 1%**：首頁與「影像設定」頁的亮度滑桿範圍皆為 **1%～100%**，也可直接輸入 1～100% 的數值。
- **俯仰校正與重置**：
  - **正前方校正**：依目前頭戴顯示器（HMD）的視線方向，把俯仰調整到水平。
  - **VRC 校正**：除了水平之外，也會對齊偏擺（Yaw）與翻滾（Roll，未鎖定時），適合 VRChat 等需要對齊前方與地面的情境。
  - **重置**：還原最後一次校正前的狀態（俯仰、偏擺、翻滾、位移與校正樓地板）；若沒有校正紀錄，則將俯仰歸零。重置後會立即重新套用遊玩空間變換，避免殘留舊的傾斜。
  - **鎖定俯仰**：鎖定後可避免誤觸校正或加減俯仰。
- **廣義重力與校正樓地板**：校正後重力方向會跟隨新的世界方向；重力樓地板高度與「高度切換」偏移會一起考量，並支援重力時間步進（gravity time step）。
- **高度切換／重力地面高度偏移**：可快速在「站立」與「坐下」高度之間切換，也能直接從 Y 軸偏移量帶入高度偏移。
- **重力設定整合到首頁**：包含開關、重力強度、月球／火星／地球／木星快速按鈕、保留動量、摩擦力與甩動強度（1x／2x／3x）。
- **Windows 11 縮放**：沿用新版 Qt 的 `QHighDpi` 高 DPI 處理，不再移植舊版手動座標縮放。
- **繁體中文介面**：已補齊首頁新功能的繁體中文翻譯，中文字型使用 Noto Sans TC／Noto Sans CJK。
- **一鍵編譯與可攜版**：本機提供 `Z:\A\build.bat`，會自動載入 MSVC、Qt、CMake、Ninja 與 Vulkan 環境，依 `docs/building.md` 流程編譯，最後產生可攜資料夾 `out\portable\x64-Release`（含 Qt 與 MSVC 執行階段，可整包複製到其他電腦執行）。

> 首頁原本的「Profiles（設定檔）」與「Stats（統計）」區塊目前為隱藏狀態，功能仍保留在對應頁面（設定檔可在動態、影像與導護系統頁使用，統計可在「統計數據」頁查看）。

<a id="features"></a>
## 功能總覽

以下功能都可以在 VR 內直接操作，不需要拿下頭戴顯示器：

- 調整超取樣（Supersampling）數值。
- 開關動態平滑（Motion Smoothing）與進階超取樣過濾（Advanced Supersample Filtering）。
- 將超取樣與重新投影設定存成設定檔，隨時套用。
- 調整 SteamVR 設定中沒有的導護系統（Chaperone）選項，例如讓邊界完全隱形。
- 導護系統接近警告：可設定多種警告方式。
- 導護系統設定檔：在 VR 內快速切換邊界幾何與相關設定。
- 暫時移動與旋轉遊玩空間。
- 地面高度校正（Knuckles 控制器與 Vive 控制器皆可使用）。
- 地面中心校正。
- 顯示多種效能統計與其他統計（例如頭戴顯示器旋轉次數）。
- 控制音訊裝置、音量與鏡像裝置。
- 用 VR 控制器按鍵控制麥克風（按鍵發話或按鍵靜音）。
- 簡單的鬧鐘。
- 玩家高度切換。
- 定格轉向（Snap Turn）功能。
- 進階空間功能：重力、空間轉向與空間拖曳。
- 控制媒體播放器（播放／暫停、下一首、上一首、停止）。
- 送出鍵盤按鍵（例如 Alt+Tab、Alt+Enter、Backspace 等）。
- 把 VR 控制器按鍵綁定成鍵盤輸入（例如在 VR 中快速靜音語音通訊軟體）。
- 中央標示與旋轉指示。
- 以上功能也能在桌面視窗中使用。

<a id="usage"></a>
## 使用方式

<a id="windows"></a>
### Windows

#### Steam 版

可從 Steam 取得原版：[OVR Advanced Settings](https://store.steampowered.com/app/1009850/OVR_Advanced_Settings/)

**注意：** 若改用 Steam 版，請先解除安裝其他版本。

#### 可攜版（Standalone）

本機編譯完成後，完整可攜版位於：

```text
out\portable\x64-Release\AdvancedSettings.exe
```

整個 `out\portable\x64-Release` 資料夾就是一份獨立可執行環境，內含：

- `AdvancedSettings.exe`
- Qt 執行階段 DLL、QML 模組與外掛
- MSVC 執行階段 DLL
- `fonts` 字型資料夾
- 相對路徑的 `qt.conf`（`Prefix=.`、`Plugins=.`、`QmlImports=qml`）

也就是說，把整個資料夾複製到其他 Windows 10／11 x64 電腦後，只要該電腦有安裝 SteamVR，不需要另外安裝 Qt 或 Visual Studio 即可執行。

第一次使用時，請在 **SteamVR 已啟動** 的狀態下執行 `AdvancedSettings.exe` 一次，程式會向 SteamVR 註冊，之後 SteamVR 啟動時就會自動啟動（可在設定頁關閉自動啟動）。

升級既有版本時，請先關閉 SteamVR，刪除舊的程式資料夾（或直接覆蓋），再啟動 SteamVR 並執行一次 `AdvancedSettings.exe`。

<a id="linux"></a>
### Linux

#### Steam for Linux

可從 Steam 取得：[OVR Advanced Settings](https://store.steampowered.com/app/1009850/OVR_Advanced_Settings/)

**注意：** 若改用 Steam 版，請先解除安裝其他版本。

#### 可攜版（Standalone Linux）

原版可從 [release 頁面](https://github.com/OpenVR-Advanced-Settings/OpenVR-AdvancedSettings/releases) 下載最新版可攜壓縮檔並解壓縮。

Linux 可攜版可能需要系統額外提供以下函式庫（多數 Linux 發行版已內建）：

- PipeWire（或編譯時選用的 PulseAudio）
- X11
- C／C++ 執行階段函式庫
- Vulkan 與 OpenGL 函式庫（顯示卡驅動應會提供）
- SteamVR

直接執行 `AdvancedSettings` 即可完成初次安裝。

<a id="guides"></a>
## 指南文件

- [Kung's 3.0 新功能總覽（影片／YouTube）](https://youtu.be/2ZHdjOfnqOU)
- [SteamVR Input System 按鍵綁定圖文指南（原文）](docs/SteamVRInputGuide.md)
- [鍵盤綁定系統指南（原文）](docs/keyboard_input_guide.md)
- [Lighthouse 裝置配對速查表（原文）](docs/pairing_guide.md)

<a id="bindings"></a>
## 按鍵綁定動作

關於如何正確設定按鍵綁定，請參考上方指南文件。

以下是目前可用的動作。表格中的動作名稱會顯示在 SteamVR Input 介面中，因此保留英文原名，並在括號中附上中文說明。

### 音樂（Music）

與媒體播放器相關的動作。

| 動作 | 類型 | 說明 |
| --- | --- | --- |
| Play Next Track（下一首） | 二元／按鍵 | 等同於鍵盤媒體鍵的「下一首」。 |
| Play Previous Track（上一首） | 二元／按鍵 | 等同於鍵盤媒體鍵的「上一首」。 |
| Pause/Play Track（播放／暫停） | 二元／按鍵 | 等同於鍵盤媒體鍵的「播放／暫停」。 |
| Stop Track（停止） | 二元／按鍵 | 等同於鍵盤媒體鍵的「停止」。 |

### 動態（Motion）

與動態設定頁及空間移動相關的動作。

同時觸發時，標示為「覆寫（Override）」的動作優先於一般動作。例如可把「空間轉向」綁在單擊，把「空間拖曳（Override）」綁在同一顆實體按鍵的雙擊。

| 動作 | 類型 | 說明 |
| --- | --- | --- |
| Left Hand Space Turn（左手空間轉向） | 二元／按鍵 | 按住時依左手控制器旋轉遊玩空間。 |
| Right Hand Space Turn（右手空間轉向） | 二元／按鍵 | 按住時依右手控制器旋轉遊玩空間。 |
| Left Hand Space Drag（左手空間拖曳） | 二元／按鍵 | 按住時依左手控制器位置移動遊玩空間。 |
| Right Hand Space Drag（右手空間拖曳） | 二元／按鍵 | 按住時依右手控制器位置移動遊玩空間。 |
| Left Hand Space Orient（左手空間面向） | 二元／按鍵 | 按住時依左手控制器方向調整遊玩空間面向。 |
| Right Hand Space Orient（右手空間面向） | 二元／按鍵 | 按住時依右手控制器方向調整遊玩空間面向。 |
| Left Hand Space Turn (Legacy)（舊版左手空間轉向） | 二元／按鍵 | 已淘汰，功能與非 Legacy 版本相同。 |
| Right Hand Space Turn (Legacy)（舊版右手空間轉向） | 二元／按鍵 | 已淘汰，功能與非 Legacy 版本相同。 |
| Left Hand Space Drag (Legacy)（舊版左手空間拖曳） | 二元／按鍵 | 已淘汰，功能與非 Legacy 版本相同。 |
| Right Hand Space Drag (Legacy)（舊版右手空間拖曳） | 二元／按鍵 | 已淘汰，功能與非 Legacy 版本相同。 |
| Swap Active Space Drag to Left Hand (Override) | 二元／按鍵 | 已淘汰。 |
| Swap Active Space Drag to Right Hand (Override) | 二元／按鍵 | 已淘汰。 |
| Gravity Toggle（重力開關） | 二元／按鍵 | 按下時切換重力狀態。 |
| Gravity Reverse（重力反轉） | 二元／按鍵 | 按住時暫時反轉重力方向。 |
| Reset Offsets（重置位移） | 二元／按鍵 | 將位移與旋轉重設為 0。 |
| Apply Offsets（套用位移） | 二元／按鍵 | 依目前位移重新校正中心與旋轉。 |
| Height Toggle（高度切換） | 二元／按鍵 | 依動態頁設定的偏移量移動重力樓地板。若重力未啟用，也會同時移動玩家目前的 Y 軸位置。 |
| Snap-Turn Left（向左定格轉向） | 二元／按鍵 | 依動態頁設定值向左旋轉固定角度。 |
| Snap-Turn Right（向右定格轉向） | 二元／按鍵 | 依動態頁設定值向右旋轉固定角度。 |
| Smooth-Turn Left（向左平滑轉向） | 二元／按鍵 | 每幀依設定值向左平滑旋轉。 |
| Smooth-Turn Right（向右平滑轉向） | 二元／按鍵 | 每幀依設定值向右平滑旋轉。 |
| Auto-Turn Toggle（自動轉向開關） | 二元／按鍵 | 切換自動轉向功能開關。 |

### 雜項（Misc.）

沒有明確分類的動作。

| 動作 | 類型 | 說明 |
| --- | --- | --- |
| X-Axis Lock Toggle（鎖定 X 軸） | 二元／按鍵 | 切換位移的 X 軸鎖定。 |
| Y-Axis Lock Toggle（鎖定 Y 軸） | 二元／按鍵 | 切換位移的 Y 軸鎖定。 |
| Z-Axis Lock Toggle（鎖定 Z 軸） | 二元／按鍵 | 切換位移的 Z 軸鎖定。 |
| Chaperone Toggle（導護系統開關） | 二元／按鍵 | 切換導護系統開關。 |
| Keyboard Shortcut One（鍵盤快捷鍵 1） | 二元／按鍵 | 送出設定檔中定義的按鍵組合，預設為 Ctrl+Shift+M（Discord 預設的切換靜音）。 |
| Keyboard Shortcut Two（鍵盤快捷鍵 2） | 二元／按鍵 | 送出設定檔中定義的按鍵組合，預設沒有指定。 |
| Keyboard Shortcut Three（鍵盤快捷鍵 3） | 二元／按鍵 | 送出設定檔中定義的按鍵組合，預設沒有指定。 |
| Key Press Misc（雜項按鍵） | 二元／按鍵 | 送出設定檔中定義的按鍵，預設為 F9。 |

### 系統（System.）

無論目前在哪個情境都會保持有效的動作。

| 動作 | 類型 | 說明 |
| --- | --- | --- |
| Push to Talk（按鍵發話） | 二元／按鍵 | 啟動按鍵發話；若選用按鍵靜音，則會切換成靜音。 |
| Add Left Haptic Click（左手觸覺點擊） | 二元／按鍵 | 模擬左手控制器的觸覺「點擊」回饋。 |
| Add Right Haptic Click（右手觸覺點擊） | 二元／按鍵 | 模擬右手控制器的觸覺「點擊」回饋。 |
| Key Press System（系統按鍵） | 二元／按鍵 | 送出設定檔中定義的按鍵，預設為 F9。 |
| Exclusive Input Toggle（切換單獨輸入） | 二元／按鍵 | 在應用程式按鍵綁定與 OVRAS 按鍵綁定之間切換。**注意：** OVRAS 的系統按鍵綁定永遠保持有效。 |

### 觸覺回饋（Haptics.）

這些動作是隱藏的，且已預設綁定，讓程式能使用頭戴顯示器與控制器的觸覺回饋及接近感測器。

| 動作 | 類型 | 說明 |
| --- | --- | --- |
| Haptics Left（左手觸覺） | 震動 | 左手控制器的觸覺事件處理。**請勿手動綁定此動作。** |
| Haptics Right（右手觸覺） | 震動 | 右手控制器的觸覺事件處理。**請勿手動綁定此動作。** |
| Proximity Sensor（接近感測器） | 二元／按鍵 | 自動連接到頭戴顯示器的接近感測器。**請勿手動綁定此動作**，否則可能出現不可預期的行為。 |

<a id="default-bindings"></a>
## 預設按鍵綁定

### Vive 控制器（Vive Wands）

- 選單按鍵（左右手）
  - **單擊**：空間轉向（對應手）
  - **雙擊**：空間拖曳（對應手）
- 觸控板（右手）
  - **方向鍵下壓**：按鍵發話
- 觸覺回饋已綁定

### Valve Index 控制器（Knuckles）

- B 按鍵（左右手）
  - **單擊**：空間轉向（對應手）
  - **雙擊**：空間拖曳（對應手）
- 扳機（左手）
  - **按下**：按鍵發話
- 觸覺回饋已綁定

### Steam Frame 控制器

- 方向鍵上（左手）與 Y 按鍵（右手）
  - **單擊**：空間轉向（對應手）
  - **雙擊**：空間拖曳（對應手）
- 左手方向鍵下 + 右手同時按住 X 與 A
  - **組合鍵**：重置位移
- 緩衝鍵（左手）
  - **按下**：按鍵發話
- 觸覺回饋已綁定

### WMR 控制器

- 選單按鍵（左右手）
  - **單擊**：空間轉向（對應手）
  - **雙擊**：空間拖曳（對應手）
- 觸控板（右手）
  - **方向鍵下壓**：按鍵發話
- 觸覺回饋已綁定

### HP Reverb G2 控制器

- Y 按鍵（左手）與 B 按鍵（右手）
  - **單擊**：空間轉向（對應手）
  - **雙擊**：空間拖曳（對應手）
- 扳機（左手）
  - **按下**：按鍵發話
- 觸覺回饋已綁定

### Quest 控制器（Touch）

- Y 按鍵（左手）與 B 按鍵（右手）
  - **單擊**：空間轉向（對應手）
  - **雙擊**：空間拖曳（對應手）
- 扳機（左手）
  - **按下**：按鍵發話
- 觸覺回饋已綁定

### 頭戴顯示器（Headset）

- 接近感測器已綁定到「Proximity Sensor」動作，供音訊頁的接近感測靜音選項使用，所有頭戴顯示器皆適用。

### 其他控制器

其他控制器沒有預設綁定，需要自行設定。

<a id="command-line-arguments"></a>
## 命令列參數

執行 `AdvancedSettings.exe` 時可加上以下選用參數：

| 參數 | 說明 |
| --- | --- |
| `--desktop-mode` | 只在桌面建立設定視窗，不在 VR 中顯示。 |
| `--force-no-sound` | 強制關閉音效。 |
| `--force-no-manifest` | 強制不使用 `.vrmanifest`。 |
| `--force-install-manifest` | 強制安裝 `.vrmanifest` 並加入自動啟動。若自動啟動有問題，可執行一次此參數；程式執行後會提早結束。 |
| `--force-remove-manifest` | 強制移除 `.vrmanifest`。解除安裝前應執行一次；Windows 解除安裝程式會自動處理。程式執行後會提早結束。 |
| `--reset-steamvr-settings` | 將 OVRAS 調整過的 SteamVR 設定還原成 Steam 預設值。 |

<a id="ini-file-options"></a>
## INI 設定檔選項

部分功能只能直接修改 `.ini` 設定檔啟用。Windows 下的設定檔位置為：

```text
C:\Users\<使用者名稱>\AppData\Roaming\AdvancedSettings-Team\OpenVRAdvancedSettings.ini
```

（原文舊路徑寫法為 `Users\username\AppData\Roaming\AdvancedSettings-Team\OpenVRAdvancedSettings.ini`。）

加入選項時，必須放在正確的區段（section）下才會生效。目前僅限 INI 的選項如下：

- `[playspaceSettings]` 加入 `showLogMatricesButton=true`：在 Offsets 頁顯示按鈕，按下後會把目前追蹤裝置的姿態矩陣與 universe 設定寫入日誌檔。
- `[playspaceSettings]` 加入 `simpleRecenter=true`：停用一項讓非 Lighthouse 裝置也能使用坐姿重新置中的工作。該工作會在每次坐姿重新置中時立刻再執行一次。由於 `simpleRecenter=true` 會破壞非 Lighthouse 的坐姿模式，且在 Lighthouse 裝置上 true／false 的行為沒有明顯差異，不建議使用。
- `[playspaceSettings]` 的 `frameDashboardFix`：在 Frame Streaming 用戶端上，每次打開儀表板時重置位移，預設為 `true`。
- `[playspaceSettings]` 的 `frameFloorPanelForced`：在 Frame Streaming 用戶端上，強制在啟動時設定地板高度，預設為 `true`。停用或略過此步驟會讓動態功能出現問題。
- `[playspaceSettings]` 的 `invertspaceorient`：讓空間面向的方向在每個軸上反轉（為 `true` 時，通常會感覺視角朝自己的面向方向移動，而不是反方向）。
- `[utilitiesSettings]` 加入 `vrcDebug=true`：在實用功能頁顯示切換 VRChat 除錯面板的按鈕。
- `[applicationSettings]` 加入 `enableDebug=true`：在設定頁顯示「Debug State」文字框。變更除錯狀態數字可供開發分支使用；目前主要版本沒有實際作用。

<a id="un-installing"></a>
## 解除安裝

### Windows

- **自動**：執行解除安裝程式（位於你安裝 OVRAS 的位置）。
- **半手動**：
  1. 以 `--force-remove-manifest` 參數執行 `AdvancedSettings.exe`。
  2. 刪除安裝資料夾。
  3. （選用）刪除日誌與設定：`%appdata%\AdvancedSettings-Team`（`C:\Users\<使用者名稱>\AppData\Roaming\AdvancedSettings-Team`）。
- **手動**：
  1. 前往 Steam 設定目錄（預設為 `C:\Program Files (x86)\Steam\config`）。
  2. 編輯 `appconfig.json`，移除指向 Advanced Settings 的路徑（預設為 `C:\\Program Files\\OpenVR-AdvancedSettings\\manifest.vrmanifest`）。
  3. 手動刪除安裝資料夾、設定檔與日誌檔。

<a id="documentation"></a>
# 各頁面說明

> 以下截圖皆為本客製版的繁體中文介面。

<a id="top-page"></a>
## 首頁

<img src="docs/screenshots/RootPage.png" width="800" alt="首頁">

首頁已移植舊版的自訂區塊，由上到下為：

- **亮度（Brightness）**
  - **開啟／關閉**：切換亮度調暗功能。此功能與「影像設定」頁的亮度開關同步。
  - **亮度滑桿**：範圍 **1%～100%**，最低可調到 1%。
  - **數值輸入框**：可直接輸入 1～100 的百分比，換算後套用。
- **俯仰 (Pitch)**
  - **0**：把俯仰偏移直接歸零。
  - **-／+**：每次將俯仰偏移加減 5 度。
  - **數值輸入框**：直接輸入俯仰角度（度）。
  - **正前方校正**：依目前頭戴顯示器的視線方向，把俯仰調整到水平（不動偏擺與翻滾）。
  - **VRC 校正**：對齊頭戴顯示器目前朝向，同時調整俯仰、偏擺與翻滾（未鎖定時），常用於 VRChat 校正世界方向。
  - **重置**：還原最後一次校正前的狀態；若沒有校正紀錄，則把俯仰歸零。重置會立即重新套用遊玩空間變換。
  - **鎖定俯仰**：鎖定後「0／-／+／輸入框／校正／重置」都無法改變俯仰，避免誤觸。
- **高度切換／重力地面高度偏移（Height Toggle / Gravity Floor Offset）**
  - **開啟／關閉**：切換高度偏移狀態；也可透過 SteamVR Input 的 `Height Toggle` 動作控制。
  - **高度偏移量（正值表示向下）**：相對於基準高度的偏移量（公尺）。正值會往下、負值會往上。
  - **從 Y 軸偏移量帶入**：把「動態設定」頁目前的 Y 軸位移值直接帶入高度偏移。
- **重力（Gravity）**
  - **開啟／關閉**：切換重力模擬；也可透過 SteamVR Input 的 `Gravity Toggle` 控制。
  - **重力強度（正值表示向下）**：重力加速度（m/s²），可手動輸入。快速按鈕：**月球 1.62**、**火星 3.71**、**地球 9.80**、**木星 24.79**。
  - **保留動量**：關閉再開啟重力時是否保留先前的動量。
  - **摩擦力**：隨時間減慢速度（百分比）。
  - **甩動強度**：使用空間拖曳「甩出」自己時的力度倍率，並提供 **1x／2x／3x** 快速按鈕。
- **麥克風（Microphone）**
  - **麥克風圖示按鈕**：切換麥克風靜音／取消靜音。
  - **音量滑桿**：調整麥克風音量（0～100%）。
  - **按鍵通話／按件靜音**：依目前模式顯示「按鍵通話（Push-to-Talk）」或「按鍵靜音（Push-to-Mute）」，點擊可切換開關。

<a id="motion-page"></a>
## 動態設定（Motion Page）

<img src="docs/screenshots/MotionPage.png" width="800" alt="動態設定">

- **空間拖曳（Space Drag）**：按住控制器並拖曳來移動遊玩空間，需透過 SteamVR Input 設定按鍵綁定。
  - **左手／右手／自訂**：切換對應手或自訂裝置的拖曳功能（除了 SteamVR Input 綁定外，這裡也必須開啟才會生效）。
  - **覆寫**：把追蹤裝置覆寫成任意選擇的追蹤裝置。
  - **舒適模式**：限制移動更新率，讓移動感覺更像「小幅瞬移」而不是連續平滑移動；數值越高越不平滑。
  - **顯示邊界**：空間拖曳時強制顯示導護邊界。
  - **拖曳倍率**：增加拖曳移動距離的倍率（1x／2x／3x 快速按鈕）。
- **空間移動（Move Space）**：手動移動遊玩空間（功能同空間拖曳，但由介面操作）。
  - **橫軸（左／右）／垂軸（下／上）／縱軸（前／後）**：沿各軸移動，並可加減或直接輸入。
  - **0**：快速把該軸歸零。
  - **鎖定橫軸／鎖定垂軸／鎖定縱軸**：鎖定後該軸無法移動。
- **重力（Gravity）**：以重力與動量模擬動態移動遊玩空間位移。
  - **啟動／關閉**：目前開關狀態，可用按鍵綁定直接切換。
  - **重力強度**：重力模擬的向下加速度（m/s²），可用行星按鈕快速設定或直接輸入。
  - **保持動量**：關閉再開啟重力時是否保留動量。
  - **摩擦力**：隨時間減慢移動速度。
  - **投射強度**：使用空間拖曳把自己「甩出去」時的力度。
- **高度偏移（Height Toggle）**：在 0 與指定偏移量之間切換重力樓地板高度；若重力未啟用，玩家本身也會一起上下移動（例如快速切換坐姿與站姿高度）。可透過 SteamVR Input 綁定。
  - **啟動／關閉**：目前開關狀態，可由按鍵綁定直接切換。
  - **高度偏移量（向下延伸）**：偏移量（正值向下）。
  - **從縱軸偏移**：抓取 Offsets（空間移動）頁的 Y 軸位移值。
- **偏移設定檔（Profiles）**
  - **追蹤區間（Tracking Universe）**：目前追蹤區間（例如站姿 Standing）。
  - **設定檔**：位移設定檔下拉選單。
  - **套用／刪除設定檔／新增設定檔**：套用、刪除或建立新的位移設定檔。

<a id="orient-page"></a>
## 面向設定（Orient Page）

<img src="docs/screenshots/OrientPage.png" width="800" alt="面向設定">

- **空間面向（Space Orient）**：旋轉控制器來調整遊玩空間面向，需透過 SteamVR Input 設定按鍵綁定。
  - **左手／右手／自訂**：切換對應手或自訂裝置的功能（除了 SteamVR Input 綁定外，這裡也必須開啟）。
  - **覆寫**：把追蹤裝置覆寫成任意選擇的追蹤裝置。
- **調整面向（Adjust Orientation）**：手動調整遊玩空間面向（功能同空間面向，但由介面操作）。
  - **翻滾／俯仰／偏擺（Roll／Pitch／Yaw）**：沿各軸調整角度，可加減或直接輸入。
  - **0**：快速把該軸歸零。
  - **鎖定翻滾／鎖定俯仰／鎖定偏擺**：鎖定後該軸無法調整。

<a id="rotation-page"></a>
## 轉向設定（Rotation Page）

<img src="docs/screenshots/RotationPage.png" width="800" alt="轉向設定">

- **空間轉向（手動重導向行走，Space Turn）**：旋轉控制器來旋轉遊玩空間，需透過 SteamVR Input 設定按鍵綁定。
  - **左手／右手**：切換對應手的功能（除了 SteamVR Input 綁定外，這裡也必須開啟）。
  - **舒適模式**：限制旋轉更新率，讓旋轉更像小幅定格轉向；數值越高越不平滑。
  - **整體邊界**：空間轉向時強制顯示導護邊界。
- **轉向綁定（Bind Turn）**
  - **定格轉向角度（Snap Turn Angle）**：每次定格旋轉的角度，可輸入或使用 45°／90°／180° 等能整除 360° 的預設按鈕。需透過 SteamVR Input 綁定動作。
  - **平滑轉向速率（Smooth Turn Rate）**：每幀平滑旋轉的速率（以每幀角度百分比表示；例如在 90fps 下 100% 約等於每秒 90 度）。
  - **按鍵綁定**：開啟 SteamVR 的按鍵綁定介面。
- **空間轉向（Rotate Space）**：以指定角度手動旋轉遊玩空間。
- **單步重導向行走（Discrete Redirected Walking）**：靠近牆壁時自動旋轉遊玩空間，讓你注視的方向轉回遊玩空間內並與牆面平行。
  - **啟動／關閉**：目前狀態，可用按鍵綁定直接切換。
  - **HMD 圖示**：功能開關時顯示圖示。
  - **使用轉角角度**：已貼近牆面又遇到角落時，改用角落角度而不是頭戴顯示器相對牆面的角度（建議開啟）。
  - **使用平滑轉向**：在平滑轉向與定格轉向之間切換。
  - **啟動距離**：距離牆壁多近時開始自動轉向。
  - **停用距離**：必須離牆壁超過的距離（啟動距離 + 停用距離）才會再次觸發自動轉向。
  - **轉向速度（度／秒）**：每秒旋轉角度；越高越舒適，越低越接近自然移動（適合社交或體感 VR 遊戲）。
  - **最小解除纏繞角度／最大牆壁角度**：自動轉向時嘗試避免線材纏繞的設定。
    - **最小旋轉圈數（度）**：累積多少旋轉後開始嘗試解開線材纏繞。
    - **最大牆壁角度（度）**：頭戴顯示器相對牆面的角度小於此值時，會往可解開線材的方向轉；否則往最近的方向轉。無線配置可設為 0。
- **持續重導向行走（Continuous Redirected Walking）**：走路時持續加入旋轉，把你轉離正接近的牆面。設在「無感知」或「輕」時，感覺會像直線行走，讓遊玩空間在體感上變大。
  - **啟動／關閉**：切換功能。
  - **無感知／輕／強／極端**：依使用者是否容易察覺重新導向所設計的半徑預設值。
  - **半徑**：公尺為單位；半徑越大，遊戲中讓你維持直線行走的圓越大。
- **視角棘輪（View Ratchetting）**：依頭部動作把世界多轉一些，讓你遠離最近的牆面。
  - **滑桿**：放大百分比，0 表示不放大，0.10 表示 10%（可直接輸入到 1.0）。

<a id="steamvr-page"></a>
## SteamVR 設定（SteamVR Page）

<img src="docs/screenshots/SteamVRPage.png" width="800" alt="SteamVR 設定">

- **一般（Misc）**
  - **效能圖表（Timing Overlay）**：啟用簡單的效能計時覆蓋層（目前固定跟隨頭戴顯示器）。
  - **需要 HMD**：取消勾選後，SteamVR 不再要求必須連接頭戴顯示器。
  - **取消淡出（No Fade to Grid）**：應用程式無回應時，不會淡出到網格畫面。
  - **允許多個驅動程式**：允許同時載入多個驅動程式（例如 Rift 搭配 Vive 追蹤器）。
  - **系統按鍵綁定**：允許系統按鍵在任何應用程式中綁定與使用（建議到「VR Compositor」變更綁定）。
  - **關閉通知**：在 VR 中關閉通知彈出視窗。
  - **控制器開啟 SteamVR**：Lighthouse 裝置開啟電源時自動啟動 SteamVR。
- **相機（需要重啟 SteamVR）**
  - **相機**：啟用相機功能。
  - **碰撞邊界時顯示相機**：接近或離開導護邊界時，以相機畫面取代 VR 畫面。
  - **在控制器上顯示相機**：把相機畫面以覆蓋層顯示在控制器上。
- **各遊戲綁定（Per-Game Bindings）**
  - **啟動／關閉**：啟用各應用程式專屬綁定。
  - **應用程式**：要設定專屬綁定的應用程式（預設為 `steam.overlay.1009850`，即 OVR Advanced Settings）。
  - **按鍵綁定**：開啟 SteamVR 按鍵綁定選單。
  - **儲存當前配置**：可存成「遊戲」（僅目前遊戲）或「預設」（找不到遊戲專屬綁定時使用）。
  - 常見覆蓋應用程式鍵值：
    - OVR Advanced Settings = `steam.overlay.1009850`
    - [OVR Toolkit](https://store.steampowered.com/app/1068820/OVR_Toolkit/) = `steam.overlay.1068820`
    - [XSOverlay](https://store.steampowered.com/app/1173510/XSOverlay/) = `steam.overlay.1173510`
    - [Desktop+](https://store.steampowered.com/app/1494460/Desktop/) = `steam.overlay.1494460`
    - [fpsVR](https://store.steampowered.com/app/908520/fpsVR/) = `steam.overlay.908520`
- **遊戲配置（Game Bindings）**：匯出／匯入目前遊戲綁定以方便分享（檔案會放在日誌資料夾）。
  - **匯入**：從日誌資料夾匯入所有控制器的遊戲綁定。
  - **匯出**：匯出目前使用中的綁定（單一控制器類型）。
  - **開啟配置**：開啟綁定介面的快捷鍵。
- **定位器配對中（Lighthouse Device Pairing）**：開啟 Lighthouse 裝置配對頁，可把 Knuckles、Tundra、Vive 追蹤器等指定裝置配對到指定的接收器（Dongle）。
- **重啟 SteamVR**：重新啟動 SteamVR。

<a id="steamvr-pair-page"></a>
## 裝置配對資訊（Lighthouse Device Pairing Page）

<img src="docs/screenshots/SteamVRPairPage.png" width="800" alt="裝置配對資訊">

- **配對中（Pairing）**
  - **狀態**：依配對狀況顯示「可配對」、「配對中…」、「成功」或「逾時」。
  - **已使用接收器**：顯示系統連接的 Lighthouse／Watchman／SteamVR 接收器數量，以及目前使用中的數量（例如 4/10）。
  - **重整裝置列表**：重新整理已連接的裝置清單。
- **裝置資訊**
  - **裝置 ID**：裝置的唯一識別碼。**這不是序號**，而是裝置內發射器的識別碼。
  - **接收器 ID**：接收器無線模組的唯一識別碼。
  - **接收器類型**：顯示該接收器是頭戴顯示器接收器、Tundra 接收器，或標準接收器（HTC／已刷成接收器的 Steam Controller／未知）。
  - **配對**：嘗試把裝置配對到選取的接收器。

> **注意：** 不同控制器的配對模式不同，請參考 [Lighthouse 裝置配對速查表](docs/pairing_guide.md)。

<a id="audio-page"></a>
## 音訊設定（Audio Page）

<img src="docs/screenshots/AudioPage.png" width="800" alt="音訊設定">

- **輸出（Output）**：控制音訊輸出。
  - **音訊設備（Playback Device）**：選擇預設播放裝置。
  - **鏡像裝置（Mirror Device）**：選擇鏡像裝置、設定鏡像音量，以及靜音／取消靜音。
- **語音（Voice）**：控制音訊輸入。
  - **麥克風（Microphone）**：選擇麥克風裝置、設定音量，以及靜音／取消靜音。
  - **接近感測開關麥克風（Proximity Sensor Mutes/Unmutes Microphone）**：使用頭戴顯示器的接近感測器，在摘下頭戴顯示器時自動靜音麥克風。按鍵發話（PTT）可與此功能並用，但此時無法再用圖示手動靜音／取消靜音麥克風。
- **按鍵發話（Push-to-Talk）**：啟用後，除非觸發 Push To Talk 動作，否則麥克風會保持靜音。
  - **啟動／關閉**：啟用或停用按鍵發話。
  - **按件靜音（Push-to-Mute）**：反向的按鍵發話。麥克風預設為取消靜音，按下綁定鍵時才靜音。
    - **注意：** 必須先開啟「按鍵發話」，此選項才會生效。
  - **在 HMD 顯示通知**：觸發 Push To Talk 時，在頭戴顯示器內顯示通知圖示。

<a id="video-page"></a>
## 影像設定（Video Page）

<img src="docs/screenshots/VideoPage.png" width="800" alt="影像設定">

- **亮度（Brightness）**：調暗畫面。
  - **開啟／關閉**：切換調暗功能。
  - **亮度**：調暗程度，滑桿範圍 **1%～100%**（本版最低支援 1%），也可直接輸入 1～100%。
  - **注意：** 不一定會真正降低頭戴顯示器的發光量，實際效果依面板類型而異。
- **調整顏色（Color Adjustment）**：調整顯示器色彩。
  - **紅／綠／藍**：調整各色彩增益（Gain）。適用於 Valve Index、Vive 與 Vive Pro；若頭戴顯示器不支援增益調整，請改用 **使用內嵌介面彩現（Use Overlay for Color）**。
- **超取樣（SuperSampling）**：調整應用程式超取樣數值（需要重新整理儀表板，及／或重啟 SteamVR／OpenVR）。
  - **覆寫（Override）**：允許設定與建議值不同的自訂數值。
- **影像設定檔（Video Profiles）**：儲存目前設定，之後可從下拉選單快速套用。
- **其他（Misc）**
  - **動態平滑（Motion Smoothing）**：啟用／停用動態平滑。
  - **進階超取樣過濾（Advanced SS Filtering）**：啟用／停用紋理過濾，讓遠距離紋理更清晰（預設開啟）。
  - **使用內嵌介面彩現（Use Overlay for Color）**：改用覆蓋介面做色彩調整，而不是調整增益（適用所有頭戴顯示器，會取代亮度與色彩調整區塊）。

### 透過覆蓋介面調整亮度與色彩

<img src="docs/screenshots/VideoOverlay.png" width="600" alt="透過覆蓋介面調整亮度與色彩">

- **亮度**：功能同一般亮度，滑桿範圍 1%～100%。
- **不透明度（Opacity）**：調整色彩覆蓋層的不透明度。
  - **開啟／關閉**：開啟或關閉色彩調整覆蓋層。
- **紅色／綠色／藍色**：調整覆蓋層的顏色比例。

<a id="chaperone-page"></a>
## 導護系統設定（Chaperone Page）

<img src="docs/screenshots/ChaperonePage.png" width="800" alt="導護系統設定">

- **設定檔（Profiles）**：套用、刪除或新增導護系統設定檔，可儲存邊界幾何、樣式與其他導護設定。
- **邊界（Boundaries）**
  - **高度**：設定導護邊界高度。
  - **可視度（Visibility）**：設定導護邊界可見度（30%～100% 不透明度）。
  - **淡出距離（Fade Distance）**：設定距離多遠時顯示導護邊界（設為 0 時邊界完全隱形）。
  - **關閉導護系統（Disable Chaperone）**：把淡出距離設為 0.0 以停用導護系統。
  - **整體邊界（Force Bounds）**：強制導護邊界永遠顯示。
  - **遊玩範圍（Play Space Marker）**：顯示代表遊玩空間的矩形輪廓。
  - **中央標示（Center Marker）**：顯示代表遊玩空間中心的標記。
- **旋轉面向（Rotate Orientation）**：以指定角度旋轉面向。
- **導護系統顏色（Chaperone Color）**
  - **紅／綠／藍**：調整導護系統的 RGB 色彩通道。
  - **顏色代碼（Hex）**：以十六進位色碼輸入顏色。
- **其他（Misc）**
  - **永遠顯示地面邊界（Floor Bounds Always On）**：強制地面邊界永遠顯示。
  - **經典中央標示（Legacy Center Marker）**：舊版中央標示，不會跟著移動或顯示旋轉。
  - **轉向計數器（Turn Counter）的「重設」**：依目前頭戴顯示器方向把中央標示的旋轉計數歸零。
  - **低於時關閉（Disable chaperone below height）**：低於指定高度時停用導護系統。
  - **導護系統樣式（Chaperone Style）**：調整導護外觀（密集／中等／正方形／疏散／僅有地板）。
- **邊界警示（Boundary Warnings）**
  - **切換至新手模式（Switch to Beginner Mode）**：距離小於啟動距離時，把邊界樣式切換成新手模式。
  - **觸發觸覺回饋（Trigger Haptic Feedback）**：距離小於啟動距離時，左右控制器開始震動（頭戴顯示器或控制器皆可觸發）。
  - **警示音效（Audio Warning）**：距離小於啟動距離時播放警報音。
    - **音效循環（Loop Audio）**：警報音只播放一次或循環播放。
    - **音量基於距離（Volume by Proximity）**：依與導護邊界的距離調整音量。
  - **開啟儀表板（Open Dashboard）**：距離小於啟動距離時自動打開儀表板，通常可讓單人遊戲暫停，爭取重新定位的時間。
  - **啟動距離（Activation Distance）**：距離牆壁多近時觸發邊界警告。
- **重置（Reset）**：重設導護系統設定。
- **從硬碟載入（Reload from Disk）**：從硬碟重新載入導護邊界幾何。

### 導護系統顏色與其他選項（放大圖）

<img src="docs/screenshots/ChaperoneAdditionalPage.png" width="800" alt="導護系統顏色與其他選項">

### 邊界警示（放大圖）

<img src="docs/screenshots/ChaperoneWarningPage.png" width="800" alt="邊界警示">

<a id="utilities-page"></a>
## 實用功能（Utilities Page）

<img src="docs/screenshots/UtilitiesPage.png" width="800" alt="實用功能">

- **空間校正（Space Fix）**
  - **地面校正（Fix Floor）**：把一隻控制器放在地上並按下按鈕，即可修正地板高度。
  - **空間至中（Recenter Playspace）**：除了修正地板高度，也會以放在地上的控制器為中心重新置中遊玩空間。
  - **將空間偏移設定設為中央（Apply Space Settings Offsets as Center）**：把 Offsets 頁目前的數值重新校正成中心與旋轉。**注意：** 之後的「重置」會以這個位置作為新的零點，覆蓋舊的零點。
  - **取消這次遊玩時的所有變更（Revert All Changes from This Session）**：把導護設定還原成啟動 VR 時的狀態（會套用導護系統頁自動儲存的設定檔）。

<img src="docs/screenshots/FloorFixPage.png" width="600" alt="空間校正">

- **鍵盤功能（Keyboard Utilities）**：部分應用程式（多為 2D 桌面程式加上外掛式 VR 支援）不支援 VR 鍵盤，卻需要實體鍵盤輸入。這些按鈕可把 VR 鍵盤輸入模擬成按鍵事件送給該應用程式。桌上模式無法使用。在 `OpenVRAdvancedSettings.ini` 的 `[utilitiesSettings]` 加入 `vrcDebug=true` 會顯示 VRChat 除錯覆蓋層的按鍵按鈕。「鍵盤輸入」按鈕的運作方式請見[鍵盤輸入指南](docs/keyboard_input_guide.md)。
  - **鍵盤輸入**
  - **Enter／Alt-Tab／Backspace／10x Backspace／Alt-Enter**
  - **複製／貼上／剪下**
  - **自訂按鍵 1／2／3**：可透過 INI 設定檔自訂。
  - **快速鍵（Bindings）**：開啟按鍵綁定介面的快捷鍵。
- **鬧鐘（Alarm Clock）**：簡單的鬧鐘，避免錯過重要約會。桌上模式無法使用。
  - **啟動／關閉**：開啟或關閉鬧鐘。
  - **時／分／秒**：設定鬧鐘時間。
  - **當前時間／+1 小時／-1 小時／+5 分鐘／-5 分鐘**：快速調整鬧鐘時間。
- **媒體控制按鍵（Media Control Keys）**：透過媒體鍵控制媒體播放器，效果等同於鍵盤上的媒體鍵，支援多數常見播放器。
- **其他（Misc）**
  - **顯示追蹤器電量（Show Tracker Batteries）**：在追蹤器上顯示電量百分比的覆蓋層。

<a id="statistics-page"></a>
## 統計數據（Statistics Page）

<img src="docs/screenshots/StatisticsPage.png" width="800" alt="統計數據">

- **移動**
  - **HMD 移動距離**：頭戴顯示器在 XZ 平面上移動的距離。
  - **HMD 轉向**：繞 Y 軸旋轉的次數（可用來判斷線材是否纏繞）。
  - **左手控制器最高速度**：左手控制器曾達到的最高速度。
  - **右手控制器最高速度**：右手控制器曾達到的最高速度。
- **影格數**
  - **可視影格（Presented Frames）**：目前執行中的應用程式呈現給頭戴顯示器的影格數。
  - **丟失影格（Dropped Frames）**：目前應用程式掉落的影格數。
  - **再投影影格（Reprojected Frames）**：目前應用程式重新投影的影格數。
  - **超時（Timed Out）**：目前應用程式發生逾時的次數。
  - **再投影比例（Reprojection Ratio）**：可視影格與再投影影格的比例。
- **重設**：重設對應列的統計數值。

<a id="settings-page"></a>
## OVRAS 設定（Settings Page）

<img src="docs/screenshots/SettingsPage.png" width="800" alt="OVRAS 設定">

- **音訊**
  - **應用程式音量**：調整 OVRAS 本身的音效音量。
- **一般**
  - **自動啟動（Autostart）**：啟用或停用隨 SteamVR 自動啟動。
  - **桌上模式（需要重啟）**：強制 OVRAS 以桌上模式啟動，會覆蓋命令列啟動選項。
  - **以區間至中轉向（Universe-Centered Rotation）**：把旋轉套用到 Universe Center，而不是以頭戴顯示器為中心（停用會自動補償位移，改以頭戴顯示器為樞紐）。
  - **啟動自動恢復導護系統設定（Enable Automatic Crash Recovery of Chaperone Config）**：未正常關閉後重新啟動時，自動套用最後一次儲存的良好導護設定檔。
  - **關閉版本更新通知（Disable Notification of Newer Version Availability）**：關閉啟動時的新版本檢查（仍可手動重新整理檢查）。
  - **單獨輸入（Exclusive Input Toggle）**：啟用單獨輸入模式，只送出 OVRAS 按鍵綁定或應用程式按鍵綁定（OVRAS 系統按鍵綁定永遠有效）。
  - **隱藏社交（Hide Socials）**：隱藏 YouTube 與 Discord 按鈕。
- **導護系統**
  - **強制使用 SteamVR 導護系統（需要重啟 SteamVR）**：強制使用 SteamVR 導護系統而不是原生系統（也會強制 Frame 使用導護系統而不是頭戴顯示器內建功能）。
  - **自動套用導護系統設定檔（Auto Apply Chaperone Profile）**：啟動時自動套用指定的導護設定檔，建議搭配「強制使用 SteamVR 導護系統」使用。
- **進階**
  - **強制使用 SteamVR（停用 Oculus API）**：實驗性功能，停用 Oculus API，讓同時支援 SteamVR 與 Oculus API 的遊戲只以 SteamVR 執行。
  - **自訂更新頻率（Disable App Vsync）**：自訂 OVRAS 的基本更新間隔（毫秒）；對更新率非常高或非常低的頭戴顯示器可能有用。
- **Open Log Folder**：開啟日誌資料夾。
- **關閉 OVRAS（Shutdown OVRAS）**：關閉 Advanced Settings，但不關閉 VR。

<a id="how-to-compile"></a>
# 如何編譯

## Windows 一鍵編譯（本機）

本機已提供不需自行設定環境變數的編譯腳本：

```bat
Z:\A\build.bat
```

腳本會依 `docs/building.md` 的 Windows 編譯流程執行以下 5 個步驟：

1. 檢查工具路徑（專案、MSVC `vcvars64.bat`、Qt 6、CMake 4.1+、Ninja、Vulkan SDK）。
2. 載入 MSVC x64 環境，設定 `Qt6_DIR`、`CMAKE_PREFIX_PATH` 與 `VULKAN_SDK`。
3. 執行 `cmake --preset x64-Release` 設定。
4. 執行 `cmake --build --preset x64-Release` 編譯。
5. 執行 `cmake --install` 安裝，並把 `bin`、`plugins`、`qml` 攤平整理成可攜資料夾 `out\portable\x64-Release`，寫入相對路徑的 `qt.conf`。

腳本中的路徑目前已依本機環境設定好；若工具安裝在其他位置，再修改腳本開頭的變數即可。

編譯完成後：

- 開發執行檔：`out\build\x64-Release\Release\AdvancedSettings.exe`
- 可攜版資料夾：`out\portable\x64-Release\`（整個資料夾可複製到其他電腦使用）

## 從原始碼手動編譯

完整編譯說明（需求、工具鏈、Linux 交叉編譯、建置選項與疑難排解）請見 [docs/building.md](docs/building.md)。

Windows 需求摘要：

- Visual Studio（含「使用 C++ 的桌面開發」工作負載，C++20）
- Qt 6.8 以上（MSVC 64-bit 套件）
- CMake 4.1 以上
- Ninja
- Vulkan SDK（LunarG）

<a id="translations"></a>
# 翻譯與語系

OVRAS 目前支援以下語言，會依系統語言自動選擇，也可以在左下角手動切換：

- English（英文）
- Japanese（日本語）
- French（Français）
- Spanish（Español）
- Russian（русский）
- Chinese Simplified（简体中文）
- Chinese Traditional（繁體中文）

本客製版已補齊首頁新功能（亮度、俯仰校正與重置、高度切換、重力設定等）的繁體中文翻譯，並在介面中使用 Noto Sans TC／Noto Sans CJK 字型顯示中文。

## 翻譯貢獻

OVRAS 使用 Qt 翻譯系統（`.ts` 檔）。翻譯需要同時補上 `translations` 資料夾中的 `.ts` 檔，以及動作清單（action manifest）中的動作名稱翻譯。

### 修改既有翻譯

1. 使用 **Qt Linguist**（隨 Qt 安裝，或使用[獨立版](https://github.com/lelegard/qtlinguist-installers/releases/tag/v6.10.2)）開啟 `.ts` 檔。
2. 在 `.ts` 檔中翻譯或修改項目。
3. 修改 action manifest 中的動作翻譯。
4. 送出只包含 `.ts` 與 action manifest 變更的 PR。

### 新增語言

1. 在 `CMakeLists.txt` 的 `I18N_TRANSLATED_LANGUAGES` 加入語言代碼。
2. 在 `src/res/qml/common/mainwidget.qml` 的 `languageModel` 加入語言。
3. 編譯 `update_translations` 目標以產生新的 `.ts` 檔：

   ```text
   cmake --build <build-dir> --target update_translations
   ```

4. 完成翻譯後送出 PR。

> 本客製版修改翻譯時是直接手動編輯 `.ts` 檔，沒有執行 `update_translations`，以免覆寫既有翻譯。

### 翻譯指引

- **保留字串佔位符**：`%1`、`%2`、`%n` 必須出現在翻譯中，可依語序調整位置。
- **不要翻譯**產品名稱（OVR Advanced Settings、SteamVR、OpenVR、Vive、Index）或檔案路徑。
- **注意長度**：介面部分元件有固定尺寸，盡量使用較精簡的翻譯。
- **術語一致**：盡量與 SteamVR 本身的用語一致。
- **不確定時保留原文**，或詢問釐清。
- **翻譯是藝術而非科學**：優先採用社群已習慣的術語，並依情境做最佳判斷。
- **AI 翻譯政策**：上游目前不接受任何形式的機器翻譯。
- **並非所有語言都會被納入**：較小的語言可能因維護與整潔考量而不會進入主要版本。

<a id="notes"></a>
# 注意事項

- 中央標示與遊玩空間標示由導護系統子系統提供，因此顏色與可見度會跟導護邊界相同。
- 自動啟動也可以在 SteamVR 選單中設定（SteamVR → 設定 → 應用程式 →「Advanced Settings」）。
- 重新啟動 SteamVR 的等待時間可透過修改 `restartvrserver.bat` 中 `timeout /t` 後面的數字調整（單位為秒）。
- 儀表板打開時，接近感測器相關動作不會被評估，因此麥克風會保持靜音，部分導護警告也不會在儀表板打開時運作。

<a id="common-issues"></a>
# 常見問題

- **問題：** 使用追蹤器（控制器以外的額外裝置）時，按鍵綁定沒有作用。
  - **原因：** 追蹤器可能被指派成控制器角色，導致控制器無法正常運作。
  - **解法：** 透過 SteamVR 小工具把追蹤器角色指派成 `held-in-hand` 以外的角色。
- **問題：** 自訂按鍵沒有存進設定檔。
  - **原因：** 在 Advanced Settings 執行期間修改了設定檔。
  - **解法：** 只在 VR／Advanced Settings **未執行**時修改設定檔。
- **問題：** 按下首頁的「重置」後，畫面沒有恢復到校正前狀態。
  - **解法：** 請確認使用的是最新編譯版本（含強化後的重置邏輯）。若仍有問題，請回報操作順序（先按哪個校正、當時是否鎖定俯仰、是否曾在其他頁面歸零或重置位移），以及 SteamVR 版本與頭戴顯示器型號。

<a id="license"></a>
# 授權

本軟體以 GPL 3.0 與其他第三方授權條款釋出。

圖示使用 Google 的 [Material Symbols](https://fonts.google.com/icons)，依 [Apache License 2.0](third-party/material-symbols/LICENSE-MATERIAL-SYMBOLS) 授權。

日文與中文文字使用 Google 與 Adobe 的 [Noto Sans CJK](https://github.com/notofonts/noto-cjk)，依 [SIL Open Font License 1.1](third-party/noto-sans-cjk/LICENSE-NOTO-SANS-CJK) 授權。

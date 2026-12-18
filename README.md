<h1 align="center">AudioGain 音頻音量增益工具</h1>

<p align="center">
  <strong>中文</strong> | <a href="README_EN.md">英文</a>
</p>

Windows 批次 + PowerShell 小工具：對 `Target` 資料夾內的所有音頻檔案套用指定 dB 的音量增益，轉換後輸出到 `Output` 資料夾，並在套用後檢查峰值是否超過 0 dBFS（削波）。

## 功能

- 套用指定 dB 音量增益到 `Target` 內所有支援的音頻檔案（包含子資料夾，輸出時保留相對路徑）
- 使用 FFmpeg `volume` 濾鏡 + `astats` 量測增益後的峰值 dBFS，超過 0 dBFS 會標記為削波並在結果摘要中列出
- 互動模式套用正增益前會先掃描 `Target` 峰值；若預估會超過 0 dBFS，會列出受影響檔案與預估峰值並詢問是否繼續（預設不繼續，不會更動任何檔案）
- 盡量保持原格式與品質：無損格式保持無損，有損格式使用高品質設定重新編碼
- 先寫入暫存檔再搬到最終路徑；轉換失敗不會留下半成品，也不會覆寫 `Target` 原檔
- 互動式面板：**單鍵選擇 1 / 2 / 3 / 4 / 0，不需按 Enter**
- 選項 4 可即時切換介面語言（中文 ↔ English），面板、提示、結果摘要與錯誤訊息都會切換
- 啟動時自動建立 `Target` 與 `Output` 資料夾
- 支援命令列模式：`AudioGain.cmd -Db 6`

## 資料夾與路徑

`Target` 與 `Output` 預設**固定在 `AudioGain.cmd`（與 `AudioGain.ps1`）所在資料夾**，與從哪個工作目錄啟動無關：

```
AudioGain/
├─ AudioGain.cmd
├─ AudioGain.ps1
├─ Target/   ← 把要處理的音檔放這裡（可含子資料夾）
└─ Output/   ← 轉換結果輸出到這裡
```

- 開啟程式時，如果 `Target` 或 `Output` 不存在會自動建立
- `Target` 內的子資料夾結構會原樣複製到 `Output`
- 進階命令列用法可用 `-TargetDir`、`-OutputDir` 覆寫預設路徑

## 互動式選單

| 按鍵 | 功能 |
|---|---|
| `1` | 執行音量增益（輸入 dB 後輸出到 `Output`） |
| `2` | 檢視 `Target` 音頻清單 |
| `3` | 開啟 `Output` 資料夾 |
| `4` | 切換語言（中文 ↔ English） |
| `0` / `Q` | 離開 |

- **選單選項直接按鍵即可，不需按 Enter**
- 只有輸入 dB 數值與覆寫確認（`y/N`）這類文字輸入才需要 Enter
- 操作結束後的「按任意鍵返回面板」也是任意鍵即可
- `Output` 內已有檔案時，互動模式會在覆寫前詢問；選 `n` 不會更動任何檔案
- 語言切換僅在本次執行期間有效，下次開啟預設回到中文

## 命令列模式

```bat
AudioGain.cmd -Db 6
```

- 直接套用 +6 dB 到 `Target`，輸出到 `Output`，結束碼 0 表示全部成功、1 表示有失敗
- 負數可降低音量：`AudioGain.cmd -Db -3.5`
- 可選參數：`-TargetDir "路徑"`、`-OutputDir "路徑"`
- 命令列模式不會詢問覆寫確認，同名輸出檔會直接覆寫

## 使用方式

1. 準備 FFmpeg（二選一）：把 `ffmpeg.exe` 與 `ffprobe.exe` 放到 `AudioGain.cmd` 旁邊，或安裝 FFmpeg 並將 `bin` 資料夾加入系統 PATH
2. 把要處理的音頻檔案放進 `Target`（可含子資料夾）
3. 雙擊 `AudioGain.cmd`
4. 直接按 `1`，輸入要套用的 dB 數值後按 Enter
5. 到 `Output` 查看結果

## 環境需求

- Windows（已使用 Windows PowerShell 5.1 測試）
- FFmpeg（含 `ffmpeg.exe` 與 `ffprobe.exe`），二選一：
  1. **免設定（推薦）**：把 `ffmpeg.exe` 與 `ffprobe.exe` 直接放在 `AudioGain.cmd` 旁邊，程式會優先使用本資料夾的版本
  2. 安裝 FFmpeg 並將 `bin` 資料夾加入系統 PATH
  - 官方下載頁：<https://ffmpeg.org/download.html>
  - Windows 建置版（gyan.dev）：<https://www.gyan.dev/ffmpeg/builds/>
    - `essentials` 已包含本工具需要的編碼器（`libmp3lame`、`libvorbis`、`libopus` 等）
    - 下載解壓後，將 `ffmpeg.exe` 與 `ffprobe.exe` 複製到 `AudioGain.cmd` 旁邊，或將 `bin` 資料夾加入系統 PATH

## 支援格式與轉換設定

| 副檔名 | 輸出設定 |
|---|---|
| `.wav` | 保留原 PCM 編碼（s16/s24/s32/f32/f64/u8/mulaw/alaw）；否則依位元深度轉為 `pcm_s16le` / `pcm_s24le` |
| `.aif` / `.aiff` | 依位元深度轉為 `pcm_s16be` / `pcm_s24be` / `pcm_s32be` |
| `.flac` | FLAC 無損（16-bit 以下使用 `s16`） |
| `.mp3` | `libmp3lame -q:a 0`（最高品質 VBR） |
| `.m4a` | 來源為 ALAC 時保留 ALAC；否則轉為 AAC 256k |
| `.aac` | AAC 256k |
| `.ogg` / `.oga` | 來源為 Opus 時用 `libopus 192k`；否則 `libvorbis -q:a 6` |
| `.opus` | `libopus 192k` |
| `.wma` | `wmav2 192k` |

- 只取第一條音頻串流，輸出只有音訊（不保留封面圖、字幕、資料串流與 metadata）

## 找不到 FFmpeg 時

- 面板的 FFmpeg 欄位會顯示紅字「找不到 ffmpeg / ffprobe（請放到本資料夾或加入 PATH）」，下方顯示下載網址
- 按 `1` 會顯示錯誤訊息與下載網址，回到面板，不會處理任何檔案
- 命令列模式 `-Db` 會顯示錯誤訊息並以結束碼 `2` 結束
- 解法：把 `ffmpeg.exe`、`ffprobe.exe` 放到 `AudioGain.cmd` 旁邊，或安裝後將 `bin` 加入 PATH

## 注意事項

- 互動模式在執行前會先預檢削波風險；同意繼續後仍會套用完整增益，可能造成削波失真，摘要會以黃色列出超標檔案與峰值，可降低 dB 值後重新執行
- 命令列模式不詢問削波確認，只在結果摘要中列出削波檔案
- 只有正增益（> 0 dB）才需要預檢；`0` 或負增益不會觸發預檢
- 有損格式重新編碼會再次失真；若要求最佳品質，請以無損格式作為來源
- 檔案清單與進度會依檔名排序處理
- 主控台使用 UTF-8（`chcp 65001`）以正確顯示中文與英文介面

## 授權

本專案採用 [MIT License](LICENSE)。

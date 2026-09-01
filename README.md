# 照片轉 PDF／JPEG

JPG／HEIC 批次轉 PDF 或 JPEG 的線上工具。可指定檔案大小上限、批次自動改名，
手機可直接存進相簿。全部在瀏覽器本機運算，照片不會上傳到任何伺服器。

線上使用：https://matsuyuansong-arch.github.io/photo2pdf/

## 功能

- **輸入格式**：JPG / JPEG / PNG / HEIC / HEIF
- **輸出格式**：PDF 或 JPEG
- **輸出方式**：每張照片一個檔案（批次），或全部合併成一份 PDF（僅 PDF）
- **儲存方式**：自動 / 儲存到相簿 / 指定資料夾 / 直接下載
- **檔案大小控制**：指定上限（例如 1 MB），自動搜尋能塞進去的最佳品質；也可改用固定品質
- **批次改名**：`{n}` 序號、`{name}` 原檔名、`{roc}` 民國日期、`{date}`、`{time}`、`{total}`，可設起始序號與補零位數
- **輸出**：單檔直接下載，多檔打包成 ZIP（檔名支援中文）

## 儲存到哪裡：能做到什麼、不能做到什麼

**網頁沒有辦法直接寫進手機相簿，也沒有辦法指定手機上的儲存路徑。**
這是瀏覽器沙箱的限制，不是實作問題。實際能做到的是：

| 方式 | 實際行為 | 支援範圍 |
|---|---|---|
| 儲存到相簿 | `navigator.share({files})` 叫出系統分享面板，使用者按「儲存影像」才進相簿 | iOS Safari、Android Chrome。**只對 JPEG 有效**，PDF 只能存到「檔案」 |
| 指定資料夾 | `showDirectoryPicker()` 讓使用者挑資料夾後直接寫入 | **只有電腦版 Chrome／Edge**。手機瀏覽器與 Safari 都沒有 |
| 直接下載 | 單檔直接下載，多檔打包 ZIP | 全部 |

「自動」的判斷：手機且瀏覽器支援分享檔案 → 相簿；其他 → 下載。
判斷依據是實際能力（`navigator.canShare({files})`）而不是只看 User-Agent，
所以在不支援的環境不會選到走不通的路徑。

每一列右邊也有單張的「存」／「↓」按鈕，iOS 一次分享太多張會失敗時可以逐張處理。

## 檔案大小是怎麼壓到指定值的

1. 先依「最長邊上限」縮圖
2. 在品質 0.30–0.95 之間二分搜尋，找出剛好塞得進目標大小的 JPEG 品質
3. 若最低品質仍超標，依「JPEG 大小約與像素數成正比」推估該縮到多少，重新來過，最多八輪
4. 縮到最長邊 320px 仍壓不下去，會標成「超出上限」並顯示實際大小，不會謊報成功

PDF 本體的額外開銷實測約 730 bytes／單頁、每多一頁約 580 bytes，已計入預算。
輸出 JPEG 時沒有這層外殼，預算不扣。

## 版本號

`v年.月.日.當日第幾次發布`，例如 `v2026.09.01.2`。顯示在頁面最下方的「關於這個工具」。

**不要手動改 `index.html` 裡的版本號。** 用發布腳本，它會自動產生並寫入：

```bash
./release.sh "這次改了什麼"
```

腳本會算出版本號 → 改寫 `index.html` 的 `@VERSION@` 標記行 → 讀回確認 → commit → push。
寫入失敗會中止，不會推出版本號沒更新的版本。

## 技術

單頁 HTML，沒有建置工具、沒有框架。

- **PDF 產生**：自寫的最小 PDF 1.4 寫入器，JPEG 以 `DCTDecode` 直接嵌入，不重新編碼
- **ZIP 打包**：自寫的 store 模式 ZIP 寫入器（PDF 已壓縮過，不再二次壓縮），檔名走 UTF-8 flag
- **HEIC 解碼**：[libheif-js](https://github.com/catdad-experiments/libheif-js)（LGPL-3.0）的 WASM 打包版，放在 `vendor/`，不掛 CDN。Safari 會先試原生解碼
- **執行緒**：解碼與壓縮跑在 Web Worker pool（最多 4 條），介面不會卡住

## 瀏覽器需求

需要 `OffscreenCanvas.convertToBlob`：Chrome / Edge 建議最新版，Safari 需 16.4 以上。
不支援時頁面上方會直接顯示警告。

## 已驗證項目（2026-08-24 / 2026-09-01，MACBOOK / Chrome）

- 目標 20KB / 50KB / 200KB / 1MB 皆精準命中且不超標
- JPEG 輸出：SOI/EOI 標記完整、1MB 上限不超標；同一張圖 JPEG 比 PDF 少 731 bytes，正好等於實測的 PDF 外殼開銷
- 指定資料夾的寫入邏輯：以 OPFS 取得同型別的 `FileSystemDirectoryHandle` 實測，中文檔名寫入後讀回位元組完全一致
- 不支援分享檔案時會退回下載（實測會走到 fallback）
- 手機版版面：375px 寬無水平溢出、表格轉卡片、動作列固定在底部、輸入框 16px（避免 iOS 聚焦時自動放大）
- **手機實機「儲存到相簿」：2026-09-01 由使用者實測成功**（分享面板正常跳出，選「儲存影像」後照片進相簿）
- 產出的 PDF 可被 macOS Quartz（`qlmanage`）算繪；xref 表每個 offset 逐一比對正確
- 影像方向以三色測試圖驗證，未上下顛倒或左右鏡射
- ZIP 通過 `unzip -t`
- HEIC 解碼正常（含 macOS 系統桌布 HEIC 與 sips 轉出的 HEIC）

## 未驗證

- `showDirectoryPicker()` 的實際挑選對話框未跑過（需要使用者手勢），只驗證了選定後的寫入邏輯
- iPhone 實機拍攝的直式 HEIC 旋轉標記（EXIF/irot）尚未測過
- Firefox 尚未測試

## 授權

本專案程式碼：MIT。
`vendor/libheif-bundle.js` 為 libheif-js，LGPL-3.0，授權條款見 `vendor/LICENSE-libheif.txt`。

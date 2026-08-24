# 照片轉 PDF

JPG／HEIC 批次轉 PDF 的線上工具。可指定 PDF 檔案大小上限、批次自動改名。
全部在瀏覽器本機運算，照片不會上傳到任何伺服器。

線上使用：https://matsuyuansong-arch.github.io/photo2pdf/

## 功能

- **輸入格式**：JPG / JPEG / PNG / HEIC / HEIF
- **輸出方式**：每張照片一個 PDF（批次），或全部合併成一份 PDF
- **檔案大小控制**：指定上限（例如 1 MB），自動搜尋能塞進去的最佳品質；也可改用固定品質
- **批次改名**：`{n}` 序號、`{name}` 原檔名、`{roc}` 民國日期、`{date}`、`{time}`、`{total}`，可設起始序號與補零位數
- **輸出**：單檔直接下載，多檔打包成 ZIP（檔名支援中文）

## 檔案大小是怎麼壓到指定值的

1. 先依「最長邊上限」縮圖
2. 在品質 0.30–0.95 之間二分搜尋，找出剛好塞得進目標大小的 JPEG 品質
3. 若最低品質仍超標，依「JPEG 大小約與像素數成正比」推估該縮到多少，重新來過，最多八輪
4. 縮到最長邊 320px 仍壓不下去，會標成「超出上限」並顯示實際大小，不會謊報成功

PDF 本體的額外開銷實測約 730 bytes／單頁、每多一頁約 580 bytes，已計入預算。

## 技術

單頁 HTML，沒有建置工具、沒有框架。

- **PDF 產生**：自寫的最小 PDF 1.4 寫入器，JPEG 以 `DCTDecode` 直接嵌入，不重新編碼
- **ZIP 打包**：自寫的 store 模式 ZIP 寫入器（PDF 已壓縮過，不再二次壓縮），檔名走 UTF-8 flag
- **HEIC 解碼**：[libheif-js](https://github.com/catdad-experiments/libheif-js)（LGPL-3.0）的 WASM 打包版，放在 `vendor/`，不掛 CDN。Safari 會先試原生解碼
- **執行緒**：解碼與壓縮跑在 Web Worker pool（最多 4 條），介面不會卡住

## 瀏覽器需求

需要 `OffscreenCanvas.convertToBlob`：Chrome / Edge 建議最新版，Safari 需 16.4 以上。
不支援時頁面上方會直接顯示警告。

## 已驗證項目（2026-08-24，MACBOOK / Chrome）

- 目標 20KB / 50KB / 200KB / 1MB 皆精準命中且不超標
- 產出的 PDF 可被 macOS Quartz（`qlmanage`）算繪；xref 表每個 offset 逐一比對正確
- 影像方向以三色測試圖驗證，未上下顛倒或左右鏡射
- ZIP 通過 `unzip -t`
- HEIC 解碼正常（含 macOS 系統桌布 HEIC 與 sips 轉出的 HEIC）

## 未驗證

- iPhone 實機拍攝的直式 HEIC 旋轉標記（EXIF/irot）尚未測過
- Firefox 尚未測試

## 授權

本專案程式碼：MIT。
`vendor/libheif-bundle.js` 為 libheif-js，LGPL-3.0，授權條款見 `vendor/LICENSE-libheif.txt`。

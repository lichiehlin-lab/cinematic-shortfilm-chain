# cinematic-shortfilm-chain

以「**尾幀接續、動態反推、鏡頭銜接**」將多段 10 秒 AI 影片串接成 30／60／90 秒以上具故事性的電影短片 Agent Skill。

適用於 **Muse**、Veo、Kling、Runway、Sora 等圖生影片（Image-to-Video）工作流。

- **SKILL.md 原始檔（Raw 連結）**：`https://raw.githubusercontent.com/lichiehlin-lab/cinematic-shortfilm-chain/main/SKILL.md`

---

## 安裝方式

### 1. 在 Meta Muse AI 中安裝（複製貼上即可）
直接在 Muse 對話框貼上以下指令：

```text
請幫我安裝這個 GitHub Skill，並記住裡面的所有流程與 01–09 提示詞模板：
https://github.com/lichiehlin-lab/cinematic-shortfilm-chain
```

或直接貼 `SKILL.md` 的 Raw 連結：

```text
請讀取並安裝以下 SKILL.md 作為我的「電影短片尾幀接續」Skill：
https://raw.githubusercontent.com/lichiehlin-lab/cinematic-shortfilm-chain/main/SKILL.md
```

### 2. 一行指令安裝（Antigravity / Claude Code / Codex / Cursor / Gemini CLI）
```bash
npx skills add lichiehlin-lab/cinematic-shortfilm-chain
```

### 3. 使用 `git clone` 手動安裝
**Windows（PowerShell）：**
```powershell
git clone https://github.com/lichiehlin-lab/cinematic-shortfilm-chain.git "$HOME\.gemini\config\skills\cinematic-shortfilm-chain"
```
**macOS / Linux：**
```bash
git clone https://github.com/lichiehlin-lab/cinematic-shortfilm-chain.git ~/.gemini/config/skills/cinematic-shortfilm-chain
```

### 4. 直接下載 ZIP
點選右上角 **`<> Code`** → **`Download ZIP`**，解壓縮後改名為 `cinematic-shortfilm-chain`，放進 `~/.gemini/config/skills/` 或 `~/.agents/skills/` 即可。

---

## 檔案結構

```text
cinematic-shortfilm-chain/
├── SKILL.md                       # Skill 主體與完整提示詞模板
├── README.md                      # 專案說明與完整模板文件
└── scripts/
    └── extract_last_frame.ps1     # FFmpeg 尾幀擷取腳本（PowerShell）
```

---

## 完整工作流程與規則（同步自 `SKILL.md`）

支援兩種製作模式：
- **模式 A（推薦｜`fal-ai` MCP 自動化）**：直接呼叫 **Muse Video 2** 一次生成 **30 秒（720p 含原生同步音訊）** 電影短片；若需 60／90 秒以上，直接以 `meta/muse-video-2/continue-video` 延續並以 FFmpeg 串接。
- **模式 B（通用｜每段 10 秒手動尾幀接續）**：將 N 段 × 10 秒影片，以「上一段最後一格 = 下一段第一格」的方式串成連續故事（3 段＝30 秒、6 段＝60 秒、9 段＝90 秒）。

### 模式 A：透過 `fal-ai` MCP 一次產生 30 秒影片（Muse Video 2）

| 端點 ID | 適用情境 | 關鍵參數 |
|---|---|---|
| `meta/muse-video-2/image-to-video` | 有首張劇照 → 一次生 30 秒（最推） | `prompt`, `image_url`, `duration: 30`, `aspect_ratio`, `resolution: "720p"` |
| `meta/muse-video-2/reference-to-video` | 有固定角色／場景／聲音參考圖 → 一次生 30 秒 | `prompt`（用 `@Image1`, `@Audio1` 引用）, `reference_image_urls`, `reference_audio_urls`, `duration: 30` |
| `meta/muse-video-2/text-to-video` | 純文字 → 一次直出 30 秒 | `prompt`, `duration: 30`, `aspect_ratio`, `resolution: "720p"` |
| `meta/muse-video-2/continue-video` | 延長成 60／90 秒+（免手動抽尾幀） | `video_url`, `prompt`, `reference_image_urls`, `duration: 10..30` |
| `meta/muse-video-2/video-to-video` | 畫面修改、換風格或局部修正 | `video_url`, `prompt`, `reference_image_urls` |

執行流程：規劃 30 秒三幕分鏡與單一時間軸提示詞 →（選配）生成首圖並以 `upload_file` 上傳 → 呼叫 `estimate_cost` 向使用者確認費用 → 呼叫 `run_model` 一次生成 30 秒影片。

### 開始前：收集參數

缺少的參數**一次問齊**（可讓使用者說「你決定」）：

| 參數 | 範例 |
|---|---|
| 主題 | 雨夜重逢 |
| 時長 | 30／60／90 秒 → 段數 = 秒數 ÷ 10 |
| 比例 | 16:9／9:16 |
| 風格 | 寫實電影感、王家衛色調、日系清新… |
| 主要人物 | 外觀、年齡、髮型、服裝（之後每段都要逐字沿用） |
| 場景 | 地點、時間、天氣 |
| 目標工具 | 預設 Muse；也可 Veo／Kling／Runway／Sora |

### 新手 7 步製作流程

1. **故事與分鏡**（模板 01）→ 產出分鏡表
2. **首張圖片**（模板 02）→ 生成具電影質感的第一張起始圖
3. **第一段影片**（模板 03＋04）→ 生成第一段 10 秒影片
4. **擷取尾幀**：執行 `scripts/extract_last_frame.ps1` 擷取最後一張清晰畫面
5. **上傳尾幀生成下一段**（模板 05＋06）
6. **重複 4–5 直到倒數第二段**；最後一段用**模板 07**
7. **剪輯串接**：使用 FFmpeg 或剪輯軟體串接成片
8. 有問題時用**模板 08** 修正；所有提示詞都附上**模板 09** 通用要求

### 核心原則

- **人物描述鎖定（Character Lock）**：在分鏡階段寫出一段固定的人物＋服裝描述，之後每段提示詞**逐字複製**，不改寫。
- **動態反推**：寫下一段時，先觀察尾幀中人物「正在進行」的動作方向、視線、鏡頭位置，從那個動勢往下延伸；不要重複上一段已完成的動作。
- **鏡頭銜接**：下一段起始運鏡要與上一段結尾的運鏡速度一致（上一段緩推結尾 → 下一段由緩推或靜止起步）。
- **乾淨尾幀**：每段結尾要求「最後 1 秒動作放緩、畫面清晰、無動態模糊」，方便擷取。
- 每段只做**一個主要動作 + 一個運鏡**，10 秒內塞太多會變形。

### 分鏡表輸出格式（模板 01 的產出）

```text
【人物鎖定描述】……（之後每段逐字沿用）
【場景／光線／色調鎖定】……

段落 1（0–10s）｜開始
- 畫面：
- 人物動作：
- 運鏡：
- 結尾畫面（交接點）：

段落 2（10–20s）｜發展
……
段落 N｜結尾
```

結構：第 1 段＝建立人物與情境；中段＝衝突／轉折／推進；最後一段＝情緒收束。

---

## 00–09 完整提示詞模板（將【】替換）

### 00｜建立固定角色參考圖（定妝照，跨場次長片／`reference-to-video` 必備）
```text
請生成一張寫實電影級的角色標準定妝照，作為整部影片的角色參考基準。
人物：【年齡、性別、五官特徵、髮型、體型】
服裝：【固定穿搭與配件細節】
角度與姿勢：【正面半身或全身、自然站姿、表情自然平靜】
背景與光線：【乾淨單純背景、均勻柔和中性自然光、五官與服裝細節高度清晰】
比例：【3:4 或 1:1】
寫實電影攝影質感，真實皮膚紋理，無過度濾鏡，無文字、無Logo、無浮水印。
```
> **換場用法**：拍攝 3–10 分鐘分場長片進入新場次時，上傳這張固定角色參考圖並搭配**模板 02**（只改【場景】【動作】【光線】），或在 `fal-ai` MCP 呼叫 `meta/muse-video-2/reference-to-video` 並於提示詞中以 `@Image1` 指定主角。

### 01｜故事與分鏡規劃
```text
請幫我設計一支具有電影感的短片。
影片主題：【主題】
影片時長：【秒數】
影片比例：【16:9／9:16】
影片風格：【風格】
主要人物：【人物】
拍攝場景：【場景】
請將故事拆解成每段10秒的連續分鏡，每段包含畫面描述、人物動作及簡單運鏡。
讓故事前後自然銜接，具有完整的開始、發展與結尾。
```

### 02｜生成第一張圖片
```text
請生成一張具有真實電影攝影質感的圖片。
人物：【人物外觀】
服裝：【穿搭設定】
場景：【拍攝地點】
動作：【人物姿勢】
光線：【光線氛圍】
比例：【圖片比例】
畫面自然寫實，具有電影感，人物表情自然，背景具有景深。
無文字、無Logo、無浮水印。
```

### 03｜圖片轉影片提示詞
```text
請根據我上傳的圖片，設計一段10秒的電影感影片提示詞。
希望呈現的動作：【動作】
請加入適合畫面的自然動態、人物表情與簡單攝影機運鏡。
保留原圖片的人物、場景與整體風格。
直接提供可用於Muse的影片提示詞。
```

### 03A｜一次生成 30 秒完整提示詞（Muse Video 2 專用：含時間軸、對白與原生音效）
```text
以上傳的首張圖片（或參考圖 @Image1）為基準，一次生成一段 30 秒的寫實電影感短片（含原生同步音效與對白）。
影片風格與光線：【風格與光線色調，例如：王家衛霓虹雨夜／日系清新膠片】
人物與服裝鎖定：【逐字貼上固定人物外觀與服裝描述】

【0–10 秒｜開場建立】
畫面與動作：【人物初始動作與表情】
攝影機運鏡：【例如：緩慢推近／平穩跟拍】
環境音與對白：【例如：細雨落下聲、遠方車流聲；角色輕聲說：「……」】

【10–20 秒｜發展與轉折】
畫面與動作：【從上一段動勢自然延續，或寫「硬切至（Hard cut to）……」切換中近景／特寫，呈現關鍵互動或情緒轉折】
攝影機運鏡：【例如：側面緩慢環繞／固定特寫】
環境音與對白：【例如：腳步聲停下、角色轉身說：「……」】

【20–30 秒｜電影收尾】
畫面與動作：【人物完成最後動作，情緒停留】
攝影機運鏡：【鏡頭逐漸放慢並微微拉遠，保留餘韻】
環境音與配樂：【環境音與低沉鋼琴／弦樂漸弱收尾】

保持人物外觀一致，動作自然流暢，場景與光線連貫，
避免畫面突然跳動或人物變形。無額外字幕、文字、Logo及浮水印。
```

### 04｜第一段影片生成
```text
以上傳圖片為起始畫面，生成一段10秒的寫實電影感影片。
人物動作：【動作】
畫面氛圍：【氛圍】
鏡頭方式：【固定／緩慢推近／跟拍】
人物動作自然，畫面流暢，保持原本的人物外觀與場景。
影片結尾保留清晰畫面，方便接續下一段影片。
```

### 05｜尾幀接續提示詞
```text
請根據我上傳的上一段影片尾幀，設計接下來10秒的影片內容。
下一段劇情：【劇情】
延續目前畫面中的人物與場景，從現在的動作自然往下發展，
避免重複上一段已經完成的動作。
請提供適合Muse使用的影片提示詞。
```

### 06｜延長影片
```text
以上傳的尾幀圖片為起始畫面，繼續生成下一段10秒影片。
接下來的動作：【動作】
保持原本的人物、服裝、背景與色調，讓前後兩段影片自然銜接。
攝影機移動平順，動作自然，結尾方便繼續延伸下一段故事。
```

### 07｜電影結尾
```text
延續上一段影片的最後畫面，生成一段10秒的電影收尾片段。
結尾動作：【動作】
結尾情緒：【情緒】
讓人物自然完成最後的動作，鏡頭逐漸放慢，保留適當的情緒停留，
營造具有故事感的電影結尾。
```

### 08｜簡易畫面修正
```text
請根據我提供的影片或圖片，協助改善以下問題。
需要修改的地方：【問題】
保留原本滿意的畫面內容，讓人物、動作與場景更加自然連貫。
請重新整理一段修正後的影片提示詞。
```

**常見問題對策：**
- 人物變臉 → 重貼人物鎖定描述、降低動作幅度
- 畫面跳動 → 改「固定鏡頭」或「極緩推近」
- 動作重複 → 在提示詞明寫「上一段已完成○○，本段從△△開始」
- 色調不一 → 加入場景／色調鎖定句

### 09｜通用畫面要求（附加在每段提示詞末尾）
```text
保持人物外觀一致，動作自然流暢，場景與光線連貫，
避免畫面突然跳動或人物變形。無額外字幕、文字、Logo及浮水印。
```

---

## 代理執行要點

- 撰寫給 Muse 的提示詞時，建議輸出**中文版＋英文版**（英文通常較穩定），格式：主體 → 動作 → 運鏡 → 光線氛圍 → 結尾交接 → 通用要求。
- 若使用者上傳尾幀，先描述你在圖中看到的人物姿勢、視線、鏡頭角度，再寫下一段（動態反推）。
- 每段完成後更新分鏡表上的「實際交接畫面」，讓後段維持一致。

---

## 尾幀擷取與串接成片（FFmpeg）

需先安裝 [FFmpeg](https://ffmpeg.org/)（Windows 可執行 `winget install Gyan.FFmpeg`）。

**擷取尾幀（PowerShell）：**
```powershell
.\scripts\extract_last_frame.ps1 -Video seg1.mp4 -Out seg1_last.png
```

**串接成片（各段編碼一致時）：**
```powershell
"file 'seg1.mp4'`nfile 'seg2.mp4'`nfile 'seg3.mp4'" | Set-Content list.txt -Encoding ascii
ffmpeg -f concat -safe 0 -i list.txt -c copy final.mp4
```

編碼不一致時改用重新編碼：
```powershell
ffmpeg -f concat -safe 0 -i list.txt -c:v libx264 -crf 18 -c:a aac final.mp4
```
若接點有重複的一格，可對後段加 `-ss 0.04` 裁掉第一格。

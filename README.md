# cinematic-shortfilm-chain

以「**尾幀接續、動態反推、鏡頭銜接**」將多段 10 秒 AI 影片串接成 30／60／90 秒以上具故事性的電影短片 Agent Skill。

適用於 **Muse**、Veo、Kling、Runway、Sora 等圖生影片（Image-to-Video）工作流。

## 特色

- **完整 7 步新手製作流程**：從故事分鏡、首張劇照、第一段生成、尾幀擷取、續拍延長、電影收尾到 FFmpeg 串接成片。
- **01–09 結構化提示詞模板**：涵蓋分鏡規劃、首圖生成、圖轉影、尾幀接續、延長、收尾、畫面修正與通用防崩壞要求。
- **防變形與連貫原則**：內建人物描述鎖定（Character Lock）、動態反推、鏡頭速度銜接與乾淨尾幀規則。
- **附帶尾幀擷取腳本**：提供 Windows PowerShell + FFmpeg 腳本，一鍵擷取每段影片的最後一張清晰畫面。

## 檔案結構

```text
cinematic-shortfilm-chain/
├── SKILL.md                       # Skill 主體與完整提示詞模板
├── README.md                      # 專案說明文件
└── scripts/
    └── extract_last_frame.ps1     # FFmpeg 尾幀擷取腳本（PowerShell）
```

## 安裝方式

將本資料夾複製到你的 Agent Skills 目錄即可：

- **Antigravity / Gemini**：`~/.gemini/config/skills/cinematic-shortfilm-chain`
- **跨平台通用路徑**：`~/.agents/skills/cinematic-shortfilm-chain`

## 尾幀擷取腳本用法

需先安裝 [FFmpeg](https://ffmpeg.org/)，在 PowerShell 中執行：

```powershell
.\scripts\extract_last_frame.ps1 -Video seg1.mp4 -Out seg1_last.png
```

## 串接成片範例

```powershell
"file 'seg1.mp4'`nfile 'seg2.mp4'`nfile 'seg3.mp4'" | Set-Content list.txt -Encoding ascii
ffmpeg -f concat -safe 0 -i list.txt -c copy final.mp4
```

- 3 段 × 10 秒 ＝ 30 秒
- 6 段 × 10 秒 ＝ 60 秒
- 9 段 × 10 秒 ＝ 90 秒

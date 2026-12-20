# 擷取影片最後一張清晰畫面，作為下一段影片的起始圖
param(
    [Parameter(Mandatory = $true)][string]$Video,
    [string]$Out = "",
    [double]$Offset = 0.1  # 距離結尾多少秒取格，避開最後一格可能的黑畫面
)
if (-not $Out) { $Out = [IO.Path]::ChangeExtension($Video, $null).TrimEnd('.') + "_last.png" }
# -sseof 從結尾往回定位，-update 1 持續覆寫取得最後一格
ffmpeg -y -sseof (-1 * [math]::Max($Offset, 0.05)) -i $Video -update 1 -q:v 1 $Out
if ($LASTEXITCODE -eq 0) { Write-Host "已輸出尾幀：$Out" } else { Write-Error "擷取失敗，請確認已安裝 ffmpeg" }

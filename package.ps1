$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$zip='AiTeammate-v2.5.1.zip'
if((Get-FileHash $zip).Hash -ne '4401FFCE0A78ACB005C09A151B23AF07AEDF9C9494259F7ACB7CD71D4B8F6D80'){throw '上游安装包校验失败'}
$dest='work/package/AiTeammate'
Expand-Archive $zip $dest -Force
$dll="$dest/lib/0.111.1/AiTeammate.Content.dll"
$manifest="$dest/ai-teammate-variants.manifest"
$old=(Get-FileHash $dll).Hash.ToLower()
Copy-Item work/AiTeammate.Content.dll $dll
Copy-Item work/src/STS2-AiTeammate-2.5.1/AiTeammate.json $dest
$hash=(Get-FileHash $dll).Hash.ToLower()
(Get-Content $manifest -Raw).Replace($old,$hash) | Set-Content $manifest -Encoding utf8NoBOM
if((Get-Content $manifest -Raw|ConvertFrom-Json).variants[0].sha256 -ne $hash){throw '模组清单不匹配'}
Write-Output "已生成 $dest，仅 0.111.1 为定制版本"

$ErrorActionPreference='Stop'
Set-Location -LiteralPath $PSScriptRoot
$zip=Join-Path $PSScriptRoot 'AiTeammate-v2.5.1.zip'
if(!(Test-Path -LiteralPath $zip)){
    Write-Host '正在下载作者发布的 AI 队友 v2.5.1……'
    [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing 'https://github.com/YuWan886/STS2-AiTeammate/releases/download/v2.5.1/AiTeammate-v2.5.1.zip' -OutFile $zip
}
if((Get-FileHash -LiteralPath $zip).Hash -ne '4401FFCE0A78ACB005C09A151B23AF07AEDF9C9494259F7ACB7CD71D4B8F6D80'){throw '原版压缩包校验失败，请重新下载原版 v2.5.1 后再试。'}
Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public class ModDelta {
    [DllImport("msdelta.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    public static extern bool ApplyDeltaW(long flags,string source,string patch,string target);
}
"@
$stage=Join-Path $PSScriptRoot ('work-'+[guid]::NewGuid().ToString('N'))
$dest=Join-Path $stage 'AiTeammate'
Expand-Archive -LiteralPath $zip -DestinationPath $dest
function Install-ModDelta($name,$rel,$hash){
    $out=Join-Path $stage $name
    $file=Join-Path $dest $rel
    if(![ModDelta]::ApplyDeltaW(0,$file,(Join-Path $PSScriptRoot "$name.delta"),$out)){throw "应用 $name 差分补丁失败"}
    if((Get-FileHash -LiteralPath $out).Hash -ne $hash){throw "$name 校验失败"}
    Copy-Item -LiteralPath $out -Destination $file -Force
}
Install-ModDelta mod 'lib/0.111.1/AiTeammate.Content.dll' 'F04E076D90F64D55F4812DFC3E2941654739CEC611B7B69C502A63BCFC174E0B'
Install-ModDelta info 'AiTeammate.json' 'C0ACA30B3BE47B829461A1AEE8E6ECDF4F742288A666E8FC8907C220FADD00EB'
Install-ModDelta manifest 'ai-teammate-variants.manifest' 'F496499E96517FAB35DE7E17BEEBF07D2833E2CDE2A70BE6CA5D253A10F38C22'
$target=Join-Path $PSScriptRoot 'AiTeammate-联机版-0.111.1.zip'
Compress-Archive -LiteralPath $dest -DestinationPath $target -Force
Write-Host "已生成 $target。把里面的 AiTeammate 文件夹解压到游戏 mods 目录。"


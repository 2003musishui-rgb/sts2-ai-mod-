param([Parameter(Mandatory)][string]$GameDir,[Parameter(Mandatory)][string]$RitsuDir)
$ErrorActionPreference='Stop'
$game=(Resolve-Path (Join-Path $GameDir 'data_sts2_windows_x86_64')).Path
$r=(Resolve-Path $RitsuDir).Path
if((Get-Content (Join-Path $GameDir release_info.json) -Raw|ConvertFrom-Json).version -ne 'v0.111.1'){throw '仅适配游戏 v0.111.1'}
Set-Location "$PSScriptRoot/work"
Add-Type -Path './mono.cecil.0.11.6/lib/netstandard2.0/Mono.Cecil.dll'
$gen=[Reflection.Assembly]::LoadFrom((Resolve-Path './godot.sourcegenerators.4.5.1/analyzers/dotnet/cs/Godot.SourceGenerators.dll'))
# 只处理工作区中的编译引用，不修改游戏本体
if(!(Test-Path public3.dll)){
 $rp=[Mono.Cecil.ReaderParameters]::new();$rp.AssemblyResolver=[Mono.Cecil.DefaultAssemblyResolver]::new();$rp.AssemblyResolver.AddSearchDirectory($game);$a=[Mono.Cecil.AssemblyDefinition]::ReadAssembly("$game/sts2.dll",$rp)
 foreach($t in $a.MainModule.GetTypes()){
 if($t.IsNested){$t.IsNestedPublic=$true}else{$t.IsPublic=$true}
 foreach($m in $t.Methods){if(!$m.IsVirtual){$m.IsPublic=$true}}
 foreach($field in $t.Fields){if(!$t.HasEvents -or $field.Name -notin $t.Events.Name){$field.IsPublic=$true}}
 }
 $a.Write("$PWD/public3.dll")
}
$files=Get-ChildItem "$game/*.dll","$r/compat/0.111.0/*.dll","$r/shared/*.dll","./public3.dll" | Where-Object Name -ne sts2.dll
$refs=[Microsoft.CodeAnalysis.MetadataReference[]]@(foreach($f in $files){try{[void][Reflection.AssemblyName]::GetAssemblyName($f.FullName);[Microsoft.CodeAnalysis.MetadataReference]::CreateFromFile($f.FullName)}catch{}})
$opt=[Microsoft.CodeAnalysis.CSharp.CSharpParseOptions]::Default.WithPreprocessorSymbols([string[]]@('STS2_API_0_111_OR_LATER','GODOT','GODOT_WINDOWS'))
$extra='global using System; global using System.Collections.Generic; global using System.IO; global using System.Linq; global using System.Net.Http; global using System.Threading; global using System.Threading.Tasks; [assembly:System.Reflection.AssemblyVersion("2.5.1.0")] [assembly:System.Runtime.CompilerServices.IgnoresAccessChecksTo("sts2")] namespace System.Runtime.CompilerServices { [AttributeUsage(AttributeTargets.Assembly)] internal sealed class IgnoresAccessChecksToAttribute(string name):Attribute {public string AssemblyName=>name;} }'
$trees=[Microsoft.CodeAnalysis.SyntaxTree[]]@(
[Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText($extra,$opt,'global.cs')
foreach($f in (Get-ChildItem src/*/AiTeammateCode -Recurse -Filter *.cs | Where-Object FullName -NotMatch '\\Loader\\')){
[Microsoft.CodeAnalysis.CSharp.CSharpSyntaxTree]::ParseText([IO.File]::ReadAllText($f.FullName),$opt,$f.FullName)
})
$co=[Microsoft.CodeAnalysis.CSharp.CSharpCompilationOptions]::new([Microsoft.CodeAnalysis.OutputKind]::DynamicallyLinkedLibrary).WithAllowUnsafe($true)
$c=[Microsoft.CodeAnalysis.CSharp.CSharpCompilation]::Create('AiTeammate.Content',$trees,$refs,$co)
$gens=[Microsoft.CodeAnalysis.ISourceGenerator[]]@(try{$types=$gen.GetTypes()}catch{$types=$_.Exception.InnerException.Types};foreach($t in $types){if([Microsoft.CodeAnalysis.ISourceGenerator].IsAssignableFrom($t) -and !$t.IsAbstract -and $t.Name -notmatch 'Initializer|Path'){[Activator]::CreateInstance($t)}})
$d=[Microsoft.CodeAnalysis.CSharp.CSharpGeneratorDriver]::Create($gens,$null,$opt,$null)
$d=$d.RunGenerators($c);$c=$c.AddSyntaxTrees($d.GetRunResult().GeneratedTrees)
$out=[IO.MemoryStream]::new()
$res=$c.Emit($out)
if(!$res.Success){$res.Diagnostics | Where-Object Severity -eq Error | Select-Object -First 8 | ForEach-Object ToString;throw '编译失败'}
[IO.File]::WriteAllBytes("$PWD/AiTeammate.Content.dll",$out.ToArray())
"编译成功 $($trees.Count) 个源文件"





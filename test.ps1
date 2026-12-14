Set-Location "$PSScriptRoot/work"
$ErrorActionPreference='Stop'
Add-Type -TypeDefinition @'
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
public class GeminiTestHandler:HttpMessageHandler{
 public string Body;
 protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage r,CancellationToken c){
 if(r.RequestUri.AbsoluteUri!="https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" || r.Headers.Authorization.ToString()!="Bearer test") throw new System.Exception("请求地址或认证错误");
 Body=await r.Content.ReadAsStringAsync();
 return new HttpResponseMessage(System.Net.HttpStatusCode.OK){Content=new StringContent("""{"choices":[{"message":{"content":"OK"}}],"usage":{"total_tokens":16}}""")};
 }
}
'@
$a=[Reflection.Assembly]::LoadFrom("$PWD/AiTeammate.Content.dll")
$n='AiTeammate.AiTeammateCode.Backend'
$t=$a.GetType("$n.OpenAiBackend")
$b=[Activator]::CreateInstance($t,@('test','models/gemini-3.8-flash','https://generativelanguage.googleapis.com/v1beta/openai', $false,$true))
$h=[GeminiTestHandler]::new()
$t.GetField('_client','Instance,NonPublic').SetValue($b,[Net.Http.HttpClient]::new($h))
if(!$b.ValidateConnectionAsync([Threading.CancellationToken]::None).Result){throw '模拟连接失败'}
$q=[Activator]::CreateInstance($t.GetMethod('SendAsync').GetParameters()[0].ParameterType)
$q.EnableJsonMode=$true
$q.UserPrompt='选择一张手牌'
$res=$b.SendAsync($q,[Threading.CancellationToken]::None).Result
$j=$h.Body|ConvertFrom-Json
if(!$res.IsSuccess -or $j.model -ne 'gemini-3.8-flash' -or $j.response_format.type -ne 'json_object'){throw '模拟出牌请求失败'}
if($j.reasoning_effort -ne 'low'){throw 'Gemini 思考强度错误'}
'模拟连接、JSON 请求和低思考强度验证通过'
$type=$a.GetType('AiTeammate.AiTeammateCode.Settings.AiSettings')
$s=[Activator]::CreateInstance($type)
$s.ActiveBackend='Gemini'
$s.GeminiModel='gemini-4-hydrogen'
$s.AiNickname='甲队友'
$s.ActivePersonalityId='custom'
$s.EnableSpeechBubble=$false
$s.GeminiApiKey='test-gemini-key'
$s.DeepSeekApiKey='test-deepseek-key'
$s.DecisionTimeoutMs=60000
$s.SaveProfile()
$s.SwitchProfile('DeepSeek')
if($s.DecisionTimeoutMs -ne 60000 -or $s.RestoreProfile()){throw '首次切换失败'}
$s.DecisionTimeoutMs=35000
if($s.AiNickname -eq '甲队友' -or $s.ActivePersonalityId -eq 'custom'){throw '首次切换继承了其他预设身份'}
$s.AiNickname='乙队友'
$s.EnableModelThinking=$true
$s.SaveProfile()
$json=[System.Text.Json.JsonSerializer]::Serialize($s,$type)
$s=[System.Text.Json.JsonSerializer]::Deserialize($json,$type)
if(($s.Snapshots|ConvertTo-Json -Depth 5) -match 'test-.*key'){throw '快照不应复制密钥'}
$s.SwitchProfile('Gemini')
if($s.DecisionTimeoutMs -ne 60000 -or $s.EnableModelThinking){throw '切换后参数混用'}
$s.GeminiModel='changed'
if($s.AiNickname -ne '甲队友' -or $s.EnableSpeechBubble){throw '身份切换失败'}
$s.AiNickname='临时'
$s.ActivePersonalityId='other'
$s.GeminiCombatTokens=1024
if(!$s.RestoreProfile() -or $s.GeminiModel -ne 'gemini-4-hydrogen' -or $s.GeminiCombatTokens -ne 5120){throw '快照还原失败'}
$s.SwitchProfile('DeepSeek')
if($s.DecisionTimeoutMs -ne 35000 -or !$s.EnableModelThinking -or $s.GeminiApiKey -ne 'test-gemini-key' -or $s.DeepSeekApiKey -ne 'test-deepseek-key'){throw '预设隔离失败'}
if($s.AiNickname -ne '乙队友'){throw '第二个预设昵称错误'}
$s.SwitchProfile('Gemini')
if($s.AiNickname -ne '甲队友' -or $s.ActivePersonalityId -ne 'custom'){throw '恢复身份失败'}
'预设身份、密钥隔离、持久化及恢复测试通过'

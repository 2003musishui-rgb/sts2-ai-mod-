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

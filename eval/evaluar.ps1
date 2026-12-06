# Repite la prueba: corre los prompts v1 y v2 sobre eval/casos.csv y compara v2 con eval/hoja-de-prueba.csv.
# Uso (la clave va en una variable de entorno, nunca en un archivo del repositorio):
#   $env:GEMINI_API_KEY = '...'; .\eval\evaluar.ps1
# La v1 responde en texto libre: se revisa a mano.
param(
  [string]$Modelo = 'gemini-3.5-flash-lite',
  [string]$Salida = (Join-Path $PSScriptRoot 'respuestas-modelo.json')
)
$ErrorActionPreference = 'Stop'
if (-not $env:GEMINI_API_KEY) { throw 'Falta la variable de entorno GEMINI_API_KEY' }
[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$R = Split-Path $PSScriptRoot -Parent
$utf8 = [Text.Encoding]::UTF8
function Read-Text($ruta) { [IO.File]::ReadAllText($ruta, $utf8) -replace "`r", '' }

$esperado = @{}
Import-Csv "$R\eval\hoja-de-prueba.csv" -Delimiter ';' -Encoding UTF8 | ForEach-Object {
  $esperado[$_.id] = @($_.correcto_tipo_cliente, $_.correcto_descuento_pct, $_.correcto_envios_mensuales, $_.correcto_plazo_meses)
}
$casos = Import-Csv "$R\eval\casos.csv" -Delimiter ';' -Encoding UTF8

$v1 = Read-Text "$R\prompts\extraer-v1.md"
$v1 = $v1.Substring($v1.IndexOf('Lee este correo'))
$v2 = Read-Text "$R\prompts\extraer.md"
$v2 = $v2.Substring($v2.IndexOf('versión:'), $v2.IndexOf("`nCorreo:`n{correo}") - $v2.IndexOf('versión:')).Trim()

function Invoke-Gemini($sistema, $texto) {
  $body = @{ contents = @(@{ role = 'user'; parts = @(@{ text = $texto }) }); generationConfig = @{ temperature = 0 } }
  if ($sistema) { $body.systemInstruction = @{ parts = @(@{ text = $sistema }) } }
  $bytes = $utf8.GetBytes(($body | ConvertTo-Json -Depth 8))
  for ($i = 1; ; $i++) {
    try {
      $reloj = [Diagnostics.Stopwatch]::StartNew()
      $res = Invoke-WebRequest -UseBasicParsing -Method Post -TimeoutSec 60 -ContentType 'application/json; charset=utf-8' -Body $bytes `
        -Uri "https://generativelanguage.googleapis.com/v1beta/models/${Modelo}:generateContent" -Headers @{ 'x-goog-api-key' = $env:GEMINI_API_KEY }
      $segundos = [math]::Round($reloj.Elapsed.TotalSeconds, 1)
      $json = $utf8.GetString($res.RawContentStream.ToArray()) | ConvertFrom-Json
      return [pscustomobject]@{ texto = (($json.candidates[0].content.parts | ForEach-Object { $_.text }) -join '').Trim(); segundos = $segundos }
    } catch {
      if ($i -ge 5) { throw }
      Start-Sleep -Seconds (10 * $i)
    }
  }
}

$campos = 'tipo_cliente', 'descuento_pct', 'envios_mensuales', 'plazo_meses'
$resultados = @()
foreach ($c in $casos) {
  $a = Invoke-Gemini $null ($v1.Replace('{correo}', $c.correo)); Start-Sleep -Seconds 4
  $b = Invoke-Gemini $v2 "Correo:`n$($c.correo)"; Start-Sleep -Seconds 4
  $dif = @()
  try {
    $datos = ($b.texto -replace '(?s)^```(json)?\s*|\s*```$', '') | ConvertFrom-Json
    for ($k = 0; $k -lt 4; $k++) {
      $dijo = ([string]$datos.($campos[$k])).Trim().ToLower().Replace('%', '')
      if ($dijo -ne $esperado[$c.id][$k]) { $dif += "$($campos[$k]): esperado $($esperado[$c.id][$k]), dijo $dijo" }
    }
  } catch { $dif = @('formato') }
  $resultados += [pscustomobject]@{ id = $c.id; esperado = $esperado[$c.id]; v1 = $a.texto; v1_segundos = $a.segundos; v2 = $b.texto; v2_segundos = $b.segundos; v2_diferencias = $dif }
  Write-Output "$($c.id) v2: $(if ($dif.Count) { 'NO - ' + ($dif -join ' | ') } else { 'ok' })"
}
[IO.File]::WriteAllText($Salida, (ConvertTo-Json -InputObject $resultados -Depth 6), (New-Object Text.UTF8Encoding($false)))
$aciertos = @($resultados | Where-Object { $_.v2_diferencias.Count -eq 0 }).Count
"v2: $aciertos de $($resultados.Count)"

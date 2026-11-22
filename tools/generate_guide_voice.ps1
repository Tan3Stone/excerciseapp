$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$source = Get-Content -Encoding UTF8 -Raw -LiteralPath (Join-Path $project 'lib/movement_guide.dart')
$declaration = [regex]::Match($source, '(?s)enum GuideVoice\s*\{(.*?);')
$prompts = [regex]::Matches($declaration.Groups[1].Value, "(?m)^\s*(\w+)\('([^']+)'\)")
if ($prompts.Count -eq 0) { throw 'No GuideVoice cues found' }

$speaker = New-Object -ComObject SAPI.SpVoice
$mandarin = $speaker.GetVoices() | Where-Object { $_.GetDescription() -match 'Huihui' } | Select-Object -First 1
if (!$mandarin) { throw 'Microsoft Huihui Desktop Mandarin voice is required to regenerate these cues' }
$speaker.Voice = $mandarin
$speaker.Rate = 3
$directory = Join-Path $project 'android/app/src/main/res/raw'

foreach ($prompt in $prompts) {
    $id = $prompt.Groups[1].Value.ToLowerInvariant()
    $file = Join-Path $directory "guide_$id.wav"
    $stream = New-Object -ComObject SAPI.SpFileStream
    $stream.Format.Type = 22  # 22.05 kHz, 16-bit PCM, mono
    $stream.Open($file, 3, $false)
    try {
        $speaker.AudioOutputStream = $stream
        $null = $speaker.Speak($prompt.Groups[2].Value, 0)
    } finally {
        $stream.Close()
    }
}

Write-Output "Generated $($prompts.Count) Mandarin cues"

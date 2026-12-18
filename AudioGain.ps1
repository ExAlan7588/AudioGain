param(
    [double]$Db,
    [string]$TargetDir = (Join-Path $PSScriptRoot 'Target'),
    [string]$OutputDir = (Join-Path $PSScriptRoot 'Output')
)

$ErrorActionPreference = 'Continue'
$script:Invariant = [System.Globalization.CultureInfo]::InvariantCulture
$script:AudioExtensions = @(
    '.wav', '.mp3', '.flac', '.m4a', '.aac',
    '.ogg', '.oga', '.opus', '.wma', '.aif', '.aiff'
)
$script:DbWasProvided = $PSBoundParameters.ContainsKey('Db')
$script:FfmpegPath = $null
$script:FfprobePath = $null
$script:Lang = 'zh'

$script:Strings = @{
    zh = @{
        WindowTitle           = '音頻音量增益控制面板'
        PanelTitle            = '音頻音量增益控制面板'
        CreateFolderFailed    = '無法建立 {0} 資料夾：{1}'
        TargetLabel           = '  Target 資料夾 : {0}'
        FolderMissing         = '                  （資料夾不存在）'
        FolderScanFailed      = '                  （掃描失敗：{0}）'
        AudioFileCount        = '                  {0} 個音頻檔案'
        OutputLabel           = '  Output 資料夾 : {0}'
        ExistingFileCount     = '                  {0} 個既有檔案'
        FFmpegReady           = '  FFmpeg        : 已就緒（{0}）'
        FFmpegMissing         = '  FFmpeg        : 找不到 ffmpeg / ffprobe（請放到本資料夾或加入 PATH）'
        FFmpegDownloadHint    = '                  下載：https://www.gyan.dev/ffmpeg/builds/'
        MenuGain              = '  1  執行音量增益（輸入指定 dB，輸出到 Output）'
        MenuList              = '  2  檢視 Target 音頻清單'
        MenuOpenOutput        = '  3  開啟 Output 資料夾'
        MenuLanguage          = '  4  切換語言（切換為 English）'
        MenuExit              = '  0  離開'
        MenuPrompt            = '請直接按鍵 [0-4]（免按 Enter）: '
        InvalidOption         = '無效的選項，請重新按鍵（0、1、2、3、4）。'
        WaitKeyPrompt         = '按任意鍵返回面板 ... '
        FFmpegNotInstalled    = '錯誤：找不到 ffmpeg 或 ffprobe。請將 ffmpeg.exe 與 ffprobe.exe 放到本資料夾，或安裝 FFmpeg 並將 bin 資料夾加入系統 PATH。下載：https://www.gyan.dev/ffmpeg/builds/'
        DbInputPrompt         = '請輸入要提升的 dB 數值（例：6；負數為降低；直接 Enter 返回）'
        DbParseError          = '輸入格式錯誤：請輸入數字，例如 6、+6 或 3.5（負數可降低音量）。'
        DbRangeError          = 'dB 值必須介於 -120 到 +120 之間。'
        ConfirmOverwrite      = 'Output 資料夾已有 {0} 個檔案，同名檔案將被覆寫。是否繼續？[y/N]'
        PreflightChecking     = '正在檢查削波風險（掃描 Target 音頻峰值）...'
        ClipWarningHeader     = '  警告：套用 {0} dB 後，以下 {1} 個檔案峰值將超過 0 dBFS，可能發生削波失真：'
        ClipWarningItem       = '    - {0}（預估峰值 {1} dBFS）'
        ClipWarningMore       = '    … 另有 {0} 個檔案'
        ClipConfirmContinue   = '是否仍要繼續？[y/N]'
        Cancelled             = '已取消，未變更任何檔案。'
        StartProcessing       = '開始處理：每個音頻 {0} dB，輸出到 Output ...'
        ErrorPrefix           = '錯誤：{0}'
        FfprobeFailed         = 'ffprobe 讀取失敗（結束碼 {0}）'
        FfprobeParseFailed    = 'ffprobe 輸出無法解析'
        NoAudioStream         = '檔案中找不到音頻串流'
        DoneWithPeak          = '完成  {0} dB  峰值 {1} dBFS'
        DoneWithClipping      = '完成  {0} dB  峰值 {1} dBFS  [削波]'
        DoneNoPeak            = '完成  {0} dB'
        FailedLabel           = '失敗'
        FfmpegFailed          = 'FFmpeg 轉換失敗（結束碼 {0}）：{1}'
        NoErrorDetail         = '沒有錯誤訊息'
        NoOutputFile          = 'FFmpeg 未產生輸出檔案'
        OutputOverwriteTarget = '輸出檔案不可覆寫 Target 中的原始檔案'
        TargetMissing         = '找不到 Target 資料夾：{0}'
        TargetNoFiles         = 'Target 資料夾中沒有支援的音頻檔案：{0}'
        CreateOutputFailed    = '無法建立 Output 資料夾：{0}'
        UnsupportedFormat     = '不支援的音頻格式：{0}'
        SummaryLine           = '  增益：{0} dB    檔案：{1}    成功：{2}    失敗：{3}    削波：{4}    耗時：{5} 秒'
        OutputFolderSummary   = '  輸出資料夾：{0}'
        ClippedWarning        = '  注意：以下 {0} 個檔案峰值超過 0 dBFS；已套用完整增益，但可能發生削波失真：'
        ClippedItem           = '    - {0}（峰值 {1} dBFS）'
        FailedFilesHeader     = '  失敗檔案：'
        FailedItem            = '    - {0}：{1}'
        TargetMissingError    = '錯誤：找不到 Target 資料夾：{0}'
        ScanFailedError       = '錯誤：掃描失敗：{0}'
        NoSupportedFiles      = 'Target 資料夾中沒有支援的音頻檔案。'
        SupportedFormats      = '支援格式：WAV、MP3、FLAC、M4A、AAC、OGG、OGA、OPUS、WMA、AIF、AIFF'
        ListHeader            = '共 {0} 個音頻檔案，合計 {1}：'
        OpenOutputFailed      = '錯誤：無法開啟 Output 資料夾：{0}'
        CliInvalidDb          = '錯誤：dB 值必須是介於 -120 到 +120 的有限數字。'
        CliFfmpegMissing      = '錯誤：找不到 ffmpeg 或 ffprobe。請將 ffmpeg.exe 與 ffprobe.exe 放到本資料夾，或安裝 FFmpeg 並將 bin 資料夾加入系統 PATH。下載：https://www.gyan.dev/ffmpeg/builds/'
        CliHeader             = '音頻增益：{0} dB'
        CliTarget             = 'Target：{0}'
        CliOutput             = 'Output：{0}'
    }
    en = @{
        WindowTitle           = 'Audio Gain Control Panel'
        PanelTitle            = 'Audio Gain Control Panel'
        CreateFolderFailed    = 'Failed to create {0} folder: {1}'
        TargetLabel           = '  Target folder : {0}'
        FolderMissing         = '                  (folder does not exist)'
        FolderScanFailed      = '                  (scan failed: {0})'
        AudioFileCount        = '                  {0} audio file(s)'
        OutputLabel           = '  Output folder : {0}'
        ExistingFileCount     = '                  {0} existing file(s)'
        FFmpegReady           = '  FFmpeg        : Ready ({0})'
        FFmpegMissing         = '  FFmpeg        : ffmpeg / ffprobe not found (place them in this folder or add to PATH)'
        FFmpegDownloadHint    = '                  Download: https://www.gyan.dev/ffmpeg/builds/'
        MenuGain              = '  1  Apply volume gain (enter dB, output to Output)'
        MenuList              = '  2  View Target audio file list'
        MenuOpenOutput        = '  3  Open Output folder'
        MenuLanguage          = '  4  Switch language (switch to 中文)'
        MenuExit              = '  0  Exit'
        MenuPrompt            = 'Press a key [0-4] (no Enter needed): '
        InvalidOption         = 'Invalid option. Please press a key again (0, 1, 2, 3, 4).'
        WaitKeyPrompt         = 'Press any key to return to the menu ... '
        FFmpegNotInstalled    = 'Error: ffmpeg or ffprobe not found. Place ffmpeg.exe and ffprobe.exe in this folder, or install FFmpeg and add its bin folder to PATH. Download: https://www.gyan.dev/ffmpeg/builds/'
        DbInputPrompt         = 'Enter gain in dB (e.g. 6; negative lowers; press Enter to go back)'
        DbParseError          = 'Invalid input: enter a number such as 6, +6, or 3.5 (negative lowers volume).'
        DbRangeError          = 'dB value must be between -120 and +120.'
        ConfirmOverwrite      = 'Output folder already has {0} file(s). Files with the same name will be overwritten. Continue? [y/N]'
        PreflightChecking     = 'Checking clipping risk (scanning Target audio peaks)...'
        ClipWarningHeader     = '  Warning: after applying {0} dB, the following {1} file(s) will peak above 0 dBFS and may cause clipping distortion:'
        ClipWarningItem       = '    - {0} (projected peak {1} dBFS)'
        ClipWarningMore       = '    ... and {0} more file(s)'
        ClipConfirmContinue   = 'Continue anyway? [y/N]'
        Cancelled             = 'Cancelled. No files were changed.'
        StartProcessing       = 'Processing: applying {0} dB to each audio file, output to Output ...'
        ErrorPrefix           = 'Error: {0}'
        FfprobeFailed         = 'ffprobe failed (exit code {0})'
        FfprobeParseFailed    = 'Failed to parse ffprobe output'
        NoAudioStream         = 'No audio stream found in file'
        DoneWithPeak          = 'Done  {0} dB  peak {1} dBFS'
        DoneWithClipping      = 'Done  {0} dB  peak {1} dBFS  [CLIPPED]'
        DoneNoPeak            = 'Done  {0} dB'
        FailedLabel           = 'Failed'
        FfmpegFailed          = 'FFmpeg conversion failed (exit code {0}): {1}'
        NoErrorDetail         = 'no error message'
        NoOutputFile          = 'FFmpeg did not produce an output file'
        OutputOverwriteTarget = 'Output file must not overwrite the original file in Target'
        TargetMissing         = 'Target folder not found: {0}'
        TargetNoFiles         = 'No supported audio files in Target folder: {0}'
        CreateOutputFailed    = 'Failed to create Output folder: {0}'
        UnsupportedFormat     = 'Unsupported audio format: {0}'
        SummaryLine           = '  Gain: {0} dB    Files: {1}    OK: {2}    Failed: {3}    Clipped: {4}    Time: {5} s'
        OutputFolderSummary   = '  Output folder: {0}'
        ClippedWarning        = '  Warning: {0} file(s) peaked above 0 dBFS; full gain was applied and may cause clipping distortion:'
        ClippedItem           = '    - {0} (peak {1} dBFS)'
        FailedFilesHeader     = '  Failed files:'
        FailedItem            = '    - {0}: {1}'
        TargetMissingError    = 'Error: Target folder not found: {0}'
        ScanFailedError       = 'Error: scan failed: {0}'
        NoSupportedFiles      = 'No supported audio files in the Target folder.'
        SupportedFormats      = 'Supported formats: WAV, MP3, FLAC, M4A, AAC, OGG, OGA, OPUS, WMA, AIF, AIFF'
        ListHeader            = '{0} audio file(s), total {1}:'
        OpenOutputFailed      = 'Error: Could not open Output folder: {0}'
        CliInvalidDb          = 'Error: dB value must be a finite number between -120 and +120.'
        CliFfmpegMissing      = 'Error: ffmpeg or ffprobe not found. Place ffmpeg.exe and ffprobe.exe in this folder, or install FFmpeg and add its bin folder to PATH. Download: https://www.gyan.dev/ffmpeg/builds/'
        CliHeader             = 'Audio gain: {0} dB'
        CliTarget             = 'Target: {0}'
        CliOutput             = 'Output: {0}'
    }
}

function Get-String {
    param([Parameter(Mandatory = $true)][string]$Key)

    $table = $script:Strings[$script:Lang]
    if ($null -ne $table -and $table.ContainsKey($Key)) {
        return [string]$table[$Key]
    }
    return [string]$script:Strings['zh'][$Key]
}

function Format-String {
    param(
        [Parameter(Mandatory = $true)][string]$Key,
        [object[]]$Values
    )

    $template = Get-String -Key $Key
    if ($null -eq $Values -or $Values.Count -eq 0) {
        return $template
    }
    return ($template -f $Values)
}

function Get-NormalizedFullPath {
    param([Parameter(Mandatory = $true)][string]$Path)

    $fullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    $fullPath = [System.IO.Path]::GetFullPath($fullPath)
    if ($fullPath.Length -gt 3) {
        $fullPath = $fullPath.TrimEnd('\', '/')
    }
    return $fullPath
}

$script:TargetPath = Get-NormalizedFullPath -Path $TargetDir
$script:OutputPath = Get-NormalizedFullPath -Path $OutputDir

function Initialize-WorkFolders {
    $folders = @(
        @{ Label = 'Target'; Path = $script:TargetPath },
        @{ Label = 'Output'; Path = $script:OutputPath }
    )
    foreach ($folder in $folders) {
        if ([System.IO.Directory]::Exists($folder.Path)) {
            continue
        }
        try {
            [void][System.IO.Directory]::CreateDirectory($folder.Path)
        } catch {
            throw (Format-String -Key 'CreateFolderFailed' -Values @($folder.Label, $_.Exception.Message))
        }
    }
}

function Format-DbLabel {
    param([double]$Value)

    $number = $Value.ToString('0.######', $script:Invariant)
    if ($Value -gt 0) {
        return '+' + $number
    }
    return $number
}

function Format-Peak {
    param($Peak)

    if ($null -eq $Peak) {
        return $null
    }
    $value = [double]$Peak
    if ([double]::IsNegativeInfinity($value)) {
        return '-inf'
    }
    if ([double]::IsPositiveInfinity($value)) {
        return '+inf'
    }
    if ([double]::IsNaN($value)) {
        return $null
    }
    return $value.ToString('0.00', $script:Invariant)
}

function Test-DbValue {
    param([double]$Value)

    if ([double]::IsNaN($Value) -or [double]::IsInfinity($Value)) {
        return $false
    }
    return ([Math]::Abs($Value) -le 120.0)
}

function Parse-DbInput {
    param([string]$Text)

    $parsed = 0.0
    $styles = [System.Globalization.NumberStyles]::Float
    $textToParse = ''
    if ($null -ne $Text) {
        $textToParse = $Text.Trim()
    }
    if (-not [double]::TryParse($textToParse, $styles, $script:Invariant, [ref]$parsed)) {
        return @{
            Ok    = $false
            Value = 0.0
            Error = (Get-String -Key 'DbParseError')
        }
    }
    if (-not (Test-DbValue -Value $parsed)) {
        return @{
            Ok    = $false
            Value = 0.0
            Error = (Get-String -Key 'DbRangeError')
        }
    }
    return @{
        Ok    = $true
        Value = $parsed
        Error = ''
    }
}

function Format-FileSize {
    param([long]$Bytes)

    if ($Bytes -ge 1MB) {
        return ($Bytes / 1MB).ToString('0.0', $script:Invariant) + ' MB'
    }
    if ($Bytes -ge 1KB) {
        return ($Bytes / 1KB).ToString('0.0', $script:Invariant) + ' KB'
    }
    return $Bytes.ToString('0', $script:Invariant) + ' B'
}

function Format-PanelTitle {
    param([string]$Title)

    $width = 0
    foreach ($character in $Title.ToCharArray()) {
        if ([int]$character -ge 0x2E80) {
            $width += 2
        } else {
            $width += 1
        }
    }
    $pad = [Math]::Max(0, [int][Math]::Floor((60 - $width) / 2))
    return (' ' * $pad) + $Title
}

function Get-ApplicationPath {
    param([string]$Name)

    $localPath = Join-Path $PSScriptRoot ($Name + '.exe')
    if ([System.IO.File]::Exists($localPath)) {
        return $localPath
    }
    $command = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -eq $command) {
        return $null
    }
    return $command.Source
}

function Initialize-AudioTools {
    $script:FfmpegPath = Get-ApplicationPath -Name 'ffmpeg'
    $script:FfprobePath = Get-ApplicationPath -Name 'ffprobe'
    if (($null -eq $script:FfmpegPath) -or ($null -eq $script:FfprobePath)) {
        return $false
    }
    return $true
}

function Get-TargetAudioFiles {
    param([string]$Root)

    if (-not [System.IO.Directory]::Exists($Root)) {
        return @()
    }

    $rootPrefix = $Root
    if (-not ($rootPrefix.EndsWith('\') -or $rootPrefix.EndsWith('/'))) {
        $rootPrefix += [System.IO.Path]::DirectorySeparatorChar
    }

    $allPaths = [System.IO.Directory]::GetFiles($Root, '*', [System.IO.SearchOption]::AllDirectories)
    $audioFiles = New-Object System.Collections.ArrayList
    foreach ($fullPath in ($allPaths | Sort-Object)) {
        $extension = [System.IO.Path]::GetExtension($fullPath).ToLowerInvariant()
        if ($script:AudioExtensions -notcontains $extension) {
            continue
        }
        if (-not $fullPath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            continue
        }
        [void]$audioFiles.Add([pscustomobject]@{
            FullName     = $fullPath
            RelativePath = $fullPath.Substring($rootPrefix.Length)
            Name         = [System.IO.Path]::GetFileName($fullPath)
            Extension    = $extension
        })
    }
    return @($audioFiles.ToArray())
}

function Get-OutputFileCount {
    param([string]$Root)

    if (-not [System.IO.Directory]::Exists($Root)) {
        return 0
    }
    try {
        return [System.IO.Directory]::GetFiles($Root, '*', [System.IO.SearchOption]::AllDirectories).Length
    } catch {
        return 0
    }
}

function Get-AudioProbe {
    param([string]$FilePath)

    $toolArgs = @(
        '-v', 'error',
        '-select_streams', 'a:0',
        '-show_entries', 'stream=codec_name,sample_fmt,bits_per_sample,bits_per_raw_sample',
        '-of', 'json',
        $FilePath
    )
    $probeText = (& $script:FfprobePath @toolArgs 2>$null) -join "`n"
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        throw (Format-String -Key 'FfprobeFailed' -Values @($exitCode))
    }

    $parsed = $null
    try {
        $parsed = $probeText | ConvertFrom-Json
    } catch {
        throw (Get-String -Key 'FfprobeParseFailed')
    }
    if ($null -eq $parsed -or $null -eq $parsed.streams) {
        throw (Get-String -Key 'NoAudioStream')
    }
    $stream = @($parsed.streams) | Select-Object -First 1
    if ($null -eq $stream -or [string]::IsNullOrWhiteSpace([string]$stream.codec_name)) {
        throw (Get-String -Key 'NoAudioStream')
    }
    return $stream
}

function Get-EffectiveBits {
    param($Probe)

    $bitCount = 0
    $rawBits = [string]$Probe.bits_per_raw_sample
    if ([int]::TryParse($rawBits, [ref]$bitCount) -and $bitCount -gt 0) {
        return $bitCount
    }
    $bitCount = 0
    $rawBits = [string]$Probe.bits_per_sample
    if ([int]::TryParse($rawBits, [ref]$bitCount) -and $bitCount -gt 0) {
        return $bitCount
    }

    switch ([string]$Probe.sample_fmt) {
        'u8'    { return 8 }
        's16'   { return 16 }
        's32'   { return 24 }
        'flt'   { return 32 }
        'dbl'   { return 64 }
        default { return 16 }
    }
}

function Get-AudioEncoderArgs {
    param(
        [string]$Extension,
        $Probe
    )

    $ext = $Extension.ToLowerInvariant()
    $codec = ([string]$Probe.codec_name).ToLowerInvariant()
    $bits = Get-EffectiveBits -Probe $Probe

    if ($ext -eq '.wav') {
        $wavPcmCodecs = @('pcm_s16le', 'pcm_s24le', 'pcm_s32le', 'pcm_f32le', 'pcm_f64le', 'pcm_u8', 'pcm_mulaw', 'pcm_alaw')
        if ($wavPcmCodecs -contains $codec) {
            return @('-c:a', $codec)
        }
        if ($bits -gt 16) {
            return @('-c:a', 'pcm_s24le')
        }
        return @('-c:a', 'pcm_s16le')
    }
    if ($ext -eq '.aif' -or $ext -eq '.aiff') {
        if ($bits -gt 24) {
            return @('-c:a', 'pcm_s32be')
        }
        if ($bits -gt 16) {
            return @('-c:a', 'pcm_s24be')
        }
        return @('-c:a', 'pcm_s16be')
    }
    if ($ext -eq '.flac') {
        if ($bits -le 16) {
            return @('-c:a', 'flac', '-sample_fmt', 's16')
        }
        return @('-c:a', 'flac')
    }
    if ($ext -eq '.mp3') {
        return @('-c:a', 'libmp3lame', '-q:a', '0')
    }
    if ($ext -eq '.m4a') {
        if ($codec -eq 'alac') {
            if ($bits -le 16) {
                return @('-c:a', 'alac', '-sample_fmt', 's16p')
            }
            return @('-c:a', 'alac')
        }
        return @('-c:a', 'aac', '-b:a', '256k')
    }
    if ($ext -eq '.aac') {
        return @('-c:a', 'aac', '-b:a', '256k')
    }
    if ($ext -eq '.ogg' -or $ext -eq '.oga') {
        if ($codec -eq 'opus') {
            return @('-c:a', 'libopus', '-b:a', '192k')
        }
        return @('-c:a', 'libvorbis', '-q:a', '6')
    }
    if ($ext -eq '.opus') {
        return @('-c:a', 'libopus', '-b:a', '192k')
    }
    if ($ext -eq '.wma') {
        return @('-c:a', 'wmav2', '-b:a', '192k')
    }

    throw (Format-String -Key 'UnsupportedFormat' -Values @($Extension))
}

function Get-OverallPeakFromLog {
    param([string[]]$Lines)

    if ($null -eq $Lines -or $Lines.Count -eq 0) {
        return $null
    }
    $pattern = 'Peak level dB:\s*(-?inf|-?[0-9]+(?:\.[0-9]+)?)'
    for ($index = $Lines.Count - 1; $index -ge 0; $index--) {
        $match = [regex]::Match([string]$Lines[$index], $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if (-not $match.Success) {
            continue
        }
        $token = $match.Groups[1].Value
        if ($token -match '^-?inf$') {
            if ($token.StartsWith('-')) {
                return [double]::NegativeInfinity
            }
            return [double]::PositiveInfinity
        }
        $value = 0.0
        if ([double]::TryParse($token, [System.Globalization.NumberStyles]::Float, $script:Invariant, [ref]$value)) {
            return $value
        }
    }
    return $null
}

function Get-SourcePeak {
    param([string]$FilePath)

    $ffArgs = @(
        '-hide_banner', '-nostats',
        '-i', $FilePath,
        '-map', '0:a:0',
        '-vn', '-sn', '-dn',
        '-filter:a', 'astats=metadata=1:reset=0',
        '-f', 'null', '-'
    )
    $rawLog = & $script:FfmpegPath @ffArgs 2>&1
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        return $null
    }
    $logLines = @()
    if ($null -ne $rawLog) {
        $logLines = @($rawLog | ForEach-Object { $_.ToString() })
    }
    return (Get-OverallPeakFromLog -Lines $logLines)
}

function Get-ClippingPredictions {
    param(
        [double]$DbValue,
        $Files
    )

    $predictions = New-Object System.Collections.ArrayList
    foreach ($file in @($Files)) {
        $sourcePeak = Get-SourcePeak -FilePath $file.FullName
        if ($null -eq $sourcePeak) {
            continue
        }
        $peakValue = [double]$sourcePeak
        if ([double]::IsNaN($peakValue)) {
            continue
        }
        if ([double]::IsNegativeInfinity($peakValue)) {
            continue
        }
        if ([double]::IsPositiveInfinity($peakValue)) {
            [void]$predictions.Add([pscustomobject]@{
                File          = $file.RelativePath
                SourcePeak    = $peakValue
                ProjectedPeak = $peakValue
            })
            continue
        }
        $projected = $peakValue + $DbValue
        if ($projected -gt 0.001) {
            [void]$predictions.Add([pscustomobject]@{
                File          = $file.RelativePath
                SourcePeak    = $peakValue
                ProjectedPeak = $projected
            })
        }
    }
    return @($predictions.ToArray())
}

function Invoke-GainBatch {
    param(
        [double]$DbValue,
        [string]$TargetRoot,
        [string]$OutputRoot
    )

    if (-not [System.IO.Directory]::Exists($TargetRoot)) {
        throw (Format-String -Key 'TargetMissing' -Values @($TargetRoot))
    }

    $files = @(Get-TargetAudioFiles -Root $TargetRoot)
    if ($files.Count -eq 0) {
        throw (Format-String -Key 'TargetNoFiles' -Values @($TargetRoot))
    }

    try {
        [void][System.IO.Directory]::CreateDirectory($OutputRoot)
    } catch {
        throw (Format-String -Key 'CreateOutputFailed' -Values @($_.Exception.Message))
    }

    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    $succeeded = 0
    $clippedCount = 0
    $failures = New-Object System.Collections.ArrayList
    $clippedFiles = New-Object System.Collections.ArrayList
    $dbLabel = Format-DbLabel -Value $DbValue
    $dbFilterValue = $DbValue.ToString('R', $script:Invariant)
    $filter = 'volume=' + $dbFilterValue + 'dB:precision=double,astats=metadata=1:reset=0'
    $total = $files.Count
    $index = 0

    foreach ($file in $files) {
        $index++
        Write-Host ("[{0}/{1}] {2} ... " -f $index, $total, $file.RelativePath) -NoNewline
        $tempPath = $null
        try {
            $probe = Get-AudioProbe -FilePath $file.FullName
            $encoderArgs = @(Get-AudioEncoderArgs -Extension $file.Extension -Probe $probe)

            $outPath = [System.IO.Path]::Combine($OutputRoot, $file.RelativePath)
            if ([string]::Equals($outPath, $file.FullName, [System.StringComparison]::OrdinalIgnoreCase)) {
                throw (Get-String -Key 'OutputOverwriteTarget')
            }

            $outDir = [System.IO.Path]::GetDirectoryName($outPath)
            [void][System.IO.Directory]::CreateDirectory($outDir)
            $tempName = '.gain-tmp-' + [Guid]::NewGuid().ToString('N') + $file.Extension
            $tempPath = [System.IO.Path]::Combine($outDir, $tempName)

            $ffArgs = @(
                '-hide_banner', '-nostats', '-y',
                '-i', $file.FullName,
                '-map', '0:a:0',
                '-vn', '-sn', '-dn',
                '-map_metadata', '-1',
                '-filter:a', $filter
            ) + $encoderArgs + @($tempPath)

            $rawLog = & $script:FfmpegPath @ffArgs 2>&1
            $exitCode = $LASTEXITCODE
            $logLines = @()
            if ($null -ne $rawLog) {
                $logLines = @($rawLog | ForEach-Object { $_.ToString() })
            }

            if ($exitCode -ne 0) {
                $detailLines = @($logLines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
                $detail = Get-String -Key 'NoErrorDetail'
                if ($detailLines.Count -gt 0) {
                    $detail = ($detailLines | Select-Object -Last 2) -join ' | '
                }
                throw (Format-String -Key 'FfmpegFailed' -Values @($exitCode, $detail))
            }
            if (-not [System.IO.File]::Exists($tempPath)) {
                throw (Get-String -Key 'NoOutputFile')
            }

            [System.IO.File]::Delete($outPath)
            [System.IO.File]::Move($tempPath, $outPath)
            $tempPath = $null

            $peak = Get-OverallPeakFromLog -Lines $logLines
            $isClipped = ($null -ne $peak) -and (-not [double]::IsNegativeInfinity([double]$peak)) -and ([double]$peak -gt 0.001)
            if ($isClipped) {
                $clippedCount++
                [void]$clippedFiles.Add([pscustomobject]@{
                    File = $file.RelativePath
                    Peak = [double]$peak
                })
                Write-Host (Format-String -Key 'DoneWithClipping' -Values @($dbLabel, (Format-Peak -Peak $peak))) -ForegroundColor Yellow
            } else {
                $peakText = Format-Peak -Peak $peak
                if ($null -eq $peakText) {
                    Write-Host (Format-String -Key 'DoneNoPeak' -Values @($dbLabel)) -ForegroundColor Green
                } else {
                    Write-Host (Format-String -Key 'DoneWithPeak' -Values @($dbLabel, $peakText)) -ForegroundColor Green
                }
            }
            $succeeded++
        } catch {
            if ($null -ne $tempPath -and [System.IO.File]::Exists($tempPath)) {
                try {
                    [System.IO.File]::Delete($tempPath)
                } catch {
                }
            }
            $message = $_.Exception.Message
            Write-Host (Get-String -Key 'FailedLabel') -ForegroundColor Red
            [void]$failures.Add([pscustomobject]@{
                File  = $file.RelativePath
                Error = $message
            })
        }
    }

    $stopwatch.Stop()
    return [pscustomobject]@{
        Db             = $DbValue
        Total          = $total
        Succeeded      = $succeeded
        Failed         = $failures.Count
        Clipped        = $clippedCount
        Failures       = @($failures.ToArray())
        ClippedFiles   = @($clippedFiles.ToArray())
        OutputDir      = $OutputRoot
        ElapsedSeconds = $stopwatch.Elapsed.TotalSeconds
    }
}

function Show-ResultSummary {
    param($Result)

    $dbLabel = Format-DbLabel -Value $Result.Db
    $elapsedText = ([double]$Result.ElapsedSeconds).ToString('0.0', $script:Invariant)
    $summaryColor = 'Green'
    if ($Result.Failed -gt 0) {
        $summaryColor = 'Yellow'
    }

    Write-Host '------------------------------------------------------------' -ForegroundColor DarkGray
    $summary = Format-String -Key 'SummaryLine' -Values @($dbLabel, $Result.Total, $Result.Succeeded, $Result.Failed, $Result.Clipped, $elapsedText)
    Write-Host $summary -ForegroundColor $summaryColor
    Write-Host (Format-String -Key 'OutputFolderSummary' -Values @($Result.OutputDir))

    if ($Result.Clipped -gt 0) {
        Write-Host (Format-String -Key 'ClippedWarning' -Values @($Result.Clipped)) -ForegroundColor Yellow
        foreach ($item in $Result.ClippedFiles) {
            Write-Host (Format-String -Key 'ClippedItem' -Values @($item.File, (Format-Peak -Peak $item.Peak))) -ForegroundColor Yellow
        }
    }
    if ($Result.Failed -gt 0) {
        Write-Host (Get-String -Key 'FailedFilesHeader') -ForegroundColor Red
        foreach ($item in $Result.Failures) {
            Write-Host (Format-String -Key 'FailedItem' -Values @($item.File, $item.Error)) -ForegroundColor Red
        }
    }
}

function Clear-PanelScreen {
    try {
        if (-not [Console]::IsOutputRedirected) {
            Clear-Host
        }
    } catch {
    }
}

function Read-SingleKey {
    param([string]$Prompt = '')

    if (-not [Console]::IsInputRedirected) {
        if ($Prompt -ne '') {
            Write-Host -NoNewline $Prompt -ForegroundColor Cyan
        }
        try {
            $key = [Console]::ReadKey($true)
            return [pscustomobject]@{
                KeyChar     = [char]$key.KeyChar
                FromConsole = $true
            }
        } catch {
        }
    }
    $line = Read-Host -Prompt $Prompt
    if ($null -eq $line) {
        return $null
    }
    $text = $line.Trim()
    if ($text.Length -eq 0) {
        return $null
    }
    return [pscustomobject]@{
        KeyChar     = $text[0]
        FromConsole = $false
    }
}

function Wait-Key {
    Write-Host ''
    $keyInfo = Read-SingleKey -Prompt (Get-String -Key 'WaitKeyPrompt')
    if ($null -ne $keyInfo -and $keyInfo.FromConsole) {
        Write-Host ''
    }
}

function Set-PanelTitle {
    try {
        $Host.UI.RawUI.WindowTitle = Get-String -Key 'WindowTitle'
    } catch {
    }
}

function Switch-Language {
    if ($script:Lang -eq 'zh') {
        $script:Lang = 'en'
    } else {
        $script:Lang = 'zh'
    }
    Set-PanelTitle
}

function Show-Panel {
    Clear-PanelScreen

    $toolsReady = Initialize-AudioTools
    $targetExists = [System.IO.Directory]::Exists($script:TargetPath)
    $files = @()
    $scanError = $null
    if ($targetExists) {
        try {
            $files = @(Get-TargetAudioFiles -Root $script:TargetPath)
        } catch {
            $scanError = $_.Exception.Message
        }
    }
    $outputCount = Get-OutputFileCount -Root $script:OutputPath

    Write-Host ''
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Write-Host (Format-PanelTitle -Title (Get-String -Key 'PanelTitle')) -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Write-Host (Format-String -Key 'TargetLabel' -Values @($script:TargetPath))
    if (-not $targetExists) {
        Write-Host (Get-String -Key 'FolderMissing') -ForegroundColor Red
    } elseif ($null -ne $scanError) {
        Write-Host (Format-String -Key 'FolderScanFailed' -Values @($scanError)) -ForegroundColor Red
    } else {
        Write-Host (Format-String -Key 'AudioFileCount' -Values @($files.Count)) -ForegroundColor DarkGray
    }
    Write-Host (Format-String -Key 'OutputLabel' -Values @($script:OutputPath))
    Write-Host (Format-String -Key 'ExistingFileCount' -Values @($outputCount)) -ForegroundColor DarkGray
    if ($toolsReady) {
        Write-Host (Format-String -Key 'FFmpegReady' -Values @($script:FfmpegPath)) -ForegroundColor Green
    } else {
        Write-Host (Get-String -Key 'FFmpegMissing') -ForegroundColor Red
        Write-Host (Get-String -Key 'FFmpegDownloadHint') -ForegroundColor DarkGray
    }
    Write-Host '------------------------------------------------------------' -ForegroundColor DarkCyan
    Write-Host (Get-String -Key 'MenuGain')
    Write-Host (Get-String -Key 'MenuList')
    Write-Host (Get-String -Key 'MenuOpenOutput')
    Write-Host (Get-String -Key 'MenuLanguage')
    Write-Host (Get-String -Key 'MenuExit')
    Write-Host '------------------------------------------------------------' -ForegroundColor DarkCyan
    Write-Host ''
}

function Invoke-MenuGain {
    if (-not (Initialize-AudioTools)) {
        Write-Host ''
        Write-Host (Get-String -Key 'FFmpegNotInstalled') -ForegroundColor Red
        Wait-Key
        return
    }

    Write-Host ''
    $dbText = Read-Host -Prompt (Get-String -Key 'DbInputPrompt')
    if ($null -eq $dbText -or [string]::IsNullOrWhiteSpace($dbText)) {
        return
    }
    $parsed = Parse-DbInput -Text $dbText
    if (-not $parsed['Ok']) {
        Write-Host (Format-String -Key 'ErrorPrefix' -Values @($parsed['Error'])) -ForegroundColor Red
        Wait-Key
        return
    }

    if ($parsed['Value'] -gt 0 -and [System.IO.Directory]::Exists($script:TargetPath)) {
        $targetFiles = @(Get-TargetAudioFiles -Root $script:TargetPath)
        if ($targetFiles.Count -gt 0) {
            Write-Host ''
            Write-Host (Get-String -Key 'PreflightChecking') -ForegroundColor DarkGray
            $predictions = @(Get-ClippingPredictions -DbValue $parsed['Value'] -Files $targetFiles)
            if ($predictions.Count -gt 0) {
                $previewDbLabel = Format-DbLabel -Value $parsed['Value']
                Write-Host ''
                Write-Host (Format-String -Key 'ClipWarningHeader' -Values @($previewDbLabel, $predictions.Count)) -ForegroundColor Yellow
                $shown = 0
                foreach ($item in $predictions) {
                    if ($shown -ge 10) {
                        break
                    }
                    Write-Host (Format-String -Key 'ClipWarningItem' -Values @($item.File, (Format-Peak -Peak $item.ProjectedPeak))) -ForegroundColor Yellow
                    $shown++
                }
                if ($predictions.Count -gt $shown) {
                    Write-Host (Format-String -Key 'ClipWarningMore' -Values @($predictions.Count - $shown)) -ForegroundColor Yellow
                }
                Write-Host ''
                $continue = Read-Host -Prompt (Get-String -Key 'ClipConfirmContinue')
                $continueText = ''
                if ($null -ne $continue) {
                    $continueText = $continue.Trim()
                }
                if ($continueText -notmatch '^(?i:y|yes)$') {
                    Write-Host (Get-String -Key 'Cancelled') -ForegroundColor Yellow
                    Wait-Key
                    return
                }
            }
        }
    }

    $existingCount = Get-OutputFileCount -Root $script:OutputPath
    if ($existingCount -gt 0) {
        $confirm = Read-Host -Prompt (Format-String -Key 'ConfirmOverwrite' -Values @($existingCount))
        $confirmText = ''
        if ($null -ne $confirm) {
            $confirmText = $confirm.Trim()
        }
        if ($confirmText -notmatch '^(?i:y|yes)$') {
            Write-Host (Get-String -Key 'Cancelled') -ForegroundColor Yellow
            Wait-Key
            return
        }
    }

    Write-Host ''
    Write-Host (Format-String -Key 'StartProcessing' -Values @((Format-DbLabel -Value $parsed['Value']))) -ForegroundColor Cyan
    Write-Host ''
    try {
        $result = Invoke-GainBatch -DbValue $parsed['Value'] -TargetRoot $script:TargetPath -OutputRoot $script:OutputPath
    } catch {
        Write-Host ''
        Write-Host (Format-String -Key 'ErrorPrefix' -Values @($_.Exception.Message)) -ForegroundColor Red
        Wait-Key
        return
    }
    Show-ResultSummary -Result $result
    Wait-Key
}

function Invoke-MenuList {
    Write-Host ''
    if (-not [System.IO.Directory]::Exists($script:TargetPath)) {
        Write-Host (Format-String -Key 'TargetMissingError' -Values @($script:TargetPath)) -ForegroundColor Red
        Wait-Key
        return
    }
    try {
        $files = @(Get-TargetAudioFiles -Root $script:TargetPath)
    } catch {
        Write-Host (Format-String -Key 'ScanFailedError' -Values @($_.Exception.Message)) -ForegroundColor Red
        Wait-Key
        return
    }
    if ($files.Count -eq 0) {
        Write-Host (Get-String -Key 'NoSupportedFiles') -ForegroundColor Yellow
        Write-Host (Get-String -Key 'SupportedFormats')
        Wait-Key
        return
    }

    $totalBytes = [long]0
    foreach ($file in $files) {
        try {
            $totalBytes += (New-Object System.IO.FileInfo -ArgumentList $file.FullName).Length
        } catch {
        }
    }

    Write-Host (Format-String -Key 'ListHeader' -Values @($files.Count, (Format-FileSize -Bytes $totalBytes))) -ForegroundColor Cyan
    Write-Host ''
    foreach ($file in $files) {
        $sizeText = '?'
        try {
            $sizeText = Format-FileSize -Bytes (New-Object System.IO.FileInfo -ArgumentList $file.FullName).Length
        } catch {
        }
        Write-Host ('  {0,10}  {1}' -f $sizeText, $file.RelativePath)
    }
    Write-Host ''
    Wait-Key
}

function Invoke-MenuOpenOutput {
    try {
        [void][System.IO.Directory]::CreateDirectory($script:OutputPath)
        Start-Process -FilePath $script:OutputPath
    } catch {
        Write-Host ''
        Write-Host (Format-String -Key 'OpenOutputFailed' -Values @($_.Exception.Message)) -ForegroundColor Red
        Wait-Key
    }
}

try {
    Initialize-WorkFolders
} catch {
    Write-Host (Format-String -Key 'ErrorPrefix' -Values @($_.Exception.Message)) -ForegroundColor Red
}

if ($script:DbWasProvided) {
    if (-not (Test-DbValue -Value $Db)) {
        Write-Host (Get-String -Key 'CliInvalidDb') -ForegroundColor Red
        exit 2
    }
    if (-not (Initialize-AudioTools)) {
        Write-Host (Get-String -Key 'CliFfmpegMissing') -ForegroundColor Red
        exit 2
    }

    Write-Host (Format-String -Key 'CliHeader' -Values @((Format-DbLabel -Value $Db))) -ForegroundColor Cyan
    Write-Host (Format-String -Key 'CliTarget' -Values @($script:TargetPath))
    Write-Host (Format-String -Key 'CliOutput' -Values @($script:OutputPath))
    Write-Host ''
    try {
        $result = Invoke-GainBatch -DbValue $Db -TargetRoot $script:TargetPath -OutputRoot $script:OutputPath
    } catch {
        Write-Host (Format-String -Key 'ErrorPrefix' -Values @($_.Exception.Message)) -ForegroundColor Red
        exit 1
    }
    Write-Host ''
    Show-ResultSummary -Result $result
    if ($result.Failed -gt 0) {
        exit 1
    }
    exit 0
}

Set-PanelTitle

while ($true) {
    Show-Panel
    $keyInfo = Read-SingleKey -Prompt (Get-String -Key 'MenuPrompt')
    if ($null -eq $keyInfo) {
        break
    }
    $choiceChar = [char]$keyInfo.KeyChar
    if ([int]$choiceChar -eq 0) {
        continue
    }
    if ($keyInfo.FromConsole) {
        Write-Host $choiceChar
    }
    $choice = [string]$choiceChar
    if ($choice -eq '1') {
        Invoke-MenuGain
    } elseif ($choice -eq '2') {
        Invoke-MenuList
    } elseif ($choice -eq '3') {
        Invoke-MenuOpenOutput
    } elseif ($choice -eq '4') {
        Switch-Language
    } elseif ($choice -eq '0' -or $choice -eq 'q' -or $choice -eq 'Q') {
        break
    } else {
        Write-Host (Get-String -Key 'InvalidOption') -ForegroundColor Yellow
        Start-Sleep -Milliseconds 900
    }
}
exit 0

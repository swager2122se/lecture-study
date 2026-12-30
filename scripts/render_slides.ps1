# Renders each page of a PDF to slide-001.png, slide-002.png, ... with the PDF
# renderer built into Windows 10/11. Run with Windows PowerShell 5.1.
param(
    [Parameter(Mandatory = $true)][string]$Pdf,
    [Parameter(Mandatory = $true)][string]$OutDir,
    [int]$Width = 1100
)
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
$null = [Windows.Data.Pdf.PdfDocument, Windows.Data.Pdf, ContentType = WindowsRuntime]
$null = [Windows.Storage.Streams.InMemoryRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime]

$methods = [System.WindowsRuntimeSystemExtensions].GetMethods() |
    Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
$asTaskOp = $methods | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
$asTaskAction = $methods | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' } | Select-Object -First 1

function Wait-WinRtOperation($Operation, [Type]$ResultType) {
    $task = $asTaskOp.MakeGenericMethod($ResultType).Invoke($null, @($Operation))
    $task.Wait()
    $task.Result
}

$pdfPath = (Resolve-Path -LiteralPath $Pdf).ProviderPath
$null = New-Item -ItemType Directory -Force -Path $OutDir
$outPath = (Resolve-Path -LiteralPath $OutDir).ProviderPath

$file = Wait-WinRtOperation ([Windows.Storage.StorageFile]::GetFileFromPathAsync($pdfPath)) ([Windows.Storage.StorageFile])
$doc = Wait-WinRtOperation ([Windows.Data.Pdf.PdfDocument]::LoadFromFileAsync($file)) ([Windows.Data.Pdf.PdfDocument])

for ($i = 0; $i -lt $doc.PageCount; $i++) {
    $page = $doc.GetPage($i)
    $stream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
    $options = New-Object Windows.Data.Pdf.PdfPageRenderOptions
    $options.DestinationWidth = $Width
    $asTaskAction.Invoke($null, @($page.RenderToStreamAsync($stream, $options))).Wait()
    $source = [System.IO.WindowsRuntimeStreamExtensions]::AsStreamForRead($stream.GetInputStreamAt(0))
    $target = [System.IO.File]::Create((Join-Path $outPath ('slide-{0:D3}.png' -f ($i + 1))))
    try { $source.CopyTo($target) } finally { $target.Dispose(); $source.Dispose(); $stream.Dispose(); $page.Dispose() }
}
"Rendered $($doc.PageCount) slides to $outPath"

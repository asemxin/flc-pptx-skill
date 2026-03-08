param(
    [Parameter(Mandatory=$true)][string]$SourcePptx,
    [Parameter(Mandatory=$true)][string]$OutputPptx,
    [Parameter(Mandatory=$true)][string]$XmlRelativePath,
    [Parameter(Mandatory=$true)][string]$ReplacementJson
)

function Get-ReplacementMap {
    param([string]$InputText)
    try {
        $obj = ConvertFrom-Json $InputText -ErrorAction Stop
        $map = @{}
        foreach($prop in $obj.PSObject.Properties) { $map[$prop.Name] = [string]$prop.Value }
        return $map
    } catch {
        $map = @{}
        foreach($pair in ($InputText -split ';')) {
            if([string]::IsNullOrWhiteSpace($pair)) { continue }
            $parts = $pair -split '=', 2
            if($parts.Count -eq 2) { $map[$parts[0].Trim()] = $parts[1] }
        }
        return $map
    }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$tmp = Join-Path $env:TEMP ('ppt_skill_patch_' + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
Copy-Item $SourcePptx $OutputPptx -Force
[System.IO.Compression.ZipFile]::ExtractToDirectory($OutputPptx, $tmp)

$fullPath = Join-Path $tmp $XmlRelativePath
[xml]$xml = Get-Content -LiteralPath $fullPath -Raw -Encoding UTF8
$ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns.AddNamespace('a','http://schemas.openxmlformats.org/drawingml/2006/main')
$nodes = @($xml.SelectNodes('//a:t',$ns))
$map = Get-ReplacementMap -InputText $ReplacementJson
foreach($key in $map.Keys) {
    $idx = [int]$key
    if($idx -lt $nodes.Count) { $nodes[$idx].InnerText = [string]$map[$key] }
}
$xml.Save($fullPath)

Remove-Item $OutputPptx -Force
[System.IO.Compression.ZipFile]::CreateFromDirectory($tmp, $OutputPptx)
Remove-Item $tmp -Recurse -Force
Write-Output $OutputPptx

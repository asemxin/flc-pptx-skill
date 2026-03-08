param(
    [Parameter(Mandatory=$true)][string]$PptxPath,
    [string[]]$SlideXmls
)

Add-Type -AssemblyName System.IO.Compression.FileSystem
$tmp = Join-Path $env:TEMP ('ppt_skill_scan_' + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $tmp | Out-Null
[System.IO.Compression.ZipFile]::ExtractToDirectory($PptxPath, $tmp)

function Get-SlideTexts {
    param([string]$Path)
    [xml]$xml = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    $ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
    $ns.AddNamespace('a','http://schemas.openxmlformats.org/drawingml/2006/main')
    @($xml.SelectNodes('//a:t',$ns) | ForEach-Object { $_.InnerText })
}

[xml]$pres = Get-Content -LiteralPath (Join-Path $tmp 'ppt\presentation.xml') -Raw -Encoding UTF8
$nsp = New-Object System.Xml.XmlNamespaceManager($pres.NameTable)
$nsp.AddNamespace('p','http://schemas.openxmlformats.org/presentationml/2006/main')
[xml]$rels = Get-Content -LiteralPath (Join-Path $tmp 'ppt\_rels\presentation.xml.rels') -Raw -Encoding UTF8
$nsr = New-Object System.Xml.XmlNamespaceManager($rels.NameTable)
$nsr.AddNamespace('r','http://schemas.openxmlformats.org/package/2006/relationships')
$targetById = @{}
foreach($rel in $rels.SelectNodes('//r:Relationship',$nsr)) { $targetById[$rel.Id] = $rel.Target }

$i = 1
foreach($sldId in $pres.SelectNodes('//p:sldId',$nsp)) {
    $rid = $sldId.GetAttribute('id','http://schemas.openxmlformats.org/officeDocument/2006/relationships')
    $target = $targetById[$rid]
    $xmlName = Split-Path $target -Leaf
    if($SlideXmls -and ($SlideXmls -notcontains $xmlName)) { $i++; continue }
    "--- page $i : $xmlName ---"
    Get-SlideTexts (Join-Path $tmp ('ppt\' + $target.Replace('/','\'))) | Where-Object { $_ -ne '' }
    $i++
}

Remove-Item $tmp -Recurse -Force

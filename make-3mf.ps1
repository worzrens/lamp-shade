# Builds lamp-shade.3mf: an OrcaSlicer project with the parts grouped on three plates.
# Printer, process and filament settings are copied from your OrcaSlicer presets.
param(
    [string]$Printer  = 'Bambu Lab P1S',
    [string]$Process  = '0.20mm Standard',
    [string]$Filament = 'Monofilament PLA Basic @Bambu Lab P1S 0.4 nozzle',
    [string]$OpenScad = 'C:\Program Files\OpenSCAD\openscad.com',
    [switch]$SkipRender
)
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem, System.Web.Extensions

$bed = 256.0                       # P1S plate size
$stride = $bed * 1.2               # OrcaSlicer spacing between plates

# per-part print settings
$frame = @{ wall_loops = '4'; enable_support = '0' }
$solid = @{ sparse_infill_density = '100%'; sparse_infill_pattern = 'zig-zag'; enable_support = '0' }
$tall  = $solid + @{ brim_type = 'outer_only'; brim_width = '5' }

# plate titles; every item has its part, name, centre on the plate and turn
$plates = 'Frame (dark)', 'Posts (dark)', 'Lattice (light)'
$layout = @(
    @{ plate = 0; part = 'base'; name = 'Base';     x = 128; y = 71;  set = $frame }
    @{ plate = 0; part = 'ring'; name = 'Top ring'; x = 128; y = 185; set = $frame }
    foreach ($i in 0..5) {
        @{ plate = 1; part = 'post'; name = "Post $($i + 1)"; set = $tall
           x = 98 + 30 * ($i % 3); y = 108 + 40 * [Math]::Floor($i / 3) }
    }
    foreach ($i in 0..3) {
        @{ plate = 2; part = 'panel'; name = "Panel $($i + 1)"; x = 43.25 + 56.5 * $i; y = 182; set = $solid }
    }
    @{ plate = 2; part = 'panel'; name = 'Panel 5'; x = 88;  y = 89; turn = $true; set = $solid }
    @{ plate = 2; part = 'panel'; name = 'Panel 6'; x = 88;  y = 33; turn = $true; set = $solid }
    @{ plate = 2; part = 'top';   name = 'Top lattice'; x = 200; y = 62; set = $solid }
)

# ------------------------------------------------------------------ meshes
if (-not $SkipRender) {
    New-Item -ItemType Directory -Force "$PSScriptRoot\stl" | Out-Null
    foreach ($p in 'base', 'post', 'panel', 'ring', 'top') {
        Write-Host "rendering $p"
        $a = "-o `"$PSScriptRoot\stl\$p.stl`" -D `"part=\`"$p\`"`" `"$PSScriptRoot\lamp-shade.scad`""
        $run = Start-Process $OpenScad -ArgumentList $a -Wait -PassThru -NoNewWindow `
                   -RedirectStandardError "$env:TEMP\openscad.log"
        if ($run.ExitCode -ne 0) { throw (Get-Content "$env:TEMP\openscad.log" -Raw) }
    }
}

# reads an ASCII STL, merges shared vertices and centres it on the origin
function Read-Mesh($path) {
    $index = @{}
    $verts = New-Object Collections.Generic.List[double[]]
    $ids = New-Object Collections.Generic.List[int]
    foreach ($line in [IO.File]::ReadLines($path)) {
        $t = $line.Trim()
        if (-not $t.StartsWith('vertex')) { continue }
        if (-not $index.ContainsKey($t)) {
            $f = $t.Split(' ')
            $index[$t] = $verts.Count
            $verts.Add([double[]]($f[1..3] | ForEach-Object { [double]::Parse($_, $inv) }))
        }
        $ids.Add($index[$t])
    }
    $min = 0..2 | ForEach-Object { $k = $_; ($verts | ForEach-Object { $_[$k] } | Measure-Object -Minimum).Minimum }
    $max = 0..2 | ForEach-Object { $k = $_; ($verts | ForEach-Object { $_[$k] } | Measure-Object -Maximum).Maximum }

    $x = New-Object Text.StringBuilder
    [void]$x.Append('<mesh><vertices>')
    foreach ($v in $verts) {
        $c = 0..2 | ForEach-Object { ($v[$_] - ($min[$_] + $max[$_]) / 2).ToString('0.#####', $inv) }
        [void]$x.Append("<vertex x=`"$($c[0])`" y=`"$($c[1])`" z=`"$($c[2])`"/>")
    }
    [void]$x.Append('</vertices><triangles>')
    for ($i = 0; $i -lt $ids.Count; $i += 3) {
        [void]$x.Append("<triangle v1=`"$($ids[$i])`" v2=`"$($ids[$i+1])`" v3=`"$($ids[$i+2])`"/>")
    }
    [void]$x.Append('</triangles></mesh>')
    @{ xml = $x.ToString(); height = $max[2] - $min[2] }
}

# ------------------------------------------------------------------ presets
$json = New-Object Web.Script.Serialization.JavaScriptSerializer
$json.MaxJsonLength = [int]::MaxValue
$orca = "$env:APPDATA\OrcaSlicer"

# finds a preset by name and applies it on top of everything it inherits from
function Get-Preset($kind, $name) {
    $file = Get-ChildItem "$orca\user\*\$kind", "$orca\system\BBL\$kind", "$orca\system\OrcaFilamentLibrary\$kind" `
                -Recurse -Filter "$name.json" -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $file) { throw "OrcaSlicer $kind preset not found: $name" }
    $data = $json.DeserializeObject([IO.File]::ReadAllText($file.FullName))
    $all = @{}
    if ($data['inherits']) { $all = Get-Preset $kind $data['inherits'] }
    foreach ($k in $data.Keys) { $all[$k] = $data[$k] }
    $all
}

$config = @{}
foreach ($preset in (Get-Preset machine $Printer), (Get-Preset process $Process), (Get-Preset filament $Filament)) {
    foreach ($k in $preset.Keys) { $config[$k] = $preset[$k] }
}
foreach ($k in 'type', 'inherits', 'instantiation', 'setting_id', 'compatible_printers',
               'compatible_printers_condition', 'compatible_prints', 'compatible_prints_condition') {
    $config.Remove($k)
}
$config['name'] = 'project_settings'
$config['from'] = 'project'
$config['version'] = '2.3.0.0'
$config['printer_settings_id'] = $Printer
$config['print_settings_id'] = $Process
$config['filament_settings_id'] = @($Filament)
$config['filament_colour'] = @('#FFFFFF')
$config['curr_bed_type'] = 'High Temp Plate'

# ------------------------------------------------------------------ project
$cols = 2                                   # OrcaSlicer grid for 3 plates
$mesh = @{}
$objects = ''; $items = ''; $settings = ''
$members = @('') * $plates.Count
for ($i = 0; $i -lt $layout.Count; $i++) {
    $it = $layout[$i]; $id = $i + 1
    if (-not $mesh[$it.part]) { $mesh[$it.part] = Read-Mesh "$PSScriptRoot\stl\$($it.part).stl" }
    $m = $mesh[$it.part]

    $px = ($it.x + ($it.plate % $cols) * $stride).ToString($inv)
    $py = ($it.y - [Math]::Floor($it.plate / $cols) * $stride).ToString($inv)
    $pz = ($m.height / 2).ToString($inv)
    $rot = if ($it.turn) { '0 1 0 -1 0 0 0 0 1' } else { '1 0 0 0 1 0 0 0 1' }

    $objects += "<object id=`"$id`" type=`"model`">$($m.xml)</object>"
    $items += "<item objectid=`"$id`" transform=`"$rot $px $py $pz`" printable=`"1`"/>"

    $settings += "<object id=`"$id`"><metadata key=`"name`" value=`"$($it.name)`"/>" +
                 "<metadata key=`"extruder`" value=`"1`"/>"
    foreach ($k in $it.set.Keys) { $settings += "<metadata key=`"$k`" value=`"$($it.set[$k])`"/>" }
    $settings += "<part id=`"$id`" subtype=`"normal_part`"><metadata key=`"name`" value=`"$($it.name)`"/></part></object>"

    $members[$it.plate] += "<model_instance><metadata key=`"object_id`" value=`"$id`"/>" +
                 "<metadata key=`"instance_id`" value=`"0`"/>" +
                 "<metadata key=`"identify_id`" value=`"$(100 + $id)`"/></model_instance>"
}
$plateXml = ''
for ($p = 0; $p -lt $plates.Count; $p++) {
    $plateXml += "<plate><metadata key=`"plater_id`" value=`"$($p + 1)`"/>" +
                 "<metadata key=`"plater_name`" value=`"$($plates[$p])`"/>" +
                 "<metadata key=`"locked`" value=`"false`"/>$($members[$p])</plate>"
}

$head = '<?xml version="1.0" encoding="UTF-8"?>'
$files = [ordered]@{
    '[Content_Types].xml' = "$head<Types xmlns=`"http://schemas.openxmlformats.org/package/2006/content-types`">" +
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>' +
        '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/></Types>'
    '_rels/.rels' = "$head<Relationships xmlns=`"http://schemas.openxmlformats.org/package/2006/relationships`">" +
        '<Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/></Relationships>'
    '3D/3dmodel.model' = "$head<model unit=`"millimeter`" xmlns=`"http://schemas.microsoft.com/3dmanufacturing/core/2015/02`">" +
        '<metadata name="Application">BambuStudio-2.3.0.0</metadata>' +
        '<metadata name="BambuStudio:3mfVersion">1</metadata>' +
        "<resources>$objects</resources><build>$items</build></model>"
    'Metadata/model_settings.config' = "$head<config>$settings$plateXml</config>"
    'Metadata/project_settings.config' = $json.Serialize($config)
}

$out = "$PSScriptRoot\lamp-shade.3mf"
if (Test-Path $out) { Remove-Item $out }
$zip = [IO.Compression.ZipFile]::Open($out, 'Create')
try {
    foreach ($name in $files.Keys) {
        $w = New-Object IO.StreamWriter($zip.CreateEntry($name).Open(), (New-Object Text.UTF8Encoding($false)))
        $w.Write($files[$name]); $w.Dispose()
    }
} finally { $zip.Dispose() }
Write-Host "wrote $out"

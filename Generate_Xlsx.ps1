$ErrorActionPreference='Stop'
$root='C:\Users\cobregon\source\Development\SEHD\SEHD V1.0\Dev'
$out=Join-Path $root 'AppDirectory_Assessment'
Add-Type -AssemblyName System.IO.Compression.FileSystem

function EscapeXml([string]$value){ if($null -eq $value){return ''}; return [Security.SecurityElement]::Escape($value) }
function New-Xlsx([string]$path,[string]$sheetName,[object[][]]$rows){
    $rowsXml=New-Object System.Collections.Generic.List[string]
    for($r=0;$r -lt $rows.Count;$r++){
        $cells=New-Object System.Collections.Generic.List[string]
        for($c=0;$c -lt $rows[$r].Count;$c++){
            $col='A'; if($c -eq 1){$col='B'} elseif($c -eq 2){$col='C'} elseif($c -eq 3){$col='D'} elseif($c -eq 4){$col='E'} elseif($c -eq 5){$col='F'} elseif($c -eq 6){$col='G'} elseif($c -eq 7){$col='H'} elseif($c -eq 8){$col='I'} elseif($c -gt 8){$col=[char](65+$c)}
            $text=EscapeXml([string]$rows[$r][$c])
            $cells.Add('<c r="'+$col+($r+1)+'" t="inlineStr"><is><t>'+[string]$text+'</t></is></c>')|Out-Null
        }
        $rowsXml.Add('<row r="'+($r+1)+'">'+($cells -join '')+'</row>')|Out-Null
    }
    $sheet='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>'+($rowsXml -join '')+'</sheetData></worksheet>'
    $workbook='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="'+(EscapeXml $sheetName)+'" sheetId="1" r:id="rId1"/></sheets></workbook>'
    $rels='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>'
    $rootrels='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'
    $types='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/></Types>'
    $styles='<?xml version="1.0" encoding="UTF-8" standalone="yes"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><fonts count="1"><font/></fonts><fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills><borders count="1"><border/></borders><cellStyleXfs count="1"><xf/></cellStyleXfs><cellXfs count="1"><xf xfId="0"/></cellXfs></styleSheet>'
    if(Test-Path $path){Remove-Item $path -Force}
    $fs=[IO.File]::Open($path,[IO.FileMode]::Create,[IO.FileAccess]::Write,[IO.FileShare]::None)
    $archive=[IO.Compression.ZipArchive]::new($fs,[IO.Compression.ZipArchiveMode]::Create,$false)
    $parts=@{'[Content_Types].xml'= $types;'_rels/.rels'= $rootrels;'xl/workbook.xml'= $workbook;'xl/_rels/workbook.xml.rels'= $rels;'xl/worksheets/sheet1.xml'= $sheet;'xl/styles.xml'= $styles}
    foreach($name in $parts.Keys){$entry=$archive.CreateEntry($name);$writer=[IO.StreamWriter]::new($entry.Open(),[Text.UTF8Encoding]::new($false));$writer.Write([string]$parts[$name]);$writer.Dispose()}
    $archive.Dispose();$fs.Dispose()
}

# 04 UI inventory
$rows=@([object[]]@('Module','View','Control','Name or ID','Line','Source'))
$views=Get-ChildItem (Join-Path $root 'SEHD/Views') -Filter '*.cshtml' -Recurse | Where-Object {$_.FullName -notmatch '\\bin\\|\\obj\\'}
foreach($v in $views){
    $relative=$v.FullName.Substring($root.Length+1).Replace('\','/')
    $parts=$relative -split '/';$module=if($parts.Count -ge 3){$parts[1]}else{'Root'}
    $lines=Get-Content $v.FullName
    for($i=0;$i -lt $lines.Count;$i++){ $line=$lines[$i]; if($line -match '<(input|select|textarea|button)\b'){$control=$Matches[1].ToLower();$name='';if($line -match '(?:name|id)\s*=\s*["\x27]([^"\x27]+)'){$name=$Matches[1]};$rows+=,[object[]]@($module,$relative,$control,$name,($i+1),'Razor source')}; if($line -match '<(a|form)\b[^>]*(?:asp-action|href|onclick)'){$rows+=,[object[]]@($module,$relative,$Matches[1].ToLower(),'navigation/action',($i+1),'Razor source')} }
}
New-Xlsx (Join-Path $out '04_Complete_UI_Field_Inventory.xlsx') 'UI Fields' $rows

# 05 mapping
$rows=@([object[]]@('UI module','UI view/script','Frontend property hint','Controller','Action/API','DTO hint','Validation/source','Notes'))
$rows+=,[object[]]@('CaseImport','CaseImport.cshtml; caseImport.js','Case import rows','CaseImportController','Validate/Apply/Get Logs/Get Log Details','CaseImportHelperModel; CaseImportApplyRequestDTO; CaseImportLogSummaryDTO','Server + Excel','Consolidated UI')
$rows+=,[object[]]@('CaseWithdrawal','WithdrawCase.cshtml; bulk JS','Withdrawal rows','CaseWithdrawalController','Validate/Apply/Manual/History','Withdrawal helper/DTO','Server + Excel','Preserve statuses')
$rows+=,[object[]]@('Case Registration','NewCase.cshtml; casedetails.js','Case/schedule/extension/note/access','CaseRegistrationProcessController','NewCase; save schedule/extension/access','Case master/helper DTO','Client/server','Dynamic tabs')
$rows+=,[object[]]@('Conference','Conference views; JS','Conference/participant/attachment','ConferenceController','Add/edit/delete/calendar/conflict','Conference helper DTO','Business-date/conflict','Calendar integration')
$rows+=,[object[]]@('Dashboard','Dashboard views; drafts JS','Dashboard/filter/work-product','DashboardController','Dashboard/file/draft actions','Dashboard DTO','Role/case access','Server filters')
$rows+=,[object[]]@('Operations','Operations views','Notice/attachment/email','OperationsController','Send/preview/attachments/history','Notice/helper DTO','Template/recipient','PDF/email')
$rows+=,[object[]]@('Reports','Report/Reports views','Date/status/IHO/district','ReportController','Report/export actions','Report DTO','Server query','Stored procedures')
$rows+=,[object[]]@('Admin','Admin views','User/resource/template','AdminController','User/resource/template actions','User/role/template DTO','Role authorization','DB menu')
$rows+=,[object[]]@('Manage','Manage views','Counsel/IHO/settlement/district/holiday','ManageController','CRUD/reassignment','Manage helper DTO','Role/business dates','Calendar resolution')
New-Xlsx (Join-Path $out '05_UI_To_Backend_Field_Mapping.xlsx') 'UI to Backend' $rows

# 06 mapping
$rows=@([object[]]@('Entity','Property','Table','Column','Type hint','Required','Backend','Behavior','Audit'))
foreach($f in Get-ChildItem (Join-Path $root 'SEHD.Entities/Configuration') -Filter '*Configuration.cs'){
    $text=Get-Content $f.FullName -Raw;$entity='';if($text -match 'IEntityTypeConfiguration<(?<e>[A-Za-z0-9_]+)>'){$entity=$Matches['e']};$table='Unknown';if($text -match 'builder\.ToTable\("(?<t>[^"]+)"'){$table=$Matches['t']}
    foreach($pm in [regex]::Matches($text,'builder\.Property\(e\s*=>\s*e\.([A-Za-z0-9_]+)\)')){$prop=$pm.Groups[1].Value;$tail=$text.Substring($pm.Index);$block='';if($tail -match '(?s)^.*?;'){$block=$Matches[0]};$column=$prop;if($block -match 'HasColumnName\("([^"]+)"\)'){$column=$Matches[1]};$type='Live catalog unverified';if($block -match 'HasMaxLength\((\d+)\)'){$type='nvarchar('+${Matches}[1]+')'};if($block -match 'HasColumnType\("([^"]+)"\)'){$type=$Matches[1]};$required='Unknown/nullable';if($block -match 'IsRequired'){$required='Yes'};$audit='No explicit field audit';if($entity -match 'CaseEvent|Evt'){$audit='SEHD_CASE_EVENT'}elseif($prop -eq 'DetailedChanges'){$audit='Import audit detail'};$rows+=,[object[]]@($entity,$prop,$table,$column,$type,$required,'SEHD.Services / EF','EF CRUD; verify live',$audit)}
}
New-Xlsx (Join-Path $out '06_Backend_To_Database_Mapping.xlsx') 'Backend to DB' $rows
Write-Output 'XLSX generation complete'

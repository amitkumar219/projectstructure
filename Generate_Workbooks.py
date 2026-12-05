import re
from pathlib import Path
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment

root=Path(r'C:\Users\cobregon\source\Development\SEHD\SEHD V1.0\Dev')
out=root/'AppDirectory_Assessment'
views=[p for p in (root/'SEHD'/'Views').rglob('*.cshtml') if 'bin' not in p.parts and 'obj' not in p.parts]
header_fill=PatternFill('solid', fgColor='1F4E78')

wb=Workbook(); ws=wb.active; ws.title='UI Fields'
headers=['Module','View','Control','HTML name/id','Label hint','Line','Data source / notes','Source']
ws.append(headers)
for c in ws[1]: c.font=Font(bold=True,color='FFFFFF'); c.fill=header_fill; c.alignment=Alignment(wrap_text=True)
for p in sorted(views):
    rel=p.relative_to(root).as_posix()
    parts=p.relative_to(root/'SEHD'/'Views').parts
    module=parts[0] if len(parts)>1 else 'Root'
    text=p.read_text(encoding='utf-8', errors='replace')
    for i,line in enumerate(text.splitlines(),1):
        m=re.search(r'<(input|select|textarea|button)\b',line,re.I)
        if m:
            tag=m.group(1)
            name=re.search(r'(?:name|id)\s*=\s*["\']([^"\']+)',line,re.I)
            ph=re.search(r'(?:placeholder|aria-label|title)\s*=\s*["\']([^"\']+)',line,re.I)
            label=ph.group(1) if ph else (name.group(1) if name else '')
            ws.append([module,rel,tag.lower(),name.group(1) if name else '',label,i,'HTML/Razor control; inspect surrounding binding','Code'])
        if re.search(r'<(a|form)\b[^>]*(?:asp-action|href|onclick)',line,re.I):
            hint=re.sub(r'<[^>]+>',' ',line).strip()[:120]
            ws.append([module,rel,'action/navigation','',hint,i,'Controller/view action or navigation','Code'])
for col,width in enumerate([18,55,18,32,40,8,50,12],1): ws.column_dimensions[chr(64+col)].width=width
ws.freeze_panes='A2'; ws.auto_filter.ref=ws.dimensions
wb.save(out/'04_Complete_UI_Field_Inventory.xlsx')

wb=Workbook(); ws=wb.active; ws.title='UI to Backend'
headers=['UI module','UI view/script','Frontend property hint','Controller','Action/API','Request/response DTO hint','Validation/source','Notes']
ws.append(headers)
for c in ws[1]: c.font=Font(bold=True,color='FFFFFF'); c.fill=header_fill
mapping=[
('CaseImport','CaseImport/CaseImport.cshtml; CaseImport/caseImport.js','Parsed/existing/import row properties','CaseImportController','ValidateCaseImports; ApplyCaseImports; GetCaseImportLogs; GetCaseImportLogDetails','CaseImportHelperModel; CaseImportApplyRequestDTO; CaseImportLogSummaryDTO','Server validation plus Excel parsing','UI remains summary-only'),
('CaseWithdrawal','CaseWithdrawal/WithdrawCase.cshtml; caseWithdrawalBulkUpload.js','Withdrawal row/file properties','CaseWithdrawalController','ValidateWithdrawals; ApplyWithdrawals; ApplyManualWithdrawals; GetWithdrawalHistory','CaseWithdrawalHelperModel / withdrawal DTOs','Server and Excel validation','Preserve bulk row status'),
('CaseRegistration','CaseRegistrationProcess/NewCase.cshtml; casedetails.js','Case master, schedule, extension, note, permission','CaseRegistrationProcessController','NewCase; SaveCaseSchedule; SaveCaseExtension; SaveCaseAccessPermission','CaseMasterDTO / helper models','Type-specific client/server validation','Dynamic partial fields'),
('Conference','Conference/AddConference.cshtml; conference JS','Conference, participant, attachment, outcome','ConferenceController','Add/edit/delete/calendar/conflict/actions','ConferenceHelperModel','Business-date and conflict validation','Timezone/holiday rules'),
('Dashboard','Dashboard/*.cshtml; draftsworkproduct.js','Dashboard filter/work-product/draft fields','DashboardController','Dashboard views; file/draft actions','Dashboard/work-product DTOs','Role and case access','Server-side data filters'),
('Operations','Operations/*.cshtml','Notice/attachment/email fields','OperationsController','Send/preview/attach/history actions','Notice/helper DTOs','Template and recipient validation','PDF/email integration'),
('Reports','Report/*.cshtml; Reports/*.cshtml','Report date/status/IHO/district filters','ReportController','Report views/export actions','Report helper/DTO models','Server-side query validation','Stored procedures/EF'),
('Admin','Admin/*.cshtml','User/resource/template fields','AdminController','User/resource/template actions','User/role/template DTOs','Role resource authorization','Database-driven menu'),
('Manage','Manage/*.cshtml','Counsel/IHO/settlement/district/holiday fields','ManageController','Manage CRUD and reassignment actions','Manage helper models','Role and business-date validation','Calendar block resolution')]
for row in mapping: ws.append(row)
for col,width in enumerate([18,38,30,30,55,45,38,45],1): ws.column_dimensions[chr(64+col)].width=width
ws.freeze_panes='A2'; ws.auto_filter.ref=ws.dimensions
wb.save(out/'05_UI_To_Backend_Field_Mapping.xlsx')

wb=Workbook(); ws=wb.active; ws.title='Backend to DB'
headers=['Entity/model','EF property','Table','Column','Data type hint','Nullability hint','Backend class/service','Insert/Update/Select behavior','Audit/history']
ws.append(headers)
for c in ws[1]: c.font=Font(bold=True,color='FFFFFF'); c.fill=header_fill
configs=sorted((root/'SEHD.Entities'/'Configuration').glob('*Configuration.cs'))
for cp in configs:
    text=cp.read_text(encoding='utf-8', errors='replace')
    m=re.search(r'class\s+(\w+)Configuration\s*:\s*IEntityTypeConfiguration<(\w+)>',text)
    if not m: continue
    entity=m.group(2)
    tm=re.search(r'builder\.ToTable\("([^"]+)"',text); table=tm.group(1) if tm else 'Unknown'
    props=re.findall(r'builder\.Property\(e\s*=>\s*e\.([A-Za-z0-9_]+)\)\s*(.*?);',text,re.S)
    for prop,body in props:
        cm=re.search(r'HasColumnName\("([^"]+)"\)',body); col=cm.group(1) if cm else prop
        dtype='Unverified/live catalog needed'
        lm=re.search(r'HasMaxLength\((\d+)\)',body)
        if lm: dtype='nvarchar('+lm.group(1)+')'
        ct=re.search(r'HasColumnType\("([^"]+)"\)',body)
        if ct: dtype=ct.group(1)
        if 'ValueGeneratedOnAdd' in body: dtype='identity / '+dtype
        nullable='No' if '.IsRequired()' in body else 'Unknown/nullable'
        audit='SEHD_CASE_EVENT' if 'SehdCaseEvent' in entity or prop.startswith('Evt') else ('Import audit detail' if 'DetailedChanges' in prop else 'No explicit history metadata identified')
        ws.append([entity,prop,table,col,dtype,nullable,'SEHD.Services / OathSehdDBContext','EF insert/update/select; live behavior requires SQL verification',audit])
for col,width in enumerate([28,28,32,32,24,20,34,45,30],1): ws.column_dimensions[chr(64+col)].width=width
ws.freeze_panes='A2'; ws.auto_filter.ref=ws.dimensions
wb.save(out/'06_Backend_To_Database_Mapping.xlsx')

print('Generated:')
print(out/'04_Complete_UI_Field_Inventory.xlsx')
print(out/'05_UI_To_Backend_Field_Mapping.xlsx')
print(out/'06_Backend_To_Database_Mapping.xlsx')

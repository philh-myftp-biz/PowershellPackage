
$ModuleRoot = Split-Path -Path $MyInvocation.MyCommand.Definition -Parent

$SrcFiles = Get-ChildItem `
    -Path "$ModuleRoot\src" `
    -Filter *.psm1 `
    -Recurse

$philh_myftp_biz = [PSCustomObject]@{}

$SrcFiles | ForEach-Object {

    $SubModule = New-Module `
        -Name $_.BaseName `
        -ScriptBlock ([scriptblock]::Create((Get-Content -Path $_.FullName -Raw))) `
        -AsCustomObject
    
    $philh_myftp_biz | Add-Member `
        -MemberType NoteProperty `
        -Name $_.BaseName `
        -Value $SubModule `
        -Force
    
}

Export-ModuleMember -Variable philh_myftp_biz

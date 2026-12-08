# Copyright (c) 2026 Phil Hunt

$ModuleRoot = Split-Path -Path $MyInvocation.MyCommand.Definition -Parent

$CsProvider = New-Object Microsoft.CSharp.CSharpCodeProvider
$CsParams   = New-Object System.CodeDom.Compiler.CompilerParameters
$CsParams.GenerateInMemory   = $true
$CsParams.GenerateExecutable = $false
$CsParams.ReferencedAssemblies.AddRange(
    [string[]] ([AppDomain]::CurrentDomain.GetAssemblies().Location | Where-Object { $_ })
)

if ((Get-PSRepository -Name "PSGallery").InstallationPolicy -ne "Trusted") {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Install-PackageProvider -Name NuGet -Force -Scope CurrentUser | Out-Null
    Set-PSRepository -Name "PSGallery" -InstallationPolicy Trusted
}

$SrcFiles = Get-ChildItem `
    -Path "$ModuleRoot\src" `
    -File -Recurse

$philh_myftp_biz = [PSCustomObject]@{}

$SrcFiles | ForEach-Object {

    $File = $_
    $SubModule = $null

    switch ($File.Extension) {

        ".psm1" {
            $SubModule = New-Module `
                -Name $File.BaseName `
                -ScriptBlock ([scriptblock]::Create((Get-Content -Path $File.FullName -Raw))) `
                -AsCustomObject
            break;
        }
    
        ".cs" {
            $Results = $CsProvider.CompileAssemblyFromFile($CsParams, $File.FullName)
            if ($Results.Errors.HasErrors) {
                throw $Results.Errors
            }
            $SubModule = $Results.CompiledAssembly.GetTypes() |
                Where-Object { $_.IsPublic } |
                Select-Object -First 1
            break;
        }

    }
    
    $philh_myftp_biz | Add-Member `
        -MemberType NoteProperty `
        -Name $_.BaseName `
        -Value $SubModule `
        -Force
    
}

Export-ModuleMember -Variable philh_myftp_biz

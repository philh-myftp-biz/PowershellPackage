# Copyright (c) 2026 Phil Hunt

class User {
    [string] $FirstName
    [string] $LastName
    [string] $UserName
}

function Get-User (
    [String] $Name = $null,
    [String] $Domain = "philh.local"
) {

    $DcComponents = $Domain.Split('.') | ForEach-Object { "DC=$_" }
    $SearchBase = "CN=Users, $($DcComponents -join ',')"

    Get-ADUser -Filter * -SearchBase $SearchBase | ForEach-Object -Process {

        $user = [User]::new()
        $user.FirstName = $_.GivenName
        $user.LastName = $_.Surname
        $user.Username = $_.SamAccountName.ToLower()

        if (($user.Username -notin @('krbtgt', 'guest')) -and 
            (($null -eq $Name) -or ($Name.ToLower() -eq $user.UserName))
        ) {
            $user;
        }

    }

}

function Get-Quser([String]$Server, [Switch]$Verbose) {
    if (-not (Get-Module -ListAvailable -Name QuserObject)) {
        Install-Module -Name QuserObject -Scope CurrentUser -Force -Confirm:$false
    }
    Import-Module QuserObject -Function Get-Quser
    
    return (QuserObject\Get-Quser -Server $Server -Verbose:$Verbose)
}


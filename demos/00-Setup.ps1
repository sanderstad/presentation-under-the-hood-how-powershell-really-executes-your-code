# 00-Setup: run this before you walk on stage.
# Everything is built for "select region, press F8" in VS Code, and also runs top to bottom.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region Which engines do I have?
Get-PowerShellEngine | Format-Table -AutoSize
#endregion

#region Is this machine a fair benchmark box?
# Laptop on battery, a debugger attached, or breakpoints set: all of these ruin numbers.
[pscustomobject]@{
    Engine      = $PSVersionTable.PSVersion
    Runtime     = [Runtime.InteropServices.RuntimeInformation]::FrameworkDescription
    Breakpoints = @(Get-PSBreakpoint).Count
    Cores       = [Environment]::ProcessorCount
} | Format-List
#endregion

# Demo 8: Same code, different engine
# Point to make: "PowerShell 7 is faster" is true on average and wrong in specific places.
# Extra engines: $env:UTH_ENGINES = 'C:\ps\7.4\pwsh.exe;C:\ps\7.6\pwsh.exe'
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 8.1 Run the same file in every engine (takes a while, start it before you talk about 5.1 vs 7)
$rows = [ordered]@{}
$engines = @(Get-PowerShellEngine | Sort-Object { [version]($_.Version -replace '-.*') })
foreach ($engine in $engines) {
    Write-Host "Running in $($engine.Version) ..."
    $json = & $engine.Path -NoProfile -NoLogo -File ./assets/Bench-Engine.ps1
    # The assignment matters: 5.1 emits a JSON array as ONE object. Assign first, then foreach unrolls it.
    $results = $json | ConvertFrom-Json
    foreach ($r in $results) {
        if (-not $rows.Contains($r.Test)) { $rows[$r.Test] = [ordered]@{ Test = $r.Test } }
        $rows[$r.Test][$engine.Version] = $r.MedianMs
    }
}
$rows.Values | ForEach-Object { [pscustomobject]$_ } | Format-Table -AutoSize
#endregion

#region 8.2 Windows only: prove the AMSI cost of method calls (7.3+)
# PowerShell 7.3+ on Windows reports every .NET method call, with its arguments, to AMSI.
# Compare method calls (reported) with an operator doing comparable work (not reported).
$n = 50000
Show-Comparison -Runs 5 ([ordered]@{
    'Method:   $s.Contains()' = { $s = 'hello world'; for ($i = 0; $i -lt $n; $i++) { $null = $s.Contains('wor') } }
    'Operator: -like'         = { $s = 'hello world'; for ($i = 0; $i -lt $n; $i++) { $null = $s -like '*wor*' } }
})
# Run this in 5.1 and in 7 and compare the RATIO, not the milliseconds.
#endregion

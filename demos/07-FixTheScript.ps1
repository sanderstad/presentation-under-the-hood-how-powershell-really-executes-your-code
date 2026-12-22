# Demo 7: Put it together. Fix a slow script with the mental model, step by step.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 7.1 Test data (fixed seed, so every run is the same)
$rnd = [Random]::new(42)
$customers = foreach ($i in 1..200) { [pscustomobject]@{ Id = $i; Name = "Customer $i" } }
$orders = foreach ($i in 1..2000) {
    [pscustomobject]@{ CustomerId = $rnd.Next(1, 201); Quantity = $rnd.Next(1, 10); Price = $rnd.Next(5, 500) }
}
#endregion

#region 7.2 Baseline: what would you fix first?
Get-Content ./assets/Report.Slow.ps1
'First, cold run: {0:N0} ms' -f (Measure-Command { ./assets/Report.Slow.ps1 $customers $orders }).TotalMilliseconds
#endregion

#region 7.3 Three candidates
# A: the slow script. B: only the famous += replaced by a List. C: one pass, no commands in the hot loop.
$tweaked = [scriptblock]::Create((Get-Content ./assets/Report.Slow.ps1 -Raw).
    Replace('$report = @()', '$report = [Collections.Generic.List[object]]::new()').
    Replace('$report += $row', '$report.Add($row)'))

Show-Comparison -Runs 3 -Warmup 1 ([ordered]@{
    'A: original'            = { ./assets/Report.Slow.ps1 $customers $orders }
    'B: only += replaced'    = { & $tweaked $customers $orders }
    'C: one pass, hashtable' = { ./assets/Report.Fast.ps1 $customers $orders }
})
# A and B differ by noise only: 200 rows is far too few for += to matter. Measure before you optimise.
#endregion

#region 7.4 Faster is worthless if it is wrong
$before = ./assets/Report.Slow.ps1 $customers $orders
$after  = ./assets/Report.Fast.ps1 $customers $orders
$diff = Compare-Object ($before | ConvertTo-Csv) ($after | ConvertTo-Csv)
"Identical output: $($null -eq $diff)"
#endregion

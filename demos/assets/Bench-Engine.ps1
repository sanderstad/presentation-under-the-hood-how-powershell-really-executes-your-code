# Runs in every engine, so: 5.1 syntax only.
Import-Module "$PSScriptRoot/../UnderTheHood.psm1" -DisableNameChecking
$data = 1..50000
$tests = [ordered]@{
    'Tight loop (300k iterations)'      = { $s = 0; for ($i = 0; $i -lt 300000; $i++) { $s += $i } }
    'Array += (10k)'                    = { $r = @(); foreach ($i in 1..10000) { $r += $i } }
    'List.Add (50k)'                    = { $r = [Collections.Generic.List[object]]::new(); foreach ($i in $data) { $r.Add($i) } }
    'ForEach-Object (50k)'              = { $data | ForEach-Object { $_ } }
    'Where-Object (50k)'                = { $data | Where-Object { $_ -gt 25000 } }
    'Group-Object (10k)'                = { $data[0..9999] | Group-Object { $_ % 100 } }
    'Function call (20k)'               = { function f($x) { $x }; for ($i = 0; $i -lt 20000; $i++) { $null = f $i } }
    'Out-Null in loop (20k)'            = { for ($i = 0; $i -lt 20000; $i++) { $i | Out-Null } }
}
Compare-Code -Tests $tests -Runs 5 | Select-Object Test, MedianMs | ConvertTo-Json -Compress

# Demo 6: Where the real performance costs live
# Point to make: learn the cost model, do not memorise tips.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 6.1 Array += : is it still quadratic?
$a = @(1, 2, 3); $b = $a; $b += 4
"Still a copy: same reference = $([object]::ReferenceEquals($a, $b)), old length = $($a.Count)"

function Add-Many ([int] $Count) { $r = @(); foreach ($i in 1..$Count) { $r += $i }; $r.Count }
$null = Add-Many 100
foreach ($n in 5000, 10000, 11000, 20000, 40000) {
    [GC]::Collect()
    $gen2 = [GC]::CollectionCount(2)
    $ms = (Measure-Command { Add-Many $n }).TotalMilliseconds
    '{0,6} items: {1,8:N1} ms, gen 2 collections: {2}' -f $n, $ms, ([GC]::CollectionCount(2) - $gen2)
}
# Look at the last column. Around 10,600 elements the array passes 85,000 bytes (8 bytes per reference)
# and every copy lands on the Large Object Heap. From there each += feeds full garbage collections.
#endregion

#region 6.2 Four ways to collect 20,000 objects
$n = 20000
Show-Comparison -Runs 5 ([ordered]@{
    'Assign loop output'  = { $r = foreach ($i in 1..$n) { $i } }
    'List[object].Add()'  = { $r = [Collections.Generic.List[object]]::new(); foreach ($i in 1..$n) { $r.Add($i) } }
    'Array +='            = { $r = @(); foreach ($i in 1..$n) { $r += $i } }
})
# On Windows with 7.3+, .Add() also pays for AMSI method logging. Numbers there look different!
#endregion

#region 6.3 Setup cost: one pipeline versus a thousand pipelines
$names = 1..2000 | ForEach-Object { "server$_" }
Show-Comparison -Runs 5 ([ordered]@{
    'Operator on the array'          = { $names -like '*99*' }
    'One pipeline, 2000 objects'     = { $names | Where-Object { $_ -like '*99*' } }
    '2000 pipelines, 1 object each'  = { foreach ($s in $names) { $s | Where-Object { $_ -like '*99*' } } }
})
#endregion

#region 6.4 Algorithm beats syntax: lookup
$users  = foreach ($i in 1..2000) { [pscustomobject]@{ Id = $i; Name = "user$i" } }
$wanted = 1..200
Show-Comparison -Runs 3 -Warmup 1 ([ordered]@{
    'Where-Object per lookup' = { foreach ($id in $wanted) { $users | Where-Object Id -eq $id } }
    'foreach + if per lookup' = { foreach ($id in $wanted) { foreach ($u in $users) { if ($u.Id -eq $id) { $u } } } }
    'Hashtable index'         = { $idx = @{}; foreach ($u in $users) { $idx[$u.Id] = $u }; foreach ($id in $wanted) { $idx[$id] } }
})
#endregion

#region 6.5 Creating objects
$n = 10000
Show-Comparison -Runs 5 ([ordered]@{
    '[pscustomobject]@{}'       = { foreach ($i in 1..$n) { [pscustomobject]@{ Id = $i; Name = 'x' } } }
    'New-Object -Property'      = { foreach ($i in 1..$n) { New-Object psobject -Property @{ Id = $i; Name = 'x' } } }
    'Add-Member'                = { foreach ($i in 1..$n) { $o = [pscustomobject]@{ Id = $i }; $o | Add-Member -NotePropertyName Name -NotePropertyValue 'x' -PassThru } }
})
#endregion

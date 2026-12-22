# Demo 3: From tree to IL
# Point to make: there is a compiler, it has tiers, and you can accidentally switch parts of it off.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 3.1 Watch a script block climb the tiers
# WARNING: reflection on private members. Verified on 7.4, 7.6, 7.7. Never ship this.
$work = { $sum = 0; $sum += 1; $sum }
"Before first call : $((Get-CompileState $work).Tier)"
# Call 33 trips the counter (32) and queues the compile. Call 34 is the first to use the result.
foreach ($call in 1..40) {
    $null = & $work
    if ($call -in 1, 2, 31, 32, 33, 34) {
        Start-Sleep -Milliseconds 150          # the real compile happens on a thread pool thread
        $s = Get-CompileState $work
        'After call {0,2}     : {1}, slots: {2}' -f $call, $s.Tier, $s.VariableSlots
    }
}
#endregion

#region 3.2 Dead code that makes your function slower
function Get-SumFast {
    $sum = 0
    for ($i = 0; $i -lt 200000; $i++) { $sum += $i }
    $sum
}
function Get-SumSlow {
    $sum = 0
    for ($i = 0; $i -lt 200000; $i++) { $sum += $i }
    if ($false) { Set-Variable -Name neverRuns -Value 1 }     # never executed!
    $sum
}
Show-Comparison ([ordered]@{
    'No Set-Variable'            = { Get-SumFast }
    'Set-Variable in dead code'  = { Get-SumSlow }
})
# The proof, straight from the engine: the slow one lost its variable slots.
'Get-SumFast', 'Get-SumSlow' | ForEach-Object {
    $s = Get-CompileState (Get-Item "function:$_").ScriptBlock
    [pscustomobject]@{ Function = $_; VariableSlots = $s.VariableSlots }
} | Format-Table -AutoSize
#endregion

#region 3.3 Too big to compile: the 300 statement limit
function New-BigLoop ([int] $Statements, [int] $Iterations) {
    $body = '$x = 1;' * $Statements
    [scriptblock]::Create("`$x = 0; for (`$i = 0; `$i -lt $Iterations; `$i++) { $body }")
}
# Same number of executed statements, just sliced differently
$compiled    = New-BigLoop -Statements 290 -Iterations 3100
$interpreted = New-BigLoop -Statements 310 -Iterations 2900
Show-Comparison ([ordered]@{
    '290 statements in the loop' = $compiled
    '310 statements in the loop' = $interpreted
})
#endregion

#region 3.4 The script block cache
$a = [scriptblock]::Create('Get-Date # cache me')
$b = [scriptblock]::Create('Get-Date # cache me')
"Same AST instance for identical text: $([object]::ReferenceEquals($a.Ast, $b.Ast))"

Show-Comparison ([ordered]@{
    'Same text, value as argument' = {
        foreach ($i in 1..1000) { $sb = [scriptblock]::Create('param($n) $n * 2'); $null = & $sb $i }
    }
    'New text every time'          = {
        foreach ($i in 1..1000) { $sb = [scriptblock]::Create("$i * 2 # $([guid]::NewGuid())"); $null = & $sb }
    }
})
# Same lesson as SQL Server: parameterise, or pay for a fresh plan on every call.
#endregion

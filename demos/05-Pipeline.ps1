# Demo 5: Why pipelines behave the way they do
# Point to make: the pipeline is nested method calls, not a queue between threads.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 5.1 Predict the order
function Trace-Stage {
    param([string] $Name, [Parameter(ValueFromPipeline)] $InputObject)
    begin   { Write-Host "[$Name] begin" }
    process { Write-Host "[$Name] process $InputObject"; $InputObject }
    end     { Write-Host "[$Name] end" }
}
1..2 | Trace-Stage A | Trace-Stage B | Out-Null
#endregion

#region 5.2 It really is the call stack
function Show-Depth {
    param([Parameter(ValueFromPipeline)] $InputObject)
    process {
        $frames = (New-Object System.Diagnostics.StackTrace).GetFrames()
        $nested = @($frames | Where-Object { $_.GetMethod().Name -eq 'DoExecute' })
        "Commands nested on the .NET stack: $($nested.Count), total frames: $($frames.Count)"
    }
}
filter Pass { $_ }
1 | Show-Depth
1 | Pass | Pass | Pass | Show-Depth
# Writing an object downstream IS a method call into the next command. No threads, no queue.
#endregion

#region 5.3 Streaming, until someone collects
'--- streaming'
1..5 | Trace-Stage Producer | Select-Object -First 2
'--- parentheses collect first'
(1..5 | Trace-Stage Producer) | Select-Object -First 2
# In the streaming case Producer never printed "end". Select-Object stopped the upstream commands.
#endregion

#region 5.4 So where does cleanup go? The clean block (7.3+)
if ($PSVersionTable.PSVersion -ge [version]'7.3') {
    # In a string, because 5.1 would refuse to PARSE this file otherwise (see demo 1.3)
    . ([scriptblock]::Create(@'
function Get-Row {
    begin   { Write-Host 'open connection' }
    process { foreach ($i in 1..100) { $i } }
    end     { Write-Host 'close in end (skipped)' }
    clean   { Write-Host 'close in clean (always)' }
}
'@))
    Get-Row | Select-Object -First 1
}
#endregion

#region 5.5 Unrolling: the source of most "it works with two items" bugs
function Get-Things ($Count) { $list = @(1..5)[0..($Count - 1)]; return $list }
"2 items: $((Get-Things 2).GetType().Name)"
"1 item : $((Get-Things 1).GetType().Name)"
"@()    : $(@(Get-Things 1).GetType().Name)"
#endregion

#region 5.6 The price per object
$data = 1..100000
filter Double { $_ * 2 }
Show-Comparison -Runs 5 ([ordered]@{
    'foreach statement'       = { foreach ($i in $data) { $i * 2 } }
    '.ForEach() method'       = { $data.ForEach({ $_ * 2 }) }
    '& { process { } }'       = { $data | & { process { $_ * 2 } } }
    'filter'                  = { $data | Double }
    'ForEach-Object'          = { $data | ForEach-Object { $_ * 2 } }
})
#endregion

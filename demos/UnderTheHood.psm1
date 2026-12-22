# Helper module for "Under the Hood: How PowerShell Really Executes Your Code"
# Works in Windows PowerShell 5.1 and PowerShell 7+. ASCII only on purpose:
# 5.1 reads files without a BOM as ANSI.

function Compare-Code {
    <#
    .SYNOPSIS
        Micro benchmark: runs every script block several times, reports the median.
    .DESCRIPTION
        -Warmup runs are thrown away. Each script block is invoked with the call
        operator from here, so all candidates pay the same invocation cost.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [System.Collections.IDictionary] $Tests,
        [int] $Runs = 7,
        [int] $Warmup = 2
    )
    $results = foreach ($name in $Tests.Keys) {
        $code = $Tests[$name]
        for ($i = 0; $i -lt $Warmup; $i++) { $null = & $code }
        [GC]::Collect(); [GC]::WaitForPendingFinalizers()
        $ms = for ($i = 0; $i -lt $Runs; $i++) {
            $sw = [Diagnostics.Stopwatch]::StartNew()
            $null = & $code
            $sw.Stop()
            $sw.Elapsed.TotalMilliseconds
        }
        $sorted = @($ms | Sort-Object)
        [pscustomobject]@{ Test = $name; MedianMs = $sorted[[int][math]::Floor($sorted.Count / 2)] }
    }
    $best = ($results | Measure-Object -Property MedianMs -Minimum).Minimum
    foreach ($r in ($results | Sort-Object MedianMs)) {
        [pscustomobject]@{
            Test     = $r.Test
            MedianMs = [math]::Round($r.MedianMs, 2)
            Relative = '{0:N1}x' -f ($r.MedianMs / $best)
        }
    }
}

function Show-Comparison {
    <# .SYNOPSIS Compare-Code, formatted for a projector. #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [System.Collections.IDictionary] $Tests,
        [int] $Runs = 7,
        [int] $Warmup = 2
    )
    Compare-Code @PSBoundParameters | Format-Table -AutoSize
}

function Show-AstTree {
    <# .SYNOPSIS Prints an AST as an indented tree. #>
    param(
        [Parameter(Mandatory, ValueFromPipeline)] [System.Management.Automation.Language.Ast] $Ast
    )
    process {
        foreach ($node in $Ast.FindAll({ $true }, $true)) {
            $depth = 0
            $parent = $node
            while ($parent -ne $Ast -and $null -ne $parent.Parent) { $depth++; $parent = $parent.Parent }
            $text = ($node.Extent.Text -replace '\s+', ' ')
            if ($text.Length -gt 48) { $text = $text.Substring(0, 45) + '...' }
            '{0}{1}  [{2}]' -f ('  ' * $depth), $node.GetType().Name, $text
        }
    }
}

function Get-CompileState {
    <#
    .SYNOPSIS
        Peeks at the private compile state of a script block. DEMO ONLY.
    .DESCRIPTION
        Uses reflection on non-public members. Verified on 7.4, 7.6 and 7.7.
        These are implementation details and can disappear in any release.
    #>
    param([Parameter(Mandatory)] [scriptblock] $ScriptBlock)

    $flags = [Reflection.BindingFlags]'NonPublic,Public,Instance'
    $data  = [scriptblock].GetField('_scriptBlockData', $flags).GetValue($ScriptBlock)
    $type  = $data.GetType()
    $read  = { param($n) $type.GetField($n, $flags).GetValue($data) }
    $opt   = & $read '_compiledOptimized'
    $unopt = & $read '_compiledUnoptimized'

    $tier = 'not compiled yet'
    $left = $null
    if ($opt -or $unopt) {
        $prop = if ($opt) { 'EndBlock' } else { 'UnoptimizedEndBlock' }
        $lambda = $type.GetProperty($prop, $flags).GetValue($data).Target
        $jitted = $lambda.GetType().GetField('_compiled', $flags).GetValue($lambda)
        $left   = $lambda.GetType().GetField('_compilationThreshold', $flags).GetValue($lambda)
        $tier   = if ($null -ne $jitted) { 'compiled to IL' } else { 'interpreted' }
    }
    # Which of YOUR variables got a numbered slot? Missing here = dictionary lookup by name on every access
    $automatic = '_', 'args', 'this', 'input', 'PSCmdlet', 'PSBoundParameters', 'MyInvocation', 'PSScriptRoot', 'PSCommandPath'
    $map   = $type.GetProperty('NameToIndexMap', $flags).GetValue($data)
    $slots = if ($opt) { @($map.Keys | Where-Object { $_ -notin $automatic }) -join ', ' }
    [pscustomobject]@{
        Tier          = $tier
        VariableSlots = if ($slots) { $slots } else { '(none)' }
        CallsLeft     = $left
    }
}

function Get-PowerShellEngine {
    <# .SYNOPSIS Finds the engines on this machine. Add extra paths through $env:UTH_ENGINES (split on ;). #>
    $candidates = @('powershell.exe', 'pwsh', 'pwsh-preview')
    if ($env:UTH_ENGINES) { $candidates += $env:UTH_ENGINES -split ';' }
    $seen = @{}
    foreach ($c in $candidates) {
        $cmd = Get-Command $c -CommandType Application -ErrorAction Ignore | Select-Object -First 1
        if (-not $cmd) { continue }
        $version = & $cmd.Source -NoProfile -NoLogo -Command '$PSVersionTable.PSVersion.ToString()'
        if ($seen.ContainsKey("$version")) { continue }
        $seen["$version"] = $true
        [pscustomobject]@{ Version = "$version"; Path = $cmd.Source }
    }
}

Export-ModuleMember -Function *

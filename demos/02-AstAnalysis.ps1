# Demo 2: Script block analysis. Let the AST find your slow code.
# Point to make: this is exactly how PSScriptAnalyzer works. Writing your own rule is realistic.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 2.1 A tiny performance linter
function Find-PerformanceSmell {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string] $Path)

    $full = (Resolve-Path $Path).ProviderPath
    $tokens = $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($full, [ref]$tokens, [ref]$errors)

    $inLoop = {
        param($node)
        for ($p = $node.Parent; $null -ne $p; $p = $p.Parent) {
            if ($p -is [System.Management.Automation.Language.LoopStatementAst]) { return $true }
            if ($p -is [System.Management.Automation.Language.FunctionDefinitionAst]) { return $false }
        }
        $false
    }
    # These force the whole script block onto the slow, dictionary based variable path (demo 3)
    $pessimizing = 'New-Variable', 'Set-Variable', 'Remove-Variable', 'Set-PSBreakpoint', 'nv', 'sv', 'rv', 'sbp', 'set'

    foreach ($node in $ast.FindAll({ $true }, $true)) {
        $smell = $null
        if ($node -is [System.Management.Automation.Language.AssignmentStatementAst] -and
            $node.Operator -eq 'PlusEquals' -and (& $inLoop $node)) {
            $smell = '+= in a loop: fine for numbers, O(n^2) for arrays and strings'
        }
        elseif ($node -is [System.Management.Automation.Language.PipelineAst] -and
                $node.PipelineElements.Count -gt 1 -and (& $inLoop $node)) {
            $smell = 'Pipeline inside a loop: setup and binding cost on every iteration'
        }
        elseif ($node -is [System.Management.Automation.Language.CommandAst]) {
            $name = $node.GetCommandName()
            if ($name -eq 'New-Object') { $smell = 'New-Object: use [type]::new() or [pscustomobject]@{}' }
            elseif ($name -in $pessimizing) { $smell = "$name disables variable optimization for the whole script block" }
            elseif ($node.InvocationOperator -eq 'Dot') { $smell = 'Dot-sourcing disables variable optimization for the whole script block' }
        }
        if ($smell) {
            [pscustomobject]@{ Line = $node.Extent.StartLineNumber; Smell = $smell; Code = ($node.Extent.Text -split "`n")[0].Trim() }
        }
    }
}
#endregion

#region 2.2 Point it at the slow script we will fix in demo 7
Find-PerformanceSmell ./assets/Report.Slow.ps1 | Format-Table -AutoSize -Wrap
#endregion

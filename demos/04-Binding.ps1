# Demo 4: Discovery and binding, live through Trace-Command
# Point to make: before your process block sees anything, the engine did a LOT of work.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 4.1 What is that name? Command discovery
Trace-Command -Name CommandDiscovery -PSHost -Expression { Get-Date | Out-Null }
#endregion

#region 4.2 Command-line binding: named, then positional, then mandatory check
Trace-Command -Name ParameterBinding -PSHost -Expression {
    Get-Item -Path $PSHOME -Force | Out-Null
}
# Read it top down: BIND NAMED -> BIND POSITIONAL -> MANDATORY PARAMETER CHECK -> BeginProcessing -> ProcessRecord
#endregion

#region 4.3 Quiz: which parameter set wins?
function Test-PipelineBinding {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline, ParameterSetName = 'ByValue')]
        [datetime] $When,

        [Parameter(ValueFromPipelineByPropertyName, ParameterSetName = 'ByProperty')]
        [int] $Length
    )
    process { "Set = $($PSCmdlet.ParameterSetName), Length = $Length" }
}
'2027-01-15' | Test-PipelineBinding
#endregion

#region 4.4 The answer: four passes, in this exact order
Trace-Command -Name ParameterBinding -PSHost -Expression {
    '2027-01-15' | Test-PipelineBinding
}
# 1 value, no coercion     string is not datetime      -> skip
# 2 property, no coercion  string has .Length (int)    -> BOUND
# 3 value, with coercion   other set already eliminated
# 4 property, with coercion
# The string could become a datetime, but the property got there first.
#endregion

#region 4.5 Method binding is binding too (MethodInvocation trace source, PowerShell 7.6+)
if ($PSVersionTable.PSVersion -ge [version]'7.6') {
    # Which overload did PowerShell really pick?
    # In a child process on purpose: in 7.7.1 this trace source keeps printing after Trace-Command returns.
    & (Get-Process -Id $PID).Path -NoProfile -Command {
        Trace-Command -Name MethodInvocation -PSHost -Expression { 'a||b||c'.Split('||') }
    }
}
# PowerShell 7: Split(string separator, options)  -> a b c
# 5.1         : Split(params char[] separator)    -> a (empty) b (empty) c
#endregion

#region 4.6 What does binding cost? Same work, different front door
function Add-Simple { param($a, $b) $a + $b }
function Add-Advanced {
    [CmdletBinding()]
    param([Parameter(Mandatory)][ValidateRange(0, 1000000)][int] $a, [Parameter(Mandatory)][int] $b)
    $a + $b
}
$n = 20000
Show-Comparison ([ordered]@{
    'Inline expression'        = { for ($i = 0; $i -lt $n; $i++) { $null = $i + 1 } }
    'Simple function'          = { for ($i = 0; $i -lt $n; $i++) { $null = Add-Simple $i 1 } }
    'Advanced function'        = { for ($i = 0; $i -lt $n; $i++) { $null = Add-Advanced -a $i -b 1 } }
})
#endregion

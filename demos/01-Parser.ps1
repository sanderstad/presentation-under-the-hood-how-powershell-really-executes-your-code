# Demo 1: From text to tree
# Point to make: PowerShell never "runs text". It runs a tree built from the whole file.
Set-Location $PSScriptRoot
Import-Module ./UnderTheHood.psm1 -Force -DisableNameChecking

#region 1.1 Tokens: the same characters, two parsing modes
$tokens = $errors = $null
$source = 'Write-Output 2+2; 2+2'
$ast = [System.Management.Automation.Language.Parser]::ParseInput($source, [ref]$tokens, [ref]$errors)
$tokens | Format-Table Kind, TokenFlags, Text -AutoSize
# First 2+2 : one Generic token   (argument mode, it is a string)
# Second 2+2: Number Plus Number  (expression mode, it is maths)
Write-Output 2+2; 2+2
#endregion

#region 1.2 The tree
$ast = { 1..3 | ForEach-Object { $_ * 2 } }.Ast
$ast | Show-AstTree
# Notice: the inner script block is a full ScriptBlockAst. It is code as data until someone invokes it.
#endregion

#region 1.3 The whole file is parsed before line 1 runs
$broken = @'
Write-Host 'I am line 1'
if ($true) {
'@
try { & ([scriptblock]::Create($broken)) }
catch { "Nothing ran. $($_.Exception.InnerException.Message)" }
#endregion

#region 1.4 Parse cost: small, but you pay it per unique text
$file  = (Get-Module UnderTheHood).Path
$text  = [IO.File]::ReadAllText($file)
$t = $e = $null
Show-Comparison @{
    "Parse $([math]::Round($text.Length / 1KB, 1)) KB module" = {
        [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$t, [ref]$e)
    }
}
#endregion

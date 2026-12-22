# Under the Hood: How PowerShell Really Executes Your Code

Demos for the session by Sander Stad (Masterminds Group). Level: expert. Length: 60 minutes.

## Before the session

1. Unzip, then on Windows: `Get-ChildItem -Recurse | Unblock-File`
2. Open the `demos` folder in VS Code. Every script is split in regions: select a region, press F8.
3. Run `00-Setup.ps1` to see which engines are found. PowerShell 7.6 or newer shows every demo; `powershell.exe` 5.1 is picked up automatically.
4. Run `08-CompareEngines.ps1` on your own laptop and put those numbers on slide 27 (all columns, so they come from one machine).
5. Plug in the laptop, remove breakpoints (`Get-PSBreakpoint | Remove-PSBreakpoint`) and make the console font big.

To compare more PowerShell 7 versions side by side, unzip them somewhere and set:

```powershell
$env:UTH_ENGINES = 'C:\ps\7.4\pwsh.exe;C:\ps\7.6\pwsh.exe'
```

## Running order

| Block | Slides | Demo | Minutes |
|---|---|---|---|
| Opening | 1-5 | | 6 |
| Parse | 6-8 | 01-Parser, 02-AstAnalysis | 7 |
| Compile | 9-12 | 03-Compiler | 10 |
| Discover and bind | 13-17 | 04-Binding | 10 |
| Run: the pipeline | 18-21 | 05-Pipeline | 9 |
| Cost model | 22-24 | 06-CostModel | 6 |
| 5.1 versus 7 | 25-27 | 08-CompareEngines | 5 |
| Fix the script, rules, questions | 28-31 | 07-FixTheScript | 7 |

This is a full 60 minutes with almost no slack. For a 45-minute slot, cut in this order: regions 1.4, 3.3, 4.1, 4.5, 4.6, 5.6, 6.3 and 6.5, then slides 11 and 27.
If you run late, never cut the quiz (slides 14-15) or the final fix (slides 28-29).

## Slides (Marp)

`slidedeck/slides.md` uses the same folder layout as the other presentations: images in `images`, the intro images in `images/intro`.

- VS Code: open `slides.md` with the Marp extension. Set `markdown.marp.html` to `all` if columns or colours are missing.
- Command line, from the root of this folder:

```powershell
npx @marp-team/marp-cli slidedeck/slides.md --html --allow-local-files --pdf
npx @marp-team/marp-cli slidedeck/slides.md --html -o slidedeck/slides.html
```

Speaker notes are the HTML comments under each slide. On slide 28 the results appear one click at a time in the HTML version.
The slides use Cascadia Mono, with Consolas as the fallback.

## Files

| File | What it shows |
|---|---|
| `UnderTheHood.psm1` | Helpers: `Show-Comparison`, `Show-AstTree`, `Get-CompileState`, `Get-PowerShellEngine` |
| `01-Parser.ps1` | Tokens, parsing modes, the tree, parse before run |
| `02-AstAnalysis.ps1` | A small performance linter |
| `03-Compiler.ps1` | Tiers, lost variable slots, the 300 statement limit, the script block cache |
| `04-Binding.ps1` | Trace-Command, the four binding passes, cost per call |
| `05-Pipeline.ps1` | Order, call stack, early stop, clean, unrolling, price per object |
| `06-CostModel.ps1` | Array `+=` and the Large Object Heap, pipelines, lookups, object creation |
| `07-FixTheScript.ps1` | A slow report fixed in one step, with proof that the output is identical |
| `08-CompareEngines.ps1` | The same benchmark in every installed engine, plus the AMSI test for Windows |
| `expected-output.txt` | Recorded output of all demos, your backup when a live demo fails |

## How this was tested

- All demos ran on PowerShell 7.4.13, 7.6.5 and 7.7.1 on Linux (2 cores). `expected-output.txt` is from 7.7.1.
- **Not run on Windows or on 5.1.** The syntax was checked against 5.1 with PSScriptAnalyzer. Do one full run on your own laptop.
- The AMSI cost (region 8.2) only exists on Windows, so there is no recorded result for it.
- `Get-CompileState` uses reflection on private members. It can break in any release. Do not use it outside this demo.

## Where the claims come from

Engine source, tag v7.7.1, folder `src/System.Management.Automation/engine`:

| Claim | File |
|---|---|
| Compile after 32 calls | `interpreter/LightCompiler.cs`, `DefaultCompilationThreshold` |
| Loops: 16 iterations, fewer than 300 statements | `parser/Compiler.cs`, `EnterLoopExpression` |
| Commands that disable variable slots | `parser/VariableAnalysis.cs`, `s_pessimizingCmdlets` |
| Script block cache of about 1,024 entries | `runtime/CompiledScriptBlock.cs`, `CacheScriptBlock` |
| Four pipeline binding passes | `CmdletParameterBinderController.cs`, `CurrentlyBinding` |
| `+=` still copies the array | `runtime/Operations/ArrayOps.cs`, `AddObjectArray` |
| Method calls reported to AMSI, not in Unix builds | `runtime/Binding/Binders.cs`, `AddMemberInvocationLogging` |

Changelog: AMSI method logging and the clean block became stable in 7.3 (#18041, #18043), `+=` fast path in 7.5 (#23901), faster `ForEach-Object` in 7.0 (#10047, #10454).

Further reading: [PowerShell scripting performance considerations](https://learn.microsoft.com/en-us/powershell/scripting/dev-cross-plat/performance/script-authoring-considerations)

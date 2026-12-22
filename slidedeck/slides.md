---
marp: true
theme: default
size: 16:9
paginate: true
title: "Under the Hood: How PowerShell Really Executes Your Code"
author: Sander Stad
style: |
  section { width: 1280px; height: 720px; padding: 69px 85px 100px; background: #0C0C0C; color: #CCCCCC; font-family: 'Cascadia Mono', Consolas, 'Courier New', monospace; font-size: 21px; line-height: 1.5; display: block; place-content: normal !important; }
  h1 { font-size: 32px; line-height: 1.2; color: #F2F2F2; margin: 0 0 35px; }
  p { margin: 0 0 12px; }
  ul, ol { padding-left: 40px; margin: 0; }
  li { margin: 0 0 11px; }
  strong { color: #F2F2F2; }
  a { color: inherit; text-decoration: none; }
  pre { font-family: inherit; font-size: 22.7px; line-height: 1.45; color: #CCCCCC; background: none; border: 0; padding: 0; margin: 0; overflow: visible; }
  pre code { font-family: inherit; font-size: inherit; background: none; color: inherit; }
  table { width: 100% !important; display: table !important; border: 0 !important; border-collapse: collapse; font-size: 20px; margin: 0; }
  th, td { padding: 6px 12px; border: 0 !important; border-bottom: 1px solid #2E2E2E !important; background: none !important; color: #CCCCCC; font-weight: 400; }
  th { color: #8F8F8F; border-bottom-color: #8F8F8F !important; }
  th:not([align]):not([style]) { text-align: left; }
  tr { background: none !important; }
  .hot { color: #F9F1A5; }
  .hi { color: #F2F2F2; }
  .dim { color: #8F8F8F; }
  .sub { font-size: 20px; color: #8F8F8F; margin-bottom: 11px; }
  .small { font-size: 18.7px; }
  .gap { margin-top: 32px; }
  .cols { display: flex; gap: 48px; }
  .cols > div { flex: 1; }
  .bar-row { display: flex; align-items: center; gap: 16px; height: 51px; }
  .bar-row p { margin: 0; }
  .bar-name { width: 293px; }
  .bar { height: 24px; background: #767676; }
  .bar.win { background: #F9F1A5; }
  .bar-value { color: #F2F2F2; white-space: nowrap; }
  footer { left: 85px; right: auto; bottom: 40px; font-size: 16px; color: #8F8F8F; word-spacing: 14px; }
  footer strong { color: #F9F1A5; }
  section::after { right: 85px; bottom: 40px; font-size: 16px; color: #8F8F8F; }
  section.cover h1 { font-size: 100px; margin: 170px 0 16px; }
  section.cover { padding-top: 69px; }
  section.speaker h1 { font-size: 56px; margin: 28px 0 0; }
  section.speaker { padding: 85px 40px 40px 64px; }
  .logos { display: flex; align-items: center; gap: 27px; margin: 34px 0 40px; font-size: 24px; color: #F2F2F2; white-space: nowrap; }
  .contact { display: flex; align-items: center; gap: 19px; margin: 0 0 17px; font-size: 24px; color: #F2F2F2; }
  section.demo { background: #012456; }
  section.demo h1 { font-size: 48px; margin-bottom: 18px; }
  section.demo p { font-size: 24px; color: #F9F1A5; margin-bottom: 48px; }
  section.demo li { font-size: 25px; margin-bottom: 17px; color: #EEEDF0; }
  section.demo footer, section.demo::after { color: #A9B7D0; }
  section.quiz { background: #F9F1A5; }
  section.quiz h1, section.quiz pre, section.quiz p, section.quiz strong { color: #0C0C0C; }
  section.quiz p { font-size: 25px; line-height: 1.5; }
  section.quiz footer, section.quiz::after { color: #57532F; }
  section.rules li { font-size: 25px; margin-bottom: 22px; }
  section.houserules li { font-size: 28px; margin-bottom: 29px; }
  section.results ul { list-style: none; padding: 0; }
  section.results li { font-size: 34px; color: #F2F2F2; line-height: 1.4; margin-bottom: 24px; }
  section.results li span.sub { display: block; font-size: 20px; margin: 0; }
  section.cover p:last-of-type { margin-top: 110px; font-size: 22.7px; }
  section.closing p:last-of-type { margin-top: 190px; font-size: 22.7px; }
  section.results > p { margin-top: 24px; }
  section.closing h1 { font-size: 69px; margin-bottom: 64px; }
---

<!-- _class: cover -->
<!-- _footer: "" -->
<!-- _paginate: false -->

<pre style="font-size:25.3px"><span class="dim">PS C:\&gt;</span> <span class="hi">1..3 | ForEach-Object { $_ * 2 }</span></pre>

# Under the Hood

<p style="font-size:30.7px;line-height:1.3;color:#F9F1A5">How PowerShell really executes your code</p>

<p style="font-size:22.7px"><b>Sander Stad</b><br/>Masterminds Group</p>

<!--
Welcome. Most of us type a line like this one dozens of times a day. We press Enter, something comes back, and we never think about what happened in between.

Today we stay in that in-between. I am going to take one line of PowerShell and follow it through the engine: parser, compiler, command discovery, parameter binder, pipeline. At every stop I will show you what it does, what it costs and how you can see it for yourself.

This is an expert session. I assume you write functions and modules, and that you have been annoyed by a slow script at least once this month.

Timing: 1 minute.
-->

---

<!-- _class: speaker -->
<!-- _footer: "" -->
<!-- _paginate: false -->

![bg left:41.7%](./../images/intro/sander.jpg)

<pre style="font-size:24px;margin-bottom:29.3px"><span class="dim">PS C:\&gt;</span> <span class="hi">Get-Speaker</span></pre>

# Sander Stad

<span class="dim">(he/him)</span>

<div class="logos"><img src="./../images/intro/mmgroup.png" alt="Masterminds Group logo" width="87"> Masterminds Group <img src="./../images/intro/mvp.png" alt="Microsoft Most Valuable Professional" width="161"></div>

<div class="contact"><img src="./../images/intro/blog-logo.png" alt="Blog" width="29"> sqlstad.nl</div>
<div class="contact"><img src="./../images/intro/email-logo.png" alt="Email" width="29"> sander@sqlstad.nl</div>
<div class="contact"><img src="./../images/intro/github-logo.png" alt="GitHub" width="29"> sanderstad</div>
<div class="contact"><img src="./../images/intro/linkedin-logo.png" alt="LinkedIn" width="29"> sanderstad</div>

<!--
Keep this short. Say who you are, that you have been writing PowerShell for years, and why you care about this topic.

[Your own story here: the moment you first wanted to know what PowerShell was doing behind your back.]

Timing: 1 minute.
-->

---

<!-- _class: houserules -->
<!-- _footer: "Parse Compile Discover Bind Run" -->

# Presentation rules

<div class="cols">
<div style="flex: 0 0 533px">

- Always ask questions
- Interrupt me
- This is a two-way conversation, let’s learn from each other’s experiences

</div>
<div style="flex: 0 0 520px">

![Two overlapping speech bubbles, one orange and one blue w:520](./../images/presentation-rules.png)

</div>
</div>

<!--
Always ask questions, and interrupt me. This is a two-way conversation. Some of you will know corners of the engine that I do not, so share what you have seen.

Timing: 1 minute.
-->

---

<!-- _footer: "**Parse** **Compile** **Discover** **Bind** **Run**" -->

# From Enter to output

<pre class="hot" style="font-size:42.7px;line-height:1.2;margin-bottom:48px">1..3 | ForEach-Object { $_ * 2 }</pre>

<pre style="font-size:24px;line-height:1.75"><span class="hi">Parse</span>     text, tokens, tree              <span class="dim">once</span>
<span class="hi">Compile</span>   tree, instructions, IL          <span class="dim">once</span>
<span class="hi">Discover</span>  ForEach-Object is a cmdlet      <span class="dim">per call</span>
<span class="hi">Bind</span>      values to parameters            <span class="hot">per call, per object</span>
<span class="hi">Run</span>       command calls command           <span class="hot">per object</span></pre>

<!--
This is the map for the whole session. The strip at the bottom of the slides shows where we are.

Parse: the text turns into tokens and then into an abstract syntax tree. Compile: the tree turns into LINQ expression trees, which are interpreted first and compiled to IL when they get hot. Discover: PowerShell finds out what ForEach-Object actually is: alias, function, cmdlet or application, in that order. Bind: the engine decides which value goes to which parameter. Run: the pipeline processor pushes objects through.

The important split is in the last column. The first stages are paid once per piece of code. Binding and running are paid per call and per object. Almost every slow script I see is slow because somebody moved work from the first two rows to the last two.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind Run" -->

# How I measured

<pre style="line-height:1.6">Engine   : PowerShell 7.7.1 on .NET 11
Machine  : Linux, 2 cores
Method   : median of several runs, after warm-up
Scripts  : all in the demo folder</pre>

<pre class="gap"><span class="dim">PS C:\&gt;</span> <span class="hi">Show-Comparison ([ordered]@{</span>
<span class="hi">     'Candidate A' = { ... }</span>
<span class="hi">     'Candidate B' = { ... }</span>
<span class="hi">})</span></pre>

<p class="gap">Compare the ratios. The milliseconds on your machine will differ.</p>

<!--
Before I show any number: how did I measure? Each candidate runs a couple of times as warm-up, because, as we are about to see, the first runs of any PowerShell code go through an interpreter. Then I take the median of several runs, not the average, because one garbage collection can ruin an average.

The helper is about twenty lines of PowerShell and it is in the demo folder.

Please take home the ratios, not the milliseconds. If something is forty times slower on my box it will not be exactly forty times on yours, but it will be slower for the same reason.

One warning: Measure-Command around a single run is the most popular way to fool yourself.

Presenter: if you replace the numbers with your own machine, update this slide and the charts.

Timing: 1 minute.
-->

---

<!-- _footer: "**Parse** Compile Discover Bind Run" -->

# Argument mode and expression mode

<div class="cols">
<div>

<pre style="font-size:29.3px"><span class="dim">PS C:\&gt;</span> <span class="hi">Write-Output</span> <span class="hot">2+2</span>
2+2</pre>

<pre class="gap small">Kind    Text
----    ----
Generic Write-Output
<span class="hot">Generic 2+2</span></pre>

</div>
<div>

<pre style="font-size:29.3px"><span class="dim">PS C:\&gt;</span> <span class="hot">2+2</span>
4</pre>

<pre class="gap small">Kind   Text
----   ----
<span class="hot">Number 2</span>
<span class="hot">Plus   +</span>
<span class="hot">Number 2</span></pre>

</div>
</div>

<p class="gap">The start of a statement decides the mode. ( ), $( ) and @( ) go back to expression mode.</p>

<!--
PowerShell is a shell and a programming language at the same time, and the price of that is two parsing modes.

If a statement starts with something that looks like a command, everything after it is an argument, and 2+2 is just text. If it starts with a number, a variable, a quote, a parenthesis, we are in expression mode and it is maths.

This explains a whole family of questions. Why does Write-Host "a" + "b" print the plus sign? Argument mode. Why do I need parentheses around Get-Date in the middle of a command line? To get back into expression mode.

Second point: the parser reads the complete file first. That is why a syntax error on line 900 stops line 1, and why you cannot hide PowerShell 7 syntax in an if-block in a file that 5.1 has to run. The if is a runtime thing, the syntax error is a parse time thing. We hit that ourselves in demo 5, where the clean block sits in a string.

Timing: 2 minutes.
-->

---

<!-- _footer: "**Parse** Compile Discover Bind Run" -->

# The AST of one line

<div class="cols">
<div style="flex: 0 0 640px">

<pre style="font-size:19.3px">ScriptBlockAst
  NamedBlockAst
    PipelineAst
      CommandExpressionAst
        BinaryExpressionAst          <span class="dim">1..3</span>
      CommandAst
        StringConstantExpressionAst  <span class="dim">ForEach-Object</span>
        ScriptBlockExpressionAst
          <span class="hot">ScriptBlockAst</span>
            NamedBlockAst            <span class="dim">$_ * 2</span></pre>

</div>
<div>

<p class="sub">Find every += in a script</p>

<pre style="font-size:19.3px">$ast.FindAll({
  $args[0].Operator -eq
    'PlusEquals'
}, $true)</pre>

</div>
</div>

<!--
This is the tree for our line, slightly trimmed. Every script block you have ever written carries one of these. Just type { some code }.Ast and it is there.

Look at the script block argument of ForEach-Object. It is a full ScriptBlockAst nested in the outer one. The parser has completely analysed it, but nobody has run it. That is what makes script blocks so powerful: they are code that you can hand around, inspect and invoke later.

And because it is a tree of .NET objects, you can query it. FindAll takes a predicate and walks the tree. That is the basis for PSScriptAnalyzer, for tab completion, for the syntax-aware editor features, and for the little linter we are going to run now.

No regular expressions on source code, please. The parser is public and it is right there.

Timing: 1 minute, then the demo.
-->

---

<!-- _class: demo -->
<!-- _footer: "**Parse** Compile Discover Bind Run" -->

# Demo: parser and linter

./01-Parser.ps1<br>./02-AstAnalysis.ps1

- One Generic token, or Number, Plus, Number
- A broken last line stops the first line
- A small linter on a slow report script

<!--
Script: 01-Parser.ps1, regions 1.1 to 1.3. Region 1.4 is optional, it shows that parsing a 5 KB module takes under a millisecond.

Then 02-AstAnalysis.ps1. Run region 2.1 to load the function, then 2.2.

Things to say:
- In 1.1, point at the Kind column. Two times the same three characters, completely different tokens.
- In 1.3, say out loud: line 1 is fine, and still it does not run.
- In 2.2, let the audience read the findings. Ask: which one of these would you fix first? Remember the answers, we come back to this script at the end. Most people say the += on line 22. They are wrong, and demo 7 proves it.

Timing: 4 minutes.
-->

---

<!-- _footer: "Parse **Compile** Discover Bind Run" -->

# Interpreted first, compiled later

<pre style="margin-bottom:37.3px">Before first call : not compiled yet
After call  1     : interpreted
After call  2     : interpreted
After call 32     : interpreted
After call 33     : interpreted
<span class="hot">After call 34     : compiled to IL</span></pre>

| Unit | Counter | Compiled |
|---|---|---|
| Script block | 32 calls | The whole block |
| Loop | 16 iterations | Only the loop |

<p class="dim" style="font-size:17.3px;margin-top:21.3px">LightCompiler.cs, Compiler.cs, v7.7.1</p>

<!--
People say PowerShell is an interpreted language. That is half true.

The compiler turns the AST into LINQ expression trees. Compiling those to IL is expensive, and most script code runs exactly once, so the engine starts with a lightweight interpreter. This comes from the Dynamic Language Runtime, and it has been this way since PowerShell 3.

There is a counter on every script block. It starts at 32. When it runs out, the engine queues a compile on a thread pool thread and keeps interpreting in the meantime. The next call after the compile is done uses the compiled version.

A script that calls nothing 32 times but has one big loop would never benefit, so loops have their own counter of 16 iterations. When that fires, only the loop is compiled and swapped in while the script is running.

Consequence one: benchmarks without warm-up measure the interpreter. Consequence two: short scripts never see compiled code at all, and that is fine.

These are private implementation details. The numbers are straight from the source of 7.7.1, but do not build on them.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse **Compile** Discover Bind Run" -->

# Set-Variable in code that never runs

<div class="cols">
<div style="flex: 0 0 567px">

<pre style="font-size:20.7px">function Get-SumSlow {
  $sum = 0
  for ($i = 0; $i -lt 200000; $i++) {
    $sum += $i
  }
  <span class="hot">if ($false) {</span>
    <span class="hot">Set-Variable neverRuns 1</span>
  <span class="hot">}</span>
  $sum
}</pre>

</div>
<div>

<pre style="font-size:18.7px">Test                MedianMs
----                --------
No Set-Variable        21.48
<span class="hot">Set-Variable          101.15</span></pre>

<pre class="gap" style="font-size:18.7px">Function    VariableSlots
--------    -------------
Get-SumFast sum, i
<span class="hot">Get-SumSlow (none)</span></pre>

</div>
</div>

<p class="gap" style="font-size:19.3px">Also: New-Variable, Remove-Variable, Set-PSBreakpoint, dot-sourcing, $private:</p>

<!--
This is my favourite one in the whole session, because it looks impossible.

Two identical functions. One has a Set-Variable call inside if ($false). It never runs. And the function is almost five times slower.

Why? Before compiling, PowerShell does variable analysis. If it can see all the assignments, it gives each local variable a numbered slot in a tuple, which is a fast typed field access. But commands like Set-Variable create variables by name at runtime, and the compiler cannot know which. So the moment the analyser sees that command name in the tree, it gives up optimising the entire script block and falls back to a dictionary per scope.

It looks at the name in the tree. It does not care whether the line runs.

The list on the slide is literally a string array in the engine source, called pessimizing cmdlets. Dot-sourcing inside a function has the same effect, for the same reason: the dotted code can create any variable.

What to do: isolate it. Move the Set-Variable or the dot-source to its own small function or to the outer script, and keep it out of the script block that has your hot loop.

Presenter: the ratio moved between 4.7 and 8 over my runs. Do not promise an exact number.

Timing: 3 minutes.
-->

---

<!-- _footer: "Parse **Compile** Discover Bind Run" -->

# Large loops and generated code

<pre>Test                            MedianMs Relative
----                            -------- --------
290 statements in the loop         15.44 1.0x
<span class="hot">310 statements in the loop         73.68 4.8x</span></pre>

<pre class="gap" style="margin-top:42.7px">Test                            MedianMs Relative
----                            -------- --------
Same text, value as argument       18.65 1.0x
<span class="hot">New text every time               574.93 30.8x</span></pre>

<pre class="small" style="margin-top:37.3px"><span class="dim"># same text</span>   &amp; ([scriptblock]::Create('param($n) $n * 2')) $i
<span class="dim"># new text</span>    &amp; ([scriptblock]::Create("$i * 2"))</pre>

<!--
First: size. The engine counts statements in a loop. At 300 or more it does not even install the counter, so the loop stays in the interpreter forever. Same limit for a script block: more than 300 statements and it is never compiled as a whole. The two rows here do the same number of assignments, only sliced differently.

So refactoring a thousand-line script into functions is not only about readability. Small units can be compiled, big ones cannot.

Second: dynamic code. PowerShell keeps a cache of about a thousand parsed script blocks, with the text as the key. If you build code with string interpolation, every value gives a new text, so you pay parse, security scan and compile every time, and you flush the cache for everyone else.

If you come from SQL Server this should sound familiar. It is the plan cache, and this is an unparameterised query. Same disease, same cure: keep the text constant and pass the value as a parameter. It also closes a code injection hole, which is a nice bonus.

Timing: 1 minute.
-->

---

<!-- _class: demo -->
<!-- _footer: "Parse **Compile** Discover Bind Run" -->

# Demo: watch the tiers

./03-Compiler.ps1

- Call 33 queues the compile, call 34 uses it
- The slow function has no variable slots
- 290 statements and 310 statements
- One cached script block and a thousand new ones

<!--
Script: 03-Compiler.ps1.

3.1: I use reflection to look at private members of the script block. Say clearly: never ship this. Calls 1 to 33 say interpreted, call 34 says compiled to IL. The Start-Sleep is there because the compile happens in the background.

3.2: run the comparison first, let the number sink in, then show the VariableSlots table. Get-SumFast has sum and i. Get-SumSlow has none.

3.3: optional when you are short on time.

3.4: ask who writes Invoke-Expression with interpolated strings. Nobody will raise a hand. Everybody has one.

If 3.1 fails on a newer PowerShell because a private member moved, that is a teaching moment, and expected-output.txt has the recorded result.

Timing: 4 minutes.
-->

---

<!-- _footer: "Parse Compile **Discover** **Bind** Run" -->

# What the parameter binder does

<div class="cols">
<div>

<p class="sub">Once per call</p>

1. Find the command
2. Named arguments
3. Positional arguments
4. Dynamic parameters
5. Mandatory check
6. begin

</div>
<div>

<p class="sub">Once per pipeline object</p>

1. Restore the previous values
2. Bind, in <span class="hot">four passes</span>
3. Convert and validate
4. Pick the parameter set
5. Mandatory check
6. process

</div>
</div>

<pre class="gap" style="font-size:21.3px"><span class="dim">PS C:\&gt;</span> <span class="hi">Trace-Command -Name ParameterBinding -PSHost -Expression { ... }</span></pre>

<!--
Now we get to the part that surprises people the most: binding.

On the left is what happens once, when a command starts. Discovery first. That order, alias, function, cmdlet, application, is why somebody's profile can silently replace your cmdlet with a function. If it matters, use the module-qualified name.

Then named arguments, then positional ones with whatever is left, then dynamic parameters, because a cmdlet can only know those once it knows for instance which provider the path is on. Then the mandatory check.

On the right is what happens again for every single object in the pipeline. Restore, bind, convert, validate, resolve the parameter set, check mandatory. And only then your process block.

You do not have to believe me, because the engine will tell you. Trace-Command with the ParameterBinding source prints every decision. It is the most underused debugging tool in PowerShell. If you remember one command from today, take this one.

Timing: 2 minutes.
-->

---

<!-- _class: quiz -->
<!-- _footer: "Parse Compile Discover **Bind** Run" -->

# Quiz: which parameter set wins?

<pre style="font-size:21.3px">param(
  [Parameter(ValueFromPipeline, ParameterSetName = 'ByValue')]
  [datetime] $When,

  [Parameter(ValueFromPipelineByPropertyName, ParameterSetName = 'ByProperty')]
  [int] $Length
)

PS C:\&gt; <b>'2027-01-15' | Test-PipelineBinding</b></pre>

<p style="font-size:25.3px;margin-top:34.7px"><b>A</b> ByValue</p>

<p style="font-size:25.3px"><b>B</b> ByProperty</p>

<p style="font-size:25.3px"><b>C</b> Error, ambiguous set</p>

<!--
Give them ten seconds to read it. A string that looks like a date goes into the pipeline. One parameter takes a datetime by value. The other takes an int called Length, by property name.

Show of hands: A, B, C.

Most rooms go for A. Do not give the answer yet, move to the next slide.

Timing: 1 minute.
-->

---

<!-- _footer: "Parse Compile Discover **Bind** Run" -->

# Answer: B, ByProperty

| Pass | The binder tries | Our string |
|---|---|---|
| 1 | By value, no conversion | Not a datetime, skipped |
| <span class="hot">2</span> | <span class="hot">By property name, no conversion</span> | <span class="hot">Length is an int, 10, bound</span> |
| 3 | By value, with conversion | Set already eliminated |
| 4 | By property name, with conversion | Nothing left to bind |

<pre style="font-size:18.7px;margin-top:42.7px">BIND arg [2027-01-15] to param [When] SKIPPED
Parameter [Length] PIPELINE INPUT ValueFromPipelineByPropertyName NO COERCION
<span class="hot">BIND arg [10] to param [Length] SUCCESSFUL</span></pre>

<!--
The answer is B, and the reason is these four passes, always in this order.

Pass one: can I bind the object itself, without converting anything? A string is not a datetime. No.

Pass two: does the object have a property with the parameter name, and does that fit without conversion? Every string has a Length and it is an int. Bound. And with that, the parameter set is decided.

Pass three would have converted the string to a datetime perfectly well. But by then the ByValue set has been eliminated.

The three lines at the bottom are real trace output, trimmed.

Where does this bite in practice? Parameters called Name, Path, Id, Length or Count with ValueFromPipelineByPropertyName, fed with objects that happen to have such a property. It binds something, you get no error, and it is the wrong value.

[Your own story here: a time when a property name matched by accident and it cost you an afternoon.]

Design rule: be careful with generic names on by-property parameters, and test your function with a plain string in the pipeline.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse Compile Discover **Bind** Run" -->

# Cost of a function call

<p class="sub" style="margin-bottom:21.3px">Adding two numbers, 20,000 times</p>

<div class="bar-row"><p class="bar-name">Inline expression</p><div class="bar win" style="width:16px"></div><p class="bar-value">10 ms</p></div>

<div class="bar-row"><p class="bar-name">Simple function</p><div class="bar" style="width:392px"></div><p class="bar-value">235 ms, 24x</p></div>

<div class="bar-row"><p class="bar-name">Advanced function</p><div class="bar" style="width:563.3px"></div><p class="bar-value">338 ms, 35x</p></div>

<pre style="margin-top:48px">Per call : 12 to 17 microseconds</pre>

<!--
So what does all of that cost?

Same work three times: add two numbers, twenty thousand times. Inline it takes ten milliseconds. Through a simple function 235. Through an advanced function with mandatory, a type and a range validation 338.

Do the arithmetic: that is about 12 to 17 microseconds per call. For anything that touches a disk, a network or a database, you will never notice. Please do not remove CmdletBinding or validation from your public functions because of this slide.

But if the function is called for each row of a million-row file, that is twelve to seventeen seconds of doing nothing but binding.

So the pattern is: public function on the outside with all the validation you like, and a tight loop on the inside. Validate at the border, not in every room.

Timing: 1 minute.
-->

---

<!-- _class: demo -->
<!-- _footer: "Parse Compile **Discover** **Bind** Run" -->

# Demo: ask the engine

./04-Binding.ps1

- CommandDiscovery
- ParameterBinding
- The quiz, with the trace as proof
- MethodInvocation: which .NET overload was picked (7.6+)

<!--
Script: 04-Binding.ps1.

4.1 is short. Two lookups, one for each command.

4.2: scroll slowly. Read the capital words out loud: BIND NAMED, BIND POSITIONAL, DYNAMIC, MANDATORY PARAMETER CHECK, BeginProcessing. Point out how much work it is to turn one string into a string array.

4.3 and 4.4: this is the proof for the quiz. Find SKIPPED and SUCCESSFUL.

4.5: a newer trace source. In my tests it works in 7.6 and 7.7, and not in 7.4 or 7.5. It shows the overload PowerShell picked. In 5.1, Split with two pipe characters splits on each character, because .NET Framework only has the char array overload there. In 7 it picks the string overload. Same line, different result. It runs in a child process, because in 7.7.1 the trace keeps printing afterwards.

4.6: the numbers of the previous slide, only if someone doubts them.

Timing: 4 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Pipeline execution order

<div class="cols">
<div style="flex: 0 0 507px">

<pre><span class="dim">PS C:\&gt;</span> <span class="hi">1..2 | A | B</span>

[A] begin
[B] begin
<span class="hot">[A] process 1</span>
<span class="hot">[B] process 1</span>
[A] process 2
[B] process 2
[A] end
[B] end</pre>

</div>
<div>

<p class="sub">One thread, nested calls</p>

```text
A.process(1)
  write object
    B.process(1)
    return
  return
A.process(2)
  ...
```

</div>
</div>

<!--
Here is the mental model I want you to replace. Most people picture the pipeline as a conveyor belt, with commands working next to each other. It is not. By default there is one thread, and it is a chain of nested method calls.

When A writes an object, that write calls directly into the process block of B. When B writes, that calls C. Only when C returns does B continue, and only then A can go for the next object.

The trace on the right shows it: all begins first, then object 1 all the way through, then object 2, then the ends.

In the demo we count the frames on the actual .NET stack. One command gives one level. Put three filters in front and it is four levels, and thirty more stack frames.

This explains a lot. Why a pipeline uses so little memory: there is only one object in flight. Why Sort-Object and Group-Object break that: they have to collect everything until end. And why a slow Set-Something at the end of the line slows down your Get at the start.

For real parallelism you have to ask for it, with ForEach-Object -Parallel or thread jobs.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Select-Object -First and the end block

<pre>function Get-Row {
  begin   { Open-Connection }
  process { 1..100 }
  end     { Close-Connection }   <span class="hot"># skipped</span>
  clean   { Close-Connection }   <span class="hot"># always runs, 7.3+</span>
}</pre>

<pre class="gap"><span class="dim">PS C:\&gt;</span> <span class="hi">Get-Row | Select-Object -First 1</span></pre>

<p class="gap">Select-Object stops the producer with an internal exception.<br/>On 5.1 there is no clean block. Use try/finally outside the pipeline.</p>

<!--
If it is all nested calls, how can Select-Object -First stop a producer that is three levels up? The same way you unwind any call stack: with an exception. It is called StopUpstreamCommandsException, it is internal, and you never see it.

That is great for performance. Get-ChildItem -Recurse piped to Select-Object -First 1 stops after one file.

But the upstream commands are killed in the middle of their process block. Their end block never runs. So if you open a connection in begin and close it in end, and your user adds Select-Object -First 1, you leak a connection. In a loop you leak a lot of them.

PowerShell 7.3 added the clean block for exactly this. It always runs. Any function that owns a resource across begin and process should have one. It cannot write output to the pipeline, that is by design.

On 5.1 you do not have it, and you cannot even have the word in the file, because the parser will refuse the file.

One more thing that is not on the slide: put parentheses around the producer and streaming is gone. It runs completely, and then Select picks one.

The code on the slide is simplified, the demo uses Write-Host for the messages.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Cost per object

<p class="sub" style="margin-bottom:21.3px">Doubling 100,000 integers</p>

<div class="bar-row"><p class="bar-name">foreach</p><div class="bar win" style="width:23.3px"></div><p class="bar-value">10 ms</p></div>

<div class="bar-row"><p class="bar-name">&amp; { process { } }</p><div class="bar" style="width:140px"></div><p class="bar-value">62 ms, 6x</p></div>

<div class="bar-row"><p class="bar-name">filter</p><div class="bar" style="width:145.3px"></div><p class="bar-value">64 ms, 6x</p></div>

<div class="bar-row"><p class="bar-name">.ForEach()</p><div class="bar" style="width:524.7px"></div><p class="bar-value">232 ms, 22x</p></div>

<div class="bar-row"><p class="bar-name">ForEach-Object</p><div class="bar" style="width:550.7px"></div><p class="bar-value">243 ms, 23x</p></div>

<pre style="margin-top:37.3px">ForEach-Object : 2.4 microseconds per object</pre>

<!--
Five ways to do the same thing, a hundred thousand times.

The foreach statement is a language construct. The body is part of your compiled code. There is no script block to invoke, no parameter to bind.

The filter, and the anonymous version with ampersand and process, take part in the pipeline as a command. The engine pushes the object in and runs the compiled process block. Six times the cost of foreach.

ForEach-Object is a real cmdlet. For each object: bind InputObject, set dollar underscore, invoke your script block, collect the output. Twenty-three times. The team already made it a lot faster in 7.0, so on 5.1 expect it to look worse.

Notice the ForEach method. Many blog posts sell it as the fast option. On this version it costs about the same as the cmdlet, because it also invokes a script block for every item, and it collects everything in memory.

But look at the absolute number: 2.4 microseconds per object. If the block does a REST call of 50 milliseconds, this whole slide is noise. Streaming, readability and memory matter more. Use foreach when the body is tiny and the count is huge.

Timing: 1 minute.
-->

---

<!-- _class: demo -->
<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Demo: inside the pipeline

./05-Pipeline.ps1

- Order of begin, process and end
- The .NET stack with one and with four commands
- A producer that never reaches its end block
- One item is an Int32, two items are an array

<!--
Script: 05-Pipeline.ps1.

5.1: ask the room to predict the output before you run it.

5.2: one nested command against four, and total frames from 40 to 70.

5.3: streaming first. Point out that the Producer never prints end. Then the version with parentheses.

5.4: the clean block. On 5.1 this region does nothing. The function sits in a here-string, because 5.1 would refuse to parse the file. That is the callback to demo 1.

5.5: unrolling. A function that returns two things gives you an array, a function that returns one thing gives you the thing. Wrap the call in @( ) when you need an array. This is predictability, not performance, and it is probably the most common production bug in PowerShell.

5.6: the benchmark, if there is time.

Timing: 4 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Array += in 7.4 and 7.7

| Items | 7.4.13 | 7.7.1 | Gen 2 GCs, 7.7.1 |
|---|---:|---:|---:|
| 5,000 | 493 ms | 63 ms | 0 |
| 10,000 | 1,377 ms | 90 ms | 0 |
| 11,000 | 2,031 ms | 131 ms | <span class="hot">10</span> |
| 20,000 | 9,225 ms | 1,271 ms | <span class="hot">358</span> |
| 40,000 | 34,313 ms | 7,723 ms | <span class="hot">1,826</span> |

<pre style="margin-top:42.7px">85,000 bytes / 8 bytes per reference = about 10,600 items
Above that, every copy goes to the Large Object Heap</pre>

<!--
You have all heard that += on arrays is bad. And maybe you have also read that PowerShell 7.5 fixed it. Let us look at that.

In 7.4 it is painful from the start. In 7.7 the first ten thousand items take 90 milliseconds, which is about fifteen times better. So yes, a big improvement.

Now go from ten thousand to twenty thousand. Twice the work, fourteen times the time. That is worse than quadratic. What happened?

Look at the last column, the full garbage collections. At ten thousand there are zero. At eleven thousand there are ten. At twenty thousand there are 358.

An array of references needs 8 bytes per element. .NET puts every object of 85,000 bytes or more on the Large Object Heap. That is about 10,600 elements. From that point on, every single += allocates a new large object, and the Large Object Heap is only collected in generation 2, which is the most expensive one.

And the source code is honest about it: the fast path calls Array.Resize, which allocates a new array and copies.

So the documentation sentence that it no longer creates a new array is not what I see in the code or in the measurements.

The advice stays the same. Assign the output of the loop to a variable: $result = foreach (...) { ... }. Or use a generic List when the logic is more complicated.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# 200 lookups in 2,000 users

<pre>Test                      MedianMs
----                      --------
<span class="hot">Hashtable index               0.79</span>
foreach + if per lookup      53.93
Where-Object per lookup    1141.62</pre>

<pre style="margin-top:53.3px">$byId = @{}
foreach ($u in $users)   { $byId[$u.Id] = $u }
foreach ($id in $wanted) { $byId[$id] }</pre>

<!--
The micro-optimisations are fun, but this is where the hours are.

Joining two collections is the most common thing scripts do: users with groups, servers with owners, orders with customers. And the most common way to do it is a Where-Object inside a loop.

Two hundred lookups in two thousand users is four hundred thousand comparisons. With Where-Object that is more than a second. You can replace it with a foreach and an if, and get twenty times faster. Good. You feel clever.

But it is still four hundred thousand comparisons. Build a hashtable once, and each lookup is one step. Now we are over a thousand times faster than the original, and nothing about it is exotic.

If you know SQL Server, this is a nested loop scan against a hash join. The database picks that for you. In PowerShell, you are the query optimizer.

If the key is not unique, store a list per key, or use Group-Object with -AsHashTable.

Timing: 1 minute.
-->

---

<!-- _class: demo -->
<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Demo: the cost model

./06-CostModel.ps1

- Gen 2 collections between 10,000 and 11,000 items
- One pipeline for 2,000 objects, or 2,000 pipelines
- The lookup with a hashtable

<!--
Script: 06-CostModel.ps1.

6.1 first. The 40,000 line takes several seconds, use the silence. On 5.1 or 7.4 it takes much longer, so run this one in the newest 7 you have.

6.2 shows that assigning the loop output and List.Add are about the same here. On Windows with 7.3 or later, List.Add can look worse because of AMSI. We get to that in two slides.

6.3: an operator on the array, one pipeline, and two thousand pipelines. On my box 2, 39 and 138 milliseconds. The setup of a pipeline is what you pay in the last one.

6.4: the lookup.

6.5: optional, object creation. [pscustomobject] wins, Add-Member loses.

Before you start this demo, start 08-CompareEngines.ps1 in a second window. It needs about half a minute.

Timing: 3 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind Run" -->

# Windows PowerShell 5.1 and PowerShell 7

|   | 5.1 | 7 |
|---|---|---|
| Runtime | .NET Framework 4.x | .NET 8 (7.4), 10 (7.6), 11 (7.7) |
| JIT | One tier | Tiered |
| ForEach-Object | Original | Reworked in 7.0 |
| Array += | Generic path | Fast path since 7.5 |
| .NET method calls | Direct | <span class="hot">Reported to AMSI since 7.3 (Windows)</span> |
| Overloads | .NET Framework | More overloads, other matches |
| Cleanup | end | clean since 7.3 |

<!--
So what about 5.1 versus 7?

First what did not change. The architecture is the same: AST, expression trees, interpreter, compiler, binder, pipeline processor. Everything we did in the first forty minutes is the same story on 5.1.

What did change is the ground it stands on and a number of hot paths. The runtime went from .NET Framework to modern .NET. The engine itself is C# code, so every improvement in the JIT makes the engine faster without anybody touching PowerShell.

Then specific work. ForEach-Object was made about twice as fast in 7.0 according to the changelog. Group-Object and Import-Csv had big improvements in 6.1. Array += got the fast path in 7.5.

The overload line is about predictability. We saw it with Split. Newer .NET has more overloads, and PowerShell picks the best match, so the same line can call a different method.

And one line in this table goes the other way.

Timing: 1 minute.
-->

---

<!-- _footer: "Parse Compile Discover Bind Run" -->

# AMSI and .NET method calls

<pre>foreach ($i in 1..100000) {
  <span class="hot">$list.Add($i)</span>
}</pre>

<p class="sub" style="margin-top:42.7px">What the scanner receives for 'hello'.Contains('ell')</p>

```text
<System.String>.Contains(<ell>)
```

<pre style="margin-top:42.7px;line-height:1.6">Reported     : method calls, constructors
Not reported : -like, -replace, -join, +=, loops
Platform     : Windows, 7.3 and later</pre>

<!--
This is the one that explains the confusing blog posts, where List.Add suddenly loses from +=.

AMSI is the Antimalware Scan Interface. It has scanned script blocks since PowerShell 5. In 7.3 the team added something for method invocations. Attackers hide things in .NET calls, so now every method call with its arguments is reported just before it runs. The engine builds a string with the type, the method and the arguments, and passes it on.

For one call that is nothing. For a hundred thousand calls to List.Add, that is a hundred thousand strings and a hundred thousand calls into the scanner. How much it costs depends on your antivirus product and on the size of the arguments. Large strings hurt most.

My benchmarks ran on Linux, where this code is not compiled in. So my List.Add numbers look better than yours will on Windows. That is exactly why you must measure on the platform where you run.

What to do: in hot loops, use language features instead of methods. Assign the output of the loop. Use -join, -replace and -like. Outside hot loops, do not worry.

And no, switching off AMSI or excluding pwsh from Defender is not a performance tip. I work in security, I will find you.

Presenter: region 8.2 measures this. Run it on your Windows laptop in 5.1 and in 7, and compare the ratio between the two rows.

Timing: 2 minutes.
-->

---

<!-- _footer: "Parse Compile Discover Bind Run" -->

# The same benchmark per version

| Median, ms | 5.1 | 7.4.13 | 7.6.5 | 7.7.1 |
|---|---:|---:|---:|---:|
| Array += (10k) | [\_\_] | 1,141 | 69 | 71 |
| Where-Object (50k) | [\_\_] | 435 | 239 | 247 |
| ForEach-Object (50k) | [\_\_] | 170 | 315 | 245 |
| Function call (20k) | [\_\_] | 236 | 231 | 247 |
| Group-Object (10k) | [\_\_] | 120 | 130 | 123 |
| Tight loop (300k) | [\_\_] | 27 | 23 | 23 |

<!--
Presenter: before the session, run 08-CompareEngines.ps1 on your Windows laptop and replace ALL columns with those results, so every number comes from the same machine. The 5.1 column could not be measured on Linux, so it is still a placeholder.

Live: switch to the window where 08-CompareEngines.ps1 has been running and show the table there.

What to say with the numbers that are here: the same benchmark file runs in every engine that is installed.

The big jump is array +=, between 7.4 and 7.6. That is the 7.5 change.

Most of the other rows are close together. Function calls cost the same in all of them, because the binder does the same work.

And ForEach-Object is a bit faster on 7.4 on this machine than on the newer versions. I saw that in repeated runs. I do not have an explanation, and I would not generalise it from one machine. But it is a good reminder: a newer version is not faster in every row.

Timing: 2 minutes.
-->

---

<!-- _class: results -->
<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# The slow report script

<div class="cols">
<div style="flex: 0 0 640px">

<pre style="font-size:18.7px;width:640px">$report = @()
foreach ($customer in $Customers) {
  $Orders |
    Where-Object { $_.CustomerId -eq
                   $customer.Id } |
    ForEach-Object {
      $total += Get-LineTotal -Order $_
      $count++
    }
  $row = New-Object psobject
  $row | Add-Member ...
  $report += $row
}</pre>

</div>
<div>

* <span class="sub">Original</span>1,939 ms
* <span class="sub">+= replaced by a List</span>1,974 ms
* <span class="sub">One pass, hashtable</span><span class="hot">2.9 ms</span>

</div>
</div>

200 customers x 2,000 orders

<!--
Here is the report from demo 2. The numbers on the right come in one click at a time.

Remember what the linter found, and remember what most of you wanted to fix. Click. The original takes almost two seconds.

Click. We replace the += with a List, like every blog post tells us. 1,974 milliseconds. That is the same number, plus noise. There are only two hundred rows in the report. The += was never the problem.

Click. We use the model. Where does work happen per object? Two hundred customers times two thousand orders, four hundred thousand objects pushed through Where-Object, to find two thousand matches. So we turn it around: walk the orders once, add up per customer in a hashtable, then walk the customers once. No pipeline and no function call in the hot loop. Three milliseconds.

[Your own story here: a client script that ran for hours, and what it turned out to be.]

A linter finds suspects. A measurement finds the culprit.

Timing: 2 minutes, then the demo.
-->

---

<!-- _class: demo -->
<!-- _footer: "Parse Compile Discover Bind **Run**" -->

# Demo: fix it and prove it

./07-FixTheScript.ps1

- The first, cold run
- Three versions of the same script
- Compare-Object on the output

<!--
Script: 07-FixTheScript.ps1.

7.2 shows the script and one cold run. On my box the cold run is five seconds and the warm median two. Part of that is the interpreter from the compile section, in real life.

7.3 is the comparison of the three versions.

7.4 is the one that people skip. Faster is worthless when the result is wrong. Compare both outputs, always.

Timing: 2 minutes.
-->

---

<!-- _class: rules -->
<!-- _footer: "Parse Compile Discover Bind Run" -->

# What to remember

1. Measure warm code, use the median
2. Keep commands out of hot loops
3. Keep script blocks small and their text constant
4. Use Trace-Command before you guess
5. Close resources in clean
6. Fix the algorithm first

<!--
Six rules. None of them are tips to memorise, they all follow from what we saw in the engine.

Measure warm, because of the interpreter. Keep commands out of hot loops, because of the binder. Keep script blocks small and static, because of the compiler. Trace before you guess, because the engine will tell you. Use clean, because the pipeline is a call stack that can be unwound. And fix the algorithm first, because nothing else gives you a factor of six hundred.

And one that is not on the slide. Readable code that takes 200 milliseconds is finished code. Do not optimise what nobody is waiting for.

Timing: 1 minute.
-->

---

<!-- _class: closing -->
<!-- _footer: "" -->
<!-- _paginate: false -->

# Questions

<pre style="font-size:25.3px"><span class="dim">PS C:\&gt;</span> <span class="hi">Trace-Command -Name ParameterBinding -PSHost -Expression {</span>
<span class="hi">     your command here }</span></pre>

<p style="font-size:22.7px"><b>Sander Stad</b><br/>Masterminds Group<br/>Demos and slides: [repository link]</p>

<!--
Thank you. Questions?

Timing: 2 minutes.

Questions you can expect:

Is ForEach-Object -Parallel the answer? Only when the work per item is much bigger than the cost of a runspace. For network calls yes, for arithmetic no.

Should I write it in C# with Add-Type? If the hot loop is pure computation and it really matters, yes. You skip the binder and the dynamic call sites. First check whether a hashtable solves it.

Do type constraints make loops faster? Sometimes. They mostly buy you predictability, because a conversion happens on every assignment. Measure it.

Does the order of parameters or [CmdletBinding()] matter? CmdletBinding costs a few microseconds per call. Keep it on public functions.

Where can I read more? The PowerShell repository on GitHub. Good starting points are Compiler.cs, VariableAnalysis.cs, CmdletParameterBinderController.cs and MshCommandRuntime.cs. And the page "PowerShell scripting performance considerations" on Microsoft Learn.

Presenter: put your repository link on this slide.
-->

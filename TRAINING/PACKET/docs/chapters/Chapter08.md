---
marp: true
theme: default
paginate: true
---

# **Chapter 08 — SystemVerilog Assertions (SVA)**

---

# **Why Assertions?**
- Catch bugs early  
- Document design intent  
- Improve debug efficiency  

---

# **Immediate Assertions**

`systemverilog
assert (a == b) else The term '`powershell' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term '`powershell' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term '`powershell' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term '`powershell' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:38 char:4
+ ---
+    ~
Missing expression after unary operator '-'.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:42 char:1
+ ```powershell
+ ~~~~~~~~~~~~~
Unexpected token '```powershell' in expression or statement.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:74 char:4
+ ---
+    ~
Missing expression after unary operator '-'.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:78 char:1
+ ```powershell
+ ~~~~~~~~~~~~~
Unexpected token '```powershell' in expression or statement.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:109 char:4
+ ---
+    ~
Missing expression after unary operator '-'.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:113 char:1
+ ```powershell
+ ~~~~~~~~~~~~~
Unexpected token '```powershell' in expression or statement.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:151 char:4
+ ---
+    ~
Missing expression after unary operator '-'.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:155 char:1
+ ```powershell
+ ~~~~~~~~~~~~~
Unexpected token '```powershell' in expression or statement.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:38 char:3
+ ---
+   ~
The '--' operator works only on variables or on properties.

At C:\Users\surya\sv_cource_contest\TRAINING\chapter2.ps1:74 char:3
+ ---
+   ~
The '--' operator works only on variables or on properties.

Not all parse errors were reported.  Correct the reported errors and try again. The term 'tail' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. System.Management.Automation.ParseException: At line:54 char:4
+ "@ Write-File "$root\docs\chapters\Chapter01.md" $chapter01
+    ~~~~~~~~~~
Unexpected token 'Write-File' in expression or statement.
   at System.Management.Automation.Runspaces.PipelineBase.Invoke(IEnumerable input)
   at Microsoft.PowerShell.Executor.ExecuteCommandHelper(Pipeline tempPipeline, Exception& exceptionThrown, ExecutionOptions options) System.Management.Automation.ParseException: At line:1 char:1
+ @ Write-File "$root\docs\chapters\Chapter01.md" $chapter01
+ ~
Unrecognized token in source text.
   at System.Management.Automation.Runspaces.PipelineBase.Invoke(IEnumerable input)
   at Microsoft.PowerShell.Executor.ExecuteCommandHelper(Pipeline tempPipeline, Exception& exceptionThrown, ExecutionOptions options) At C:\Users\surya\sv_cource_contest\TRAINING\chapter1.ps1:1 char:14
+ $chapter01 = @"
+              ~~
The string is missing the terminator: "@. At C:\Users\surya\sv_cource_contest\TRAINING\chapter1.ps1:1 char:14
+ $chapter01 = @"
+              ~~
The string is missing the terminator: "@. At C:\Users\surya\sv_cource_contest\TRAINING\chapter1.ps1:1 char:14
+ $chapter01 = @"
+              ~~
The string is missing the terminator: "@. At C:\Users\surya\sv_cource_contest\TRAINING\chapter1.ps1:1 char:14
+ $chapter01 = @"
+              ~~
The string is missing the terminator: "@. The term 'less' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'TEST' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VSIM_FLAGS' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'SIM' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VSIM_FLAGS' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'SIM' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VLOG' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'TEST' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VSIM_FLAGS' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'SIM' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VSIM_FLAGS' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'SIM' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VLOG' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'TEST' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VSIM_FLAGS' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'SIM' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VSIM_FLAGS' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'SIM' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'VLOG' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'which' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'Write-File' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'Write-File' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. File C:\Users\surya\sv_cource_contest\TRAINING\setup_packet_repo.ps1 cannot be loaded because running scripts is disabled on this system. For more information, see about_Execution_Policies at https:/go.microsoft.com/fwlink/?LinkID=135170. The term 'setup_packet_repo.ps1' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'vi' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'vim' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again. The term 'gvim' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.("Mismatch");
property p_valid;
  @(posedge clk) valid |-> ready;
endproperty

assert property(p_valid);

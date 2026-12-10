$ErrorActionPreference = "Stop"
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

function Get-Window($name) {
    $root = [System.Windows.Automation.AutomationElement]::RootElement
    $cond = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::NameProperty, $name)
    return $root.FindFirst([System.Windows.Automation.TreeScope]::Children, $cond)
}

function Test-Score($score, $expected) {
    $win = Get-Window "鎴愮哗鍒ゅ畾"
    if ($null -eq $win) { throw "鎵句笉鍒颁富绐楀彛" }

    $editCond = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
        [System.Windows.Automation.ControlType]::Edit)
    $edit = $win.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $editCond)
    if ($null -eq $edit) { throw "鎵句笉鍒拌緭鍏ユ" }
    $edit.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).SetValue($score)

    $btnCond = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::NameProperty, "鍒?瀹?)
    $btn = $win.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $btnCond)
    if ($null -eq $btn) { throw "鎵句笉鍒版寜閽? }
    $btn.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()

    Start-Sleep -Milliseconds 1200

    $dialog = Get-Window "鍒ゅ畾缁撴灉"
    if ($null -eq $dialog) { throw "鍒嗘暟 $score 娌″脊鍑虹粨鏋滄" }

    $textCond = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
        [System.Windows.Automation.ControlType]::Text)
    $texts = $dialog.FindAll([System.Windows.Automation.TreeScope]::Descendants, $textCond)
    $all = (($texts | ForEach-Object { $_.Current.Name }) -join "|")
    Write-Output "  $score -> 寮圭獥鍐呭锛?all"

    if ($all -notmatch [regex]::Escape($expected)) {
        throw "鏈熸湜 $expected锛屽疄闄呭脊鍑?$all"
    }

    $okCond = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::NameProperty, "纭畾")
    $ok = $dialog.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $okCond)
    if ($ok) {
        $ok.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
    }
    Start-Sleep -Milliseconds 500
}

Test-Score "59" "涓嶅強鏍?
Test-Score "60" "鍙婃牸"
Test-Score "100" "鍙婃牸"

Write-Output "PASS UI 鍒ゅ畾锛?9 涓嶅強鏍?/ 60 鍙婃牸 / 100 鍙婃牸"
exit 0

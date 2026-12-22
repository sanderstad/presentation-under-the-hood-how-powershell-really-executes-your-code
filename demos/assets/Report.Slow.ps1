# Typical script that "used to be fine". Returns revenue per customer.
param($Customers, $Orders)

function Get-LineTotal {
    [CmdletBinding()]
    param([Parameter(Mandatory)] $Order)
    $Order.Quantity * $Order.Price
}

$report = @()
foreach ($customer in $Customers) {
    $total = 0
    $count = 0
    $Orders | Where-Object { $_.CustomerId -eq $customer.Id } | ForEach-Object {
        $total += Get-LineTotal -Order $_
        $count++
    }
    $row = New-Object psobject
    $row | Add-Member -MemberType NoteProperty -Name Customer -Value $customer.Name
    $row | Add-Member -MemberType NoteProperty -Name Orders -Value $count
    $row | Add-Member -MemberType NoteProperty -Name Revenue -Value $total
    $report += $row
}
$report

# Same result. Walk each collection once, keep the hot loop free of commands.
param($Customers, $Orders)

$totals = @{}
$counts = @{}
foreach ($order in $Orders) {
    $id = $order.CustomerId
    $totals[$id] += $order.Quantity * $order.Price
    $counts[$id] += 1
}
foreach ($customer in $Customers) {
    [pscustomobject]@{
        Customer = $customer.Name
        Orders   = [int]$counts[$customer.Id]
        Revenue  = [int]$totals[$customer.Id]
    }
}

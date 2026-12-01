<# Day 1 part 2
 #  find the three least common items; return their product
#>

# $ItemIds = Get-Content 01example.txt
$ItemIds = Get-Content 01input.txt

$ItemCounts = @{}
$ItemIds | ForEach-Object { $ItemCounts[$_]++ }
# Write-Output $ItemCounts

$CountTable = @()
foreach ($k in $ItemCounts.Keys) {
    $CountTable += [PSCustomObject]@{Id=[int]$k; Value=$ItemCounts[$k]}
}

$SortedTable = $CountTable | Sort-Object -Property Value
# Write-Output ($SortedTable | Format-Table)

Write-Output ($SortedTable[0].Id * $SortedTable[1].Id * $SortedTable[2].Id)

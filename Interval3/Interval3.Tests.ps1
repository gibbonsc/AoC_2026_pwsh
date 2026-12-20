BeforeAll {
    . './Interval3.ps1'
}

Describe "Trace-Index tests" {
    It "offset 5 index <Index>" -ForEach @(
        @{ Index = 0; want = '0' }
        @{ Index = 4; want = '4' }
        @{ Index = 5; want = '0, 0, 5, 5' }
        @{ Index = 6; want = '1, 2, 6, 7' }
        @{ Index = 7; want = '1, 2, 6, 7' }
        @{ Index = 8; want = '2, 4, 8, 10' }
        @{ Index = 9; want = '2, 4, 8, 10' }
        @{ Index = 10; want = '2, 4, 8, 10' }
        @{ Index = 11; want = '3, 6, 11, 14' }
        @{ Index = 12; want = '3, 6, 11, 14' }
        @{ Index = 13; want = '3, 6, 11, 14' }
        @{ Index = 14; want = '3, 6, 11, 14' }
        @{ Index = 15; want = '4, 8, 15, 19' }
        @{ Index = 19; want = '4, 8, 15, 19' }
        @{ Index = 20; want = '5, 10, 20, 25' }
    ) {
        $got = Trace-Index 5 $Index
        $got | Should -Be $want
    }
}

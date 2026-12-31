ballPtr:                    ; 8 positions per picture
        DW ballPix+660,ballPix+670,ballPix+680,ballPix+690,ballPix+700,ballPix+710,ballPix+720,ballPix+730
        DW ballPix+740,ballPix+754,ballPix+768,ballPix+782,ballPix+796,ballPix+810,ballPix+824,ballPix+838
        DW ballPix+852,ballPix+870,ballPix+888,ballPix+906,ballPix+924,ballPix+942,ballPix+960,ballPix+978
        DW ballPix+996,ballPix+1029,ballPix+1062,ballPix+1095,ballPix+1128,ballPix+1161,ballPix+1194,ballPix+1227
        DW ballPix+1260,ballPix+1260,ballPix+1299,ballPix+1299,ballPix+1338,ballPix+1338,ballPix+1377,ballPix+1377
        DW ballPix+1416,ballPix+1416,ballPix+1467,ballPix+1467,ballPix+1518,ballPix+1518,ballPix+1569,ballPix+1569
        DW ballPix+1620,ballPix+1620,ballPix+1704,ballPix+1704,ballPix+1788,ballPix+1788,ballPix+1872,ballPix+1872
        DW ballPix+1956,ballPix+1956,ballPix+2056,ballPix+2056,ballPix+2156,ballPix+2156,ballPix+2256,ballPix+2256
        DW ballPix+0,ballPix+0,ballPix+165,ballPix+165,ballPix+330,ballPix+330,ballPix+495,ballPix+495
        DW ballPix+6408,ballPix+6418,ballPix+6428,ballPix+6438,ballPix+6448,ballPix+6458,ballPix+6468,ballPix+6478
        DW ballPix+6488,ballPix+6502,ballPix+6516,ballPix+6530,ballPix+6544,ballPix+6558,ballPix+6572,ballPix+6586
        DW ballPix+6600,ballPix+6600,ballPix+6618,ballPix+6618,ballPix+6636,ballPix+6636,ballPix+6654,ballPix+6654
        DW ballPix+6672,ballPix+6672,ballPix+6705,ballPix+6705,ballPix+6738,ballPix+6738,ballPix+6771,ballPix+6771
        DW ballPix+6804,ballPix+6804,ballPix+6843,ballPix+6843,ballPix+6882,ballPix+6882,ballPix+6921,ballPix+6921
        DW ballPix+6960,ballPix+6960,ballPix+7011,ballPix+7011,ballPix+7062,ballPix+7062,ballPix+7113,ballPix+7113
        ALIGN 256
ballSize:                   ; radius 0..16 -> picture, then the same for glows
        DB 0,0,0,1,2,3,4,4,5,5,6,6,7,7,7,8,8
        DB 9,9,9,10,11,12,13,13,14,14,14,14,14,14,14,14,14
ballInfo:                   ; radius
        DB 2, 3, 4, 5, 6, 8, 10, 12, 16, 2, 3, 4, 5, 6, 8
ballKind:                   ; way from the mask to the picture
        DW 2356,4052
        ASSERT high ballSize == high $
ballPix: INCBIN "sprites.bin"
        ALIGN 256
RUNS:   INCBIN "runs.bin"

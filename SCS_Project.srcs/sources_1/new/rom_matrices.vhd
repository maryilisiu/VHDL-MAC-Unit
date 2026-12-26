library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity rom_matrices is
  Port (
     clk: in std_logic;
     --avem 4 setuir de matrici -> 8 matrice de stocat si tre sa stocam
     --val fiecarui element din cele 2 matrice
     --set 1 => 2 matrice 2x2 => 8 el
     --set 2 => 2 matrice 3x3 => 18 el
     --set 3 => 2 matrice 4x4 => 32 el
     --set 4 => 2 matrice 16x16 => 512 el
     --total 570 elemente de retinut in rom => adresele sunt de 10 bits
     addrs: in std_logic_vector(9 downto 0);
     
     --data out este fiecare element din matricea dorita
     --din rom scoatem element cu element, nu toata matricea o data
     data_out: out std_logic_vector(31 downto 0)
   );
end rom_matrices;

architecture Behavioral of rom_matrices is

--adica 570 elemente si fiecare element e pe 32 bits
type rom_type is array (0 to 569) of std_logic_vector(31 downto 0);

constant ROM: rom_type :=
(
  --TEST 1 2X2
    --Matrix A 2x2 [[1,2], [3,4]]
      0 => x"00000001",
      1 => x"00000002",
      2 => x"00000003",
      3 => x"00000004",
    --Matrix A 2x2 [[5,6], [7,8]]
      4 => x"00000005",
      5 => x"00000006",
      6 => x"00000007",
      7 => x"00000008",
     
     
  --TEST 2 3X3
    --Matrix A 3x3 [[1,-2,3], [4,0,-1], [2,5,1]]
        8  => x"00000001",
        9  => x"FFFFFFFE",
        10 => x"00000003",
        11 => x"00000004",
        12 => x"00000000",
        13 => x"FFFFFFFF",
        14 => x"00000002",
        15 => x"00000005",
        16 => x"00000001",
    --Matrix B 3x3 [[2  1  0], [-1  3  2], [4 -2  1]]   
        17 => x"00000002",
        18 => x"00000001",
        19 => x"00000000",
        20 => x"FFFFFFFF",
        21 => x"00000003",
        22 => x"00000002",
        23 => x"00000004",
        24 => x"FFFFFFFE",
        25 => x"00000001",
    
    
  --TEST 3 4X4    
    --Matrix A 4x4 [[1  2  3  4], [5  6  7  8], [9 10 11 12] [13 14 15 16]]
        26 => x"00000001",
        27 => x"00000002",
        28 => x"00000003",
        29 => x"00000004",

        30 => x"00000005",
        31 => x"00000006",
        32 => x"00000007",
        33 => x"00000008",

        34 => x"00000009",
        35 => x"0000000A",
        36 => x"0000000B",
        37 => x"0000000C",

        38 => x"0000000D",
        39 => x"0000000E",
        40 => x"0000000F",
        41 => x"00000010",
        
    --Matrix B 4x4 [[1 0 0 0], [0 1 0 0], [0 0 1 0] [0 0 0 1]] 
        42 => x"00000001",
        47 => x"00000001",
        52 => x"00000001",
        57 => x"00000001",  

  --TEST 4 16X16
  
    -- Matrix A: 16x16 Identity Matrix
        -- Diagonal elements = 1
        -- All other elements = 0

        58  => x"00000001",
        75  => x"00000001",
        92  => x"00000001",
        109 => x"00000001",
        126 => x"00000001",
        143 => x"00000001",
        160 => x"00000001",
        177 => x"00000001",
        194 => x"00000001",
        211 => x"00000001",
        228 => x"00000001",
        245 => x"00000001",
        262 => x"00000001",
        279 => x"00000001",
        296 => x"00000001",
        313 => x"00000001",

        -- Matrix B: 16x16
        -- B(r,c) = r - c
        -- Row-major storage

        -- Row 0
        315 => x"FFFFFFFF",
        316 => x"FFFFFFFE",
        317 => x"FFFFFFFD",
        318 => x"FFFFFFFC",
        319 => x"FFFFFFFB",
        320 => x"FFFFFFFA",
        321 => x"FFFFFFF9",
        322 => x"FFFFFFF8",
        323 => x"FFFFFFF7",
        324 => x"FFFFFFF6",
        325 => x"FFFFFFF5",
        326 => x"FFFFFFF4",
        327 => x"FFFFFFF3",
        328 => x"FFFFFFF2",
        329 => x"FFFFFFF1",

        -- Row 1
        330 => x"00000001",
        332 => x"FFFFFFFF",
        333 => x"FFFFFFFE",
        334 => x"FFFFFFFD",
        335 => x"FFFFFFFC",
        336 => x"FFFFFFFB",
        337 => x"FFFFFFFA",
        338 => x"FFFFFFF9",
        339 => x"FFFFFFF8",
        340 => x"FFFFFFF7",
        341 => x"FFFFFFF6",
        342 => x"FFFFFFF5",
        343 => x"FFFFFFF4",
        344 => x"FFFFFFF3",
        345 => x"FFFFFFF2",

        -- Row 2
        346 => x"00000002",
        347 => x"00000001",
        349 => x"FFFFFFFF",
        350 => x"FFFFFFFE",
        351 => x"FFFFFFFD",
        352 => x"FFFFFFFC",
        353 => x"FFFFFFFB",
        354 => x"FFFFFFFA",
        355 => x"FFFFFFF9",
        356 => x"FFFFFFF8",
        357 => x"FFFFFFF7",
        358 => x"FFFFFFF6",
        359 => x"FFFFFFF5",
        360 => x"FFFFFFF4",
        361 => x"FFFFFFF3",

        -- Row 3
        362 => x"00000003",
        363 => x"00000002",
        364 => x"00000001",
        366 => x"FFFFFFFF",
        367 => x"FFFFFFFE",
        368 => x"FFFFFFFD",
        369 => x"FFFFFFFC",
        370 => x"FFFFFFFB",
        371 => x"FFFFFFFA",
        372 => x"FFFFFFF9",
        373 => x"FFFFFFF8",
        374 => x"FFFFFFF7",
        375 => x"FFFFFFF6",
        376 => x"FFFFFFF5",
        377 => x"FFFFFFF4",

        -- Row 4
        378 => x"00000004",
        379 => x"00000003",
        380 => x"00000002",
        381 => x"00000001",
        383 => x"FFFFFFFF",
        384 => x"FFFFFFFE",
        385 => x"FFFFFFFD",
        386 => x"FFFFFFFC",
        387 => x"FFFFFFFB",
        388 => x"FFFFFFFA",
        389 => x"FFFFFFF9",
        390 => x"FFFFFFF8",
        391 => x"FFFFFFF7",
        392 => x"FFFFFFF6",
        393 => x"FFFFFFF5",

        -- Row 5
        394 => x"00000005",
        395 => x"00000004",
        396 => x"00000003",
        397 => x"00000002",
        398 => x"00000001",
        400 => x"FFFFFFFF",
        401 => x"FFFFFFFE",
        402 => x"FFFFFFFD",
        403 => x"FFFFFFFC",
        404 => x"FFFFFFFB",
        405 => x"FFFFFFFA",
        406 => x"FFFFFFF9",
        407 => x"FFFFFFF8",
        408 => x"FFFFFFF7",
        409 => x"FFFFFFF6",

        -- Row 6
        410 => x"00000006",
        411 => x"00000005",
        412 => x"00000004",
        413 => x"00000003",
        414 => x"00000002",
        415 => x"00000001",
        417 => x"FFFFFFFF",
        418 => x"FFFFFFFE",
        419 => x"FFFFFFFD",
        420 => x"FFFFFFFC",
        421 => x"FFFFFFFB",
        422 => x"FFFFFFFA",
        423 => x"FFFFFFF9",
        424 => x"FFFFFFF8",
        425 => x"FFFFFFF7",

        -- Row 7
        426 => x"00000007",
        427 => x"00000006",
        428 => x"00000005",
        429 => x"00000004",
        430 => x"00000003",
        431 => x"00000002",
        432 => x"00000001",
        434 => x"FFFFFFFF",
        435 => x"FFFFFFFE",
        436 => x"FFFFFFFD",
        437 => x"FFFFFFFC",
        438 => x"FFFFFFFB",
        439 => x"FFFFFFFA",
        440 => x"FFFFFFF9",
        441 => x"FFFFFFF8",

        -- Row 8
        442 => x"00000008",
        443 => x"00000007",
        444 => x"00000006",
        445 => x"00000005",
        446 => x"00000004",
        447 => x"00000003",
        448 => x"00000002",
        449 => x"00000001",
        451 => x"FFFFFFFF",
        452 => x"FFFFFFFE",
        453 => x"FFFFFFFD",
        454 => x"FFFFFFFC",
        455 => x"FFFFFFFB",
        456 => x"FFFFFFFA",
        457 => x"FFFFFFF9",

        -- Row 9
        458 => x"00000009",
        459 => x"00000008",
        460 => x"00000007",
        461 => x"00000006",
        462 => x"00000005",
        463 => x"00000004",
        464 => x"00000003",
        465 => x"00000002",
        466 => x"00000001",
        468 => x"FFFFFFFF",
        469 => x"FFFFFFFE",
        470 => x"FFFFFFFD",
        471 => x"FFFFFFFC",
        472 => x"FFFFFFFB",
        473 => x"FFFFFFFA",

        -- Row 10
        474 => x"0000000A",
        475 => x"00000009",
        476 => x"00000008",
        477 => x"00000007",
        478 => x"00000006",
        479 => x"00000005",
        480 => x"00000004",
        481 => x"00000003",
        482 => x"00000002",
        483 => x"00000001",
        485 => x"FFFFFFFF",
        486 => x"FFFFFFFE",
        487 => x"FFFFFFFD",
        488 => x"FFFFFFFC",
        489 => x"FFFFFFFB",

        -- Row 11
        490 => x"0000000B",
        491 => x"0000000A",
        492 => x"00000009",
        493 => x"00000008",
        494 => x"00000007",
        495 => x"00000006",
        496 => x"00000005",
        497 => x"00000004",
        498 => x"00000003",
        499 => x"00000002",
        500 => x"00000001",
        502 => x"FFFFFFFF",
        503 => x"FFFFFFFE",
        504 => x"FFFFFFFD",
        505 => x"FFFFFFFC",

        -- Row 12
        506 => x"0000000C",
        507 => x"0000000B",
        508 => x"0000000A",
        509 => x"00000009",
        510 => x"00000008",
        511 => x"00000007",
        512 => x"00000006",
        513 => x"00000005",
        514 => x"00000004",
        515 => x"00000003",
        516 => x"00000002",
        517 => x"00000001",
        519 => x"FFFFFFFF",
        520 => x"FFFFFFFE",
        521 => x"FFFFFFFD",

        -- Row 13
        522 => x"0000000D",
        523 => x"0000000C",
        524 => x"0000000B",
        525 => x"0000000A",
        526 => x"00000009",
        527 => x"00000008",
        528 => x"00000007",
        529 => x"00000006",
        530 => x"00000005",
        531 => x"00000004",
        532 => x"00000003",
        533 => x"00000002",
        534 => x"00000001",
        536 => x"FFFFFFFF",
        537 => x"FFFFFFFE",

        -- Row 14
        538 => x"0000000E",
        539 => x"0000000D",
        540 => x"0000000C",
        541 => x"0000000B",
        542 => x"0000000A",
        543 => x"00000009",
        544 => x"00000008",
        545 => x"00000007",
        546 => x"00000006",
        547 => x"00000005",
        548 => x"00000004",
        549 => x"00000003",
        550 => x"00000002",
        551 => x"00000001",
        553 => x"FFFFFFFF",

        -- Row 15
        554 => x"0000000F",
        555 => x"0000000E",
        556 => x"0000000D",
        557 => x"0000000C",
        558 => x"0000000B",
        559 => x"0000000A",
        560 => x"00000009",
        561 => x"00000008",
        562 => x"00000007",
        563 => x"00000006",
        564 => x"00000005",
        565 => x"00000004",
        566 => x"00000003",
        567 => x"00000002",
        568 => x"00000001",

        -- All unspecified locations contain zero
        others => (others => '0')
);

begin

--sync rom read

process(clk)
begin
  if rising_edge(clk) then
     if to_integer(unsigned(addrs)) <= 569 then
           data_out <= ROM(to_integer(unsigned(addrs)));
      else
          data_out <= (others => '0');
  end if;
  end if;
end process;


end Behavioral;

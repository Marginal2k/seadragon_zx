for %%f in (*.mod) do ..\..\Split\Split\bin\Release\split %%f 30000
for %%f in (*.raw) do ..\..\Split\Split\bin\Release\split %%f 30000

for %%f in (*.par) do ..\..\DeltaEncode\DeltaEncode\bin\Release\deltaencode %%f

for %%f in (*.dta) do ..\..\MegaLZ\EXE\Win32\megalz %%f %%~nf.C

del *.dta
del *.par

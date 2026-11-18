ECHO ON

cd GeneralSound\Sounds\
call pack.bat
cd ..\..\

cd Screens\
call pack.bat
cd ..\

SjASMPlus\SjASMPlus --dos866 SeaDragon.zx

start SeaDragn.trd
pause


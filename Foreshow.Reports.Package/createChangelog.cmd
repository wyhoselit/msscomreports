@echo off
chcp 65001
del changelog.txt >nul 2>nul
git log --since=6.months --pretty=format:"%%aI :: %%s%%n%%b" > gitlog.txt
for /F "tokens=*" %%A in ('type "gitlog.txt"') do (
REM echo (%%A)|findstr "^.[0-9].*$">nul&&echo true||echo false
echo "%%A"|findstr "^.[0-9].*$">nul&&echo %%A >> changelog.txt ||echo %TAB%             * %%A >> changelog.txt

) 
del gitlog.txt >nul 2>nul

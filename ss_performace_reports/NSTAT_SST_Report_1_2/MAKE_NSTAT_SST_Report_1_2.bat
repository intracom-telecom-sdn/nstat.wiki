rem --------------------------------------------------------------------------
rem  COPYRIGHT (C) 2016 INTRACOM TELECOM SA                                  |
rem --------------------------------------------------------------------------
rem   filename: NSTAT_SST_Report_1_2.bat                                         |
rem                                                                          |
rem                                                                          |
rem   MikTex Distribution: 2.9 or later                                      |
rem   Programmer: Konstantinos Papadopoulos                                  |
rem               nstat@intracom-telecom.com                                 |
rem --------------------------------------------------------------------------
rem Copy the SW version below                                                |
rem --------------------------------------------------------------------------
rem var2: \includeReference, (YES,NO)
rem var3: \includeSwissInfo, (YES,NO)
rem var4: \cvWHO,            (Konstantinos)
rem --------------------------------------------------------------------------
@ECHO OFF
cls

ECHO *******************************************************
ECHO Building NSTAT_SST_Report_1_2:
ECHO *******************************************************
xelatex -time-statistics -halt-on-error -max-print-line=120 -interaction=nonstopmode --jobname=NSTAT_SST_Report_1_2 "\input{NSTAT_SST_Report_1_2.tex}"
cls
echo -----------------------------------------
echo  Building BIBLIOGRAPHY for NSTAT_SST_Report_1_2 to get cross references and TOC (Table of contents) right...
echo -----------------------------------------
bibtex "NSTAT_SST_Report_1_2"

ECHO *******************************************************
ECHO Rebuilding NSTAT_SST_Report_1_2 to get cross references right...
ECHO *******************************************************
xelatex -time-statistics -halt-on-error -max-print-line=120 -interaction=nonstopmode --jobname=NSTAT_SST_Report_1_2 "\input{NSTAT_SST_Report_1_2.tex}"
xelatex -time-statistics -halt-on-error -max-print-line=120 -interaction=batchmode --jobname=NSTAT_SST_Report_1_2 "\input{NSTAT_SST_Report_1_2.tex}"
echo --------------------------------------------------------------------------
echo NSTAT_SST_Report_1_2.pdf created...
echo -----------------------------------------
echo Close the target to proceed...
start /B NSTAT_SST_Report_1_2.pdf

rem --------------------------------------------------------------------------
rem Remove unnecessary files
rem --------------------------------------------------------------------------
del *.out
del *.aux
del *.bbl
del *.blg
del *.log
del *.idx
del *.toc

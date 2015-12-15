rem --------------------------------------------------------------------------
rem                  COPYRIGHT (C) 2013 ABB SWITZERLAND Ltd                  |
rem --------------------------------------------------------------------------
rem   filename: MAKE_CV.bat                                                  |
rem                                                                          |
rem                                                                          |
rem   MikTex Distribution: 2.9 or later                                      |
rem   Programmer: Konstantinos G. Papadopoulos                               |
rem               konstantinos.papadopoulos@ch.abb.com                       |
rem --------------------------------------------------------------------------
rem Copy the SW version below                                                |
rem --------------------------------------------------------------------------
rem var2: \includeReference, (YES,NO)
rem var3: \includeSwissInfo, (YES,NO)
rem var4: \cvWHO,            (Konstantinos,Eirini)
rem --------------------------------------------------------------------------
@ECHO OFF
cls

ECHO *******************************************************
ECHO Building ODLP_SST_Report:
ECHO *******************************************************
pdflatex -time-statistics -halt-on-error -max-print-line=120 -interaction=nonstopmode --jobname=ODLP_SST_Report "\input{ODLP_SST_Report.tex}"
cls
echo -----------------------------------------  
echo  Building BIBLIOGRAPHY for ODLP_SST_Report to get cross references and TOC (Table of contents) right...
echo -----------------------------------------
bibtex "ODLP_SST_Report"

ECHO *******************************************************
ECHO Rebuilding ODLP_SST_Report to get cross references right...
ECHO *******************************************************
pdflatex -time-statistics -halt-on-error -max-print-line=120 -interaction=nonstopmode --jobname=ODLP_SST_Report "\input{ODLP_SST_Report.tex}"
pdflatex -time-statistics -halt-on-error -max-print-line=120 -interaction=batchmode --jobname=ODLP_SST_Report "\input{ODLP_SST_Report.tex}"
echo --------------------------------------------------------------------------
echo ODLP_SST_Report.pdf created...
echo -----------------------------------------
echo Close the target to proceed...
start /B ODLP_SST_Report.pdf

rem --------------------------------------------------------------------------
rem Remove unnecessary files
rem --------------------------------------------------------------------------
del *.out
del *.aux

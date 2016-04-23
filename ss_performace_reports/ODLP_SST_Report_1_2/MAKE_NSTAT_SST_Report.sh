#!/bin/bash
#===============================================================================
#
#         FILE:  |ODLP_TER_template.sh|
#
#        USAGE:  sh ODLP_TER_template.sh
#
#  DESCRIPTION:  TODO - to be filled
#      OPTIONS:  ---
# REQUIREMENTS:  ---
#         BUGS:  ---
#        NOTES:  ---
#       AUTHOR:  |ODLP1| (|AUTHORREF|), |odlp1@intracom-telecom|
#      COMPANY:  |INTRACOM-TELECOM SA|
#      VERSION:  1.0
#      CREATED:  |28.11.2014|
#     REVISION:  ---
#    COPYRIGHT:  ---
#===============================================================================

filename="NSTAT_SST_Report"

echo ---------------------------------------------------------------------------
echo "Hello..."$USER
echo "Cleaning the project folder at $filename project folder...";date;
echo ---------------------------------------------------------------------------
echo ---------------------------------------------------------------------------
if [ -f $filename.aux ];
	then
	rm --r *.aux
fi
if [ -f $filename.toc ];
	then
	rm --r *.toc
fi
if [ -f $filename.idx ];
	then
	rm --r *.idx
fi
if [ -f $filename.log ];
		then
	rm --r *.log
fi
if [ -f $filename.ilg ];
		then
	rm --r *.ilg
fi
if [ -f $filename.ind ];
	then
	rm --r *.ind
fi
if [ -f $filename.bbl ];
	then
	rm --r *.bbl
fi
if [ -f $filename.tps ];
	then
	rm --r *.tps
fi
if [ -f $filename.blg ];
	then
	rm --r *.blg
fi
if [ -f $filename.out ];
	then
	rm --r *.out
fi

echo "-------------------------------------------------------------------------"
echo "Cleaning the project folder finished and wait for 10 seconds..."
echo "-------------------------------------------------------------------------"
sleep 5
echo "-------------------------------------------------------------------------"
pdflatex $filename -time-statistics -halt-on-error -interaction=errorstopmode
clear all
echo "-------------------------------------------------------------------------"
echo  "Building BIBLIOGRAPHY for $filename to get cross references and TOC Table of contents) right..."
echo "-------------------------------------------------------------------------"
# ------------------------------------------------------------------------------
bibtex $filename
# ------------------------------------------------------------------------------
echo "-------------------------------------------------------------------------"
echo "BIBLIOGRAPHY building completed..."
echo "-------------------------------------------------------------------------"
sleep 5
clear all
echo "-------------------------------------------------------------------------"
echo "Rebuilding $$filename to get cross references and TOC (Table of contents) right..."
echo "-------------------------------------------------------------------------"
pdflatex $filename -time-statistics -halt-on-error -interaction=errorstopmode
clear all
pdflatex $filename -time-statistics -halt-on-error -interaction=errorstopmode
evince $filename.pdf &
# ------------------------------------------------------------------------------
echo "-------------------------------------------------------------------------"
echo "Removing unnecessary files..."
echo "-------------------------------------------------------------------------"
echo "Cleaning the project folder at $filename..."
echo "-------------------------------------------------------------------------"
if [ -f $filename.aux ];
	then
	rm --r *.aux
fi
if [ -f $filename.toc ];
	then
	rm --r *.toc
fi
if [ -f $filename.idx ];
	then
	rm --r *.idx
fi
if [ -f $filename.log ];
	then
	rm --r *.log
fi
if [ -f $filename.ilg ];
	then
	rm --r *.ilg
fi
if [ -f $filename.ind ];
	then
	rm --r *.ind
fi
if [ -f $filename.bbl ];
	then
	rm --r *.bbl
fi
if [ -f $filename.tps ];
	then
	rm --r *.tps
fi
if [ -f $filename.blg ];
	then
	rm --r *.blg
fi
if [ -f $filename.out ];
	then
	rm --r *.out
fi
# ------------------------------------------------------------------------------
# EOF ODLP_TER_template.sh
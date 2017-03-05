%===============================================================================
%
%         FILE:  |SelfArx.cls.cls|
%
%        USAGE:  SelfArx.cls.cls <usage description how the scipt runs/
%                called
%
%  DESCRIPTION:  TODO - to be filled
%      OPTIONS:  ---
% REQUIREMENTS:  ---
%         BUGS:  ---
%        NOTES:  ---
%       AUTHOR:  |ODLP1| (|AUTHORREF|), |nstat@intracom-telecom|
%      COMPANY:  |INTRACOM TELECOM SA|
%      VERSION:  1.0
%      CREATED:  |21.11.2014|
%     REVISION:  ---
%    COPYRIGHT:  ---
%===============================================================================
%\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{SelfArx}[25/01/2012, v1.0]
\RequirePackage{ifthen}
\RequirePackage{calc}
\AtEndOfClass{\RequirePackage{microtype}}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions*
\LoadClass{article}
\RequirePackage{ifpdf}               % Needed to pick between latex and pdflatex
%-------------------------------------------------------------------------------
%  FONTS
%-------------------------------------------------------------------------------
\usepackage[T1]{fontenc}
\usepackage{array}
\usepackage{ragged2e}
%-------------------------------------------------------------------------------
%  VARIOUS USEFUL PACKAGES
%-------------------------------------------------------------------------------
\RequirePackage{graphicx,xcolor}
\RequirePackage{booktabs}
%-------------------------------------------------------------------------------
%  MARGINS
%-------------------------------------------------------------------------------
\RequirePackage[left=2cm,             %
                right=2cm,            %
                top=2.25cm,           %
                bottom=2.25cm,        %
                headheight=11pt,      %
                letterpaper]{geometry}%
%-------------------------------------------------------------------------------
%  FIGURES AND TABLES CAPTIONS
%-------------------------------------------------------------------------------
\setlength{\abovecaptionskip}{0pt}
\setlength{\belowcaptionskip}{0pt}
%-------------------------------------------------------------------------------
%  PAGE HEADER
%-------------------------------------------------------------------------------
\RequirePackage{fancyhdr}  % Needed to define custom headers/footers
\RequirePackage{lastpage}  % Number of pages in the document
\pagestyle{fancy}          % Enables the custom headers/footers
% Headers
%-------------------------------------------------------------------------------
% \lhead{}%
% \chead{}%
% \rhead{\small\sffamily   --- \thepage/\pageref{LastPage}}
% Footers
%-------------------------------------------------------------------------------
% \lfoot{}%
% \cfoot{}%
% \rfoot{}%
\fancyhead[CO,LO,RO]{} %% clear out all headers
%\fancyhead[RO]{kostas}
\fancyfoot[C]{%
          \begin{tabular}{ m{10.0cm}m{3.0cm}m{3.5cm} }
          \hline
          \footnotesize{{\paperTitle}} \hfill\mbox{} &
           &  \mbox{}\hfill \footnotesize{ Date$:$~{7\textsuperscript{th} Feb}}~\ding{71}~p.\centering\footnotesize{\thepage/\pageref{LastPage}} \tabularnewline 
          \end{tabular}%
}
\renewcommand{\headrulewidth}{1pt}% % No header rule
\renewcommand{\footrulewidth}{0pt}% % No footer rule
%-------------------------------------------------------------------------------
%  SECTION/SUBSECTION/PARAGRAPH SET-UP
%-------------------------------------------------------------------------------
\RequirePackage[explicit]{titlesec}
\titleformat{\section}
  %{\color{color3}\large\sffamily}
	{\color{color3}\large\bfseries}
  {}
  {0em}
  %{\colorbox{color2!10}{\parbox{\dimexpr\linewidth-2\fboxsep\relax}{\centering\arabic{section}. #1}}}
  {\colorbox{color2!10}{\parbox{\dimexpr\linewidth-2\fboxsep\relax}{\arabic{section}. #1}}}
  []
  \titleformat{name=\section,numberless}
  %{\color{color3}\large\sffamily}
	{\color{color3}\large\bfseries}
  {}
  {0em}
  %{\colorbox{color2!10}{\parbox{\dimexpr\linewidth-2\fboxsep\relax}{\centering#1}}}
  {\colorbox{color2!10}{\parbox{\dimexpr\linewidth-2\fboxsep\relax}{#1}}}
  []
\titleformat{\subsection}
  %{\color{color3}\sffamily}
	{\color{color3}\bfseries}
  {\thesubsection}
  {0.5em}
  {#1}
  []
  \titleformat{\subsubsection}
  %{\sffamily\small}
	{\bfseries\small}
  {\thesubsubsection}
  {0.5em}
  {#1}
  []
\titleformat{\paragraph}[runin]
  %{\sffamily\small}
	{\bfseries\small}
  {}
  {0em}
  {#1}
\titlespacing*{\section}{0pc}{3ex \@plus4pt \@minus3pt}{5pt}
\titlespacing*{\subsection}{0pc}{2.5ex \@plus3pt \@minus2pt}{0pt}
\titlespacing*{\subsubsection}{0pc}{2ex \@plus2.5pt \@minus1.5pt}{0pt}
\titlespacing*{\paragraph}{0pc}{1.5ex \@plus2pt \@minus1pt}{10pt}
%-------------------------------------------------------------------------------
%  TABLEOFCONTENTS SET-UP
%-------------------------------------------------------------------------------
\newlength{\tocsep}
\setlength\tocsep{1.5pc} % Sets the indentation of the sections in the table of contents
\setcounter{tocdepth}{5} % Three levels in the table of contents section: sections, subsections and subsubsections
\usepackage{titletoc}
%\renewcommand\cftchapafterpnum{\vskip10pt}
%\renewcommand\cftsecafterpnum{\vskip15pt}
%\contentsmargin{0cm}
%\titlecontents{section}[\tocsep]
  %{\addvspace{4pt}\small\sffamily}
	%{\addvspace{4pt}\small\mdseries}
  %{\contentslabel[\thecontentslabel]{\tocsep}}
  %{}
  %{\hfill\thecontentspage}
  %[]
	%\titlecontents{subsection}[\tocsep]
  %%{\addvspace{2pt}\footnotesize\sffamily}
	%{\addvspace{2pt}\footnotesize}
  %{\contentslabel[\thecontentslabel]{\tocsep}}
  %{}
  %{\ \titlerule*[.5pc]{.}\ \thecontentspage}
  %[]
	%\titlecontents*{subsubsection}[\tocsep]
  %%{\footnotesize\sffamily}
	%{\footnotesize}
  %{}
  %{}
  %{}
  %[\ \textbullet\ ]

%-------------------------------------------------------------------------------
%  MULTIPLE AUTHOR SET
%-------------------------------------------------------------------------------
\newcount\@authcnt
\newcount\@tmpcnt\@tmpcnt\z@

\def\@affiliation{%
  \ifnum\@tmpcnt<\@authcnt
   \global\advance\@tmpcnt1
    \raggedright \csname @auth\romannumeral\the\@tmpcnt\endcsname\hfill\\%
   \let\next\@affiliation \vskip1pt
  \else
   \let\next\relax
  \fi
\next}
%-------------------------------------------------------------------------------
\newcommand{\affiliation}[1]{%
    \global\advance\@authcnt1
    \expandafter\gdef\csname @auth\romannumeral\the\@authcnt\endcsname
    {#1}}
%-------------------------------------------------------------------------------
%  LIST CONTROL
%-------------------------------------------------------------------------------
\RequirePackage{enumitem}
%\setlist{nolistsep} % Uncomment to remove spacing between items in lists (enumerate, itemize)
%-------------------------------------------------------------------------------
%  ABSTRACT+AUTHOR FRAME
%-------------------------------------------------------------------------------
\newcommand{\PaperTitle}[1]{\def\@PaperTitle{#1}}
\newcommand{\Archive}[1]{\def\@Archive{#1}}
\newcommand{\Authors}[1]{\def\@Authors{#1}}
\newcommand{\JournalInfo}[1]{\def\@JournalInfo{#1}}
\newcommand{\Abstract}[1]{\def\@Abstract{#1}}
\newcommand{\Keywords}[1]{\def\@Keywords{#1}}
%-------------------------------------------------------------------------------
\renewcommand{\@maketitle}{%
 \twocolumn[
{%
\thispagestyle{plain}%
%-------------------------------------------------------------------------------
\vskip-36pt%
        {
          \raggedleft
          \small
					\rmfamily
          %\sffamily
          \bfseries
          \@JournalInfo\\\@Archive\par
        }
%-------------------------------------------------------------------------------
\vskip20pt
        {
          %\raggedright
          %\centering
          \color{color3}
          %\sffamily
					\rmfamily
					\bfseries
          \fontsize{16}{12}
          \selectfont \@PaperTitle\par
        }%
\vskip10pt%
        {
         %\raggedright
         %\centering
         \color{color3}
         %\sffamily
				 \rmfamily
				 \fontsize{14}{14}
         \selectfont \@Authors\par
        }
%-------------------------------------------------------------------------------
\vskip18pt%
\fcolorbox{color4}{white}{%
          \parbox{\textwidth-2\fboxsep-2\fboxrule}
          {
          \centering%
          \colorbox{color2!10}
          {%
          \parbox{\textwidth-4\fboxsep-2\fboxrule}
            {%
              \ifx\@Keywords\@empty%
              %\sffamily\textbf{Executive Summary}\\\@Abstract%
							\rmfamily\textbf{Executive Summary}\\\@Abstract%
              \else%
              %\sffamily\textbf{Executive Summary}\\\@Abstract\\[4pt]%
							\rmfamily\textbf{Executive Summary}\\\@Abstract\\[0pt]%
              \textbf{\keywordname}\\\@Keywords%
              \fi%
            }%
          }%
%-------------------------------------------------------------------------------
          \vskip4pt%
          \begingroup%
          %\raggedright\sffamily\small%
					\raggedright\rmfamily\small%
          \footnotesize\@affiliation\par%
          \endgroup%%
          }%
                          }%
\vskip25pt%
}
 ]%
}%
%-------------------------------------------------------------------------------
%  REFERENCES
%-------------------------------------------------------------------------------
% Remove brackets from numbering in List of References
\renewcommand{\@biblabel}[1]{\bfseries\color{color3}\textsuperscript{[#1]}}
%\setlength{\bibitemsep}{0cm}
\let\oldbibliography\thebibliography
\renewcommand{\thebibliography}[1]{%
\addcontentsline{toc}{section}{\refname}%
\oldbibliography{#1}%
\setlength\itemsep{0pt}}%
%-------------------------------------------------------------------------------
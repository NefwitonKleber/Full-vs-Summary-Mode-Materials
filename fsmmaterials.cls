% =============================================================
%       About Full-vs-Summary Mode Materials (FvSMM)
% =============================================================
% This .cls was created to be used in "Real Analysis Study Group
% of Cariri: Content Review and Question-Solving" of Federal
% University of Cariri (UFCA) extension project materials. The
% solution "Full-vs-Summary Mode Materials" (FvSMM) provides is
% to avoid creating two materials manually of same document
% content: a full version and a printable small version (summary).
% Writing only a unique document, this .cls can generate these
% two versions. The full version contains all content, but the
% summary version has a assisted filter: some environemnts (like
% theorems and proofs) remains in the document, but "usual" text
% not. To avoid hard decisions, the solution also contains
% functions/environments to pass trought the filter like the
% "fsmmforceinsummary" environment.
%
% Notes: The use of "fsmm" in code instead of "fvsmm" is to
% avoid excessive long commands when writing the material.
% =============================================================

% =============================================================
% Documentation
% =============================================================
% To more details of how to use it, see the DOCUMENTATION.md.
% =============================================================


% =============================================================
% Authors and Use of AI
% =============================================================
% This code was initially created by Kleber Leite with assist
% of ChatGPT in Expl3 syntax/behaviour.
% =============================================================





% =============================================================
%               FvSMM .cls Code
% =============================================================

% Base
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{fsmmaterials}[2026/12/11 Full-Summary Mode Materials Class]
\LoadClass[12pt,a4paper]{article}

% =============================================================
%		Packages
% =============================================================
% Geometry
\RequirePackage{geometry}
\geometry{
    left=3cm,
    right=2cm,
    top=3cm,
    bottom=2cm
}
\RequirePackage{setspace}
\RequirePackage{needspace}

% Enumeration
\RequirePackage{enumitem}

% Math
\RequirePackage{amsthm}
\RequirePackage{amsmath}
\RequirePackage{amssymb}
\RequirePackage{mathtools}
\RequirePackage{environ}

% Development
\RequirePackage{expl3}
\RequirePackage[most]{tcolorbox}

% Appearence
\RequirePackage{fancyhdr}
\RequirePackage{hyperref}
\RequirePackage{nomencl}
\RequirePackage{booktabs}

% Language: brazilian
\RequirePackage[T1]{fontenc}
\RequirePackage[utf8]{inputenc}
\RequirePackage[brazilian]{babel}
% =============================================================



% =============================================================
%		Summary Engine
% =============================================================
\ExplSyntaxOn

\seq_new:N \g_fsmm_summary_seq
\box_new:N \l_fsmm_discard_box

\cs_new_protected:Npn \fsmm_register:n #1
{
    \seq_gput_right:Nn \g_fsmm_summary_seq {#1}
}

\NewDocumentCommand{\fsmmclearsummarybuffer}{}
{
    \seq_gclear:N \g_fsmm_summary_seq
}


\cs_new_protected:Npn \fsmm_register_environment:nnn #1#2#3
{
    \tl_set:Nx \l_tmpa_tl
    {
        \exp_not:n {#1}
        \exp_not:o {#3}
        \exp_not:n {#2}
    }

    \seq_gput_right:NV \g_fsmm_summary_seq \l_tmpa_tl
}

\cs_generate_variant:Nn \seq_gput_right:Nn { NV }

\NewDocumentCommand{\fsmmregisterenv}{mm +m}
{
    \fsmm_register_environment:nnn {#1}{#2}{#3}
}

\NewDocumentCommand{\fsmmregisterusualcontent}{+m}
{
    \fsmm_register:n {#1}
}

\NewDocumentCommand{\fsmmdumpsummarybuffer}{}
{
    \seq_use:Nn \g_fsmm_summary_seq { \par }
}

% Collect the content and discard the generated output from generated
% file. The content must be show by Summary Environment only.
\NewDocumentCommand{\fsmmcollectcontentonly}{+m}
{
    \vbox_set:Nn \l_fsmm_discard_box
    {
        \hsize=\textwidth
        #1
    }
}

\ExplSyntaxOff
% =============================================================




% =============================================================
%       Custom Variables
% =============================================================

% Generates two commands:
%   - \fsmmvar#1: get the variable #1
%   - \fsmmsetvar#2: set the variable #1
\NewDocumentCommand{\fsmmnewvariable}{m o}
{
    \IfNoValueTF{#2}
        {\expandafter\def\csname fsmmvar#1\endcsname{MISSING}}
        {\expandafter\def\csname fsmmvar#1\endcsname{#2}}

    \expandafter\def\csname fsmmsetvar#1\endcsname##1{%
        \expandafter\def\csname fsmmvar#1\endcsname{##1}%
    }%
}
% =============================================================




% =============================================================
%       Internals Variables
% =============================================================
\newif\iffsmminternalisonforcecontext
\fsmminternalisonforcecontextfalse

\newif\iffsmminputprocessing
\fsmminputprocessingfalse

\newcounter{solvedquestion}[section]

\newif\iffsmmsummarymode
\fsmmsummarymodefalse
% =============================================================




% =============================================================
%       Options
% =============================================================
% Options:
%   - summary: generates the summary version;
%   - full: generates the full version.

\DeclareOption{summary}{
    \fsmmsummarymodetrue
}

\DeclareOption{full}{
    \fsmmsummarymodefalse
}

\ProcessOptions\relax
% =============================================================



% =============================================================
%       Required Packages Setup
% =============================================================
% Setup nomencl
\makenomenclature
\renewcommand{\nomname}{Lista de Símbolos}

% Setup fancyhdr
\pagestyle{fancy}
\fancyhf{}
\setlength{\headheight}{15pt}
\setlength{\headwidth}{\textwidth}
\fancyhead[L]{Grupo de Estudos de Análise Real do Cariri}
\fancyhead[C]{}
\fancyhead[R]{Material Auxiliar}
\fancyfoot[L]{}
\fancyfoot[C]{}
\fancyfoot[R]{Página \thepage}
\renewcommand{\headrulewidth}{0.5pt}
\renewcommand{\footrulewidth}{0.5pt}
% No header style
\fancypagestyle{noheader}{
    \fancyhf{}
    \fancyfoot[L]{}
    \fancyfoot[C]{}
    \fancyfoot[R]{Página \thepage}
    \renewcommand{\headrulewidth}{0pt}
}

% Spacing
\onehalfspacing
\setlength{\parindent}{0pt}
\setlength{\parskip}{6pt}

% Paragraph configuration
\setlength{\parindent}{1.25cm}
\setlength{\parskip}{0pt}
% =============================================================


% =============================================================
%       FvSMM Environments:
%           Original Math Environments
% =============================================================
% Setup math ambients
\newtheorem{theorem}{Teorema}[section]
\newtheorem{proposition}[theorem]{Proposição}
\newtheorem{lemma}[theorem]{Lema}
\newtheorem{corollary}[theorem]{Corolário}
\theoremstyle{definition}
\newtheorem{definition}[theorem]{Definição}
\newtheorem{example}[theorem]{Exemplo}
\theoremstyle{remark}
\newtheorem{remark}[theorem]{Observação}
\renewcommand{\proofname}{Demonstração}
\theoremstyle{plain}
\newtheorem{axiom}[theorem]{Axioma}

% Save old math environments
\NewCommandCopy{\oldtheorem}{\theorem}
\NewCommandCopy{\endoldtheorem}{\endtheorem}

\NewCommandCopy{\oldproof}{\proof}
\NewCommandCopy{\endoldproof}{\endproof}

\NewCommandCopy{\olddefinition}{\definition}
\NewCommandCopy{\endolddefinition}{\enddefinition}

\NewCommandCopy{\oldlemma}{\lemma}
\NewCommandCopy{\endoldlemma}{\endlemma}

\NewCommandCopy{\oldcorollary}{\corollary}
\NewCommandCopy{\endoldcorollary}{\endcorollary}

\NewCommandCopy{\oldproposition}{\proposition}
\NewCommandCopy{\endoldproposition}{\endproposition}

\NewCommandCopy{\oldremark}{\remark}
\NewCommandCopy{\endoldremark}{\endremark}

\NewCommandCopy{\oldaxiom}{\axiom}
\NewCommandCopy{\endoldaxiom}{\endaxiom}

\NewCommandCopy{\oldexample}{\example}
\NewCommandCopy{\endoldexample}{\endexample}
% =============================================================


% =============================================================
%       FvSMM Environments:
%           FvSMM Summary Assisted Math Environments
% =============================================================
% Theorem
\RenewEnviron{theorem}[1][]
{
    \iffsmmsummarymode
        \fsmmregisterenv
            {\begin{oldtheorem}[#1]}
            {\end{oldtheorem}}
            {\BODY}
    \else
        \begin{oldtheorem}[#1]
            \BODY
        \end{oldtheorem}
    \fi
}

% Proposition
\RenewEnviron{proposition}[1][]
{
    \iffsmmsummarymode
        \fsmmregisterenv
            {\begin{oldproposition}[#1]}
            {\end{oldproposition}}
            {\BODY}
    \else
        \begin{oldproposition}[#1]
            \BODY
        \end{oldproposition}
    \fi
}

% Lemma
\RenewEnviron{lemma}[1][]
{
    \iffsmmsummarymode
        \fsmmregisterenv
            {\begin{oldlemma}[#1]}
            {\end{oldlemma}}
            {\BODY}
    \else
        \begin{oldlemma}[#1]
            \BODY
        \end{oldlemma}
    \fi
}

% Corollary
\RenewEnviron{corollary}[1][]
{
    \iffsmmsummarymode
        \fsmmregisterenv
            {\begin{oldcorollary}[#1]}
            {\end{oldcorollary}}
            {\BODY}
    \else
        \begin{oldcorollary}[#1]
            \BODY
        \end{oldcorollary}
    \fi
}

% Definition
\RenewEnviron{definition}[1][]
{
    \iffsmmsummarymode
        \fsmmregisterenv
            {\begin{olddefinition}[#1]}
            {\end{olddefinition}}
            {\BODY}
    \else
        \begin{olddefinition}[#1]
            \BODY
        \end{olddefinition}
    \fi
}

% Example
\RenewEnviron{example}[1][]
{
    \iffsmmsummarymode
        \iffsmminternalisonforcecontext
            % It must be present in summary because it's
            % in a force mode.
            \fsmmregisterenv
                {\begin{oldexample}[#1]}
                {\end{oldexample}}
                {\BODY}
        \else
            % Ignore
        \fi
    \else
        \begin{oldexample}[#1]
            \BODY
        \end{oldexample}
    \fi
}

% Remark
\RenewEnviron{remark}[1][]
{
    \iffsmmsummarymode
        \iffsmminternalisonforcecontext
            % It must be present in summary because it's
            % in a force mode.
            \fsmmregisterenv
                {\begin{oldremark}[#1]}
                {\end{oldremark}}
                {\BODY}
        \else
            % Ignore
        \fi
    \else
        \begin{oldremark}[#1]
            \BODY
        \end{oldremark}
    \fi
}

% Axiom
\RenewEnviron{axiom}[1][]
{
    \iffsmmsummarymode
        \fsmmregisterenv
            {\begin{oldaxiom}[#1]}
            {\end{oldaxiom}}
            {\BODY}
    \else
        \begin{oldaxiom}[#1]
            \BODY
        \end{oldaxiom}
    \fi
}

% Proof
\RenewDocumentEnvironment{proof}{o +b}
{
    \iffsmmsummarymode
        \iffsmminternalisonforcecontext
            \IfNoValueTF{#1}
                {
                    \fsmmregisterenv
                        {\begin{oldproof}}
                        {\end{oldproof}}
                        {#2}
                }
                {
                    \fsmmregisterenv
                        {\begin{oldproof}[#1]}
                        {\end{oldproof}}
                        {#2}
                }
        \fi
    \else
        \IfNoValueTF{#1}
            {\begin{oldproof}}
            {\begin{oldproof}[#1]}
        #2
        \end{oldproof}
    \fi
}
{}
% =============================================================


% =============================================================
%       Section, Subsection and Subsubsection
% =============================================================
% Saving old section, subsection and subsubsection commands
\NewCommandCopy{\oldsection}{\section}
\NewCommandCopy{\oldsubsection}{\subsection}
\NewCommandCopy{\oldsubsubsection}{\subsubsection}

% Section
\RenewDocumentCommand{\section}{s o m}
{
    \iffsmmsummarymode
        \iffsmminputprocessing
            \IfBooleanTF{#1}
            {
                \fsmmregisterusualcontent{\oldsection*{#3}}
            }
            {
                \IfNoValueTF{#2}
                {
                    \fsmmregisterusualcontent{\oldsection{#3}}
                }
                {
                    \fsmmregisterusualcontent{\oldsection[#2]{#3}}
                }
            }
        \else
            \IfBooleanTF{#1}
            {
                \oldsection*{#3}
            }
            {
                \IfNoValueTF{#2}
                    {\oldsection{#3}}
                    {\oldsection[#2]{#3}}
            }
        \fi
    \else
        \IfBooleanTF{#1}
        {
            \oldsection*{#3}
        }
        {
            \IfNoValueTF{#2}
                {\oldsection{#3}}
                {\oldsection[#2]{#3}}
        }
    \fi
}

\RenewDocumentCommand{\subsection}{s o m}
{
    \iffsmmsummarymode
        \iffsmminputprocessing
            \IfBooleanTF{#1}
            {
                \fsmmregisterusualcontent{\oldsubsection*{#3}}
            }
            {
                \IfNoValueTF{#2}
                {
                    \fsmmregisterusualcontent{\oldsubsection{#3}}
                }
                {
                    \fsmmregisterusualcontent{\oldsubsection[#2]{#3}}
                }
            }
        \else
            \IfBooleanTF{#1}
            {
                \oldsubsection*{#3}
            }
            {
                \IfNoValueTF{#2}
                    {\oldsubsection{#3}}
                    {\oldsubsection[#2]{#3}}
            }
        \fi
    \else
        \IfBooleanTF{#1}
        {
            \oldsubsection*{#3}
        }
        {
            \IfNoValueTF{#2}
                {\oldsubsection{#3}}
                {\oldsubsection[#2]{#3}}
        }
    \fi
}

\RenewDocumentCommand{\subsubsection}{s o m}
{
    \iffsmmsummarymode
        \iffsmminputprocessing
            \IfBooleanTF{#1}
            {
                \fsmmregisterusualcontent{\oldsubsubsection*{#3}}
            }
            {
                \IfNoValueTF{#2}
                {
                    \fsmmregisterusualcontent{\oldsubsubsection{#3}}
                }
                {
                    \fsmmregisterusualcontent{\oldsubsubsection[#2]{#3}}
                }
            }
        \else
            \IfBooleanTF{#1}
            {
                \oldsubsubsection*{#3}
            }
            {
                \IfNoValueTF{#2}
                    {\oldsubsubsection{#3}}
                    {\oldsubsubsection[#2]{#3}}
            }
        \fi
    \else
        \IfBooleanTF{#1}
        {
            \oldsubsubsection*{#3}
        }
        {
            \IfNoValueTF{#2}
                {\oldsubsubsection{#3}}
                {\oldsubsubsection[#2]{#3}}
        }
    \fi
}
% ========================================================

% ========================================================
%       Explicit Content Manipulation
% ========================================================
% Explicit inclusion
\NewDocumentEnvironment{fsmmforceinsummary}{+b}
{
    \iffsmminternalisonforcecontext
        \PackageError{fsmmaterials}
            {Nested fsmmforceinsummary environments are not allowed}
            {Remove the nested environment.}
    \else
        \iffsmmsummarymode
            \fsmmregisterusualcontent
                {{\fsmmsummarymodefalse #1}}
        \else
            #1
        \fi
    \fi
}
{}

% TODO: Explicit exclusion

\NewDocumentCommand{\fsmminput}{m}
{
    \iffsmmsummarymode
        \fsmmclearsummarybuffer

        \begingroup
            \fsmminputprocessingtrue
            \input{#1}
        \endgroup

        \fsmmdumpsummarybuffer
    \else
        \input{#1}
    \fi
}
% ========================================================

% ========================================================
%       Prints
% ========================================================
% Parameters:
%   #1: Name
%   #2: Date
\NewDocumentCommand{\fsmmprintcover}{mm}
{
    \iffsmmsummarymode
        % Summary Mode

        \thispagestyle{noheader}
        \begin{center}
            \vspace*{-1cm}
 
            {\large
                \bfseries
                \textsc{Projeto de Extensão}
                \par
            }
 
            {\LARGE
                \bfseries
                Grupo de Estudos em Análise Real do Cariri
                \par
            }
 
            \vspace{8pt}
 
            \rule{0.85\textwidth}{0.6pt}

            {\Huge
                \bfseries
                Material Auxiliar
                \par
            }
 
            \rule{0.55\textwidth}{0.6pt}

            % Name
            {\Large
                #1
                \par
            }
 
            \vspace{15pt}

            % Institutions
            {\large
                \bfseries
                UFCA / URCA
                \par
            }
 
            \vspace{8pt}

            % Date
            {\large
                #2
                \par
            }
        \end{center}
    \else
        % Full Mode

        \begin{titlepage}
            \centering
 
            % Project identification
            \vspace*{0.12\textheight}
 
            {\large
                \bfseries
                \textsc{Projeto de Extensão}
                \par
            }
 
            \vspace{8pt}
 
            {\LARGE
                \bfseries
                Grupo de Estudos em Análise Real do Cariri
                \par
            }
 
            \vspace{16pt}
 
            \rule{0.85\textwidth}{0.6pt}
 
            % Material title
            \vfill
 
            {\Huge
                \bfseries
                Material Auxiliar
                \par
            }
 
            \rule{0.65\textwidth}{0.6pt}
 
            {\Large
                #1
                \par
            }
 
            \vspace{16pt}
 
            \vfill
 
            % Institutions
            {\large
                \bfseries
                UFCA / URCA
                \par
            }
 
            \vspace{8pt}
 
            {\large
                #2
                \par
            }
 
            \vspace*{0.06\textheight}
 
        \end{titlepage}
    \fi
}

\NewDocumentCommand{\fsmmprintnomenclature}{m}
{
    \input{#1} % Load nomenclature

    \noindent\rule{\textwidth}{3pt}
    \printnomenclature
    \noindent\rule{\textwidth}{3pt}

    \vspace{1em}
    
    \iffsmmsummarymode
        % Ignore
    \else
        \clearpage
    \fi
}

\NewDocumentCommand{\fsmmprintallreferences}{m}
{
    \iffsmmsummarymode
        \nocite{*}
        \bibliographystyle{ieeetr}
        \bibliography{#1}
    \else
        \clearpage
 
        \nocite{*}
        \bibliographystyle{ieeetr}
        \bibliography{#1}
    \fi
}

\NewDocumentCommand{\fsmmprintusedreferences}{m}
{
    \iffsmmsummarymode
        \bibliographystyle{ieeetr}
        \bibliography{#1}
    \else
        \clearpage
 
        \bibliographystyle{ieeetr}
        \bibliography{#1}
    \fi
}
% ===================================================


% ===================================================
%       Solved Questions Utilities Commands
% ===================================================
\RenewDocumentCommand{\thesolvedquestion}{}
{
    \thesection.\arabic{solvedquestion}
}

% Question Preffix and Suffix.
\NewDocumentCommand{\fsmmquestionpreffix}{mm}
{
    \refstepcounter{solvedquestion}
    \par\medskip
    \noindent
    \textbf{Questão \thesolvedquestion (#1 -- #2)}\quad
}
\NewDocumentCommand{\fsmmquestionsuffix}{}
{
    \par\medskip
}

% Adapted Preffix and Suffix.
\NewDocumentCommand{\fsmmadaptedquestionpreffix}{mmm}
{
    \refstepcounter{solvedquestion}
    \par\medskip
    \noindent
    \textbf{Questão \thesolvedquestion (adaptada #1 -- #2)}
    \footnote{#3}\quad
}
\NewDocumentCommand{\fsmmadaptedquestionsuffix}{}
{
    \par\medskip
}

% Solution Preffix and Suffix.
\NewDocumentCommand{\fsmmquestionsolutionpreffix}{}
{
    \par
    \noindent
    \textbf{Solução.}\quad
}
\NewDocumentCommand{\fsmmquestionsolutionsuffix}{}
{
    \par\medskip
}

% Parameters:
%   #1: Locale / Book
%   #2: Year / Book Details
%   #3: Changes (footnote)
\NewDocumentEnvironment{fsmmquestion}{m m o +b}
{
    \iffsmmsummarymode
        \IfNoValueTF{#3}
        {
            \fsmmregisterenv
                {\fsmmquestionpreffix{#1}{#2}}
                {\fsmmquestionsuffix}
                {#4}
        }
        {
            \fsmmregisterenv
                {\fsmmadaptedquestionpreffix{#1}{#2}{#3}}
                {\fsmmadaptedquestionsuffix}
                {#4}
        }
    \else
        \IfNoValueTF{#3}
        {
            \fsmmquestionpreffix{#1}{#2}
            #4
            \fsmmquestionsuffix
        }
        {
            \fsmmadaptedquestionpreffix{#1}{#2}{#3}
            #4
            \fsmmadaptedquestionsuffix
        }
    \fi
}
{}


\NewEnviron{fsmmsolution}
{
    \iffsmmsummarymode
        % Ignore
    \else
        \fsmmquestionsolutionpreffix
        \BODY
        \fsmmquestionsolutionsuffix
    \fi
}
% ===================================================

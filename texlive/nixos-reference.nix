# Reference only: original NixOS declaration this Fedora setup mirrors.
# Fedora has no `texliveSmall.withPackages`; packages-fedora.txt + install.sh is the analog.
{ config, pkgs, lib, ... }:

{
  environment.systemPackages = with pkgs; [
    biber
    (texliveSmall.withPackages (ps: with ps; [
      latex-bin
      latexmk
      collection-luatex
      collection-fontsrecommended
      collection-latexextra
      collection-bibtexextra

      # Document Classes & CV
      revtex4-1
      moderncv
      arydshln
      lm
      mathdesign
      mdframed
      zref
      needspace
      tikzfill
      pdfcol
      abstract

      # Fonts & Symbols
      libertinus
      libertinus-type1
      newtx
      dblfloatfix
      charter
      noto
      fontspec
      amsmath
      amsfonts
      amscls
      cm-super
      physics
      mathtools
      cancel
      braket
      siunitx

      # Graphics & Quantum/Circuit Diagrams
      pgf
      tikz-cd
      circuitikz
      quantikz
      adjustbox
      subfig
      dvipng

      # Layout & Tables
      booktabs
      float
      multirow
      colortbl
      geometry
      microtype
      parskip
      setspace
      ragged2e
      enumitem
      etoolbox
      csquotes
      titlesec
      changepage
      caption
      xcolor
      tcolorbox

      # Bibliography & Navigation
      hyperref
      biblatex
      fancyhdr
      lastpage
      orcidlink
      babel
      babel-english

      # Beamer & Blackboard Math
      beamer
      dingbat
      bbm
      bbm-macros
    ]))
  ];
}

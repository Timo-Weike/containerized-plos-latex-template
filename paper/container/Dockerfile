FROM docker.io/dockershelf/latex:extras-stable

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    make \
    perl \
    ca-certificates \
    latexmk \
    biber \
    texlive-latex-base \
    texlive-latex-recommended \
    texlive-latex-extra \
    texlive-plain-generic \
    texlive-fonts-recommended \
    texlive-fonts-extra \
    texlive-lang-german \
    texlive-bibtex-extra \
    texlive-pictures \
    texlive-science \
    texlive-extra-utils \
    cm-super \
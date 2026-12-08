MAIN = paper
SUBMISSION = paper-submission.tex

# All files that can influence the PDF, in any subfolder.
# Build output (.aux/, the PDF itself) and .git are excluded.
SOURCES := $(shell find . -type f \
    \( -name '*.tex' -o -name '*.bib' -o -name '*.sty' -o -name '*.cls' \
       -o -name '*.bst' -o -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \
       -o -name '*.pdf' -o -name '*.svg' -o -name '*.eps' \
       -o -name '*.csv' -o -name '*.dat' \) \
    -not -path './.aux/*' -not -path './.git/*' \
    -not -path './$(MAIN).pdf' -not -name '$(SUBMISSION)')

.PHONY: all clean submission

all: $(MAIN).pdf $(SUBMISSION)

$(MAIN).pdf: $(SOURCES) Makefile
	latexmk -pdf -interaction=nonstopmode -file-line-error -synctex=1 -shell-escape $(MAIN)

submission: $(SUBMISSION)

$(SUBMISSION): $(SOURCES) Makefile
	latexpand $(MAIN).tex > $@.tmp
	mv $@.tmp $@

clean:
	latexmk -C $(MAIN)
	rm -rf .aux
	rm -f $(SUBMISSION) $(SUBMISSION).tmp
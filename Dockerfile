# 1) choose base container
# generally use the most recent tag

# base notebook, contains Jupyter and relevant tools
# See https://github.com/ucsd-ets/datahub-docker-stack/wiki/Stable-Tag 
# for a list of the most current containers we maintain
ARG BASE_CONTAINER=ghcr.io/ucsd-ets/rstudio-notebook:2025.1-stable

FROM $BASE_CONTAINER

LABEL maintainer="UC San Diego ITS/ETS <ets-consult@ucsd.edu>"

# 2) change to root to install packages
USER root

RUN apt-get -y install htop

RUN apt-get update && apt-get -y install wget gdebi-core && \
    wget https://github.com/quarto-dev/quarto-cli/releases/download/v1.4.549/quarto-1.4.549-linux-amd64.deb && \
    gdebi -n quarto-1.4.549-linux-amd64.deb && \
    rm quarto-1.4.549-linux-amd64.deb

# TinyTeX for rendering .qmd files to PDF.
# Installed under /opt because DSMLP mounts each student's home directory over
# /home, which would hide the default ~/.TinyTeX location. Students can't write
# to /opt, so Quarto can't add missing LaTeX packages at render time: list any
# extra packages an assignment needs here. The repository is pinned because the
# installer otherwise picks a random CTAN mirror, and some of them hang.
RUN mkdir -p /opt/tinytex && \
    HOME=/opt/tinytex quarto install tinytex --no-prompt && \
    TLMGR="$(echo /opt/tinytex/.TinyTeX/bin/*/tlmgr)" && \
    "$TLMGR" option repository https://tlnet.yihui.org && \
    "$TLMGR" update --self && \
    "$TLMGR" option sys_bin /usr/local/bin && \
    "$TLMGR" install \
        lm lm-math koma-script caption float tcolorbox pgf environ trimspaces \
        tikzfill pdfcol fontawesome5 bookmark xcolor booktabs multirow wrapfig \
        colortbl pdflscape tabu threeparttable threeparttablex ulem makecell \
        fvextra framed upquote microtype parskip xurl footnotehyper setspace \
        enumitem fancyhdr titlesec footmisc selnolig csquotes biblatex biber natbib && \
    "$TLMGR" path add && \
    chmod -R a+rX /opt/tinytex && \
    test "$(command -v xelatex)" = /usr/local/bin/xelatex && \
    kpsewhich lmodern.sty scrartcl.cls tcolorbox.sty fontawesome5.sty

# 3) install packages using notebook user
USER jovyan

# RUN conda install -y scikit-learn

# Override command to disable running jupyter notebook at launch
# CMD ["/bin/bash"]

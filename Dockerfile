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

# 3) install packages using notebook user
USER jovyan

# RUN conda install -y scikit-learn

# Override command to disable running jupyter notebook at launch
# CMD ["/bin/bash"]

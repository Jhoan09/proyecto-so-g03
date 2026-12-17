FROM fedora:45

RUN dnf install -y --allowerasing git curl nano gcc make \
    && dnf clean all

RUN useradd -m estudiante

USER estudiante

WORKDIR /home/estudiante

CMD ["bash"]
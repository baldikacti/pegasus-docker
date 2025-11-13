FROM ubuntu:24.04

RUN apt update && \
    apt install -y \
    ca-certificates \
    build-essential \
    curl \
    wget \
    software-properties-common \
    tar \
    locales \
    mailutils

# Locale and timezone
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8

# HTCondor
RUN wget -qO - https://research.cs.wisc.edu/htcondor/repo/keys/HTCondor-25.x-Key | gpg --dearmor -o /usr/share/keyrings/htcondor-archive-keyring.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/htcondor-archive-keyring.gpg] https://research.cs.wisc.edu/htcondor/repo/ubuntu/25.x noble main" | tee /etc/apt/sources.list.d/htcondor.list && \
    apt -y update && \
    apt -y install condor

# Configure HTCondor
RUN echo "DAEMON_LIST = MASTER, SCHEDD" >/etc/condor/config.d/10-main.conf && \
    echo "ALLOW_ADMINISTRATOR = *" >>/etc/condor/config.d/10-main.conf && \
    echo "ALLOW_DAEMON = *" >>/etc/condor/config.d/10-main.conf && \
    echo "SEC_DEFAULT_AUTHENTICATION = OPTIONAL" >>/etc/condor/config.d/10-main.conf && \
    echo "SEC_DEFAULT_AUTHENTICATION_METHODS = FS, PASSWORD, IDTOKENS" >>/etc/condor/config.d/10-main.conf

# Prevent systemd from auto-starting condor
RUN rm -f /lib/systemd/system/condor.service \
    /etc/systemd/system/condor.service \
    /etc/systemd/system/multi-user.target.wants/condor.service

# Pegasus
RUN curl https://download.pegasus.isi.edu/pegasus/gpg.txt | apt-key add - && \
    echo 'deb https://download.pegasus.isi.edu/pegasus/ubuntu noble main' >/etc/apt/sources.list.d/pegasus.list && \
    apt update -y && \
    apt install -y --no-install-recommends pegasus && \
    pegasus-configure-glite

# Install unity/slurm dependencies
# This is needed for the slurm client to work properly
RUN apt update -qq && \
    apt upgrade -y && \
    apt install -y --no-install-recommends \
        munge \
        mariadb-server \
        slurmd \
        slurmdbd \
        slurm-client \
        slurmctld \
        sudo \
      && \
    apt install -y --reinstall -o Dpkg::Options::="--force-confmiss" netbase && \
    apt autoremove -y && \
    apt clean && \
    rm -rf /root/.cache && \
    rm -rf /var/lib/apt/lists/*

# Add entrypoint script
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
